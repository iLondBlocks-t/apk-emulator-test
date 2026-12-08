#!/bin/bash
set -x
mkdir -p ../../shots
export LIBGL_ALWAYS_SOFTWARE=1
# the engine's build wraps runClient in its own xvfb-run when DISPLAY is unset - let it
./gradlew --console=plain runClient -Pusername=LondOffline > boot.log 2>&1 &
GPID=$!
for i in $(seq 1 90); do sleep 5; grep -q 'atlas/map_decorations' boot.log && break; done
sleep 8
# reuse the xvfb-run auth cookie (its display is cookie-protected)
XAUTH=$(ls -dt /tmp/xvfb-run.* 2>/dev/null | head -1)/Xauthority
[ -f "$XAUTH" ] && export XAUTHORITY="$XAUTH"
echo "XAUTHORITY=$XAUTHORITY"
# find the display the game actually rendered on
BEST=""; BSZ=0
for s in /tmp/.X11-unix/X*; do
  D=":${s##*X}"
  xwd -display "$D" -root -silent > /tmp/try.xwd 2>/dev/null || continue
  SZ=$(stat -c%s /tmp/try.xwd 2>/dev/null || echo 0)
  if [ "$SZ" -gt "$BSZ" ]; then BSZ=$SZ; BEST="$D"; fi
done
echo "best display: $BEST ($BSZ bytes)"
export DISPLAY="$BEST"
shot(){ xwd -root -silent > /tmp/s.xwd 2>/dev/null; xwdtopnm /tmp/s.xwd 2>/dev/null | pnmtopng > "../../shots/$1" 2>/dev/null; }
shot 01-title.png
xdotool mousemove 428 236 click 1
sleep 3
shot 02-singleplayer.png
xdotool mousemove 428 452 click 1
sleep 3
xdotool mousemove 320 452 click 1
for i in $(seq 1 40); do sleep 5; grep -q 'Preparing spawn area: 100' boot.log && break; done
sleep 15
shot 03-inworld.png
xdotool key Escape
sleep 3
shot 04-pause.png
tail -20 boot.log
kill $GPID 2>/dev/null
