import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../home/home_screen.dart';
import '../sponsor/ad_arbitrator.dart';
import 'dialect_select_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();

  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final started = DateTime.now();
    final u = ref.read(userProvider);
    ref.read(sponsorConfigProvider.future).ignore();
    try {
      // Only the player's dialect: the other one loads if they switch (saves memory and start time).
      if (u.dialect != null) await ref.read(contentProvider(u.dialect!).future);
    } catch (e) {
      debugPrint('content load failed: $e');
    }
    final wait = const Duration(milliseconds: 1700) - DateTime.now().difference(started);
    if (wait > Duration.zero) await Future.delayed(wait);
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(FadeScaleRoute(child: u.dialect == null ? const DialectSelectScreen() : const HomeScreen(), duration: const Duration(milliseconds: 700)));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PhaseBackdrop(asset: 'assets/images/ui/splash.jpg', accent: Color(0xFF2C6E63)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x99000000)]),
            ),
          ),
          const AmbientParticles(),
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = Curves.easeOutBack.transform(_c.value.clamp(0.0, 1.0));
                return Opacity(
                  opacity: _c.value.clamp(0.0, 1.0),
                  child: Transform.scale(scale: 0.8 + 0.2 * t, child: const BrandLogo(size: 1)),
                );
              },
            ),
          ),
          Positioned(
            left: 60,
            right: 60,
            bottom: 70,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => LinearProgressIndicator(value: _c.value, minHeight: 6, backgroundColor: Colors.white24, color: AppColors.gold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bilingual brand lockup: 21-ray sun + "Peyvistan / پەیڤستان".
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 1, this.showSorani = true});
  final double size;
  final bool showSorani;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _SpinningSun(size: 92),
        const SizedBox(height: 6),
        Text(
          'Peyvistan',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 50 * size,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1,
            shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 14, offset: Offset(0, 3))],
          ),
        ),
        if (showSorani)
          Text(
            'پەیڤستان',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 30 * size,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFFFE08A),
              shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 10)],
            ),
          ),
      ],
    );
  }
}

class _SpinningSun extends StatefulWidget {
  const _SpinningSun({required this.size});
  final double size;
  @override
  State<_SpinningSun> createState() => _SpinningSunState();
}

class _SpinningSunState extends State<_SpinningSun> {
  // One turn per 40 s is ~9° a second: 10 updates a second look the same as 60-120 and
  // keep the home screen from redrawing non-stop (it sat at ~80% CPU when idle).
  // Updates pause while the screen is covered.
  final _turn = ValueNotifier<double>(0);

  void _onTick() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;
    _turn.value = (_turn.value + 1 / (40 * AmbientClock.fps)) % 1.0;
  }

  @override
  void initState() {
    super.initState();
    AmbientClock.instance.addListener(_onTick); // shared with the motes: they redraw together
  }

  @override
  void dispose() {
    AmbientClock.instance.removeListener(_onTick);
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder<double>(
      valueListenable: _turn,
      builder: (_, t, __) => SunMark(size: widget.size, rotation: t * 6.283),
    ),
  );
}
