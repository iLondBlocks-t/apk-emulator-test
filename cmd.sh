#!/bin/bash
set -x
cd /home/runner/work/apk-emulator-test/apk-emulator-test
git fetch -q origin blob2:refs/remotes/origin/blob2
git show origin/blob2:b149.enc > /tmp/b149f.enc; git show origin/blob2:k.enc > /tmp/k.enc
openssl pkeyutl -decrypt -inkey /tmp/rsa.pem -in /tmp/k.enc -out /tmp/k.txt
openssl enc -d -aes-256-cbc -pbkdf2 -pass file:/tmp/k.txt -in /tmp/b149f.enc -out /tmp/b149.apk
md5sum /tmp/b149.apk
rm -f /tmp/b149f.enc /tmp/k.txt /tmp/k.enc
adb install -r -d /tmp/b149.apk </dev/null 2>&1 | tail -1
adb shell pm grant com.mojang.minecraftrp android.permission.RECORD_AUDIO </dev/null
adb shell am force-stop com.mojang.minecraftrp </dev/null
adb logcat -c </dev/null
adb shell "monkey -p com.mojang.minecraftrp -c android.intent.category.LAUNCHER 1" >/dev/null 2>&1
sleep 13
adb shell input tap 298 160
sleep 3
adb shell input tap 270 158
sleep 12
adb shell input swipe 367 16 368 16 150
sleep 2
adb shell input swipe 302 172 303 172 150
sleep 1
adb exec-out screencap -p > u1.png
sleep 1
adb exec-out screencap -p > u2.png
adb logcat -d | grep -i 'offset check\|dance\|duplicate library' | tail -25
