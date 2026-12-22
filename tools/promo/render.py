#!/usr/bin/env python3
"""Hold the Hatch — 60 s 16:9 trailer renderer.
Usage: render.py scenes            -> renders every scene to scenes/NN.mp4
       render.py still t1 t2 ...  -> writes stills/t.jpg at global times
       render.py scene N          -> renders one scene
"""
import sys, os, math, subprocess, functools
sys.path.insert(0, '/home/user/py')
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont

R = '/home/user/promo/'
SRC = R + 'src/'
SH = R + 'shots/'
GS = R + 'keep/g2/'
FONT = os.environ.get('HTH_FONTS', '/home/user/hth/assets/fonts/')
W, H, FPS = 1920, 1080, 30

# palette (BGR)
CANVAS = (27, 29, 30)
PAPER = (214, 230, 237)
ACCENT = (74, 184, 232)
SOFT = (150, 160, 168)
PAPER_RGB = (237, 230, 214)
ACCENT_RGB = (232, 184, 74)
SOFT_RGB = (168, 160, 150)

# ---------------------------------------------------------------- helpers
def ease(x):
    x = min(1.0, max(0.0, x)); return 1 - (1 - x) ** 3
def ramp(t, a, b):
    if b <= a: return 1.0 if t >= a else 0.0
    return min(1.0, max(0.0, (t - a) / (b - a)))
def window(t, a, b, fi=0.15, fo=0.15):
    return min(ramp(t, a, a + fi), 1 - ramp(t, b - fo, b))

@functools.lru_cache(None)
def font(name, size):
    return ImageFont.truetype(FONT + name, size)

