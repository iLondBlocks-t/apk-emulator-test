#!/usr/bin/env bash
mkdir -p out; P=com.mojang.minecraftrp
adb shell getprop ro.product.cpu.abilist </dev/null | tee out/summary.txt
SZ=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1); W=${SZ%x*}; H=${SZ#*x}; echo "screen $SZ" | tee -a out/summary.txt
tap(){ adb shell input tap $1 $2 </dev/null; }
shot(){ adb exec-out screencap -p </dev/null > out/b$B-$1.png; }
while read -u 3 B URL SHA; do
  U=$(curl -sL "$URL" | grep -o 'https://download[^"]*' | head -1)
  curl -sL "$U" -o a.apk </dev/null; echo "$SHA  a.apk" | sha256sum -c - | tee -a out/summary.txt || continue
  adb uninstall $P >/dev/null 2>&1
  adb install -r a.apk </dev/null 2>&1 | tee -a out/summary.txt
  adb logcat -c
  adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 30; shot 1menu
  tap 297 184; sleep 6; shot 2afterplay
  tap 560 25; sleep 6; shot 3new
  tap 297 290; sleep 6; shot 4a
  tap 297 160; sleep 6; shot 5b
  tap 297 290; sleep 40; shot 6c
  tap 40 30; sleep 3; shot 7d
  adb shell pidof $P | tee -a out/summary.txt
  adb logcat -d > out/logcat$B.txt
  grep -iE 'FATAL|UnsatisfiedLink|SIGSEGV' out/logcat$B.txt | head -5 | tee -a out/summary.txt
  adb shell am force-stop $P
done 3< builds.txt
exit 0
