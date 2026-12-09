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

/// Proverbs a player can solve each day.
const proverbsPerDay = 2;

/// How far back the archive goes.
const proverbArchiveDays = 365;

DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Days since the list started; the same proverbs for everyone on a given calendar day.
int proverbDayNumber(DateTime day) => _day(day).difference(DateTime.utc(2026, 12, 1)).inDays;

/// The [slot]-th (0-based) proverb of [day].
Proverb proverbFor(List<Proverb> all, DateTime day, int slot) {
  final i = (proverbDayNumber(day) * proverbsPerDay + slot) % all.length;
  return all[i < 0 ? i + all.length : i];
}

String proverbKey(String dayKey, int slot) => '$dayKey#$slot';
