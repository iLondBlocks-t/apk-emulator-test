#!/bin/bash
set -ex
mkdir -p mc/libraries mc/natives mc/assets/indexes mc/assets/objects mc/mods fabinst
cd mc
curl -s https://piston-meta.mojang.com/mc/game/version_manifest_v2.json -o manifest.json
python3 - <<'PY'
import json
m=json.load(open('manifest.json'))
u=[v for v in m['versions'] if v['id']=='1.21.11'][0]['url']
import urllib.request
urllib.request.urlretrieve(u,'1.21.11.json')
PY
python3 - <<'PY'
import json, os, urllib.request, concurrent.futures
v=json.load(open('1.21.11.json'))
def fetch(j):
    url,dest=j
    if os.path.exists(dest) and os.path.getsize(dest)>0: return
    urllib.request.urlretrieve(url,dest)
jobs=[]
cp=[]
jobs.append((v['downloads']['client']['url'],'client.jar'))
for lib in v['libraries']:
    allowed=True
    for r in lib.get('rules',[]):
        if r['action']=='allow' and 'os' in r and r['os'].get('name')!='linux': allowed=False
        if r['action']=='disallow' and 'os' in r and r['os'].get('name')=='linux': allowed=False
    if not allowed: continue
    dl=lib.get('downloads',{})
    art=dl.get('artifact')
    if art:
        p='libraries/'+art['path']; os.makedirs(os.path.dirname(p),exist_ok=True)
        jobs.append((art['url'],p)); cp.append(os.path.abspath(p))
    nat=dl.get('classifiers',{})
    if 'natives-linux' in nat:
        p='libraries/'+nat['natives-linux']['path']; os.makedirs(os.path.dirname(p),exist_ok=True)
        jobs.append((nat['natives-linux']['url'],p))
ai=v['assetIndex']
jobs.append((ai['url'],'assets/indexes/'+ai['id']+'.json'))
with concurrent.futures.ThreadPoolExecutor(16) as ex: list(ex.map(fetch,jobs))
idx=json.load(open('assets/indexes/'+ai['id']+'.json'))
aj=[]
for name,o in idx['objects'].items():
    h=o['hash']
    os.makedirs('assets/objects/'+h[:2],exist_ok=True)
    aj.append(('https://resources.download.minecraft.net/'+h[:2]+'/'+h,'assets/objects/'+h[:2]+'/'+h))
with concurrent.futures.ThreadPoolExecutor(32) as ex: list(ex.map(fetch,aj))
open('cp-libs.txt','w').write(':'.join(cp))
print('assetIndex', ai['id'])
PY
curl -sL -o fabric-installer.jar https://maven.fabricmc.net/net/fabricmc/fabric-installer/1.1.2/fabric-installer-1.1.2.jar
mkdir -p ../fabinst/versions
java -jar fabric-installer.jar client -mcversion 1.21.11 -loader 0.20.1 -dir "$PWD/../fabinst" -noprofile
curl -sL -o mods/sodium.jar 'https://cdn.modrinth.com/data/AANobbMI/versions/YDluZZCl/sodium-fabric-0.8.15%2Bmc1.21.11.jar'
curl -sL -o mods/fabric-api.jar 'https://cdn.modrinth.com/data/P7dR8mSH/versions/aBAd8A8F/fabric-api-0.141.7%2B1.21.11.jar'
curl -sL -o mods/lithium.jar 'https://cdn.modrinth.com/data/gvQqBUqZ/versions/Ow7wA0kG/lithium-fabric-0.21.4%2Bmc1.21.11.jar'
python3 - <<'PY'
import os
cp=open('cp-libs.txt').read().split(':')
for root,_,files in os.walk('../fabinst/libraries'):
    for f in files:
        if f.endswith('.jar'): cp.append(os.path.abspath(os.path.join(root,f)))
open('cp-fabric.txt','w').write(':'.join(cp))
PY
for j in $(find libraries -name '*natives-linux*.jar'); do unzip -o -q "$j" -d natives -x 'META-INF/*'; done
cat > options.txt <<'O'
renderDistance:4
simulationDistance:5
graphicsMode:0
maxFps:260
vsync:false
ao:0
O
