import XCTest
@testable import ApexCore
final class GeometryTests:XCTestCase {
 func testVisionYFlip(){let a=Region(0.1,0.2,0.3,0.4).aspectFill(imageWidth:100,imageHeight:100,viewWidth:100,viewHeight:100)!;XCTAssertEqual(a.x,10,accuracy:0.0001);XCTAssertEqual(a.y,40,accuracy:0.0001)}
 func testPortraitCrop(){let a=Region(0,0,1,1).aspectFill(imageWidth:720,imageHeight:1280,viewWidth:400,viewHeight:400)!;XCTAssertEqual(a.w,400,accuracy:0.001);XCTAssertEqual(a.y,-155.55555,accuracy:0.01)}
 func testLandscapeCrop(){let a=Region(0,0,1,1).aspectFill(imageWidth:1280,imageHeight:720,viewWidth:400,viewHeight:400)!;XCTAssertEqual(a.x,-155.55555,accuracy:0.01)}
 func testInvalid(){XCTAssertNil(Region(-1,0,1,1).aspectFill(imageWidth:1,imageHeight:1,viewWidth:1,viewHeight:1));XCTAssertNil(Region(0,0,1,1).aspectFill(imageWidth:0,imageHeight:1,viewWidth:1,viewHeight:1))}
 func testOverlap(){XCTAssertEqual(Region(0,0,0.5,0.5).overlap(Region(0,0,0.5,0.5)),1);XCTAssertEqual(Region(0,0,0.2,0.2).overlap(Region(0.5,0.5,0.2,0.2)),0)}
 func testSmoothing(){var s=OverlaySmoother();_=s.update([Observation(Region(0.1,0.1,0.4,0.4),"region")]);let a=s.update([Observation(Region(0.2,0.1,0.4,0.4),"region")],alpha:0.5);XCTAssertEqual(a[0].region.x,0.15,accuracy:0.0001)}
 func testNoGhosts(){var s=OverlaySmoother();_=s.update([Observation(Region(0,0,0.5,0.5),"region")]);XCTAssertTrue(s.update([]).isEmpty);let a=s.update([Observation(Region(0.1,0.1,0.5,0.5),"region")]);XCTAssertEqual(a[0].region.x,0.1)}
 func testNoCrossLabel(){var s=OverlaySmoother();_=s.update([Observation(Region(0,0,0.5,0.5),"a")]);XCTAssertEqual(s.update([Observation(Region(0.1,0,0.5,0.5),"b")])[0].region.x,0.1)}
 func testNoDistantMatch(){var s=OverlaySmoother();_=s.update([Observation(Region(0,0,0.2,0.2),"a")]);XCTAssertEqual(s.update([Observation(Region(0.7,0.7,0.2,0.2),"a")])[0].region.x,0.7)}
}
