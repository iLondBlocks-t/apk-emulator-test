#!/bin/bash
set -x
mkdir -p ../../shots
export LIBGL_ALWAYS_SOFTWARE=1
# boot the dev client detached on its own X display
Xvfb :91 -screen 0 854x480x24 &
XV=$!
sleep 2
DISPLAY=:91 ./gradlew --console=plain runClient -Pusername=LondOffline > boot.log 2>&1 &
GPID=$!
# wait for title screen (atlas bake is the same marker as vanilla)
for i in $(seq 1 60); do sleep 5; grep -q 'atlas/map_decorations' boot.log && break; done
sleep 5
export DISPLAY=:91
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > ../../shots/01-title.png
# enter a world: Singleplayer -> Create New World -> Create
xdotool mousemove 428 236 click 1
sleep 3
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > ../../shots/02-singleplayer.png
xdotool mousemove 428 452 click 1
sleep 3
xdotool mousemove 320 452 click 1
for i in $(seq 1 40); do sleep 5; grep -q 'Preparing spawn area: 100' boot.log && break; done
sleep 15
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > ../../shots/03-inworld.png
# pause menu (Flashback adds its button here)
xdotool key Escape
sleep 3
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > ../../shots/04-pause.png
tail -20 boot.log
kill $GPID $XV 2>/dev/null
