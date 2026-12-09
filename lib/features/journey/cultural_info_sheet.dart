import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import 'place_viewer.dart';

/// Slide-up story card for a phase (landmark / poet / book / tradition).
Future<void> showCulturalInfo(BuildContext context, Phase phase) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CulturalInfo(phase: phase),
  );
}

/// Postcard-style layout: a framed picture with nothing drawn over it, then the
/// title, tags and story on the cream paper below, so every part reads clearly.
class _CulturalInfo extends ConsumerWidget {
  const _CulturalInfo({required this.phase});
  final Phase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final mq = MediaQuery.of(context);
    final h = mq.size.height;
    return Directionality(
      textDirection: d.textDirection,
      child: Container(
        constraints: BoxConstraints(maxHeight: h * 0.9),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KilimStrip(height: 9),
              // header row: grab handle + close
              SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(color: AppColors.creamDeep, borderRadius: BorderRadius.circular(3)),
                    ),
                    PositionedDirectional(
                      end: 10,
                      child: Pressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: AppColors.creamDeep.withValues(alpha: 0.7), shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, color: AppColors.brown, size: 22),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + mq.padding.bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Postcard(phase: phase, height: h * 0.42),
                      const SizedBox(height: 18),
                      Text(
                        phase.title,
                        textAlign: TextAlign.center,
                        style: AppTheme.title(d, 26, color: AppColors.brown),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Tag(icon: Icons.category_rounded, text: s.category(phase.category), color: phase.accent, filled: true),
                          if (phase.regionTag.isNotEmpty) _Tag(icon: Icons.place_rounded, text: phase.regionTag, color: AppColors.brownSoft),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // teaser as a highlighted quote
                      Container(
                        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
                        decoration: BoxDecoration(
                          color: phase.accent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: BorderDirectional(start: BorderSide(color: phase.accent, width: 4)),
                        ),
                        child: Text(phase.shortTeaser, style: AppText.bodyStrong),
                      ),
                      const SizedBox(height: 14),
                      Text(phase.fullStory, style: AppText.body),
                      const SizedBox(height: 22),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GlossyButton(
                          label: s.share,
                          icon: Icons.ios_share_rounded,
                          onTap: () => SharePlus.instance.share(ShareParams(text: s.shareText(phase.title))),
                          kind: ButtonKind.secondary,
                          size: ButtonSize.medium,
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
    );
  }
}

/// The picture in a white photo frame with a soft shadow.
class _Postcard extends StatelessWidget {
  const _Postcard({required this.phase, required this.height});
  final Phase phase;
  final double height;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 6))],
      ),
      // whole landmark, sky cropped; tap for the full picture
      child: Stack(
        fit: StackFit.expand,
        children: [
          PlacePicture(phase: phase, radius: 12),
          const PositionedDirectional(
            top: 8,
            end: 8,
            child: IgnorePointer(
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Color(0x66000000),
                child: Icon(Icons.fullscreen_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, required this.color, this.filled = false});
  final IconData icon;
  final String text;
  final Color color;
  final bool filled;
  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
