// Oyun içi videolar: Gün 0 açılışı, her günün bölümü ve seçimden sonraki sonuç klibi.
//
// Videolar uygulamanın içinde değil, R2 deposunda durur (dosya adı = klip id + .mp4).
// Altyazılar uygulamayla gelir: assets/subs/<klip>_<tr|en>.srt.
// Adres boşsa oyun videosuz çalışır (düğmeler görünmez).
import '../models.dart';
import 'engine.dart';
import 'story.dart';

/// R2 deposunun herkese açık adresi (bunker-diaries bucket'ı, oyun/ klasörü).
/// Derlerken değiştirmek için: --dart-define=VIDEO_BASE_URL=https://...
const videoBaseUrl = String.fromEnvironment('VIDEO_BASE_URL', defaultValue: 'https://pub-8a50edf27f0d488292788df3ff9c6367.r2.dev/oyun');

bool get videosEnabled => videoBaseUrl.isNotEmpty;

/// Altyazısı olmayan klipler (Gün 0 ve Gün 1 açılışlarının SRT'si yok).
const _noSubs = {'d00_ep', 'd01_ep_A', 'd01_ep_B'};

/// R2 dışında duran klipler (tam adres). Gün 1 bölümleri baştaki Gün 0 özeti kesilmiş hâlleriyle
/// Higgsfield CDN'inde (18 Ara): Gün 0 artık sitede ve Gün 0 ekranında izleniyor, Gün 1'de tekrar etmesin.
const _overrides = <String, String>{
  'd01_ep_A': 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/0300d9b0-f3b8-46e8-874c-f016bade27b2.mp4',
  'd01_ep_B': 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/c4b3e4bb-86fb-4420-84c6-f7f0ec484d8c.mp4',
};

/// Klip id'sinden oynatıcı medyası.
EpisodeMedia videoMedia(String id) {
  final base = videoBaseUrl.endsWith('/') ? videoBaseUrl.substring(0, videoBaseUrl.length - 1) : videoBaseUrl;
  final subs = !_noSubs.contains(id);
  return EpisodeMedia(
    _overrides[id] ?? '$base/$id.mp4',
    subs ? 'asset:assets/subs/${id}_en.srt' : null,
    subs ? 'asset:assets/subs/${id}_tr.srt' : null,
  );
}

String _dd(int d) => d.toString().padLeft(2, '0');

/// Senaryodaki oyuncu kadrosu: biri ölmüş ya da sığınakta değilse (keşifte) o günün videosu atlanır.
/// K = kemal, S = selin, D = defne, J = can (Jan).
const _cast = <int, List<String>>{
  1: ['kemal', 'selin', 'defne', 'can'],
  2: ['kemal', 'selin', 'defne', 'can'],
  9: ['kemal', 'selin', 'defne', 'can'],
  18: ['kemal', 'selin', 'defne', 'can'],
  3: ['kemal', 'selin', 'can'],
  4: ['kemal', 'selin', 'can'],
  5: ['kemal', 'selin', 'can'],
  6: ['kemal', 'selin', 'can'],
  7: ['kemal', 'selin', 'can'],
  11: ['kemal', 'selin', 'can'],
  12: ['kemal', 'selin', 'can'],
  14: ['kemal', 'selin', 'can'],
  17: ['kemal', 'selin', 'can'],
  19: ['kemal', 'selin', 'can'],
  20: ['kemal', 'selin', 'can'],
  8: ['kemal', 'selin'],
  15: ['kemal', 'selin'],
  10: ['kemal', 'selin'],
  13: ['kemal', 'selin'],
  16: ['kemal', 'can'],
};

bool _castOk(Game g, int day) => (_cast[day] ?? const []).every((id) => g.s.here(id) != null);

/// Bugünkü olay o günün hikâye olayı mı (ör. Gün 3 → S03)?
bool _isStoryEvent(Game g) => g.s.day >= 1 && g.s.day <= 20 && g.s.eventId == storyDays[g.s.day];

/// Gün 0 açılış videosu.
String? introVideo(Game g) => videosEnabled ? 'd00_ep' : null;

/// Olay ekranında oynatılacak bölüm (yoksa null).
String? episodeVideo(Game g) {
  if (!videosEnabled || !_isStoryEvent(g)) return null;
  final d = g.s.day;
  if (!_castOk(g, d)) return null;
  final f = g.s.flags;
  final v = switch (d) {
    1 => f['pack'] == 'B' ? 'B' : 'A',
    3 => f['sawFootprints'] == true ? 'A' : 'B',
    5 => f['strangerHelped'] == true ? 'A' : 'B',
    6 => g.s.has('radio') ? 'A' : 'B',
    10 || 13 => g.s.here('emir') != null ? 'A' : 'B',
    17 => f['junkmanHelped'] == true ? 'A' : 'B',
    20 => rescue(g) >= convoyNeedOf(g) ? 'A' : 'B',
    _ => null,
  };
  return v == null ? 'd${_dd(d)}_ep' : 'd${_dd(d)}_ep_$v';
}

/// Sonuç ekranında oynatılacak klip (yoksa null).
String? resultVideo(Game g) {
  if (!videosEnabled || !_isStoryEvent(g)) return null;
  final d = g.s.day;
  if (!_castOk(g, d)) return null;
  final k = g.s.flags['chosen'] as String?;
  if (k != 'A' && k != 'B') return null;
  final p = 'd${_dd(d)}_clip_';
  if (d == 17 && k == 'B') return g.s.flags['junkmanHelped'] == true ? '${p}B1' : '${p}B2';
  if (d == 20 && k == 'A') return g.s.ending != null ? '${p}A_seen' : '${p}A_unseen';
  return '$p$k';
}
