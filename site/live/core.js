/* Canlı oylamanın ortak kısmı: sunucu çağrıları, dil, oyların sonraki bölümü nasıl değiştirdiği. */
(function () {
  'use strict';
  var URL_ = 'https://jpbxwsjgkptrmatygspn.supabase.co', KEY = 'sb_publishable_ohrocuhBDVo0pSQaWcbJwQ_bMI84gxP';

  function rpc(fn, args) {
    var c = new AbortController(), t = setTimeout(function () { c.abort(); }, 7000);
    return fetch(URL_ + '/rest/v1/rpc/' + fn, {
      method: 'POST', signal: c.signal,
      headers: { apikey: KEY, 'Content-Type': 'application/json' }, body: JSON.stringify(args || {})
    }).then(function (r) {
      if (!r.ok) return r.text().then(function (x) { throw new Error(r.status + ' ' + x.slice(0, 200)); });
      return r.json();
    }).finally(function () { clearTimeout(t); });
  }
  var store = {
    get: function (k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
    set: function (k, v) { try { v === null ? localStorage.removeItem(k) : localStorage.setItem(k, v); } catch (e) {} }
  };
  /* Küçük öğe kurucu: metin her zaman textContent ile yazılır. */
  function h(tag, attrs) {
    var e = document.createElement(tag), i;
    for (var k in attrs || {}) {
      if (k === 'on') for (var ev in attrs.on) e.addEventListener(ev, attrs.on[ev]);
      else if (attrs[k] !== null && attrs[k] !== false) e.setAttribute(k, attrs[k] === true ? '' : attrs[k]);
    }
    for (i = 2; i < arguments.length; i++) if (arguments[i] !== null && arguments[i] !== undefined) e.append(arguments[i]);
    return e;
  }

  /* ---- Hikâye: önceki oylar (hist: gün → 'A'|'B') sonraki bölümü seçer. Oyundaki kuralların zarsız hâli
     (lib/game/videos.dart episodeVideo/resultVideo). Oylanmamış gün A sayılır; canlı gösteride herkes sığınaktadır. */
  function g(hist, d) { return hist[d] || 'A'; }
  /* Kurtarma bilgisi: oyundaki gibi 4 ipucu gerekir. Oyunda bazıları zara bağlı, burada oy yeterli. */
  function clues(hist) {
    return [g(hist, 5) === 'A', g(hist, 6) === 'A', g(hist, 8) === 'A', g(hist, 10) === 'A' && g(hist, 13) === 'B',
      g(hist, 14) === 'A', g(hist, 16) === 'A' && g(hist, 0) === 'A', g(hist, 15) === 'A'].filter(Boolean).length;
  }
  var FROM = { 1: 0, 3: 2, 5: 1, 6: 0, 10: 3, 13: 3, 17: 15 }; // gün → hangi günün oyu belirler
  function variant(d, hist) {
    if (d === 20) return clues(hist) >= 4 ? 'A' : 'B';
    return d in FROM ? g(hist, FROM[d]) : null;
  }
  var dd = function (d) { return 'd' + (d < 10 ? '0' : '') + d; };
  function episode(d, hist) { var v = variant(d, hist); return dd(d) + '_ep' + (v ? '_' + v : ''); }
  function clip(d, k, hist) {
    if (d === 0) return null; // Gün 0'ın sonucu doğrudan Gün 1'in açılışı
    if (d === 17 && k === 'B') return 'd17_clip_' + (g(hist, 15) === 'A' ? 'B1' : 'B2');
    if (d === 20 && k === 'A') return 'd20_clip_A_' + (variant(20, hist) === 'A' ? 'seen' : 'unseen');
    return dd(d) + '_clip_' + k;
  }
  function alt(d, hist) { return d === 17 && g(hist, 15) === 'B'; }
  function label(d, k, isAlt) { var x = LIVE.days[d]; return (isAlt && x[k + '2']) || x[k]; }
  /* Bölümün sonunda "yoruma A ya da B yaz" denen yer: canlı gösteride burada kesilir (sn). */
  var CUT = { d00_ep: 69.2, d01_ep_A: 66.4, d01_ep_B: 65.4 };

  window.HTH = { rpc: rpc, store: store, h: h, variant: variant, from: FROM, clues: clues, episode: episode, clip: clip, alt: alt, label: label, cut: CUT };
})();
