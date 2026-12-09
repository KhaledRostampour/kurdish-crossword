import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../rewards/reward_reveal.dart';
import 'place_viewer.dart';

/// Unobstructed reveal of a new phase's artwork with its title and teaser.
class PhaseIntroScreen extends ConsumerStatefulWidget {
  const PhaseIntroScreen({super.key, required this.phase});
  final Phase phase;
  @override
  ConsumerState<PhaseIntroScreen> createState() => _PhaseIntroScreenState();
}

class _PhaseIntroScreenState extends ConsumerState<PhaseIntroScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();

  @override
  void initState() {
    super.initState();
    ref.read(audioProvider).play(Sfx.phaseUnlock);
    final d = ref.read(dialectProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProvider.notifier).update((u) => u.prog(d).introsSeen.add(widget.phase.id));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = widget.phase;
    Animation<double> iv(double a, double b) => CurvedAnimation(
      parent: _c,
      curve: Interval(a, b, curve: Curves.easeOutCubic),
    );
    final pad = MediaQuery.paddingOf(context);
    // The picture fills the space above the panel and is cropped from the (empty) sky, so the
    // landmark is always whole and nothing is drawn over it.
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlacePicture(phase: p),
                  const IgnorePointer(child: AmbientParticles(count: 10)),
                  // soft join into the panel below
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 36,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000F1724), AppColors.night]),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: pad.top + 36,
                    left: 20,
                    right: 20,
                    child: IgnorePointer(
                      child: Column(
                        children: [
                          FadeTransition(
                            opacity: iv(0.1, 0.45),
                            child: Text(p.title, textAlign: TextAlign.center, style: AppTheme.title(d, 36)),
                          ),
                          const SizedBox(height: 6),
                          FadeTransition(
                            opacity: iv(0.25, 0.6),
                            child: Text(
                              p.regionTag,
                              textAlign: TextAlign.center,
                              style: AppTheme.title(d, 18).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            FadeTransition(
              opacity: iv(0.45, 0.9),
              child: Container(
                width: double.infinity,
                color: AppColors.night,
                padding: EdgeInsets.fromLTRB(20, 4, 20, 16 + pad.bottom),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(10)),
                      child: Text(s.category(p.category), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.shortTeaser,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    GlossyButton(label: s.startJourney, width: 240, pulse: true, onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Phase finished: postcard flips in, story text, chest reward, stamp into album.
class PhaseCompleteScreen extends ConsumerStatefulWidget {
  const PhaseCompleteScreen({super.key, required this.phase, required this.content});
  final Phase phase;
  final Content content;
  @override
  ConsumerState<PhaseCompleteScreen> createState() => _PhaseCompleteScreenState();
}

class _PhaseCompleteScreenState extends ConsumerState<PhaseCompleteScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  bool _claimed = false;

  @override
  void initState() {
    super.initState();
    ref.read(audioProvider).play(Sfx.phaseUnlock);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _claim() async {
    if (_claimed) return;
    setState(() => _claimed = true);
    final d = ref.read(dialectProvider);
    ref.read(userProvider.notifier).update((u) => u.prog(d).postcards.add(widget.phase.id));
    await showRewardReveal(
      context,
      reward: const Reward(stars: Economy.phaseChestStars, gems: 5, hints: 1),
      title: ref.read(stringsProvider).phaseComplete,
      boxColor: AppColors.gold,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = widget.phase;
    final size = MediaQuery.of(context).size;
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            PhaseBackdrop(asset: p.imageAsset, dim: 0.75, accent: p.accent),
            const AmbientParticles(),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 26),
                  Text(s.newPostcard, style: AppTheme.title(d, 18).copyWith(color: const Color(0xFFFFE08A))),
                  const SizedBox(height: 4),
                  Text(p.title, textAlign: TextAlign.center, style: AppTheme.title(d, 32)),
                  Text(
                    p.regionTag,
                    style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) {
                        final t = Curves.easeOutBack.transform(_c.value.clamp(0, 1));
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY((1 - t) * math.pi / 2)
                            ..rotateZ(-0.04 * t),
                          child: child,
                        );
                      },
                      child: Pressable(
                        onTap: () => showPlaceViewer(context, p),
                        child: Postcard(phase: p, width: math.min(size.width * 0.55, 240), stamped: true),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                    child: Text(
                      p.shortTeaser,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, height: 1.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  GlossyButton(label: s.claim, width: 240, pulse: true, onTap: _claimed ? null : _claim),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Collectible postcard of a phase with a postage stamp.
class Postcard extends StatelessWidget {
  const Postcard({super.key, required this.phase, required this.width, this.stamped = false, this.locked = false});
  final Phase phase;
  final double width;
  final bool stamped;
  final bool locked;
  @override
  Widget build(BuildContext context) {
    final h = width * 1.55;
    return Center(
      child: Container(
        width: width,
        height: h,
        padding: EdgeInsets.all(width * 0.04),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF0),
          borderRadius: BorderRadius.circular(width * 0.04),
          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width * 0.02),
          child: Stack(
            fit: StackFit.expand,
            children: [
              locked
                  ? Container(
                      color: const Color(0xFFE9DFC8),
                      child: Icon(Icons.question_mark_rounded, size: width * 0.4, color: const Color(0xFFBFAE8A)),
                    )
                  : Image.asset(
                      phase.thumbAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => ColoredBox(color: phase.accent),
                    ),
              if (stamped && !locked)
                Positioned(
                  right: width * 0.05,
                  bottom: width * 0.05,
                  child: Transform.rotate(
                    angle: -0.25,
                    child: Container(
                      width: width * 0.34,
                      height: width * 0.34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xDDB0412E), width: 3),
                      ),
                      alignment: Alignment.center,
                      child: SunMark(size: width * 0.22, color: const Color(0xDDB0412E)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
