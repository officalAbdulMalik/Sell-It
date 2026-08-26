# Create-Ad Media Pipeline — Implementation Plan

**Goal (client requirement):** on-device video compression without visible quality loss, screenshots (thumbnails) taken from video frames, and audio extracted from the video — all on the app side, before anything is uploaded.

**Scope:** `lib/features/create_ad/**`, `lib/core/services/**`.

> **Status: implemented.** The encode settings proposed below were retuned during
> device testing, because 720p / CRF 24 compressed too hard. The shipped defaults
> are **1080p (only 4K is downscaled), x264 CRF 20 with a bitrate ceiling at 50 %
> of the source, 60 fps preserved, HDR tone mapped to SDR, audio stream-copied** —
> roughly a halving of file size rather than a fifth. `MediaPipelineConfig` holds
> the live values.

---

## 1. What the flow does today

| Step | File | Behaviour |
|---|---|---|
| 1. Pick media | `presentation/pages/create_listing_screen.dart` | `image_picker.pickVideo(camera, maxDuration: 60s)` or `pickVideo(gallery)` (**no duration/size cap**), plus `pickMultiImage(imageQuality: 85)`. Passes raw paths forward. |
| 2. Analyze | `presentation/pages/analyzing_video_screen.dart` → `bloc/analyze_video_bloc.dart` | Opens socket.io (`ad:progress`, `ad:field`, `ad:complete`, `ad:error`), extracts 6 frames with FFmpeg, then POSTs a multipart request to `/buyback/analyze` containing **the raw video** + frames + user images. 180 s timeout. |
| 3. Review | `presentation/pages/review_details_screen.dart` | Edits AI fields; user **manually picks a thumbnail from gallery/camera** and uploads it via `ImageUploadService` → `/media/upload-image`. |
| 4. Preview / publish | `presentation/pages/ad_preview_screen.dart` | `PATCH /buyback/update-assessment/:id` with `videoUrl` (returned by server), `thumbnailUrl` and the edited fields. |

Already in the project and usable: `ffmpeg_kit_flutter_new: ^4.6.0` (FFmpeg 8.1.2, full-GPL variant), `path_provider`, `path`, `video_player`, `video_thumbnail: ^0.5.6` (**declared but never imported anywhere**).

---

## 2. Problems found in the current implementation

1. **Raw video is uploaded.** A 60 s iPhone clip at 1080p/4K is 90–400 MB. One-shot `MultipartRequest` with a 180 s timeout, no progress, no retry, no resume → fails on cellular and mid-tier Android. This is the headline issue.
2. **Frame extraction is wrong** (`analyze_video_bloc.dart` `_extractFrames`): `-vf "fps=1" -vframes 6` grabs **the first 6 seconds only**, not evenly spaced frames. The comment block above it documents that the author knew this.
3. **The retry path corrupts the result:** the `fps=2` retry writes to the same `frame_%03d.jpg` pattern in the same directory, then re-lists the directory — old and new frames get mixed and partially overwritten.
4. **No duration/rotation probe.** Videos with rotation metadata (very common on Android) can produce sideways frames; without duration there is no way to space frames or compute progress.
5. **No audio extraction at all** — the requirement is simply not implemented.
6. **Thumbnail is not from the video.** `_pickAndUploadThumbnail()` forces the user to pick a separate image; publishing is blocked until they do.
7. **No cancellation / no cleanup.** `frames_<timestamp>/` directories accumulate in temp forever; leaving the screen mid-FFmpeg leaves the session running.
8. **Architecture violates `PROJECT_RULES.md`.** HTTP, multipart, socket and FFmpeg all live inside the BLoC — no repository, no data source. `request.send().then(...)` is fire-and-forget inside an event handler.
9. **Dead guard = latent bug.** `ad_preview_screen.dart:53 _publish()` (which validates the thumbnail) is **never called**; both live Publish buttons (`:164`, `:284`) send `thumbnailUrl: widget.getThumbnailUrl() ?? ''`, i.e. an empty thumbnail can reach the server. Also both create a *second* `AnalyzeVideoBloc`, so the socket/analysis bloc identity is not shared.
10. **`FFmpegKit.execute` is blocking-style**, so no progress and no statistics callbacks are available.

---

## 3. Target pipeline

```
pick video ──▶ [1] PROBE ──▶ [2] TRIM (if >60s) ──▶ [3] COMPRESS ──▶ [4] FRAMES ──▶ [5] AUDIO ──▶ [6] UPLOAD
              duration        stream copy            720p H.264       N=8 evenly     16 kHz mono    compressed video
              w/h/rotation    (instant)              +faststart       spaced JPEGs   AAC/Opus       + frames + audio
              bitrate/codec                          progress %       sharpness-     (copy path
              has-audio?                                              ranked         when possible)
```

