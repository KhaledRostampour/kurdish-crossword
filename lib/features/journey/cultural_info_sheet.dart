import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import 'phase_screens.dart';

/// Full-screen story card for a phase (landmark / poet / book / tradition):
/// title on top, one big postcard in the middle, short text, one clear action.
Future<void> showCulturalInfo(BuildContext context, Phase phase) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'info',
    barrierColor: const Color(0xF0070B14),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, __, ___) => _CulturalInfo(phase: phase),
    transitionBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(opacity: c, child: child);
    },
  );
}

class _CulturalInfo extends ConsumerStatefulWidget {
  const _CulturalInfo({required this.phase});
  final Phase phase;
  @override
  ConsumerState<_CulturalInfo> createState() => _CulturalInfoState();
}

class _CulturalInfoState extends ConsumerState<_CulturalInfo> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Widget _stage(double from, Widget child) {
    final a = CurvedAnimation(
      parent: _in,
      curve: Interval(from, (from + 0.5).clamp(0, 1), curve: Curves.easeOutBack),
    );
    return AnimatedBuilder(
      animation: a,
      builder: (_, c) => Opacity(
        opacity: a.value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 24 * (1 - a.value)), child: c),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final phase = widget.phase;
    final size = MediaQuery.of(context).size;
    final cardW = (size.width * 0.5).clamp(150.0, 260.0);

    return Directionality(
      textDirection: d.textDirection,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 20),
                  _stage(
                    0.0,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(phase.title, textAlign: TextAlign.center, style: AppTheme.title(d, 28)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _stage(
                    0.05,
                    Text(
                      phase.regionTag,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _stage(
                    0.12,
                    Transform.rotate(
                      angle: -0.03,
                      child: Postcard(phase: phase, width: cardW, stamped: true),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _stage(
                    0.2,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: phase.accent, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        s.category(phase.category),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _stage(
                      0.28,
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          children: [
                            Text(
                              phase.shortTeaser,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, height: 1.5),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              phase.fullStory,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 15, height: 1.75),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _stage(
                    0.36,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GlossyButton(label: s.continueText, width: 220, height: 54, fontSize: 20, onTap: () => Navigator.of(context).pop()),
                        const SizedBox(width: 12),
                        RoundButton(
                          icon: Icons.ios_share_rounded,
                          size: 52,
                          onTap: () => SharePlus.instance.share(ShareParams(text: s.shareText(phase.title))),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
              PositionedDirectional(
                top: 8,
                end: 10,
                child: RoundButton(icon: Icons.close_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
