import 'package:flutter/foundation.dart';

/// Uygulama dili ve altyazı dili (TR/EN). Ses şimdilik yalnızca İngilizce.
class Lang extends ValueNotifier<String> {
  Lang() : super('tr');
  bool get tr => value == 'tr';
  String t(String key) => (_strings[key] ?? const {})[value] ?? key;
  String pick(String trText, String enText) => tr ? trText : enText;
}

final lang = Lang();

const Map<String, Map<String, String>> _strings = {
  'app_title': {'tr': 'Sığınak Günlüğü', 'en': 'Bunker Diaries'},
  'episodes': {'tr': 'Bölümler', 'en': 'Episodes'},
  'family': {'tr': 'Aile ve envanter', 'en': 'Family & inventory'},
  'day': {'tr': 'Gün', 'en': 'Day'},
  'locked': {'tr': 'Henüz yayınlanmadı', 'en': 'Not released yet'},
  'watch': {'tr': 'İzle', 'en': 'Watch'},
  'choose': {'tr': 'Sen olsan hangisini seçerdin?', 'en': 'What would you choose?'},
  'chosen': {'tr': 'Bu günün seçimi yapıldı', 'en': 'Today\'s choice is made'},
  'result': {'tr': 'Sonuç', 'en': 'Outcome'},
  'continue': {'tr': 'Devam', 'en': 'Continue'},
  'end_day': {'tr': 'Günü bitir', 'en': 'End the day'},
  'ration': {'tr': 'Paylaştır', 'en': 'Ration'},
  'food': {'tr': 'Yemek', 'en': 'Food'},
  'water': {'tr': 'Su', 'en': 'Water'},
  'inventory': {'tr': 'Envanter', 'en': 'Inventory'},
  'use': {'tr': 'Kullan', 'en': 'Use'},
  'treat': {'tr': 'Tedavi et', 'en': 'Treat'},
  'expedition': {'tr': 'Keşfe gönder', 'en': 'Send out'},
  'craft': {'tr': 'Kemal\'in tezgâhı', 'en': 'Kemal\'s workbench'},
  'subtitles': {'tr': 'Altyazı', 'en': 'Subtitles'},
  'new_game': {'tr': 'Yeni oyun', 'en': 'New game'},
  'away': {'tr': 'dışarıda', 'en': 'away'},
  'dead': {'tr': 'Artık yok', 'en': 'Gone'},
  'sanity': {'tr': 'Akıl sağlığı', 'en': 'Sanity'},
  'health_0': {'tr': 'Sağlıklı', 'en': 'Healthy'},
  'health_1': {'tr': 'Yorgun', 'en': 'Tired'},
  'health_2_sick': {'tr': 'Hasta', 'en': 'Sick'},
  'health_2_injured': {'tr': 'Yaralı', 'en': 'Injured'},
  'health_3': {'tr': 'Kritik', 'en': 'Critical'},
  'band_calm': {'tr': 'Sakin', 'en': 'Calm'},
  'band_tense': {'tr': 'Gergin', 'en': 'Tense'},
  'band_breaking': {'tr': 'Çöküşte', 'en': 'Breaking'},
  'band_crisis': {'tr': 'Kriz', 'en': 'Crisis'},
  'ended_separation': {'tr': 'Son: Ayrılık', 'en': 'Ending: Separation'},
  'ended_silence': {'tr': 'Son: Sessizlik', 'en': 'Ending: Silence'},
  'ended_last_one': {'tr': 'Son: Tek Kalan', 'en': 'Ending: The Last One'},
  'ended_crisis': {'tr': 'Son: Kriz', 'en': 'Ending: Crisis'},
  'ended_our_own_way': {'tr': 'Son: Kendi Yolumuz', 'en': 'Ending: Our Own Way'},
  'ended_rescue': {'tr': 'Son: Kurtarılış', 'en': 'Ending: Rescue'},
  // Yeni tasarım
  'tab_showcase': {'tr': 'Vitrin', 'en': 'Home'},
  'tab_series': {'tr': 'Dizi', 'en': 'Series'},
  'tab_shelter': {'tr': 'Sığınak', 'en': 'Shelter'},
  'platform': {'tr': 'Seçimli yapay zekâ dizileri', 'en': 'Interactive AI series'},
  'featured': {'tr': 'Öne çıkan', 'en': 'Featured'},
  'watch_day': {'tr': 'İzle · Gün {n}', 'en': 'Watch · Day {n}'},
  'day_soon': {'tr': 'Gün {n} yakında', 'en': 'Day {n} coming soon'},
  'go_series': {'tr': 'Diziye git', 'en': 'Open series'},
  'how_title': {'tr': 'Nasıl çalışır', 'en': 'How it works'},
  'how_1': {'tr': 'İzle', 'en': 'Watch'},
  'how_1d': {'tr': 'Her gün 60–90 sn\'lik yeni bir bölüm.', 'en': 'A new 60–90 s episode every day.'},
  'how_2': {'tr': 'Karar ver', 'en': 'Decide'},
  'how_2d': {'tr': 'Bölüm sonunda A ya da B.', 'en': 'A or B at the end.'},
  'how_3': {'tr': 'Hikâye değişir', 'en': 'Story changes'},
  'how_3d': {'tr': 'Sonuç senin sığınağında görünür.', 'en': 'The outcome shows up in your shelter.'},
  'coming_soon': {'tr': 'Yakında', 'en': 'Coming soon'},
  'characters': {'tr': 'Karakterler', 'en': 'Characters'},
  'go_shelter': {'tr': 'Sığınağa in', 'en': 'Go down to the shelter'},
  'watched': {'tr': 'İzlendi', 'en': 'Watched'},
  'today': {'tr': 'Bugün', 'en': 'Today'},
  'lock_short': {'tr': 'Kilitli', 'en': 'Locked'},
  'your_choice': {'tr': 'Senin seçimin', 'en': 'Your choice'},
  'unavailable': {'tr': 'Gerekli eşya yok', 'en': 'Missing the item'},
  'diary_title': {'tr': 'Defne\'nin günlüğü · Gün {n}', 'en': 'Defne\'s diary · Day {n}'},
  'tap_to_skip': {'tr': 'Hepsini görmek için dokun', 'en': 'Tap to show all'},
  'loading': {'tr': 'Sığınağa iniliyor…', 'en': 'Heading down…'},
  'retry': {'tr': 'Tekrar dene', 'en': 'Try again'},
  'load_error': {'tr': 'Bağlantı kurulamadı.', 'en': 'Could not connect.'},
  'video_error': {'tr': 'Video açılamadı.', 'en': 'The video could not be played.'},
  'paused': {'tr': 'Duraklatıldı', 'en': 'Paused'},
  'hunger': {'tr': 'Yemeksiz', 'en': 'No food'},
  'thirst': {'tr': 'Susuz', 'en': 'No water'},
  'days_short': {'tr': '{n} gün', 'en': '{n} d'},
  'give_food': {'tr': 'Yemek ver', 'en': 'Give food'},
  'give_water': {'tr': 'Su ver', 'en': 'Give water'},
  'family_title': {'tr': 'Aile', 'en': 'Family'},
  'end_day_q': {'tr': 'Günü bitirmek istiyor musun?', 'en': 'End the day?'},
  'end_day_d': {'tr': 'Gece olur: açlık, susuzluk, hastalık ve olaylar hesaplanır. Geri alınamaz.', 'en': 'Night falls: hunger, thirst, illness and events are rolled. This cannot be undone.'},
  'cancel': {'tr': 'Vazgeç', 'en': 'Cancel'},
  'empty_inventory': {'tr': 'Envanter boş.', 'en': 'Inventory is empty.'},
  'morale_hint': {'tr': 'Kalpli eşyalar moral verir; dokun ve kullan.', 'en': 'Heart items lift morale; tap to use.'},
  'who': {'tr': 'Kim gidecek?', 'en': 'Who goes?'},
  'where': {'tr': 'Nereye?', 'en': 'Where?'},
  'who_uses': {'tr': 'Kim kullanacak?', 'en': 'Who uses it?'},
  'need_n': {'tr': 'En az {n} kişi seç.', 'en': 'Pick at least {n}.'},
  'out_now': {'tr': 'Dışarıda', 'en': 'Out now'},
  'episode_list': {'tr': 'Bölümler', 'en': 'Episodes'},
  'expedition_short': {'tr': 'Keşif', 'en': 'Scavenge'},
  'craft_short': {'tr': 'Tezgâh', 'en': 'Workbench'},
  'more_series': {'tr': 'Diğer diziler', 'en': 'More series'},
  'episodes_n': {'tr': '{n} bölüm', 'en': '{n} episodes'},
  'no_episodes': {'tr': 'Henüz bölüm yok.', 'en': 'No episodes yet.'},
  'ep_short': {'tr': 'Bölüm', 'en': 'Ep'},
  'new_ep': {'tr': 'Yeni', 'en': 'New'},
  'vote_saved': {'tr': 'Seçimin kaydedildi', 'en': 'Your choice is saved'},
  'vote_saved_d': {'tr': 'Sonraki bölüm bu karara göre şekillenecek.', 'en': 'The next episode will follow this decision.'},
  'quiet_night': {'tr': 'Sessiz bir gece geçti. Gün {n} başladı.', 'en': 'A quiet night. Day {n} begins.'},
};

extension LangFormat on Lang {
  /// Türkçe büyük harf (i → İ). Dart'ın toUpperCase'i dile duyarlı değil.
  String up(String s) => tr ? s.replaceAll('i', 'İ').toUpperCase() : s.toUpperCase();

  /// {n} yer tutuculu metin
  String tn(String key, Object n) => t(key).replaceAll('{n}', '$n');
}

const Map<String, Map<String, String>> charNames = {
  'kemal': {'tr': 'Kemal', 'en': 'Kemal'},
  'selin': {'tr': 'Selin', 'en': 'Selin'},
  'defne': {'tr': 'Defne', 'en': 'Defne'},
  'can': {'tr': 'Can', 'en': 'Can'},
};
