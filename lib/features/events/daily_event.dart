import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/user_data.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../rewards/reward_reveal.dart';

/// Daily quest: complete N levels today → rewards. Steps escalate.
const eventSteps = [1, 3, 6, 10];
const eventRewards = [
  Reward(stars: 20, gems: 2),
  Reward(stars: 40, hints: 1),
  Reward(stars: 60, gems: 5, hammers: 1),
  Reward(stars: 100, gems: 10, rockets: 1),
];

int _levelsToday(UserData u) => u.eventDate == dayKey(DateTime.now()) ? u.eventLevels : 0;
int _claimedToday(UserData u) => u.eventDate == dayKey(DateTime.now()) ? u.eventClaimed : 0;

bool eventClaimable(UserData u) {
  final c = _claimedToday(u);
  return c < eventSteps.length && _levelsToday(u) >= eventSteps[c];
}

Future<void> showDailyEvent(BuildContext context) => showGamePopup(context, (_) => const _DailyEvent());

class _DailyEvent extends ConsumerStatefulWidget {
  const _DailyEvent();
  @override
  ConsumerState<_DailyEvent> createState() => _DailyEventState();
}

class _DailyEventState extends ConsumerState<_DailyEvent> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final u = ref.watch(userProvider);
    final now = DateTime.now();
    final left = DateTime(now.year, now.month, now.day + 1).difference(now);
    final claimed = _claimedToday(u);
    final done = claimed >= eventSteps.length;
    final goal = done ? eventSteps.last : eventSteps[claimed];
    final have = _levelsToday(u);
    final canClaim = eventClaimable(u);
    final timer =
        '${left.inHours.toString().padLeft(2, '0')}:${(left.inMinutes % 60).toString().padLeft(2, '0')}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';

    return Directionality(
      textDirection: d.textDirection,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 340,
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2E7D5B), Color(0xFF173F2E)]),
              border: Border.all(color: AppColors.gold, width: 2),
              boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 30)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule_rounded, size: 15),
                            const SizedBox(width: 4),
                            Text(timer, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      RoundButton(icon: Icons.close_rounded, size: 34, onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
                Text(s.eventName(now.weekday), style: AppTheme.title(d, 26)),
                const SizedBox(height: 8),
                // illustration: tenbûr-ish sun + gift composition
                SizedBox(
                  height: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const SunMark(size: 150, color: Color(0x44FFC93C)),
                      const Positioned(left: 70, child: GiftBox(size: 90, color: AppColors.ruby)),
                      Positioned(right: 70, child: Transform.rotate(angle: 0.2, child: const BirdIcon(size: 70))),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: FancyProgress(
                    value: have.clamp(0, goal),
                    max: goal,
                    width: 240,
                    color: AppColors.gold,
                    trailing: GiftBox(size: 44, color: canClaim ? AppColors.gold : AppColors.purple),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    done ? s.eventDone : '${s.eventGoal(goal)} • ${s.eventDesc}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.4),
                  ),
                ),
                if (!done)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: RewardChips(reward: eventRewards[claimed], dark: true),
                  ),
                const SizedBox(height: 14),
                GlossyButton(
                  label: canClaim ? s.claim : s.letsGo,
                  width: 220,
                  height: 52,
                  color: canClaim ? AppColors.gold : AppColors.emerald,
                  deep: canClaim ? AppColors.goldDeep : AppColors.emeraldDeep,
                  onTap: () async {
                    if (canClaim) {
                      ref.read(userProvider.notifier).update((u) => u.eventClaimed += 1);
                      await showRewardReveal(context, reward: eventRewards[claimed], title: s.eventName(now.weekday));
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  '${KurdishText.number(claimed, d)}/${KurdishText.number(eventSteps.length, d)}',
                  style: const TextStyle(color: Colors.white60, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
