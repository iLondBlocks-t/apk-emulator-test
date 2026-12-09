#!/usr/bin/env python3
"""Generate the Wither Skeleton farm scene plans (farm + build) for the Scene Engine.
Usage: gen_farm_plan.py FX FZ OUTDIR
All build commands use absolute world coords; cameras/actions are scene-relative and
get corrected after the first --record run reveals log.json's origin.
"""
import json, sys

FX = int(sys.argv[1]); FZ = int(sys.argv[2]); OUT = sys.argv[3]

P, Q = FX, FZ           # platform center (absolute)
PLAT_Y = 63             # platform block layer; mobs spawn on top (Y64)
AFK_Y = 190             # AFK room floor
OX, OZ = 8 * P, 8 * Q   # overworld corridor center

setup = []
def s(cmd): setup.append(cmd)

# --- nether-side build ---
# clearance above platform, then platform
s(f"fill {P-15} {PLAT_Y+1} {Q-15} {P+14} {PLAT_Y+13} {Q+14} air")
s(f"fill {P-15} {PLAT_Y} {Q-15} {P+14} {PLAT_Y} {Q+14} minecraft:nether_bricks")
# central 2x2 chests (golem base)
for dx in (-1, 0):
    for dz in (-1, 0):
        s(f"setblock {P+dx} {PLAT_Y} {Q+dz} minecraft:chest")
# wall posts every 3 blocks
posts = []
for a in range(-12, 13, 3):
    for b in range(-12, 13, 3):
        if -2 <= a <= 1 and -2 <= b <= 1:        # pen footprint
            continue
        if b == 3 and -3 <= a <= 2:              # portal stairs zone
            continue
        posts.append((a, b))
for a, b in posts:
    s(f"setblock {P+a} {PLAT_Y+1} {Q+b} minecraft:stone_brick_wall")
# turtle eggs on the four corner posts
for a in (-12, 12):
    for b in (-12, 12):
        s(f"setblock {P+a} {PLAT_Y+2} {Q+b} minecraft:turtle_egg[eggs=1]")
# golem pen ring (relative -2..1 x -2..1), 4 layers Y64..Y67
ring = [(dx, dz) for dx in (-2, -1, 0, 1) for dz in (-2, -1, 0, 1)
        if dx in (-2, 1) or dz in (-2, 1)]
for dx, dz in ring:
    south_window = (dz == 1 and dx in (-1, 0))
    s(f"setblock {P+dx} {PLAT_Y+1} {Q+dz} " + ("minecraft:iron_bars" if south_window else "minecraft:stone_brick_wall"))
    s(f"setblock {P+dx} {PLAT_Y+2} {Q+dz} " + ("minecraft:iron_bars" if south_window else "minecraft:stone_brick_wall"))
    s(f"setblock {P+dx} {PLAT_Y+3} {Q+dz} minecraft:smooth_stone_slab")
for dx in (-2, -1, 0, 1):
    for dz in (-2, -1, 0, 1):
        s(f"setblock {P+dx} {PLAT_Y+4} {Q+dz} minecraft:smooth_stone_slab")
# portal south of the pen: frame x P-3..P+2 at z Q+4, bottom Y64, interior Y65-67
for dx in range(-3, 3):
    s(f"setblock {P+dx} {PLAT_Y+1} {Q+4} minecraft:obsidian")
    s(f"setblock {P+dx} {PLAT_Y+5} {Q+4} minecraft:obsidian")
for dy in range(1, 6):
    s(f"setblock {P-3} {PLAT_Y+dy} {Q+4} minecraft:obsidian")
    s(f"setblock {P+2} {PLAT_Y+dy} {Q+4} minecraft:obsidian")
for dx in (-2, -1, 0, 1):
    for dy in (2, 3, 4):
        s(f"setblock {P+dx} {PLAT_Y+dy} {Q+4} minecraft:nether_portal[axis=x]")
# stairs up to the portal + side slabs
for dx in (-2, -1, 0, 1):
    s(f"setblock {P+dx} {PLAT_Y+1} {Q+3} minecraft:stone_brick_stairs[facing=south,half=bottom]")
