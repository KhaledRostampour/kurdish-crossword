import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/dialect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/game_icons.dart';
import '../../../data/models.dart';

/// Tile layout math shared by the grid and the flying-letter overlay.
class GridGeometry {
  GridGeometry(this.rows, this.cols, Size box) {
    final gapRatio = 0.08;
    final maxTile = 64.0;
    final t = math.min(box.width / (cols + (cols - 1) * gapRatio), box.height / (rows + (rows - 1) * gapRatio));
    tile = math.min(t, maxTile);
    gap = tile * gapRatio;
    final w = cols * tile + (cols - 1) * gap;
    final h = rows * tile + (rows - 1) * gap;
    origin = Offset((box.width - w) / 2, (box.height - h) / 2);
  }
  final int rows;
  final int cols;
  late final double tile;
  late final double gap;
  late final Offset origin;

  Rect rect(Cell c) => Rect.fromLTWH(origin.dx + c.c * (tile + gap), origin.dy + c.r * (tile + gap), tile, tile);
}

/// Crossword board. Always laid out in LTR physical coordinates; Sorani
/// horizontal words already step right-to-left in the level data.
class CrosswordGrid extends StatelessWidget {
  const CrosswordGrid({
    super.key,
    required this.level,
    required this.dialect,
    required this.filled,
    required this.solvedCells,
    required this.hidden,
    required this.accent,
    this.bird,
    this.starCells = const {},
    this.targetMode = false,
    this.onTapCell,
    this.flash = const {},
    this.pulse,
  });

  final Level level;
  final Dialect dialect;
  final Set<Cell> filled;
  final Set<Cell> solvedCells;

  /// Cells filled logically but still waiting for a flying letter to land.
  final Set<Cell> hidden;
  final Color accent;
  final Cell? bird;
  final Set<Cell> starCells;
  final bool targetMode;
  final ValueChanged<Cell>? onTapCell;
  final Set<Cell> flash;
  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final g = GridGeometry(level.rows, level.cols, box.biggest);
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(children: [for (final e in level.solution.entries) _tile(g, e.key, e.value)]),
        );
      },
    );
  }

  Widget _tile(GridGeometry g, Cell c, String glyph) {
    final r = g.rect(c);
    final isFilled = filled.contains(c) && !hidden.contains(c);
    final solved = solvedCells.contains(c);
    final radius = BorderRadius.circular(g.tile * 0.16);
    Widget content;
    BoxDecoration deco;
    if (isFilled) {
      deco = solved
          ? BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(accent, Colors.white, 0.18)!, Color.lerp(accent, Colors.black, 0.12)!],
              ),
              boxShadow: [
                BoxShadow(color: Color.lerp(accent, Colors.black, 0.45)!, offset: Offset(0, g.tile * 0.06)),
                const BoxShadow(color: Color(0x44000000), blurRadius: 6, offset: Offset(0, 3)),
              ],
            )
          : BoxDecoration(
              borderRadius: radius,
              color: AppColors.ivory,
              border: Border.all(color: accent.withValues(alpha: 0.7), width: 2),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 5, offset: Offset(0, 2))],
            );
      content = Text(
        glyph,
        textDirection: dialect.textDirection,
        style: AppTheme.tile(dialect, g.tile * (dialect.isRtl ? 0.56 : 0.62), color: solved ? Colors.white : AppColors.ink),
      );
      content = TweenAnimationBuilder<double>(
        key: ValueKey('f$c$solved'),
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 380),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: content,
      );
    } else {
      deco = BoxDecoration(
        borderRadius: radius,
        color: targetMode ? const Color(0xFFFFF0C2) : AppColors.tileEmpty,
        border: Border.all(color: targetMode ? AppColors.gold : Colors.white.withValues(alpha: 0.9), width: targetMode ? 2.5 : 1),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 3))],
      );
      content = const SizedBox.shrink();
      if (bird == c) {
        content = _Bobbing(child: BirdIcon(size: g.tile * 0.78));
      } else if (starCells.contains(c)) {
        content = Opacity(opacity: 0.85, child: StarIcon(size: g.tile * 0.5));
      }
    }
    Widget tile = Container(width: r.width, height: r.height, decoration: deco, alignment: Alignment.center, child: content);
    if (flash.contains(c)) {
      tile = TweenAnimationBuilder<double>(
        key: ValueKey('flash${flash.hashCode}$c'),
        tween: Tween(begin: 1, end: 0),
        duration: const Duration(milliseconds: 700),
        builder: (_, v, child) => Stack(
          children: [
            child!,
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: Colors.white.withValues(alpha: 0.75 * v),
                ),
              ),
            ),
          ],
        ),
        child: tile,
      );
    }
    if (targetMode && !isFilled && pulse != null) {
      tile = AnimatedBuilder(
        animation: pulse!,
        builder: (_, child) => Transform.scale(scale: 1 + 0.06 * pulse!.value, child: child),
        child: tile,
      );
    }
    return Positioned(
      left: r.left,
      top: r.top,
      width: r.width,
      height: r.height,
      child: GestureDetector(onTap: onTapCell == null ? null : () => onTapCell!(c), child: tile),
    );
  }
}

class _Bobbing extends StatefulWidget {
  const _Bobbing({required this.child});
  final Widget child;
  @override
  State<_Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<_Bobbing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, -3 * Curves.easeInOut.transform(_c.value)),
      child: Transform.rotate(angle: 0.08 * (_c.value - 0.5), child: child),
    ),
    child: widget.child,
  );
}
