// Eşya çizimleri: her eşyaya 120×120 elle çizilmiş görünümlü SVG (sahnelerle aynı mürekkep).
// Çalıştır: node items.mjs → assets/items/<id>.svg
import { createRequire } from 'node:module';
import { writeFileSync, mkdirSync } from 'node:fs';
const rough = createRequire(import.meta.url)('roughjs/bundled/rough.cjs.js');
const gen = rough.generator();
const INK = '#1B1A18';
let seed = 101;
const o = (x = {}) => ({ stroke: INK, strokeWidth: 3.2, roughness: 0.9, bowing: 0.6, fillStyle: 'solid', seed: seed++, ...x });

class Ico {
  constructor() { this.p = []; }
  add(d) { for (const q of gen.toPaths(d)) this.p.push(`<path d="${q.d}" stroke="${q.stroke}" stroke-width="${q.strokeWidth}" fill="${q.fill || 'none'}" stroke-linecap="round" stroke-linejoin="round"/>`); return this; }
  r(x, y, w, h, f, e) { return this.add(gen.rectangle(x, y, w, h, o({ fill: f, ...e }))); }
  e(cx, cy, w, h, f, e) { return this.add(gen.ellipse(cx, cy, w, h, o({ fill: f, ...e }))); }
  l(a, b, c, d, e) { return this.add(gen.line(a, b, c, d, o(e))); }
  g(pts, f, e) { return this.add(gen.polygon(pts, o({ fill: f, ...e }))); }
  pa(d, f, e) { return this.add(gen.path(d, o({ fill: f, ...e }))); }
  svg() { return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120" width="120" height="120">${this.p.join('')}</svg>`; }
}

const C = { rust: '#A2532E', olive: '#6B7041', ochre: '#E8B84A', paper: '#EDE6D6', grey: '#8F8D85', steel: '#9FA3A0', dark: '#3A3833', teal: '#4F8E8E', red: '#C0392B', blue: '#6F95A8', wood: '#8A6A3A', cream: '#D9D3C4' };

const can = (i, x, y, w, h, body, label) => { i.r(x, y + 6, w, h - 12, body); i.e(x + w / 2, y + 6, w, 12, C.steel); i.e(x + w / 2, y + h - 6, w, 12, body); if (label) i.r(x, y + h * 0.35, w, h * 0.3, label, { strokeWidth: 2 }); };

const draw = {
  canned: (i) => { can(i, 22, 30, 40, 66, C.steel, C.rust); can(i, 58, 22, 40, 66, C.steel, C.olive); },
  water: (i) => { i.pa('M45 30 L45 22 L75 22 L75 30 Q92 38 90 56 L90 104 L30 104 L30 56 Q28 38 45 30 Z', '#B9D3DA'); i.r(42, 12, 36, 12, C.blue); i.l(34, 70, 86, 70, { strokeWidth: 2 }); },
  pasta: (i) => { i.pa('M30 22 L90 22 L96 104 L24 104 Z', C.ochre); i.r(40, 48, 40, 30, C.paper, { strokeWidth: 2 }); for (let k = 0; k < 4; k++) i.l(46, 54 + k * 6, 74, 54 + k * 6, { strokeWidth: 2 }); },
  matches: (i) => { i.r(22, 44, 76, 48, C.red); i.r(30, 52, 60, 32, C.paper, { strokeWidth: 2 }); for (let k = 0; k < 4; k++) { i.l(36 + k * 12, 44, 36 + k * 12, 18, { strokeWidth: 3 }); i.e(36 + k * 12, 16, 8, 10, C.rust); } },
  lighter: (i) => { i.r(38, 40, 44, 66, C.red); i.r(42, 26, 36, 16, C.steel); i.e(60, 16, 14, 20, C.ochre, { stroke: 'none' }); i.e(70, 34, 12, 12, C.dark); },
  cat_food: (i) => { can(i, 26, 40, 68, 52, C.steel, C.ochre); i.pa('M40 66 Q55 56 70 66 Q55 76 40 66 Z M70 66 L80 58 L80 74 Z', C.blue, { strokeWidth: 2 }); },
  candles: (i) => { i.r(30, 46, 22, 58, C.paper); i.r(64, 36, 22, 68, C.paper); i.e(41, 36, 10, 16, C.ochre); i.e(75, 26, 10, 16, C.ochre); i.l(41, 46, 41, 40); i.l(75, 36, 75, 30); },
  first_aid_kit: (i) => { i.r(18, 36, 84, 62, C.paper); i.r(46, 26, 28, 12, C.paper); i.r(52, 46, 16, 42, C.red, { stroke: 'none' }); i.r(39, 59, 42, 16, C.red, { stroke: 'none' }); },
  fever_pills: (i) => { i.r(34, 40, 52, 64, C.paper); i.r(30, 24, 60, 18, C.rust); i.r(40, 60, 40, 22, C.blue, { strokeWidth: 2 }); i.e(94, 96, 16, 10, C.paper); },
  vitamins: (i) => { i.r(34, 40, 52, 64, C.ochre); i.r(30, 24, 60, 18, C.paper); i.e(60, 72, 26, 26, C.paper, { strokeWidth: 2 }); },
  disinfectant: (i) => { i.r(38, 46, 44, 58, C.teal); i.r(46, 30, 20, 18, C.paper); i.pa('M66 34 L84 30 L84 40 L66 40', C.paper); i.r(44, 62, 32, 20, C.paper, { strokeWidth: 2 }); },
  hygiene_kit: (i) => { i.pa('M20 50 Q20 40 30 40 L90 40 Q100 40 100 50 L100 96 L20 96 Z', C.blue); i.pa('M44 40 Q44 24 60 24 Q76 24 76 40', 'none'); i.l(20, 62, 100, 62, { strokeWidth: 2 }); },
  radio: (i) => { i.r(16, 40, 88, 58, C.wood); i.e(42, 70, 34, 34, C.dark); i.r(66, 54, 30, 14, C.ochre, { strokeWidth: 2 }); i.e(82, 84, 12, 12, C.dark); i.l(84, 40, 100, 14); },
  chess_set: (i) => { i.r(16, 76, 88, 24, C.wood); for (let k = 0; k < 4; k++) i.r(16 + k * 22, 76, 11, 12, C.dark, { strokeWidth: 1 }); i.pa('M50 74 L52 52 Q42 44 50 34 L54 26 L66 26 L70 34 Q78 44 68 52 L70 74 Z', C.paper); i.l(60, 18, 60, 28); i.l(55, 22, 65, 22); },
  playing_cards: (i) => { i.r(26, 30, 46, 64, C.paper, { strokeWidth: 3 }); i.g([[52, 26], [94, 36], [80, 100], [40, 90]], C.paper); i.pa('M66 52 Q60 44 56 52 Q54 60 66 70 Q78 60 76 52 Q72 44 66 52 Z', C.red, { strokeWidth: 2 }); },
  photo_album: (i) => { i.r(20, 22, 80, 78, C.rust); i.r(34, 36, 52, 40, C.paper, { strokeWidth: 2 }); i.e(50, 52, 12, 14, C.ochre, { strokeWidth: 1.5 }); i.e(68, 52, 12, 14, C.ochre, { strokeWidth: 1.5 }); i.l(26, 22, 26, 100, { strokeWidth: 2 }); },
  storybook: (i) => { i.r(22, 24, 76, 76, C.teal); i.r(30, 24, 68, 70, C.paper, { strokeWidth: 2 }); i.e(64, 52, 26, 26, C.ochre, { strokeWidth: 2 }); i.pa('M44 80 L56 66 L64 76 L72 68 L84 80 Z', C.olive, { strokeWidth: 2 }); },
  blanket: (i) => { i.r(16, 40, 88, 22, C.rust); i.r(18, 60, 86, 22, C.olive); i.r(20, 80, 84, 20, C.ochre); for (let k = 0; k < 3; k++) i.l(26 + k * 30, 46, 36 + k * 30, 56, { strokeWidth: 2 }); },
  guitar: (i) => { i.e(48, 80, 50, 46, C.rust); i.e(60, 60, 36, 34, C.rust); i.e(52, 74, 14, 14, C.dark); i.r(66, 14, 10, 50, C.wood, { strokeWidth: 2.4 }); i.r(64, 8, 14, 12, C.dark, { strokeWidth: 2 }); },
  magazine: (i) => { i.g([[24, 22], [88, 18], [96, 98], [30, 102]], C.ochre); i.r(36, 34, 46, 8, C.paper, { strokeWidth: 1.5 }); i.e(58, 68, 30, 30, C.rust, { strokeWidth: 2 }); },
  walkie: (i) => { i.r(38, 34, 44, 72, C.dark); i.l(48, 34, 48, 10, { strokeWidth: 5 }); i.r(46, 44, 28, 16, C.teal, { strokeWidth: 2 }); for (let k = 0; k < 3; k++) i.l(46, 70 + k * 8, 74, 70 + k * 8, { stroke: C.paper, strokeWidth: 2 }); },
  map: (i) => { i.g([[14, 30], [44, 22], [76, 30], [106, 22], [106, 96], [76, 104], [44, 96], [14, 104]], C.cream); i.l(44, 22, 44, 96, { strokeWidth: 2 }); i.l(76, 30, 76, 104, { strokeWidth: 2 }); i.pa('M24 80 Q50 50 66 70 T98 44', 'none', { stroke: C.red, strokeWidth: 3 }); },
  flashlight: (i) => { i.r(20, 50, 56, 22, C.dark); i.pa('M76 46 L100 36 L100 86 L76 76 Z', C.steel); i.r(36, 44, 12, 8, C.ochre, { strokeWidth: 2 }); },
  gas_mask: (i) => { i.e(60, 54, 72, 76, C.dark); i.e(44, 48, 22, 22, C.blue); i.e(76, 48, 22, 22, C.blue); i.e(60, 86, 30, 26, C.steel); i.l(28, 30, 16, 20, { strokeWidth: 4 }); i.l(92, 30, 104, 20, { strokeWidth: 4 }); },
  mask_filter: (i) => { i.e(60, 64, 64, 64, C.olive); i.e(60, 64, 40, 40, C.dark); for (let k = 0; k < 3; k++) i.l(46 + k * 14, 54, 46 + k * 14, 74, { stroke: C.paper, strokeWidth: 2 }); i.r(50, 22, 20, 12, C.steel); },
  hazmat_suit: (i) => { i.pa('M44 18 Q60 10 76 18 L82 40 L100 56 L92 64 L80 54 L80 104 L64 104 L60 80 L56 104 L40 104 L40 54 L28 64 L20 56 L38 40 Z', C.ochre); i.e(60, 30, 18, 14, C.blue, { strokeWidth: 2 }); },
  toolbox: (i) => { i.r(14, 50, 92, 48, C.red); i.pa('M40 50 L40 36 L80 36 L80 50', 'none', { strokeWidth: 5 }); i.l(14, 66, 106, 66, { strokeWidth: 2 }); i.r(54, 60, 12, 12, C.steel, { strokeWidth: 2 }); },
  duct_tape: (i) => { i.e(56, 60, 76, 76, C.steel); i.e(56, 60, 34, 34, C.cream); i.pa('M92 64 L108 70 L104 92 L88 84', C.steel); },
  camp_stove: (i) => { i.r(18, 62, 84, 34, C.olive); i.e(60, 54, 60, 14, C.dark); i.l(30, 54, 22, 40); i.l(90, 54, 98, 40); i.e(60, 46, 18, 12, C.blue, { stroke: 'none' }); i.e(88, 80, 12, 12, C.dark); },
  rope: (i) => { for (let k = 0; k < 4; k++) i.e(60, 62, 80 - k * 16, 62 - k * 12, 'none', { stroke: C.wood, strokeWidth: 6 }); i.pa('M96 70 Q106 90 92 104', 'none', { stroke: C.wood, strokeWidth: 6 }); },
  padlock: (i) => { i.pa('M40 54 L40 38 Q40 18 60 18 Q80 18 80 38 L80 54', 'none', { strokeWidth: 7, stroke: C.steel }); i.r(28, 52, 64, 52, C.ochre); i.e(60, 72, 12, 12, C.dark); i.l(60, 76, 60, 90, { strokeWidth: 4 }); },
  axe: (i) => { i.l(34, 104, 78, 22, { stroke: C.wood, strokeWidth: 9 }); i.pa('M66 20 Q90 8 104 28 Q96 46 80 44 Z', C.steel); },
  rifle: (i) => { i.pa('M8 70 L40 66 L54 76 L36 92 L10 84 Z', C.wood); i.r(40, 62, 72, 7, C.dark, { strokeWidth: 2.4 }); i.r(52, 68, 22, 8, C.wood, { strokeWidth: 2 }); },
  rat_trap: (i) => { i.r(16, 64, 88, 32, C.wood); i.pa('M30 64 L30 40 L82 40 L82 64', 'none', { stroke: C.steel, strokeWidth: 4 }); i.r(78, 70, 16, 12, C.ochre, { strokeWidth: 2 }); },
  batteries: (i) => { for (let k = 0; k < 3; k++) { i.r(20 + k * 28, 34, 22, 66, k === 1 ? C.ochre : C.dark); i.r(27 + k * 28, 26, 8, 8, C.steel, { strokeWidth: 2 }); } },
  // dededen kalanlar ve kişisel eşyalar (kapak sonrası listede)
  bucket: (i) => { i.pa('M24 38 L96 38 L86 104 L34 104 Z', C.steel); i.e(60, 38, 72, 14, C.dark); i.pa('M24 38 Q60 0 96 38', 'none', { strokeWidth: 3 }); },
  survival_guide: (i) => { i.r(24, 22, 72, 80, C.olive); i.r(32, 22, 64, 74, C.olive, { strokeWidth: 2 }); i.pa('M60 40 L74 64 L46 64 Z', C.ochre, { strokeWidth: 2 }); },
  havuc: (i) => { i.e(60, 74, 54, 50, C.grey); i.e(60, 42, 40, 36, C.grey); i.e(48, 14, 12, 34, C.grey); i.e(72, 14, 12, 34, C.grey); i.e(52, 40, 6, 6, C.dark); i.l(64, 36, 72, 44); i.l(72, 36, 64, 44); },
  diary: (i) => { i.r(24, 22, 64, 82, C.teal); for (let k = 0; k < 5; k++) i.e(24, 32 + k * 16, 8, 8, C.paper, { strokeWidth: 1.5 }); i.l(80, 100, 104, 30, { stroke: C.ochre, strokeWidth: 6 }); }
};

mkdirSync('assets/items', { recursive: true });
for (const [id, f] of Object.entries(draw)) { const i = new Ico(); f(i); writeFileSync(`assets/items/${id}.svg`, i.svg()); }
console.log(Object.keys(draw).length, 'items');
