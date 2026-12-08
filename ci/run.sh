#!/bin/bash
set -ex
cd mc
export DISPLAY=:99
Xvfb :99 -screen 0 854x480x24 &
sleep 2
LIBGL_ALWAYS_SOFTWARE=1 java -Xmx4G -Xms512m \
  -Djava.library.path=$PWD/natives -Djna.tmpdir=$PWD/natives \
  -Dfabric.gameJarPath=$PWD/client.jar \
  -cp "$(cat cp-fabric.txt)" \
  net.fabricmc.loader.impl.launch.knot.KnotClient \
  --username LondOffline --version 1.21.11 \
  --gameDir $PWD --assetsDir $PWD/assets --assetIndex 29 \
  --accessToken 0 --uuid 00000000-0000-0000-0000-000000000001 \
  --userType legacy --versionType release > client.log 2>&1 &
CP=$!
for i in $(seq 1 30); do sleep 4; grep -q 'atlas/map_decorations' client.log && break; done
sleep 3
xdotool mousemove 428 448 click 1
sleep 3
xdotool mousemove 428 236 click 1
sleep 3
xdotool mousemove 428 452 click 1
sleep 3
xdotool mousemove 320 452 click 1
for i in $(seq 1 45); do sleep 4; grep -q 'Preparing spawn area: 100' client.log && break; done
sleep 25
xdotool key F3
sleep 3
mkdir -p ../out
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > ../out/mc-fps.png
grep -m1 sodium client.log; grep -m1 'atlas/map_decorations' client.log
tail -5 client.log
kill $CP
