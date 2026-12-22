#!/usr/bin/env python3
"""Tanıtım filminin dik (9:16, 1080x1920) sürümü. render.py'nin yardımcılarını kullanır, sahneler dik çizilir.
Altyazı basılmaz (site dile göre VTT gösterir; sosyal sürüme ffmpeg ile eklenir).
Kullanım: render_dik.py still t1 t2 ... | scenes | subs"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'render.py'), encoding='utf-8').read()
src = src.replace('W, H, FPS = 1920, 1080, 30', 'W, H, FPS = 1080, 1920, 30').split("if __name__ == '__main__':")[0]
exec(compile(src, 'render.py', 'exec'), globals())
R2 = R + 'dik/'
TW, SANS = 'SpecialElite-Regular.ttf', 'Inter-800.ttf'

def full(src, zoom=1.0, xc=0.5, yc=0.5):
    cw, ch = 1080 / zoom, 1920 / zoom
    x0 = min(max(0, xc * 1080 - cw / 2), 1080 - cw); y0 = min(max(0, yc * 1920 - ch / 2), 1920 - ch)
    return cv2.warpAffine(src, np.float32([[zoom, 0, -x0 * zoom], [0, zoom, -y0 * zoom]]), (W, H), flags=cv2.INTER_CUBIC)

def band(src, w, h, yc):
    ch = int(1080 * h / w); y0 = int(min(max(0, yc * 1920 - ch / 2), 1920 - ch))
    return cv2.resize(src[y0:y0 + ch], (w, h), interpolation=cv2.INTER_AREA)

def grad(img, top=0, bottom=0):
    """üst/alt karartma (yazı okunsun diye)"""
    if top:
        g = np.zeros((top, W, 4), np.uint8); g[..., 3] = np.linspace(215, 0, top).astype(np.uint8)[:, None]; blit(img, g, 0, 0)
    if bottom:
        g = np.zeros((bottom, W, 4), np.uint8); g[..., 3] = np.linspace(0, 215, bottom).astype(np.uint8)[:, None]; blit(img, g, 0, H - bottom)

def bg(src, dark):
    sm = cv2.GaussianBlur(cv2.resize(src, (108, 192), interpolation=cv2.INTER_AREA), (0, 0), 6)
    return cv2.convertScaleAbs(cv2.resize(sm, (W, H), interpolation=cv2.INTER_LINEAR), alpha=dark)

def fade(img, k):
    return img if k <= 0 else cv2.convertScaleAbs(img, alpha=1 - k)

def v_hook(t):
    if t < 2.95:
        img = np.zeros((H, W, 3), np.uint8); img[:] = (12, 12, 13)
        s = typed('Most series ask you to', t, 0.55, 24)
        if s: ctext(img, s, TW, 64, SOFT_RGB, 540, 800)
        if t > 1.95:
            k = ease((t - 1.95) / 0.25); ctext(img, 'WATCH.', TW, 210, PAPER_RGB, 540, 970, k, scale=1.12 - 0.12 * k)
        return img
    img = full(frame_of('d00_ep', 0.4 + (t - 2.95)), 1.0 + 0.04 * (t - 2.95), yc=0.45)
    img = cv2.convertScaleAbs(img, alpha=0.62); grad(img, bottom=900)
    s = typed('This one asks you to', t, 3.3, 24)
    if s: ctext(img, s, TW, 64, PAPER_RGB, 540, 1330)
    if t > 4.72:
        k = ease((t - 4.72) / 0.22); ctext(img, 'DECIDE.', TW, 216, ACCENT_RGB, 540, 1500, k, scale=1.25 - 0.25 * k)
    return fade(img, ramp(t, 5.85, 6.2))

def tag(img, t, t0, a, b):
    grad(img, top=420)
    al = ramp(t, t0, t0 + 0.3)
    ctext(img, a, SANS, 34, ACCENT_RGB, 540, 190, al, track=6)
    s = typed(b, t, t0 + 0.3, 30)
    if s: ctext(img, s, TW, 68, PAPER_RGB, 540, 265, al)

def v_day0(t):
    if t < 9.0: img = full(frame_of('d00_ep', 28.2 + t - 6.2), 1.0 + 0.04 * (t - 6.2), yc=0.4)
    elif t < 10.7: img = full(frame_of('d00_ep', 47.0 + t - 9.0), 1.03)
    else: img = full(frame_of('d00_ep', 56.2 + t - 10.7), 1.0 + 0.05 * (t - 10.7), yc=0.6)
    tag(img, t, 6.5, 'DAY 0', 'The last minutes')
    return fade(img, 1 - ramp(t, 6.2, 6.55))

SITE_SEQ = [(12.40, 's02_kitchen', (70, 483), 13.55), (13.85, 's03_kitchen_picked', None, None), (15.00, 's_garage_picked', None, None),
            (16.20, 's_living_picked', None, None), (17.40, 's10_shed', (195, 409), 17.95), (18.40, 's13_piles', (195, 336), 19.15)]

def v_site(t):
    img = bg(frame_of('d00_ep', 56.0 + (t - 12.4) * 0.5), 0.33)
    for i, (a, s, c) in enumerate([(12.6, '5 rooms.', PAPER_RGB), (14.22, '10 things.', PAPER_RGB), (16.11, 'Your call.', ACCENT_RGB)]):
        k = ease((t - a) / 0.3)
        if t >= a: ctext(img, s, TW, 108, c, 540 + (1 - k) * -40, 150 + i * 128, k)
    cur = max(i for i, q in enumerate(SITE_SEQ) if t >= q[0])
    a, nm, _, _ = SITE_SEQ[cur]; scr = shot(nm)
    if cur > 0 and t - a < 0.18:
        m = (t - a) / 0.18; scr = cv2.addWeighted(scr, m, shot(SITE_SEQ[cur - 1][1]), 1 - m, 0)
    ent = ease((t - 12.4) / 0.6)
    ox, oy, sc = phone(img, scr, 540, 1190, 1270, 1.0, dy=(1 - ent) * 1100)
    for _, _, tp, tt in SITE_SEQ:
        if tp: tap(img, ox + tp[0] * sc, oy + tp[1] * sc, t, tt, 60)
    return fade(img, ramp(t, 19.75, 20.0) * 0.6)

def v_hatch(t):
    if t < 22.6: img = full(frame_of('d00_ep', 37.0 + t - 20.0), 1.0 + 0.06 * (t - 20.0), yc=0.55)
    else: img = full(frame_of('d01_ep_A_day1only', 62.0 + t - 22.6), 1.0 + 0.05 * (t - 22.6), yc=0.2)
    return fade(img, max((1 - ramp(t, 20.0, 20.3)) * 0.6, ramp(t, 24.6, 25.3)))

def v_day1(t):
    img = np.zeros((H, W, 3), np.uint8); img[:] = (12, 12, 13)
    dt = t - 26.5; sh = max(0, 1 - dt / 0.45)
    ox, oy = int(math.sin(dt * 90) * 18 * sh), int(math.cos(dt * 77) * 12 * sh)
    k = ease(dt / 0.12)
    ctext(img, 'DAY 1', TW, 250, ACCENT_RGB, 540 + ox, 900 + oy, k, scale=1.3 - 0.3 * k)
    ctext(img, '/ 20', TW, 80, SOFT_RGB, 540 + ox, 1080 + oy, ramp(dt, 0.15, 0.4))
    if dt < 0.08: img = cv2.addWeighted(img, 0.4, np.full_like(img, 235), 0.6, 0)
    return img

def v_merge(t):
    swap = 32.15
    nm, et = ('d01_ep_A_day1only', 33.0 + (t - 27.4)) if t < swap else ('d01_clip_A', min(6.4, 0.2 + t - swap))
    ef = frame_of(nm, et); img = bg(ef, 0.28)
    ent = ease((t - 27.4) / 0.6)
    ctext(img, 'Watch it.' , TW, 104, PAPER_RGB, 540, 250, ramp(t, 27.7, 28.1))
    ctext(img, 'Then live with it.', TW, 84, ACCENT_RGB, 540, 380, ramp(t, 31.3, 31.7))
    pw, ph = 490, 871; ty = 620
    panel(img, ef, int(30 - (1 - ent) * 500), ty, pw, ph, alpha=ent)
    if 0 <= t - swap < 0.12: img = cv2.addWeighted(img, 0.7, np.full_like(img, 235), 0.3, 0)
    label(img, 'AI EPISODE' if t < swap else 'WHAT HAPPENED', 275, ty - 50, ent)
    if t < swap: scr = shot('g07')
    else:
        m = min(1, (t - swap) / 0.15); scr = cv2.addWeighted(shot('g09'), m, shot('g07'), 1 - m, 0)
    ox, oy, sc = phone(img, scr, 798, ty + ph / 2, 846, ent, dy=(1 - ent) * 900)
    label(img, 'YOUR CHOICE' if t < swap else 'IT COUNTS', 798, ty - 50, ent, PAPER_RGB)
    tap(img, ox + TAP_A[0] * sc, oy + TAP_A[1] * sc, t, 31.55, 60)
    return fade(img, ramp(t, 35.15, 35.4))

def v_trip(t):
    img = blank(); bh = 540; w = 1000
    for i, (a, nm, st, cap, yc) in enumerate([(35.6, 'd02_ep', 6.6, 'Who eats?', 0.53), (37.32, 'd08_ep', 12.6, 'Who opens?', 0.35), (38.95, 'd07_ep', 8.6, 'Who goes out?', 0.50)]):
        if t < a - 0.05: continue
        k = ease((t - a) / 0.4); y = int(90 + i * (bh + 40)); x = int(40 + (1 - k) * (160 if i % 2 == 0 else -160))
        fr = band(frame_of(nm, st + t - a), w, bh, yc)
        g = np.zeros((200, w, 4), np.uint8); g[..., 3] = np.linspace(0, 220, 200).astype(np.uint8)[:, None]; blit(fr, g, 0, bh - 200)
        panel(img, fr, x, y, w, bh, r=26, alpha=k)
        ctext(img, cap, TW, 76, PAPER_RGB if i < 2 else ACCENT_RGB, x + w / 2, y + bh - 70, k)
    return img

VM = [('d07_ep', 2.0), ('d14_ep', 0.4), ('d15_ep', 8.4), ('d01_ep_A_day1only', 8.4), ('d14_ep', 17.8), ('d00_ep', 47.4), ('d07_ep', 14.0),
      ('d03_ep_A', 20.0), ('d04_ep', 0.6), ('d03_ep_A', 0.4), ('d12_ep', 14.0), ('d15_ep', 33.0), ('d15_ep', 26.4), ('d20_ep_A', 5.0)]

def v_numbers(t):
    dt = t - 40.5; cuts = []; acc = 0.0; d = 0.55
    for _ in VM: cuts.append(acc); acc += d; d = max(0.3, d * 0.93)
    i = max(j for j, c in enumerate(cuts) if dt >= c); nm, st = VM[i]
    img = cv2.convertScaleAbs(full(frame_of(nm, st + dt - cuts[i]), 1.03 + 0.05 * (dt - cuts[i]), yc=0.42), alpha=0.55)
    if dt < 0.07: img = cv2.addWeighted(img, 0.5, np.full_like(img, 235), 0.5, 0)
    for a, b, n, lab in [(41.2, 42.75, '20', 'DAYS'), (42.81, 44.35, '10', 'ENDINGS'), (44.39, 46.2, '4', 'SECRETS')]:
        if a - 0.02 <= t < b:
            k = ease((t - a) / 0.18)
            ctext(img, n, SANS, 460, PAPER_RGB, 540, 860, k, scale=1.2 - 0.2 * k)
            ctext(img, lab, TW, 118, ACCENT_RGB, 540, 1170, ramp(t, a + 0.08, a + 0.3), track=10)
    return img

VS = [[('d07_ep', 1.0), ('d14_ep', 0.2), ('d08_ep', 12.0), ('d00_ep', 47.0), ('d01_ep_A_day1only', 8.0)],
      [('d03_ep_A', 19.5), ('d04_ep', 0.3), ('d15_ep', 8.0), ('d09_ep', 13.0), ('d17_ep_A', 6.0)]]

def v_strip(t):
    img = blank(); dt = t - 46.2; ph, pw = 620, 349; step = pw + 30
    for r, row in enumerate(VS):
        for i, (nm, st) in enumerate(row):
            x = 30 + i * step - dt * 170 if r == 0 else W - 30 - pw - i * step + dt * 170
            if x > W or x + pw < 0: continue
            panel(img, frame_of(nm, st + dt), int(x), 330 + r * (ph + 30), pw, ph, r=20, shadow=False)
    out = 1 - ramp(t, 50.1, 50.5)
    ctext(img, 'Every episode', TW, 82, PAPER_RGB, 540, 130, ramp(t, 46.4, 46.8) * out)
    ctext(img, 'made with AI.', TW, 82, PAPER_RGB, 540, 230, ramp(t, 46.4, 46.8) * out)
    ctext(img, 'Every choice', TW, 82, ACCENT_RGB, 540, 1700, ramp(t, 48.1, 48.5) * out)
    ctext(img, 'made by you.', TW, 82, ACCENT_RGB, 540, 1800, ramp(t, 48.1, 48.5) * out)
    return fade(img, ramp(t, 50.2, 50.6))

def v_title(t):
    dt = t - 50.6
    img = full(frame_of('d00_ep', 36.5 + dt * 0.6), 1.08 + 0.03 * dt, yc=0.52)
    img = cv2.convertScaleAbs(img, alpha=0.24 * ramp(t, 50.6, 51.4))
    n = int(max(0, t - 51.0) * 16)
    for j, (s, skip) in enumerate([('HOLD', 0), ('THE HATCH', 5)]):
        k = max(0, min(len(s), n - skip))
        if k: ctext(img, s[:k], TW, 176, PAPER_RGB, 540, 760 + j * 190)
    bw = int(880 * ease((t - 51.9) / 0.5))
    if bw > 0: cv2.rectangle(img, (540 - bw // 2, 1070), (540 + bw // 2, 1079), ACCENT, -1)
    ctext(img, 'The series you play.', TW, 78, ACCENT_RGB, 540, 1180, ramp(t, 52.58, 52.9))
    return img

def v_end(t):
    img = blank(); a = ease((t - 55.0) / 0.4)
    ctext(img, 'PLAY IT FREE IN YOUR BROWSER', SANS, 38, ACCENT_RGB, 540, 620, a, track=4)
    ctext(img, 'Hold the Hatch', TW, 122, PAPER_RGB, 540, 760, a)
    ctext(img, 'berkeszr.github.io', TW, 74, ACCENT_RGB, 540, 930, ramp(t, 55.3, 55.7))
    ctext(img, '/siginak-gunlugu', TW, 74, ACCENT_RGB, 540, 1020, ramp(t, 55.3, 55.7))
    ctext(img, 'Rafet Kaan Alhan  ·  Berke Sezer', 'Inter-600.ttf', 36, PAPER_RGB, 540, 1320, ramp(t, 55.6, 56.0))
    ctext(img, 'Project 13 · AI Soap Opera Studio', 'Inter-400.ttf', 30, SOFT_RGB, 540, 1385, ramp(t, 55.8, 56.2))
    ctext(img, 'Episodes generated with AI (Higgsfield)', 'Inter-400.ttf', 30, SOFT_RGB, 540, 1432, ramp(t, 55.8, 56.2))
    return fade(img, ramp(t, 59.35, 60.0))

TAP_A = tuple(float(x) for x in os.environ.get('HTH_TAP', '208,556').split(','))
VSC = [(0.0, 6.2, v_hook), (6.2, 12.4, v_day0), (12.4, 20.0, v_site), (20.0, 26.5, v_hatch), (26.5, 27.4, v_day1), (27.4, 35.4, v_merge),
       (35.4, 40.5, v_trip), (40.5, 46.2, v_numbers), (46.2, 50.6, v_strip), (50.6, 55.0, v_title), (55.0, 60.0, v_end)]

def at(t, f):
    fn = next((g for a, b, g in VSC if a <= t < b), v_end)
    return finish(fn(t), f, 0.05)

EN = ['Most series ask you to watch.', 'This one asks you to decide.', 'Grey Fever is in the air.', 'The Aydin family has minutes to get underground.', 'Five rooms.',
      'Ten things you can carry.', 'You choose.', 'Then the hatch closes.', 'Every day is a new episode, made with AI.', 'And every choice you make in the game changes what happens next.',
      'Who eats tonight.', 'Who opens the door.', 'Who goes out into the grey.', 'Twenty days.', 'Ten endings.', 'Four secrets.', 'Hold the Hatch.', 'The series you play.']

def subs():
    def ts(x, c='.'): return '%02d:%02d:%06.3f' % (x // 3600, x % 3600 // 60, x % 60) if c == '.' else ('%02d:%02d:%06.3f' % (x // 3600, x % 3600 // 60, x % 60)).replace('.', ',')
    rows = SUBS[:len(EN)]
    for l, tx in (('tr', [r[2] for r in rows]), ('en', EN)):
        open(R2 + 'film_%s.vtt' % l, 'w', encoding='utf-8').write('WEBVTT\n\n' + '\n'.join('%s --> %s line:80%%\n%s\n' % (ts(r[0]), ts(r[1]), x) for r, x in zip(rows, tx)))
        open(R2 + 'film_%s.srt' % l, 'w', encoding='utf-8').write('\n'.join('%d\n%s --> %s\n%s\n' % (i + 1, ts(r[0], ','), ts(r[1], ','), x) for i, (r, x) in enumerate(zip(rows, tx))))

if __name__ == '__main__':
    os.makedirs(R2 + 'scenes', exist_ok=True); os.makedirs(R2 + 'stills', exist_ok=True)
    if sys.argv[1] == 'subs': subs()
    elif sys.argv[1] == 'still':
        for s in sys.argv[2:]:
            t = float(s); cv2.imwrite(R2 + 'stills/%05.2f.jpg' % t, at(t, int(t * FPS)), [cv2.IMWRITE_JPEG_QUALITY, 85])
    else:
        for i in ([int(x) for x in sys.argv[2:]] or range(len(VSC))):
            a, b, _ = VSC[i]; tmp = R2 + 'scenes/%02d.tmp.mp4' % i
            p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', '%dx%d' % (W, H), '-r', str(FPS), '-i', '-',
                                  '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p', '-profile:v', 'high', tmp], stdin=subprocess.PIPE)
            for f in range(int(round(a * FPS)), int(round(b * FPS))): p.stdin.write(at(f / FPS, f).tobytes())
            p.stdin.close()
            if p.wait() == 0: os.replace(tmp, R2 + 'scenes/%02d.mp4' % i)
            print('scene', i, flush=True)
