import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/share/screen_share.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'life_skill.dart';

/// Full-screen "skill for life" card: what it is, why it matters, three ways
/// to practise it, and where the advice comes from. Shareable as a picture.
class LifeSkillScreen extends ConsumerStatefulWidget {
  const LifeSkillScreen({super.key, required this.skill, this.number, this.total});
  final LifeSkill skill;
  final int? total;

  /// Position in the series (1-based), shown as a small badge.
  final int? number;

  @override
  ConsumerState<LifeSkillScreen> createState() => _LifeSkillScreenState();
}

class _LifeSkillScreenState extends ConsumerState<LifeSkillScreen> with SingleTickerProviderStateMixin {
  final _capture = GlobalKey<ShareCaptureState>();
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void initState() {
    super.initState();
    ref.read(audioProvider).play(Sfx.phaseUnlock, volume: 0.45);
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Animation<double> _iv(double a, double b) => CurvedAnimation(
    parent: _in,
    curve: Interval(a, b, curve: Curves.easeOutCubic),
  );

  Widget _rise(double a, double b, Widget child) => FadeTransition(
    opacity: _iv(a, b),
    child: SlideTransition(
      position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(_iv(a, b)),
      child: child,
    ),
  );

  Future<void> _share() async {
    final s = ref.read(stringsProvider);
    final d = ref.read(dialectProvider);
    final ok = await _capture.currentState?.share(s.shareSkill(widget.skill.title(d))) ?? false;
    if (ok && mounted) showToast(context, s.captionCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final k = widget.skill;
    final c0 = k.colors.first;
    final c1 = k.colors.last;
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Column(
          children: [
            Expanded(
              child: ShareCapture(
                key: _capture,
                brand: s.shareBrand,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color.lerp(c0, Colors.white, 0.08)!, Color.lerp(c0, c1, 0.55)!, Color.lerp(c1, AppColors.night, 0.45)!],
                        ),
                      ),
                    ),
                    // big faint icon watermark + soft glow
                    Positioned(top: -40, right: -60, child: Icon(k.iconData, size: 300, color: Colors.white.withValues(alpha: 0.07))),
                    const IgnorePointer(child: AmbientParticles(count: 16)),
                    SafeArea(
                      bottom: false,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _Chip(icon: Icons.auto_awesome_rounded, text: s.lifeSkill),
                                const Spacer(),
                                if (widget.number != null && widget.total != null)
                                  Text(
                                    '${KurdishText.number(widget.number!, d)} / ${KurdishText.number(widget.total!, d)}',
                                    style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 14),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            ScaleTransition(
                              scale: Tween(begin: 0.6, end: 1.0).animate(_iv(0.0, 0.45)),
                              child: _Medal(icon: k.iconData, color: c0),
                            ),
                            const SizedBox(height: 16),
                            _rise(0.15, 0.55, Text(k.title(d), textAlign: TextAlign.center, style: AppTheme.title(d, 32))),
                            const SizedBox(height: 8),
                            _rise(
                              0.2,
                              0.6,
                              Text(
                                k.tagline(d),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, height: 1.5),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _rise(
                              0.35,
                              0.8,
                              _Paper(
                                children: [
                                  _Heading(icon: Icons.help_outline_rounded, text: s.whyItMatters, color: c0),
                                  const SizedBox(height: 6),
                                  Text(
                                    k.why(d),
                                    style: const TextStyle(color: AppColors.brown, fontSize: 16, height: 1.7, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 14),
                                  _Heading(icon: Icons.checklist_rounded, text: s.howToPractise, color: c0),
                                  const SizedBox(height: 8),
                                  for (final (i, tip) in k.tips(d).indexed) _Tip(n: i + 1, text: tip, color: c0, dialect: d),
                                  const SizedBox(height: 6),
                                  const Divider(color: AppColors.creamDeep, height: 18),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.verified_rounded, size: 16, color: AppColors.brownSoft),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${s.sourceLabel}: ${k.source(d)}',
                                          style: const TextStyle(color: AppColors.brownSoft, fontSize: 13, height: 1.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // actions stay outside the shared picture
            Container(
              color: Color.lerp(c1, AppColors.night, 0.6),
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
              child: Row(
                children: [
                  Expanded(
                    child: GlossyButton(label: s.share, icon: Icons.ios_share_rounded, kind: ButtonKind.secondary, size: ButtonSize.large, onTap: _share),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlossyButton(label: s.continueText, size: ButtonSize.large, onTap: () => Navigator.of(context).pop()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 12,
            child: const SunMark(size: 132, color: Color(0x55FFE8A8)),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [Color(0xFFFFF6E3), Color(0xFFF3E2BE)]),
              border: Border.all(color: AppColors.gold, width: 4),
              boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 8))],
            ),
            child: Icon(icon, size: 52, color: color),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white38),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const KilimStrip(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.n, required this.text, required this.color, required this.dialect});
  final int n;
  final Dialect dialect;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(top: 1),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text(
              KurdishText.number(n, dialect),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.brown, fontSize: 15.5, height: 1.6, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
