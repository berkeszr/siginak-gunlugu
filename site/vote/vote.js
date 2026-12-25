/* İzleyicinin telefonu: kod QR'dan gelir (?k=ABCD) ya da elle yazılır. */
(function () {
  'use strict';
  var H = window.HTH, h = H.h, app = document.getElementById('app'), q = new URLSearchParams(location.search);
  var lang = q.get('lang') || H.store.get('hth_vote_lang') || (/^tr/i.test(navigator.language) ? 'tr' : 'en');
  if (lang !== 'tr') lang = 'en';
  var code = (q.get('k') || '').toUpperCase(), st = null, mine = null, mineRound = -1, pending = false, note = '', timer, seq = 0;
  var id = H.store.get('hth_voter');
  if (!/^[0-9a-f-]{36}$/.test(id || '')) { id = crypto.randomUUID(); H.store.set('hth_voter', id); }
  var T = {
    en: { ask: 'Enter the code on the screen', go: 'Join', bad: 'No show with that code.', wait: 'You\'re in. Watch the screen.', wait2: 'The buttons appear here when the vote opens.', q: 'What should they do?', ok: 'Vote counted. You can change it until the vote closes.', tap: 'Tap one.', late: 'That vote just closed.', net: 'No connection. Trying again…', won: 'The room chose', next: 'Watch the screen to see what happens.', day: 'Day ', code: 'Show code' },
    tr: { ask: 'Ekrandaki kodu yaz', go: 'Katıl', bad: 'Bu kodla bir gösteri yok.', wait: 'İçeridesin. Ekranı izle.', wait2: 'Oylama açılınca düğmeler burada çıkacak.', q: 'Ne yapsınlar?', ok: 'Oyun sayıldı. Oylama kapanana kadar değiştirebilirsin.', tap: 'Birine dokun.', late: 'Bu oylama az önce kapandı.', net: 'Bağlantı yok. Yeniden deneniyor…', won: 'Salonun seçimi', next: 'Ne olacağını görmek için ekranı izle.', day: 'Gün ', code: 'Gösteri kodu' }
  };
  var t = function (k) { return T[lang][k]; };

  function cast(k) {
    var round = st.round, old = mine;
    if (pending) return;
    pending = true; mine = k; mineRound = round; note = ''; draw();
    H.rpc('live_vote', { p_code: code, p_round: round, p_voter: id, p_key: k }).then(function (r) {
      if (!r.ok) { mine = old; note = t('late'); poll(); } else note = t('ok');
    }).catch(function () { mine = old; note = t('net'); }).finally(function () { pending = false; draw(); });
  }
  function draw() {
    document.documentElement.lang = lang;
    var body = h('div', { 'class': 'voter__body', 'aria-live': 'polite' }), day, x;
    if (!code || st === false) {
      var inp = h('input', { maxlength: 4, autocapitalize: 'characters', autocomplete: 'off', spellcheck: 'false', 'aria-label': t('code'), value: '' });
      body.append(h('h1', null, t('ask')), h('form', { on: { submit: function (e) { e.preventDefault(); code = inp.value.trim().toUpperCase(); st = null; note = ''; if (code) poll(); draw(); } } }, inp, h('button', { 'class': 'btn' }, t('go'))));
      if (st === false) body.append(h('p', null, t('bad')));
    } else if (!st || (!st.open && !st.winner)) {
      body.append(h('h1', null, st ? t('wait') : '…'), h('p', { 'class': 'dim' }, note || t('wait2')));
    } else {
      day = st.day; x = LIVE.days[day];
      body.append(h('p', { 'class': 'day' }, t('day') + day + ' · ' + x.t[lang]));
      if (st.open) {
        body.append(h('h1', null, t('q')));
        ['A', 'B'].forEach(function (k) {
          body.append(h('button', { 'class': 'big big--' + k, 'aria-pressed': String(mine === k), on: { click: function () { cast(k); } } }, h('span', { 'class': 'key' }, k), h('span', null, H.label(day, k, st.alt)[lang])));
        });
        body.append(h('p', { 'class': 'dim' }, note || (mine ? t('ok') : t('tap'))));
      } else {
        body.append(h('p', { 'class': 'dim' }, t('won')), h('h1', null, h('span', { 'class': 'key key--' + st.winner }, st.winner), ' ' + H.label(day, st.winner, st.alt)[lang]), h('p', { 'class': 'dim' }, t('next')));
      }
    }
    var lg = h('div', { 'class': 'lang', role: 'group' });
    ['en', 'tr'].forEach(function (l) { lg.append(h('button', { 'aria-pressed': String(lang === l), on: { click: function () { lang = l; note = ''; H.store.set('hth_vote_lang', l); draw(); } } }, l.toUpperCase())); });
    app.replaceChildren(h('div', { 'class': 'voter' + (mine && st && st.open ? ' has-vote' : '') }, h('div', { 'class': 'top' }, h('b', null, 'Hold the Hatch'), lg), body));
  }
  function poll() {
    clearTimeout(timer);
    if (!code) return;
    var me = ++seq;
    H.rpc('live_state', { p_code: code }).then(function (r) {
      if (me !== seq) return;
      var key = JSON.stringify(st && [st.round, st.open, st.winner]);
      st = r || false;
      if (st && st.round !== mineRound) { mine = null; mineRound = st.round; note = ''; }
      if (note === t('net')) { note = ''; key = ''; }
      if (key !== JSON.stringify(st && [st.round, st.open, st.winner])) draw(); // yalnızca değişince çiz: dokunuş bölünmesin
    }).catch(function () { if (me === seq) { note = t('net'); draw(); } }).finally(function () {
      if (me === seq && st !== false) timer = setTimeout(poll, 1800 + Math.random() * 600);
    });
  }
  document.addEventListener('visibilitychange', function () { if (!document.hidden) poll(); });
  draw(); poll();
})();
