import 'package:flutter/material.dart';

import '../../core/l10n/dialect.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';

/// One stop of the home-screen tour: the widget to light up and what to say about it.
class TourStep {
  const TourStep({required this.id, required this.target, required this.icon, required this.title, required this.body});
  final String id;
  final GlobalKey target;
  final IconData icon;
  final String title;
  final String body;
}

class TourLabels {
  const TourLabels({required this.next, required this.skip, required this.done});
  final String next;
  final String skip;
  final String done;
}

/// Walks through [steps], spotlighting each target in turn. Returns the ids shown.
Future<Set<String>> runFeatureTour(BuildContext context, List<TourStep> steps, Dialect d, TourLabels labels) async {
  final shown = <String>{};
  final visible = steps.where((s) => s.target.currentContext != null).toList();
  for (var i = 0; i < visible.length; i++) {
    if (!context.mounted) break;
    final step = visible[i];
    final box = step.target.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    shown.add(step.id);
    final go = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, _) => _Spotlight(step: step, rect: rect, dialect: d, labels: labels, index: i, total: visible.length),
      transitionBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    );
    if (go != true) {
      shown.addAll(visible.map((s) => s.id));
      break;
    }
  }
  return shown;
}

class _Spotlight extends StatelessWidget {
  const _Spotlight({required this.step, required this.rect, required this.dialect, required this.labels, required this.index, required this.total});
  final TourStep step;
  final Rect rect;
  final Dialect dialect;
  final TourLabels labels;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hole = rect.inflate(8);
    final below = hole.center.dy < size.height * 0.55;
    final last = index == total - 1;
    return Directionality(
      textDirection: dialect.textDirection,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(true),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _HolePainter(hole))),
            Positioned(
              left: 18,
              right: 18,
              top: below ? hole.bottom + 14 : null,
              bottom: below ? null : size.height - hole.top + 14,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(AppRadius.card - 4),
                    border: Border.all(color: AppColors.gold, width: 2.5),
                    boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 18, offset: Offset(0, 6))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(step.icon, color: AppColors.goldDeep, size: 26),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(step.title, style: AppTheme.title(dialect, 20, color: AppColors.brown)),
                          ),
                          Text(
                            '${index + 1}/$total',
                            style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.body,
                        style: TextStyle(fontFamily: dialect.fontFamily, color: AppColors.brown, fontSize: 15, height: 1.55, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (!last)
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(
                                labels.skip,
                                style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800),
                              ),
                            ),
                          const Spacer(),
                          GlossyButton(
                            label: last ? labels.done : labels.next,
                            width: 140,
                            onTap: () => Navigator.of(context).pop(true),
                            kind: ButtonKind.primary,
                            size: ButtonSize.small,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.hole);
  final Rect hole;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(hole, const Radius.circular(18));
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(r);
    canvas.drawPath(path, Paint()..color = const Color(0xC0000000));
    canvas.drawRRect(
      r,
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole;
}
