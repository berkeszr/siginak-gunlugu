// Oyun içi videolar: Gün 0 açılışı, her günün bölümü ve seçimden sonraki sonuç klibi.
//
// Videolar uygulamanın içinde değil, Higgsfield CloudFront adresinde durur (aşağıdaki liste).
// Altyazılar uygulamayla gelir: assets/subs/<klip>_<tr|en>.srt.
// Listede olmayan klip için düğme çıkmaz.
import '../models.dart';
import 'engine.dart';
import 'story.dart';

/// Videoların adresi: Higgsfield'in CloudFront deposu (r2.dev bazı internet bağlantılarından açılmıyor).
/// Not: bu dosyalar Higgsfield hesabında durur; oradan silinirse oyundan da kaybolur.
/// Aynı dosyaların yedeği R2'de: bunker-diaries/oyun/<klip>.mp4
const videoBaseUrl = 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb';

/// Klip id → Higgsfield medya id.
const _mediaIds = <String, String>{
  'd00_ep': '76854aee-9766-4d1c-9471-967e40d0f065',
  'd01_clip_A': '77c3763d-9552-4e6b-b85b-a418990cb991',
  'd01_clip_B': 'c6748b84-35ca-4d9f-be25-52582a967761',
  'd02_clip_A': 'fc9cdc2a-16fa-4cc3-a917-915b3be14f82',
  'd02_clip_B': '645b8396-6546-47a7-93d7-66bc2b3821f7',
  'd02_ep': '34a9230f-3150-4040-b475-d4aa388667d0',
  'd03_clip_A': 'b162c22b-ad33-4ad4-b074-eb00fac5fada',
  'd03_clip_B': '0b1cbbc1-4cb9-4ac0-89f2-20acf7c91d14',
  'd03_ep_A': 'b2374e42-8f8d-4d38-b2c8-3d02f77abf21',
  'd03_ep_B': 'a48830d0-b9f3-4dc6-a2ce-988c6ab5f648',
  'd04_clip_A': 'd55785aa-ef6d-4041-9617-3efb0c3460af',
  'd04_clip_B': '89cf144f-bb0d-476c-8f74-81c5a463bf1d',
  'd04_ep': 'c56c67dd-80a6-460f-9c23-2c1f884c12b3',
  'd05_clip_A': 'e458d715-cb6d-49e7-8a17-d49c3800d4eb',
  'd05_clip_B': 'e929641f-14bf-45c9-9893-42eafd681e95',
  'd05_ep_A': 'fbfb2832-4abf-41f6-83cf-bee8654c6bf7',
  'd05_ep_B': 'fd1f64a7-61bf-4d7f-b1b6-146fc53d3df6',
  'd06_clip_A': '8c416dd7-5142-490f-a023-dc3ff46a0bf9',
  'd06_clip_B': 'ec4dda20-1654-483a-a749-387ed720cc27',
  'd06_ep_A': '5002ceb0-752d-4bb0-b4e1-308251cb9052',
  'd06_ep_B': '84d3f4b0-5842-4f20-b65c-636f364ab301',
  'd07_clip_A': '424bcd1e-f540-4bc9-a2d6-d1899a42b19a',
  'd07_clip_B': 'c17559b3-8c53-4dc5-93af-31c8afb26783',
  'd07_ep': 'ba555072-20b0-4eef-bc6a-47eb74c92a6d',
  'd08_clip_A': 'd0693bde-1227-40da-8b5c-54493a696edc',
  'd08_clip_B': '3b710e6d-0216-41ba-b001-edbec132d2d7',
  'd08_ep': 'a453daeb-eab6-42f8-90df-7275d84aa9b1',
  'd09_clip_A': '6d93c9bf-bb3a-4329-a3e6-1303e219e6c6',
  'd09_clip_B': 'd9bba6d7-a47a-4e87-ae5a-522f8208eec8',
  'd09_ep': '0fbb067a-84c5-4aad-858f-61942ac67055',
  'd10_clip_A': '69363d62-3db9-4887-8ddd-b63c6ca2c89c',
  'd10_clip_B': 'b6340d2b-ce45-47a1-8c42-c1900d08b4e4',
  'd10_ep_A': '40dc0fec-16a1-4722-b86a-7671ea299543',
  'd10_ep_B': '0294e6fe-f244-48f1-80f0-be7473cfdb83',
  'd11_clip_A': '5641eb4e-b45f-4c7b-85e7-b1fea1b327e0',
  'd11_clip_B': '9a67f5e2-839b-49aa-86cb-6f6dae282764',
  'd11_ep': '3a3a51a3-62cb-4686-8c83-752f2722affa',
  'd12_clip_A': '3ce70c10-f786-41bc-93a8-0c735869bea6',
  'd12_clip_B': '377c0589-a1d3-411a-b223-908042a577cc',
  'd12_ep': '475c8490-b066-4987-9130-6d7712a7c6d1',
  'd13_clip_A': 'e0cdd3ac-fd12-4b36-a07c-04335aa19815',
  'd13_clip_B': '19ca7494-8d6c-4ce9-b982-6574c51a4c09',
  'd13_ep_A': 'ac42bfcd-2cae-4f63-8f3a-98cb08796b82',
  'd13_ep_B': 'ca483015-de02-47ec-a3c4-d381127d822a',
  'd14_clip_A': '1b869529-7dac-4945-a740-f6454ea6c938',
  'd14_clip_B': 'fdfbfbfc-0875-406b-8429-662cd82a554e',
  'd14_ep': 'd940b621-0d72-4a6a-b0c0-302d297db768',
  'd15_clip_A': 'b9b503d6-4822-4e3c-b6e9-b7ffcac784bb',
  'd15_clip_B': '186afc5f-554b-4a5c-9255-4c95023a71b1',
  'd15_ep': 'b36f6173-dfab-4769-bde6-f377798f6970',
  'd16_clip_A': '37b412f2-6061-4e43-bf1b-423aaf0f2e44',
  'd16_clip_B': 'dbf23b59-3a59-4700-b47f-1f614f5e0c7d',
  'd16_ep': '16df2507-79fd-4776-b14c-60da6a7dc9bd',
  'd17_clip_A': '7d6a00c8-d273-4856-8841-dc02978b6c53',
  'd17_clip_B1': 'a0ac5c53-42f4-4608-add2-b767f39741a9',
  'd17_clip_B2': 'e29ef5fd-7e19-4aba-8433-967e15718e98',
  'd17_ep_A': 'f54cc7ad-767f-4d1d-9f4d-0db8ab255868',
  'd17_ep_B': 'c076639e-f38d-40d3-9a55-c9bfec77b755',
  'd18_clip_A': '8d1c7551-d455-4470-b570-c9a9ed56fe3c',
  'd18_clip_B': 'ab5b02f6-9ff8-4f96-a68a-326c82fc9240',
  'd18_ep': 'e9f1bbe2-0636-4b1a-9af6-633ac6acca4c',
  'd19_clip_A': 'b79ead77-629f-49c1-9559-2ed5b3349287',
  'd19_clip_B': '58978bc0-6a08-4828-b6b4-04d314f9a8a9',
  'd19_ep': '51716ba4-5ce1-484e-a20f-7841ae2e5710',
  'd20_clip_A_seen': 'bfe84419-4a11-4690-9558-e78d4a6900cb',
  'd20_clip_A_unseen': '8439b03e-ed73-4b00-92ef-5f5a5919e04e',
  'd20_clip_B': '593ac900-5977-4a97-aef0-57b73ea8a1eb',
  'd20_ep_A': '175c6104-42d3-4715-96bf-6a3c0903e310',
  'd20_ep_B': '3f003a64-a550-42b3-a90f-c53e1a5c6506',
};