Everything from [1] to [5] runs locally in one cancellable job directory; only [6] touches the network.

**Expected outcome:** a 60 s 1080p30 phone recording of ~120 MB becomes **~14–22 MB** at 720p CRF 24 (visually indistinguishable at phone/marketplace viewing size), 8 JPEG frames ≈ 1.2 MB total, audio ≈ 0.2–0.5 MB. Upload payload drops by roughly **85–90 %**, and the 180 s timeout stops being a problem.

---

## 4. Engine choice — the one real decision

### Option A — Keep `ffmpeg_kit_flutter_new` (already integrated)
- **Pros:** one engine for probe + compress + frames + audio; identical output on both platforms; full filter control; zero new native code; ships today.
- **Cons:**
  - **Licensing:** you are on the `full-gpl` variant. It bundles x264/x265 and is *effectively GPL v3* — a closed-source app that ships it inherits GPL obligations. **This needs a decision from the client before release.** Switching to `ffmpeg_kit_flutter_new_full` (LGPL, no x264) removes x264 and leaves you with `mpeg4`/VideoToolbox only.
  - **Speed on Android:** x264 is software-only in FFmpeg-Kit Android builds (no `h264_mediacodec` *encoder*). A 60 s 1080p transcode takes ~30–90 s on a mid-range device and heats it up.
  - **Binary size:** the full-GPL build adds roughly 30–50 MB per ABI/arch.
  - iOS is fine: `h264_videotoolbox` (hardware) is included in the package.

