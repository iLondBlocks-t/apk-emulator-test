#!/bin/bash
. /etc/profile.d/mc-gfx.sh
{ echo "== glx"; glxinfo -B 2>&1 | head -12; echo "== vulkan"; vulkaninfo --summary 2>&1 | grep -iE "deviceName|apiVersion|ERROR" | head -4; } > /tmp/gfx-result.txt 2>&1
if glxinfo -B 2>&1 | grep -q "OpenGL renderer"; then R=GLX-OK; else R=GLX-FAIL; fi
if vulkaninfo --summary 2>&1 | grep -qi llvmpipe; then V=VK-OK; else V=VK-FAIL; fi
echo "GFX-RESULT $R $V" | xclip -selection clipboard
echo "GFX-RESULT $R $V"
