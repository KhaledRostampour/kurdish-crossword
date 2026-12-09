import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/l10n/dialect.dart';
import 'models.dart';

/// Loads bundled phases and levels for one dialect.
///
/// levels.json is a JSON array written one level per line. With thousands of levels,
/// turning all of them into objects up front costs a lot of memory, so the file is kept
/// as one line of text per level and a level is decoded only when it is needed
/// (a few recently used levels stay cached).
class Content {
  Content(this.dialect, this.phases, this._lines);

  final Dialect dialect;
  final List<Phase> phases;
  final List<String> _lines;
  final Map<int, Level> _cache = {}; // insertion-ordered: oldest first
  static const _cacheSize = 12;

  int get levelCount => _lines.length;

  Level level(int n) {
    final i = (n - 1).clamp(0, _lines.length - 1);
    final hit = _cache.remove(i);
    if (hit != null) return _cache[i] = hit; // move to most-recent
    final line = _lines[i];
    final json = jsonDecode(line.endsWith(',') ? line.substring(0, line.length - 1) : line) as Map<String, dynamic>;
    final lv = Level.fromJson(json, dialect);
    _cache[i] = lv;
    if (_cache.length > _cacheSize) _cache.remove(_cache.keys.first);
    return lv;
  }

  Phase phaseForLevel(int n) {
    final clamped = n.clamp(1, levelCount);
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
    final lo = min(40, levelCount - 1);
    final hi = min(220, levelCount - 1);
    return level(lo + rnd.nextInt(max(1, hi - lo)) + 1);
  }

  static Future<Content> load(Dialect d) async {
    final phasesJson = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/phases.json')) as List;
    final raw = await rootBundle.loadString('assets/data/${d.assetFolder}/levels.json');
    final lines = await compute(splitLevelLines, raw);
    return Content(d, [for (final p in phasesJson) Phase.fromJson(p as Map<String, dynamic>)], lines);
  }
}

/// One entry per level from a levels.json written one level per line. Falls back to a
/// full decode (re-encoding each level on its own line) for a file in another layout.
List<String> splitLevelLines(String raw) {
  final lines = [
    for (final l in const LineSplitter().convert(raw))
      if (l.startsWith('{')) l,
  ];
  if (lines.length > 1 || (lines.length == 1 && !raw.trimLeft().startsWith('[{'))) return lines;
  return [for (final l in jsonDecode(raw) as List) jsonEncode(l)];
}