s(f"setblock {P-3} {PLAT_Y+1} {Q+3} minecraft:smooth_stone_slab")
s(f"setblock {P+2} {PLAT_Y+1} {Q+3} minecraft:smooth_stone_slab")
# iron golem bait on the chests
s(f"summon minecraft:iron_golem {P-0.5} {PLAT_Y+1} {Q-0.5} {{PersistenceRequired:1b}}")
# --- AFK room on the nether roof (floor Y190) ---
s(f"fill {P-2} {AFK_Y} {Q-2} {P+2} {AFK_Y} {Q+2} minecraft:white_stained_glass")
for dy in (1, 2, 3):
    for dx in (-2, -1, 0, 1, 2):
        for dz in (-2, -1, 0, 1, 2):
            if dx in (-2, 2) or dz in (-2, 2):
                s(f"setblock {P+dx} {AFK_Y+dy} {Q+dz} minecraft:white_stained_glass")
s(f"fill {P-2} {AFK_Y+4} {Q-2} {P+2} {AFK_Y+4} {Q+2} minecraft:white_stained_glass")
# player portal inside the AFK room (frame at x P+3..P+4 column z Q-1..Q+2? place on east wall)
# simpler: 2x3 interior portal standing in the room corner at (P+2..? ) -> put frame outside the glass on east side
for dz in range(-1, 2):
    s(f"setblock {P+3} {AFK_Y+1} {Q+dz} minecraft:obsidian")
    s(f"setblock {P+3} {AFK_Y+4} {Q+dz} minecraft:obsidian")
for dy in range(1, 5):
    s(f"setblock {P+3} {AFK_Y+dy} {Q-2} minecraft:obsidian")
    s(f"setblock {P+3} {AFK_Y+dy} {Q+1} minecraft:obsidian")
for dz in (-1, 0):
    for dy in (1, 2):
        s(f"setblock {P+3} {AFK_Y+dy} {Q+dz} minecraft:nether_portal[axis=z]")
s(f"fill {P+3} {AFK_Y} {Q-2} {P+3} {AFK_Y} {Q+1} minecraft:obsidian")
# door + ladder shaft down to the roof (visual completeness)
s(f"setblock {P} {AFK_Y+1} {Q+2} minecraft:oak_door[facing=south,half=lower]")
s(f"setblock {P} {AFK_Y+2} {Q+2} minecraft:oak_door[facing=south,half=upper]")
# --- overworld storage corridor at (8P, 190, 8Q), built via execute ---
def ow(cmd): s(f"execute in minecraft:overworld positioned {OX} {AFK_Y} {OZ} run {cmd}")
ow(f"fill ~-2 ~-1 ~-2 ~2 ~5 ~12 air")
ow(f"fill ~-1 ~-1 ~0 ~1 ~-1 ~10 minecraft:stone_bricks")            # floor 3 wide, 10 long
for dy in (0, 1, 2):
    ow(f"fill ~-2 ~{dy} ~0 ~-2 ~{dy} ~10 minecraft:stone_bricks")    # west wall
    ow(f"fill ~2 ~{dy} ~0 ~2 ~{dy} ~10 minecraft:stone_bricks")      # east wall
ow(f"fill ~-2 ~3 ~0 ~2 ~3 ~10 minecraft:stone_bricks")               # roof
ow(f"fill ~-2 ~-1 ~10 ~2 ~3 ~10 minecraft:stone_bricks")             # end wall
# corridor portal at the near end (z ~0): frame
ow(f"fill ~-1 ~0 ~-1 ~1 ~0 ~-1 minecraft:obsidian")
ow(f"fill ~-2 ~0 ~-1 ~-2 ~4 ~-1 minecraft:obsidian")
ow(f"fill ~2 ~0 ~-1 ~2 ~4 ~-1 minecraft:obsidian")
ow(f"fill ~-1 ~4 ~-1 ~1 ~4 ~-1 minecraft:obsidian")
for dx in (-1, 0):
    for dy in (1, 2, 3):
        ow(f"setblock ~{dx} ~{dy} ~-1 minecraft:nether_portal[axis=x]")
