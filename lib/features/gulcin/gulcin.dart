import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';

/// Short excerpts by modern poets need their permission before a store release.
/// Set to false to hide every item marked `modern` in one place.
const gulcinIncludeModern = true;

/// One "Gulçin" (anthology) item: a few lines of poetry or a saying, with its author.
/// Built by tools/gulcin/build_gulcin.py into assets/data/DIALECT/gulcin.json.
class GulcinItem {
  GulcinItem({
    required this.id,
    required this.text,
    required this.author,
    required this.work,
    required this.kind,
    required this.modern,
    required this.bg,
    this.cat = '',
  });

  factory GulcinItem.fromJson(Map<String, dynamic> j) => GulcinItem(
    id: j['id'] as String,
    text: j['text'] as String,
    author: j['author'] as String? ?? '',
    work: j['work'] as String? ?? '',
    kind: j['kind'] as String? ?? 'poem',
    modern: j['modern'] as bool? ?? false,
    bg: j['bg'] as String,
    cat: j['cat'] as String? ?? '',
  );

  final String id;

  /// Lines separated by \n.
  final String text;
  final String author;

  /// Book or collection, when known.
  final String work;

  /// poem or saying.
  final String kind;
  final bool modern;

  /// poem (Kurdish classics), modern (new poets), proverb (Kurdish proverbs) or wisdom (sayings of well-known people).
  final String cat;

  /// Phase picture used as the background.
  final String bg;

  bool get isPoem => kind == 'poem';
  String get bgAsset => 'assets/images/phases/$bg.webp';
}

final gulcinProvider = FutureProvider.family<List<GulcinItem>, Dialect>((ref, d) async {
  try {
    final raw = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/gulcin.json')) as List;
    return [
      for (final g in raw)
        if (gulcinIncludeModern || !(g['modern'] as bool? ?? false)) GulcinItem.fromJson(g as Map<String, dynamic>),
    ];
  } catch (_) {
    return const [];
  }
});
