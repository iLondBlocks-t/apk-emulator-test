set -x
ID=1796810101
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
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
sed -i 's/\.withSuppressedOutput()//' engine/src/main/java/dev/sceneengine/Director.java
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
mkdir -p engine/plans/skins && cp /tmp/cmd/payload/notch.png engine/plans/skins/
cp /tmp/cmd/payload/build.export.json /tmp/cmd/payload/farm.export.json /tmp/cmd/payload/farm2.export.json /tmp/cmd/payload/farm_plan2.json engine/plans/
mkdir -p /tmp/cmd/files/vid
push_now () {
  OB=/tmp/outbox; mkdir -p "$OB"
  cd "$OB"; git init -q . 2>/dev/null; git config user.email runner@local; git config user.name runner
  rm -rf "out/$ID"; mkdir -p "out/$ID"
  cp /tmp/cmd/out.txt "out/$ID/out.txt" 2>/dev/null
  cp -r /tmp/cmd/files "out/$ID/files" 2>/dev/null || true
  echo "$ID" > done.id
  git add -A; git commit -q -m "partial $ID" || true
  git push -f "https://x-access-token:${PAT}@github.com/${GITHUB_REPOSITORY}" HEAD:refs/heads/wither-out 2>&1 | tail -3
  cd "$SCENE"
}
enc () {
  plan=$1
  for f in engine/out/$plan/*.mp4; do
    [ -e "$f" ] || continue
    b=$(basename "$f" .mp4)
    ffmpeg -v error -y -i "$f" -c:v libx264 -preset veryfast -crf 25 -pix_fmt yuv420p -c:a aac -b:a 96k "/tmp/cmd/files/vid/${plan}_${b}.mp4" 2>&1 | tail -2
  done
  cp engine/out/$plan/smooth.json /tmp/cmd/files/${plan}-smooth.json 2>/dev/null
  cp engine/out/$plan/cameras_used.json /tmp/cmd/files/${plan}-cameras_used.json 2>/dev/null
  ls -la /tmp/cmd/files/vid
}
cp -r engine/out/farm engine/out/farm_v1 2>/dev/null
echo "=== PHASE-B START $(date -u +%H:%M:%S) build+farm_v1 export ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 2400 python3 engine/tools/scene.py run engine/plans/build.export.json engine/plans/farm.export.json --export 2>&1 | tail -30
echo "=== PHASE-B EXPORT END $(date -u +%H:%M:%S) ==="
enc build; enc farm
du -sh /tmp/cmd/files
echo "=== PHASE-B PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== PHASE-D START $(date -u +%H:%M:%S) record farm2 (golem alive) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1800 python3 engine/tools/scene.py run engine/plans/farm_plan2.json --record 2>&1 | tail -30
echo "=== PHASE-D END $(date -u +%H:%M:%S) ==="
cp engine/run/scene-engine/game.log /tmp/cmd/files/farm2-game.log 2>/dev/null
cp engine/out/farm2/log.json /tmp/cmd/files/farm2-log.json 2>/dev/null
grep -E "SKULLS-COUNT" engine/run/scene-engine/game.log | tail -4
python3 - <<'PY'
import json
try:
    d=json.load(open('engine/out/farm2/log.json'))
    e=d.get('entities',{})
    ws={k:len(v['rows']) for k,v in e.items() if k.startswith('wither_skeleton')}
    go={k:len(v['rows']) for k,v in e.items() if 'golem' in k}
    print('WITHER-ROWS', ws)
    print('GOLEM-ROWS', go)
    print('EVENTS', [x for x in d.get('events',[]) if 'atk' in x.get('name','')][:6])
    print('N-ENTITIES', len(e))
except Exception as ex:
    print('LOG-READ-FAIL', ex)
PY
echo "=== PHASE-D PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== PHASE-E START $(date -u +%H:%M:%S) farm2 export ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1500 python3 engine/tools/scene.py run engine/plans/farm2.export.json --export 2>&1 | tail -30
echo "=== PHASE-E END $(date -u +%H:%M:%S) ==="
enc farm2
du -sh /tmp/cmd/files
echo "=== PHASE-E DONE $(date -u +%H:%M:%S) ==="
