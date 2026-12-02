import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../core/l10n/dialect.dart';
import 'models.dart';

/// Loads bundled phases and levels for one dialect.
class Content {
  Content(this.dialect, this.phases, this.levels);

  final Dialect dialect;
  final List<Phase> phases;
  final List<Level> levels;

  int get levelCount => levels.length;

  Level level(int n) => levels[(n - 1).clamp(0, levels.length - 1)];

  Phase phaseForLevel(int n) {
    final clamped = n.clamp(1, levels.length);
    for (final p in phases) {
      if (clamped >= p.levelStart && clamped <= p.levelEnd) return p;
    }
    return phases.last;
  }

  Phase phaseById(String id) => phases.firstWhere((p) => p.id == id, orElse: () => phases.first);

  /// Worlds in order, each with its phases.
  List<List<Phase>> get worlds {
    final out = <List<Phase>>[];
    for (final p in phases) {
      if (out.isEmpty || out.last.first.worldId != p.worldId) {
        out.add([p]);
      } else {
        out.last.add(p);
      }
    }
    return out;
  }

  /// Deterministic daily puzzle: picks a mid-difficulty level by date.
  Level dailyLevel(DateTime day) {
    final seed = day.year * 10000 + day.month * 100 + day.day;
    final rnd = Random(seed);
    final lo = min(40, levels.length - 1);
    final hi = min(220, levels.length - 1);
    return levels[lo + rnd.nextInt(max(1, hi - lo))];
  }

  static Future<Content> load(Dialect d) async {
    final phasesJson = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/phases.json')) as List;
    final levelsJson = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/levels.json')) as List;
    return Content(
      d,
      [for (final p in phasesJson) Phase.fromJson(p as Map<String, dynamic>)],
      [for (final l in levelsJson) Level.fromJson(l as Map<String, dynamic>, d)],
    );
  }
}
