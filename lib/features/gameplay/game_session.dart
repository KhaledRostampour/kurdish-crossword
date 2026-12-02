import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/l10n/dialect.dart';
import '../../data/models.dart';
import '../../data/user_data.dart';

enum SubmitKind { tooShort, newWord, already, bonus, bonusAlready, invalid }

class SubmitResult {
  SubmitResult(this.kind, {this.word, this.completedLevel = false, this.birdCaught = false, this.starCells = const []});
  final SubmitKind kind;
  final PlacedWord? word;
  final bool completedLevel;
  final bool birdCaught;
  final List<Cell> starCells;
}

/// Pure game-state for one crossword level (no Flutter widgets).
class GameSession extends ChangeNotifier {
  GameSession({required this.level, required this.dialect, ActiveLevel? saved, bool allowBird = true, int? seed})
    : _rnd = Random(seed ?? DateTime.now().millisecondsSinceEpoch) {
    if (saved != null && saved.n == level.number) {
      found.addAll(saved.solved.where((w) => level.wordFor(w) != null));
      // level packs can change between versions: keep only cells that still exist
      revealed.addAll(saved.revealed.map(Cell.parse).where(level.solution.containsKey));
      bonusFound.addAll(saved.bonus);
      bird = saved.birdCell == null ? null : Cell.parse(saved.birdCell!);
    } else if (allowBird && level.number >= 6 && _rnd.nextDouble() < 0.55) {
      bird = _randomEmptyCell();
    }
    _recomputeFilled();
    claimedStars.addAll(level.starCells.where(filled.contains));
  }

  final Level level;
  final Dialect dialect;
  final Random _rnd;

  final Set<String> found = {};
  final Set<Cell> revealed = {};
  final List<String> bonusFound = [];
  final Set<Cell> filled = {};
  final Set<Cell> claimedStars = {};
  Cell? bird;
  bool birdCaught = false;

  bool get complete => found.length == level.words.length;
  int get remainingWords => level.words.length - found.length;

  void _recomputeFilled() {
    filled
      ..clear()
      ..addAll(revealed);
    for (final w in level.words) {
      if (found.contains(w.word)) filled.addAll(w.cells);
    }
  }

  List<Cell> get emptyCells => [
    for (final c in level.solution.keys)
      if (!filled.contains(c)) c,
  ];

  Cell? _randomEmptyCell({Cell? avoid}) {
    final e = emptyCells.where((c) => c != avoid).toList();
    if (e.isEmpty) return null;
    return e[_rnd.nextInt(e.length)];
  }

  /// Validates a swiped word.
  SubmitResult submit(String word) {
    if (word.runes.length < 2) return SubmitResult(SubmitKind.tooShort);
    if (word.runes.length < 3) return SubmitResult(SubmitKind.invalid);
    final pw = level.wordFor(word);
    if (pw != null) {
      if (found.contains(word)) return SubmitResult(SubmitKind.already, word: pw);
      return _solve(pw);
    }
    if (level.bonus.contains(word)) {
      if (bonusFound.contains(word)) return SubmitResult(SubmitKind.bonusAlready);
      bonusFound.add(word);
      notifyListeners();
      return SubmitResult(SubmitKind.bonus);
    }
    return SubmitResult(SubmitKind.invalid);
  }

  SubmitResult _solve(PlacedWord pw) {
    found.add(pw.word);
    _recomputeFilled();
    var caught = false;
    if (bird != null && pw.cells.contains(bird)) {
      caught = true;
      birdCaught = true;
      bird = null;
    } else if (bird != null && !complete) {
      bird = _randomEmptyCell(avoid: bird);
    }
    final stars = <Cell>[];
    for (final s in level.starCells) {
      if (pw.cells.contains(s) && !claimedStars.contains(s)) {
        claimedStars.add(s);
        stars.add(s);
      }
    }
    notifyListeners();
    return SubmitResult(SubmitKind.newWord, word: pw, completedLevel: complete, birdCaught: caught, starCells: stars);
  }

  /// After revealing cells, any word whose cells are all filled becomes solved.
  List<SubmitResult> _cascade() {
    final out = <SubmitResult>[];
    for (final w in level.words) {
      if (!found.contains(w.word) && w.cells.every(filled.contains)) {
        out.add(_solve(w));
      }
    }
    return out;
  }

  /// Random hint: prefers intersection cells (more generous).
  (Cell?, List<SubmitResult>) revealRandom() {
    final empty = emptyCells;
    if (empty.isEmpty) return (null, const []);
    final counts = <Cell, int>{};
    for (final w in level.words) {
      for (final c in w.cells) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    final inter = empty.where((c) => (counts[c] ?? 0) > 1 && c != bird).toList();
    final pool = inter.isNotEmpty && _rnd.nextDouble() < 0.6 ? inter : empty.where((c) => c != bird).toList();
    final cell = (pool.isEmpty ? empty : pool)[_rnd.nextInt((pool.isEmpty ? empty : pool).length)];
    return (cell, revealCell(cell));
  }

  List<SubmitResult> revealCell(Cell c) {
    if (filled.contains(c) || !level.solution.containsKey(c)) return const [];
    revealed.add(c);
    filled.add(c);
    if (bird == c) bird = _randomEmptyCell(avoid: c);
    final r = _cascade();
    notifyListeners();
    return r;
  }

  /// Rocket: reveals up to [n] random cells.
  (List<Cell>, List<SubmitResult>) revealMany(int n) {
    final cells = <Cell>[];
    final results = <SubmitResult>[];
    for (var i = 0; i < n; i++) {
      final (c, r) = revealRandom();
      if (c == null) break;
      cells.add(c);
      results.addAll(r);
    }
    return (cells, results);
  }

  ActiveLevel snapshot() =>
      ActiveLevel(n: level.number, solved: {...found}, revealed: {for (final c in revealed) c.key}, bonus: [...bonusFound], birdCell: bird?.key);
}