@functools.lru_cache(None)
def text_img(s, fname, size, rgb, track=0, shadow=True):
    f = font(fname, size)
    # measure with tracking
    chars = list(s)
    widths = [f.getlength(c) for c in chars]
    tw = int(sum(widths) + track * max(0, len(chars) - 1)) + 40
    asc, desc = f.getmetrics()
    th = asc + desc + 40
    im = Image.new('RGBA', (tw, th), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    def draw(off, col):
        x = 20 + off[0]
        for c, w in zip(chars, widths):
            d.text((x, 20 + off[1]), c, font=f, fill=col)
            x += w + track
    if shadow:
        sh = Image.new('RGBA', im.size, (0, 0, 0, 0)); d2 = ImageDraw.Draw(sh)
        x = 20 + 3
        for c, w in zip(chars, widths):
            d2.text((x, 20 + 5), c, font=f, fill=(0, 0, 0, 170)); x += w + track
        a = np.array(sh); a[..., 3] = cv2.GaussianBlur(a[..., 3], (0, 0), max(2, size / 22)); sh = Image.fromarray(a)
        im = Image.alpha_composite(sh, im); d = ImageDraw.Draw(im)
    draw((0, 0), rgb + (255,))
    a = np.array(im)
    ys, xs = np.where(a[..., 3] > 0)
    a = a[max(0, ys.min() - 6):ys.max() + 8, max(0, xs.min() - 6):xs.max() + 8]
    return cv2.cvtColor(a, cv2.COLOR_RGBA2BGRA)

def blit(dst, src, x, y, alpha=1.0):
    """alpha-composite BGRA src onto BGR dst at top-left (x,y)."""
    if alpha <= 0.003: return
    h, w = src.shape[:2]
    x, y = int(round(x)), int(round(y))
    x0, y0, x1, y1 = max(0, x), max(0, y), min(dst.shape[1], x + w), min(dst.shape[0], y + h)
    if x0 >= x1 or y0 >= y1: return
    s = src[y0 - y:y1 - y, x0 - x:x1 - x]
    a = s[..., 3:4].astype(np.float32) * (alpha / 255.0)
    roi = dst[y0:y1, x0:x1].astype(np.float32)
    dst[y0:y1, x0:x1] = (roi * (1 - a) + s[..., :3].astype(np.float32) * a).astype(np.uint8)

def blit_rgb(dst, src, x, y, alpha=1.0, mask=None):
    h, w = src.shape[:2]
    x, y = int(round(x)), int(round(y))
    x0, y0, x1, y1 = max(0, x), max(0, y), min(dst.shape[1], x + w), min(dst.shape[0], y + h)
    if x0 >= x1 or y0 >= y1 or alpha <= 0.003: return
    s = src[y0 - y:y1 - y, x0 - x:x1 - x]
    if mask is None and alpha >= 0.999:
        dst[y0:y1, x0:x1] = s; return
    a = np.full(s.shape[:2] + (1,), alpha, np.float32) if mask is None else (mask[y0 - y:y1 - y, x0 - x:x1 - x, None].astype(np.float32) / 255.0 * alpha)
    roi = dst[y0:y1, x0:x1].astype(np.float32)
    dst[y0:y1, x0:x1] = (roi * (1 - a) + s.astype(np.float32) * a).astype(np.uint8)

def ctext(dst, s, fname, size, rgb, cx, cy, alpha=1.0, track=0, anchor='c', scale=1.0):
    im = text_img(s, fname, size, rgb, track)
    if scale != 1.0:
        im = cv2.resize(im, None, fx=scale, fy=scale, interpolation=cv2.INTER_LINEAR)
    h, w = im.shape[:2]
    x = cx - w / 2 if anchor == 'c' else (cx if anchor == 'l' else cx - w)
    blit(dst, im, x, cy - h / 2, alpha)
    return w, h

def typed(s, t, t0, cps=22):
    n = int(max(0, (t - t0)) * cps)
    return s[:n]

@functools.lru_cache(None)
def round_mask(w, h, r):
    m = np.zeros((h, w), np.uint8)
    cv2.rectangle(m, (r, 0), (w - r - 1, h - 1), 255, -1)
    cv2.rectangle(m, (0, r), (w - 1, h - r - 1), 255, -1)
    for cx, cy in ((r, r), (w - r - 1, r), (r, h - r - 1), (w - r - 1, h - r - 1)):
        cv2.circle(m, (cx, cy), r, 255, -1, cv2.LINE_AA)
    return m

@functools.lru_cache(None)
def shadow_img(w, h, r, blur=28, op=0.6):
    pad = blur * 3
    m = np.zeros((h + 2 * pad, w + 2 * pad), np.uint8)
    m[pad:pad + h, pad:pad + w] = round_mask(w, h, r)
    m = cv2.GaussianBlur(m, (0, 0), blur)
    out = np.zeros(m.shape + (4,), np.uint8)
    out[..., 3] = (m * op).astype(np.uint8)
    return out, pad

@functools.lru_cache(None)
def phone_frame(sw, sh, bez=14, r=46):
    w, h = sw + 2 * bez, sh + 2 * bez
    im = np.zeros((h, w, 4), np.uint8)
    m = round_mask(w, h, r)
    im[..., :3] = (16, 16, 17); im[..., 3] = m
    # edge highlight
    edge = np.zeros((h, w), np.uint8)
    cv2.rectangle(edge, (0, 0), (w - 1, h - 1), 0, -1)
    em = cv2.subtract(m, cv2.erode(m, np.ones((5, 5), np.uint8)))
    im[em > 0, :3] = (70, 72, 74)
    return im

def panel(dst, img, x, y, w, h, r=22, alpha=1.0, border=True, shadow=True):
    """draw a 9:16-ish image inside rounded rect with shadow."""
    if alpha <= 0.003: return
    if shadow:
        s, pad = shadow_img(w, h, r)
        blit(dst, s, x - pad + 6, y - pad + 14, alpha)
    im = cv2.resize(img, (w, h), interpolation=cv2.INTER_AREA)
    blit_rgb(dst, im, x, y, alpha, round_mask(w, h, r))
    if border:
        b = np.zeros((h, w, 4), np.uint8)
        m = round_mask(w, h, r)
        em = cv2.subtract(m, cv2.erode(m, np.ones((5, 5), np.uint8)))
        b[em > 0] = (190, 205, 212, 120)
        blit(dst, b, x, y, alpha)

def phone(dst, screen, cx, cy, sh, alpha=1.0, dy=0):
    sw = int(round(sh * 9 / 16)); bez = 14
    fr = phone_frame(sw, sh, bez)
    x, y = cx - fr.shape[1] / 2, cy - fr.shape[0] / 2 + dy
    s, pad = shadow_img(fr.shape[1], fr.shape[0], 46, 34, 0.7)
    blit(dst, s, x - pad + 8, y - pad + 18, alpha)
    blit(dst, fr, x, y, alpha)
    sc = cv2.resize(screen, (sw, sh), interpolation=cv2.INTER_AREA)
    blit_rgb(dst, sc, x + bez, y + bez, alpha, round_mask(sw, sh, 34))
    return x + bez, y + bez, sw / 390.0  # screen origin and css->px scale

def tap(dst, x, y, t, t0, rad=46):
    p = (t - t0) / 0.55
    if p < 0 or p > 1: return
    ov = dst.copy()
    r = int(18 + rad * ease(p))
    cv2.circle(ov, (int(x), int(y)), r, ACCENT, 5, cv2.LINE_AA)
    cv2.circle(ov, (int(x), int(y)), 14, PAPER, -1, cv2.LINE_AA)
    a = (1 - p) * 0.9
    cv2.addWeighted(ov, a, dst, 1 - a, 0, dst)

# ---------------------------------------------------------------- sources
class Clip:
    def __init__(self, name):
        self.path = SRC + name + '.mp4'; self.cap = None; self.pos = None; self.last = None
    def at(self, t):
        f = int(round(t * FPS))
        if self.cap is None or self.pos is None or f < self.pos or f > self.pos + 45:
            if self.cap is None: self.cap = cv2.VideoCapture(self.path)
            self.cap.set(cv2.CAP_PROP_POS_FRAMES, max(0, f)); self.pos = f; ok, self.last = self.cap.read()
            if not ok: raise RuntimeError(self.path + ' read fail at %s' % t)
            return self.last
        while self.pos < f:
            ok, fr = self.cap.read()
            if not ok: break
            self.last = fr; self.pos += 1
        return self.last

_clips = {}
def clip(name):
    if name not in _clips: _clips[name] = Clip(name)
    return _clips[name]

def frame_of(name, t):
    fr = clip(name).at(t)
    if fr.shape[0] != 1920 or fr.shape[1] != 1080: fr = cv2.resize(fr, (1080, 1920))
    return fr

def bleed(src, yc=0.5, zoom=1.0, xc=0.5):
    """16:9 crop of a 1080x1920 frame, zoom>=1 pushes in."""
    cw = 1080 / zoom; ch = cw * 9 / 16
    cx = xc * 1080; cy = yc * 1920
    x0 = min(max(0, cx - cw / 2), 1080 - cw); y0 = min(max(0, cy - ch / 2), 1920 - ch)
    M = np.float32([[W / cw, 0, -x0 * W / cw], [0, H / ch, -y0 * H / ch]])
    out = cv2.warpAffine(src, M, (W, H), flags=cv2.INTER_CUBIC)
    bl = cv2.GaussianBlur(out, (0, 0), 2.2)
    return cv2.addWeighted(out, 1.35, bl, -0.35, 0)

def blurbg(src, dark=0.35):
    sm = cv2.resize(src, (108, 192), interpolation=cv2.INTER_AREA)
    sm = cv2.GaussianBlur(sm, (0, 0), 6)
    crop = sm[60:121]  # middle band 108x61 ≈16:9
    big = cv2.resize(crop, (W, H), interpolation=cv2.INTER_LINEAR)
    return cv2.convertScaleAbs(big, alpha=dark)

@functools.lru_cache(None)
def shot(name):
    p = SH + name + '.jpg' if os.path.exists(SH + name + '.jpg') else GS + name + '.jpg'
    return cv2.imread(p)

# ---------------------------------------------------------------- finish layers
_rng = np.random.default_rng(7)
GRAIN = [(_rng.normal(128, 22, (H, W)).clip(0, 255).astype(np.uint8)) for _ in range(4)]
GRAIN = [cv2.merge([g, g, g]) for g in GRAIN]
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
_v = 1 - 0.55 * (((xx - W / 2) / (W * 0.62)) ** 2 + ((yy - H / 2) / (H * 0.72)) ** 2)
VIG = cv2.merge([(np.clip(_v, 0.25, 1) * 255).astype(np.uint8)] * 3)
del yy, xx, _v

def finish(img, fi, grain=0.07):
    img = cv2.multiply(img, VIG, scale=1 / 255.0)
    img = cv2.addWeighted(img, 1.0, GRAIN[fi % 4], grain, -128 * grain)
    return img

# subtitles (TR) — global times
SUBS = [
    (0.50, 2.90, 'Çoğu dizi senden sadece izlemeni ister.'),
    (3.30, 5.55, 'Bu, karar vermeni istiyor.'),
    (6.40, 8.30, 'Gri Ateş havada.'),
    (8.75, 11.60, 'Aydın ailesinin sığınağa inmek için dakikaları var.'),
    (12.60, 13.75, 'Beş oda.'),
    (14.22, 15.65, 'Taşıyabileceğin on eşya.'),
    (16.11, 17.20, 'Seçim senin.'),
    (22.70, 24.70, 'Sonra kapak kapanır.'),
    (27.40, 30.80, 'Her gün yeni bir bölüm, yapay zekâyla üretildi.'),
    (31.24, 34.95, 'Oyunda verdiğin her karar, sonra olacakları değiştirir.'),
    (35.60, 36.95, 'Bu akşam kim yiyecek?'),
    (37.32, 38.50, 'Kapıyı kim açacak?'),
    (38.95, 40.55, 'Griliğe kim çıkacak?'),
    (41.20, 42.35, 'Yirmi gün.'),
    (42.81, 44.05, 'On son.'),
    (44.39, 45.70, 'Dört sır.'),
    (51.00, 52.20, 'Hold the Hatch.'),
    (52.58, 53.90, 'Oynadığın dizi.'),
    (55.40, 59.20, 'Tarayıcında hemen oyna: QR kodu okut.'),
]

@functools.lru_cache(None)
def sub_img(s):
    f = font('Inter-600.ttf', 40)
    tw = int(f.getlength(s)); asc, desc = f.getmetrics()
    pw, ph = 26, 12
    w, h = tw + 2 * pw, asc + desc + 2 * ph
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, w - 1, h - 1), 12, fill=(14, 13, 12, 190))
    d.text((pw, ph - 2), s, font=f, fill=PAPER_RGB + (255,))
    return cv2.cvtColor(np.array(im), cv2.COLOR_RGBA2BGRA)