### Option B — Native hardware encoders (`light_compressor_v2`)
Android `MediaCodec` + `MediaMuxer`, iOS `AVFoundation`. API 24+ / iOS 11+ — both already satisfied (your `minSdk` is Flutter's default ≥24; iOS target is 15.0).
- **Pros:** 5–10× faster, far less heat/battery, no GPL, small binary. Also provides `getMediaInfo()`, `getVideoThumbnail(s)`, target-size/bitrate modes, live progress and cancel.
- **Cons:** no audio-only extraction API → needs ~150 lines of platform-channel code (Android `MediaExtractor`+`MediaMuxer`, iOS `AVAssetExportSession` with `AppleM4A`). Slightly less quality-per-bit than x264 at the same bitrate (irrelevant at these sizes, and you can compensate with +20 % bitrate and still win on speed).

### Option C — Hybrid (**recommended**)
Define one abstraction and swap the engine behind it:

```
abstract class VideoCompressor { Stream<CompressProgress> compress(CompressRequest r); }
  ├─ FfmpegVideoCompressor      // phase 1 — ships now, code already present
  └─ NativeVideoCompressor      // phase 3 — light_compressor_v2, no GPL, hardware
```

- **Phase 1** — ship with FFmpeg (nothing new to integrate, fixes all three requirements immediately), but on iOS use `h264_videotoolbox` so half your users already get hardware speed.
- **Phase 3** — if transcode time, heat, APK size or the GPL question bites, swap `NativeVideoCompressor` in; frames and probe move to `light_compressor_v2`, audio moves to the small platform channel, and FFmpeg can be dropped entirely.

**Raise the GPL question with the client in week 1** — it is the only item here that can force a rewrite late.

---

## 5. Stage-by-stage design

### [1] Probe — `FFprobeKit.getMediaInformation(path)`
Extract: `durationMs`, `width`, `height`, `rotation`, `bitRate`, `codec`, `fps`, `hasAudioStream`, `sizeBytes`.
Everything downstream depends on this — it is what today's code is missing.

**Skip-transcode guard (important):** if `codec == h264 && max(w,h) <= 1280 && bitRate <= 2.5 Mbps`, skip compression entirely and use the original. Re-encoding an already-small file only loses quality.

### [2] Trim (only when needed)
Gallery picks have no duration cap. If `durationMs > 60_000`, either reject with a clear message or offer a trim:
```
-ss 0 -i in.mp4 -t 60 -c copy -movflags +faststart trimmed.mp4     # stream copy, ~instant
```

### [3] Compress
Target ladder (pick by source, and optionally by connectivity):

| Source | Target |
|---|---|
| ≥ 1080p | 720p (long side 1280) |
| 720p | keep 720p, re-encode only if bitrate > 2.5 Mbps |
| ≤ 480p | skip |

```
-i in.mp4
-vf "scale='if(gt(iw,ih),min(1280,iw),-2)':'if(gt(iw,ih),-2,min(1280,ih))'"
-c:v libx264 -crf 24 -preset veryfast -profile:v high -level 4.0 -pix_fmt yuv420p
-r 30 -g 60
-c:a aac -b:a 128k -ac 2 -ar 44100
-movflags +faststart
out.mp4
```
- **CRF 24 + preset veryfast** is the "small but not visibly degraded" sweet spot for product video. CRF 20 if the client rejects 24 after a side-by-side (≈ +60 % size).
- **iOS fast path:** `-c:v h264_videotoolbox -b:v 3500k -realtime 1` (hardware; ~6× faster, ~10 % larger at equal quality).
- `-2` in the scale filter keeps dimensions even (H.264 requirement) and preserves aspect ratio.
- Do **not** pass `-noautorotate`; let FFmpeg bake the rotation in, so the output is upright everywhere.
- `+faststart` moves the moov atom to the front — required for the server/CDN to stream the ad video without a full download.

**Progress:** use `FFmpegKit.executeAsync(cmd, completeCb, logCb, statisticsCb)`; `statistics.getTime()` ÷ `durationMs` gives a real percentage. Keep the `sessionId` and call `FFmpegKit.cancel(sessionId)` on back-press/dispose.

### [4] Frames (the "screenshots")
Run on the **compressed** file (faster decode, same content). N = 8 by default.

Timestamps: `t_i = duration * (i + 0.5) / N` → evenly spaced, never the black first frame, never the tail.

```
for each t_i:  -ss <t_i> -i out.mp4 -frames:v 1 -q:v 2 -vf "scale=1080:-2" frame_%02d.jpg
```
Input-side `-ss` (before `-i`) makes each call a fast seek — 8 calls run in well under a second on a 720p file. This replaces `fps=1 -vframes 6` and removes the broken retry branch entirely.

**Sharpness ranking (cheap trick):** encode all frames at a fixed `-q:v`, then sort by resulting **file size descending** — blurry frames compress smaller. The largest is your default thumbnail suggestion; show the rest in a picker grid.

**Job isolation:** one directory per job, `${tmp}/ad_job_<uuid>/`, deleted on success, failure and cancel; sweep directories older than 24 h at app start.

### [5] Audio
First check `hasAudioStream` (silent clips are common) — skip cleanly and tell the server `hasAudio: false`.

- **Fast path — no re-encode** (phone cameras record AAC, so this almost always applies):
  ```
  -i in.mp4 -vn -c:a copy -movflags +faststart audio.m4a
  ```
  Milliseconds, zero quality loss. Use this when the backend just wants the track.
- **ASR path — if the backend transcribes** (Whisper and friends want 16 kHz mono):
  ```
  -i in.mp4 -vn -ac 1 -ar 16000 -c:a aac -b:a 64k audio.m4a       # ~480 KB / 60 s
  -i in.mp4 -vn -ac 1 -ar 16000 -c:a libopus -b:a 24k audio.ogg   # ~180 KB / 60 s
  ```

**Confirm with backend which one they want** before building — it changes one flag, but the wrong choice means a round trip.

### [6] Upload
- Send: compressed `video`, `images[]` (8 frames + user picks), `audio`, plus `durationMs` / `originalBytes` / `compressedBytes` for analytics.
- Add **real upload progress**: keep `http` (per `PROJECT_RULES.md`) and wrap the multipart `ByteStream` in a counting `StreamTransformer` — no need to introduce Dio.
- Raise the timeout to ~300 s and add 2 retries with backoff on network errors.
- **Phase 3 upgrade:** you already store on Backblaze B2 (`storageBaseUrl`). Move to **pre-signed direct-to-B2 upload + analyze-by-URL** — this takes your app server out of the byte path, allows resumable/chunked upload, and permanently kills the timeout class of bugs.

---

## 6. Code architecture (follows `PROJECT_RULES.md`)

**New — core services**
```
lib/core/services/media/
├── media_job_workspace.dart     // temp dir per job, cleanup + 24h sweep
├── video_probe.dart             // FFprobe → VideoMetadata
├── video_compressor.dart        // abstract VideoCompressor + FfmpegVideoCompressor
├── frame_extractor.dart         // evenly-spaced frames + sharpness ranking
├── audio_extractor.dart         // copy path + ASR path
└── media_pipeline_service.dart  // orchestrates 1→5, Stream<MediaPipelineProgress>, cancel()
```

**New — feature layer**
```
lib/features/create_ad/
├── domain/entities/prepared_media.dart      // videoPath, framePaths, audioPath, metadata, savings
├── data/datasources/create_ad_remote_datasource.dart   // multipart + progress
├── data/repositories/create_ad_repository.dart          // moves HTTP/socket OUT of the bloc
└── presentation/bloc/prepare_media/{bloc,event,state}.dart
```

**Changed**
- `analyze_video_bloc.dart` — delete `_extractFrames`, delete inline HTTP; consume `PreparedMedia`, call the repository, keep socket progress. (Split the socket into a `AnalyzeProgressSocket` service while you are in there.)
- `analyzing_video_screen.dart` — two-phase progress: local prep 0–40 %, server analysis 40–100 %.
- `review_details_screen.dart` — thumbnail picker shows the extracted frames grid first (default = sharpest), with "choose from gallery" kept as a fallback; keeps `ImageUploadService` unchanged.
- `ad_preview_screen.dart` — wire the real Publish buttons through the `_publish()` guard (or delete the dead method and inline the guard), and stop creating a second `AnalyzeVideoBloc`.
- `injection_container.dart` — register `MediaPipelineService`, `CreateAdRepository`, `PrepareMediaBloc`.

**State machine** (`PrepareMediaState`): `Initial → Probing → Trimming? → Compressing(percent) → ExtractingFrames → ExtractingAudio → Ready(PreparedMedia) → Failed(message) | Cancelled`.

---

## 7. UI / UX changes

1. **"Preparing your video" step** between pick and analyze — real percentage, current stage label, a Cancel button, and a small "12 MB → 1.4 MB" savings line (users like seeing it, and it justifies the wait).
2. **Keep the screen awake** during compression (`wakelock_plus`) — iOS suspends background work within seconds, and a locked screen mid-transcode currently means a silent failure.
3. **Thumbnail = frames grid**, sharpest pre-selected. This alone removes a mandatory manual step from the funnel.
4. **Duration cap feedback** for gallery picks over 60 s: offer trim-to-60 s rather than a bare rejection.
5. **Low-storage / low-battery guard**: need roughly `2 × originalSize` free; check before starting and fail early with a clear message.

---

## 8. Backend contract — needs agreement before coding

| Change | Why |
|---|---|
| `POST /buyback/analyze` accepts an `audio` file field | new requirement |
| Confirm audio format: raw `m4a` copy vs 16 kHz mono for ASR | changes one flag; wrong guess = rework |
| Accept `hasAudio`, `durationMs`, `originalBytes`, `compressedBytes` | silent-video handling + analytics |
| Confirm server no longer re-extracts frames | avoid doing the work twice |
| (Phase 3) pre-signed B2 upload + analyze-by-URL | removes the upload timeout class entirely |

---

## 9. Edge cases to handle explicitly

- Rotation metadata (Android portrait recordings) → sideways frames if not baked in.
- HEVC/H.265 source (iPhone default "High Efficiency") → must transcode to H.264 for web playback.
- Silent video → no audio stream; `-c:a copy` would fail hard.
- Variable frame rate (most phones) → `-vsync`/`-r 30` normalisation.
- Very short clips (< 3 s) → N frames must degrade gracefully to `min(N, floor(duration))`.
- Already-small video → skip transcode (guard in [1]).
- `image_picker` on iOS may itself transcode on pick — **measure real input sizes on device before tuning the ladder**, otherwise you will tune against the wrong baseline.
- App backgrounded mid-transcode on iOS → cancel and resume from the pick step rather than hanging.
- 4 GB MP4 ceiling on Android `MediaMuxer` — only relevant if you adopt Option B, and irrelevant at 60 s.

---

## 10. Phasing and estimate

| Phase | Work | Est. |
|---|---|---|
| **0** | GPL decision + audio-format decision with backend | 0.5 d |
| **1** | `MediaPipelineService` (probe → compress → frames → audio), progress UI, cancel, cleanup | 2–3 d |
| **2** | Frames-as-thumbnail UX, repository/datasource refactor out of the BLoC, upload progress + retry, fix bug #9 | 1.5–2 d |
| **3** *(optional)* | Swap in `NativeVideoCompressor` (hardware, non-GPL) and/or direct-to-B2 resumable upload | 2–3 d |

---

## 11. Test plan

- **Device matrix:** low-end Android (API 24–26), mid Android, iPhone (HEVC on), iPad; 1080p30, 4K60, portrait-rotated, silent, 5 s, 61 s.
- **Measure per case:** input size → output size, transcode wall-time, peak temperature/battery, frame correctness (upright, evenly spaced), audio duration matches video duration.
- **Quality gate:** side-by-side of CRF 24 vs original on a phone screen, signed off by the client before the ladder is frozen.
- **Failure paths:** cancel mid-compress, kill the app mid-compress, airplane mode mid-upload, storage full — each must leave no orphaned temp directories.
- **Regression:** publish end-to-end and confirm the ad plays from the CDN with `+faststart` (starts without a full download).

---

## Summary of the recommendation

Fix the pipeline **in place with FFmpeg first** (it is already in the project, so all three client requirements can ship in ~4 days), but write it behind a `VideoCompressor` interface so the engine can be swapped to hardware encoders later. Target 720p / CRF 24 / faststart; extract 8 evenly-spaced sharpness-ranked frames and use them as the thumbnail source; extract audio with a stream copy unless the backend wants 16 kHz mono for transcription. Get the GPL licensing decision and the audio-format decision from the client and the backend team **before** the implementation starts — everything else is contained.
