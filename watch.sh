#!/bin/bash
for i in $(seq 1 220); do
  if grep -q 'atlas/map_decorations' /home/RDP/mc-proof/client.log 2>/dev/null; then
    echo "MC-TITLE-OK mods: $(ls /home/RDP/.minecraft/mods | paste -sd' ' -) shaders: $(ls /home/RDP/.minecraft/shaderpacks | paste -sd' ' -)" | xclip -selection clipboard
    break
  fi
  sleep 4
done
