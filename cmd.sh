set -x
pgrep -x Xorg >/dev/null || { sudo Xorg :1 -config /tmp/dummy.conf > /tmp/xorg.log 2>&1 & sleep 6; }
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
sed -i 's/\.withSuppressedOutput()//' engine/src/main/java/dev/sceneengine/Director.java
grep -n "createCommandSourceStack" engine/src/main/java/dev/sceneengine/Director.java
cp /tmp/cmd/payload/probeA.json engine/plans/
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 900 python3 engine/tools/scene.py run engine/plans/probeA.json 2>&1 | tail -8
grep -E "fortress is at|soul_sand_valley is at|nearest" engine/run/scene-engine/game.log | tail -10
mkdir -p /tmp/cmd/files; cp engine/run/scene-engine/game.log /tmp/cmd/files/coords-game.log 2>/dev/null
