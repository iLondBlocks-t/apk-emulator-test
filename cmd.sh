cc(){ xdotool mousemove $(($1+17)) $(($2+28)); sleep 1; xdotool click 1; sleep ${3:-3}; }
cc 476 548 6
xdotool key Escape; sleep 4
cc 580 539 12
