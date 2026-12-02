import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';

/// A Kurdish proverb (پەندی پێشینان / gotina pêşiyan) played as a daily puzzle.
class Proverb {
  Proverb({required this.text, required this.clue, required this.words}) : glyphs = [for (final w in words) KurdishText.glyphs(w)];

  factory Proverb.fromJson(Map<String, dynamic> j) => Proverb(text: j['text'] as String, clue: j['clue'] as String, words: (j['words'] as List).cast<String>());

  /// The proverb as people write it.
  final String text;

  /// A riddle-style description shown before it is solved.
  final String clue;

  /// Normalized puzzle words, in reading order.
  final List<String> words;
  final List<List<String>> glyphs;
}

final proverbsProvider = FutureProvider.family<List<Proverb>, Dialect>((ref, d) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/proverbs.json')) as List;
  return [for (final p in raw) Proverb.fromJson(p as Map<String, dynamic>)];
});

/// The same proverb for everyone on a given calendar day.
Proverb proverbOfDay(List<Proverb> all, DateTime day) {
  final n = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026, 1, 1)).inDays;
  return all[n % all.length];
}
