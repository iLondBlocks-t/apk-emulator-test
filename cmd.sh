set -x
ID=1796816039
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
echo "=== R0 START $(date -u +%H:%M:%S) restore build replay from the results branch ==="
mkdir -p engine/out/build
git fetch "$REPO_URL" wither-out -q 2>&1 | tail -2
git show FETCH_HEAD:out/1796814188/files/replays/build_replay.zip > engine/out/build/replay.zip
git show FETCH_HEAD:out/1796814188/files/replays/build_log.json > engine/out/build/log.json
ls -la engine/out/build/
echo "=== R1 export build $(date -u +%H:%M:%S) ==="
timeout 900 python3 engine/tools/scene.py run engine/plans/build.export.json --export > /tmp/exp-build.log 2>&1; echo "rc=$?"
tail -18 /tmp/exp-build.log
python3 engine/tools/scene.py stop > /dev/null 2>&1 || true
ls -la engine/out/build/ | head -20
enc build
du -sh /tmp/cmd/files; ls -la /tmp/cmd/files/frames
echo "=== R1 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== R2 record farm3 $(date -u +%H:%M:%S) ==="
timeout 2400 python3 engine/tools/scene.py run engine/plans/farm_plan3.json --record --retakes 1 > /tmp/rec-farm3.log 2>&1; echo "rc=$?"
tail -15 /tmp/rec-farm3.log
python3 engine/tools/scene.py stop > /dev/null 2>&1 || true
grep -E "SKULLS-COUNT" /tmp/rec-farm3.log | tail -4
cp engine/out/farm3/replay.zip /tmp/cmd/files/replays/farm3_replay.zip 2>/dev/null
cp engine/out/farm3/log.json /tmp/cmd/files/replays/farm3_log.json 2>/dev/null
python3 - <<'PY'
import json
try:
    d=json.load(open('engine/out/farm3/log.json'))
    e=d.get('entities',{})
    print('WITHER-ROWS',{k:len(v['rows']) for k,v in e.items() if k.startswith('wither_skeleton')})
    print('GOLEM-ROWS',{k:len(v['rows']) for k,v in e.items() if 'golem' in k})
    print('ATK',[x for x in d.get('events',[]) if 'atk' in x.get('name','')][:8])
except Exception as ex:
    print('LOG-READ-FAIL',ex)
PY
echo "=== R2 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== R3 export farm3 $(date -u +%H:%M:%S) ==="
timeout 1200 python3 engine/tools/scene.py run engine/plans/farm3.export.json --export > /tmp/exp-farm3.log 2>&1; echo "rc=$?"
tail -18 /tmp/exp-farm3.log
enc farm3
du -sh /tmp/cmd/files; ls -la /tmp/cmd/files/frames
echo "=== ALL DONE $(date -u +%H:%M:%S) ==="
