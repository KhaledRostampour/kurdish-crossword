import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/core/l10n/kurdish_text.dart';
import 'package:peyvistan/data/models.dart';
import 'package:peyvistan/features/gameplay/game_session.dart';

List<Level> load(Dialect d) {
  final raw = jsonDecode(File('assets/data/${d.name}/levels.json').readAsStringSync());
  final list = (raw is Map ? raw['levels'] : raw) as List;
  return [for (final j in list.cast<Map<String, dynamic>>()) Level.fromJson(j, d)];
}

Map<String, int> counts(Iterable<String> gs) {
  final m = <String, int>{};
  for (final g in gs) {
    m[g] = (m[g] ?? 0) + 1;
  }
  return m;
}

void main() {
  for (final d in Dialect.values) {
    group('${d.name} levels', () {
      final levels = load(d);
      test('thousands of levels numbered in order', () {
        expect(levels.length, d == Dialect.sorani ? 3000 : 7000);
        for (var i = 0; i < levels.length; i++) {
          expect(levels[i].number, i + 1);
        }
      });
      test('no blocked word (names, crude words) appears in a puzzle or as a bonus word', () {
        final block = File('tools/crossword_generator/wordlists/${d.name}_block.txt')
            .readAsLinesSync()
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty && !l.startsWith('#'))
            .toSet();
        final raw = jsonDecode(File('assets/data/${d.name}/levels.json').readAsStringSync()) as List;
        for (final l in raw.cast<Map<String, dynamic>>()) {
          final words = [for (final w in (l['words'] as List)) (w as Map)['w'] as String, ...(l['bonus'] as List).cast<String>()];
          for (final w in words) {
            expect(block.contains(w), isFalse, reason: 'level ${l['n']}: $w');
          }
        }
      });
      test('phases cover every level exactly once, in order', () {
        final raw = jsonDecode(File('assets/data/${d.name}/phases.json').readAsStringSync()) as List;
        var next = 1;
        for (final p in raw.cast<Map<String, dynamic>>()) {
          expect(p['levelStart'], next, reason: '${p['id']}');
          expect((p['levelEnd'] as int) >= (p['levelStart'] as int), isTrue);
          next = (p['levelEnd'] as int) + 1;
        }
        expect(next - 1, levels.length);
      });
      test('most grid words are new: many distinct words across the game', () {
        final distinct = <String>{
          for (final l in levels)
            for (final w in l.words) w.word,
        };
        // Sorani grids use only dictionary-verified words (tools/crossword_generator/verify.py)
        expect(distinct.length, greaterThan(d == Dialect.sorani ? 4500 : 14000));
      });
      test('difficulty rises: bigger wheels and more words later on', () {
        double avg(Iterable<num> xs) => xs.fold<num>(0, (a, b) => a + b) / xs.length;
        final early = levels.take(100), late = levels.skip(levels.length - 100);
        expect(avg(late.map((l) => l.letters.length)), greaterThan(avg(early.map((l) => l.letters.length)) + 1.5));
        expect(avg(late.map((l) => l.words.length)), greaterThan(avg(early.map((l) => l.words.length)) + 2));
      });
      test('no grid word repeats within 100 levels', () {
        final last = <String, int>{};
        for (final l in levels) {
          for (final w in l.words) {
            final prev = last[w.word];
            expect(prev == null || l.number - prev >= 100, isTrue, reason: '${w.word} at ${l.number} and $prev');
            last[w.word] = l.number;
          }
        }
      });
      test('every grid is consistent, in bounds and spellable from the wheel', () {
        for (final l in levels) {
          expect(l.words.length, greaterThanOrEqualTo(3), reason: 'level ${l.number}');
          final seen = <Cell, String>{};
          final wheel = counts(l.letters);
          for (final w in l.words) {
            expect(KurdishText.normalize(w.word, d), w.word, reason: 'normalized ${w.word}');
            for (var i = 0; i < w.cells.length; i++) {
              final c = w.cells[i];
              expect(c.r >= 0 && c.r < l.rows && c.c >= 0 && c.c < l.cols, isTrue, reason: 'L${l.number} ${w.word} out of bounds');
              final prev = seen[c];
              expect(prev == null || prev == w.glyphs[i], isTrue, reason: 'L${l.number} conflict at ${c.r},${c.c}');
              seen[c] = w.glyphs[i];
            }
            counts(w.glyphs).forEach((g, n) {
              expect((wheel[g] ?? 0) >= n, isTrue, reason: 'L${l.number} ${w.word} needs $n×$g');
            });
          }
          for (final b in l.bonus) {
            counts(KurdishText.glyphs(b)).forEach((g, n) {
              expect((wheel[g] ?? 0) >= n, isTrue, reason: 'L${l.number} bonus $b');
            });
          }
        }
      });
    });
  }

  test('Sorani horizontal words run right-to-left on the grid', () {
    final w = PlacedWord(word: 'نان', horizontal: true, row: 0, col: 4, dialect: Dialect.sorani);
    expect(w.cells.map((c) => c.c).toList(), [4, 3, 2]);
    final k = PlacedWord(word: 'NAN', horizontal: true, row: 0, col: 2, dialect: Dialect.kurmanji);
    expect(k.cells.map((c) => c.c).toList(), [2, 3, 4]);
  });

  test('GameSession: submit, already, bonus, invalid and completion', () {
    final l = load(Dialect.kurmanji)[9];
    final s = GameSession(level: l, dialect: Dialect.kurmanji, allowBird: false, seed: 1);
    final first = l.words.first.word;
    expect(s.submit(first).kind, SubmitKind.newWord);
    expect(s.submit(first).kind, SubmitKind.already);
    expect(s.submit('QQQ').kind, SubmitKind.invalid);
    if (l.bonus.isNotEmpty) {
      expect(s.submit(l.bonus.first).kind, SubmitKind.bonus);
      expect(s.submit(l.bonus.first).kind, SubmitKind.bonusAlready);
    }
    SubmitResult? last;
    for (final w in l.words.skip(1)) {
      last = s.submit(w.word);
    }
    expect(last!.completedLevel, isTrue);
    expect(s.complete, isTrue);
  });

  test('GameSession: revealing every cell cascades into a solved level', () {
    final l = load(Dialect.sorani)[20];
    final s = GameSession(level: l, dialect: Dialect.sorani, allowBird: false, seed: 2);
    var guard = 0;
    while (!s.complete && guard++ < 200) {
      s.revealRandom();
    }
    expect(s.complete, isTrue);
    expect(s.emptyCells, isEmpty);
  });
}
