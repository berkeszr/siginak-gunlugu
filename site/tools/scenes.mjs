// Oda sahneleri: elle çizilmiş görünümde SVG katmanları (arka / orta / ön).
// Çalıştır: node scenes.mjs  → assets/scenes/<oda>-<katman>.svg
// Stil: oyunun stil kilidi (kalın, hafif titrek mürekkep çizgi; donuk beton gri, zeytin, okr, pas).
import { createRequire } from 'node:module';
const rough = createRequire(import.meta.url)('roughjs/bundled/rough.cjs.js');
import { writeFileSync, mkdirSync } from 'node:fs';

const W = 1600, H = 900;
const INK = '#1B1A18';
const gen = rough.generator();
let seed = 7;
const base = (o = {}) => ({ stroke: INK, strokeWidth: 4.2, roughness: 1.25, bowing: 0.9, fillStyle: 'solid', seed: seed++, ...o });

class Plane {
  constructor() { this.out = []; this.defs = []; }
  push(drawable) {
    for (const p of gen.toPaths(drawable)) {
      this.out.push(`<path d="${p.d}" stroke="${p.stroke}" stroke-width="${p.strokeWidth}" fill="${p.fill || 'none'}" stroke-linecap="round" stroke-linejoin="round"/>`);
    }
    return this;
  }
  raw(s) { this.out.push(s); return this; }
  rect(x, y, w, h, fill, o = {}) { return this.push(gen.rectangle(x, y, w, h, base({ fill, ...o }))); }
  poly(pts, fill, o = {}) { return this.push(gen.polygon(pts, base({ fill, ...o }))); }
  line(x1, y1, x2, y2, o = {}) { return this.push(gen.line(x1, y1, x2, y2, base(o))); }
  ell(cx, cy, w, h, fill, o = {}) { return this.push(gen.ellipse(cx, cy, w, h, base({ fill, ...o }))); }
  path(d, fill, o = {}) { return this.push(gen.path(d, base({ fill, ...o }))); }
  // Boyalı gölge: titrek tarama, yarı saydam mürekkep
  shade(pts, a = 0.28) { return this.push(gen.polygon(pts, base({ stroke: 'none', fill: `rgba(27,26,24,${a})`, fillStyle: 'hachure', hachureGap: 11, fillWeight: 2.2, hachureAngle: -38 }))); }
  // Yumuşak ışık / sis lekesi (düz SVG gradyan)
  glow(id, cx, cy, r, color, a) {
    this.defs.push(`<radialGradient id="${id}" cx="${cx / W}" cy="${cy / H}" r="${r / W}" gradientUnits="objectBoundingBox"><stop offset="0" stop-color="${color}" stop-opacity="${a}"/><stop offset="1" stop-color="${color}" stop-opacity="0"/></radialGradient>`);
    return this.raw(`<rect x="0" y="0" width="${W}" height="${H}" fill="url(#${id})"/>`);
  }
  svg() {
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}"><defs>${this.defs.join('')}</defs>${this.out.join('')}</svg>`;
  }
}

const save = (name, p) => writeFileSync(`assets/scenes/${name}.svg`, p.svg());
mkdirSync('assets/scenes', { recursive: true });

// Sisli pencere camı
function fogGlass(p, x, y, w, h, id) {
  p.defs.push(`<linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b9b7ae"/><stop offset="1" stop-color="#8f8d85"/></linearGradient>`);
  p.raw(`<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="url(#${id})"/>`);
  for (let i = 0; i < 4; i++) p.ell(x + w * (0.2 + i * 0.22), y + h * (0.55 + (i % 2) * 0.18), w * 0.5, h * 0.22, 'rgba(225,223,215,0.55)', { stroke: 'none' });
  p.rect(x, y, w, h, 'none', { strokeWidth: 7 });
}
function planks(p, y0, y1, color, n = 7) {
  p.rect(-10, y0, W + 20, y1 - y0 + 10, color);
  for (let i = 1; i < n; i++) p.line(-10, y0 + ((y1 - y0) * i) / n, W + 10, y0 + ((y1 - y0) * i) / n, { strokeWidth: 2.2, roughness: 1.8 });
}

