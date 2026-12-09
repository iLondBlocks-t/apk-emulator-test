# Changelog - what changed and why

All times UTC, 2026-12-09.

- 01:39 Engine set up on the runner (Java 25, Flashback 0.43.6, shaders, whisper).
- 07:50 Render blocker found: the client crashed on GLX/Vulkan with the default software stack.
- 08:56 Fix: dummy Xorg on :1 + `MESA_GL_VERSION_OVERRIDE=4.6` + unset `VK_ICD_FILENAMES`. Game boots, records, exports.
- 09:14 Fortress resolved at (-352, 288) for seed `iLondAgent`; build and farm plans generated.
- 09:22 First full record (build montage + farm take). No mobs: the engine creates worlds with mob spawning off.
- 09:52 Farm re-record with `gamerule spawn_mobs/spawn_monsters true`: 6 real wither skeleton spawns. Funnel failed because the setup's entity cleanup killed the iron golem bait after summoning it.
- 09:55 Queued: export of the build and farm takes, then a re-record with the bait fix.
- 09:57 First export returned BLACK frames. Cause: cameras were written as absolute world coordinates but the exporter adds the scene origin, putting every camera ~400 blocks away in ungenerated terrain.
- 09:58 Cameras rewritten as origin-relative offsets; low-res probe frame added so a bad render is caught in minutes instead of after a full pass.
- 10:07 Edit chain validated end to end locally (12 Arabic caption pops, VO, music, 1080x1920 30fps).
