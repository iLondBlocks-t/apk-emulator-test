#!/bin/bash
# headless proof boot as RDP user: title screen shot + F3 fps
export DISPLAY=:98
Xvfb :98 -screen 0 1280x720x24 >/dev/null 2>&1 </dev/null &
sleep 2
nohup bash /usr/local/bin/mcboot.sh > $HOME/mc-proof/client.log 2>&1 </dev/null &
for i in $(seq 1 90); do sleep 4; grep -q 'atlas/map_decorations\|Sound engine started' $HOME/mc-proof/client.log && break; done
sleep 15
xdotool key F3
sleep 5
xwd -root -silent | xwdtopnm 2>/dev/null | pnmtopng > $HOME/mc-proof/title.png
grep -m3 -iE "sodium|iris|flashback" $HOME/mc-proof/client.log
echo "--- fabric load line ---"
grep -m1 -E 'Loading [0-9]+ mods' $HOME/mc-proof/client.log
echo "--- loaded mod ids ---"
grep -oE '^\s+- [a-z0-9_+-]+ [0-9]' $HOME/mc-proof/client.log | head -80
echo "--- resolutioncontrol in log ---"
grep -icE 'resolutioncontrol' $HOME/mc-proof/client.log
tail -3 $HOME/mc-proof/client.log
pkill -u $(id -u) -f KnotClient; pkill -u $(id -u) -x java; pkill -u $(id -u) Xvfb; true