// ------------------------------------------------------------------ MUTFAK
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, 740, '#7E8562', { strokeWidth: 0 });
  b.rect(-10, 430, W + 20, 175, '#C9C2AE', { strokeWidth: 2.5 });
  for (let x = 0; x < W; x += 58) b.line(x, 432, x + 4, 604, { strokeWidth: 1.6 });
  for (let y = 490; y < 604; y += 58) b.line(0, y, W, y + 3, { strokeWidth: 1.6 });
  fogGlass(b, 990, 130, 400, 300, 'kg');
  b.line(1190, 130, 1190, 430, { strokeWidth: 6 }); b.line(990, 280, 1390, 280, { strokeWidth: 6 });
  b.poly([[960, 110], [1050, 110], [1030, 470], [950, 480]], '#8A4A30');
  b.poly([[1330, 110], [1420, 110], [1430, 480], [1350, 470]], '#8A4A30');
  b.line(980, 150, 1000, 460, { strokeWidth: 2 }); b.line(1390, 150, 1395, 460, { strokeWidth: 2 });
  b.ell(320, 150, 120, 120, '#EDE6D6'); b.line(320, 150, 320, 108, { strokeWidth: 4 }); b.line(320, 150, 350, 162, { strokeWidth: 4 });
  planks(b, 720, 900, '#5B4B3A', 5);
  b.shade([[0, 720], [W, 720], [W, 760], [0, 770]], 0.3);
  save('kitchen-back', b);

  const m = new Plane();
  // üst dolaplar, kapakları açık
  for (const [x, w] of [[110, 360], [500, 380]]) {
    m.rect(x, 120, w, 230, '#3A3833');
    m.line(x, 200, x + w, 200, { strokeWidth: 3 }); m.line(x, 275, x + w, 275, { strokeWidth: 3 });
    m.poly([[x, 118], [x - 95, 150], [x - 95, 330], [x, 352]], '#6B7041');
    m.poly([[x + w, 118], [x + w + 90, 148], [x + w + 90, 332], [x + w, 352]], '#6B7041');
    m.ell(x - 70, 240, 12, 12, INK); m.ell(x + w + 66, 240, 12, 12, INK);
  }
  // tezgâh
  m.rect(70, 600, 1380, 34, '#B9B2A3');
  m.rect(90, 634, 1340, 120, '#6B7041');
  for (let x = 90; x < 1420; x += 268) { m.line(x, 634, x, 754, { strokeWidth: 3 }); m.rect(x + 120, 660, 28, 8, INK); }
  m.rect(1040, 596, 260, 18, '#8F8D85');
  m.path('M1160 600 Q1160 520 1210 520 L1225 520', 'none', { strokeWidth: 7 });
  // buzdolabı
  m.rect(1450, 220, 150, 540, '#D9D3C4'); m.line(1450, 420, 1600, 420, { strokeWidth: 3 }); m.rect(1470, 300, 10, 70, INK); m.rect(1470, 450, 10, 90, INK);
  m.shade([[1450, 600], [1600, 590], [1600, 760], [1450, 760]], 0.22);
  m.shade([[90, 700], [1430, 700], [1430, 754], [90, 754]], 0.3);
  save('kitchen-mid', m);

  const f = new Plane();
  f.line(800, -10, 800, 120, { strokeWidth: 3 });
  f.poly([[720, 120], [880, 120], [930, 190], [670, 190]], '#A2532E');
  f.glow('kl', 800, 230, 380, '#E8B84A', 0.22);
  f.poly([[0, 560], [150, 560], [170, 900], [0, 900]], '#2B2A27');
  f.poly([[0, 760], [260, 740], [270, 790], [0, 810]], '#3A3833');
  save('kitchen-front', f);
}

