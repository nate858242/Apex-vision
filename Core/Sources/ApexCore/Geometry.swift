import Foundation

public struct Region: Equatable, Codable {
    public var x,y,w,h: Double
    public init(_ x:Double,_ y:Double,_ w:Double,_ h:Double){self.x=x;self.y=y;self.w=w;self.h=h}
    public var valid:Bool { [x,y,w,h].allSatisfy(\.isFinite) && w>0 && h>0 && x>=0 && y>=0 && x+w<=1.000001 && y+h<=1.000001 }
    public func overlap(_ b:Region)->Double {
        let area=max(0,min(x+w,b.x+b.w)-max(x,b.x))*max(0,min(y+h,b.y+b.h)-max(y,b.y))
        let union=w*h+b.w*b.h-area
        return union>0 ? area/union : 0
    }
    public func blended(with b:Region, alpha:Double)->Region {
        let a=max(0,min(1,alpha));return Region(x+(b.x-x)*a,y+(b.y-y)*a,w+(b.w-w)*a,h+(b.h-h)*a)
    }
    // Input is Vision's normalized bottom-left coordinate space. Output is top-left display points.
    public func aspectFill(imageWidth:Double,imageHeight:Double,viewWidth:Double,viewHeight:Double)->Region? {
        guard valid, [imageWidth,imageHeight,viewWidth,viewHeight].allSatisfy({$0.isFinite && $0>0}) else{return nil}
        let s=max(viewWidth/imageWidth,viewHeight/imageHeight),iw=imageWidth*s,ih=imageHeight*s
        return Region((viewWidth-iw)/2+x*iw,(viewHeight-ih)/2+(1-y-h)*ih,w*iw,h*ih)
    }
}
public struct Observation: Equatable {
    public var region:Region; public var label:String; public var confidence:Double?
    public init(_ region:Region,_ label:String,_ confidence:Double?=nil){self.region=region;self.label=label;self.confidence=confidence}
}
// Adjacent-frame display smoothing only; no identity, persistent IDs, or prediction after loss.
public struct OverlaySmoother {
    private var previous:[Observation]=[]
    public init(){}
    public mutating func reset(){previous=[]}
    public mutating func update(_ current:[Observation],alpha:Double=0.72)->[Observation] {
        var available=Set(previous.indices)
        let output=current.filter{$0.region.valid}.map { o -> Observation in
            let match=available.filter{previous[$0].label==o.label}.max{previous[$0].region.overlap(o.region)<previous[$1].region.overlap(o.region)}
            guard let i=match,previous[i].region.overlap(o.region)>0.45 else{return o}
            available.remove(i)
            return Observation(previous[i].region.blended(with:o.region,alpha:alpha),o.label,o.confidence)
        }
        previous=output;return output
    }
}
