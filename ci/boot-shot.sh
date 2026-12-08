#!/bin/bash
set -x
mkdir -p ../../shots
export LIBGL_ALWAYS_SOFTWARE=1
./gradlew --console=plain runClient -Pusername=LondOffline > boot.log 2>&1 &
GPID=$!
for i in $(seq 1 90); do sleep 5; grep -q 'atlas/map_decorations' boot.log && break; done
sleep 8
XAUTH=$(ls -dt /tmp/xvfb-run.* 2>/dev/null | head -1)/Xauthority
[ -f "$XAUTH" ] && export XAUTHORITY="$XAUTH"
BEST=""; BSZ=0
for s in /tmp/.X11-unix/X*; do
  D=":${s##*X}"
  xwd -display "$D" -root -silent > /tmp/try.xwd 2>/dev/null || continue
  SZ=$(stat -c%s /tmp/try.xwd 2>/dev/null || echo 0)
  if [ "$SZ" -gt "$BSZ" ]; then BSZ=$SZ; BEST="$D"; fi
done
echo "best display: $BEST ($BSZ bytes)"
export DISPLAY="$BEST"
read W H < <(xdotool getdisplaygeometry)
echo "display: ${W}x${H}"

shot(){ xwd -root -silent > /tmp/s.xwd 2>/dev/null; xwdtopnm /tmp/s.xwd 2>/dev/null > "/tmp/$1.ppm"; pnmtopng "/tmp/$1.ppm" > "../../shots/$1" 2>/dev/null; }

# mean RGB of a box (fractions of W,H) from a ppm - pure stdlib python
cat > /tmp/mean.py <<'PY'
import sys
f=open(sys.argv[1],'rb')
assert f.readline().strip()==b'P6'
line=f.readline()
while line.startswith(b'#'): line=f.readline()
w,h=map(int,line.split()); f.readline()
x0,y0,x1,y1=[float(a) for a in sys.argv[2:6]]
px=f.read(); s=[0,0,0]; n=0
for y in range(int(y0*h),int(y1*h)):
  for x in range(int(x0*w),int(x1*w)):
    i=(y*w+x)*3; s[0]+=px[i]; s[1]+=px[i+1]; s[2]+=px[i+2]; n+=1
print(' '.join(str(round(v/max(n,1))) for v in s))
PY
mean(){ python3 /tmp/mean.py "/tmp/$1.ppm" $2 $3 $4 $5; }

WIN=$(xdotool search --name 'Minecraft' | head -1)
xdotool windowactivate "$WIN" 2>/dev/null
shot 01-title.png
TMEAN=$(mean 01-title.png 0.25 0.42 0.75 0.58)
echo "title center mean: $TMEAN"

clk(){ xdotool mousemove "$1" "$2" sleep 0.3 click 1 sleep 0.3; }

# 1) Singleplayer button: center x, y just under half height; retry nearby ys if screen unchanged
for FY in 0.497 0.470 0.525; do
  clk $((W/2)) $(python3 -c "print(int($H*$FY))")
  sleep 3
  shot chk.png
  M=$(mean chk.png 0.25 0.42 0.75 0.58)
  echo "after click fy=$FY center mean: $M"
  [ "$M" != "$TMEAN" ] && break
done
shot 02-singleplayer.png

# 2) Create New World (empty world list): wide button near bottom (~y=H-52*scale/... use 0.80H)
for FY in 0.80 0.83 0.77; do
  clk $((W/2)) $(python3 -c "print(int($H*$FY))")
  sleep 3
  shot chk2.png
  M=$(mean chk2.png 0.30 0.30 0.70 0.50)
  echo "create-world click fy=$FY mid mean: $M"
  grep -q 'Creating world\|Preparing spawn' boot.log && break
done

# 3) confirm Create New World: bottom-left button of the two (~x=0.25W,y=0.89H)
for FY in 0.805 0.78 0.83; do
  clk $(python3 -c "print(int($W*0.3125))") $(python3 -c "print(int($H*$FY))")
  sleep 5
  grep -q 'Preparing spawn area' boot.log && break
done

for i in $(seq 1 50); do sleep 5; grep -q 'Preparing spawn area: 100' boot.log && break; done
sleep 12
shot 03-inworld.png
IMEAN=$(mean 03-inworld.png 0.4 0.85 0.6 1.0)
echo "inworld bottom mean: $IMEAN"

# 4) pause menu
xdotool windowactivate "$WIN" 2>/dev/null
for t in 1 2 3; do
  xdotool key Escape
  sleep 2
  shot 04-pause.png
  PMEAN=$(mean 04-pause.png 0.4 0.30 0.6 0.55)
  echo "pause attempt $t mean: $PMEAN"
done
echo "--- compare summary ---"
echo "title=$TMEAN inworld_bottom=$IMEAN pause=$PMEAN"
tail -20 boot.log
kill $GPID 2>/dev/null
