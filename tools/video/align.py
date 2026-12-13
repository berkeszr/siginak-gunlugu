# usage: python3 align.py audio.mp3 turns.json out.json
# turns.json: list of strings (spoken text, in order). out: list of [start,end]
import sys, json, re, difflib
from faster_whisper import WhisperModel
audio, tj, out = sys.argv[1:4]
turns = json.load(open(tj))
norm = lambda w: re.sub(r"[^a-z0-9]", "", w.lower())
m = WhisperModel("small.en", device="cpu", compute_type="int8")
segs, _ = m.transcribe(audio, word_timestamps=True, beam_size=5, vad_filter=False,
                       initial_prompt=" ".join(turns)[:800])
W = []
for s in segs:
    for w in s.words:
        n = norm(w.word)
        if n: W.append((n, w.start, w.end))
S = []  # (word, turn index)
for i, t in enumerate(turns):
    for w in t.split():
        n = norm(w)
        if n: S.append((n, i))
sm = difflib.SequenceMatcher(None, [x[0] for x in S], [x[0] for x in W], autojunk=False)
mp = {}
for a, b, size in sm.get_matching_blocks():
    for k in range(size): mp[a+k] = b+k
res = []
for i in range(len(turns)):
    idx = [j for j, (_, ti) in enumerate(S) if ti == i]
    hit = [mp[j] for j in idx if j in mp]
    cov = len(hit) / max(1, len(idx))
    res.append({"start": W[min(hit)][1] if hit else None, "end": W[max(hit)][2] if hit else None, "cov": round(cov, 2)})
# fill gaps by neighbours
for i, r in enumerate(res):
    if r["start"] is None:
        prev = next((res[k]["end"] for k in range(i-1, -1, -1) if res[k]["end"] is not None), 0)
        nxt = next((res[k]["start"] for k in range(i+1, len(res)) if res[k]["start"] is not None), None)
        r["start"], r["end"] = prev + 0.1, (nxt - 0.1) if nxt else prev + 2
# extend ends to just before next start (to keep tails), capped
for i in range(len(res) - 1):
    nxt = res[i+1]["start"]
    res[i]["end"] = min(max(res[i]["end"], res[i]["end"]), nxt - 0.02)
json.dump(res, open(out, "w"), indent=1)
print(json.dumps([(round(r["start"],2), round(r["end"],2), r["cov"]) for r in res]))
