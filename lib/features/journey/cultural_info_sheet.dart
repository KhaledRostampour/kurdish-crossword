import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models.dart';
import '../../state/providers.dart';

/// Slide-up story card for a phase (landmark / poet / book / tradition).
Future<void> showCulturalInfo(BuildContext context, Phase phase) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CulturalInfo(phase: phase),
  );
}

class _CulturalInfo extends ConsumerWidget {
  const _CulturalInfo({required this.phase});
  final Phase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final h = MediaQuery.of(context).size.height;
    return Directionality(
      textDirection: d.textDirection,
      child: Container(
        constraints: BoxConstraints(maxHeight: h * 0.88),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: h * 0.34,
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(phase.imageAsset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: phase.accent)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC000000)],
                        stops: [0.45, 1],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 18,
                    end: 18,
                    bottom: 14,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: phase.accent, borderRadius: BorderRadius.circular(10)),
                        child: Text(s.category(phase.category), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                      const SizedBox(height: 6),
                      Text(phase.title, style: AppTheme.title(d, 28)),
                      Text(phase.regionTag, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  PositionedDirectional(
                    top: 10,
                    end: 10,
                    child: RoundButton(icon: Icons.close_rounded, size: 38, onTap: () => Navigator.of(context).pop()),
                  ),
                ]),
              ),
              const KilimStrip(height: 9),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                child: Text(
                  phase.shortTeaser,
                  style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 18, height: 1.4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                child: Text(phase.fullStory, style: const TextStyle(color: AppColors.brownSoft, fontSize: 16, height: 1.7)),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(40, 0, 40, 24 + MediaQuery.of(context).padding.bottom),
                child: GlossyButton(
                  label: s.share,
                  icon: Icons.ios_share_rounded,
                  height: 52,
                  fontSize: 19,
                  color: AppColors.sky,
                  deep: AppColors.skyDeep,
                  onTap: () => SharePlus.instance.share(ShareParams(text: s.shareText(phase.title))),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
