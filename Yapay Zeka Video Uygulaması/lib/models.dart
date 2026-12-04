// Sunucudaki engine.ts State yapısının istemci karşılığı (salt okunur).

class Character {
  final String id;
  final int level; // 0 Sağlıklı · 1 Yorgun · 2 Hasta/Yaralı · 3 Kritik · 4 Ölü
  final String? ailment;
  final int hunger, thirst, sanity, crisisDays;
  final bool present;

  Character.fromJson(this.id, Map<String, dynamic> j)
      : level = (j['level'] ?? 0) as int,
        ailment = j['ailment'] as String?,
        hunger = (j['hunger'] ?? 0) as int,
        thirst = (j['thirst'] ?? 0) as int,
        sanity = (j['sanity'] ?? 0) as int,
        crisisDays = (j['crisisDays'] ?? 0) as int,
        present = (j['present'] ?? true) as bool;

  bool get alive => level < 4;
  String get healthKey => level == 2 ? 'health_2_${ailment ?? 'sick'}' : 'health_$level';
  String get band => sanity >= 70 ? 'calm' : sanity >= 40 ? 'tense' : sanity >= 15 ? 'breaking' : 'crisis';
}

class GameState {
  final int day;
  final Map<String, int> inventory;
  final Map<String, Character> characters;
  final Map<String, dynamic> flags;
  final List<Map<String, dynamic>> expeditions;
  final String? ended;
  final List<Map<String, dynamic>> log;

  GameState.fromJson(Map<String, dynamic> j)
      : day = (j['day'] ?? 0) as int,
        inventory = Map<String, int>.from((j['inventory'] ?? {}) as Map),
        characters = ((j['characters'] ?? {}) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, Character.fromJson(k, v as Map<String, dynamic>))),
        flags = Map<String, dynamic>.from((j['flags'] ?? {}) as Map),
        expeditions = List<Map<String, dynamic>>.from((j['expeditions'] ?? []) as List),
        ended = j['ended'] as String?,
        log = List<Map<String, dynamic>>.from((j['log'] ?? []) as List);

  bool get choseToday => flags['chosen_day'] == day;
  int count(String item) => inventory[item] ?? 0;
  List<Character> get present => characters.values.where((c) => c.alive && c.present).toList();
}

/// Oynatılacak dosyalar (video + iki altyazı)
class EpisodeMedia {
  final String? video, srtEn, srtTr;
  const EpisodeMedia(this.video, this.srtEn, this.srtTr);
}

class Episode {
  final int id, dayNo;
  final String titleTr, titleEn, eventId;
  final String? videoClean, srtEn, srtTr;
  /// Önceki günün seçimine göre açılış sürümleri: {"B": {"video":..., "srt_en":..., "srt_tr":...}}
  final Map<String, dynamic> variants;
  Episode.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        dayNo = j['day_no'] as int,
        titleTr = j['title_tr'] as String,
        titleEn = j['title_en'] as String,
        eventId = (j['event_id'] ?? '') as String,
        videoClean = j['video_url_clean'] as String?,
        srtEn = j['srt_url_en'] as String?,
        srtTr = j['srt_url_tr'] as String?,
        variants = Map<String, dynamic>.from((j['variants'] ?? {}) as Map);

  /// [prevChoice] bir önceki günün seçimi (A/B). Sürüm yoksa ana (A) dosyalar döner.
  EpisodeMedia media(String? prevChoice) {
    final v = prevChoice == null ? null : variants[prevChoice];
    if (v is Map) return EpisodeMedia(v['video'] as String?, v['srt_en'] as String?, v['srt_tr'] as String?);
    return EpisodeMedia(videoClean, srtEn, srtTr);
  }
}

class EventOption {
  final String key, labelTr, labelEn;
  final Map<String, dynamic>? requires;
  EventOption.fromJson(Map<String, dynamic> j)
      : key = j['key'] as String,
        labelTr = j['label_tr'] as String,
        labelEn = j['label_en'] as String,
        requires = j['requires'] as Map<String, dynamic>?;
}

class GameEvent {
  final String id, titleTr, titleEn;
  final List<EventOption> options;
  GameEvent.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        titleTr = j['title_tr'] as String,
        titleEn = j['title_en'] as String,
        options = ((j['options'] ?? []) as List).map((o) => EventOption.fromJson(o as Map<String, dynamic>)).toList();
}

class Item {
  final String id, nameTr, nameEn, category;
  final String? iconPath;
  Item.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        nameTr = j['name_tr'] as String,
        nameEn = j['name_en'] as String,
        category = j['category'] as String,
        iconPath = j['icon_path'] as String?;
}

/// Sunucu yanıtı: yeni durum + iki dilli mesajlar (+ seçimde zar bilgisi)
class GameResult {
  final GameState state;
  final List<({String tr, String en})> messages;
  final double? roll;
  GameResult.fromJson(Map<String, dynamic> j)
      : state = GameState.fromJson(j['state'] as Map<String, dynamic>),
        messages = ((j['messages'] ?? []) as List).map((m) => (tr: m['tr'] as String, en: m['en'] as String)).toList(),
        roll = (j['roll'] as num?)?.toDouble();
}
