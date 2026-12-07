#!/usr/bin/env bash
mkdir -p out; T=$1; T0=$(cat t0); now(){ echo $(( $(date +%s) - T0 )); }
echo "emulator booted at +$(now)s since job step start" | tee out/summary.txt
adb shell getprop ro.product.cpu.abilist | tee -a out/summary.txt
adb shell getprop ro.build.version.release | tee -a out/summary.txt
adb install -r apk/app.apk 2>&1 | tee -a out/summary.txt
echo "install done at +$(now)s" | tee -a out/summary.txt
adb logcat -c
adb shell monkey -p com.mojang.minecraftrp -c android.intent.category.LAUNCHER 1 2>&1 | tee -a out/summary.txt
sleep 25
adb exec-out screencap -p > out/screen-$T.png
echo "screenshot at +$(now)s" | tee -a out/summary.txt
adb shell pidof com.mojang.minecraftrp | tee -a out/summary.txt
adb logcat -d > out/logcat.txt; grep -iE 'FATAL|libminecraftpe|UnsatisfiedLink|ABI|dlopen|replay' out/logcat.txt | head -40 | tee -a out/summary.txt
exit 0
