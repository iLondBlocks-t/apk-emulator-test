#!/bin/bash
# MC 1.21.4 + Fabric + Flashback + Sodium + Iris + BSL, into his live session.
set -x
mkdir -p "$HOME/.minecraft/mods" "$HOME/.minecraft/shaderpacks"
cd /tmp
curl -sLO https://maven.fabricmc.net/net/fabricmc/fabric-installer/1.1.2/fabric-installer-1.1.2.jar
java -jar fabric-installer-1.1.2.jar client -mcversion 1.21.4 -loader 0.20.1 -dir "$HOME/.minecraft" -noprofile
curl -sL -o "$HOME/.minecraft/mods/sodium.jar" 'https://cdn.modrinth.com/data/AANobbMI/versions/c3YkZvne/sodium-fabric-0.6.13%2Bmc1.21.4.jar'
curl -sL -o "$HOME/.minecraft/mods/iris.jar" 'https://cdn.modrinth.com/data/YL57xq9U/versions/Ca054sTe/iris-fabric-1.8.8%2Bmc1.21.4.jar'
curl -sL -o "$HOME/.minecraft/mods/fabric-api.jar" 'https://cdn.modrinth.com/data/P7dR8mSH/versions/p96k10UR/fabric-api-0.119.4%2B1.21.4.jar'
curl -sL -o "$HOME/.minecraft/shaderpacks/BSL_v10.1.9.zip" https://cdn.modrinth.com/data/Q1vvjJYV/versions/UOovZBcu/BSL_v10.1.9.zip
# --- FPS / performance mods, Fabric 1.21.4, all resolved from Modrinth ----------
# 35 performance mods plus the config libraries they need and the options
# companion Sodium Options API requires. Sodium, Iris and Fabric API are above.
# Every URL was resolved against the Modrinth API for 1.21.4 + fabric and HEAD-checked.
curl -fsSL -o "$HOME/.minecraft/mods/lithium-fabric-0.15.3+mc1.21.4.jar" 'https://cdn.modrinth.com/data/gvQqBUqZ/versions/u8pHPXJl/lithium-fabric-0.15.3%2Bmc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/ferritecore-7.1.3-fabric.jar" 'https://cdn.modrinth.com/data/uXXizFIs/versions/7KqeXPRS/ferritecore-7.1.3-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/krypton-0.2.8.jar" 'https://cdn.modrinth.com/data/fQEb0iXm/versions/Acz3ttTp/krypton-0.2.8.jar'
curl -fsSL -o "$HOME/.minecraft/mods/ImmediatelyFast-Fabric-1.8.7+1.21.4.jar" 'https://cdn.modrinth.com/data/5ZwdcRci/versions/gF6yVXr9/ImmediatelyFast-Fabric-1.8.7%2B1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/entityculling-fabric-1.12.3-mc1.21.4.jar" 'https://cdn.modrinth.com/data/NNAgCjsB/versions/9ZHqxyOt/entityculling-fabric-1.12.3-mc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/moreculling-fabric-1.21.4-1.2.10.jar" 'https://cdn.modrinth.com/data/51shyZVL/versions/gWgOJqk8/moreculling-fabric-1.21.4-1.2.10.jar'
curl -fsSL -o "$HOME/.minecraft/mods/dynamic-fps-3.11.8+minecraft-1.21.2-fabric.jar" 'https://cdn.modrinth.com/data/LQ3K71Q1/versions/wMNsaKHd/dynamic-fps-3.11.8%2Bminecraft-1.21.2-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/BadOptimizations-3.0.1-1.20.6-1.21.8.jar" 'https://cdn.modrinth.com/data/g96Z4WVZ/versions/vMfAKInY/BadOptimizations-3.0.1-1.20.6-1.21.8.jar'
curl -fsSL -o "$HOME/.minecraft/mods/c2me-fabric-mc1.21.4-0.3.2+alpha.0.45.jar" 'https://cdn.modrinth.com/data/VSNURh3q/versions/Ixtrpubv/c2me-fabric-mc1.21.4-0.3.2%2Balpha.0.45.jar'
curl -fsSL -o "$HOME/.minecraft/mods/modernfix-fabric-5.20.3+mc1.21.4.jar" 'https://cdn.modrinth.com/data/nmDcB62a/versions/ZGxQddYr/modernfix-fabric-5.20.3%2Bmc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/Debugify-1.21.4+1.1.jar" 'https://cdn.modrinth.com/data/QwxR6Gcd/versions/yjpSgPEw/Debugify-1.21.4%2B1.1.jar'
curl -fsSL -o "$HOME/.minecraft/mods/enhancedblockentities-0.11.3+1.21.4.jar" 'https://cdn.modrinth.com/data/OVuFYfre/versions/YokFoILZ/enhancedblockentities-0.11.3%2B1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/sodium-extra-fabric-0.6.1+mc1.21.4.jar" 'https://cdn.modrinth.com/data/PtjYWJkn/versions/f4TfteNb/sodium-extra-fabric-0.6.1%2Bmc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/modelfix-1.21.3-1.10-fabric.jar" 'https://cdn.modrinth.com/data/QdG47OkI/versions/h47zwBfZ/modelfix-1.21.3-1.10-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/particle_core-0.3.3+1.21.4.jar" 'https://cdn.modrinth.com/data/RSeLon5O/versions/8MSsUBJM/particle_core-0.3.3%2B1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/vmp-fabric-mc1.21.4-0.2.0+beta.7.192-all.jar" 'https://cdn.modrinth.com/data/wnEe9KBa/versions/61Gy0NAD/vmp-fabric-mc1.21.4-0.2.0%2Bbeta.7.192-all.jar'
curl -fsSL -o "$HOME/.minecraft/mods/threadtweak-fabric-0.1.7+mc1.21.5.jar" 'https://cdn.modrinth.com/data/vSEH1ERy/versions/IvtlnXcT/threadtweak-fabric-0.1.7%2Bmc1.21.5.jar'
curl -fsSL -o "$HOME/.minecraft/mods/packetfixer-3.3.1-1.20.5-1.21.X-merged.jar" 'https://cdn.modrinth.com/data/c7m1mi73/versions/2C41Q8WX/packetfixer-3.3.1-1.20.5-1.21.X-merged.jar'
curl -fsSL -o "$HOME/.minecraft/mods/fast-ip-ping-v1.0.12-mc1.21.4-fabric.jar" 'https://cdn.modrinth.com/data/9mtu0sUO/versions/YgGZAMGc/fast-ip-ping-v1.0.12-mc1.21.4-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/letmedespawn-1.21.x-fabric-1.5.0.jar" 'https://cdn.modrinth.com/data/vE2FN5qn/versions/Wb7jqi55/letmedespawn-1.21.x-fabric-1.5.0.jar'
curl -fsSL -o "$HOME/.minecraft/mods/fastquit-3.0.0+1.21.4.jar" 'https://cdn.modrinth.com/data/x1hIzbuY/versions/HdbAWjaF/fastquit-3.0.0%2B1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/rrls-5.1.2+mc1.21.4-fabric.jar" 'https://cdn.modrinth.com/data/ZP7xHXtw/versions/7WKQvLDW/rrls-5.1.2%2Bmc1.21.4-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/sodiumoptionsapi-fabric-1.0.10-1.21.4.jar" 'https://cdn.modrinth.com/data/Es5v4eyq/versions/dMzvef0h/sodiumoptionsapi-fabric-1.0.10-1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/sodiumextras-fabric-1.0.8-1.21.4.jar" 'https://cdn.modrinth.com/data/vqqx0QiE/versions/YPgAqjpx/sodiumextras-fabric-1.0.8-1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/ScalableLux-0.1.2+fabric.87468e8-all.jar" 'https://cdn.modrinth.com/data/Ps1zyz6x/versions/brerLvPf/ScalableLux-0.1.2%2Bfabric.87468e8-all.jar'
curl -fsSL -o "$HOME/.minecraft/mods/alternate-current-mc1.21.2-1.9.1.jar" 'https://cdn.modrinth.com/data/r0v8vy1s/versions/DwfiGUVU/alternate-current-mc1.21.2-1.9.1.jar'
curl -fsSL -o "$HOME/.minecraft/mods/Clumps-fabric-1.21.4-22.0.0.1.jar" 'https://cdn.modrinth.com/data/Wnxd13zP/versions/1ZHtT6Xo/Clumps-fabric-1.21.4-22.0.0.1.jar'
curl -fsSL -o "$HOME/.minecraft/mods/Ksyxis-1.4.6.jar" 'https://cdn.modrinth.com/data/2ecVyZ49/versions/kzLBJQLn/Ksyxis-1.4.6.jar'
curl -fsSL -o "$HOME/.minecraft/mods/noisium-fabric-2.5.0+mc1.21.4.jar" 'https://cdn.modrinth.com/data/KuNKN7d2/versions/9NHdQfkN/noisium-fabric-2.5.0%2Bmc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/fadeless-2.0.3.jar" 'https://cdn.modrinth.com/data/ncKjyGm3/versions/PUSsXtz5/fadeless-2.0.3.jar'
curl -fsSL -o "$HOME/.minecraft/mods/exordium-fabric-1.4.2-mc1.21.4.jar" 'https://cdn.modrinth.com/data/DynYZEae/versions/wOWxMkqX/exordium-fabric-1.4.2-mc1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/smoothswapping-0.9.4.3-1.21.4-fabric.jar" 'https://cdn.modrinth.com/data/ydZic5r4/versions/5lFRnDKp/smoothswapping-0.9.4.3-1.21.4-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/entity-view-distance-1.4.0+1.21.4.jar" 'https://cdn.modrinth.com/data/ihnBJ6on/versions/DvEdX91O/entity-view-distance-1.4.0%2B1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/sodiumdynamiclights-fabric-1.0.10-1.21.4.jar" 'https://cdn.modrinth.com/data/PxQSWIcD/versions/VAUPePoi/sodiumdynamiclights-fabric-1.0.10-1.21.4.jar'
curl -fsSL -o "$HOME/.minecraft/mods/FpsReducer2-fabric-1.21.3-2.11.jar" 'https://cdn.modrinth.com/data/iZ10HXDj/versions/b8xsGl0c/FpsReducer2-fabric-1.21.3-2.11.jar'
curl -fsSL -o "$HOME/.minecraft/mods/cloth-config-17.0.144-fabric.jar" 'https://cdn.modrinth.com/data/9s6osm5g/versions/TJ6o2sr4/cloth-config-17.0.144-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/yet_another_config_lib_v3-3.8.2+1.21.4-fabric.jar" 'https://cdn.modrinth.com/data/1eAoo2KR/versions/kcTd0BNZ/yet_another_config_lib_v3-3.8.2%2B1.21.4-fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/fzzy_config-0.7.7+1.21.3.jar" 'https://cdn.modrinth.com/data/hYykXjDp/versions/xWTpuhvN/fzzy_config-0.7.7%2B1.21.3.jar'
curl -fsSL -o "$HOME/.minecraft/mods/fabric-language-kotlin-1.14.4+kotlin.2.5.0.jar" 'https://cdn.modrinth.com/data/Ha28R6CL/versions/5gm6MHc3/fabric-language-kotlin-1.14.4%2Bkotlin.2.5.0.jar'
curl -fsSL -o "$HOME/.minecraft/mods/Almanac-1.21.3-4-fabric-1.5.0.jar" 'https://cdn.modrinth.com/data/Gi02250Z/versions/37UVvafP/Almanac-1.21.3-4-fabric-1.5.0.jar'
curl -fsSL -o "$HOME/.minecraft/mods/ForgeConfigAPIPort-v21.4.3-1.21.4-Fabric.jar" 'https://cdn.modrinth.com/data/ohNO6lps/versions/SSKF75hc/ForgeConfigAPIPort-v21.4.3-1.21.4-Fabric.jar'
curl -fsSL -o "$HOME/.minecraft/mods/reeses-sodium-options-fabric-1.8.3+mc1.21.4.jar" 'https://cdn.modrinth.com/data/Bh37bMuy/versions/KoUrx3jJ/reeses-sodium-options-fabric-1.8.3%2Bmc1.21.4.jar'

