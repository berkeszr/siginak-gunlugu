// İstemci tarafı içerik: dizi tanıtımı, karakterler, seçenek açıklamaları.
// Oyun verisi (olasılıklar, etkiler) burada DEĞİL; o sunucuda ve seed.sql'de.
// Açıklamalar sonucu ele vermez, yalnızca ikilemi anlatır.

import 'i18n.dart';

class Txt {
  final String tr, en;
  const Txt(this.tr, this.en);
  String get v => lang.pick(tr, en);
}

class Images {
  static const cover = 'assets/images/cover.jpg';
  static const banner = 'assets/images/banner.jpg';
  static const bunker = 'assets/images/bunker.jpg';
  static String character(String id) => 'assets/images/char_$id.jpg';
}

class CharacterInfo {
  final String id;
  final Txt name, role;
  const CharacterInfo(this.id, this.name, this.role);
}

class SeriesInfo {
  static const title = Txt('Sığınak Günlüğü', 'Bunker Diaries');
  static const logline = Txt(
    'Havaya gri bir ateş karıştı. Aydın ailesi, dedenin herkesin dalga geçtiği bahçe sığınağına son dakikalarda kapabildikleriyle indi. Her gün bir kapı çalınır, bir karar verilir.',
    'A grey fever is in the air. The Aydın family runs down to Grandpa\'s much-mocked garden bunker with whatever they could grab. Every day someone knocks, and someone has to decide.',
  );
  static const goal = Txt('40 gün. Hem hayatta, hem aklı başında.', '40 days. Alive, and still sane.');
  static const tags = [Txt('Kara mizah', 'Dark comedy'), Txt('Gerilim', 'Thriller'), Txt('Seçimli', 'Interactive')];
  static const totalDays = 40;

  static const characters = [
    CharacterInfo('kemal', Txt('Kemal', 'Kemal'), Txt('Baba · elektrikçi', 'Dad · electrician')),
    CharacterInfo('selin', Txt('Selin', 'Selin'), Txt('Anne · hemşire', 'Mom · nurse')),
    CharacterInfo('defne', Txt('Defne', 'Defne'), Txt('16 · en hızlısı', '16 · the fastest')),
    CharacterInfo('can', Txt('Can', 'Can'), Txt('8 · moral kaynağı', '8 · the morale')),
    CharacterInfo('havuc', Txt('Havuç', 'Carrot'), Txt('Pelüş tavşan · aile üyesi', 'Plush rabbit · family')),
  ];
}

/// "Yakında" konsept diziler — izlenemez, yalnızca etiket.
class ConceptSeries {
  final Txt title, line;
  final int colorA, colorB;
  const ConceptSeries(this.title, this.line, this.colorA, this.colorB);
  static const list = [
    ConceptSeries(Txt('Son Vardiya', 'Last Shift'), Txt('Fırtınalı bir gecede deniz fenerinde tek başına.', 'Alone in a lighthouse on a stormy night.'),
        0xFF2F4650, 0xFF6B7041),
    ConceptSeries(Txt('Son Otobüs', 'The Last Bus'), Txt('Şehirden çıkan son otobüste otuz yabancı.', 'Thirty strangers on the last bus out of town.'),
        0xFF4A3A2E, 0xFFA2532E),
  ];
}

/// Seçenek kartlarındaki kısa açıklamalar (olay → seçenek → metin).
const Map<String, Map<String, Txt>> optionBlurbs = {
  'E00': {
    'A': Txt('Radyo, konserve ve iskambil. Dış dünyadan haber alırsınız.', 'Radio, canned food and cards. You hear from the outside world.'),
    'B': Txt('İlk yardım çantası, su ve dergi. Hastalığa karşı hazırlıklısınız.', 'First aid kit, water and a magazine. Ready if someone gets sick.'),
  },
  'E01': {
    'A': Txt('Yabancı yemek getireceğine söz veriyor. Ama ışık onunla gider.', 'He promises to bring food. But the light leaves with him.'),
    'B': Txt('Işık sizde kalır. Yabancı kapıda kalır.', 'The light stays with you. The stranger stays outside.'),
  },
  'E07': {
    'A': Txt('Defne komşu evine gider. Tek maskeyle, tek başına.', 'Defne goes next door. One mask, on her own.'),
    'B': Txt('Herkes içeride kalır. Defne bunu unutmaz.', 'Everyone stays in. Defne won\'t forget it.'),
  },
};
