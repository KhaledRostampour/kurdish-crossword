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

/// A small speech bubble next to [target] that points at a feature the player has not opened
/// yet. It floats gently, closes by itself after a few seconds, and a tap on it runs [onTap].
void showNudgeBubble(BuildContext context, GlobalKey target, String text, Dialect d, {VoidCallback? onTap}) {
  final box = target.currentContext?.findRenderObject() as RenderBox?;
  final overlay = Overlay.maybeOf(context);
  if (box == null || !box.hasSize || overlay == null) return;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  final screen = MediaQuery.of(context).size;
  final onRight = rect.center.dx > screen.width / 2;
  late OverlayEntry e;
  var removed = false;
  void close() {
    if (removed) return;
    removed = true;
    e.remove();
  }

  e = OverlayEntry(
    builder: (ctx) => Positioned(
      top: rect.top + 6,
      right: onRight ? screen.width - rect.left + 2 : null,
      left: onRight ? null : rect.right + 2,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.6 + 0.4 * v, alignment: onRight ? Alignment.centerRight : Alignment.centerLeft, child: child),
        ),
        child: _Floating(
          child: GestureDetector(
            onTap: () {
              close();
              onTap?.call();
            },
            child: Material(
              color: Colors.transparent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!onRight) CustomPaint(size: const Size(10, 16), painter: _TailPainter(pointsLeft: true)),
                  Container(
                    constraints: BoxConstraints(maxWidth: screen.width * 0.52),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 3))],
                    ),
                    child: Text(
                      text,
                      textDirection: d.textDirection,
                      style: TextStyle(fontFamily: d.fontFamily, color: AppColors.brown, fontSize: 13.5, fontWeight: FontWeight.w900, height: 1.35),
                    ),
                  ),
                  if (onRight) CustomPaint(size: const Size(10, 16), painter: _TailPainter(pointsLeft: false)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(e);
  Future.delayed(const Duration(seconds: 7), close);
}

class _TailPainter extends CustomPainter {
  _TailPainter({required this.pointsLeft});
  final bool pointsLeft;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path();
    if (pointsLeft) {
      p
        ..moveTo(s.width, 0)
        ..lineTo(0, s.height / 2)
        ..lineTo(s.width, s.height);
    } else {
      p
        ..moveTo(0, 0)
        ..lineTo(s.width, s.height / 2)
        ..lineTo(0, s.height);
    }
    canvas.drawPath(p..close(), Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(covariant _TailPainter old) => old.pointsLeft != pointsLeft;
}

/// Bobs its child up and down a little, to catch the eye.
class _Floating extends StatefulWidget {
  const _Floating({required this.child});
  final Widget child;
  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.translate(offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)), child: child),
    child: widget.child,
  );
}
