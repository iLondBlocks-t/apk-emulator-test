#!/bin/bash
# Minecraft 1.21.3 + Fabric + Litematica + printer + Baritone for the farm account.
set -x
MCVER=1.21.3
MC="$HOME/.minecraft"
mkdir -p "$MC/mods"
cd /tmp
curl -sLO https://maven.fabricmc.net/net/fabricmc/fabric-installer/1.1.2/fabric-installer-1.1.2.jar
java -jar fabric-installer-1.1.2.jar client -mcversion "$MCVER" -dir "$MC" -noprofile
M="$MC/mods"
curl -fsSL -o "$M/fabric-api.jar" 'https://cdn.modrinth.com/data/P7dR8mSH/versions/wLq4rGsB/fabric-api-0.114.1%2B1.21.3.jar'
curl -fsSL -o "$M/sodium.jar" 'https://cdn.modrinth.com/data/AANobbMI/versions/rLBgU2jc/sodium-fabric-0.6.13%2Bmc1.21.3.jar'
curl -fsSL -o "$M/litematica.jar" 'https://cdn.modrinth.com/data/bEpr0Arc/versions/diPHpcNy/litematica-fabric-1.21.3-0.20.9.jar'
curl -fsSL -o "$M/malilib.jar" 'https://cdn.modrinth.com/data/GcWjdA9I/versions/YyAlxssn/malilib-fabric-1.21.3-0.22.8.jar'
curl -fsSL -o "$M/litematica-printer.jar" 'https://cdn.modrinth.com/data/3llatzyE/versions/4iHKDmLW/litematica-printer-1.21.3-3.5.0-sakura.6.jar'
curl -fsSL -o "$M/baritone.jar" 'https://github.com/cabaletta/baritone/releases/download/v1.12.0/baritone-standalone-fabric-1.12.0.jar'
ls -l "$M"
echo "MOD-JAR-COUNT $(ls -1 "$M"/*.jar | wc -l)"
mkdir -p ~/mc-proof/natives && cd ~/mc-proof
curl -s https://piston-meta.mojang.com/mc/game/version_manifest_v2.json -o manifest.json
MCVER="$MCVER" python3 - <<'PY'
import json, os, urllib.request, concurrent.futures
home=os.path.expanduser('~'); mc=home+'/.minecraft'; ver=os.environ['MCVER']
m=json.load(open('manifest.json'))
u=[v for v in m['versions'] if v['id']==ver][0]['url']
os.makedirs(mc+'/versions/'+ver, exist_ok=True)
urllib.request.urlretrieve(u, mc+'/versions/'+ver+'/'+ver+'.json')
v=json.load(open(mc+'/versions/'+ver+'/'+ver+'.json'))
def fetch(j):
 url,dest=j
 if os.path.exists(dest) and os.path.getsize(dest)>0: return
 os.makedirs(os.path.dirname(dest), exist_ok=True)
 urllib.request.urlretrieve(url,dest)
jobs=[(v['downloads']['client']['url'], mc+'/versions/'+ver+'/'+ver+'.jar')]
for lib in v['libraries']:
 allowed=True
 for r in lib.get('rules',[]):
  if r['action']=='allow' and 'os' in r and r['os'].get('name')!='linux': allowed=False
  if r['action']=='disallow' and 'os' in r and r['os'].get('name')=='linux': allowed=False
 if not allowed: continue
 dl=lib.get('downloads',{}); art=dl.get('artifact')
 if art: jobs.append((art['url'], mc+'/libraries/'+art['path']))
 nat=dl.get('classifiers',{})
 if 'natives-linux' in nat: jobs.append((nat['natives-linux']['url'], mc+'/libraries/'+nat['natives-linux']['path']))
ai=v['assetIndex']
jobs.append((ai['url'], mc+'/assets/indexes/'+ai['id']+'.json'))
with concurrent.futures.ThreadPoolExecutor(16) as ex: list(ex.map(fetch,jobs))
idx=json.load(open(mc+'/assets/indexes/'+ai['id']+'.json'))
aj=[('https://resources.download.minecraft.net/'+o['hash'][:2]+'/'+o['hash'], mc+'/assets/objects/'+o['hash'][:2]+'/'+o['hash']) for o in idx['objects'].values()]
with concurrent.futures.ThreadPoolExecutor(32) as ex: list(ex.map(fetch,aj))
cp=[]
for root,_,files in os.walk(mc+'/libraries'):
 for f in files:
  if f.endswith('.jar'): cp.append(os.path.join(root,f))
open('cp.txt','w').write(':'.join(cp))
open('assetindex.txt','w').write(ai['id'])
print('DOWNLOADS-DONE', ver)
PY
for j in $(find "$MC/libraries" -name '*natives-linux*.jar'); do unzip -o -q "$j" -d natives -x 'META-INF/*'; done
cat > "$MC/options.txt" <<'OPT'
onboardAccessibility:false
narrator:0
skipMultiplayerWarning:true
guiScale:2
renderDistance:6
simulationDistance:5
maxFps:60
graphicsMode:0
soundCategory_master:0.0
OPT

curl -sL $B/bedrock.sh -o /tmp/bedrock.sh && bash /tmp/bedrock.sh 2>&1 | tail -5 || true
echo MCPREP-FARM-DONE