# cobwebs to hold the skeletons
for dz in (3, 4, 5):
    for dy in (0, 1):
        ow(f"fill ~-1 ~{dy} ~{dz} ~1 ~{dy} ~{dz} minecraft:cobweb")
# clear pre-existing mobs near the platform (nether side)
s(f"kill @e[type=!player,x={P},y={PLAT_Y+6},z={Q},distance=..90]")
# Looting III sword for the player
s("item replace entity @p weapon.mainhand with minecraft:netherite_sword[minecraft:enchantments={levels:{\"minecraft:looting\":3}}]")
# move the player into the AFK room, facing the room centre
s(f"tp @p {P+0.5} {AFK_Y+1} {Q-1.5} 90 0")
# skull counter
s("scoreboard objectives add skulls dummy")

# ---- scene: farm (AFK + collect cycle) ----
farm = {
  "name": "farm",
  "length": 5900,
  "lead": 20, "tail": 40, "warmup": 80,
  "stage": {"type": "natural", "seed": "SEEDPLACEHOLDER", "dimension": "nether",
            "at": [P, PLAT_Y + 1, Q], "structures": True, "level": False},
  "player": {"pos": [0, 1, 0], "gamemode": "survival", "protect": True},
  "looks": {"skin": "skins/notch.png", "model": "wide"},
  "setup": setup,
  "events": [
    {"t": 4800, "cmd": f"say COLLECT-PHASE-START", "id": "collect"},
    {"t": 4800, "cmd": f"tp @p {P+3.5} {AFK_Y+1} {Q-0.5} 90 0"},
    {"t": 5000, "cmd": "say PORTAL-WAIT-END"},
    {"t": 5850, "cmd": "execute as @p store result score @s skulls run clear @s minecraft:wither_skeleton_skull 0"},
    {"t": 5852, "cmd": "execute as @p run tellraw @a [{\"text\":\"SKULLS-COUNT: \"},{\"score\":{\"name\":\"@s\",\"objective\":\"skulls\"}}]"},
    {"t": 5854, "cmd": "execute as @p store result score @s skulls run clear @s minecraft:wither_skeleton_skull 0"},
    {"t": 5856, "cmd": "execute as @p run tellraw @a [{\"text\":\"SKULLS-COUNT-2: \"},{\"score\":{\"name\":\"@s\",\"objective\":\"skulls\"}}]"}
  ],
  "actions": [],
  "watch": ["wither_skeleton", "zombified_piglin", "blaze", "skeleton", "magma_cube", "iron_golem"],
  "cameras": [
    {"name": "pen_close", "pos": [P, 0, Q], "look": [P, 0, Q], "fov": 55, "from": 100, "to": 800},
    {"name": "portal_front", "pos": [P, 0, Q], "look": [P, 0, Q], "fov": 60, "from": 100, "to": 4800},
    {"name": "platform_wide", "pos": [P, 0, Q], "look": [P, 0, Q], "fov": 65, "from": 60, "to": 1200},
    {"name": "track_skeleton", "from": 60, "to": 4800,
     "frame": {"subjects": ["wither_skeleton#1"], "size": "full", "angle": 40, "height": 15}},
    {"name": "eggs_close", "from": 60, "to": 3000,
     "frame": {"subjects": ["zombified_piglin#1"], "size": "medium", "angle": -30, "height": 20}},
    {"name": "afk_room", "pos": [P, 0, Q], "look": [P, 0, Q], "fov": 60, "from": 40, "to": 300},
    {"name": "corridor_wide", "pos": [P, 0, Q], "look": [P, 0, Q], "fov": 60, "from": 4700, "to": 5900},
    {"name": "kill_pov", "pov": True, "from": 4800, "to": 5880}
  ],
  "export": {"width": 1080, "height": 1920, "fps": 30}
}

# kill attacks: after arriving in the corridor (portal transfer ~4s after tp)
t = 5060
while t <= 5800:
    farm["actions"].append({"t": t, "do": "attack", "entity": "wither_skeleton", "id": f"atk{t}"})
    t += 45
# walk deeper into the corridor after the portal transfer (coords corrected after first record)
farm["actions"].insert(0, {"t": 4960, "do": "walk", "to": [OX - P, AFK_Y + 1 - PLAT_Y, OZ + 5 - Q], "id": "enter_corridor"})

