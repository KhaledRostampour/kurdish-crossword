import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Glossy five-point star (main currency).
class StarIcon extends StatelessWidget {
  const StarIcon({super.key, this.size = 24});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _StarPainter());
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    Path star(double outer, double inner) {
      final p = Path();
      for (var i = 0; i < 10; i++) {
        final a = -math.pi / 2 + i * math.pi / 5;
        final rr = i.isEven ? outer : inner;
        final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      return p..close();
    }

    final outer = star(r * 0.98, r * 0.45);
    canvas.drawPath(outer.shift(Offset(0, r * 0.06)), Paint()..color = const Color(0xFFB8650A));
    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE680), Color(0xFFFFC21A), Color(0xFFF29A0B)],
        ).createShader(Offset.zero & s),
    );
    final hi = star(r * 0.62, r * 0.28).shift(Offset(-r * 0.05, -r * 0.08));
    canvas.drawPath(hi, Paint()..color = const Color(0x55FFFFFF));
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..color = const Color(0xFFD98200),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faceted emerald gem (secondary currency).
class GemIcon extends StatelessWidget {
  const GemIcon({super.key, this.size = 24});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _GemPainter());
}

class _GemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final top = h * 0.18, mid = h * 0.42, bottom = h * 0.95;
    final outline = Path()
      ..moveTo(w * 0.25, top)
      ..lineTo(w * 0.75, top)
      ..lineTo(w * 0.98, mid)
      ..lineTo(w * 0.5, bottom)
      ..lineTo(w * 0.02, mid)
      ..close();
    canvas.drawPath(outline.shift(Offset(0, h * 0.04)), Paint()..color = const Color(0xFF0B5E52));
    canvas.drawPath(outline, Paint()..color = AppColors.gem);
    final facets = <(List<Offset>, Color)>[
      ([Offset(w * 0.25, top), Offset(w * 0.75, top), Offset(w * 0.62, mid), Offset(w * 0.38, mid)], const Color(0xFF8FF5E1)),
      ([Offset(w * 0.02, mid), Offset(w * 0.25, top), Offset(w * 0.38, mid)], const Color(0xFF5EE8CF)),
      ([Offset(w * 0.98, mid), Offset(w * 0.75, top), Offset(w * 0.62, mid)], const Color(0xFF39CDB4)),
      ([Offset(w * 0.02, mid), Offset(w * 0.38, mid), Offset(w * 0.5, bottom)], const Color(0xFF1FB59C)),
      ([Offset(w * 0.38, mid), Offset(w * 0.62, mid), Offset(w * 0.5, bottom)], const Color(0xFF27C7AB)),
      ([Offset(w * 0.62, mid), Offset(w * 0.98, mid), Offset(w * 0.5, bottom)], const Color(0xFF14917F)),
    ];
    for (final f in facets) {
      canvas.drawPath(Path()..addPolygon(f.$1, true), Paint()..color = f.$2);
    }
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.05
        ..color = const Color(0xFF0E7A6B),
    );
    canvas.drawCircle(Offset(w * 0.36, h * 0.28), w * 0.06, Paint()..color = Colors.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Golden nightingale token (the "bird" collectible that moves on the grid).
class BirdIcon extends StatelessWidget {
  const BirdIcon({super.key, this.size = 24, this.color = const Color(0xFFFFC93C)});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _BirdPainter(color));
}

class _BirdPainter extends CustomPainter {
  _BirdPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final body = Path()
      ..moveTo(w * 0.12, h * 0.58)
      ..quadraticBezierTo(w * 0.30, h * 0.30, w * 0.58, h * 0.36)
      ..quadraticBezierTo(w * 0.70, h * 0.20, w * 0.84, h * 0.30)
      ..lineTo(w * 0.98, h * 0.34)
      ..lineTo(w * 0.85, h * 0.40)
      ..quadraticBezierTo(w * 0.86, h * 0.70, w * 0.52, h * 0.78)
      ..quadraticBezierTo(w * 0.30, h * 0.82, w * 0.12, h * 0.58)
      ..close();
    final tail = Path()
      ..moveTo(w * 0.22, h * 0.62)
      ..lineTo(w * 0.0, h * 0.80)
      ..lineTo(w * 0.10, h * 0.84)
      ..lineTo(w * 0.32, h * 0.70)
      ..close();
    final wing = Path()
      ..moveTo(w * 0.34, h * 0.50)
      ..quadraticBezierTo(w * 0.46, h * 0.06, w * 0.70, h * 0.14)
      ..quadraticBezierTo(w * 0.58, h * 0.40, w * 0.54, h * 0.58)
      ..close();
    final shade = Paint()..color = Color.lerp(color, Colors.brown, 0.45)!;
    canvas.drawPath(tail, shade);
    canvas.drawPath(body.shift(Offset(0, h * 0.03)), shade);
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [Color.lerp(color, Colors.white, 0.45)!, color],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & s),
    );
    canvas.drawPath(wing, Paint()..color = Color.lerp(color, Colors.orange.shade900, 0.25)!);
    canvas.drawCircle(Offset(w * 0.76, h * 0.33), w * 0.035, Paint()..color = const Color(0xFF2B1B0E));
  }

  @override
  bool shouldRepaint(covariant _BirdPainter old) => old.color != color;
}