// ------------------------------------------------------------------ BANYO
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, 420, '#C9C2AE', { strokeWidth: 0 });
  b.rect(-10, 400, W + 20, 380, '#8FA3A0');
  for (let x = 0; x < W; x += 70) b.line(x, 400, x + 3, 780, { strokeWidth: 1.6 });
  for (let y = 470; y < 780; y += 70) b.line(0, y, W, y + 2, { strokeWidth: 1.6 });
  fogGlass(b, 1180, 110, 240, 190, 'bg');
  for (let x = 0; x < W; x += 100) for (let y = 780; y < 900; y += 100) b.rect(x, y, 100, 100, (x / 100 + y / 100) % 2 ? '#3A3833' : '#B9B2A3', { strokeWidth: 2 });
  save('bathroom-back', b);

  const m = new Plane();
  // dolap, aynalı kapak açık
  m.rect(560, 140, 330, 280, '#3A3833');
  m.line(560, 230, 890, 230, { strokeWidth: 3 }); m.line(560, 320, 890, 320, { strokeWidth: 3 });
  m.poly([[890, 140], [1020, 170], [1020, 400], [890, 420]], '#D9D3C4');
  m.poly([[905, 165], [1005, 188], [1005, 380], [905, 398]], '#9FB3B8', { strokeWidth: 2.5 });
  m.line(925, 200, 985, 330, { stroke: '#EDE6D6', strokeWidth: 3 });
  // lavabo
  m.path('M590 470 L870 470 Q860 560 760 570 L700 570 Q600 560 590 470 Z', '#EDE6D6');
  m.rect(700, 570, 60, 200, '#D9D3C4');
  m.path('M730 470 L730 430 L770 430', 'none', { strokeWidth: 7 });
  // küvet
  m.rect(1040, 560, 560, 200, '#EDE6D6');
  m.line(1040, 120, 1600, 120, { strokeWidth: 5 });
  m.poly([[1060, 120], [1180, 120], [1160, 560], [1070, 560]], '#A2532E');
  // raf
  m.rect(110, 360, 320, 22, '#6B7041');
  m.shade([[1040, 700], [1600, 700], [1600, 760], [1040, 760]], 0.25);
  save('bathroom-mid', m);

  const f = new Plane();
  f.rect(1490, -10, 120, 920, '#5B4B3A');
  f.line(70, 160, 70, 200, { strokeWidth: 6 });
  f.poly([[40, 200], [130, 200], [150, 520], [30, 540]], '#E8B84A');
  f.line(50, 260, 140, 258, { strokeWidth: 3 });
  save('bathroom-front', f);
}

// ------------------------------------------------------------------ SALON
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, 760, '#7A5038', { strokeWidth: 0 });
  for (let x = -40; x < W + 80; x += 90) for (let y = 30; y < 740; y += 120) b.poly([[x, y], [x + 22, y + 30], [x, y + 60], [x - 22, y + 30]], 'rgba(232,184,74,0.18)', { strokeWidth: 1.4 });
  fogGlass(b, 120, 120, 300, 330, 'lg');
  b.line(270, 120, 270, 450, { strokeWidth: 6 });
  b.poly([[90, 100], [170, 100], [150, 500], [80, 510]], '#6B7041');
  b.poly([[370, 100], [450, 100], [460, 510], [390, 500]], '#6B7041');
  b.rect(-10, 750, W + 20, 160, '#5B4B3A');
  b.poly([[260, 790], [1340, 790], [1420, 900], [180, 900]], '#A2532E');
  for (let x = 320; x < 1340; x += 120) b.poly([[x, 820], [x + 30, 850], [x, 880], [x - 30, 850]], '#E8B84A', { strokeWidth: 2 });
  save('living-back', b);

  const m = new Plane();
  // kanepe
  m.rect(520, 470, 560, 140, '#6B7041');
  m.rect(480, 560, 640, 120, '#6B7041');
  m.rect(470, 520, 70, 200, '#5A5F3A'); m.rect(1060, 520, 70, 200, '#5A5F3A');
  m.line(800, 480, 800, 600, { strokeWidth: 3 });
  // televizyon kırmızı (yazısız)
  m.rect(1200, 330, 330, 240, '#2B2A27');
  m.rect(1222, 350, 286, 196, '#C0392B');
  m.raw('<rect x="1222" y="350" width="286" height="196" fill="url(#tvg)"/>');
  m.defs.push('<radialGradient id="tvg"><stop offset="0" stop-color="#ff7a5c" stop-opacity="0.75"/><stop offset="1" stop-color="#C0392B" stop-opacity="0"/></radialGradient>');
  for (let y = 360; y < 540; y += 14) m.line(1226, y, 1504, y, { stroke: 'rgba(0,0,0,0.18)', strokeWidth: 2, roughness: 0.6 });
  m.rect(1230, 570, 270, 160, '#5B4B3A');
  m.glow('tvl', 1365, 450, 420, '#E0563F', 0.2);
  // sehpa
  m.poly([[560, 700], [1060, 700], [1110, 740], [520, 740]], '#8A6A3A');
  m.line(560, 740, 560, 800); m.line(1070, 740, 1070, 800);
  // duvar rafı
  m.rect(1180, 190, 380, 20, '#5B4B3A');
  save('living-mid', m);

  const f = new Plane();
  f.line(80, 300, 80, 900, { strokeWidth: 6 });
  f.poly([[10, 230], [150, 230], [120, 320], [40, 320]], '#E8B84A');
  f.glow('ll', 80, 300, 420, '#E8B84A', 0.25);
  f.poly([[1380, 760], [1600, 720], [1600, 900], [1360, 900]], '#3A3833');
  save('living-front', f);
}