# --- resolution control -------------------------------------------------------
# ResolutionControl+ has no 1.21.4 build. ResolutionControl++ does, so it is the
# one installed, and the render scale is set through its own config file
# (config/resolutioncontrol.json, field scaleFactor). 45% means scaleFactor 0.45.
rm -f "$HOME/.minecraft/mods/better-resolution.jar"
curl -fsSL -o "$HOME/.minecraft/mods/resolution-control-plus-plus-1.21.4-3.0.3.jar" 'https://cdn.modrinth.com/data/SBESx1ZS/versions/Nc4LH02R/resolution-control-plus-plus-1.21.4-3.0.3.jar'
RES="${MC_RES_SCALE:-45}"
case "$RES" in ''|*[!0-9]*) RES=45 ;; esac
if [ "$RES" -lt 10 ]; then RES=10; fi
if [ "$RES" -gt 100 ]; then RES=100; fi
SCALE=$(python3 -c "print(round($RES/100.0,4))")
mkdir -p "$HOME/.minecraft/config"
printf '{"scaleFactor": %s, "upscaleAlgorithm": "LINEAR", "downscaleAlgorithm": "LINEAR", "mipmapHighRes": false, "overrideScreenshotScale": false, "screenshotWidth": 3840, "screenshotHeight": 2160, "screenshotFramebufferAlwaysAllocated": false, "enableDynamicResolution": false, "drMinScale": 0.5, "drMaxScale": 2.0, "drResStep": 0.0625, "drMinFps": 30, "drMaxFps": 60, "drFpsSmoothAmount": 5}\n' "$SCALE" > "$HOME/.minecraft/config/resolutioncontrol.json"
echo "RENDER-SCALE ${RES}% scaleFactor=${SCALE}"; cat "$HOME/.minecraft/config/resolutioncontrol.json"
echo "MOD-JAR-COUNT $(ls -1 "$HOME/.minecraft/mods"/*.jar | wc -l)"

