cc(){ xdotool mousemove $(($1+17)) $(($2+28)); sleep 1; xdotool click 1; sleep ${3:-3}; }
cc 807 631 4
cc 799 523 6