def subtitles(img, t):
    for a, b, s in SUBS:
        if a - 0.1 <= t <= b + 0.1:
            al = window(t, a - 0.08, b + 0.08, 0.12, 0.12)
            im = sub_img(s)
            blit(img, im, (W - im.shape[1]) / 2, H - 62 - im.shape[0], al)

# ---------------------------------------------------------------- scenes
def blank():
    return np.full((H, W, 3), CANVAS, np.uint8)

def s_hook(t):
    if t < 2.95:
        img = np.zeros((H, W, 3), np.uint8)
        img[:] = (12, 12, 13)
        s1 = typed('Most series ask you to', t, 0.55, 24)
        if s1: ctext(img, s1, 'SpecialElite-Regular.ttf', 66, SOFT_RGB, 960, 430, 1, anchor='c')
        if t > 1.95:
            k = ease((t - 1.95) / 0.25)
            ctext(img, 'WATCH.', 'SpecialElite-Regular.ttf', 190, PAPER_RGB, 960, 590, k, scale=1.12 - 0.12 * k)
        return img
    fr = frame_of('d00_ep', 0.4 + (t - 2.95))
    img = bleed(fr, yc=0.47, zoom=1.0 + 0.05 * (t - 2.95))
    img = cv2.convertScaleAbs(img, alpha=0.42)
    s2 = typed('This one asks you to', t, 3.3, 24)
    if s2: ctext(img, s2, 'SpecialElite-Regular.ttf', 66, PAPER_RGB, 960, 640)
    if t > 4.72:
        k = ease((t - 4.72) / 0.22)
        ctext(img, 'DECIDE.', 'SpecialElite-Regular.ttf', 220, ACCENT_RGB, 960, 805, k, scale=1.25 - 0.25 * k)
    fo = ramp(t, 5.85, 6.2)
    if fo > 0: img = cv2.convertScaleAbs(img, alpha=1 - fo)
    return img

