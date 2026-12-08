#!/usr/bin/env bash
# polls branch "cmd2" (files: id, cmd.sh); runs cmd.sh; pushes results to branch "out"
T0=$(cat t0); BOOT=$(( $(date +%s)-T0 ))
WS=$(pwd)
URL="https://github.com/${GITHUB_REPOSITORY}.git"
H=$(git config --get http.https://github.com/.extraheader)
g(){ git -c user.name=agent -c user.email=agent@local -c "http.extraheader=$H" "$@"; }
rm -rf /tmp/outrepo; mkdir /tmp/outrepo; cd /tmp/outrepo; git init -q -b out2
publish(){ git add -A; g commit -qm "$1"; g push -qf "$URL" out2; }
mkdir ready; echo "emulator ready ${BOOT}s after job step start; $(date -u +%T)" > ready/note.txt
adb shell getprop ro.product.cpu.abilist >> ready/note.txt
adb shell cat /proc/meminfo | head -1 >> ready/note.txt
publish ready
cd "$WS"
P=com.mojang.minecraftrp; L=/tmp/outrepo/boot.txt
LAST=""; END=$(( $(date +%s)+19500 ))
while [ $(date +%s) -lt $END ]; do
  g fetch -q "$URL" +cmd2:refs/remotes/cmdb 2>/dev/null
  ID=$(git show refs/remotes/cmdb:id 2>/dev/null)
  if [ -n "$ID" ] && [ "$ID" != "$LAST" ]; then
    LAST=$ID; S=$(date +%s.%N)
    git show refs/remotes/cmdb:cmd.sh > /tmp/run.sh
    D=/tmp/outrepo/$ID; mkdir -p $D; export OUT=$D
    ( cd $D; timeout -k 3 150 bash /tmp/run.sh ) > $D/output.txt 2>&1 </dev/null
    echo "agent runtime $(echo "$(date +%s.%N)-$S" | bc)s" >> $D/output.txt
    cd /tmp/outrepo; publish $ID; cd "$WS"
  fi
  sleep 2
done
exit 0
