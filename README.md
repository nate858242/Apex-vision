# APEX VISION 1.0 — Native iPhone development foundation

This is an Xcode source project, **not a signed IPA or a finished device-tested app**. Target: iPhone, iOS 17+, portrait. No dependencies, API keys, or cloud processing. Camera starts only on demand and stops on app inactivity. No identification, persistent person tracking or media storage.

## Run on your iPhone
1. On a Mac with Xcode that supports your iPhone's iOS version, extract this folder.
2. Open `ApexVision.xcodeproj`. Select the ApexVision app target, Signing & Capabilities, enable automatic signing, choose your Apple account's Personal Team (or developer team). If the bundle ID is taken, change it to your own unique identifier.
3. Connect and trust your iPhone. Enable Developer Mode if iOS requests it. Select your phone as the run destination, press Run, and allow camera permission. A free Personal Team can test on personal devices subject to Apple's provisioning restrictions; periodic reprovisioning is required.
4. Start Camera. Choose Object regions, Scene, Geometry, Faces or Hands. Only one detector runs at a time. Use your own camera or consenting participants.

Windows alone cannot compile/sign this native iOS Xcode project. GitHub Pages cannot serve a native Swift app. An appropriate macOS build/signing environment is required. The cloud CI performs unsigned simulator and device builds and packages a device IPA. The artifact still requires personal signing before installation.

## Implemented source
- AVFoundation preview, serial processing queue, late-frame dropping, portrait capture, front/rear switch, camera permission and lifecycle controls.
- Apple Vision objectness saliency (unlabeled visible regions), whole-frame scene classification, rectangle detection, face bounding boxes and hand landmarks. Not a general object-label detector; no bundled Core ML detector. No real-world distances or thermal imaging.
- Normalized-to-preview aspect-fill geometry, adjacent-frame overlap smoothing, stale-result expiration, confidence thresholds where applicable.
- Efficient, Balanced, Detail presets; thermal throttling; actual delivered-frame rate, analysis frequency, processing latency, dropped frames, image dimensions and sampled luma. Luma is not lux. Presets change resolution and processing intervals; rates are not guaranteed.
- Local diagnostic snapshots (up to 100), stored only after explicit save. No photos or video capture, identity recognition, ARKit mapping, target lock, or cross-session tracking in this foundation.

## Verification
`cd Core && swift test` — nine geometry and smoothing tests. `swiftc -frontend -parse ApexVision/*.swift Core/Sources/ApexCore/Geometry.swift` — syntax only. Linux lacks the Apple iOS SDK: no Apple framework compilation or device testing was performed. Test output is included in `test-results.txt`.

## Device acceptance checklist (pending)
- Build with Xcode; fix all compiler errors, warnings requiring action, signing issues.
- Permission allowed/denied; front and rear switch; background and return; repeated start/stop; interruptions; check no stale overlays.
- Validate portrait, mirroring and aspect-fill alignment against a fixed rectangle near each edge.
- Analyze stationary and moving everyday objects across bright/dim scenes. Check scene labels versus actual content; saliency does not label individual objects.
- Test face/hand overlays with consenting user; no residual overlay after subject leaves.
- Record delivered FPS, inference FPS, latency and drops for each mode/preset during a 5-minute run. Check thermal state and UI responsiveness; do not claim reliable 30/60 FPS unless measured.
- Verify diagnostics saves, persistence and clear. Confirm camera is released when app becomes inactive.

Next development gates: successful SDK build, physical-device acceptance, validated object-specific Core ML model and explicit consent-based media capture. No claims of perfect tracking or zero lag.