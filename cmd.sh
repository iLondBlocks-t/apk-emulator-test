cc(){ xdotool mousemove $(($1+17)) $(($2+28)); sleep 1; xdotool click 1; sleep ${3:-3}; }
xdotool mousemove 600 500; sleep 1; xdotool click 1; sleep 3; xdotool key Escape; sleep 6
