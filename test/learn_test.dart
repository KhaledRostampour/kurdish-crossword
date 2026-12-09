import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/core/l10n/kurdish_text.dart';
import 'package:peyvistan/features/learn/learn.dart';

void main() {
  for (final d in Dialect.values) {
    test('${d.name} lessons load and every practice word is spellable', () {
      final raw = jsonDecode(File('assets/data/${d.assetFolder}/learn.json').readAsStringSync()) as List;
      final lessons = [for (final l in raw) Lesson.fromJson(l as Map<String, dynamic>)];
      expect(lessons.length, greaterThanOrEqualTo(10));
      expect(lessons.map((l) => l.id).toSet().length, lessons.length);
      for (final l in lessons) {
        expect(l.cards, isNotEmpty, reason: l.id);
        expect(l.practice, isNotEmpty, reason: l.id);
        for (final p in l.practice) {
          expect(KurdishText.normalize(p.word, d), p.word, reason: '${l.id}: ${p.word}');
          expect(p.glyphs.length, inInclusiveRange(1, 10), reason: p.word);
        }
      }
      expect(lessonUnlocked(lessons, 0, {}), isTrue);
      expect(lessonUnlocked(lessons, 1, {}), isFalse);
      expect(lessonUnlocked(lessons, 1, {lessons.first.id}), isTrue);
    });
  }

  test('Sorani letter shapes', () {
    expect(soraniForms('ب'), hasLength(4));
    expect(soraniForms('ا'), hasLength(2));
  });
}
