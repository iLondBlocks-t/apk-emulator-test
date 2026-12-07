#!/usr/bin/env bash
mkdir -p out; P=com.mojang.minecraftrp; D=/sdcard/games/com.mojang/minecraftpe
tap(){ adb shell input tap $1 $2 </dev/null; }
shot(){ adb exec-out screencap -p </dev/null > out/$1.png; }
while read -u 3 B URL SHA; do
  U=$(curl -sL "$URL" | grep -o 'https://download[^"]*' | head -1)
  curl -sL "$U" -o a.apk </dev/null; echo "$SHA  a.apk" | sha256sum -c -
  adb install -r a.apk </dev/null
  adb shell mkdir -p $D </dev/null
  printf 'mp_username:iLondAgent\n' > options.txt
  printf '1:Genisys:144.217.64.5:6837\n' > external_servers.txt
  adb push options.txt $D/options.txt; adb push external_servers.txt $D/external_servers.txt
  adb logcat -c
  adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 30; shot 1menu
  tap 297 184; sleep 6; shot 2play
  tap 200 95; sleep 20; shot 3join20
  tap 575 20; sleep 4; shot 4closed
  sleep 6; shot 5world
  tap 320 160; sleep 3; shot 6tap
  adb logcat -d > out/logcat.txt
  adb shell cat $D/options.txt </dev/null | head -5
  adb shell ls $D </dev/null
done 3< builds.txt
exit 0
