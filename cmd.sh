set -x
ID=1796814188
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
cp /tmp/cmd/payload/build_plan.json /tmp/cmd/payload/farm_plan3.json /tmp/cmd/payload/build.export.json /tmp/cmd/payload/farm3.export.json engine/plans/
mkdir -p /tmp/cmd/files/vid /tmp/cmd/files/frames /tmp/cmd/files/replays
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
    D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f" 2>/dev/null)
    for frac in 0.3 0.65; do
      T=$(python3 -c "print(max(0.0,float('${D:-1}')*$frac))" 2>/dev/null)
      ffmpeg -v error -y -ss "$T" -i "$f" -frames:v 1 -vf scale=405:-1 "/tmp/cmd/files/frames/${plan}_${b}_${frac}.png" 2>&1 | tail -1
    done
    echo "$plan/$b duration=$D bytes=$(stat -c%s "$f")"
  done
  cp engine/out/$plan/smooth.json /tmp/cmd/files/${plan}-smooth.json 2>/dev/null
  cp engine/out/$plan/cameras_used.json /tmp/cmd/files/${plan}-cameras_used.json 2>/dev/null
}
echo "=== Q0 START $(date -u +%H:%M:%S) fresh runner state ==="
ls -la engine/out/ 2>/dev/null; ls -la engine/plans/skins/ 2>/dev/null
echo "=== Q1 build record $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1200 python3 engine/tools/scene.py run engine/plans/build_plan.json --record --retakes 1 2>&1 | grep -vE "^    t=" | tail -20
echo "=== Q1 end $(date -u +%H:%M:%S) ==="
cp engine/out/build/replay.zip /tmp/cmd/files/replays/build_replay.zip 2>/dev/null
cp engine/out/build/log.json /tmp/cmd/files/replays/build_log.json 2>/dev/null
ls -la engine/out/build/ 2>/dev/null
push_now
echo "=== Q2 farm3 record $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1500 python3 engine/tools/scene.py run engine/plans/farm_plan3.json --record --retakes 1 2>&1 | grep -vE "^    t=" | tail -20
echo "=== Q2 end $(date -u +%H:%M:%S) ==="
cp engine/run/scene-engine/game.log /tmp/cmd/files/farm3-game.log 2>/dev/null
grep -E "SKULLS-COUNT" /tmp/cmd/files/farm3-game.log | tail -4
cp engine/out/farm3/replay.zip /tmp/cmd/files/replays/farm3_replay.zip 2>/dev/null
cp engine/out/farm3/log.json /tmp/cmd/files/replays/farm3_log.json 2>/dev/null
python3 - <<'PY'
import json
try:
    d=json.load(open('engine/out/farm3/log.json'))
    e=d.get('entities',{})
    ws={k:len(v['rows']) for k,v in e.items() if k.startswith('wither_skeleton')}
    go={k:len(v['rows']) for k,v in e.items() if 'golem' in k}
    print('WITHER-ROWS', ws)
    print('GOLEM-ROWS', go)
    print('ATK', [x for x in d.get('events',[]) if 'atk' in x.get('name','')][:8])
    print('N-ENTITIES', len(e))
except Exception as ex:
    print('LOG-READ-FAIL', ex)
PY
push_now
echo "=== Q3 exports $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1800 python3 engine/tools/scene.py run engine/plans/build.export.json engine/plans/farm3.export.json --export 2>&1 | grep -vE "^    t=" | tail -30
echo "=== Q3 end $(date -u +%H:%M:%S) ==="
enc build; enc farm3
du -sh /tmp/cmd/files; ls -la /tmp/cmd/files/frames
push_now
echo "=== ALL DONE $(date -u +%H:%M:%S) ==="
