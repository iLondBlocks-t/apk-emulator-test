#!/usr/bin/env bash
# polls branch "cmd" (files: id, cmd.sh); runs cmd.sh; pushes results to branch "out"
T0=$(cat t0); BOOT=$(( $(date +%s)-T0 ))
WS=$(pwd)
URL="https://github.com/${GITHUB_REPOSITORY}.git"
H=$(git config --get http.https://github.com/.extraheader)
g(){ git -c user.name=agent -c user.email=agent@local -c "http.extraheader=$H" "$@"; }
rm -rf /tmp/outrepo; mkdir /tmp/outrepo; cd /tmp/outrepo; git init -q -b out
publish(){ git add -A; g commit -qm "$1"; g push -qf "$URL" out; }
mkdir ready; echo "emulator ready ${BOOT}s after job step start; $(date -u +%T)" > ready/note.txt
adb shell getprop ro.product.cpu.abilist >> ready/note.txt
adb shell cat /proc/meminfo | head -1 >> ready/note.txt
publish ready
cd "$WS"
P=com.mojang.minecraftrp; D=/sdcard/games/com.mojang/minecraftpe
mkdir -p /tmp/outrepo/boot; L=/tmp/outrepo/boot/log.txt
st(){ echo "$(date -u +%T) $*" >> $L; (cd /tmp/outrepo; publish boot) ; }
st "install start"; timeout 90 adb install -r /tmp/a.apk </dev/null >> $L 2>&1; st "install rc=$?"
adb shell mkdir -p $D </dev/null
printf 'mp_username:iLondAgent\n' > /tmp/options.txt; printf '1:Genisys:144.217.64.5:6837\n' > /tmp/external_servers.txt
adb push /tmp/options.txt $D/options.txt </dev/null >> $L 2>&1; adb push /tmp/external_servers.txt $D/external_servers.txt </dev/null >> $L 2>&1
adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 </dev/null >/dev/null 2>&1; sleep 18
adb shell input tap 297 184 </dev/null; sleep 4; adb shell input tap 200 95 </dev/null; sleep 15
adb shell input tap 575 20 </dev/null; sleep 4
adb exec-out screencap -p > /tmp/outrepo/boot/world.png </dev/null; st "join attempted"
LAST=""; END=$(( $(date +%s)+19500 ))
while [ $(date +%s) -lt $END ]; do
  g fetch -q "$URL" cmd:refs/remotes/cmdb 2>/dev/null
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
