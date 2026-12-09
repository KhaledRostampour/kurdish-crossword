import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/core/l10n/kurdish_text.dart';
import 'package:peyvistan/features/proverbs/proverb.dart';

void main() {
  for (final d in Dialect.values) {
    test('${d.name} proverbs: words match the wheel letters and the daily pick rotates', () {
      final raw = jsonDecode(File('assets/data/${d.assetFolder}/proverbs.json').readAsStringSync()) as List;
      final all = [for (final p in raw) Proverb.fromJson(p as Map<String, dynamic>)];
      expect(all.length, greaterThanOrEqualTo(30));
      for (final p in all) {
        final split = p.text.split(RegExp(r'[\s;]+')).map((w) => KurdishText.normalize(w, d)).where((w) => w.isNotEmpty).toList();
        expect(split, p.words, reason: p.text);
        expect(p.glyphs.every((g) => g.isNotEmpty && g.length <= 12), isTrue, reason: p.text);
        expect(p.glyphs.any((g) => g.length > 2), isTrue, reason: '${p.text} has nothing to solve');
      }
      // two a day, every proverb once before any repeats, also for archive days before the start
      final picks = {
        for (var i = -10; i < all.length ~/ proverbsPerDay - 10; i++)
          for (var slot = 0; slot < proverbsPerDay; slot++) proverbFor(all, DateTime(2026, 12, 1).add(Duration(days: i)), slot).text,
      };
      expect(picks.length, (all.length ~/ proverbsPerDay) * proverbsPerDay);
    });
  }
}
