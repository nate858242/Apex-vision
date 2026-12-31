import AVFoundation
import Vision
import UIKit
import SwiftUI
import QuartzCore

enum ScanMode:String,CaseIterable,Identifiable {case objects="Object regions",scene="Scene",rectangles="Geometry",face="Faces",hands="Hands";var id:String{rawValue}}
enum Speed: String,CaseIterable,Identifiable {case efficient="Efficient",balanced="Balanced",detail="Detail";var id:String{rawValue};var interval:Double{switch self{case .efficient:return 0.20;case .balanced:return 0.12;case .detail:return 0.085}}}
struct FrameResult {
 var observations:[Observation]=[];var labels:[String]=[];var points:[CGPoint]=[];var size:CGSize = .zero;var ms:Double=0;var cameraFPS:Double=0;var inferenceFPS:Double=0;var drops:Int=0;var light:Double?;var stamp:Double=0;var error:String?
}
final class CameraEngine:NSObject,AVCaptureVideoDataOutputSampleBufferDelegate {
 let session=AVCaptureSession();private let queue=DispatchQueue(label:"apex.capture.serial",qos:.userInitiated);private let output=AVCaptureVideoDataOutput()
 var deliver:((Int,FrameResult)->Void)?;var status:((Int,String)->Void)?
 private var epoch=0, mode:ScanMode = .objects, speed:Speed = .balanced, active=false, last=0.0, lastCompleted=0.0, frames=0, drops=0, window=0.0, fps=0.0, smoothing=true;private var smoother=OverlaySmoother();private var input:AVCaptureDeviceInput?
 func start(epoch:Int,front:Bool,mode:ScanMode,speed:Speed,smoothing:Bool){queue.async{self.configure(epoch:epoch,front:front,mode:mode,speed:speed,smoothing:smoothing)}}
 func stop(epoch:Int){queue.async{self.epoch=epoch;self.active=false;self.smoother.reset();if self.session.isRunning{self.session.stopRunning()}}}
 private func configure(epoch:Int,front:Bool,mode:ScanMode,speed:Speed,smoothing:Bool){
  self.epoch=epoch;self.mode=mode;self.speed=speed;self.smoothing=smoothing;active=false;last=0;lastCompleted=0;frames=0;drops=0;fps=0;window=CACurrentMediaTime();smoother.reset()
  if session.isRunning{session.stopRunning()};session.beginConfiguration()
  if let input=input{session.removeInput(input);self.input=nil};if session.outputs.contains(output){session.removeOutput(output)}
  let preset:AVCaptureSession.Preset = speed == .detail ? .hd1280x720 : .vga640x480
  if session.canSetSessionPreset(preset){session.sessionPreset=preset}
  guard let device=AVCaptureDevice.default(.builtInWideAngleCamera,for:.video,position:front ? .front : .back),let newInput=try? AVCaptureDeviceInput(device:device),session.canAddInput(newInput) else{session.commitConfiguration();status?(epoch,"Camera unavailable");return}
  session.addInput(newInput);input=newInput
  output.alwaysDiscardsLateVideoFrames=true;output.videoSettings=[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_420YpCbCr8BiPlanarFullRange];output.setSampleBufferDelegate(self,queue:queue)
  guard session.canAddOutput(output) else{session.commitConfiguration();status?(epoch,"Video output unavailable");return};session.addOutput(output)
  if let c=output.connection(with:.video){if c.isVideoOrientationSupported{c.videoOrientation = .portrait};if c.isVideoMirroringSupported{c.automaticallyAdjustsVideoMirroring=false;c.isVideoMirrored=front}}
  session.commitConfiguration();active=true;session.startRunning();status?(epoch,session.isRunning ? "Camera live" : "Camera failed to start")
 }
 func captureOutput(_ output:AVCaptureOutput,didDrop sampleBuffer:CMSampleBuffer,from connection:AVCaptureConnection){drops+=1}
 func captureOutput(_ output:AVCaptureOutput,didOutput sampleBuffer:CMSampleBuffer,from connection:AVCaptureConnection){
  guard active,let pb=CMSampleBufferGetImageBuffer(sampleBuffer) else{return};let t=CACurrentMediaTime();frames+=1;if t-window>=1{fps=Double(frames)/(t-window);frames=0;window=t}
  let thermal=ProcessInfo.processInfo.thermalState;let minimum=(thermal == .serious || thermal == .critical) ? max(speed.interval,0.25) : speed.interval
  guard t-last>=minimum else{return};last=t;var f=FrameResult();f.size=CGSize(width:CVPixelBufferGetWidth(pb),height:CVPixelBufferGetHeight(pb));f.cameraFPS=fps;f.drops=drops;f.light=luma(pb)
  let handler=VNImageRequestHandler(cvPixelBuffer:pb,orientation:.up,options:[:]);var obs:[Observation]=[]
  func add(_ r:CGRect,_ label:String,_ confidence:Float?=nil){let clipped=r.intersection(CGRect(x:0,y:0,width:1,height:1));guard !clipped.isNull else{return};obs.append(Observation(Region(Double(clipped.minX),Double(clipped.minY),Double(clipped.width),Double(clipped.height)),label,confidence.map { Double($0) }))}
  do {switch mode {
   case .objects:let r=VNGenerateObjectnessBasedSaliencyImageRequest();try handler.perform([r]);for x in r.results?.first?.salientObjects ?? []{add(x.boundingBox,"Salient region")}
   case .scene:let r=VNClassifyImageRequest();try handler.perform([r]);f.labels=(r.results ?? []).filter{$0.confidence>=0.15}.prefix(5).map{ "\($0.identifier) · \(Int($0.confidence*100))%" }
   case .rectangles:let r=VNDetectRectanglesRequest();r.maximumObservations=6;r.minimumConfidence=0.65;try handler.perform([r]);for x in r.results ?? []{add(x.boundingBox,"Rectangle",x.confidence)}
   case .face:let r=VNDetectFaceRectanglesRequest();try handler.perform([r]);for x in r.results ?? [] where x.confidence>=0.6{add(x.boundingBox,"Face",x.confidence)}
   case .hands:let r=VNDetectHumanHandPoseRequest();r.maximumHandCount=2;try handler.perform([r]);for hand in r.results ?? []{let p=try hand.recognizedPoints(.all).values.filter{$0.confidence>=0.65}.map(\.location);f.points+=p}
  };f.observations=smoothing ? smoother.update(obs) : obs;smoother.resetIfDisabled(smoothing)
  }catch{f.error=error.localizedDescription;smoother.reset()}
  let end=CACurrentMediaTime();f.ms=(end-t)*1000;f.inferenceFPS=lastCompleted>0 ? 1/max(0.001,end-lastCompleted) : 0;lastCompleted=end;f.stamp=end;deliver?(epoch,f)
 }
 private func luma(_ pb:CVPixelBuffer)->Double?{guard CVPixelBufferIsPlanar(pb),CVPixelBufferGetPlaneCount(pb)>0 else{return nil};CVPixelBufferLockBaseAddress(pb,.readOnly);defer{CVPixelBufferUnlockBaseAddress(pb,.readOnly)};guard let base=CVPixelBufferGetBaseAddressOfPlane(pb,0) else{return nil};let w=CVPixelBufferGetWidthOfPlane(pb,0),h=CVPixelBufferGetHeightOfPlane(pb,0),stride=CVPixelBufferGetBytesPerRowOfPlane(pb,0);guard w>0,h>0 else{return nil};let p=base.assumingMemoryBound(to:UInt8.self);var sum=0,count=0;for y in Swift.stride(from:0,to:h,by:24){for x in Swift.stride(from:0,to:w,by:24){sum+=Int(p[y*stride+x]);count+=1}};return count>0 ? Double(sum)/Double(count)/255 : nil}
}
private extension OverlaySmoother{mutating func resetIfDisabled(_ enabled:Bool){if !enabled{reset()}}}