def lower_tag(img, t, t0, s1, s2=None):
    a = ramp(t, t0, t0 + 0.3)
    s = typed(s1, t, t0, 30)
    if s: ctext(img, s, 'Inter-800.ttf', 30, ACCENT_RGB, 110, 110, a, track=5, anchor='l')
    if s2:
        s = typed(s2, t, t0 + 0.5, 30)
        if s: ctext(img, s, 'SpecialElite-Regular.ttf', 46, PAPER_RGB, 110, 160, a, anchor='l')

def s_day0(t):
    # 6.2 -> 12.4
    if t < 9.0:
        img = bleed(frame_of('d00_ep', 28.2 + (t - 6.2)), yc=0.34, zoom=1.0 + 0.04 * (t - 6.2))
    elif t < 10.7:
        img = bleed(frame_of('d00_ep', 47.0 + (t - 9.0)), yc=0.26, zoom=1.03)
    else:
        img = bleed(frame_of('d00_ep', 56.2 + (t - 10.7)), yc=0.56, zoom=1.0 + 0.05 * (t - 10.7))
    lower_tag(img, t, 6.5, 'DAY 0', 'The last minutes')
    fi = 1 - ramp(t, 6.2, 6.55)
    if fi > 0: img = cv2.convertScaleAbs(img, alpha=1 - fi)
    return img

