# python3 emit.py <day> <outdir>: writes img_<day>.json {requests:[...]}, dlg_<day>.json {params} and turns_<day>.json
import json, sys, os
sys.argv_ = sys.argv
from compile import *
day = int(sys.argv_[1]); od = sys.argv_[2]; os.makedirs(od, exist_ok=True)
reqs = image_requests(day)
skip = set(sys.argv_[3].split(',')) if len(sys.argv_) > 3 else set()
reqs = [r for r in reqs if r['id'] not in skip]
json.dump({"requests": [dict(index=i, params=r['params']) for i, r in enumerate(reqs)], "ids": [r['id'] for r in reqs]}, open(f"{od}/img_{day:02d}.json", "w"), indent=1)
json.dump({"params": dict(model='elevenlabs_v4', prompt=f"Hold the Hatch day {day} dialogue", dialogue=dialogue(day), folder_id=FOLDER, use_unlim=False)}, open(f"{od}/dlg_{day:02d}.json", "w"), indent=1)
json.dump([t['text'] for t in turns(day)], open(f"{od}/turns_{day:02d}.json", "w"))
print(day, len(reqs), "images", len(turns(day)), "turns")