bool get videosEnabled => videoBaseUrl.isNotEmpty;

/// Altyazısı olmayan klipler (şu an hepsinin altyazısı var).
const _noSubs = <String>{};

/// Listedeki dosyanın yerine geçen klipler (tam adres). Gün 1 bölümleri baştaki Gün 0 özeti kesilmiş hâlleriyle
/// Higgsfield CDN'inde (18 Ara): Gün 0 artık sitede ve Gün 0 ekranında izleniyor, Gün 1'de tekrar etmesin.
const _overrides = <String, String>{
  'd01_ep_A': 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/0300d9b0-f3b8-46e8-874c-f016bade27b2.mp4',
  'd01_ep_B': 'https://d2ol7oe51mr4n9.cloudfront.net/user_3MKWlKq2OgzGML8qVa8g6hvIPSb/c4b3e4bb-86fb-4420-84c6-f7f0ec484d8c.mp4',
};

/// Klip id'sinden oynatıcı medyası.
EpisodeMedia videoMedia(String id) {
  final subs = !_noSubs.contains(id);
  return EpisodeMedia(
    _overrides[id] ?? (_mediaIds[id] == null ? null : '$videoBaseUrl/${_mediaIds[id]}.mp4'),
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

/// İki sürümü olan günler; arşivde izlenen sürüm bilinmiyorsa A açılır.
const _variantDays = {1, 3, 5, 6, 10, 13, 17, 20};
String archiveEpisode(int day, String? watched) => watched ?? 'd${_dd(day)}_ep${_variantDays.contains(day) ? '_A' : ''}';
