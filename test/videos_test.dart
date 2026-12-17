// flutter test --dart-define=VIDEO_BASE_URL=https://example.r2.dev test/videos_test.dart
import 'package:bunker_diaries/game/engine.dart';
import 'package:bunker_diaries/game/videos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('gün 1: paket seçimine göre açılış ve sonuç klibi', () {
    if (!videosEnabled) return;
    for (final pack in ['A', 'B']) {
      final g = Game.newGame(7)..choosePack(pack);
      g.s.phase = 'event';
      expect(g.s.eventId, 'S01');
      expect(episodeVideo(g), 'd01_ep_$pack');
      expect(videoMedia(episodeVideo(g)!).srtTr, isNull);
      g.choose('B');
      expect(resultVideo(g), 'd01_clip_B');
      expect(videoMedia('d01_clip_B').srtTr, 'asset:assets/subs/d01_clip_B_tr.srt');
      expect(videoMedia('d01_clip_B').video, 'https://example.r2.dev/d01_clip_B.mp4');
    }
  });

  test('kadroda olmayan varsa video atlanır', () {
    if (!videosEnabled) return;
    final g = Game.newGame(7)..choosePack('A');
    g.s.chars['defne']!.away = true;
    expect(episodeVideo(g), isNull);
  });
}
