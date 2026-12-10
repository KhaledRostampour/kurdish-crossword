import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../home/home_screen.dart';
import 'splash_screen.dart';

/// First launch: choose Sorani (RTL) or Kurmanji (LTR).
class DialectSelectScreen extends ConsumerWidget {
  const DialectSelectScreen({super.key});

  void _pick(BuildContext context, WidgetRef ref, Dialect d) {
    final audio = ref.read(audioProvider);
    audio.play(Sfx.phaseUnlock);
    audio.startMusic();
    ref.read(userProvider.notifier).setDialect(d);
    Navigator.of(context).pushReplacement(FadeScaleRoute(child: const HomeScreen(), duration: const Duration(milliseconds: 600)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PhaseBackdrop(asset: 'assets/images/ui/splash.jpg', dim: 0.55, accent: Color(0xFF2C6E63)),
          const AmbientParticles(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  const BrandLogo(size: 0.8),
                  const SizedBox(height: 18),
                  const Text(
                    S.chooseDialectSorani,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 21, fontWeight: FontWeight.w900),
                  ),
                  const Text(
                    S.chooseDialectKurmanji,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontFamily: 'Nunito', fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white70),
                  ),
                  const Spacer(),
                  _DialectCard(
                    title: 'سۆرانی',
                    subtitle: 'کوردیی ناوەندی • لە ڕاستەوە بۆ چەپ',
                    hint: 'لە ڕاستەوە بۆ چەپ',
                    sample: 'کوردستان',
                    rtl: true,
                    color: const Color(0xFFB0412E),
                    onTap: () => _pick(context, ref, Dialect.sorani),
                  ),
                  const SizedBox(height: 16),
                  _DialectCard(
                    title: 'Kurmancî',
                    subtitle: 'Kurdiya Bakur • Alfabeya Latînî',
                    hint: 'Ji çepê ber bi rastê',
                    sample: 'KURDISTAN',
                    rtl: false,
                    color: const Color(0xFF2F6E5E),
                    onTap: () => _pick(context, ref, Dialect.kurmanji),
                  ),
                  const Spacer(),
                  const Text(
                    S.switchLaterSorani,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 13, color: Colors.white70, height: 1.6),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    S.switchLaterKurmanji,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: Colors.white70, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialectCard extends StatelessWidget {
  const _DialectCard({
    required this.title,
    required this.subtitle,
    required this.hint,
    required this.sample,
    required this.rtl,
    required this.color,
    required this.onTap,
  });
  final String title, subtitle, hint, sample;
  final bool rtl;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final font = rtl ? 'Vazirmatn' : 'Nunito';
    return Pressable(
      onTap: onTap,
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                KilimStrip(height: 8, colors: [color, AppColors.gold, const Color(0xFF2F6E5E)]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(fontFamily: font, fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.brown),
                            ),
                            Text(
                              subtitle,
                              style: TextStyle(fontFamily: font, fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.brownSoft),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(rtl ? Icons.format_textdirection_r_to_l_rounded : Icons.format_textdirection_l_to_r_rounded, size: 18, color: color),
                                const SizedBox(width: 4),
                                Text(
                                  hint,
                                  style: TextStyle(fontFamily: font, fontSize: 13, fontWeight: FontWeight.w800, color: color),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          sample,
                          style: TextStyle(fontFamily: font, fontSize: rtl ? 18 : 14, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small sun used inline.
class MiniSun extends StatelessWidget {
  const MiniSun({super.key});
  @override
  Widget build(BuildContext context) => const SunMark(size: 22);
}
