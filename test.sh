#!/usr/bin/env bash
mkdir -p out; P=com.mojang.minecraftrp
adb shell getprop ro.product.cpu.abilist | tee out/summary.txt
SZ=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1); W=${SZ%x*}; H=${SZ#*x}; echo "screen $SZ" | tee -a out/summary.txt
tap(){ adb shell input tap $(( W*$1/1000 )) $(( H*$2/1000 )); }
shot(){ adb exec-out screencap -p > out/b$B-$1.png; }
while read B URL SHA; do
  U=$(curl -sL "$URL" | grep -o 'https://download[^"]*' | head -1)
  curl -sL "$U" -o a.apk; echo "$SHA  a.apk" | sha256sum -c - | tee -a out/summary.txt || continue
  adb uninstall $P >/dev/null 2>&1
  adb install -r a.apk 2>&1 | tee -a out/summary.txt
  adb logcat -c
  adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 30; shot 1menu
  tap 464 575; sleep 6; shot 2afterplay
  tap 500 500; sleep 6; shot 3next
  tap 500 500; sleep 25; shot 4world
  adb shell pidof $P | tee -a out/summary.txt
  adb logcat -d > out/logcat$B.txt
  grep -iE 'FATAL|UnsatisfiedLink|SIGSEGV' out/logcat$B.txt | head -5 | tee -a out/summary.txt
  adb shell am force-stop $P
done < builds.txt
exit 0
