xdotool mousemove 100 330; sleep 1; xdotool click 1; sleep 2; xdotool type --delay 30 "clear; top -bn1 | head -12 | cut -c1-90 | tail -6"; xdotool key Return; sleep 4
