#!/bin/bash
# Official Minecraft launcher install on Ubuntu 24.04 (verified repack fix)
set -x
cd /tmp
wget -q https://launcher.mojang.com/download/Minecraft.deb
dpkg-deb -R Minecraft.deb mcfixed
sed -i -E 's/libasound2([ ,]|$)/libasound2t64\1/; s/libatk1.0-0([ ,])/libatk1.0-0t64\1/; s/libatk-bridge2.0-0([ ,])/libatk-bridge2.0-0t64\1/; s/libatspi2.0-0([ ,])/libatspi2.0-0t64\1/; s/libcups2([ ,])/libcups2t64\1/; s/libglib2.0-0([ ,])/libglib2.0-0t64/; s/libgtk-3-0([ ,])/libgtk-3-0t64\1/; s/libgdk-pixbuf2.0-0/libgdk-pixbuf-2.0-0/' mcfixed/DEBIAN/control
dpkg-deb -b mcfixed Minecraft-fixed.deb
apt-get update -qq
apt-get install -y ./Minecraft-fixed.deb
which minecraft-launcher && echo FIX1-LAUNCHER-OK
