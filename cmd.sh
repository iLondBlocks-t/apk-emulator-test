set -x
SCENE=$(find /home/runner/work -maxdepth 4 -type d -name scene | head -1); cd "$SCENE" || exit 1
find engine/out -type f | head -20
ls -la engine/out/probeA/ 2>/dev/null
mkdir -p /tmp/cmd/files
for f in engine/out/probeA/*; do
  sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -lt 40000000 ]; then cp "$f" /tmp/cmd/files/ 2>/dev/null; fi
done
head -c 3000 engine/out/probeA/log.json 2>/dev/null
