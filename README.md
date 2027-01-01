# APEX VISION Web 2.0

Static web camera analyzer for iPhone Safari and desktop. Enable Pages from main / (root), open the HTTPS site, and tap Start camera. No native signing or downloads. Object mode uses TensorFlow.js COCO-SSD lite_mobilenet_v2; face mode uses MediaPipe Face Detector. Camera images are not uploaded by this app; model assets and code are fetched from external hosts. Face mode detects presence only, without identity or persistent person tracking. Object boxes use same-class adjacent-frame smoothing, not a persistent identity lock. New detections are needed to reappear after loss. Analysis FPS is not camera FPS. Stale overlays clear automatically. No guarantees of recognition accuracy or offline model access. Branding includes a reduced-resolution copy of the approved art and a vector icon. Native code removed from main; previous commit history remains. Device tests are required.

## Web 2.1
Camera requests 1280×720 (actual resolution shown); default object confidence 42%, uncertain boxes dashed; live overlay expiry adapts to measured inference time. Inspect center is a user-triggered frozen center crop with MobileNet V2 COCO-SSD for supported household items only. No optical zoom, persistent person tracking, or promised distance. Accuracy and camera speed need physical verification.

## Web 2.2
Adaptive default adjusts analysis resolution between 320, 416 and 480 px using measured latency; Speed mode requests a shorter scheduling interval at 320 px. Canvas redraws on new observations or geometry changes rather than on every display frame. Telemetry updates are coalesced; inference stays single-flight, including still inspection. This does not add object categories, guarantee frame rate, or introduce persistent tracking. Physical device validation pending.

## Web 2.3
Identify item freezes the center crop and uses the separate MobileNet v2 ImageNet classifier (1,000-class vocabulary), displays up to five predictions above 15% and resumes live analysis afterward. It does not produce additional live bounding boxes. Searchable catalog contains the existing 80 COCO live categories. All inference remains local and on-demand; libraries/model weights load over internet. Device and model endpoint verification pending.

## Web 2.4
Adds local photo analysis (camera stops when selecting an image), two photo models, a clear action, numeric session summary and opt-in local save, measured preview FPS where browser supports video frame callbacks, saved preferences, preview-only pause/resume, two automatic inference retries and manual retry, and invalidation of results on changes to image geometry. No new live categories, camera FPS guarantee, biometric identity matching, or persistent target tracking. Photos are held in memory only. Physical iPhone and model execution tests pending.

## Web 2.5 — Household recognition
Home scan runs continuous local MobileNet classification on a centered square crop using the existing 1,000-class ImageNet vocabulary. It shows ranked suggestions, not extra bounding boxes; the original COCO detector still has 80 live box categories. Optional item teaching stores up to 50 named items with 3–5 MobileNet feature examples each locally (no photos), compares normalized embeddings by cosine similarity and can abstain. Matching is experimental and is not calibrated identification confidence. The scan is single-flight and matching can be disabled to reduce inference workload. No claim to recognize every household item; accuracy, speed, storage and iPhone camera execution need physical testing.