/// Gift box with ribbon. [lidOpen] 0..1 lifts the lid.
class GiftBox extends StatelessWidget {
  const GiftBox({super.key, this.size = 120, this.color = const Color(0xFFE0483E), this.ribbon = const Color(0xFFFFC93C), this.lidOpen = 0});
  final double size;
  final Color color;
  final Color ribbon;
  final double lidOpen;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _GiftPainter(color, ribbon, lidOpen));
}

class _GiftPainter extends CustomPainter {
  _GiftPainter(this.color, this.ribbon, this.lid);
  final Color color, ribbon;
  final double lid;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final dark = Color.lerp(color, Colors.black, 0.28)!;
    final rDark = Color.lerp(ribbon, Colors.brown, 0.35)!;
    // body
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.14, h * 0.42, w * 0.72, h * 0.52), Radius.circular(w * 0.04));
    canvas.drawRRect(body, Paint()..color = color);
    canvas.drawRect(Rect.fromLTWH(w * 0.5, h * 0.42, w * 0.36, h * 0.52), Paint()..color = dark.withValues(alpha: 0.35));
    canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.42, w * 0.12, h * 0.52), Paint()..color = ribbon);
    canvas.drawRect(Rect.fromLTWH(w * 0.50, h * 0.42, w * 0.06, h * 0.52), Paint()..color = rDark.withValues(alpha: 0.5));
    // lid
    canvas.save();
    final lift = lid * h * 0.22;
    canvas.translate(w * 0.5, h * 0.36 - lift);
    canvas.rotate(-lid * 0.35);
    canvas.translate(-w * 0.5, -h * 0.36);
    final lidR = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, h * 0.30, w * 0.84, h * 0.15), Radius.circular(w * 0.04));
    canvas.drawRRect(lidR, Paint()..color = Color.lerp(color, Colors.white, 0.08)!);
    canvas.drawRect(Rect.fromLTWH(w * 0.42, h * 0.30, w * 0.16, h * 0.15), Paint()..color = ribbon);
    // bow
    final bow = Paint()..color = ribbon;
    final bowL = Path()
      ..moveTo(w * 0.5, h * 0.30)
      ..cubicTo(w * 0.30, h * 0.08, w * 0.16, h * 0.22, w * 0.30, h * 0.30)
      ..close();
    final bowR = Path()
      ..moveTo(w * 0.5, h * 0.30)
      ..cubicTo(w * 0.70, h * 0.08, w * 0.84, h * 0.22, w * 0.70, h * 0.30)
      ..close();
    canvas.drawPath(bowL, bow);
    canvas.drawPath(bowR, bow);
    canvas.drawPath(
      bowL,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015
        ..color = rDark,
    );
    canvas.drawPath(
      bowR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015
        ..color = rDark,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.29), w * 0.05, Paint()..color = rDark);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GiftPainter old) => old.lid != lid || old.color != color;
}

/// The 21-ray Kurdish sun used as the brand mark.
class SunMark extends StatelessWidget {
  const SunMark({super.key, this.size = 64, this.color = const Color(0xFFFFC93C), this.rotation = 0});
  final double size;
  final Color color;
  final double rotation;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _SunPainter(color, rotation));
}

class _SunPainter extends CustomPainter {
  _SunPainter(this.color, this.rot);
  final Color color;
  final double rot;
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final p = Path();
    const rays = 21;
    for (var i = 0; i < rays * 2; i++) {
      final a = rot - math.pi / 2 + i * math.pi / rays;
      final rr = i.isEven ? r : r * 0.62;
      final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawCircle(c, r * 0.5, Paint()..color = Color.lerp(color, Colors.white, 0.25)!);
    canvas.drawCircle(
      c,
      r * 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = Color.lerp(color, Colors.orange.shade900, 0.3)!,
    );
  }

  @override
  bool shouldRepaint(covariant _SunPainter old) => old.rot != rot || old.color != color;
}

/// Decorative Kurdish kilim-style diamond border strip.
class KilimStrip extends StatelessWidget {
  const KilimStrip({super.key, this.height = 10, this.colors = const [Color(0xFFB0412E), Color(0xFFE8A33D), Color(0xFF2F6E5E)]});
  final double height;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _KilimPainter(colors)),
  );
}

class _KilimPainter extends CustomPainter {
  _KilimPainter(this.colors);
  final List<Color> colors;
  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height;
    final step = h * 1.2;
    var i = 0;
    for (double x = 0; x < s.width + step; x += step, i++) {
      final p = Path()
        ..moveTo(x, h / 2)
        ..lineTo(x + step / 2, 0)
        ..lineTo(x + step, h / 2)
        ..lineTo(x + step / 2, h)
        ..close();
      canvas.drawPath(p, Paint()..color = colors[i % colors.length]);
      canvas.drawCircle(Offset(x + step / 2, h / 2), h * 0.14, Paint()..color = const Color(0xFFFFF6E3));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