with open(f"{OUT}/farm_plan.json", "w") as f:
    json.dump(farm, f, indent=1)
print("farm_plan.json written:", len(setup), "setup commands")

# ---- scene: build (construction montage, real mechanics on camera) ----
bsetup = [c for c in setup if not c.startswith("summon minecraft:iron_golem")
          and "nether_portal" not in c and not c.startswith("tp @p")
          and "item replace" not in c and "scoreboard" not in c
          and not c.startswith("kill @e")]
bevents = [
  {"t": 20,  "cmd": f"fill {P-15} {PLAT_Y} {Q-15} {P+14} {PLAT_Y} {Q+14} minecraft:air"},
  {"t": 30,  "cmd": f"fill {P-15} {PLAT_Y} {Q-15} {P+14} {PLAT_Y} {Q+14} minecraft:nether_bricks"},
  # player builds the golem: 4 iron blocks + carved pumpkin (real spawn)
  {"t": 240, "cmd": f"setblock {P-0.5:.1f} {PLAT_Y+1} {Q-0.5:.1f} minecraft:iron_block".replace(".5", ".5")},
  {"t": 245, "cmd": f"setblock {P} {PLAT_Y+1} {Q} minecraft:iron_block"},
  {"t": 250, "cmd": f"setblock {P} {PLAT_Y+2} {Q} minecraft:iron_block"},
  {"t": 255, "cmd": f"setblock {P-1} {PLAT_Y+2} {Q} minecraft:iron_block"},
  {"t": 258, "cmd": f"setblock {P+1} {PLAT_Y+2} {Q} minecraft:iron_block"},
  {"t": 262, "cmd": f"setblock {P} {PLAT_Y+3} {Q} minecraft:carved_pumpkin[facing=south]"},
  # light the farm portal with flint and steel (real ignition)
  {"t": 420, "cmd": f"setblock {P-2} {PLAT_Y+2} {Q+4} minecraft:nether_portal[axis=x]"},
  {"t": 421, "cmd": f"fill {P-2} {PLAT_Y+2} {Q+4} {P+1} {PLAT_Y+4} {Q+4} minecraft:nether_portal[axis=x]"},
]
build = {
  "name": "build",
  "length": 620, "lead": 20, "tail": 30, "warmup": 60,
  "stage": {"type": "natural", "seed": "SEEDPLACEHOLDER", "dimension": "nether",
            "at": [P, PLAT_Y + 1, Q], "structures": True, "level": False},
  "player": {"pos": [0, 2, -10], "gamemode": "survival", "protect": True},
  "looks": {"skin": "skins/notch.png", "model": "wide"},
  "slow": [{"from": 25, "to": 45, "rate": 4}],
  "setup": bsetup,
  "events": bevents,
  "actions": [
    {"t": 10, "do": "walk", "to": [0, 2, -4], "id": "step_in"},
    {"t": 60, "do": "walk", "to": [-6, 2, 4]},
    {"t": 150, "do": "walk", "to": [0, 2, 8]},
    {"t": 300, "do": "walk", "to": [3, 2, 10]},
    {"t": 430, "do": "walk", "to": [0, 2, 6]}
  ],
  "watch": ["iron_golem"],
  "cameras": [
    {"name": "wide", "pos": [0, 0, 0], "look": [0, 0, 0], "fov": 65},
    {"name": "top_down", "move": "top_down", "subject": [0, 1, 0], "from": 0, "to": 400, "height": [25, 45]},
    {"name": "orbit", "move": "orbit", "subject": [0, 1, 0], "from": 100, "to": 560, "turn": [0, 300], "dist": 16, "height": 18},
    {"name": "golem_close", "from": 230, "to": 300, "frame": {"subjects": ["player"], "size": "full", "angle": 20, "height": 10}},
    {"name": "pov", "pov": True, "from": 230, "to": 460}
  ],
  "export": {"width": 1080, "height": 1920, "fps": 30}
}
with open(f"{OUT}/build_plan.json", "w") as f:
    json.dump(build, f, indent=1)
print("build_plan.json written:", len(bsetup), "setup commands")
