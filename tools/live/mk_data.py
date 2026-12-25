#!/usr/bin/env python3
"""site/live/data.js ve lib/costs.dart dosyalarını üretir. Metinler story.dart'tan, videolar videos.dart'tan,
gün başına maliyet docs/video_manifest.md'deki kayıttan gelir; elle yazılan tek sayılar aşağıdaki Gün 0-1 kaydı ve ek kalemler."""
import json, os, re
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
rd = lambda p: open(os.path.join(R, p), encoding='utf-8').read()
story, vids, man = rd('lib/game/story.dart'), rd('lib/game/videos.dart'), rd('docs/video_manifest.md')
S = r"T\('((?:\\.|[^'\\])*)',\s*'((?:\\.|[^'\\])*)'\)"
un = lambda s: re.sub(r'\\(.)', r'\1', s)
T = lambda m: {'tr': un(m[0]), 'en': un(m[1])}
days = {0: {'t': {'tr': 'Son dakikalar', 'en': 'The last minutes'},
            'A': {'tr': 'Haber paketi: radyo, konserve, iskambil', 'en': 'The news pile: radio, cans, playing cards'},
            'B': {'tr': 'Bakım paketi: ilk yardım, su, dergi', 'en': 'The care pile: first aid, water, magazine'}}}
parts = re.split(r"\n  Ev\('S(\d\d)', const ", story)
for i in range(1, len(parts), 2):
    d, body = int(parts[i]), parts[i + 1]
    e = {'t': T(re.match(S, body).groups())}
    for k in 'AB':
        head = re.search(r"Opt\('%s', (.*?), \(g\)" % k, body, re.S).group(1)
        L = re.findall(S, head)
        e[k] = T(L[0])
        if len(L) > 1: e[k + '2'] = T(L[1])
    days[d] = e
assert sorted(days) == list(range(21)), sorted(days)

base = re.search(r"videoBaseUrl = '([^']+)'", vids).group(1)
v = {k: f'{base}/{i}.mp4' for k, i in re.findall(r"'(d\d\d_\w+)': '([0-9a-f-]{36})'", vids)}
v.update(re.findall(r"'(d\d\d_\w+)': '(https://[^']+)'", vids))

num = lambda s: float(s.replace(',', '.'))
rows = re.findall(r'^\| (\d+) \| (\d+) × 0,5 \| ([\d,]+) \| ([\d,]+) \|$', man, re.M)
cost = {int(d): (int(f), num(vo), num(t)) for d, f, vo, t in rows}
assert sorted(cost) == list(range(2, 21))
fix = re.search(r'^\| 0–1 \| (\d+) × 0,5 \| ([\d,]+) \| ([\d,]+) \|$', man, re.M)
FIX = (int(fix[1]), num(fix[2]), num(fix[3]))
# Proje dosyası Bölüm 9.1 ve 9.3 (19 ve 21 Kasım). Gün 0'ın ilk 20 karesi Kaan'ın hesabında üretildi, kredisi kayıtlı değil.
cost[0], cost[1] = (8, 4.37, 8.37), (13, 3.45, 9.95)
for d, (f, vo, t) in cost.items(): assert abs(f * .5 + vo - t) < .006, d
total = round(sum(c[2] for c in cost.values()) + FIX[2], 2)
assert abs(sum(c[2] for d, c in cost.items() if d > 1) + FIX[2] - 132.07) < .006
for d, c in cost.items(): days[d]['c'] = c[2]; days[d]['f'] = c[0]

with open(os.path.join(R, 'site/live/data.js'), 'w', encoding='utf-8') as f:
    f.write('// tools/live/mk_data.py üretir; elle düzenleme.\nwindow.LIVE = ' + json.dumps({'days': days, 'videos': v, 'total': total}, ensure_ascii=False, separators=(',', ':')) + ';\n')
with open(os.path.join(R, 'lib/costs.dart'), 'w', encoding='utf-8') as f:
    f.write('// tools/live/mk_data.py üretir; elle düzenleme. Kaynak: docs/video_manifest.md ve proje dosyası Bölüm 9.\n'
            '/// Gün → (üretilen kare, seslendirme kredisi, toplam kredi).\n'
            'const episodeCosts = <int, (int, double, double)>{\n'
            + ''.join(f'  {d}: ({c[0]}, {c[1]}, {c[2]}),\n' for d, c in sorted(cost.items())) + '};\n'
            f'/// Gün 0 ve 1\'in sonradan düzeltilmesi.\nconst episodeFixCost = ({FIX[0]}, {FIX[1]}, {FIX[2]});\nconst episodesTotal = {total};\n')
print('toplam', total, '| video', len(v)); print(json.dumps({d: days[d] for d in (3, 17, 20)}, ensure_ascii=False, indent=1))
