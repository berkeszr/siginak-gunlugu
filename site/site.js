/* Hold the Hatch · Gün 0 demosu.
   Oda içerikleri ve 10 eşya kuralı oyunun kodundan (data.js). Sayfa kendi mantığını çalıştırır;
   kapakta okunan liste tamamen ziyaretçinin dokunduklarından hesaplanır ve oyuna ?carry= ile taşınır. */
(function () {
  'use strict';

  // Ekibin Higgsfield'dan vereceği videolar. Boşken site CSS sisiyle ve çizilmiş kapakla çalışır.
  var MEDIA = {
    kitchenFog: '',  // assets/video/kitchen-fog.mp4  (16:9, döngü)
    garageFog: '',   // assets/video/garage-fog.mp4   (16:9, döngü)
    hatchSlam: ''    // assets/video/hatch-slam.mp4   (16:9, bir kez)
  };
  // Site ve oyun aynı yerde: site kökte, oyun play/ altında. Önizlemede (başka adres) yayındaki oyuna gider.
  var GAME_URL = (/github\.io$/.test(location.hostname) || /\/siginak-gunlugu\//.test(location.pathname)) ? 'play/' : 'https://berkeszr.github.io/siginak-gunlugu/play/';
  // Oyundaki iki yığın (engine.dart choosePack); kapak kapanmadan önce seçilir.
  var PILES = {
    A: { name: { en: 'The news pile', tr: 'Haber paketi' }, items: [['radio', 1], ['canned', 4], ['playing_cards', 1]] },
    B: { name: { en: 'The care pile', tr: 'Bakım paketi' }, items: [['first_aid_kit', 3], ['water', 4], ['magazine', 3]] }
  };
  var LIMIT = 10;

  var G = window.GAME;
  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var narrow = window.matchMedia('(max-width: 760px)').matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };

  var pager = null, pagerTabs = [];
  // Telefonda sabitlenen ve yana kayan bölümler sıradan akışa döner: sahne üstte, eşyalar altında liste.
  if (narrow) {
    $$('[data-sc-act="pin"],[data-sc-act="pan"]').forEach(function (el) {
      el.setAttribute('data-sc-act', 'flow');
      el.removeAttribute('data-sc-span');
      el.classList.add('sc-section');
    });
    $$('[data-sc-pan]').forEach(function (el) { el.removeAttribute('data-sc-pan'); });
    $$('[data-sc-parallax]').forEach(function (el) { el.removeAttribute('data-sc-parallax'); });
    $$('[data-sc-reveal]').forEach(function (el) { el.removeAttribute('data-sc-reveal'); el.removeAttribute('data-sc-reveal-at'); });
    buildPager();
  }
  document.documentElement.classList.toggle('is-narrow', narrow);

  // Telefonda odalar yan yana: sağa/sola kaydırınca oda değişir, üstte oda sekmeleri.
  function buildPager() {
    var main = $('main');
    var tabs = document.createElement('nav');
    tabs.className = 'pager__tabs'; tabs.setAttribute('aria-label', 'Rooms');
    pager = document.createElement('div');
    pager.className = 'pager'; pager.setAttribute('data-pager', '');
    [['kitchen', '#kitchen'], ['bathroom', '#bathroom'], ['living', '#living'], ['defne', '#defne'], ['garage', '#garage'], ['shed', '.shed']].forEach(function (x, i) {
      var el = $(x[1]); if (!el) return;
      var slide = document.createElement('div');
      slide.className = 'pager__slide'; slide.dataset.slide = x[0];
      slide.appendChild(el);
      pager.appendChild(slide);
      var b = document.createElement('button');
      b.type = 'button'; b.dataset.go = i; b.dataset.roomTab = x[0];
      b.addEventListener('click', function () { goSlide(i); });
      tabs.appendChild(b);
      pagerTabs.push(b);
    });
    var hall = $('#hall'); if (hall) hall.remove();
    main.insertBefore(pager, main.firstChild);
    main.insertBefore(tabs, pager);
    var raf = 0;
    pager.addEventListener('scroll', function () {
      if (raf) return;
      raf = requestAnimationFrame(function () { raf = 0; markSlide(); });
    }, { passive: true });
    markSlide();
  }
  function curSlide() { return pager ? Math.round(pager.scrollLeft / Math.max(1, pager.clientWidth)) : 0; }
  function goSlide(i) {
    if (!pager) return;
    pager.scrollTo({ left: i * pager.clientWidth, behavior: reduced ? 'auto' : 'smooth' });
  }
  function markSlide() {
    var k = curSlide();
    pagerTabs.forEach(function (b, i) {
      var on = i === k;
      b.classList.toggle('is-here', on);
      b.setAttribute('aria-current', on ? 'true' : 'false');
      if (on && b.scrollIntoView && b.parentNode.scrollWidth > b.parentNode.clientWidth) {
        var p = b.parentNode, x = b.offsetLeft - (p.clientWidth - b.offsetWidth) / 2;
        p.scrollTo({ left: Math.max(0, x), behavior: 'smooth' });
      }
    });
    if (k > 0) document.documentElement.classList.add('has-swiped');
  }
  function goRoom(id) {
    if (!pager) { var el = document.getElementById(id); if (el) el.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth' }); return; }
    var i = pagerTabs.findIndex(function (b) { return b.dataset.roomTab === id; });
    window.scrollTo({ top: 0, behavior: reduced ? 'auto' : 'smooth' });
    if (i >= 0) goSlide(i);
  }

  // ------------------------------------------------------------ dil
  var STR = {
    en: {
      hatch: 'The hatch',
      day0: 'Day 0 · The last minutes',
      lede: 'Grey Fever is in the air. Grandpa’s old bunker waits under the garden shed. You have a few minutes in the house, and room for ten things.',
      how: 'A playable demo of the game’s first minutes. Tap things to carry them, tap again to put them back. The rooms are different every visit.',
      godown: 'Go down to the bunker', godownShort: 'Go down', keepLooking: 'Keep looking',
      confirmTitle: 'Close the hatch?',
      confirmBody: function (n) { return 'You can still take ' + n + ' more. Once the hatch closes there’s no going back.'; },
      day1soon: 'The hatch is shut.',
      carried: 'What you carried',
      grandpa: 'Jan grabbed Carrot. Defne, her diary. Down below: Grandpa’s old bucket, two candles, a blanket and a survival guide.',
      whatever: 'Whatever you carried is all you’ll have for twenty days.',
      'continue': 'Continue to Day 1',
      again: 'Raid the house again',
      facts: 'In the game: twenty days, a choice every day, ten endings. It plays in your browser, in English or Turkish.',
      demo: 'Demo of Day 0. Rooms and rules come from the game.',
      noWater: 'No water.', noFood: 'No food.', noMask: 'No gas mask. Going outside will be risky.',
      empty: 'Your arms are empty.',
      battery: '3 nights of battery inside',
      carrySr: function (n) { return 'Carrying ' + n + ' of ' + LIMIT; },
      take: 'Carry', putBack: 'Put back',
      skip: 'Skip', sound: 'Sound on', swipe: 'Swipe for the other rooms',
      lastRun: 'One last run', piles: 'Two piles were left on the table. Time for only one.',
      yourGame: function (d) { return 'Your game · Day ' + d; }
    },
    tr: {
      hatch: 'Kapak',
      day0: 'Gün 0 · Son dakikalar',
      lede: 'Gri Ateş havaya karıştı. Dedenin eski sığınağı bahçedeki kulübenin altında. Evde birkaç dakikan ve on eşyalık yerin var.',
      how: 'Oyunun ilk dakikalarının oynanabilir demosu. Taşımak için eşyaya dokun, geri bırakmak için yine dokun. Odalar her ziyarette farklı.',
      godown: 'Sığınağa in', godownShort: 'İn', keepLooking: 'Aramaya devam',
      confirmTitle: 'Kapak kapansın mı?',
      confirmBody: function (n) { return 'Daha ' + n + ' eşya alabilirsin. Kapak kapanınca geri dönülmez.'; },
      day1soon: 'Kapak kapandı.',
      carried: 'Taşıdıkların',
      grandpa: 'Can, Havuç’u kaptı. Defne günlüğünü. Aşağıda dededen kalma bir kova, iki mum, bir battaniye ve bir hayatta kalma kitabı vardı.',
      whatever: 'Ne taşıdıysan, yirmi gün o kadar.',
      'continue': '1. güne devam et',
      again: 'Evi yeniden ara',
      facts: 'Oyunda: yirmi gün, her gün bir karar, on farklı son. Tarayıcıda, İngilizce ya da Türkçe oynanır.',
      demo: 'Gün 0 demosu. Odalar ve kurallar oyundan.',
      noWater: 'Hiç su yok.', noFood: 'Hiç yiyecek yok.', noMask: 'Gaz maskesi yok. Dışarı çıkmak riskli olacak.',
      empty: 'Kolların boş.',
      battery: 'içinde 3 gecelik pil',
      carrySr: function (n) { return LIMIT + ' eşyadan ' + n + ' tanesi taşınıyor'; },
      take: 'Taşı', putBack: 'Geri bırak',
      skip: 'Geç', sound: 'Sesi aç', swipe: 'Diğer odalar için yana kaydır',
      lastRun: 'Kapağa son koşu', piles: 'Masada iki yığın kalmıştı. Yalnızca birine vakit vardı.',
      yourGame: function (d) { return 'Oyunun · Gün ' + d; }
    }
  };
  var lang = 'en';
  try { var saved = localStorage.getItem('hth_lang'); if (saved === 'tr' || saved === 'en') lang = saved; } catch (e) {}
  // Oyundan "Yeni oyun" ile gelinirse dil adreste: ?lang=tr|en
  var qLang = (location.search.match(/[?&]lang=(tr|en)\b/) || [])[1];
  if (qLang) { lang = qLang; try { localStorage.setItem('hth_lang', lang); } catch (e) {} }
  var t = function (k) { return STR[lang][k]; };

  // ------------------------------------------------------------ durum
  var state = { rooms: {}, taken: [], closed: false, pack: null };

  function shuffleRooms() {
    state.rooms = {};
    G.rooms.forEach(function (room) {
      // Oyundaki kural: "kesin" olanlar hep var, diğerleri %60 ihtimalle.
      state.rooms[room.id] = room.pool.map(function (e, i) { return (e.sure || Math.random() < 0.6) ? i : -1; }).filter(function (i) { return i >= 0; });
    });
    state.taken = [];
    state.closed = false;
    state.pack = null;
  }
  function isTaken(room, i) { return state.taken.some(function (x) { return x.room === room && x.i === i; }); }
  function itemLabel(entry) {
    var def = G.items[entry.id];
    var name = def ? def[lang] : entry.id;
    if (def && def.unit > 1 && def.unitName) return { name: name, qty: entry.qty + ' ' + def.unitName[lang] };
    return { name: name, qty: entry.qty > 1 ? '×' + entry.qty : '' };
  }

  // ------------------------------------------------------------ çizim
  function renderTags() {
    G.rooms.forEach(function (room) {
      var ul = $('[data-tags="' + room.id + '"]');
      if (!ul) return;
      ul.innerHTML = '';
      ul.setAttribute('aria-label', room.name[lang]);
      state.rooms[room.id].forEach(function (i) {
        var entry = room.pool[i];
        var a = room.anchors[i];
        var li = document.createElement('li');
        li.className = 'tag-slot';
        li.style.setProperty('--x', (a[0] / 16) + '%');
        li.style.setProperty('--y', (a[1] / 9) + '%');
        var b = document.createElement('button');
        b.type = 'button';
        b.className = 'tag';
        var lab = itemLabel(entry);
        b.innerHTML = '<img class="tag__img" alt="" src="assets/items/' + entry.id + '.svg"><span class="tag__text"><span class="tag__name"></span> <span class="tag__qty"></span></span>';
        b.querySelector('.tag__name').textContent = lab.name;
        b.querySelector('.tag__qty').textContent = lab.qty;
        b.dataset.room = room.id; b.dataset.i = i;
        b.addEventListener('click', onTag);
        li.appendChild(b);
        ul.appendChild(li);
      });
    });
    syncTags();
  }
  function syncTags() {
    var full = state.taken.length >= LIMIT;
    $$('.tag').forEach(function (b) {
      var on = isTaken(b.dataset.room, +b.dataset.i);
      b.setAttribute('aria-pressed', on ? 'true' : 'false');
      b.classList.toggle('is-taken', on);
      b.classList.toggle('is-blocked', !on && (full || state.closed));
      b.disabled = state.closed;
      b.title = on ? t('putBack') : t('take');
    });
    var n = state.taken.length;
    $('.carry__n').textContent = n;
    $('[data-carry-sr]').textContent = t('carrySr')(n);
    $('.carrybar').style.setProperty('--fill', n / LIMIT);
    $('.godown__n').textContent = '(' + n + '/' + LIMIT + ')';
    $('[data-narrator]').textContent = carryLine(n)[lang];
  }
  function carryLine(n) {
    var L = G.carryLines; // oyundaki sıra: 0, <4, <7, <limit, dolu
    return n === 0 ? L[0] : n < 4 ? L[1] : n < 7 ? L[2] : n < LIMIT ? L[3] : L[4];
  }
  function bump() {
    var c = $('.carry');
    c.classList.remove('is-bump'); void c.offsetWidth; c.classList.add('is-bump');
  }
  function onTag(ev) {
    if (state.closed) return;
    var b = ev.currentTarget, room = b.dataset.room, i = +b.dataset.i;
    var k = state.taken.findIndex(function (x) { return x.room === room && x.i === i; });
    if (k >= 0) state.taken.splice(k, 1);
    else if (state.taken.length < LIMIT) { state.taken.push({ room: room, i: i }); bump(); }
    else { b.classList.remove('is-shake'); void b.offsetWidth; b.classList.add('is-shake'); return; }
    syncTags();
  }

  function applyLang() {
    document.documentElement.lang = lang;
    $$('[data-i18n]').forEach(function (el) { var v = t(el.dataset.i18n); if (typeof v === 'string') el.textContent = v; });
    $$('[data-room-link]').forEach(function (a) {
      var id = a.dataset.roomLink; if (id === 'shed') return;
      var r = G.rooms.filter(function (x) { return x.id === id; })[0]; a.textContent = r.name[lang];
    });
    $$('[data-flavor]').forEach(function (p) {
      var r = G.rooms.filter(function (x) { return x.id === p.dataset.flavor; })[0];
      p.innerHTML = '<span class="flavor__room"></span> <span class="flavor__text"></span>';
      p.querySelector('.flavor__room').textContent = r.name[lang] + '.';
      p.querySelector('.flavor__text').textContent = r.flavor[lang];
    });
    $$('[data-lang]').forEach(function (b) { b.setAttribute('aria-pressed', b.dataset.lang === lang ? 'true' : 'false'); });
    pagerTabs.forEach(function (b) {
      var id = b.dataset.roomTab;
      var r = G.rooms.filter(function (x) { return x.id === id; })[0];
      b.textContent = id === 'shed' ? t('hatch') : r.name[lang];
    });
    renderTags();
    if (state.closed) renderBunker(false);
    if (!$('.lastrun').hidden) renderPiles();
    updateContinue();
    updateResume();
  }
  $$('[data-lang]').forEach(function (b) {
    b.addEventListener('click', function () {
      lang = b.dataset.lang;
      try { localStorage.setItem('hth_lang', lang); } catch (e) {}
      applyLang();
    });
  });

  // ------------------------------------------------------------ videolar (varsa)
  function addLoop(sel, src) {
    if (!src || reduced) return;
    var host = $(sel); if (!host) return;
    var v = document.createElement('video');
    v.className = 'plane plane--video'; v.src = src; v.muted = true; v.loop = true; v.playsInline = true; v.autoplay = true;
    v.setAttribute('aria-hidden', 'true');
    v.addEventListener('error', function () { v.remove(); });
    host.querySelector('.room__planes').insertBefore(v, host.querySelector('.plane--mid'));
  }
  addLoop('[data-scene="kitchen"]', MEDIA.kitchenFog);
  addLoop('[data-scene="garage"]', MEDIA.garageFog);

  // ------------------------------------------------------------ müzik
  // Oda ararken gergin bir döngü (tanıtım müziğinin ilk bölümü), kapakta tek vuruş. Film ve Gün 0 açıkken susar.
  // Tercih oyunla ortak: Flutter aynı anahtarı okur. Tarayıcı kuralı gereği ilk dokunuşta başlar.
  var CDN = 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/';
  var music = (function () {
    var KEY = 'flutter.music_on', a = null, touched = false, on = true;
    try { on = localStorage.getItem(KEY) !== 'false'; } catch (e) {}
    var btn = $('[data-music]');
    function busy() { return state.closed || document.hidden || !!document.querySelector('dialog.film[open], dialog.player[open]'); }
    function sync() {
      if (btn) {
        btn.setAttribute('aria-pressed', on ? 'true' : 'false');
        btn.setAttribute('aria-label', lang === 'tr' ? (on ? 'Müziği kapat' : 'Müziği aç') : (on ? 'Music off' : 'Music on'));
      }
      if (!on || !touched || busy()) { if (a) a.pause(); return; }
      if (!a) { a = new Audio(CDN + '6a91bc01-3bfe-4964-8291-aa5ce131a9cc.mp3'); a.loop = true; }
      if (a.paused) { var p = a.play(); if (p && p.catch) p.catch(function () {}); }
    }
    if (btn) btn.addEventListener('click', function () {
      on = !on; try { localStorage.setItem(KEY, on ? 'true' : 'false'); } catch (e) {}
      sync();
    });
    document.addEventListener('click', function () { touched = true; setTimeout(sync, 0); });
    document.addEventListener('visibilitychange', sync);
    return {
      sync: sync,
      slam: function () { if (on) { var s = new Audio(CDN + '6f7ea31b-a45e-48be-9766-35d4d0e59314.mp3'); var p = s.play(); if (p && p.catch) p.catch(function () {}); } }
    };
  })();

  // ------------------------------------------------------------ videolar: tanıtım filmi ve Gün 0
  // Tanıtım filmi: siteye girişte (oturum başına bir kez) sessiz başlar; Ses / Geç düğmeleri.
  // Son 5 sn'deki QR'lı kapanış kartı sitede gereksiz, 55. sn'de kapanır.
  var FILM_END = 55.0;
  var film = $('[data-film]'), fv = $('[data-film-video]');
  var filmDone = false;
  // Telefonda dik sürüm (altyazısı dile göre izden gelir), bilgisayarda yatay sürüm.
  if (film && narrow) {
    fv.src = 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/d13a0f59-c068-481c-bb6a-eb4398ae9e36.mp4';
    film.classList.add('film--tall');
    ['en', 'tr'].forEach(function (l) {
      var tr = document.createElement('track');
      tr.kind = 'subtitles'; tr.srclang = l; tr.label = l === 'tr' ? 'Türkçe' : 'English'; tr.src = 'assets/subs/film_' + l + '.vtt';
      fv.appendChild(tr);
    });
    fv.addEventListener('loadedmetadata', filmSubs);
    fv.addEventListener('playing', filmSubs);
  }
  // Yalnızca sayfanın dilindeki altyazı (tarayıcı izleri yükleyince kendiliğinden ikisini de açabiliyor).
  function filmSubs() {
    var tt = fv.textTracks || [];
    for (var i = 0; i < tt.length; i++) tt[i].mode = tt[i].language === lang ? 'showing' : 'disabled';
  }
  function closeFilm() {
    if (!film || filmDone) return;
    filmDone = true;
    fv.pause();
    if (film.open) film.close();
    music.sync();
    // Kapandıktan sonra indirmeye devam etmesin (telefonda veri)
    fv.removeAttribute('src'); try { fv.load(); } catch (e) {}
  }
  function openFilm() {
    if (!film || !film.showModal) return;
    var seen = null;
    try { seen = sessionStorage.getItem('hth_film'); sessionStorage.setItem('hth_film', '1'); } catch (e) {}
    if (seen) return;
    film.showModal();
    filmSubs();
    fv.muted = true;
    var p = fv.play(); if (p && p.catch) p.catch(function () { film.classList.add('needs-tap'); });
  }
  if (film) {
    $('[data-film-skip]').addEventListener('click', closeFilm);
    $('[data-film-sound]').addEventListener('click', function () {
      fv.muted = false; film.classList.add('has-sound'); film.classList.remove('needs-tap');
      var p = fv.play(); if (p && p.catch) p.catch(function () {});
    });
    // Durdur / başlat: düğme ya da videoya dokunmak
    var toggleFilm = function () {
      film.classList.remove('needs-tap');
      if (fv.paused) { var p = fv.play(); if (p && p.catch) p.catch(function () {}); } else fv.pause();
    };
    var syncToggle = function () {
      film.classList.toggle('is-paused', fv.paused);
      $('[data-film-toggle]').setAttribute('aria-label', fv.paused ? (lang === 'tr' ? 'Oynat' : 'Play') : (lang === 'tr' ? 'Durdur' : 'Pause'));
    };
    $('[data-film-toggle]').addEventListener('click', toggleFilm);
    fv.addEventListener('click', toggleFilm);
    fv.addEventListener('play', syncToggle);
    fv.addEventListener('pause', syncToggle);
    fv.addEventListener('ended', closeFilm);
    fv.addEventListener('timeupdate', function () { if (fv.currentTime >= FILM_END) closeFilm(); });
    fv.addEventListener('error', closeFilm);
    film.addEventListener('cancel', function (e) { e.preventDefault(); closeFilm(); });
  }

  // Gün 0 bölümü: "Sığınağa in" deyince açılır. Videonun sonundaki "A mı B mi, yorumlara yaz" kapanışı
  // (sosyal medya sürümü) sitede kesilir; video bitince ya da Geç'e basınca iki yığın gelir.
  var D0_END = 69.2;
  var player = $('[data-player]'), pv = $('[data-player-video]'), day0Then = null;
  function subs() {
    var tt = pv.textTracks || [];
    for (var i = 0; i < tt.length; i++) tt[i].mode = tt[i].language === lang ? 'showing' : 'disabled';
  }
  function endDay0() {
    var then = day0Then; day0Then = null;
    pv.pause();
    if (player.open) player.close();
    music.sync();
    if (then) then();
  }
  function playDay0(then) {
    if (!player || !player.showModal) { then(); return; }
    day0Then = then;
    player.showModal();
    music.sync();
    subs();
    try { pv.currentTime = 0; } catch (e) {}
    var p = pv.play(); if (p && p.catch) p.catch(function () {});
  }
  if (player) {
    $('[data-player-skip]').addEventListener('click', endDay0);
    pv.addEventListener('ended', endDay0);
    pv.addEventListener('timeupdate', function () { if (day0Then && pv.currentTime >= D0_END) endDay0(); });
    player.addEventListener('cancel', function (e) { e.preventDefault(); endDay0(); });
  }

  // ------------------------------------------------------------ kapak
  var dlg = $('[data-confirm]');
  $('[data-godown]').addEventListener('click', function () {
    if (state.closed) return;
    var left = LIMIT - state.taken.length;
    if (left > 0 && dlg && dlg.showModal) {
      $('[data-confirm-body]').textContent = t('confirmBody')(left);
      dlg.showModal();
    } else playDay0(showPiles);
  });
  if (dlg) {
    $('[data-confirm-yes]').addEventListener('click', function () { dlg.close(); playDay0(showPiles); });
    $('[data-confirm-no]').addEventListener('click', function () { dlg.close(); });
  }

  // Kapağa son koşu: oyundaki gibi iki yığından biri.
  function renderPiles() {
    var host = $('[data-piles]');
    host.innerHTML = '';
    ['A', 'B'].forEach(function (k) {
      var P = PILES[k];
      var b = document.createElement('button');
      b.type = 'button'; b.className = 'pile pile--' + k; b.dataset.pack = k;
      b.innerHTML = '<span class="pile__key" aria-hidden="true">' + k + '</span><span class="pile__name"></span><span class="pile__items"></span>';
      b.querySelector('.pile__name').textContent = P.name[lang];
      var box = b.querySelector('.pile__items');
      P.items.forEach(function (it) {
        var lab = itemLabel({ id: it[0], qty: it[1] });
        var s = document.createElement('span'); s.className = 'pile__item';
        s.innerHTML = '<img alt="" src="assets/items/' + it[0] + '.svg"><span></span>';
        s.querySelector('span').textContent = lab.name + (lab.qty ? ' ' + lab.qty : '');
        box.appendChild(s);
      });
      b.addEventListener('click', function () { state.pack = k; $('.lastrun').hidden = true; closeHatch(); });
      host.appendChild(b);
    });
  }
  function showPiles() {
    if (state.closed) return;
    renderPiles();
    $('.shed__act').hidden = true;
    var lr = $('.lastrun'); lr.hidden = false;
    lr.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth', block: 'center' });
    var first = lr.querySelector('.pile'); if (first) first.focus({ preventScroll: true });
  }

  function closeHatch() {
    state.closed = true;
    music.sync();
    setTimeout(music.slam, reduced ? 0 : 200);
    syncTags();
    var shed = $('.shed');
    var finish = function () {
      document.body.classList.add('is-dark');
      setTimeout(function () { renderBunker(true); }, reduced ? 0 : 650);
    };
    if (reduced) { shed.classList.add('is-closed'); finish(); return; }
    if (MEDIA.hatchSlam) {
      var v = document.createElement('video');
      v.className = 'plane plane--video plane--slam'; v.src = MEDIA.hatchSlam; v.muted = true; v.playsInline = true;
      shed.querySelector('.room__planes').appendChild(v);
      v.addEventListener('ended', finish);
      v.addEventListener('error', function () { v.remove(); slam(); });
      v.play().catch(function () { v.remove(); slam(); });
    } else slam();
    function slam() {
      shed.classList.add('is-slamming');
      setTimeout(function () { shed.classList.add('is-closed'); }, 240);
      setTimeout(finish, 900);
    }
  }

  function renderBunker(type) {
    var bunker = $('.bunker');
    bunker.hidden = false;
    var list = $('[data-list]');
    list.innerHTML = '';
    // Aynı eşya birden çok odadan alındıysa tek satırda toplanır (oyunun envanteri gibi).
    var sum = {}, order = [];
    var addIt = function (id, q) { if (!(id in sum)) { sum[id] = 0; order.push(id); } sum[id] += q; };
    state.taken.forEach(function (x) {
      var e = G.rooms.filter(function (r) { return r.id === x.room; })[0].pool[x.i];
      addIt(e.id, e.qty);
    });
    if (state.pack) PILES[state.pack].items.forEach(function (it) { addIt(it[0], it[1]); });
    var lines = order.map(function (id) {
      var lab = itemLabel({ id: id, qty: sum[id] });
      var extra = id === 'flashlight' ? ' (' + t('battery') + ')' : '';
      return lab.name + (lab.qty ? ' ' + lab.qty : '') + extra;
    });
    var ids2 = order.slice();
    if (!lines.length) { lines = [t('empty')]; ids2 = [null]; }
    lines.forEach(function (s, n) {
      var li = document.createElement('li');
      li.innerHTML = '<span class="sr-only"></span><img class="bunker__img" alt="" aria-hidden="true"><span class="typed" aria-hidden="true"></span>';
      li.querySelector('.sr-only').textContent = s;
      li.dataset.text = s;
      var im = li.querySelector('.bunker__img');
      if (ids2[n]) im.src = 'assets/items/' + ids2[n] + '.svg'; else im.remove();
      list.appendChild(li);
    });
    var ids = order;
    var warn = [];
    if (ids.indexOf('water') < 0) warn.push(t('noWater'));
    if (ids.indexOf('canned') < 0 && ids.indexOf('pasta') < 0) warn.push(t('noFood'));
    if (ids.indexOf('gas_mask') < 0) warn.push(t('noMask'));
    var w = $('[data-warn]'); w.innerHTML = '';
    warn.forEach(function (s) { var li = document.createElement('li'); li.textContent = s; w.appendChild(li); });
    updateContinue();
    if (type) {
      bunker.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth', block: 'start' });
      typeLines($$('li', list));
    } else $$('li .typed', list).forEach(function (s) { s.textContent = s.parentNode.dataset.text; });
    $('.narrator').classList.add('is-gone');
  }
  function typeLines(items) {
    if (reduced) { items.forEach(function (li) { li.querySelector('.typed').textContent = li.dataset.text; }); $('.bunker').classList.add('is-typed'); return; }
    var k = 0;
    (function next() {
      if (k >= items.length) { $('.bunker').classList.add('is-typed'); return; }
      var li = items[k++], s = li.dataset.text, n = 0, out = li.querySelector('.typed');
      (function tick() {
        out.textContent = s.slice(0, ++n);
        if (n < s.length) setTimeout(tick, 22); else setTimeout(next, 160);
      })();
    })();
  }
  function updateContinue() {
    var picks = state.taken.map(function (x) { return x.room + '.' + x.i; }).join(',');
    var href = GAME_URL + '?lang=' + lang + '&carry=' + (picks || 'none') + (state.pack ? '&pack=' + state.pack : '');
    $('[data-continue]').setAttribute('href', href);
  }
  $('[data-again]').addEventListener('click', function () {
    shuffleRooms();
    document.body.classList.remove('is-dark');
    $('.shed').classList.remove('is-slamming', 'is-closed');
    $('.shed__act').hidden = false;
    $('.lastrun').hidden = true;
    $('.bunker').hidden = true;
    $('.bunker').classList.remove('is-typed');
    $('.narrator').classList.remove('is-gone');
    renderTags();
    updateContinue();
    goRoom('kitchen');
  });

  // ------------------------------------------------------------ menüde hangi oda
  var links = $$('[data-room-link]');
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        var id = e.target.id;
        links.forEach(function (a) { a.classList.toggle('is-here', a.dataset.roomLink === id); });
      });
    }, { rootMargin: '-45% 0px -50% 0px' });
    ['kitchen', 'bathroom', 'living', 'defne', 'garage', 'shed'].forEach(function (id) { var el = document.getElementById(id); if (el) io.observe(el); });
  }

  // Aynı sitede kayıtlı bir oyun varsa (oyunun kendi kaydı), çubukta ona dönüş bağlantısı.
  function savedGame() {
    try {
      var raw = localStorage.getItem('flutter.bunker_game_save_v1');
      if (!raw) return null;
      var g = JSON.parse(JSON.parse(raw));
      return g && g.phase !== 'ended' && g.day > 0 ? g : null;
    } catch (e) { return null; }
  }
  function updateResume() {
    var a = $('[data-resume]'), g = savedGame();
    if (!a) return;
    if (g) { a.hidden = false; a.textContent = t('yourGame')(g.day); a.href = GAME_URL; } else a.hidden = true;
  }

  shuffleRooms();
  applyLang();
  updateResume();
  // Telefonda kaydırma ipucu (ilk kaydırmaya kadar)
  if (pager) {
    var hint = document.createElement('p');
    hint.className = 'pager__hint'; hint.setAttribute('aria-hidden', 'true');
    hint.innerHTML = '<span>&lsaquo;</span> <span data-i18n="swipe"></span> <span>&rsaquo;</span>';
    hint.querySelector('[data-i18n]').textContent = t('swipe');
    pager.parentNode.insertBefore(hint, pager);
  }
  openFilm();
})();