curl -fsSL -o "$HOME/.minecraft/mods/replaymod-1.21.4-2.6.23.jar" 'https://cdn.modrinth.com/data/Nv2fQJo5/versions/Ax2S4lln/replaymod-1.21.4-2.6.23.jar'
# shader packs for Iris
curl -fsSL -o "$HOME/.minecraft/shaderpacks/ComplementaryReimagined_r5.10.1.zip" 'https://cdn.modrinth.com/data/HVnmMxH1/versions/fokAwHpM/ComplementaryReimagined_r5.10.1.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/ComplementaryUnbound_r5.10.1.zip" 'https://cdn.modrinth.com/data/R6NEzAwj/versions/6R8q1g3h/ComplementaryUnbound_r5.10.1.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/photon_v1.4.zip" 'https://cdn.modrinth.com/data/lLqFfGNs/versions/BnGklH5y/photon_v1.4.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/Sildur%27s Vibrant Shaders v2.02 Extreme.zip" 'https://cdn.modrinth.com/data/z8EjLYqN/versions/J4RlzpKF/Sildur%27s%20Vibrant%20Shaders%20v2.02%20Extreme.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/rethinking-voxels_r0.1-beta9.zip" 'https://cdn.modrinth.com/data/kmwfVOoi/versions/cpD4esk9/rethinking-voxels_r0.1-beta9.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/Bliss_v2.1.2_(Chocapic13_Shaders_edit).zip" 'https://cdn.modrinth.com/data/ZvMtQlho/versions/kC2Y8q1P/Bliss_v2.1.2_%28Chocapic13_Shaders_edit%29.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/Solas Shader V3.9.zip" 'https://cdn.modrinth.com/data/EpQFjzrQ/versions/IsqhVpb8/Solas%20Shader%20V3.9.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/superDuperVanilla.zip" 'https://cdn.modrinth.com/data/LMIZZNxZ/versions/m7R51bAE/superDuperVanilla.zip'
curl -fsSL -o "$HOME/.minecraft/shaderpacks/BSL_v10.1.9.zip" 'https://cdn.modrinth.com/data/Q1vvjJYV/versions/UOovZBcu/BSL_v10.1.9.zip'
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
