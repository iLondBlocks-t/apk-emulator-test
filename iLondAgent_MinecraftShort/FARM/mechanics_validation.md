# Mechanics validation - what the game actually did

Nothing in this file is estimated. Every row comes from the engine's own `log.json` for the take
(camera-independent, written by the mod from the server thread) or from the game log.

## Take 1 - cmd 1796808701 (spawn rules ON, no bait)

World: seed `iLondAgent`, nether, fortress at (-352, 288), platform built exactly as in
`build_coordinates.md`. Take length 5900 ticks. Log: `farm-log.json` (14 MB, kept in the runner
outbox and summarised here).

### Verified: wither skeletons spawn on the platform
271 zombified piglins and 6 blazes also spawned, so the spawn rules and the mob AI are
genuinely live at 127 blocks from the player.

| entity | first tick | last tick | spawn position | last position | samples |
|---|---|---|---|---|---|
| wither_skeleton#1 | 682 | 756 | -342.5, 64.0, 277.5 | -340.1, 64.0, 275.1 | 75 |
| wither_skeleton#2 | 682 | 1292 | -342.5, 64.0, 278.5 | -339.8, 64.0, 284.2 | 611 |
| wither_skeleton#3 | 1811 | 3220 | -359.5, 64.0, 297.5 | -359.5, 64.0, 297.5 | 1410 |
| wither_skeleton#4 | 1811 | 1962 | -356.5, 64.0, 294.5 | -358.5, 64.0, 300.9 | 152 |
| wither_skeleton#5 | 3072 | 4325 | -347.5, 73.0, 269.5 | -347.5, 73.0, 269.5 | 1254 |
| wither_skeleton#6 | 3072 | 3796 | -345.5, 73.0, 266.5 | -345.5, 73.0, 266.5 | 725 |

Six wither skeletons, all inside the fortress bounding box, all standing on the nether brick
platform (y 64) except #5 and #6, which spawned on a fortress ledge at y 73.

### Not verified in this take: the funnel and the kill
- Skull counter: `SKULLS-COUNT: 0` (twice, t=5850 and t=5854).
- All 15 sword swings from t=5060 to t=5780 reported `nothing in range`.
- Skeletons #1 and #4 moved a few blocks after spawning and then stood still; #2 walked ~5 blocks
  and stopped; #3, #5 and #6 never moved at all.

### Root cause (found, fixed for take 2)
The scene setup ends with a cleanup command
`kill @e[type=!player,x=-352,y=69,z=288,distance=..90]`, and it ran *after*
`summon minecraft:iron_golem -352.5 64 287.5`. The cleanup deleted our own bait. With no golem
there was nothing for the skeletons to path toward, which is exactly the frozen behaviour above.
`log.json` has no `iron_golem` rows at all, which confirms it.

This is a bug in my scene script, not in the farm design. The fix for take 2 moves the cleanup
ahead of the build and the summon, so the golem survives the whole take.

### What this means for the video
The claim "wither skeletons spawn on a nether brick platform inside a fortress" is measured, not
copied from a guide. The claim "the funnel delivers them to the kill corridor and they drop
skulls" is **not** established by take 1 and will only be stated if take 2 shows it.

## Take 2 - the take used in the video (bait fix in)

Two runners recorded this take independently; the one used for the picture is the take whose log is
kept as `FLASHBACK/original_recordings/mechanics_pass_log.json`. Take length 2800 ticks.

| entity | first tick | last tick | samples |
|---|---|---|---|
| iron_golem#1 | 0 | 2800 | 2801 |
| wither_skeleton#1 | 795 | 1581 | 787 |
| wither_skeleton#2 | 795 | 1449 | 655 |
| wither_skeleton#3-#6 | 2755 | 2758 | 2-3 each |

### Verified in this take
- The iron golem bait survived the whole take (2801 rows, tick 0 to 2800). The take 1 bug is fixed.
- Two wither skeletons spawned on the platform at tick 795 and stayed in the fortress area for about
  650 ticks (33 seconds of scene). They are the two you see in the finished video.

### Still not verified
- The funnel: the skeletons did not walk the route to the portal on camera.
- The kill: all 15 sword swings between tick 2060 and 2690 reported `nothing in range`, and no skull
  was collected. `SKULLS-COUNT` is zero.
- The four skeletons that appeared at tick 2755 lived 2-3 ticks and are not usable footage.

So the video shows real wither skeletons standing in the real farm, and it does not show a kill,
a skull drop, or a measured rate. None of those three is claimed anywhere in the video.
