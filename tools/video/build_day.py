# python3 build_day.py <day>  (uses ~/vid/state.json, writes ~/vid/out/dNN_*.mp4)
import json, sys, os, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compile import D, allshots, turns
day = int(sys.argv[1]); V = os.path.expanduser("~/vid"); st = json.load(open(f"{V}/state.json"))
d = D[day]; tag = f"d{day:02d}"
# audio
aud = f"{V}/aud/{tag}.mp3"
if not os.path.exists(aud): subprocess.run(["curl","-sf","-o",aud,st["aud"][str(day)]["url"]],check=True)
T = turns(day); json.dump([t["text"] for t in T], open(f"{V}/aud/{tag}_turns.json","w"))
alf = f"{V}/aud/{tag}_align.json"
if not os.path.exists(alf): subprocess.run(["python3",f"{V}/bin/align.py",aud,f"{V}/aud/{tag}_turns.json",alf],check=True)
AL = json.load(open(alf))
bad = [i for i,a in enumerate(AL) if a["cov"] < 0.6]
if bad: print("WARN low coverage turns:", [(i, T[i]["text"][:40], AL[i]["cov"]) for i in bad])
# map lines -> turn index
idx = 0; keyidx = {}; lmap = {}
for s in allshots(d):
    for li, ln in enumerate(s["lines"]):
        o = ln[3] if len(ln) > 3 else {}
        if "ref" in o: continue
        lmap[(s["id"], li)] = idx
        if o.get("id"): keyidx[o["id"]] = idx
        idx += 1
assert idx == len(T)
def img(s):
    sid = s["scene"][6:] if s["scene"].startswith("reuse:") else s["id"]
    p = f"{V}/img/{sid}.png"
    if not os.path.exists(p): subprocess.run(["curl","-sf","-o",p,st["img"][sid]["url"]],check=True)
    return p
def spec_shot(s):
    segs = []
    for li, ln in enumerate(s["lines"]):
        o = ln[3] if len(ln) > 3 else {}
        ti = keyidx[o["ref"]] if "ref" in o else lmap[(s["id"], li)]
        segs.append(dict(a=aud, s=AL[ti]["start"], e=AL[ti]["end"], en=ln[1], tr=ln[2], fx=o.get("fx")))
    out = dict(img=img(s), segs=segs, sfx=s["sfx"])
    for k in ("min","hold","post","pre","move","sfx_after"):
        if k in s: out[k] = s[k]
    if s["lines"] and s["lines"][-1][1].endswith("What would you do?"): out.setdefault("post", 1.0)
    return out
jobs = []
vars_ = sorted({s["var"] for s in d["shots"] if s.get("var")})
for v in (vars_ or [None]):
    shots = [s for s in d["shots"] if not s.get("imgonly") and s.get("var") in (None, v)]
    name = f"{tag}_ep" + (f"_{v}" if v else "")
    jobs.append(dict(name=name, shots=[spec_shot(s) for s in shots]))
for k, shots in d["clips"].items():
    sp = [spec_shot(s) for s in shots]
    sp[-1].setdefault("post", 0.9)
    # sonuç klibi en az ~5 sn: tek kareli kısa kliplerde son kareyi tut
    sp[-1].setdefault("min", 5.0 if len(sp) == 1 else 3.2)
    jobs.append(dict(name=f"{tag}_clip_{k}", shots=sp))
os.makedirs(f"{V}/spec", exist_ok=True)
only = sys.argv[2] if len(sys.argv) > 2 else None
for j in jobs:
    if only and only not in j["name"]: continue
    f = f"{V}/spec/{j['name']}.json"; json.dump(j, open(f,"w"), indent=1)
    subprocess.run(["python3",f"{V}/bin/render.py",f,f"{V}/out"],check=True)
