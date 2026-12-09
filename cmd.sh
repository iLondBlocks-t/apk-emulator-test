set -x
sudo apt-get install -y -qq xserver-xorg-core xserver-xorg-video-dummy 2>&1 | tail -1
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
pgrep -x Xorg >/dev/null || { sudo Xorg :1 -config /tmp/dummy.conf > /tmp/xorg.log 2>&1 & sleep 6; }
DISPLAY=:1 glxinfo -B 2>&1 | grep -E "Device|core profile" | head -3
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
sed -i 's/\.withSuppressedOutput()//' engine/src/main/java/dev/sceneengine/Director.java
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
mkdir -p engine/plans/skins && cp /tmp/cmd/payload/notch.png engine/plans/skins/
cp /tmp/cmd/payload/farm_plan.json /tmp/cmd/payload/build_plan.json engine/plans/
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 2700 python3 engine/tools/scene.py run engine/plans/build_plan.json engine/plans/farm_plan.json --record 2>&1 | tail -40
mkdir -p /tmp/cmd/files
cp engine/run/scene-engine/game.log /tmp/cmd/files/farm-game.log 2>/dev/null
for f in $(find engine -name "log.json" 2>/dev/null | head -6); do cp "$f" "/tmp/cmd/files/$(basename $(dirname $f))-log.json" 2>/dev/null; done
grep -E "SKULLS-COUNT|COLLECT-PHASE" engine/run/scene-engine/game.log | tail -6
ls -la engine/out/*/ 2>/dev/null | head -40
