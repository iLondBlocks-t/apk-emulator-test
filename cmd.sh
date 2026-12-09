set -x
ls /usr/share/vulkan/icd.d/ 2>/dev/null
sudo apt-get install -y -qq xserver-xorg-core xserver-xorg-video-dummy 2>&1 | tail -2
cat > /tmp/dummy.conf <<'EOC'
Section "Device"
  Identifier "d"
  Driver "dummy"
  VideoRam 256000
EndSection
Section "Monitor"
  Identifier "m"
  HorizSync 5-1000
  VertRefresh 5-1000
EndSection
Section "Screen"
  Identifier "s"
  Device "d"
  Monitor "m"
  DefaultDepth 24
  SubSection "Display"
    Depth 24
    Modes "1920x1080"
  EndSubSection
EndSection
EOC
sudo Xorg :1 -config /tmp/dummy.conf > /tmp/xorg.log 2>&1 &
sleep 6
DISPLAY=:1 glxinfo -B 2>&1 | head -14
DISPLAY=:1 vulkaninfo --summary 2>&1 | head -14
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
cp /tmp/cmd/payload/probeA.json engine/plans/
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
DISPLAY=:1 timeout 900 python3 engine/tools/scene.py run engine/plans/probeA.json 2>&1 | tail -12
grep -E "PROBE-SEED|fortress|soul_sand" engine/run/scene-engine/game.log | tail -8
mkdir -p /tmp/cmd/files; cp engine/run/scene-engine/game.log /tmp/cmd/files/xorg-game.log 2>/dev/null
