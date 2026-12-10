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

/// Proverb calendar: two proverbs a day, earlier days playable from the calendar,
/// a streak and monthly trophies (7 / 14 / 25 days).
///
/// Pops with `true` when the player chose to continue the main game.
class DailyPuzzleScreen extends ConsumerStatefulWidget {
  const DailyPuzzleScreen({super.key, required this.content});
  final Content content;

  static const trophyDays = [7, 14, 25];

  /// Stars for a proverb of an earlier day (today's give [Economy.proverbReward]).
  static const archiveReward = 15;

  @override
  ConsumerState<DailyPuzzleScreen> createState() => _DailyPuzzleScreenState();
}

class _DailyPuzzleScreenState extends ConsumerState<DailyPuzzleScreen> {
  late DateTime _today = _dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  late DateTime _selected = _today;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _oldest => _today.subtract(const Duration(days: proverbArchiveDays));

  /// A solved proverb is shown, not replayed: its text and meaning in a card.
  Future<void> _showSolved(int slot) async {
    final d = ref.read(dialectProvider);
    final s = ref.read(stringsProvider);
    final all = await ref.read(proverbsProvider(d).future);
    if (!mounted || all.isEmpty) return;
    final pr = proverbFor(all, _selected, slot);
    await showDialog<void>(
      context: context,
      builder: (_) => Directionality(
        textDirection: d.textDirection,
        child: Dialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 40),
                const SizedBox(height: 10),
                Text(
                  pr.text,
                  textAlign: TextAlign.center,
                  style: AppTheme.title(d, 22, color: AppColors.brown),
                ),
                const SizedBox(height: 12),
                Text(
                  pr.clue,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.brownSoft, fontSize: 15, height: 1.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                GlossyButton(label: s.close, kind: ButtonKind.primary, onTap: () => Navigator.of(context).pop()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(int slot) async {
    final d = ref.read(dialectProvider);
    final s = ref.read(stringsProvider);
    final isToday = _selected == _today;
    final day = dayKey(_selected);
    // solved: show the result; earlier days that were never solved stay closed
    if (ref.read(userProvider).prog(d).proverbsSolved.contains(proverbKey(day, slot))) return _showSolved(slot);
    if (!isToday) return;
    final all = await ref.read(proverbsProvider(d).future);
    if (!mounted || all.isEmpty) return;
    final before = ref.read(userProvider).prog(d).dailyDates.contains(dayKey(_today));
    final cont = await Navigator.of(context).push<bool>(
      FadeScaleRoute(
        child: ProverbScreen(
          proverb: proverbFor(all, _selected, slot),
          day: day,
          slot: slot,
          reward: isToday ? Economy.proverbReward : DailyPuzzleScreen.archiveReward,
          title: isToday ? null : '${s.dailyPuzzle} · ${KurdishText.number(_selected.day, d)}/${KurdishText.number(_selected.month, d)}',
        ),
      ),
    );
    if (!mounted) return;
    // first proverb solved today may complete a monthly trophy
    final pp = ref.read(userProvider).prog(d);
    if (isToday && !before && pp.dailyDates.contains(dayKey(_today))) {
      final count = pp.dailyDates.where((k) => k.startsWith(dayKey(_today).substring(0, 7))).length;
      if (DailyPuzzleScreen.trophyDays.contains(count)) {
        await showRewardReveal(
          context,
          reward: Reward(stars: count * 10, gems: count),
          title: s.monthlyTrophies,
          boxColor: AppColors.gold,
        );
        if (!mounted) return;
      }
    }
    if (cont == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = ref.watch(userProvider).prog(d);
    final now = DateTime.now();
    if (_dateOnly(now) != _today) _today = _dateOnly(now); // past midnight while open
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final solvedThisMonth = p.dailyDates.where((k) => k.startsWith(dayKey(_today).substring(0, 7))).length;
    final unlocked = p.level > Economy.dailyPuzzleUnlock;
    final doneToday = p.dailyDates.contains(dayKey(_today));
    var streak = 0;
    for (var i = doneToday ? 0 : 1; i < 400; i++) {
      if (p.dailyDates.contains(dayKey(_today.subtract(Duration(days: i))))) {
        streak++;
      } else {
        break;
      }
    }
    int solvedOn(DateTime day) => [for (var k = 0; k < proverbsPerDay; k++) proverbKey(dayKey(day), k)].where(p.proverbsSolved.contains).length;
    final lead = (_month.weekday - 1) % 7; // Monday-first grid
    final canBack = _month.isAfter(DateTime(_oldest.year, _oldest.month));
    final canNext = _month.isBefore(DateTime(_today.year, _today.month));
    final isToday = _selected == _today;
    final reward = isToday ? Economy.proverbReward : DailyPuzzleScreen.archiveReward;
    final back = d.isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded;
    final fwd = d.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;

    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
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
                decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(AppRadius.card)),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: AppColors.ruby),
                        const SizedBox(width: 6),
                        Expanded(child: Text(s.daysStreak(streak), style: AppText.cardTitle)),
                        _MonthArrow(icon: back, enabled: canBack, onTap: () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
                        Text('${KurdishText.number(_month.year, d)} / ${KurdishText.number(_month.month, d)}', style: AppText.sectionLabel),
                        _MonthArrow(icon: fwd, enabled: canNext, onTap: () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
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
                          () {
                            final date = DateTime(_month.year, _month.month, day);
                            // today, or an earlier day the player solved (to see it again)
                            final playable = unlocked && (date == _today || (!date.isAfter(_today) && !date.isBefore(_oldest) && solvedOn(date) > 0));
                            return _DayCell(
                              day: day,
                              solved: solvedOn(date),
                              today: date == _today,
                              selected: date == _selected,
                              enabled: playable,
                              onTap: () => setState(() => _selected = date),
                            );
                          }(),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!unlocked)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    s.dailyLocked,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                )
              else ...[
                Center(
                  child: Text(
                    isToday
                        ? s.today
                        : '${KurdishText.number(_selected.day, d)} / ${KurdishText.number(_selected.month, d)} / ${KurdishText.number(_selected.year, d)}',
                    style: AppTheme.title(d, 20),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (var k = 0; k < proverbsPerDay; k++) ...[
                        if (k > 0) const SizedBox(width: 12),
                        Expanded(
                          child: _ProverbTile(
                            label: s.proverbNumber(k + 1),
                            solved: p.proverbsSolved.contains(proverbKey(dayKey(_selected), k)),
                            locked: !isToday && !p.proverbsSolved.contains(proverbKey(dayKey(_selected), k)),
                            reward: reward,
                            onTap: () => _open(k),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    isToday && solvedOn(_today) == proverbsPerDay ? '${s.dailyAllDone} ${s.dailyCome}' : s.archiveHint,
                    textAlign: TextAlign.center,
                    style: AppText.onDarkCaption,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Center(child: Text(s.monthlyTrophies, style: AppTheme.title(d, 18))),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final t in DailyPuzzleScreen.trophyDays)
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
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.icon, required this.enabled, required this.onTap});
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: enabled ? onTap : null,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Icon(icon, size: 28, color: enabled ? AppColors.brown : AppColors.creamDeep),
    ),
  );
}

class _ProverbTile extends ConsumerWidget {
  const _ProverbTile({required this.label, required this.solved, required this.reward, required this.onTap, this.locked = false});
  final String label;
  final bool solved;

  /// An earlier day's proverb that was not solved then: it can't be played later.
  final bool locked;
  final int reward;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    return Opacity(
      opacity: locked ? 0.5 : 1,
      child: Pressable(
        onTap: locked ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: solved ? AppColors.emerald.withValues(alpha: 0.18) : AppColors.cream,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: solved ? AppColors.emerald : AppColors.gold, width: 2.5),
            boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 5))],
          ),
          child: Column(
            children: [
              Icon(
                solved ? Icons.check_circle_rounded : (locked ? Icons.lock_rounded : Icons.format_quote_rounded),
                size: 34,
                color: solved ? AppColors.emerald : AppColors.goldDeep,
              ),
              const SizedBox(height: 4),
              Text(label, style: AppText.cardTitle.copyWith(color: solved ? Colors.white : AppColors.brown)),
              const SizedBox(height: 4),
              if (locked)
                const SizedBox(height: 18)
              else if (!solved)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const StarIcon(size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '+${KurdishText.number(reward, d)}',
                      style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900),
                    ),
                  ],
                )
              else
                const Icon(Icons.visibility_rounded, size: 18, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends ConsumerWidget {
  const _DayCell({required this.day, required this.solved, required this.today, required this.selected, required this.enabled, required this.onTap});
  final int day;

  /// How many of the day's proverbs are solved.
  final int solved;
  final bool today;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final all = solved >= proverbsPerDay;
    final some = solved > 0 && !all;
    return Pressable(
      onTap: enabled ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: all ? AppColors.emerald : (today ? AppColors.gold : Colors.white),
          border: Border.all(color: selected ? AppColors.ruby : (some ? AppColors.emerald : AppColors.creamDeep), width: selected || some ? 3 : 1.5),
        ),
        alignment: Alignment.center,
        child: all
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
            : Text(
                KurdishText.number(day, d),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: enabled ? AppColors.brown : AppColors.brownSoft.withValues(alpha: 0.45)),
              ),
      ),
    );
  }
}
