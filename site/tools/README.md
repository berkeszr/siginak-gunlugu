# Tanıtım sitesi araçları

Site `site/` klasöründe; GitHub Pages'te kökte yayınlanır, oyun `play/` altında.
Bu klasör yayına çıkmaz.

- `scenes.mjs` · oda sahnelerini çizer → `../assets/scenes/*.svg`
- `items.mjs` · eşya çizimlerini çizer → `../assets/items/*.svg`
- `gamedata.json` · oyunun `lib/game/scavenge.dart` ve `items.dart` dosyalarından çıkarılmış oda/eşya verisi. `../data.js` bundan üretildi. Oyunda odalar ya da eşyalar değişirse ikisi de yeniden üretilmeli; sitedeki seçim oyuna `?carry=oda.sıra` ile, havuzdaki sıraya göre gider.
- `BRIEF.md` · sitenin tasarım özeti.

Çalıştırmak için: bu klasörde `npm i roughjs`, sonra `node scenes.mjs` ve `node items.mjs` (çıktı yolları `assets/...`; çalıştırmadan önce `site/` klasörüne geçin ya da yolları düzeltin).
