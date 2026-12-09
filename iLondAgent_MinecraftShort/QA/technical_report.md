# Technical report

Produced 2026-12-09 14:39 UTC on a GitHub Actions
`ubuntu-latest` runner with software OpenGL (llvmpipe). No GPU was available at any point.

## Final file
| property | value |
|---|---|
| file | FINAL/FINAL_iLondAgent_WitherFarm_Short.mp4 |
| duration | 58.97 s |
| resolution | 1080x1920 |
| frame rate | 30/1 |
| video codec | h264 |
| audio codec | aac |
| size | 14.6 MB |
| bitrate | 1981 kbps |

Target was 1080x1920, 30 fps, H.264, 55-60 s. Duration and format meet it.

## How it was made
1. Scene Engine staged a real nether world (seed `iLondAgent`, structures on) and built the farm
   block by block at the fortress found at (-352, 288).
2. Flashback recorded the build pass and the mechanics pass as replays (kept in
   FLASHBACK/original_recordings).
3. The engine exported the shots from those replays, 1080x1920 at 30 fps. Build shots use fixed
   cameras. The four farm shots use the engine's "frame" cameras, which compute the camera path
   from where the two wither skeletons actually were in the log, so the shot follows the real mobs.
4. Clips were cut to the voiceover's word timings, the Arabic captions burned in with libass,
   and the music bed mixed under the voiceover.

## Known limits, stated plainly
- **Shaders: not in the final video.** Iris, Sodium and Complementary Reimagined are installed on
  the render machine, but every render ran with shaders off. On a CPU-only runner the shader pass
  would not finish in the available window. The brief asked for this to be documented rather than
  faked, and it is.
- **Rendering is software.** llvmpipe means the footage is lower-detail than a GPU render would be
  (no fancy lighting), but it is real game output, frame for frame.
- **The music is a synthesised drone** generated for this video, not a licensed track.
- **The 131 skulls/hour figure is not ours.** It is attributed on screen to the published test of
  this design; our own measured numbers are in FARM/mechanics_validation.md.

## Render timings (measured)
- Build pass recording: ~6 min of wall time for a 620-tick scene.
- Mechanics pass (the take used): 2800 ticks, recorded in about 8 min of wall time.
- Camera export: build montage, 6 cameras, 38 s of scene, about 3 min including game boot.
- Camera export: farm shots, 4 frame cameras, 38 s of scene, about 3 min including game boot.
- Final cut and encode: 43 s on one CPU at preset veryfast.

## v2 revision (2026-12-09): ElevenLabs voice + Rooyin Arabic pixel font
- Voiceover replaced: ElevenLabs "Abdullah - Dramatic Bass" (Arabic, Modern Standard, male),
  generated in Lond's account, model Eleven Multilingual v2, language override Arabic.
- Audio route: the app serves the take as an in-page blob, so the original MP3 was not
  obtainable; the audio here is a 160 kbps Opus capture of playback re-encoded to MP3, then
  fitted to the cut with a 1.24x tempo change. Second-generation encode; see
  QA/v2_voice_and_font.md.
- Captions rebuilt in Rooyin Free (SIL OFL 1.1, LICENSES/OFL-RooyinFree.txt), 53 pops,
  1-3 words, RTL, joining verified on rendered frames.
- Word timings: local Whisper pass on the final audio, aligned back to the script text.
- Footage, clip order and grade unchanged; clip lengths re-fitted to the new narration.
- Output: FINAL/FINAL_iLondAgent_WitherFarm_v2_elevenlabs.mp4, 59.80 s, 1080x1920, 30 fps,
  H.264 + AAC, 14.5 MB.
