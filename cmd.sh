cc(){ xdotool mousemove $(($1+17)) $(($2+28)); sleep 1; xdotool click 1; sleep ${3:-3}; }
xdotool key Escape; sleep 4
cc 804 399 4
