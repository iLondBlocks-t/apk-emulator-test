set -x
pgrep -x Xorg >/dev/null || { sudo Xorg :1 -config /tmp/dummy.conf > /tmp/xorg.log 2>&1 & sleep 6; }
echo "=== GLX visuals on :1 (first 25 lines) ==="
DISPLAY=:1 glxinfo -t 2>/dev/null | head -25
echo "=== sRGB/stereo visual check ==="
DISPLAY=:1 glxinfo -t 2>/dev/null | awk 'NR>2 && ($0 ~ /sRGB/ || $0 ~ / 1  /)' | head -8
echo "=== lavapipe search ==="
apt-cache search lavapipe 2>/dev/null; apt-cache search vulkan | grep -i -E "mesa|lavapipe|sw" | head -5
dpkg -L mesa-vulkan-drivers 2>/dev/null | grep -i icd
echo "=== retry game on :1 without VK override ==="
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
cp /tmp/cmd/payload/probeA.json engine/plans/
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 700 python3 engine/tools/scene.py run engine/plans/probeA.json 2>&1 | tail -10
grep -E "PROBE-SEED|fortress|soul_sand" engine/run/scene-engine/game.log | tail -6
grep -i -E "backend|glx|error" engine/run/scene-engine/game.log | tail -6
mkdir -p /tmp/cmd/files; cp engine/run/scene-engine/game.log /tmp/cmd/files/retry-game.log 2>/dev/null
