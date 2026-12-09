set -x
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1)
echo "SCENE=$SCENE"; cd "$SCENE" || exit 1
cp /tmp/cmd/payload/probe*.json engine/plans/
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
grep -n 'USERNAMES =' engine/tools/scene.py
xvfb-run -a -s "-screen 0 1280x720x24" python3 engine/tools/scene.py run engine/plans/probe1.json engine/plans/probe2.json engine/plans/probe3.json engine/plans/probe4.json --record --keep-open 2>&1 | tail -25
python3 engine/tools/scene.py status || true
mkdir -p /tmp/cmd/files
cp engine/run/scene-engine/game.log /tmp/cmd/files/probe-game.log 2>/dev/null
grep -E 'PROBE-SEED|nearest|fortress|soul_sand' engine/run/scene-engine/game.log | tail -30
ls engine/out/
