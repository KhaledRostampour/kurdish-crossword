import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/dialect.dart';
import '../core/notify/reminder_service.dart';
import '../features/gameplay/level_flow.dart';
import '../features/learn/learn.dart';
import '../features/proverbs/proverb.dart';
import 'providers.dart';

/// What the reminders can talk about right now: the current place and how many levels are
/// left in it, the next unfinished lesson, the next gift box, and today's proverbs.
ReminderContext reminderContext(WidgetRef r, Dialect d) {
  final u = r.read(userProvider);
  final p = u.prog(d);
  final content = r.read(contentProvider(d)).value;
  String? place;
  int? left;
  if (content != null && p.level <= content.levelCount) {
    final phase = content.phaseForLevel(p.level);
    place = phase.title;
    left = phase.levelEnd - p.level + 1;
  }
  final lessons = r.read(lessonsProvider(d)).value;
  String? lesson;
  if (lessons != null) {
    for (final l in lessons) {
      if (!p.learnDone.contains(l.id)) {
        lesson = l.title;
        break;
      }
    }
  }
  final now = DateTime.now().millisecondsSinceEpoch;
  final boxes = [...u.mysteryReadyAt.where((t) => t > now)]..sort();
  final today = dayKey(DateTime.now());
  return ReminderContext(
    placeName: place,
    levelsLeft: left,
    nextLesson: lesson,
    nextGiftAt: boxes.isEmpty ? null : DateTime.fromMillisecondsSinceEpoch(boxes.first),
    proverbsDoneToday: [for (var k = 0; k < proverbsPerDay; k++) proverbKey(today, k)].every(p.proverbsSolved.contains),
  );
}