SITE_SEQ = [  # (start, shot, tap(css x,y) or None, tap time)
    (12.40, 's02_kitchen', (75, 132), 13.55),
    (13.85, 's03_kitchen_picked', None, None),
    (15.00, 's_garage_picked', None, None),
    (16.20, 's_living_picked', None, None),
    (17.40, 's10_shed', (228, 482), 17.95),
    (18.40, 's13_piles', (195, 290), 19.15),
]

def s_site(t):
    # 12.4 -> 20.0
    img = blurbg(frame_of('d00_ep', 56.0 + (t - 12.4) * 0.5), 0.33)
    # left kinetic lines
    lines = [(12.6, '5 rooms.', PAPER_RGB), (14.22, '10 things.', PAPER_RGB), (16.11, 'Your call.', ACCENT_RGB)]
    for i, (a, s, c) in enumerate(lines):
        k = ease((t - a) / 0.3)
        if t >= a:
            ctext(img, s, 'SpecialElite-Regular.ttf', 118, c, 170 + (1 - k) * -40, 330 + i * 165, k * (1 - ramp(t, 19.4, 19.9)), anchor='l')
    # phone
    cur = None; nxt = None
    for i, (a, nm, tp, tt) in enumerate(SITE_SEQ):
        if t >= a: cur = i
    a, nm, tp, tt = SITE_SEQ[cur]
    scr = shot(nm)
    if cur > 0 and t - a < 0.18:
        prev = shot(SITE_SEQ[cur - 1][1])
        scr = cv2.addWeighted(scr, (t - a) / 0.18, prev, 1 - (t - a) / 0.18, 0)
    ent = ease((t - 12.4) / 0.6)
    ox, oy, sc = phone(img, scr, 1330, 505, 860, 1.0, dy=(1 - ent) * 700)
    for (a2, nm2, tp2, tt2) in SITE_SEQ:
        if tp2: tap(img, ox + tp2[0] * sc * 2 / 2, oy + tp2[1] * sc, t, tt2)
    fo = ramp(t, 19.75, 20.0)
    if fo > 0: img = cv2.convertScaleAbs(img, alpha=1 - fo * 0.6)
    return img

def s_hatch(t):
    # 20.0 -> 26.5
    if t < 22.6:
        img = bleed(frame_of('d00_ep', 37.0 + (t - 20.0)), yc=0.47, zoom=1.0 + 0.06 * (t - 20.0))
    else:
        img = bleed(frame_of('d01_ep_A_day1only', 62.0 + (t - 22.6)), yc=0.22, zoom=1.0 + 0.05 * (t - 22.6))
    fi = 1 - ramp(t, 20.0, 20.3)
    fo = ramp(t, 24.6, 25.3)
    a = max(fi * 0.6, fo)
    if a > 0: img = cv2.convertScaleAbs(img, alpha=1 - a)
    return img

def s_day1(t):
    # 26.5 -> 27.4 slam
    img = np.zeros((H, W, 3), np.uint8); img[:] = (12, 12, 13)
    dt = t - 26.5
    sh = max(0, 1 - dt / 0.45)
    ox = int(math.sin(dt * 90) * 18 * sh); oy = int(math.cos(dt * 77) * 12 * sh)
    k = ease(dt / 0.12)
    ctext(img, 'DAY 1', 'SpecialElite-Regular.ttf', 230, ACCENT_RGB, 960 + ox, 520 + oy, k, scale=1.3 - 0.3 * k)
    ctext(img, '/ 20', 'SpecialElite-Regular.ttf', 70, SOFT_RGB, 960 + ox, 680 + oy, ramp(dt, 0.15, 0.4))
    if dt < 0.08:
        img = cv2.addWeighted(img, 0.4, np.full_like(img, 235), 0.6, 0)
    return img

def label(img, s, cx, y, a, col=ACCENT_RGB):
    ctext(img, s, 'Inter-800.ttf', 28, col, cx, y, a, track=6)

