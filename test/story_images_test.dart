import 'dart:io';
import 'package:bunker_diaries/game/game_screen.dart';
import 'package:bunker_diaries/game/story.dart';
import 'package:bunker_diaries/game/videos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('her hikâye gününün kendi görseli ve arşiv bölümü var', () {
    for (final e in storyDays.entries) {
      final p = eventImage(e.value);
      expect(p, isNot(contains('bunker')), reason: e.value);
      expect(File(p).existsSync(), isTrue, reason: p);
      expect(videoMedia(archiveEpisode(e.key, null)).video, isNotNull, reason: 'gün ${e.key}');
    }
  });
}
