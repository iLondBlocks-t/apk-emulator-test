xdotool mousemove 420 90; sleep 1; xdotool click 1; sleep 1; xdotool type --delay 30 "clear; pgrep -fc KnotClient; tail -n 3 ~/mc-proof/client.log | cut -c1-100"; xdotool key Return; sleep 3
