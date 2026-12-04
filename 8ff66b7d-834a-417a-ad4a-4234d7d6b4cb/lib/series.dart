import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'i18n.dart';

/// Çok dizili platform: Bunker dışındaki diziler (story = izle + oy ver).
/// Bunker'ın oyun akışı game_api.dart'ta, ona dokunulmaz.

class Series {
  final String id, kind, titleTr, titleEn;
  final String? loglineTr, loglineEn, coverUrl;
  final int sort;
  Series.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        kind = (j['kind'] ?? 'story') as String,
        titleTr = j['title_tr'] as String,
        titleEn = j['title_en'] as String,
        loglineTr = j['logline_tr'] as String?,
        loglineEn = j['logline_en'] as String?,
        coverUrl = j['cover_url'] as String?,
        sort = (j['sort'] ?? 0) as int;
  bool get isGame => kind == 'game';
  String get title => lang.pick(titleTr, titleEn);
  String get logline => lang.pick(loglineTr ?? '', loglineEn ?? loglineTr ?? '');
}

class StoryOption {
  final String key, tr, en;
  final String? blurbTr, blurbEn;
  const StoryOption(this.key, this.tr, this.en, this.blurbTr, this.blurbEn);
  String get label => lang.pick(tr, en);
  String? get blurb => blurbTr == null ? null : lang.pick(blurbTr!, blurbEn ?? blurbTr!);
}

class SeriesEpisode {
  final int id, epNo;
  final String seriesId, titleTr, titleEn;
  final String? videoUrl, srtTr, srtEn, questionTr, questionEn;
  final List<StoryOption> options;
  SeriesEpisode.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        epNo = j['ep_no'] as int,
        seriesId = j['series_id'] as String,
        titleTr = j['title_tr'] as String,
        titleEn = j['title_en'] as String,
        videoUrl = j['video_url'] as String?,
        srtTr = j['srt_url_tr'] as String?,
        srtEn = j['srt_url_en'] as String?,
        questionTr = (j['choice'] as Map?)?['question_tr'] as String?,
        questionEn = (j['choice'] as Map?)?['question_en'] as String?,
        options = [
          for (final k in const ['A', 'B'])
            if ((j['choice'] as Map?)?[k] is Map)
              StoryOption(
                k,
                (j['choice'][k]['tr'] ?? '') as String,
                (j['choice'][k]['en'] ?? j['choice'][k]['tr'] ?? '') as String,
                j['choice'][k]['blurb_tr'] as String?,
                j['choice'][k]['blurb_en'] as String?,
              ),
        ];
  String get title => lang.pick(titleTr, titleEn);
  String? get question => questionTr == null ? null : lang.pick(questionTr!, questionEn ?? questionTr!);
}

/// Dizi listesi + story bölümleri + oyuncunun oyları.
/// Tablolar henüz yoksa (göç çalıştırılmadıysa) sessizce boş kalır; uygulama yalnız Bunker'la çalışır.
class SeriesRepo extends ChangeNotifier {
  final SupabaseClient db = Supabase.instance.client;
  List<Series> series = [];
  Map<String, List<SeriesEpisode>> episodes = {};
  Map<int, String> votes = {};

  List<Series> get stories => series.where((s) => !s.isGame).toList();

  Future<void> load() async {
    try {
      final r = await Future.wait([
        db.from('series').select().order('sort', ascending: true),
        db.from('series_episodes').select().order('ep_no', ascending: true),
      ]);
      series = (r[0] as List).map((e) => Series.fromJson(e as Map<String, dynamic>)).toList();
      final eps = (r[1] as List).map((e) => SeriesEpisode.fromJson(e as Map<String, dynamic>)).toList();
      episodes = {};
      for (final e in eps) {
        (episodes[e.seriesId] ??= []).add(e);
      }
      await loadVotes();
    } catch (e) {
      debugPrint('series load skipped: $e');
      series = [];
      episodes = {};
    }
    notifyListeners();
  }

  Future<void> loadVotes() async {
    final uid = db.auth.currentUser?.id;
    if (uid == null) return;
    final rows = await db.from('series_votes').select('episode_id, option_key').eq('user_id', uid);
    votes = {for (final v in (rows as List)) v['episode_id'] as int: v['option_key'] as String};
  }

  /// Oy verir. Hata olursa mesaj döner, başarıda null.
  Future<String?> vote(SeriesEpisode ep, String key) async {
    try {
      await db.from('series_votes').insert({'episode_id': ep.id, 'option_key': key});
      votes[ep.id] = key;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

final seriesRepo = SeriesRepo();
