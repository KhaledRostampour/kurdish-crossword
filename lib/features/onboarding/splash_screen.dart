import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/dialect.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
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

/// Brand lockup: the word-wheel mark (پ ە ی ڤ joined on a wheel, tools/art/icon.py)
/// over the name. With [only] set, just that dialect's spelling of the name is shown.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 1, this.only});
  final double size;
  final Dialect? only;
  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(color: Color(0xAA000000), blurRadius: 12, offset: Offset(0, 3))];
    final sorani = Text(
      'پەیڤستان',
      textDirection: TextDirection.rtl,
      style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 44 * size, height: 1.25, fontWeight: FontWeight.w900, color: Colors.white, shadows: shadow),
    );
    final latin = Text(
      'Peyvistan',
      style: TextStyle(
        fontFamily: 'Nunito',
        fontSize: (only == null ? 24 : 44) * size,
        height: 1.15,
        fontWeight: FontWeight.w900,
        color: only == null ? const Color(0xFFFFE08A) : Colors.white,
        letterSpacing: only == null ? 2 : 1,
        shadows: shadow,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/ui/logo_mark.png', width: 118 * size, height: 118 * size, filterQuality: FilterQuality.medium),
        if (only != Dialect.kurmanji) sorani,
        if (only != Dialect.sorani) latin,
      ],
    );
  }
}
