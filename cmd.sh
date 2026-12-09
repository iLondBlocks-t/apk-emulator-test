set -x
ID=1796823427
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
  BR="wither-res-${ID}-${PUSHN}"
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
echo "=== H0 clean $(date -u +%H:%M:%S) ==="
pkill -f 'engine/tools/scene.py' 2>/dev/null; pkill -f 'net.fabricmc' 2>/dev/null; pkill -f 'flashback' 2>/dev/null
sleep 5
rm -f "$SCENE/engine/run/.game-lock" "$SCENE/engine/run/scene-engine/game.pid"
echo "=== H0b glxinfo $(date -u +%H:%M:%S) ==="
DISPLAY=:1 glxinfo -B 2>&1 | head -20
mkdir -p engine/plans/skins && cp /tmp/cmd/payload/notch.png engine/plans/skins/
sed -i 's/\.withSuppressedOutput()//' engine/src/main/java/dev/sceneengine/Director.java
sed -i 's/"wide": ("Actor",/"wide": ("iLondAgent",/' engine/tools/scene.py
cp /tmp/cmd/payload/build.export.json engine/plans/
mkdir -p engine/out/build
cp /tmp/cmd/payload/build_replay.zip engine/out/build/replay.zip
cp /tmp/cmd/payload/build_log.json engine/out/build/log.json
ls -la engine/out/build/
echo "=== H1 preview $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 400 python3 engine/tools/scene.py run engine/plans/build.export.json --preview > /tmp/prev.log 2>&1; echo "prev_rc=$?"
tail -25 /tmp/prev.log
GL="$SCENE/engine/run/scene-engine/game.log"
grep -cE "Failed to create backend|matching GLX visual" "$GL" 2>/dev/null
tail -20 "$GL" 2>/dev/null
cp "$GL" /tmp/cmd/files/diag/game1.log 2>/dev/null
cp /tmp/prev.log /tmp/cmd/files/diag/prev.log 2>/dev/null
ls -la engine/out/build/preview 2>/dev/null | head -20
cp -r engine/out/build/preview /tmp/cmd/files/preview 2>/dev/null
timeout 60 env -u VK_ICD_FILENAMES DISPLAY=:1 python3 engine/tools/scene.py stop >/dev/null 2>&1 || true
sleep 3
echo "=== H1 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== H2 real export $(date -u +%H:%M:%S) ==="
env -u VK_ICD_FILENAMES DISPLAY=:1 MESA_GL_VERSION_OVERRIDE=4.6 timeout 900 python3 engine/tools/scene.py run engine/plans/build.export.json --export > /tmp/exp-build.log 2>&1; echo "exp_rc=$?"
tail -25 /tmp/exp-build.log
tail -25 "$GL" 2>/dev/null
cp "$GL" /tmp/cmd/files/diag/game2.log 2>/dev/null
cp /tmp/exp-build.log /tmp/cmd/files/diag/exp.log 2>/dev/null
timeout 60 env -u VK_ICD_FILENAMES DISPLAY=:1 python3 engine/tools/scene.py stop >/dev/null 2>&1 || true
ls -la engine/out/build/ 2>/dev/null | head -20
enc build
du -sh /tmp/cmd/files
ls -la /tmp/cmd/files/frames /tmp/cmd/files/vid 2>/dev/null
echo "=== H2 PUSH $(date -u +%H:%M:%S) ==="
push_now
echo "=== ALL DONE $(date -u +%H:%M:%S) ==="
