import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../proverbs/proverb.dart';
import '../proverbs/proverb_screen.dart';
import '../rewards/reward_reveal.dart';

/// Monthly calendar of daily puzzles with streak trophies (7 / 14 / 25 days).
class DailyPuzzleScreen extends ConsumerWidget {
  const DailyPuzzleScreen({super.key, required this.content});
  final Content content;

  static const trophyDays = [7, 14, 25];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = ref.watch(userProvider).prog(d);
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final solvedThisMonth = p.dailyDates.where((k) => k.startsWith(dayKey(now).substring(0, 7))).length;
    final unlocked = p.level > Economy.dailyPuzzleUnlock;
    final doneToday = p.dailyDates.contains(dayKey(now));
    var streak = 0;
    for (var i = doneToday ? 0 : 1; i < 400; i++) {
      if (p.dailyDates.contains(dayKey(now.subtract(Duration(days: i))))) {
        streak++;
      } else {
        break;
      }
    }
    final lead = (first.weekday - 1) % 7; // Monday-first grid
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(
                  children: [
                    RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                    Expanded(
                      child: Center(child: Text(s.dailyPuzzle, style: AppTheme.title(d, 24))),
                    ),
                    const SizedBox(width: 52),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: AppColors.ruby),
                        const SizedBox(width: 6),
                        Text(
                          s.daysStreak(streak),
                          style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 18),
                        ),
                        const Spacer(),
                        Text(
                          '${KurdishText.number(now.year, d)} / ${KurdishText.number(now.month, d)}',
                          style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Directionality(
                      textDirection: d.textDirection,
                      child: GridView.count(
                        crossAxisCount: 7,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        children: [
                          for (final w in s.weekdaysShort)
                            Center(
                              child: Text(
                                w,
                                style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w900, fontSize: 12),
                              ),
                            ),
                          for (var i = 0; i < lead; i++) const SizedBox(),
                          for (var day = 1; day <= daysInMonth; day++)
                            _DayCell(day: day, now: now, solved: p.dailyDates.contains(dayKey(DateTime(now.year, now.month, day)))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(s.monthlyTrophies, style: AppTheme.title(d, 18)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final t in trophyDays)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          Opacity(
                            opacity: solvedThisMonth >= t ? 1 : 0.4,
                            child: Icon(Icons.emoji_events_rounded, size: 46, color: solvedThisMonth >= t ? AppColors.gold : Colors.white),
                          ),
                          Text(s.daysStreak(t), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                ],
              ),
              const Spacer(),
              if (!unlocked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    s.dailyLocked,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                )
              else if (doneToday)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(s.dailySolved, style: AppTheme.title(d, 20)),
                      Text(s.dailyCome, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 12),
                      GlossyButton(
                        label: s.seeProverb,
                        width: 240,
                        height: 50,
                        fontSize: 18,
                        color: AppColors.sky,
                        deep: AppColors.skyDeep,
                        onTap: () => _openProverb(context, ref),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: GlossyButton(
                    label: s.play,
                    width: 240,
                    pulse: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const StarIcon(size: 22),
                        Text(' ${KurdishText.number(Economy.proverbReward, d)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                      ],
                    ),
                    onTap: () async {
                      await _openProverb(context, ref);
                      final pp = ref.read(userProvider).prog(d);
                      final month = dayKey(DateTime.now()).substring(0, 7);
                      final count = pp.dailyDates.where((k) => k.startsWith(month)).length;
                      if (trophyDays.contains(count) && pp.dailyDates.contains(dayKey(DateTime.now())) && context.mounted) {
                        await showRewardReveal(
                          context,
                          reward: Reward(stars: count * 10, gems: count),
                          title: s.monthlyTrophies,
                          boxColor: AppColors.gold,
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openProverb(BuildContext context, WidgetRef ref) async {
  final d = ref.read(dialectProvider);
  final all = await ref.read(proverbsProvider(d).future);
  if (!context.mounted || all.isEmpty) return;
  await Navigator.of(context).push(FadeScaleRoute(child: ProverbScreen(proverb: proverbOfDay(all, DateTime.now()))));
}

class _DayCell extends ConsumerWidget {
  const _DayCell({required this.day, required this.now, required this.solved});
  final int day;
  final DateTime now;
  final bool solved;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final today = day == now.day;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: solved ? AppColors.emerald : (today ? AppColors.gold : Colors.white),
        border: Border.all(color: AppColors.creamDeep, width: 1.5),
      ),
      alignment: Alignment.center,
      child: solved
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
          : Text(
              KurdishText.number(day, d),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: day > now.day ? AppColors.brownSoft.withValues(alpha: 0.5) : AppColors.brown),
            ),
    );
  }
}
