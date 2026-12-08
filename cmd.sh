xdotool keydown w; for i in 1 2 3 4; do xdotool key space; sleep 1; done; xdotool keyup w; sleep 1; xdotool mousemove_relative -- 150 0; sleep 2; xdotool mousemove_relative -- 150 0; sleep 2
