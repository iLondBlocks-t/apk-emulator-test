#!/bin/bash
# MC 1.21.4 + Fabric + Flashback + Sodium + Iris + BSL, into his live session.
set -x
mkdir -p "$HOME/.minecraft/mods" "$HOME/.minecraft/shaderpacks"
cd /tmp
curl -sLO https://maven.fabricmc.net/net/fabricmc/fabric-installer/1.1.2/fabric-installer-1.1.2.jar
java -jar fabric-installer-1.1.2.jar client -mcversion 1.21.4 -loader 0.20.1 -dir "$HOME/.minecraft" -noprofile
curl -sL -o "$HOME/.minecraft/mods/Flashback.jar" https://cdn.modrinth.com/data/4das1Fjq/versions/ifmZXBGO/Flashback-0.39.10-for-MC1.21.4.jar
curl -sL -o "$HOME/.minecraft/mods/sodium.jar" 'https://cdn.modrinth.com/data/AANobbMI/versions/c3YkZvne/sodium-fabric-0.6.13%2Bmc1.21.4.jar'
curl -sL -o "$HOME/.minecraft/mods/iris.jar" 'https://cdn.modrinth.com/data/YL57xq9U/versions/Ca054sTe/iris-fabric-1.8.8%2Bmc1.21.4.jar'
curl -sL -o "$HOME/.minecraft/mods/fabric-api.jar" 'https://cdn.modrinth.com/data/P7dR8mSH/versions/p96k10UR/fabric-api-0.119.4%2B1.21.4.jar'
curl -sL -o "$HOME/.minecraft/shaderpacks/BSL_v10.1.9.zip" https://cdn.modrinth.com/data/Q1vvjJYV/versions/UOovZBcu/BSL_v10.1.9.zip
# --- render resolution scale -------------------------------------------------
# Sodium has no render-scale option (the upstream request is still open), so the
# scale comes from Better Resolution: the 3D world renders at a percentage of the
# window resolution and is upscaled, HUD stays sharp. Default 45%.
RES="${MC_RES_SCALE:-45}"
case "$RES" in ''|*[!0-9]*) RES=45 ;; esac
if [ "$RES" -lt 10 ]; then RES=10; fi
if [ "$RES" -gt 100 ]; then RES=100; fi
curl -fsSL -o "$HOME/.minecraft/mods/better-resolution.jar" 'https://cdn.modrinth.com/data/tMBy5YgO/versions/jiK9RVJm/BetterResolution-1.1.0%2Bmc1.21.4.jar'
echo "8963483139c41de71919f779edfde349067a78f7a7e603e891538e955eae39dcf1442d395e80d43ca4350344b013c86f76ab9ee40111241c8bab1c613c334b28  $HOME/.minecraft/mods/better-resolution.jar" | sha512sum -c - || echo "BETTER-RESOLUTION-CHECKSUM-MISMATCH"
mkdir -p "$HOME/.minecraft/config"
printf '{\n  "enabled": true,\n  "upscaleMode": "SMOOTH",\n  "resolutionPreset": "QUALITY",\n  "manualScale": true,\n  "scalePercent": %s\n}\n' "$RES" > "$HOME/.minecraft/config/betterresolution.json"
echo "RENDER-SCALE ${RES}%"; cat "$HOME/.minecraft/config/betterresolution.json"

ls -la "$HOME/.minecraft/mods" "$HOME/.minecraft/shaderpacks"
echo MC-MODS-INSTALLED

# Download vanilla 1.21.4 client+libs+assets into ~/.minecraft (instant Play later) and proof-launch
mkdir -p ~/mc-proof/natives && cd ~/mc-proof
MC="$HOME/.minecraft"
curl -s https://piston-meta.mojang.com/mc/game/version_manifest_v2.json -o manifest.json
python3 - <<'PY'
import json, os, urllib.request, concurrent.futures
home=os.path.expanduser('~')
mc=home+'/.minecraft'
m=json.load(open('manifest.json'))
u=[v for v in m['versions'] if v['id']=='1.21.4'][0]['url']
os.makedirs(mc+'/versions/1.21.4', exist_ok=True)
urllib.request.urlretrieve(u, mc+'/versions/1.21.4/1.21.4.json')
v=json.load(open(mc+'/versions/1.21.4/1.21.4.json'))
def fetch(j):
    url,dest=j
    if os.path.exists(dest) and os.path.getsize(dest)>0: return
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    urllib.request.urlretrieve(url,dest)
jobs=[]
jobs.append((v['downloads']['client']['url'], mc+'/versions/1.21.4/1.21.4.jar'))
for lib in v['libraries']:
    allowed=True
    for r in lib.get('rules',[]):
        if r['action']=='allow' and 'os' in r and r['os'].get('name')!='linux': allowed=False
        if r['action']=='disallow' and 'os' in r and r['os'].get('name')=='linux': allowed=False
    if not allowed: continue
    dl=lib.get('downloads',{})
    art=dl.get('artifact')
    if art: jobs.append((art['url'], mc+'/libraries/'+art['path']))
    nat=dl.get('classifiers',{})
    if 'natives-linux' in nat: jobs.append((nat['natives-linux']['url'], mc+'/libraries/'+nat['natives-linux']['path']))
ai=v['assetIndex']
jobs.append((ai['url'], mc+'/assets/indexes/'+ai['id']+'.json'))
with concurrent.futures.ThreadPoolExecutor(16) as ex: list(ex.map(fetch,jobs))
idx=json.load(open(mc+'/assets/indexes/'+ai['id']+'.json'))
aj=[]
for name,o in idx['objects'].items():
    h=o['hash']
    aj.append(('https://resources.download.minecraft.net/'+h[:2]+'/'+h, mc+'/assets/objects/'+h[:2]+'/'+h))
with concurrent.futures.ThreadPoolExecutor(32) as ex: list(ex.map(fetch,aj))
cp=[]
for root,_,files in os.walk(mc+'/libraries'):
    for f in files:
        if f.endswith('.jar'): cp.append(os.path.join(root,f))
open('cp.txt','w').write(':'.join(cp))
open('assetindex.txt','w').write(ai['id'])
print('DOWNLOADS-DONE')
PY
for j in $(find "$HOME/.minecraft/libraries" -name '*natives-linux*.jar'); do unzip -o -q "$j" -d natives -x 'META-INF/*'; done
echo MCPREP-USER-DONE
