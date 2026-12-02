import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/dialect.dart';
import '../../../core/theme/app_theme.dart';

enum PreviewMood { typing, success, already, bonus, invalid }

/// Floating pill above the wheel showing the word being swiped (connected
/// Sorani shaping, uppercase Kurmanji). Shakes on invalid words.
class WordPreview extends StatefulWidget {
  const WordPreview({super.key, required this.text, required this.mood, required this.dialect, required this.accent, required this.tick});
  final String text;
  final PreviewMood mood;
  final Dialect dialect;
  final Color accent;

  /// Changes whenever a new result should replay its animation.
  final int tick;

  @override
  State<WordPreview> createState() => _WordPreviewState();
}

class _WordPreviewState extends State<WordPreview> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(covariant WordPreview old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick && widget.mood != PreviewMood.typing) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (widget.mood) {
      PreviewMood.typing => widget.accent,
      PreviewMood.success => AppColors.emerald,
      PreviewMood.already => AppColors.gold,
      PreviewMood.bonus => AppColors.purple,
      PreviewMood.invalid => AppColors.ruby,
    };
    final visible = widget.text.isNotEmpty;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        double dx = 0, scale = 1, opacity = 1;
        final t = _c.value;
        if (widget.mood == PreviewMood.invalid) {
          dx = math.sin(t * math.pi * 6) * 9 * (1 - t);
          opacity = t > 0.7 ? (1 - t) / 0.3 : 1;
        } else if (widget.mood == PreviewMood.already) {
          scale = 1 + 0.12 * math.sin(t * math.pi);
          opacity = t > 0.75 ? (1 - t) / 0.25 : 1;
        } else if (widget.mood != PreviewMood.typing) {
          scale = 1 + 0.1 * math.sin(t * math.pi);
          opacity = t > 0.5 ? math.max(0, (1 - t) / 0.5) : 1;
        }
        if (_c.isCompleted && widget.mood != PreviewMood.typing) opacity = 0;
        return Opacity(
          opacity: visible ? opacity.clamp(0.0, 1.0) : 0,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 14)],
          border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
        ),
        child: Text(
          widget.text,
          textDirection: widget.dialect.textDirection,
          style: AppTheme.tile(widget.dialect, 26, color: Colors.white).copyWith(letterSpacing: widget.dialect.isRtl ? 0 : 3),
        ),
      ),
    );
  }
}
