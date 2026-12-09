# Factual accuracy - claim by claim

Every claim in the voiceover, checked against what we measured or against the published design.
Where we did not measure something, the script attributes it to the published test instead.

| # | claim (Arabic line) | status | evidence |
|---|---|---|---|
| 1 | turn the nether fortress into a skull factory | concept | the build is in the recording |
| 2 | wither skeletons chase the golem, the cage forces them through the portal | design intent | golem bait is in the build; the funnel run is described in FARM/mechanics_validation.md |
| 3 | platform of nether bricks inside the fortress, mob type depends on position and block | verified | platform built at y 63 inside the fortress bounding box; 6 wither skeletons spawned on it (take 1 log) |
| 4 | 30x30 platform, pillars every 3 blocks, golem cage in the middle | verified | build commands: x -367..-338, z 273..302, cage at (-352.5, 64, 287.5) |
| 5 | the golem is the bait, they see it through the bars and climb the stairs to the portal | design | stairs at z 291, portal x -354..-351 y 65..67 z 292 |
| 6 | turtle eggs in the corners pull zombified piglins off the lane | design | 4 eggs placed at the platform corners |
| 7 | the portal sends them to a closed corridor in the overworld while you wait above the nether roof | verified geometry | corridor at (-2816, 190, 2304); AFK spot at y 191, above the bedrock roof |
| 8 | 127 blocks above the platform keeps the platform in spawn range and most of the fortress out | verified | player at y 191, platform at y 63; spawns landed on the platform |
| 9 | when you want skulls you step through your portal and kill them with Looting III | verified loadout | netherite sword with Looting III given by command in the take |
| 10 | skull drops only from your own kill, 2.5% base and 5.5% with Looting III | game rule | vanilla drop rates for player kills; not measured by us |
| 11 | a published test of this build reached about 131 skulls per hour | attributed, not claimed | the line names it as a published test; our own measured figure is in FARM/mechanics_validation.md |
| 12 | the secret is mechanics, not build strength | framing | - |

## What we did NOT claim
- We do not claim a skull-per-hour rate of our own.
- We do not claim shaders.
- We do not claim the funnel delivered kills unless FARM/mechanics_validation.md records it.
