import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';

class Reward {
  const Reward({this.stars = 0, this.gems = 0, this.hints = 0, this.hammers = 0, this.rockets = 0});
  final int stars;
  final int gems;
  final int hints;
  final int hammers;
  final int rockets;

  bool get isEmpty => stars == 0 && gems == 0 && hints == 0 && hammers == 0 && rockets == 0;

  Reward operator *(int k) => Reward(stars: stars * k, gems: gems * k, hints: hints * k, hammers: hammers * k, rockets: rockets * k);

  static Reward random(math.Random r, {int tier = 1}) => Reward(
    stars: (20 + r.nextInt(25)) * tier,
    gems: r.nextDouble() < 0.6 ? (2 + r.nextInt(4)) * tier : 0,
    hints: r.nextDouble() < 0.35 ? 1 : 0,
    hammers: r.nextDouble() < 0.2 ? 1 : 0,
  );
}

void applyReward(WidgetRef ref, Reward r) {
  ref.read(userProvider.notifier).update((u) {
    u.stars += r.stars;
    u.gems += r.gems;
    u.hints += r.hints;
    u.hammers += r.hammers;
    u.rockets += r.rockets;
  });
}

/// Row of reward chips.
class RewardChips extends ConsumerWidget {
  const RewardChips({super.key, required this.reward, this.dark = false});
  final Reward reward;
  final bool dark;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    Widget chip(Widget icon, int v) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: dark ? const Color(0x33000000) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? Colors.white24 : AppColors.creamDeep, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 30, height: 30, child: Center(child: icon)),
          const SizedBox(width: 6),
          Text(
            '×${KurdishText.number(v, d)}',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: dark ? Colors.white : AppColors.brown),
          ),
        ],
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        if (reward.stars > 0) chip(const StarIcon(size: 28), reward.stars),
        if (reward.gems > 0) chip(const GemIcon(size: 28), reward.gems),
        if (reward.hints > 0) chip(const Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 28), reward.hints),
        if (reward.hammers > 0) chip(const Icon(Icons.hardware_rounded, color: AppColors.goldDeep, size: 26), reward.hammers),
        if (reward.rockets > 0) chip(const Icon(Icons.rocket_launch_rounded, color: AppColors.ruby, size: 26), reward.rockets),
      ],
    );
  }
}

/// Full-screen "tap to claim" gift reveal. Applies the reward when collected.
Future<void> showRewardReveal(BuildContext context, {required Reward reward, String? title, Color boxColor = AppColors.ruby}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'reward',
    barrierColor: const Color(0xD9000000),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, _, __) => _RewardReveal(reward: reward, title: title, boxColor: boxColor),
    transitionBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
  );
}

class _RewardReveal extends ConsumerStatefulWidget {
  const _RewardReveal({required this.reward, this.title, required this.boxColor});
  final Reward reward;
  final String? title;
  final Color boxColor;
  @override
  ConsumerState<_RewardReveal> createState() => _RewardRevealState();
}

class _RewardRevealState extends ConsumerState<_RewardReveal> with TickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat(reverse: true);
  late final AnimationController _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _opened = false;

  @override
  void dispose() {
    _bob.dispose();
    _open.dispose();
    super.dispose();
  }

  void _tap() {
    if (_opened) return;
    setState(() => _opened = true);
    ref.read(audioProvider)
      ..play(Sfx.chestOpen)
      ..haptic(HapticKind.medium);
    _open.forward();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // rays
            AnimatedBuilder(
              animation: Listenable.merge([_bob, _open]),
              builder: (_, __) => Transform.rotate(
                angle: _bob.value * 0.2 + _open.value * 1.5,
                child: Opacity(
                  opacity: 0.35 + 0.4 * _open.value,
                  child: SunMark(size: 360 + 60 * _open.value, color: const Color(0x55FFC93C)),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(widget.title!, style: AppTheme.title(ref.watch(dialectProvider), 30)),
                  ),
                AnimatedBuilder(
                  animation: Listenable.merge([_bob, _open]),
                  builder: (_, __) {
                    final o = Curves.easeOutBack.transform(_open.value);
                    return Transform.translate(
                      offset: Offset(0, _opened ? 30 * o : -10 * _bob.value),
                      child: Transform.scale(
                        scale: _opened ? 1 - 0.25 * o : 1 + 0.04 * _bob.value,
                        child: GiftBox(size: 190, color: widget.boxColor, lidOpen: o),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _opened
                      ? Column(
                          key: const ValueKey('open'),
                          children: [
                            FadeTransition(
                              opacity: _open,
                              child: ScaleTransition(
                                scale: CurvedAnimation(parent: _open, curve: Curves.elasticOut),
                                child: RewardChips(reward: widget.reward, dark: true),
                              ),
                            ),
                            const SizedBox(height: 22),
                            GlossyButton(
                              label: s.collect,
                              width: 220,
                              onTap: () {
                                applyReward(ref, widget.reward);
                                ref.read(audioProvider).play(Sfx.coin);
                                Navigator.of(context).pop();
                              },
                              kind: ButtonKind.primary,
                              size: ButtonSize.large,
                            ),
                          ],
                        )
                      : Padding(
                          key: const ValueKey('tap'),
                          padding: const EdgeInsets.only(top: 40),
                          child: Text(s.tapToClaim, style: AppTheme.title(ref.watch(dialectProvider), 22)),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
