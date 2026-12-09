# Skills and tools actually used

| capability | what it is | how it was used |
|---|---|---|
| Scene Engine (tenaxtime/claude-mc-shorts) | Fabric mod + python driver that builds a scene from a JSON plan, drives a real Minecraft client, records with Flashback and exports camera renders | world staging, farm build, mechanics run, replay export |
| Flashback 0.43.6 | in-game replay recorder/exporter | every recording and every camera render |
| Fabric Loader / API | mod loader for MC 26.3 | engine host |
| Iris + Sodium + Complementary Reimagined | shader stack, installed by `scene.py setup --shaders` | installed, NOT used in the final renders (CPU-only runner) |
| ffmpeg (libx264, libass) | encode, cut, burn Arabic subtitles, mix audio | camera clip re-encode, final edit, caption burn-in |
| edge-tts (ar-MA-JamalNeural) | Microsoft neural TTS with word boundaries | Arabic voiceover + word-level subtitle timing |
| Noto Sans Arabic | Arabic typeface with proper shaping | burned captions |
| GitHub Actions ubuntu-latest runner | the only render machine available (no local GPU) | every Minecraft launch, 09:00-11:29 UTC |
| python3 + Pillow | frame inspection, status cards | checking renders are real pictures, not black |
| ffprobe | container/stream truth | duration, fps, resolution, frame counts |

## What was NOT available
- Any GPU. All rendering is llvmpipe (software OpenGL) on a 2-core hosted runner.
- A shader-capable render budget: Complementary Reimagined at 1080x1920 would not finish in the
  time available, so the final video is vanilla lighting. Documented, not hidden.
