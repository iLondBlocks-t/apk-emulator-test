# Build coordinates (real, as executed in the recording)

Seed `iLondAgent`, dimension `the_nether`, structures on. Nearest nether fortress to the origin
resolved at (-352, 288); the other two candidates from the locate probe were (1072, 1328) and
(-1424, 1424). All numbers below are the commands the engine actually ran (see
`PROJECT/farm_build.json` and the recorded `log.json`), not a plan on paper.

## Spawn platform
- Clear volume x -367..-338, y 64..76, z 273..302.
- Platform: 30x30 of `minecraft:nether_bricks` at y 63 (x -367..-338, z 273..302).
- Why nether bricks: wither skeletons only spawn on nether brick inside a fortress piece.
- Storage chests at (-353..-352, 63, 287..288).

## Lure
- Iron golem summoned at (-352.5, 64, 287.5), persistence required.
- Cage of iron bars around it (2x2 interior, corner posts to y 67) so it cannot reach or be reached.
- The golem is the bait: wither skeletons path toward it from the platform.

## Funnel
- Stone brick stairs at y 64, z 291, facing south.
- Nether portal x -354..-351, y 65..67, z 292 (axis x), obsidian floor at y 64.
- Mobs walk up the stairs and step into the portal, which sends them to the overworld corridor.

## AFK room
- Nether-side portal at x -349, y 191..192, z 287..288 (axis z).
- Player stands at (-351.5, 191, 286.5): 127 blocks above the platform.
- That height keeps the platform inside the 128-block spawn sphere and pushes most of the
  fortress outside it, so spawns land on our bricks instead of the fortress.

## Overworld kill corridor
- Origin (-2816, 190, 2304) = 8x the nether coordinates, as the portals link.
- 3 wide, 11 long stone brick corridor with a roof, cobweb rows at z+3..z+5 to slow arrivals.
- The player enters through the AFK-room portal during the collect phase and kills with a
  netherite sword with Looting III.

## Turtle eggs
- Four single eggs at (-364, 65, 276), (-364, 65, 300), (-340, 65, 276), (-340, 65, 300).
- They pull zombified piglins away from the funnel lane.
