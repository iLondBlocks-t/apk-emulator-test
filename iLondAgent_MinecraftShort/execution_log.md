# Execution log

Times UTC, 2026-12-09. Every line is something that actually ran or actually failed.

- 01:34 production starts, brief read from the user's messages
- 01:39 engine setup on the runner: Java 25, Fabric for MC 26.3, Flashback 0.43.6, Iris/Sodium/Complementary, whisper model
- 02:00-06:40 world/fortress probes; several runner jobs lost or cancelled; result channel rebuilt (outbox repo, force push)
- 07:50 render blocker: client crashes at startup on GLX/Vulkan under software rendering
- 08:56 fix: dummy Xorg on :1 + MESA_GL_VERSION_OVERRIDE=4.6 + unset VK_ICD_FILENAMES; game boots, records, exports
- 09:14 fortress resolved at (-352, 288) for seed iLondAgent; build + farm plans generated
- 09:22 first full record (build 620 ticks, farm 5900 ticks) - no mobs, because the engine creates worlds with spawning off
- 09:31 re-record with gamerule spawn_mobs/spawn_monsters true
- 09:52 take 1 result: 6 real wither skeletons spawned; funnel failed, skull count 0; cause: setup cleanup killed the golem bait after summoning it
- 09:55 cmd with 4 phases pushed: export build, export farm take 1, re-record with bait fix, export again
- 09:57 first export returned BLACK frames (cameras were absolute coordinates, exporter adds the scene origin)
- 09:58 cameras rewritten as origin-relative offsets; low-res probe added to catch a bad render in minutes
- 10:07 edit chain validated locally: 12 Arabic caption pops, VO, music, 1080x1920 30 fps, 59.0 s
- 10:28 the bait-fix re-record hit its 30 minute cap; the command hung on an open log pipe and freed at the outer timeout
- 10:50 camera-fix probe + build render started on the runner
