set -x
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1)
echo "SCENE=$SCENE"; cd "$SCENE" || exit 1
vulkaninfo --summary 2>&1 | grep -E "deviceName|apiVersion|GPU id" | head -6
cp /tmp/cmd/payload/probeA.json engine/plans/
cp /tmp/cmd/payload/gen_farm_plan.py /tmp/cmd/payload/pick_and_gen.py /tmp/cmd/
mkdir -p engine/plans/skins && cp /tmp/cmd/payload/notch.png engine/plans/skins/
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
grep -n 'USERNAMES =' engine/tools/scene.py
echo "=== STAGE 1: locate ==="
xvfb-run -a -s "-screen 0 1280x720x24" timeout 1500 python3 engine/tools/scene.py run engine/plans/probeA.json 2>&1 | tail -15
grep -E "PROBE-SEED|fortress|soul_sand" engine/run/scene-engine/game.log | tail -10
echo "=== STAGE 2: generate plans ==="
python3 /tmp/cmd/pick_and_gen.py || exit 1
cp /tmp/cmd/plans/build_plan.json /tmp/cmd/plans/farm_plan.json engine/plans/
head -c 400 engine/plans/farm_plan.json
echo "=== STAGE 3: build + verify + record ==="
xvfb-run -a -s "-screen 0 1280x720x24" timeout 2400 python3 engine/tools/scene.py run engine/plans/build_plan.json engine/plans/farm_plan.json --record 2>&1 | tail -30
mkdir -p /tmp/cmd/files
cp engine/run/scene-engine/game.log /tmp/cmd/files/farm-game.log 2>/dev/null
for f in $(find engine -name "log.json" 2>/dev/null | head -4); do cp "$f" "/tmp/cmd/files/$(basename $(dirname $f))-log.json" 2>/dev/null; done
grep -E "SKULLS-COUNT" engine/run/scene-engine/game.log | tail -6
ls engine/out/ 2>/dev/null
