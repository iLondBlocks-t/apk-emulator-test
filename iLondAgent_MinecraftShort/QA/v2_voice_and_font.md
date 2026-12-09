# v2 revision: ElevenLabs voice + Arabic pixel-font captions

Date: 2026-12-09. Requested by Lond: use an ElevenLabs voice (a man, Arabic) instead of the
previous Edge TTS voice, and use a Minecraft-style Arabic font for the captions.

## Voice
- Engine: ElevenLabs, generated in Lond's own account through the signed-in web app.
- Voice: "Abdullah - Dramatic Bass" (Arabic, Modern Standard, male), already saved in the account.
- Model: Eleven Multilingual v2. Language override: Arabic. Output: MP3 44.1 kHz 128 kbps.
- Script: unchanged from v1, the same 12 lines.
- Speed: the app's maximum setting (1.2x), then a 1.24x tempo change in ffmpeg to fit the
  55-60 s target. The read is brisk.

### Known limitation, stated plainly
ElevenLabs hands the generated audio to the web app as an in-page blob. The page cannot fetch
that blob (the browser blocks blob: fetches), and the app's own Download button saves to the
hosted browser's disk, not to this project. The original MP3 was therefore not obtained. The
audio in this cut is a capture of the playback stream at 160 kbps Opus, re-encoded to MP3.
It is clean, but it is a second-generation encode, not ElevenLabs' original file. Getting the
original requires an ElevenLabs API key; the vault holds two account logins and no API key.

## Font
- Rooyin Free (Regular + Bold), an Arabic/Persian pixel font by Mohammad Darvishi (Fontiran).
- Licence: SIL Open Font License 1.1. Full text: LICENSES/OFL-RooyinFree.txt.
- Source: https://github.com/MohamadDarvishi/Rooyin (Fonts/Font Family/RooyinFree-Regular.ttf).
- "Rooyin" is a Reserved Font Name. The font is used unmodified and not renamed.
- Alternatives checked: Handjet (OFL) shapes Arabic correctly but is thinner and less
  Minecraft-like; the Minecraft "Arabic Vanilla-Style" resource pack is CC-BY-NC-4.0
  (non-commercial), so it was not used; Mojang's own font files are not shipped.

## Captions
- 53 pops, 1-3 words each, right to left, Arabic joining verified on rendered frames
  (QA/frames/v2_caption_t21.png, QA/frames/v2_caption_crop_t21.png).
- Style: RooyinFree, size 92, white, 5 px black outline, 2 px shadow, centred at y=1270
  on a 1080x1920 canvas.
- Timing method: word timings come from a local Whisper pass (faster-whisper "small") over the
  final mixed audio, then the transcript is aligned back to the script's exact words with
  difflib (156 detected words aligned to 161 script tokens). The displayed text is the script;
  the timings are the ASR pass. Every word is timed to when it is spoken; this is not
  frame-accurate lip sync.
- Not verified: the audio was never heard. It was checked by transcribing it back and
  comparing the transcript to the script.

## Footage
Unchanged: the same 12 clips, same order, same colour grade
(eq=brightness=0.08:contrast=1.06:saturation=1.15). Only the per-clip lengths changed, to
follow the new narration.

## Output
FINAL/FINAL_iLondAgent_WitherFarm_v2_elevenlabs.mp4 - 59.80 s, 1080x1920, 30 fps,
H.264 + AAC, 14.5 MB.