// ------------------------------------------------------------------ DEFNE'NİN ODASI
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, 760, '#4F6E78', { strokeWidth: 0 });
  b.rect(130, 110, 220, 300, '#E8B84A'); b.ell(240, 230, 120, 120, '#A2532E'); b.poly([[150, 380], [330, 300], [330, 390]], '#2B2A27');
  b.rect(390, 150, 180, 240, '#EDE6D6'); b.poly([[420, 350], [480, 200], [540, 350]], '#4F9A9A');
  b.rect(1250, 120, 260, 200, '#1E1D1B'); b.ell(1380, 220, 150, 60, '#6B7041');
  fogGlass(b, 860, 140, 250, 210, 'dg');
  for (let i = 0; i < 9; i++) b.ell(620 + i * 70, 90 + (i % 2) * 16, 18, 22, i % 3 ? '#E8B84A' : '#EDE6D6', { strokeWidth: 2 });
  b.path('M600 80 Q900 130 1220 84', 'none', { strokeWidth: 2.4 });
  b.rect(-10, 750, W + 20, 160, '#5B4B3A');
  save('defne-back', b);

  const m = new Plane();
  m.rect(60, 520, 720, 150, '#D9D3C4');
  m.poly([[60, 560], [780, 540], [790, 690], [60, 700]], '#C9A032');
  m.rect(60, 420, 60, 330, '#5B4B3A');
  m.rect(140, 480, 200, 70, '#EDE6D6');
  // gitar
  m.ell(860, 640, 170, 200, '#A2532E'); m.ell(860, 640, 46, 46, INK);
  m.rect(845, 360, 30, 200, '#5B4B3A');
  // masa
  m.rect(980, 480, 520, 28, '#8A6A3A');
  m.line(1000, 508, 1000, 760, { strokeWidth: 6 }); m.line(1480, 508, 1480, 760, { strokeWidth: 6 });
  m.path('M1420 480 L1420 400 L1370 360', 'none', { strokeWidth: 6 });
  m.poly([[1330, 330], [1410, 340], [1390, 390], [1320, 380]], '#E8B84A');
  m.glow('dl', 1360, 420, 300, '#E8B84A', 0.18);
  // yerde kıyafet yığını
  m.path('M260 820 Q330 740 430 770 Q520 730 600 800 Q640 860 560 880 L280 880 Q220 860 260 820 Z', '#6B7041');
  m.path('M330 800 Q380 780 420 810', 'none', { strokeWidth: 3 });
  save('defne-mid', m);

  const f = new Plane();
  f.poly([[1330, 640], [1600, 640], [1600, 900], [1310, 900]], '#2B2A27');
  f.rect(1360, 540, 240, 110, '#3A3833');
  save('defne-front', f);
}

