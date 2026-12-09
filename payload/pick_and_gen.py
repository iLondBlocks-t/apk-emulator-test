import re, subprocess, sys, os
log = open("engine/run/scene-engine/game.log", encoding="utf-8", errors="replace").read()
m = re.findall(r"fortress is at \[(-?\d+), [~0-9-]+, (-?\d+)\]", log)
if not m:
    print("NO FORTRESS FOUND IN LOG"); sys.exit(1)
fx, fz = m[0]
print("FORTRESS-CHOSEN:", fx, fz, "candidates:", m)
os.makedirs("/tmp/cmd/plans", exist_ok=True)
subprocess.run([sys.executable, "/tmp/cmd/gen_farm_plan.py", fx, fz, "/tmp/cmd/plans"], check=True)
for f in ("/tmp/cmd/plans/farm_plan.json", "/tmp/cmd/plans/build_plan.json"):
    s = open(f).read().replace("SEEDPLACEHOLDER", "iLondAgent")
    open(f, "w").write(s)
print("PLANS-GENERATED")
