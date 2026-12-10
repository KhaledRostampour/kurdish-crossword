import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';

/// One step of the knowledge challenge: a question (a quote, a place picture or a
/// general-knowledge clue) whose one-word answer is spelled on the letter wheel.
/// Built by tools/challenge/build_challenge.py into assets/data/DIALECT/challenge.json.
class ChallengeItem {
  ChallengeItem({required this.id, required this.cat, required this.prompt, required this.answer, this.image, this.fact = '', this.info = '', this.level = ''});

  factory ChallengeItem.fromJson(Map<String, dynamic> j) => ChallengeItem(
    id: j['id'] as String,
    cat: j['cat'] as String? ?? 'culture',
    prompt: j['q'] as String,
    answer: j['a'] as String,
    image: j['img'] as String?,
    fact: j['fact'] as String? ?? '',
    info: j['info'] as String? ?? '',
    level: j['lv'] as String? ?? '',
  );

  final String id;

  /// place, history, person, author, book, science, culture, nature, quote, space, body, tech, geo, food or mind.
  final String cat;
  final String prompt;

  /// Tile form (uppercase Kurmanji, ھ for Sorani /h/).
  final String answer;

  /// Phase picture id, for "which place is this?" steps.
  final String? image;

  /// A short fact shown once the answer is found.
  final String fact;

  /// A few more sentences of background, shown under the fact.
  final String info;

  /// easy, medium or hard (empty when unknown).
  final String level;

  List<String> get glyphs => KurdishText.glyphs(answer);
  String? get imageAsset => image == null ? null : 'assets/images/phases/$image.webp';
}

final challengeProvider = FutureProvider.family<List<ChallengeItem>, Dialect>((ref, d) async {
  try {
    final raw = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/challenge.json')) as List;
    return [for (final c in raw) ChallengeItem.fromJson(c as Map<String, dynamic>)];
  } catch (_) {
    return const [];
  }
});
