import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/l10n/dialect.dart';
import '../../../core/theme/app_theme.dart';

/// Circular letter wheel with magnetic circular hit-testing, glowing connector
/// line, backtrack-to-undo, and animated shuffle (letters orbit to new slots).
/// The largest wheel that fits [box] while keeping the four corner buttons (size [btn],
/// [edge] from the sides, [vFrac] of the height from top and bottom) clear of the circle.
double fitWheelSize(Size box, {double btn = 50, double edge = 4, double vFrac = 0.04, double max = 320}) {
  var s = math.min(math.min(box.width - 16, box.height * 0.96), max);
  final c = Offset(box.width / 2, box.height / 2);
  final b = Offset(edge + 6 + btn / 2, box.height * vFrac + 4 + btn / 2); // RoundButton draws its circle 6 in and 4 down
  final d = (c - b).distance;
  while (s > 160 && d < s / 2 + btn / 2 + 18) {
    s -= 4;
  }
  return s;
}

class LetterWheel extends StatefulWidget {
  const LetterWheel({
    super.key,
    required this.letters,
    required this.dialect,
    required this.size,
    required this.accent,
    required this.onChanged,
    required this.onSubmit,
    required this.onShuffle,
    this.enabled = true,
    this.demo,
  });

  final List<String> letters;
  final Dialect dialect;
  final double size;
  final Color accent;
  final ValueChanged<List<String>> onChanged;
  final ValueChanged<List<String>> onSubmit;
  final VoidCallback onShuffle;
  final bool enabled;

  /// Letter indices to trace with a ghost finger (tutorial).
  final List<int>? demo;

  @override
  State<LetterWheel> createState() => LetterWheelState();
}

