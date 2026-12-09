#!/bin/bash
# root part: graphics, launcher, java, tools
set -x
B=https://raw.githubusercontent.com/iLondBlocks-t/apk-emulator-test/mc-deb-test
curl -sL $B/gfx.sh -o /tmp/gfx.sh && bash /tmp/gfx.sh
curl -sL $B/fix1.sh -o /tmp/fix1.sh && bash /tmp/fix1.sh
DEBIAN_FRONTEND=noninteractive apt-get install -y ffmpeg openjdk-21-jre xvfb xdotool x11-apps netpbm curl python3 unzip
echo MCPREP-ROOT-DONE
ln -sf /usr/bin/ffmpeg /usr/local/bin/ffmpeg 2>/dev/null || true
echo "FFMPEG $(which ffmpeg) $(ffmpeg -version 2>/dev/null | head -1)"