def s_merge(t):
    # 27.4 -> 35.4
    swap = 32.15
    epi_name, epi_t = ('d01_ep_A_day1only', 33.0 + (t - 27.4)) if t < swap else ('d01_clip_A', min(6.4, 0.2 + (t - swap)))
    ef = frame_of(epi_name, epi_t)
    img = blurbg(ef, 0.28)
    ent = ease((t - 27.4) / 0.6)
    ph = 760; pw = int(ph * 9 / 16)
    lx = 600 - pw / 2 - (1 - ent) * 500; ty = 140
    panel(img, ef, int(lx), ty, pw, ph, alpha=ent)
    if t >= swap and t - swap < 0.12:
        img = cv2.addWeighted(img, 0.7, np.full_like(img, 235), 0.3, 0)
    label(img, 'AI EPISODE' if t < swap else 'WHAT HAPPENED', 600, 96, ent)
    scr = shot('g07') if t < swap else shot('g09')
    if abs(t - swap) < 0.15 and t >= swap:
        scr = cv2.addWeighted(shot('g09'), (t - swap) / 0.15, shot('g07'), 1 - (t - swap) / 0.15, 0)
    ox, oy, sc = phone(img, scr, 1320, ty + ph / 2, ph, ent, dy=(1 - ent) * 600)
    label(img, 'YOUR CHOICE' if t < swap else 'IT COUNTS', 1320, 96, ent, PAPER_RGB)
    tap(img, ox + 208 * sc, oy + 556 * sc, t, 31.55, 60)
    # connector
    a = ease((t - 28.4) / 0.5)
    if a > 0:
        x0, x1, yc = 600 + pw / 2 + 40, 1320 - pw / 2 - 54, ty + ph / 2
        ov = img.copy()
        n = 9; off = (t * 120) % ((x1 - x0) / n)
        for i in range(n + 1):
            xa = x0 + i * (x1 - x0) / n + off - (x1 - x0) / n
            xb = xa + (x1 - x0) / n * 0.5
            xa, xb = max(x0, xa), min(x1, xb)
            if xb > xa: cv2.line(ov, (int(xa), int(yc)), (int(xb), int(yc)), ACCENT, 4, cv2.LINE_AA)
        cv2.circle(ov, (int((x0 + x1) / 2), int(yc)), 34, (30, 30, 32), -1, cv2.LINE_AA)
        cv2.circle(ov, (int((x0 + x1) / 2), int(yc)), 34, ACCENT, 3, cv2.LINE_AA)
        cv2.addWeighted(ov, a, img, 1 - a, 0, img)
        ctext(img, '+', 'Inter-800.ttf', 50, ACCENT_RGB, (x0 + x1) / 2, yc - 3, a)
    fo = ramp(t, 35.15, 35.4)
    if fo > 0: img = cv2.convertScaleAbs(img, alpha=1 - fo)
    return img

TRIP = [(35.6, 'd02_ep', 6.6, 'Who eats?'), (37.32, 'd08_ep', 12.6, 'Who opens?'), (38.95, 'd07_ep', 8.6, 'Who goes out?')]

def s_trip(t):
    # 35.4 -> 40.5
    img = blank()
    ph = 800; pw = int(ph * 9 / 16); gap = 60
    total = 3 * pw + 2 * gap; x0 = (W - total) / 2; y0 = 70
    for i, (a, nm, st, cap) in enumerate(TRIP):
        if t < a - 0.05: continue
        k = ease((t - a) / 0.45)
        fr = frame_of(nm, st + (t - a))
        x = x0 + i * (pw + gap); y = y0 + (1 - k) * 80
        panel(img, fr, int(x), int(y), pw, ph, alpha=k)
        # caption gradient
        g = np.zeros((220, pw, 4), np.uint8); g[..., 3] = np.linspace(0, 210, 220, dtype=np.uint8)[:, None]
        g[..., 3] = cv2.bitwise_and(g[..., 3], round_mask(pw, ph, 22)[ph - 220:])
        blit(img, g, x, y + ph - 220, k)
        ctext(img, cap, 'SpecialElite-Regular.ttf', 58, PAPER_RGB if i < 2 else ACCENT_RGB, x + pw / 2, y + ph - 70, k)
    return img

MONT = [('d07_ep', 2.0, 0.30), ('d14_ep', 0.4, 0.42), ('d15_ep', 8.4, 0.36), ('d01_ep_A_day1only', 8.4, 0.40),
        ('d16_ep', 19.4, 0.35), ('d00_ep', 47.4, 0.24), ('d07_ep', 14.0, 0.30), ('d03_ep_A', 20.0, 0.30),
        ('d18_ep', 3.5, 0.40), ('d03_ep_A', 0.4, 0.45), ('d12_ep', 16.0, 0.30), ('d09_ep', 13.8, 0.33),
        ('d15_ep', 26.4, 0.38), ('d20_ep_A', 5.0, 0.42)]