class LetterWheelState extends State<LetterWheel> with TickerProviderStateMixin {
  /// slot[i] = letter index currently sitting at slot position i.
  late List<int> _slotOf = List.generate(widget.letters.length, (i) => i);
  late List<double> _fromAngle = _angles();
  late List<double> _toAngle = _angles();
  late final AnimationController _shuffleC = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  // runs only while the swipe tutorial shows a demo (an always-on loop kept the screen redrawing)
  late final AnimationController _demoC = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  void _syncDemo() {
    final on = widget.demo != null && widget.demo!.length > 1;
    if (on && !_demoC.isAnimating) {
      _demoC.repeat();
    } else if (!on && _demoC.isAnimating) {
      _demoC.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    _syncDemo();
  }

  final List<int> _sel = [];
  Offset? _finger;

  int get n => widget.letters.length;
  // Letters sit close to the rim so that, with many letters, there is room between them.
  double get _radius => widget.size * (n <= 4 ? 0.32 : (n <= 5 ? 0.345 : (n <= 7 ? 0.37 : 0.39)));
  double get _node => math.min(widget.size * 0.24, (2 * math.pi * _radius / n) * 0.74);

  List<double> _angles() {
    // letter index -> angle of its slot
    final out = List<double>.filled(widget.letters.length, 0);
    for (var slot = 0; slot < widget.letters.length; slot++) {
      out[_slotOf[slot]] = -math.pi / 2 + slot * 2 * math.pi / widget.letters.length;
    }
    return out;
  }

  @override
  void didUpdateWidget(covariant LetterWheel old) {
    super.didUpdateWidget(old);
    _syncDemo();
    if (old.letters.length != widget.letters.length || old.letters.join() != widget.letters.join()) {
      _slotOf = List.generate(widget.letters.length, (i) => i);
      _fromAngle = _angles();
      _toAngle = _angles();
      _sel.clear();
    }
  }

  @override
  void dispose() {
    _demoC.dispose();
    _shuffleC.dispose();
    super.dispose();
  }

  void shuffle() {
    if (_shuffleC.isAnimating) return;
    final rnd = math.Random();
    final next = [..._slotOf];
    do {
      next.shuffle(rnd);
    } while (n > 1 && _listEq(next, _slotOf));
    _fromAngle = _currentAngles();
    _slotOf = next;
    _toAngle = _angles();
    // ensure shortest positive orbit (always rotate the same way for a smooth swirl)
    for (var i = 0; i < n; i++) {
      while (_toAngle[i] < _fromAngle[i]) {
        _toAngle[i] += 2 * math.pi;
      }
    }
    _shuffleC.forward(from: 0);
  }

  bool _listEq(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  List<double> _currentAngles() {
    final t = Curves.easeInOutBack.transform(_shuffleC.value.clamp(0.0, 1.0));
    return [for (var i = 0; i < n; i++) lerpDouble(_fromAngle[i], _toAngle[i], _shuffleC.isAnimating ? t : 1)!];
  }

  Offset _pos(int letterIdx, List<double> angles) {
    final c = Offset(widget.size / 2, widget.size / 2);
    final a = angles[letterIdx];
    return c + Offset(math.cos(a), math.sin(a)) * _radius;
  }

  /// The letter under [p]. While dragging, only the inner part of a letter counts, which
  /// leaves a gap between neighbours so a swipe can pass by a letter without picking it.
  int? _hit(Offset p, {bool strict = false}) {
    final angles = _currentAngles();
    final hitR = _node * (strict ? 0.47 : 0.62);
    for (var i = 0; i < n; i++) {
      if ((_pos(i, angles) - p).distance <= hitR) return i;
    }
    return null;
  }

  void _start(Offset p) {
    if (!widget.enabled) return;
    final h = _hit(p);
    if (h == null) return;
    setState(() {
      _sel
        ..clear()
        ..add(h);
      _finger = p;
    });
    widget.onChanged(_selLetters);
  }

  void _move(Offset p) {
    if (_sel.isEmpty) return;
    final h = _hit(p, strict: true);
    var changed = false;
    if (h != null) {
      if (_sel.length >= 2 && h == _sel[_sel.length - 2]) {
        _sel.removeLast();
        changed = true;
      } else if (!_sel.contains(h)) {
        _sel.add(h);
        changed = true;
      }
    }
    setState(() => _finger = p);
    if (changed) widget.onChanged(_selLetters);
  }

  void _end() {
    if (_sel.isEmpty) return;
    final word = _selLetters;
    setState(() {
      _sel.clear();
      _finger = null;
    });
    widget.onSubmit(word);
  }

  List<String> get _selLetters => [for (final i in _sel) widget.letters[i]];

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onPanStart: (d) => _start(d.localPosition),
          onPanUpdate: (d) => _move(d.localPosition),
          onPanEnd: (_) => _end(),
          onPanCancel: _end,
          child: AnimatedBuilder(
            animation: _shuffleC,
            builder: (context, _) {
              final angles = _currentAngles();
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // frosted disc
                  Positioned.fill(
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.86), Colors.white.withValues(alpha: 0.70)]),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _LinePainter(points: [for (final i in _sel) _pos(i, angles)], finger: _finger, color: widget.accent, width: _node * 0.2),
                    ),
                  ),
                  for (var i = 0; i < n; i++) _letterNode(i, angles),
                  if (widget.demo != null && widget.demo!.length > 1 && _sel.isEmpty) _ghost(angles),
                  // center shuffle button
                  Positioned(
                    left: s / 2 - s * 0.11,
                    top: s / 2 - s * 0.11,
                    width: s * 0.22,
                    height: s * 0.22,
                    child: GestureDetector(
                      onTap: widget.enabled ? widget.onShuffle : null,
                      child: Container(
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.ink.withValues(alpha: 0.06)),
                        child: Icon(Icons.shuffle_rounded, color: AppColors.ink.withValues(alpha: 0.45), size: s * 0.12),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _ghost(List<double> angles) {
    return AnimatedBuilder(
      animation: _demoC,
      builder: (_, __) {
        final pts = [for (final i in widget.demo!) _pos(i, angles)];
        final t = (_demoC.value * 1.25).clamp(0.0, 1.0);
        final seg = t * (pts.length - 1);
        final k = seg.floor().clamp(0, pts.length - 2);
        final p = Offset.lerp(pts[k], pts[k + 1], Curves.easeInOut.transform(seg - k))!;
        final trail = [...pts.take(k + 1), p];
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _LinePainter(points: trail, finger: null, color: widget.accent.withValues(alpha: 0.45), width: _node * 0.16),
              ),
            ),
            Positioned(
              left: p.dx - 4,
              top: p.dy - 4,
              child: Opacity(
                opacity: _demoC.value > 0.92 ? 0 : 1,
                child: const Icon(Icons.touch_app_rounded, size: 52, color: Colors.white, shadows: [Shadow(blurRadius: 8)]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _letterNode(int i, List<double> angles) {
    final p = _pos(i, angles);
    final selected = _sel.contains(i);
    final node = _node;
    return Positioned(
      left: p.dx - node / 2,
      top: p.dy - node / 2,
      width: node,
      height: node,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? widget.accent : Colors.transparent,
            boxShadow: selected ? [BoxShadow(color: widget.accent.withValues(alpha: 0.6), blurRadius: 14)] : null,
          ),
          alignment: Alignment.center,
          child: Text(
            widget.letters[i],
            textDirection: widget.dialect.textDirection,
            style: AppTheme.tile(widget.dialect, node * (widget.dialect.isRtl ? 0.58 : 0.62), color: selected ? Colors.white : AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.points, required this.finger, required this.color, required this.width});
  final List<Offset> points;
  final Offset? finger;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    if (finger != null) path.lineTo(finger!.dx, finger!.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 1.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}