// ------------------------------------------------------------------ GARAJ
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, 780, '#55524B', { strokeWidth: 0 });
  b.rect(170, 130, 620, 300, '#8A6A3A');
  for (let x = 200; x < 780; x += 40) for (let y = 160; y < 420; y += 40) b.ell(x, y, 6, 6, INK, { strokeWidth: 1, roughness: 0.4 });
  // garaj kapısı yarı açık, altından sis
  b.rect(980, 70, 620, 560, '#6F6B62');
  for (let y = 110; y < 630; y += 46) b.line(980, y, 1600, y + 2, { strokeWidth: 2.4 });
  b.defs.push('<linearGradient id="gfog" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#D8D6CE"/><stop offset="1" stop-color="#9A988F"/></linearGradient>');
  b.raw('<rect x="980" y="630" width="620" height="140" fill="url(#gfog)"/>');
  b.rect(980, 630, 620, 140, 'none', { strokeWidth: 6 });
  b.rect(-10, 770, W + 20, 140, '#3A3833');
  b.ell(520, 840, 300, 50, 'rgba(27,26,24,0.45)', { stroke: 'none' });
  save('garage-back', b);

  const m = new Plane();
  m.rect(110, 480, 800, 34, '#8A6A3A');
  m.rect(130, 514, 760, 250, '#5B4B3A');
  m.line(130, 640, 890, 640, { strokeWidth: 3 });
  // çivide asılı gaz maskesi (dekor)
  m.ell(250, 210, 10, 10, INK);
  m.ell(250, 290, 110, 130, '#3A3833'); m.ell(225, 280, 34, 34, '#9FB3B8'); m.ell(280, 280, 34, 34, '#9FB3B8'); m.ell(250, 345, 46, 40, '#2B2A27');
  // raf ünitesi
  m.rect(1680 - 760, 230, 40, 540, '#5B4B3A');
  m.shade([[130, 700], [890, 700], [890, 764], [130, 764]], 0.3);
  save('garage-mid', m);

  const f = new Plane();
  f.line(700, -10, 700, 90, { strokeWidth: 3 });
  f.ell(700, 115, 50, 60, '#E8B84A');
  f.glow('gl', 700, 150, 460, '#E8B84A', 0.2);
  f.ell(120, 860, 260, 120, '#1E1D1B'); f.ell(120, 860, 120, 50, '#3A3833');
  save('garage-front', f);
}

// ------------------------------------------------------------------ KULÜBE VE KAPAK
{
  const b = new Plane();
  b.rect(-10, -10, W + 20, H + 20, '#4A3B2A', { strokeWidth: 0 });
  for (let x = 0; x < W; x += 110) b.line(x, 0, x + 6, H, { strokeWidth: 2.6, roughness: 1.6 });
  b.poly([[1150, 0], [1330, 0], [1300, 900], [1170, 900]], 'rgba(200,198,188,0.22)', { stroke: 'none' });
  b.glow('sl', 1240, 300, 520, '#C9C7BF', 0.18);
  save('hatch-back', b);

  const m = new Plane();
  // zeminde açık kapak deliği ve merdiven başı
  m.ell(800, 640, 520, 230, '#0E0D0C', { strokeWidth: 7 });
  m.line(720, 560, 700, 760, { strokeWidth: 8 }); m.line(880, 560, 900, 760, { strokeWidth: 8 });
  for (let y = 600; y < 760; y += 45) m.line(712, y, 892, y, { strokeWidth: 6 });
  // dik duran kapak (açık)
  m.ell(800, 380, 480, 330, '#6F7273', { strokeWidth: 7 });
  // çark: jant ve altı kol (nişangâh gibi görünmesin diye ortada göbek)
  m.ell(800, 380, 170, 120, 'none', { strokeWidth: 7 });
  for (let a = 0; a < 6; a++) { const t = a * Math.PI / 3 + 0.3; m.line(800 + Math.cos(t) * 18, 380 + Math.sin(t) * 13, 800 + Math.cos(t) * 82, 380 + Math.sin(t) * 58, { strokeWidth: 5 }); }
  m.ell(800, 380, 40, 30, '#3A3833');
  m.rect(780, 520, 40, 40, '#3A3833');
  save('hatch-mid', m);

  // kapanmış kapak (çarpma anında görünür)
  const c = new Plane();
  c.ell(800, 640, 540, 240, '#6F7273', { strokeWidth: 8 });
  c.ell(800, 640, 190, 86, 'none', { strokeWidth: 7 });
  for (let a = 0; a < 6; a++) { const t = a * Math.PI / 3 + 0.3; c.line(800 + Math.cos(t) * 20, 640 + Math.sin(t) * 9, 800 + Math.cos(t) * 92, 640 + Math.sin(t) * 41, { strokeWidth: 5 }); }
  c.ell(800, 640, 44, 20, '#3A3833');
  save('hatch-closed', c);
}
console.log('ok');
