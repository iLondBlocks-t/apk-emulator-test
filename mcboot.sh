#!/bin/bash
# boots MC 1.21.4 modded (offline). Usage: mcboot.sh [display-mode: real|xvfb]
. /etc/profile.d/mc-gfx.sh
cd $HOME/mc-proof
CPFAB=$(python3 - <<'PY'
import os,re
base=os.path.expanduser('~/.minecraft/libraries')
groups={}
for d,_,fs in os.walk(base):
    for f in fs:
        if f.endswith('.jar'):
            ver=os.path.basename(d); art=os.path.dirname(d)
            groups.setdefault(art,{}).setdefault(ver,[]).append(os.path.join(d,f))
def key(v): return [int(x) if x.isdigit() else 0 for x in re.split(r'[.\-+]',v)]
out=[]
for art,vs in groups.items():
    out+=vs[max(vs,key=key)]
print(':'.join(sorted(out))+':',end='')
PY
)
exec java -Xmx3G -Xms512m \
  -Djava.library.path=$HOME/mc-proof/natives -Djna.tmpdir=$HOME/mc-proof/natives \
  -Dfabric.gameJarPath=$HOME/.minecraft/versions/1.21.4/1.21.4.jar \
  -cp "$CPFAB$HOME/.minecraft/versions/1.21.4/1.21.4.jar" \
  net.fabricmc.loader.impl.launch.knot.KnotClient \
  --username Lond --version 1.21.4 \
  --gameDir $HOME/.minecraft --assetsDir $HOME/.minecraft/assets --assetIndex "$(cat assetindex.txt)" \
  --accessToken 0 --uuid 00000000-0000-0000-0000-000000000001 \
  --userType legacy --versionType release
