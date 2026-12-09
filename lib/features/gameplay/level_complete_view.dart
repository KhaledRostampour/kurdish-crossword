import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../state/providers.dart';
import '../home/rate_popup.dart';
import '../rewards/reward_reveal.dart';
import 'level_flow.dart';

/// Celebration overlay after a level: praise, rewards, chest + phase progress.
class LevelCompleteView extends ConsumerStatefulWidget {
  const LevelCompleteView({super.key, required this.outcome, required this.content, required this.onNext, required this.onHome, this.onShare});
  final LevelOutcome outcome;
  final Content content;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final VoidCallback? onShare;

  @override
  ConsumerState<LevelCompleteView> createState() => _LevelCompleteViewState();
}

class _LevelCompleteViewState extends ConsumerState<LevelCompleteView> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final String _praise;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(stringsProvider).praise;
    _praise = p[math.Random().nextInt(p.length)];
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterShow());
  }

  Future<void> _afterShow() async {
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    final o = widget.outcome;
    if (o.chestReady) {
      ref.read(userProvider.notifier).update((u) => u.prog(widget.content.dialect).chestsOpened += 1);
      await showRewardReveal(context, reward: Reward.random(math.Random(), tier: 1), title: ref.read(stringsProvider).chestTitle, boxColor: AppColors.purple);
    }
    if (!mounted) return;
    final u = ref.read(userProvider);
    if (o.level == 12 && !u.rated) {
      await showRatePopup(context, ref);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = widget.content.dialect;
    final o = widget.outcome;
    final phase = o.phase;
    final phaseProgress = o.level - phase.levelStart + 1;
    Widget stage(double start, Widget child) {
      final a = CurvedAnimation(
        parent: _in,
        curve: Interval(start, math.min(1, start + 0.45), curve: Curves.easeOutBack),
      );
      return AnimatedBuilder(
        animation: a,
        builder: (_, c) => Opacity(
          opacity: a.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 30 * (1 - a.value)), child: c),
        ),
        child: child,
      );
    }

    return Material(
      color: const Color(0xE6060B14),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(child: _Confetti(controller: _confetti)),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 30),
                stage(0.0, Text(_praise, style: AppTheme.title(d, 44, color: const Color(0xFFFFE08A)))),
                const SizedBox(height: 6),
                stage(0.05, Text(s.levelComplete, style: AppTheme.title(d, 20))),
                const SizedBox(height: 24),
                stage(
                  0.12,
                  Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(KurdishText.number(o.level, d), style: AppTheme.title(d, 44)),
                        Text(
                          s.level,
                          style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                stage(
                  0.2,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const StarIcon(size: 34),
                      const SizedBox(width: 8),
                      Text('+${KurdishText.number(o.stars, d)}', style: AppTheme.title(d, 30, color: const Color(0xFFFFE08A))),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                stage(
                  0.3,
                  FancyProgress(
                    value: o.chestProgress,
                    max: Economy.chestEvery,
                    color: AppColors.emerald,
                    trailing: GiftBox(size: 46, color: o.chestReady ? AppColors.gold : AppColors.purple),
                  ),
                ),
                const SizedBox(height: 6),
                stage(0.36, Text(phase.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
                stage(
                  0.4,
                  FancyProgress(
                    value: phaseProgress,
                    max: phase.levelCount,
                    color: phase.accent,
                    trailing: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: 30,
                        height: 42,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                          color: phase.accent,
                        ),
                        child: Image.asset(phase.thumbAsset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                stage(
                  0.5,
                  GlossyButton(
                    label: o.allDone ? s.home : s.levelN(o.nextLevel),
                    width: 260,
                    pulse: true,
                    onTap: _busy
                        ? null
                        : () {
                            setState(() => _busy = true);
                            o.allDone ? widget.onHome() : widget.onNext();
                          },
                    kind: ButtonKind.primary,
                    size: ButtonSize.large,
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      RoundButton(icon: Icons.home_rounded, size: 44, onTap: widget.onHome),
                      const Spacer(),
                      if (widget.onShare != null) RoundButton(icon: Icons.ios_share_rounded, size: 44, onTap: widget.onShare),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown after finishing the daily puzzle.
class DailyCompleteView extends ConsumerWidget {
  const DailyCompleteView({super.key, required this.onHome});
  final VoidCallback onHome;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    return Material(
      color: const Color(0xE6060B14),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_month_rounded, size: 80, color: AppColors.gold),
            const SizedBox(height: 12),
            Text(s.dailySolved, textAlign: TextAlign.center, style: AppTheme.title(d, 28)),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StarIcon(size: 30),
                const SizedBox(width: 6),
                Text('+${KurdishText.number(Economy.dailyReward, d)}', style: AppTheme.title(d, 26, color: const Color(0xFFFFE08A))),
              ],
            ),
            const SizedBox(height: 8),
            Text(s.dailyCome, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 28),
            GlossyButton(
              label: s.home,
              width: 220,
              onTap: () {
                ref.read(audioProvider).play(Sfx.tap);
                onHome();
              },
              kind: ButtonKind.primary,
              size: ButtonSize.large,
            ),
          ],
        ),
      ),
    );
  }
}

class _Confetti extends StatelessWidget {
  const _Confetti({required this.controller});
  final AnimationController controller;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (_, __) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(controller.value)),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;
  static final _rnd = math.Random(7);
  static final _parts = List.generate(90, (_) => [_rnd.nextDouble(), _rnd.nextDouble(), _rnd.nextDouble(), _rnd.nextDouble(), _rnd.nextDouble()]);
  static const _colors = [Color(0xFFE0483E), Color(0xFFF5B83D), Color(0xFF22B573), Color(0xFFFFFFFF), Color(0xFF3BA8E0)];

  @override
  void paint(Canvas canvas, Size s) {
    if (t >= 1) return;
    for (final p in _parts) {
      final vx = (p[0] - 0.5) * 1.6;
      final vy = -0.9 - p[1] * 0.9;
      final tt = t * 1.6;
      final x = s.width * (0.5 + vx * tt * 0.6);
      final y = s.height * (0.42 + vy * tt * 0.5 + 0.9 * tt * tt * 0.6);
      final paint = Paint()..color = _colors[(p[2] * _colors.length).floor()].withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p[3] * 6 + t * 10 * (p[4] - 0.5));
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 8, height: 5 + p[4] * 6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
