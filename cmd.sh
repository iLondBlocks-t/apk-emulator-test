cc(){ xdotool mousemove $(($1+17)) $(($2+28)); sleep 1; xdotool click 1; sleep ${3:-3}; }
cc 644 494 2
xdotool mousemove 600 218; sleep 1; xdotool click --repeat 2 --delay 150 1; sleep 8