def s_numbers(t):
    # 40.5 -> 46.2
    dt = t - 40.5
    # accelerating cuts
    cuts = []; acc = 0.0; d = 0.55
    for i in range(len(MONT)):
        cuts.append(acc); acc += d; d = max(0.3, d * 0.93)
    idx = max(i for i, c in enumerate(cuts) if dt >= c) if dt >= 0 else 0
    nm, st, yc = MONT[idx % len(MONT)]
    img = bleed(frame_of(nm, st + (dt - cuts[idx])), yc=yc, zoom=1.04 + 0.05 * (dt - cuts[idx]))
    img = cv2.convertScaleAbs(img, alpha=0.5)
    if dt < 0.07: img = cv2.addWeighted(img, 0.5, np.full_like(img, 235), 0.5, 0)
    for a, b, n, lab in [(41.2, 42.75, '20', 'DAYS'), (42.81, 44.35, '10', 'ENDINGS'), (44.39, 46.2, '4', 'SECRETS')]:
        if a - 0.02 <= t < b:
            k = ease((t - a) / 0.18)
            ctext(img, n, 'Inter-800.ttf', 330, PAPER_RGB, 960, 470, k, scale=1.2 - 0.2 * k)
            ctext(img, lab, 'SpecialElite-Regular.ttf', 92, ACCENT_RGB, 960, 700, ramp(t, a + 0.08, a + 0.3), track=10)
    return img

STRIP = [('d07_ep', 1.0), ('d14_ep', 0.2), ('d08_ep', 12.0), ('d00_ep', 47.0), ('d01_ep_A_day1only', 8.0),
         ('d03_ep_A', 19.5), ('d18_ep', 3.0), ('d15_ep', 8.0), ('d09_ep', 13.0), ('d05_ep_A', 8.5)]

def s_strip(t):
    # 46.2 -> 50.6
    img = blank()
    dt = t - 46.2
    ph = 600; pw = int(ph * 9 / 16); gap = 36; step = pw + gap
    off = -dt * 230 + 40
    y = (H - ph) / 2 + 10
    for i, (nm, st) in enumerate(STRIP):
        x = off + i * step
        if x > W or x + pw < 0: continue
        panel(img, frame_of(nm, st + dt), int(x), int(y), pw, ph, r=18, shadow=False)
    a1 = ramp(t, 46.4, 46.8) * (1 - ramp(t, 50.1, 50.5))
    ctext(img, 'Every episode made with AI.', 'SpecialElite-Regular.ttf', 66, PAPER_RGB, 960, 125, a1)
    a2 = ramp(t, 48.1, 48.5) * (1 - ramp(t, 50.1, 50.5))
    ctext(img, 'Every choice made by you.', 'SpecialElite-Regular.ttf', 66, ACCENT_RGB, 960, 955, a2)
    fo = ramp(t, 50.2, 50.6)
    if fo > 0: img = cv2.convertScaleAbs(img, alpha=1 - fo)
    return img

def s_title(t):
    # 50.6 -> 55.0
    dt = t - 50.6
    fr = frame_of('d00_ep', 36.5 + dt * 0.6)
    img = bleed(fr, yc=0.52, zoom=1.08 + 0.03 * dt)
    img = cv2.convertScaleAbs(img, alpha=0.22 * ramp(t, 50.6, 51.4))
    s = 'HOLD THE HATCH'
    n = int(max(0, t - 51.0) * 16)
    if n > 0: ctext(img, s[:n], 'SpecialElite-Regular.ttf', 168, PAPER_RGB, 960, 455)
    full_w = text_img(s, 'SpecialElite-Regular.ttf', 168, PAPER_RGB, 0).shape[1]
    bw = int(full_w * ease((t - 51.9) / 0.5))
    if bw > 0: cv2.rectangle(img, (int(960 - full_w / 2), 552), (int(960 - full_w / 2 + bw), 560), ACCENT, -1)
    ctext(img, 'Sığınak Günlüğü', 'Inter-600.ttf', 40, SOFT_RGB, 960, 612, ramp(t, 52.0, 52.4), track=2)
    ctext(img, 'The series you play.', 'SpecialElite-Regular.ttf', 72, ACCENT_RGB, 960, 735, ramp(t, 52.58, 52.9))
    return img

