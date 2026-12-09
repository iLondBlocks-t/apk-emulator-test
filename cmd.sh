set -x
ID=1796825040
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
mkdir -p /tmp/cmd/files/vid /tmp/cmd/files/frames /tmp/cmd/files/diag
PUSHN=0
RANDOM=$$
push_now () {
  PUSHN=$((PUSHN+1))
  OB=/tmp/outbox; mkdir -p "$OB"; cd "$OB"
  [ -d .git ] || git init -q .
  git config user.email runner@local; git config user.name runner
  rm -rf out; mkdir -p "out/$ID"
  sed -E 's#x-access-token:[^@]+@#x-access-token:REDACTED@#g' /tmp/cmd/out.txt > "out/$ID/out.txt" 2>/dev/null
  cp -r /tmp/cmd/files "out/$ID/files" 2>/dev/null || true
  echo "$ID" > done.id
  git add -A; git commit -q -m "res $ID $PUSHN" || true
  echo "PUSH-SIZE $(du -sh /tmp/outbox | cut -f1)"
  set +x
  BR="wither-res-${ID}-${PUSHN}-${RANDOM}"
  git push -f "https://x-access-token:${PAT}@github.com/${GITHUB_REPOSITORY}" "HEAD:refs/heads/$BR" > /tmp/push.log 2>&1
  echo "PUSH-RC=$?"
  sed -E 's#x-access-token:[^@]+@#x-access-token:REDACTED@#g' /tmp/push.log | tail -8
  git ls-remote "https://x-access-token:${PAT}@github.com/${GITHUB_REPOSITORY}" "refs/heads/$BR" | sed -E 's#x-access-token:[^@]+@#REDACTED@#g' | head -2
  git push -f "https://x-access-token:${PAT}@github.com/${GITHUB_REPOSITORY}" HEAD:refs/heads/wither-out > /tmp/push2.log 2>&1
  echo "PUSH2-RC=$?"
  sed -E 's#x-access-token:[^@]+@#x-access-token:REDACTED@#g' /tmp/push2.log | tail -8
  set -x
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
echo "=== F0 clean $(date -u +%H:%M:%S) ==="
pkill -f 'engine/tools/scene.py' 2>/dev/null; pkill -f 'net.fabricmc' 2>/dev/null; pkill -f 'flashback' 2>/dev/null
sleep 5
rm -f "$SCENE/engine/run/.game-lock" "$SCENE/engine/run/scene-engine/game.pid"
mkdir -p engine/plans/skins && cp /tmp/cmd/payload/notch.png engine/plans/skins/
sed -i 's/\.withSuppressedOutput()//' engine/src/main/java/dev/sceneengine/Director.java
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
cp /tmp/cmd/payload/farm_plan3.json /tmp/cmd/payload/farm3.export.json engine/plans/
mkdir -p /tmp/cmd/files/vid /tmp/cmd/files/frames /tmp/cmd/files/replays /tmp/cmd/files/diag
echo "=== F1 record farm3 $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 1500 python3 engine/tools/scene.py run engine/plans/farm_plan3.json --record --retakes 1 > /tmp/rec-farm3.log 2>&1; echo "rec_rc=$?"
tail -25 /tmp/rec-farm3.log
GL="$SCENE/engine/run/scene-engine/game.log"
grep -E "SKULLS-COUNT" /tmp/rec-farm3.log | tail -4
cp /tmp/rec-farm3.log /tmp/cmd/files/diag/rec-farm3.log 2>/dev/null
cp "$GL" /tmp/cmd/files/diag/game-farm.log 2>/dev/null
cp engine/out/farm3/replay.zip /tmp/cmd/files/replays/farm3_replay.zip 2>/dev/null
cp engine/out/farm3/log.json /tmp/cmd/files/replays/farm3_log.json 2>/dev/null
ls -la /tmp/cmd/files/replays 2>/dev/null
python3 - <<'PY2'
import json
try:
    d=json.load(open('engine/out/farm3/log.json'))
    e=d.get('entities',{})
    print('WITHER-ROWS',{k:len(v['rows']) for k,v in e.items() if k.startswith('wither_skeleton')})
    print('GOLEM-ROWS',{k:len(v['rows']) for k,v in e.items() if 'golem' in k})
    print('ATK-COUNT',len([x for x in d.get('events',[]) if 'atk' in x.get('name','')]))
    print('ATK-SAMPLE',[x for x in d.get('events',[]) if 'atk' in x.get('name','')][:6])
except Exception as ex:
    print('LOG-READ-FAIL',ex)
PY2
timeout 60 env -u VK_ICD_FILENAMES DISPLAY=:1 python3 engine/tools/scene.py stop >/dev/null 2>&1 || true
sleep 3
echo "=== F1 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== F2 export farm3 $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 900 python3 engine/tools/scene.py run engine/plans/farm3.export.json --export > /tmp/exp-farm3.log 2>&1; echo "exp_rc=$?"
tail -25 /tmp/exp-farm3.log
cp /tmp/exp-farm3.log /tmp/cmd/files/diag/exp-farm3.log 2>/dev/null
timeout 60 env -u VK_ICD_FILENAMES DISPLAY=:1 python3 engine/tools/scene.py stop >/dev/null 2>&1 || true
ls -la engine/out/farm3/ 2>/dev/null | head -20
enc farm3
du -sh /tmp/cmd/files
ls -la /tmp/cmd/files/frames /tmp/cmd/files/vid 2>/dev/null
echo "=== F2 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== ALL DONE $(date -u +%H:%M:%S) ==="
