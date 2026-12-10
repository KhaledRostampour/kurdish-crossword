import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../data/content_repository.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import 'game_session.dart';

/// Economy constants (spec Part 1 §3.3).
class Economy {
  static const startStars = 100;
  // Boosters get pricier as puzzles get harder (every 120 levels), so later
  // levels ask for more stars and more care with helps.
  // Prices climb one step every 200 levels, for the first 2,000 levels (hint 25 -> 75 stars).
  static int _step(int level) => ((level - 1) ~/ 200).clamp(0, 10);
  static int hintCost(int level) => 25 + 5 * _step(level);
  static int hammerCost(int level) => 40 + 8 * _step(level);
  static int rocketCost(int level) => 90 + 15 * _step(level);
  static const rocketUnlockLevel = 10;
  static const bonusJarTarget = 10;
  static const bonusJarReward = 20;
  static const starCellReward = 5;
  static const phaseChestStars = 50;
  static const chestEvery = 8;
  static const dailyReward = 25;
  static const proverbReward = 40;
  static const lessonReward = 25;
  static const challengeReward = 10;
  static const challengeMilestone = 50;
  static const mysteryBoxHours = 3;
  static const mysteryOpenGemCost = 4;
  static const dailyPuzzleUnlock = 5;
  static int levelReward(int level) => level <= 50 ? 10 : (level <= 150 ? 12 : 15);
}

class LevelOutcome {
  LevelOutcome({
    required this.level,
    required this.stars,
    required this.phase,
    required this.phaseDone,
    required this.chestProgress,
    required this.chestReady,
    required this.nextLevel,
    required this.allDone,
  });
  final int level;
  final int stars;
  final Phase phase;
  final bool phaseDone;
  final int chestProgress;
  final bool chestReady;
  final int nextLevel;
  final bool allDone;
}

String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Commits a completed journey level to the player's save and returns what to celebrate.
LevelOutcome commitLevel(WidgetRef ref, Content content, GameSession s) {
  final d = content.dialect;
  final n = s.level.number;
  final phase = content.phaseForLevel(n);
  final stars = Economy.levelReward(n);
  final today = dayKey(DateTime.now());
  ref.read(userProvider.notifier).update((u) {
    final p = u.prog(d);
    p.level = n + 1;
    p.active = null;
    p.wordsFound += s.level.words.length;
    u.stars += stars;
    u.totalLevels += 1;
    u.levelsSinceAd += 1;
    u.levelsSinceSponsor += 1;
    u.levelsSinceSkill += 1;
    if (u.eventDate != today) {
      u.eventDate = today;
      u.eventLevels = 0;
      u.eventClaimed = 0;
    }
    u.eventLevels += 1;
    if (s.birdCaught) {
      p.birds += 1;
      u.mysteryReadyAt.add(DateTime.now().add(const Duration(hours: Economy.mysteryBoxHours)).millisecondsSinceEpoch);
    }
  });
  final chestProgress = n % Economy.chestEvery == 0 ? Economy.chestEvery : n % Economy.chestEvery;
  return LevelOutcome(
    level: n,
    stars: stars,
    phase: phase,
    phaseDone: n == phase.levelEnd,
    chestProgress: chestProgress,
    chestReady: n % Economy.chestEvery == 0,
    nextLevel: n + 1,
    allDone: n >= content.levelCount,
  );
}

void autosave(WidgetRef ref, Dialect d, GameSession s, {bool daily = false}) {
  ref.read(userProvider.notifier).update((u) {
    final p = u.prog(d);
    if (daily) {
      p.daily = s.snapshot();
    } else {
      p.active = s.snapshot();
    }
  });
}
