import 'package:flutter/painting.dart';

import '../core/l10n/dialect.dart';
import '../core/l10n/kurdish_text.dart';

/// A cultural phase (landmark, poet, book, tradition) that groups levels.
class Phase {
  Phase({
    required this.id,
    required this.order,
    required this.worldId,
    required this.worldTitle,
    required this.regionTag,
    required this.category,
    required this.title,
    required this.shortTeaser,
    required this.fullStory,
    required this.accent,
    required this.levelStart,
    required this.levelEnd,
    String? image,
  }) : image = image ?? id;

  factory Phase.fromJson(Map<String, dynamic> j) => Phase(
    id: j['id'] as String,
    order: j['order'] as int,
    worldId: j['worldId'] as String,
    worldTitle: j['worldTitle'] as String,
    regionTag: j['regionTag'] as String,
    category: j['category'] as String,
    title: j['title'] as String,
    shortTeaser: j['shortTeaser'] as String,
    fullStory: j['fullStory'] as String,
    accent: _hex(j['accent'] as String),
    levelStart: j['levelStart'] as int,
    levelEnd: j['levelEnd'] as int,
    image: j['image'] as String?,
  );

  final String id;
  final int order;
  final String worldId;
  final String worldTitle;
  final String regionTag;
  final String category;
  final String title;
  final String shortTeaser;
  final String fullStory;
  final Color accent;
  final int levelStart;
  final int levelEnd;

  /// Picture file name (WebP) under assets/images/phases/ and its postcard crop under thumbs/.
  final String image;

  int get levelCount => levelEnd - levelStart + 1;
  String get imageAsset => 'assets/images/phases/$image.webp';
  String get thumbAsset => 'assets/images/phases/thumbs/$image.webp';

  static Color _hex(String h) => Color(int.parse('FF${h.replaceAll('#', '')}', radix: 16));
}

/// A cell coordinate on the crossword grid (row 0 = top, col 0 = physical left).
class Cell {
  const Cell(this.r, this.c);
  final int r;
  final int c;

  String get key => '${r}_$c';
  static Cell parse(String k) {
    final p = k.split('_');
    return Cell(int.parse(p[0]), int.parse(p[1]));
  }

  @override
  bool operator ==(Object other) => other is Cell && other.r == r && other.c == c;
  @override
  int get hashCode => r * 1000 + c;
  @override
  String toString() => '($r,$c)';
}

class PlacedWord {
  PlacedWord({required this.word, required this.horizontal, required this.row, required this.col, required Dialect dialect})
    : glyphs = KurdishText.glyphs(word) {
    cells = [for (var i = 0; i < glyphs.length; i++) horizontal ? Cell(row, col + (dialect.isRtl ? -i : i)) : Cell(row + i, col)];
  }

  final String word;
  final bool horizontal;
  final int row;
  final int col;
  final List<String> glyphs;
  late final List<Cell> cells;
}

class Level {
  Level({
    required this.number,
    required this.phaseId,
    required this.letters,
    required this.rows,
    required this.cols,
    required this.words,
    required this.bonus,
    required this.starCells,
  }) {
    for (final w in words) {
      for (var i = 0; i < w.cells.length; i++) {
        solution[w.cells[i]] = w.glyphs[i];
      }
    }
  }

  factory Level.fromJson(Map<String, dynamic> j, Dialect d) => Level(
    number: j['n'] as int,
    phaseId: j['phase'] as String,
    letters: (j['letters'] as List).cast<String>(),
    rows: j['rows'] as int,
    cols: j['cols'] as int,
    words: [
      for (final w in (j['words'] as List).cast<Map<String, dynamic>>())
        PlacedWord(word: w['w'] as String, horizontal: w['d'] == 'H', row: w['r'] as int, col: w['c'] as int, dialect: d),
    ],
    bonus: (j['bonus'] as List).cast<String>().toSet(),
    starCells: [for (final s in ((j['stars'] as List?) ?? const []).cast<Map<String, dynamic>>()) Cell(s['r'] as int, s['c'] as int)],
  );

  final int number;
  final String phaseId;
  final List<String> letters;
  final int rows;
  final int cols;
  final List<PlacedWord> words;
  final Set<String> bonus;
  final List<Cell> starCells;
  final Map<Cell, String> solution = {};

  PlacedWord? wordFor(String w) {
    for (final p in words) {
      if (p.word == w) return p;
    }
    return null;
  }
}
