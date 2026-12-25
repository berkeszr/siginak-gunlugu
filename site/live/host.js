/* Sunan ekranı: bölüm → oylama → sonuç klibi → oyların seçtiği sonraki bölüm.
   Sunucuya ulaşılamazsa gösteri durmaz: salon el kaldırır, sunan kazananı seçer. */
(function () {
  'use strict';
  var H = window.HTH, h = H.h, app = document.getElementById('app'), q = new URLSearchParams(location.search), D = LIVE.days;
  var lang = q.get('lang') || H.store.get('hth_live_lang') || 'en';
  if (lang !== 'tr') lang = 'en';
  var T = {
    en: {
      title: 'You decide what they do next', lede: 'Watch an episode, vote on your phone. The winning choice picks what plays next.', start: 'Start the show', from: 'Start from', day: 'Day ',
      join: 'Scan to vote', code: 'Code', conn: 'Connecting to the vote server…', off: 'The vote server can\'t be reached. The show still works: the room raises hands and you tap the winner.', retry: 'Try again', cont: 'Continue the last show', fresh: 'New show',
      skip: 'Go to the vote', skipClip: 'Skip', pause: 'Click the video to pause.', q: 'What should they do?', votes: ' votes', vote1: ' vote', close: 'Close the vote', tie: 'It\'s a tie. One more vote decides it, or pick a winner by hand.', none: 'No votes yet.', hand: 'Pick by hand:', hands: 'Raise your hands. Presenter: tap the winner.', lost: 'Lost the connection. Counting may lag; you can pick by hand.',
      chose: 'The room chose', see: 'See what happens', nextDay: 'Next: Day ', finish: 'Finish the show', cost: 'This episode cost {c} credits to make.', cost0: 'This episode cost {c} recorded credits to make.', path: 'Your choices so far', sum: 'The story you wrote', cDay: 'Episode', cChoice: 'The room\'s choice', cCost: 'Credits', total: 'Total for these episodes', err: 'The video didn\'t load. You can go on without it.', full: 'Full screen', again: 'New show', play: 'Click to play',
      why: { 1: ['You took the news pile, so this is the version with the radio.', 'You took the care pile, so this is the version with the first aid kit.'], 3: ['You let Defne go out, so she saw the footprints.', 'You kept Defne in. Everyone saw the light in the window, nobody went to look.'], 5: ['You gave the stranger a light, so he comes back in your debt.', 'You kept the light, so he comes back with nothing to thank you for.'], 6: ['You took the radio, so the voice reaches the bunker.', 'You have no radio, so the voice comes from across the street.'], 10: ['You let Emir in, so he reads the note himself.', 'You turned Emir away, so he is still alone three houses down.'], 13: ['You let Emir in, so his father comes to your hatch for him.', 'You turned Emir away, so his father had to find him alone.'], 17: ['You patched the junkman up, so he comes to pay his debt.', 'You shut the hatch on the junkman, so he sends someone else.'], 20: ['You collected {n} clues, enough to know the convoy\'s road.', 'You collected {n} clues. It takes 4 to know the convoy\'s road.'] }
    },
    tr: {
      title: 'Şimdi ne yapacaklarına siz karar verin', lede: 'Bölümü izleyin, telefonunuzdan oy verin. Kazanan seçenek sırada ne oynayacağını belirler.', start: 'Gösteriyi başlat', from: 'Başlangıç', day: 'Gün ',
      join: 'Oy vermek için okut', code: 'Kod', conn: 'Oy sunucusuna bağlanılıyor…', off: 'Oy sunucusuna ulaşılamıyor. Gösteri yine çalışır: salon el kaldırır, sen kazanana dokunursun.', retry: 'Yeniden dene', cont: 'Son gösteriye devam et', fresh: 'Yeni gösteri',
      skip: 'Oylamaya geç', skipClip: 'Geç', pause: 'Duraklatmak için videoya tıkla.', q: 'Ne yapsınlar?', votes: ' oy', vote1: ' oy', close: 'Oylamayı kapat', tie: 'Eşitlik var. Bir oy daha belirler ya da kazananı elle seç.', none: 'Henüz oy yok.', hand: 'Elle seç:', hands: 'Eller havaya. Sunan: kazanana dokun.', lost: 'Bağlantı koptu. Sayım gecikebilir; elle de seçebilirsin.',
      chose: 'Salonun seçimi', see: 'Ne olduğunu gör', nextDay: 'Sıradaki: Gün ', finish: 'Gösteriyi bitir', cost: 'Bu bölümün yapımı {c} kredi tuttu.', cost0: 'Bu bölümün kayıtlı yapım maliyeti {c} kredi.', path: 'Şimdiye kadarki seçimleriniz', sum: 'Yazdığınız hikâye', cDay: 'Bölüm', cChoice: 'Salonun seçimi', cCost: 'Kredi', total: 'Bu bölümlerin toplamı', err: 'Video açılmadı. Onsuz devam edebilirsin.', full: 'Tam ekran', again: 'Yeni gösteri', play: 'Oynatmak için tıkla',
      why: { 1: ['Haber paketini aldınız: bu, radyolu sürüm.', 'Bakım paketini aldınız: bu, ilk yardım çantalı sürüm.'], 3: ['Defne\'ye izin verdiniz: ayak izlerini gördü.', 'Defne\'yi içeride tuttunuz: penceredeki ışığı herkes gördü, kimse bakmadı.'], 5: ['Yabancıya ışık verdiniz: size borçlu dönüyor.', 'Işığı vermediniz: teşekkür edecek bir şeyi olmadan dönüyor.'], 6: ['Radyoyu almıştınız: ses sığınağa ulaşıyor.', 'Radyonuz yok: ses sokağın karşısından geliyor.'], 10: ['Emir\'i içeri aldınız: notu kendisi okuyor.', 'Emir\'i almadınız: hâlâ üç ev ötede tek başına.'], 13: ['Emir\'i içeri aldınız: babası onu almaya kapağınıza geliyor.', 'Emir\'i almadınız: babası onu tek başına bulmak zorunda kaldı.'], 17: ['Hurdacının yarasını sardınız: borcunu ödemeye geliyor.', 'Kapağı Hurdacı\'ya kapattınız: yerine başkasını yolluyor.'], 20: ['{n} ipucu topladınız: konvoyun yolunu bilmeye yetiyor.', '{n} ipucu topladınız. Konvoyun yolunu bilmek için 4 gerekiyor.'] }
    }
  };
  var t = function (k) { return T[lang][k]; };
  var show = null; // {code, secret, hist, day, seen[]}
  var draw = null, timer = null, conn = 'wait', subs = {};
  var num = function (n) { return n.toLocaleString(lang === 'tr' ? 'tr-TR' : 'en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); };
  var save = function () { H.store.set('hth_live', show ? JSON.stringify(show) : null); };
  var btn = function (label, fn, cls) { return h('button', { type: 'button', 'class': 'btn ' + (cls || ''), on: { click: fn } }, label); };

  function voteUrl() { return new URL('../vote/?k=' + show.code + '&lang=' + lang, location.href).href; }
  function join() {
    if (!show || !show.code) return null;
    var qr = qrcode(0, 'M'); qr.addData(voteUrl()); qr.make();
    var n = qr.getModuleCount(), p = '', x, y, m = 3;
    for (y = 0; y < n; y++) for (x = 0; x < n; x++) if (qr.isDark(y, x)) p += 'M' + (x + m) + ' ' + (y + m) + 'h1v1h-1z';
    var box = h('div', { 'class': 'join' }, h('strong', null, t('join')));
    var S = 'http://www.w3.org/2000/svg', svg = document.createElementNS(S, 'svg'), path = document.createElementNS(S, 'path');
    svg.setAttribute('viewBox', '0 0 ' + (n + 2 * m) + ' ' + (n + 2 * m)); svg.setAttribute('role', 'img'); svg.setAttribute('aria-label', 'QR'); svg.setAttribute('shape-rendering', 'crispEdges');
    path.setAttribute('d', p); path.setAttribute('fill', '#1B1A18'); svg.append(path);
    box.append(svg, h('p', { 'class': 'join__url dim' }, voteUrl().replace(/^https?:\/\//, '').replace(/\?.*/, '')), h('div', { 'class': 'join__code', 'aria-label': t('code') }, show.code));
    return box;
  }
  function screen(fn) { clearTimeout(timer); draw = fn; paint(); }
  function paint() {
    document.documentElement.lang = lang;
    var lg = h('div', { 'class': 'lang', role: 'group' });
    ['en', 'tr'].forEach(function (l) { lg.append(h('button', { 'aria-pressed': String(lang === l), on: { click: function () { lang = l; H.store.set('hth_live_lang', l); paint(); } } }, l.toUpperCase())); });
    var top = h('div', { 'class': 'top' }, h('b', null, 'Hold the Hatch'),
      document.fullscreenEnabled ? btn(t('full'), function () { document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen(); }, 'btn--line btn--small') : null, lg);
    var old = app.querySelector('video'), was = old && !old.paused; // DOM'da taşınan video durur
    app.replaceChildren(h('div', { 'class': 'host' }, top, draw()));
    if (was && old.isConnected) old.play().catch(function () {});
  }
  function path() {
    var ks = show.seen; if (!ks.length) return null;
    var ul = h('ul', { 'class': 'path', 'aria-label': t('path') });
    ks.forEach(function (d) { ul.append(h('li', null, h('span', { 'class': 'key key--' + show.hist[d] }, show.hist[d]), t('day') + d)); });
    return ul;
  }

  /* ---- giriş ---- */
  function connect() {
    conn = 'wait'; paint();
    H.rpc('live_start').then(function (r) { show = { code: r.code, secret: r.secret, hist: {}, day: 0, seen: [] }; conn = 'ok'; })
      .catch(function () { show = { code: null, secret: null, hist: {}, day: 0, seen: [] }; conn = 'off'; })
      .finally(function () { if (draw === lobby) paint(); });
  }
  var from = 0;
  function lobby() {
    var sel = h('select', { on: { change: function () { from = +sel.value; } } });
    for (var d = 0; d <= 20; d++) sel.append(h('option', { value: d, selected: d === from }, t('day') + d + ' · ' + D[d].t[lang]));
    var left = h('div', { 'class': 'lobby__in' }, h('h1', null, t('title')), h('p', null, t('lede')));
    if (conn === 'wait') left.append(h('p', { 'class': 'dim' }, t('conn')));
    if (conn === 'off') left.append(h('p', { 'class': 'warn' }, t('off')));
    left.append(h('label', { 'class': 'pick' }, t('from'), sel));
    var go = btn(t('start'), function () { show.day = from; save(); episode(); });
    go.disabled = conn === 'wait';
    var row = h('div', { 'class': 'row' }, go);
    if (conn === 'off') row.append(btn(t('retry'), connect, 'btn--line'));
    var old = saved();
    if (old) row.append(btn(t('cont') + ' (' + t('day') + old.day + ')', function () { show = old; episode(); }, 'btn--line'));
    left.append(row);
    return h('div', { 'class': 'main lobby' }, left, conn === 'ok' ? join() : null);
  }
  function saved() {
    try { var s = JSON.parse(H.store.get('hth_live')); return s && s.seen && s.seen.length && s.day >= 0 && s.day <= 20 ? s : null; } catch (e) { return null; }
  }

  /* ---- video ---- */
  function srt(id, l) {
    var k = id + l;
    if (!subs[k]) subs[k] = fetch('../play/assets/assets/subs/' + id + '_' + l + '.srt').then(function (r) { if (!r.ok) throw 0; return r.text(); }).then(function (x) {
      var s = function (a) { a = a.split(/[:,.]/).map(Number); return a[0] * 3600 + a[1] * 60 + a[2] + a[3] / 1000; };
      return x.replace(/\r/g, '').trim().split(/\n\n+/).map(function (b) { var L = b.split('\n'), m = L[1].split(' --> '); return [s(m[0]), s(m[1]), L.slice(2).join(' ')]; });
    }).catch(function () { delete subs[k]; return []; });
    return subs[k];
  }
  /* Video öğesi dil değişince yeniden kurulmaz; ekran yeniden çizilirken aynı öğe taşınır. */
  function film(id, done) {
    var over = false, cues = [], cur = null, msg = h('div', { 'class': 'film__msg', hidden: true }), sub = h('div', { 'class': 'film__sub' });
    var v = h('video', { src: LIVE.videos[id], playsinline: true, preload: 'auto' });
    var fin = function () { if (over) return; over = true; v.pause(); v.removeAttribute('src'); v.load(); done(); };
    var play = function () { msg.hidden = true; var p = v.play(); if (p) p.catch(function (e) { if (!over && e.name === 'NotAllowedError') { msg.textContent = t('play'); msg.hidden = false; } }); };
    v.addEventListener('click', function () { v.paused ? play() : v.pause(); });
    v.addEventListener('ended', fin);
    v.addEventListener('error', function () { if (!over) { msg.textContent = t('err'); msg.hidden = false; } });
    v.addEventListener('timeupdate', function () {
      if (H.cut[id] && v.currentTime >= H.cut[id]) return fin();
      var x = cues.find(function (c) { return v.currentTime >= c[0] && v.currentTime < c[1]; }) || null;
      if (x !== cur) { cur = x; sub.replaceChildren(x ? h('span', null, x[2]) : ''); }
    });
    var el = h('div', { 'class': 'film' }, v, sub, msg), l0;
    return { el: el, end: fin, play: play, lang: function () { if (l0 === lang) return; l0 = lang; srt(id, lang).then(function (c) { cues = c; cur = undefined; }); } };
  }
  function filmScreen(f, title, extra, skip) {
    f.lang();
    var d = show.day, side = h('div', { 'class': 'side' }, h('p', { 'class': 'day' }, t('day') + d), h('h2', null, title));
    extra.forEach(function (e) { if (e) side.append(e); });
    side.append(h('div', { 'class': 'row' }, btn(skip, f.end, 'btn--line btn--small')), h('p', { 'class': 'dim' }, t('pause')));
    return h('div', { 'class': 'main play' }, side, f.el, h('div', { 'class': 'side side--r' }, join()));
  }
  function episode() {
    var d = show.day, id = H.episode(d, show.hist), f = film(id, vote);
    save();
    screen(function () {
      var w = t('why')[d], known = d === 20 ? show.seen.length > 0 : H.from[d] in show.hist, why = null;
      if (w && known) why = h('p', { 'class': 'why' }, w[H.variant(d, show.hist) === 'A' ? 0 : 1].replace('{n}', H.clues(show.hist)));
      return filmScreen(f, D[d].t[lang], [why, h('p', { 'class': 'dim' }, t(d ? 'cost' : 'cost0').replace('{c}', num(D[d].c))), path()], t('skip'));
    });
    f.play();
  }

  /* ---- oylama ---- */
  function vote() {
    var d = show.day, alt = H.alt(d, show.hist), c = { A: 0, B: 0 }, note = '', hand = !show.code, busy = false, bars = {}, noteEl, totalEl, closed = false;
    function tally() {
      ['A', 'B'].forEach(function (k) { var n = c.A + c.B; if (bars[k]) { bars[k].n.textContent = c[k]; bars[k].i.style.setProperty('--w', n ? c[k] / n : 0); } });
      if (totalEl) { var n = c.A + c.B; totalEl.textContent = n ? n + (n === 1 ? t('vote1') : t('votes')) : t('none'); }
      if (noteEl) { noteEl.textContent = note && t(note); noteEl.hidden = !note; }
    }
    function won(k) { closed = true; clearTimeout(timer); show.hist[d] = k; if (show.seen.indexOf(d) < 0) show.seen.push(d); save(); result(k, c, hand); }
    function poll() {
      H.rpc('live_state', { p_code: show.code }).then(function (r) { if (closed) return; if (r) { c.A = r.A; c.B = r.B; if (note === 'lost' || (note === 'tie' && c.A !== c.B)) note = ''; } else note = 'lost'; })
        .catch(function () { note = 'lost'; }).finally(function () { if (closed) return; tally(); timer = setTimeout(poll, 1000); });
    }
    function close(pick) {
      if (busy || closed) return;
      if (!show.code || hand) return won(pick);
      busy = true;
      H.rpc('live_close', { p_code: show.code, p_secret: show.secret, p_pick: pick || null }).then(function (r) {
        c.A = r.A; c.B = r.B;
        if (r.tie) { note = 'tie'; tally(); } else won(r.winner);
      }).catch(function () { if (pick) { hand = true; won(pick); } else { note = 'lost'; tally(); } }).finally(function () { busy = false; });
    }
    screen(function () {
      var b = h('div', { 'class': 'board' }, h('p', { 'class': 'day' }, t('day') + d + ' · ' + D[d].t[lang]), h('h1', null, t('q')));
      bars = {}; totalEl = noteEl = null;
      ['A', 'B'].forEach(function (k) {
        var head = [h('span', { 'class': 'key key--' + k }, k), h('span', null, H.label(d, k, alt)[lang])];
        if (hand) { b.append(h('button', { type: 'button', 'class': 'opt opt--hand', on: { click: function () { close(k); } } }, h('span', { 'class': 'opt__h' }, head[0], head[1]))); return; }
        var n = h('span', { 'class': 'opt__n' }, '0'), i = h('i');
        bars[k] = { n: n, i: i };
        b.append(h('div', { 'class': 'opt opt--' + k }, h('div', { 'class': 'opt__h' }, head[0], head[1], n), h('div', { 'class': 'bar' }, i)));
      });
      if (hand) b.append(h('p', { 'class': 'dim' }, t('hands')));
      else {
        totalEl = h('p', { 'class': 'total dim', 'aria-live': 'polite' }); noteEl = h('p', { 'class': 'warn', hidden: true });
        b.append(totalEl, noteEl, h('div', { 'class': 'row' }, btn(t('close'), function () { close(null); }), h('span', { 'class': 'dim' }, t('hand')),
          btn('A', function () { close('A'); }, 'btn--line btn--small'), btn('B', function () { close('B'); }, 'btn--line btn--small')));
      }
      tally();
      return h('div', { 'class': 'main vote' }, b, hand ? null : join());
    });
    if (show.code) H.rpc('live_open', { p_code: show.code, p_secret: show.secret, p_day: d, p_alt: alt }).then(function () { if (!closed) poll(); })
      .catch(function () { if (!closed) { hand = true; paint(); } });
  }
  function result(k, c, hand) {
    var d = show.day, alt = H.alt(d, show.hist), id = H.clip(d, k, show.hist), n = c.A + c.B;
    screen(function () {
      var b = h('div', { 'class': 'board' }, h('p', { 'class': 'day' }, t('chose')), h('h1', null, H.label(d, k, alt)[lang]));
      ['A', 'B'].forEach(function (x) {
        var i = h('i'); i.style.setProperty('--w', hand || !n ? (x === k ? 1 : 0) : c[x] / n);
        b.append(h('div', { 'class': 'opt opt--' + x + (x === k ? '' : ' is-lost') }, h('div', { 'class': 'opt__h' }, h('span', { 'class': 'key key--' + x }, x), h('span', null, H.label(d, x, alt)[lang]), hand || !n ? null : h('span', { 'class': 'opt__n' }, (lang === 'tr' ? '%' : '') + Math.round(100 * c[x] / n) + (lang === 'tr' ? '' : '%'))), h('div', { 'class': 'bar' }, i)));
      });
      b.append(h('div', { 'class': 'row' }, btn(id ? t('see') : t('nextDay') + (d + 1), id ? function () { clipScreen(id, k, alt); } : next)));
      return h('div', { 'class': 'main vote' }, b, join());
    });
  }
  function clipScreen(id, k, alt) {
    var f = film(id, after);
    screen(function () { return filmScreen(f, H.label(show.day, k, alt)[lang], [], t('skipClip')); });
    f.play();
  }
  function after() {
    if (show.day === 20) return end();
    screen(function () {
      var d = show.day + 1;
      return h('div', { 'class': 'main vote' }, h('div', { 'class': 'board' }, h('p', { 'class': 'day' }, t('nextDay') + d), h('h1', null, D[d].t[lang]), path(),
        h('div', { 'class': 'row' }, btn(t('nextDay') + d, next), btn(t('finish'), end, 'btn--line'))), join());
    });
  }
  function next() { show.day++; episode(); }
  function end() {
    var s = show; H.store.set('hth_live', null);
    screen(function () {
      var tb = h('tbody'), sum = 0;
      s.seen.forEach(function (d) { sum += D[d].c; tb.append(h('tr', null, h('td', null, t('day') + d + ' · ' + D[d].t[lang]), h('td', null, h('span', { 'class': 'key key--' + s.hist[d] }, s.hist[d]), ' ' + H.label(d, s.hist[d], H.alt(d, s.hist))[lang]), h('td', null, num(D[d].c)))); });
      tb.append(h('tr', null, h('th', { colspan: 2 }, t('total')), h('th', null, num(sum))));
      return h('div', { 'class': 'main end' }, h('h1', null, t('sum')), h('table', null, h('thead', null, h('tr', null, h('th', null, t('cDay')), h('th', null, t('cChoice')), h('th', null, t('cCost')))), tb),
        h('div', { 'class': 'row' }, btn(t('again'), function () { screen(lobby); connect(); }, 'btn--line')));
    });
  }
  screen(lobby); connect();
})();