@functools.lru_cache(None)
def qr_img():
    import qrcode
    q = qrcode.QRCode(border=2, box_size=10, error_correction=qrcode.constants.ERROR_CORRECT_M)
    q.add_data('https://berkeszr.github.io/siginak-gunlugu/'); q.make(fit=True)
    im = q.make_image(fill_color=(27, 26, 24), back_color=PAPER_RGB).convert('RGB')
    a = cv2.cvtColor(np.array(im), cv2.COLOR_RGB2BGR)
    return cv2.resize(a, (360, 360), interpolation=cv2.INTER_NEAREST)

def s_end(t):
    # 55.0 -> 60.0
    img = blank()
    a = ease((t - 55.0) / 0.4)
    ctext(img, 'PLAY NOW', 'Inter-800.ttf', 34, ACCENT_RGB, 190, 330, a, track=8, anchor='l')
    ctext(img, 'Hold the Hatch', 'SpecialElite-Regular.ttf', 110, PAPER_RGB, 186, 430, a, anchor='l')
    ctext(img, 'In your browser. On your phone.', 'Inter-400.ttf', 40, SOFT_RGB, 190, 530, a, anchor='l')
    ctext(img, 'berkeszr.github.io/siginak-gunlugu', 'SpecialElite-Regular.ttf', 50, ACCENT_RGB, 190, 615, ramp(t, 55.3, 55.7), anchor='l')
    q = qr_img(); qx, qy = 1360, 230
    k = ramp(t, 55.2, 55.6)
    cv2_card = np.full((460, 420, 3), (214, 230, 237), np.uint8)
    blit_rgb(img, cv2_card, qx - 30, qy - 30, k, round_mask(420, 460, 18))
    blit_rgb(img, q, qx, qy, k)
    ctext(img, 'SCAN TO PLAY', 'Inter-800.ttf', 26, (27, 26, 24), qx + 180, qy + 395, k, track=6)
    ctext(img, 'Rafet Kaan Alhan  ·  Berke Sezer', 'Inter-600.ttf', 30, PAPER_RGB, 960, 830, ramp(t, 55.6, 56.0))
    ctext(img, 'Project 13 · AI Soap Opera Studio  ·  Episodes generated with AI (Higgsfield)  ·  Game built in Flutter', 'Inter-400.ttf', 24, SOFT_RGB, 960, 880, ramp(t, 55.8, 56.2))
    fo = ramp(t, 59.35, 60.0)
    if fo > 0: img = cv2.convertScaleAbs(img, alpha=1 - fo)
    return img

SCENES = [
    (0.0, 6.2, s_hook), (6.2, 12.4, s_day0), (12.4, 20.0, s_site), (20.0, 26.5, s_hatch),
    (26.5, 27.4, s_day1), (27.4, 35.4, s_merge), (35.4, 40.5, s_trip), (40.5, 46.2, s_numbers),
    (46.2, 50.6, s_strip), (50.6, 55.0, s_title), (55.0, 60.0, s_end),
]

def render_at(t, fi):
    for a, b, fn in SCENES:
        if a <= t < b or (fn is s_end and t >= a):
            img = fn(t); break
    img = finish(img, fi, 0.06)
    subtitles(img, t)
    return img

def render_scene(i):
    a, b, fn = SCENES[i]
    f0, f1 = int(round(a * FPS)), int(round(b * FPS))
    os.makedirs(R + 'scenes', exist_ok=True)
    tmp = R + 'scenes/%02d.tmp.mp4' % i
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', '%dx%d' % (W, H), '-r', str(FPS), '-i', '-',
                          '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '17', '-pix_fmt', 'yuv420p', '-profile:v', 'high', '-r', str(FPS), tmp], stdin=subprocess.PIPE)
    for f in range(f0, f1):
        p.stdin.write(render_at(f / FPS, f).tobytes())
    p.stdin.close(); rc = p.wait()
    if rc == 0: os.replace(tmp, R + 'scenes/%02d.mp4' % i)
    print('scene', i, 'rc', rc, flush=True)

if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'still':
        os.makedirs(R + 'stills', exist_ok=True)
        for s in sys.argv[2:]:
            t = float(s); img = render_at(t, int(t * FPS))
            cv2.imwrite(R + 'stills/%05.2f.jpg' % t, img, [cv2.IMWRITE_JPEG_QUALITY, 85])
    elif cmd == 'scene':
        for s in sys.argv[2:]: render_scene(int(s))
    elif cmd == 'scenes':
        for i in range(len(SCENES)): render_scene(i)
