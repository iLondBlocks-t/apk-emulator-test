import json,os,urllib.request
from pathlib import Path
def get(u): return urllib.request.urlopen(u,timeout=120).read()
mc=[l.split("=",1)[1].strip() for l in open("skill/engine/gradle.properties") if l.startswith("minecraft_version")][0]
base=Path.home()/"Library/Application Support/minecraft"
man=json.loads(get("https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"))
v=next(x for x in man["versions"] if x["id"]==mc)
vj=json.loads(get(v["url"]))
jar=base/f"versions/{mc}/{mc}.jar"; jar.parent.mkdir(parents=True,exist_ok=True)
jar.write_bytes(get(vj["downloads"]["client"]["url"])); print("jar",jar,jar.stat().st_size)
ai=vj["assetIndex"]; raw=get(ai["url"]); (base/"assets/indexes").mkdir(parents=True,exist_ok=True)
(base/"assets/indexes"/f"{ai['id']}.json").write_bytes(raw)
objs=json.loads(raw)["objects"]
for n in ["random/click","random/levelup","random/orb","damage/hit1","random/explode1"]:
    o=objs.get(f"minecraft/sounds/{n}.ogg")
    if not o: print("missing",n); continue
    h=o["hash"]; p=base/"assets/objects"/h[:2]/h; p.parent.mkdir(parents=True,exist_ok=True)
    p.write_bytes(get(f"https://resources.download.minecraft.net/{h[:2]}/{h}")); print("sound",n)
