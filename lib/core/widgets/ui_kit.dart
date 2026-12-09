import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/providers.dart';
import '../audio/audio_service.dart';
import '../l10n/kurdish_text.dart';
import '../theme/app_theme.dart';
import 'game_icons.dart';

/// Tactile press-scale wrapper with tap sound.
class Pressable extends ConsumerStatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.94, this.sound = true});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool sound;
  @override
  ConsumerState<Pressable> createState() => _PressableState();
}

class _PressableState extends ConsumerState<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: enabled
          ? () {
              final a = ref.read(audioProvider);
              if (widget.sound) a.play(Sfx.tap, volume: 0.6);
              a.haptic();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(scale: _down ? widget.scale : 1, duration: const Duration(milliseconds: 80), child: widget.child),
    );
  }
}

/// What a button does decides its colour, the same everywhere in the app.
enum ButtonKind {
  primary(AppColors.emerald, AppColors.emeraldDeep), // go on, play, claim, confirm
  secondary(AppColors.sky, AppColors.skyDeep), // share, contact, alternative actions
  purchase(AppColors.gold, AppColors.goldDeep), // only for spending money
  danger(AppColors.ruby, AppColors.rubyDeep), // destructive (reset progress)
  neutral(Color(0xFF9E9E9E), Color(0xFF616161)); // cancel / no

  const ButtonKind(this.color, this.deep);
  final Color color;
  final Color deep;
}

/// The only button sizes in the app (height, label size).
enum ButtonSize {
  hero(62, 26), // the home screen's play button
  large(56, 21), // main action of a full screen
  medium(50, 18), // actions in popups and sheets
  small(42, 16); // inline actions (settings confirmations, store rows)

  const ButtonSize(this.height, this.fontSize);
  final double height;
  final double fontSize;
}

/// Glossy pill button with a 3D lip. Colour and size come only from [kind] and [size],
/// so buttons look the same across the app.
class GlossyButton extends StatefulWidget {
  const GlossyButton({
    super.key,
    required this.label,
    this.onTap,
    this.kind = ButtonKind.primary,
    this.size = ButtonSize.large,
    this.width,
    this.icon,
    this.pulse = false,
    this.trailing,
  });
  final String label;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final ButtonSize size;
  final double? width;
  final IconData? icon;
  final bool pulse;
  final Widget? trailing;

  @override
  State<GlossyButton> createState() => _GlossyButtonState();
}

class _GlossyButtonState extends State<GlossyButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _c.repeat(reverse: true, count: 6); // a few pulses, then rest (saves battery)
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final color = disabled ? Colors.grey.shade500 : widget.kind.color;
    final deep = disabled ? Colors.grey.shade700 : widget.kind.deep;
    final dir = Directionality.of(context);
    final height = widget.size.height;
    final fontSize = widget.size.fontSize;
    Widget btn = Container(
      width: widget.width,
      height: height,
      padding: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: deep,
        borderRadius: BorderRadius.circular(height),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(color, Colors.white, 0.28)!, color]),
        ),
        child: Stack(
          children: [
            Positioned(
              left: height * 0.35,
              right: height * 0.35,
              top: 4,
              height: height * 0.32,
              child: DecoratedBox(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(height), color: Colors.white.withValues(alpha: 0.22)),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: dir,
                  children: [
                    if (widget.icon != null) ...[Icon(widget.icon, color: Colors.white, size: fontSize * 1.1), const SizedBox(width: 8)],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: [Shadow(color: deep, offset: const Offset(0, 2), blurRadius: 0)],
                          ),
                        ),
                      ),
                    ),
                    if (widget.trailing != null) ...[const SizedBox(width: 8), widget.trailing!],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.pulse && !disabled) {
      btn = AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(scale: 1 + 0.035 * Curves.easeInOut.transform(_c.value), child: child),
        child: btn,
      );
    }
    return Pressable(onTap: widget.onTap, child: btn);
  }
}

/// Circular frosted icon button with optional count badge / price tag.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 48,
    this.badge,
    this.badgeColor = AppColors.ruby,
    this.iconColor = Colors.white,
    this.child,
    this.bottomTag,
    this.dot = false,
    this.glow = false,
    this.label,
  });
  final IconData? icon;

  /// Spoken by screen readers (icon-only buttons have no text of their own).
  final String? label;
  final VoidCallback? onTap;
  final double size;
  final String? badge;
  final Color badgeColor;
  final Color iconColor;
  final Widget? child;
  final Widget? bottomTag;
  final bool dot;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: size + 12,
          height: size + (bottomTag != null ? 18 : 8),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 4,
                // No live backdrop blur: it had to be recomputed for every button on every frame
                // (the main cost of the idle home screen). A darker see-through fill reads the same.
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: glow ? 0.9 : 0.35),
                      width: glow ? 2.5 : 1.5,
                    ),
                    gradient: const RadialGradient(colors: [Color(0x66404B5C), Color(0x99101828)], center: Alignment(-0.3, -0.5)),
                  ),
                  alignment: Alignment.center,
                  child: child ?? Icon(icon, color: iconColor, size: size * 0.52),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      badge!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2),
                    ),
                  ),
                ),
              if (dot)
                Positioned(
                  top: 3,
                  right: 5,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.ruby,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              if (bottomTag != null) Positioned(bottom: 0, child: bottomTag!),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small price tag shown under booster buttons.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.text, this.gem = false});
  final String text;
  final bool gem;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(color: const Color(0xCC0F1724), borderRadius: BorderRadius.circular(10)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        gem ? const GemIcon(size: 12) : const StarIcon(size: 12),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      ],
    ),
  );
}

/// Animated rolling number.
class RollingNumber extends StatelessWidget {
  const RollingNumber({super.key, required this.value, required this.style});
  final int value;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final d = ref.watch(dialectProvider);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: value.toDouble()),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Text(KurdishText.number(v.round(), d), style: style),
        );
      },
    );
  }
}

/// Currency pill: icon + count + optional plus.
class CurrencyPill extends StatelessWidget {
  const CurrencyPill({super.key, required this.value, required this.gem, this.onTap, this.pillKey});
  final int value;
  final bool gem;
  final VoidCallback? onTap;
  final GlobalKey? pillKey;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        key: pillKey,
        height: 34,
        padding: const EdgeInsetsDirectional.only(start: 4, end: 6),
        decoration: BoxDecoration(
          color: const Color(0x99101828),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            gem ? const GemIcon(size: 26) : const StarIcon(size: 26),
            const SizedBox(width: 6),
            RollingNumber(
              value: value,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(color: AppColors.emerald, shape: BoxShape.circle),
                child: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rounded progress bar with an icon at the end (chest / postcard).
class FancyProgress extends StatelessWidget {
  const FancyProgress({super.key, required this.value, required this.max, this.trailing, this.label, this.color = AppColors.emerald, this.width = 230});
  final int value;
  final int max;
  final Widget? trailing;
  final String? label;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final f = max == 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Consumer(
      builder: (context, ref, _) {
        final d = ref.watch(dialectProvider);
        return SizedBox(
          width: width + 30,
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: AlignmentDirectional.centerStart,
            children: [
              Container(
                width: width,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xAA0B1220),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: f),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => FractionallySizedBox(
                        widthFactor: v,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color.lerp(color, Colors.white, 0.35)!, color],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: width,
                child: Center(
                  child: Text(
                    label ?? '${KurdishText.number(value, d)}/${KurdishText.number(max, d)}',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white, shadows: [Shadow(blurRadius: 3)]),
                  ),
                ),
              ),
              if (trailing != null) PositionedDirectional(start: width - 16, top: -4, child: trailing!),
            ],
          ),
        );
      },
    );
  }
}

/// Cream popup card in the game's style; use with [showGamePopup].
class GamePopup extends StatelessWidget {
  const GamePopup({super.key, required this.title, required this.child, this.onClose, this.header, this.width = 340});
  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final Widget? header;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: width,
          // never taller than the screen; long content scrolls inside the card
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical - 40),
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.creamDeep, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 30, offset: Offset(0, 12))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KilimStrip(height: 9),
                ?header,
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Row(
                    children: [
                      const SizedBox(width: 32),
                      Expanded(
                        child: Text(title, textAlign: TextAlign.center, style: AppText.popupTitle),
                      ),
                      SizedBox(
                        width: 32,
                        child: onClose == null
                            ? null
                            : Pressable(
                                onTap: onClose,
                                child: const Icon(Icons.close_rounded, color: AppColors.brownSoft, size: 28),
                              ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 18), child: child),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showGamePopup<T>(BuildContext context, WidgetBuilder builder, {bool dismissible = true}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'popup',
    barrierColor: const Color(0xB3000000),
    transitionDuration: const Duration(milliseconds: 320),
    // A Material ancestor gives popup text the app's text style; without it Flutter
    // falls back to its red, yellow-underlined "missing Material" debug style.
    pageBuilder: (ctx, _, __) => Material(type: MaterialType.transparency, child: builder(ctx)),
    transitionBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(c), child: child),
      );
    },
  );
}

/// Tooltip-like coach card (tutorial).
class CoachCard extends StatelessWidget {
  const CoachCard({super.key, required this.text, this.onGotIt, this.gotItLabel});
  final String text;
  final VoidCallback? onGotIt;
  final String? gotItLabel;
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.brown, fontSize: 17, fontWeight: FontWeight.w700, height: 1.35),
          ),
          if (onGotIt != null) ...[
            const SizedBox(height: 10),
            Pressable(
              onTap: onGotIt,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE7A6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.goldDeep, width: 1.5),
                ),
                child: Text(
                  gotItLabel ?? 'OK',
                  style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 17),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full-bleed phase artwork with slow Ken Burns drift and optional darkening.
class PhaseBackdrop extends StatefulWidget {
  // drift is off by default: a full-screen image moving every frame keeps the phone redrawing
  // (and re-blurring the frosted buttons) 60-120 times a second, which drains the battery.
  const PhaseBackdrop({super.key, required this.asset, this.dim = 0.0, this.accent = const Color(0xFF2C6E63), this.drift = false, this.blur = 0});
  final String asset;

  /// Gaussian blur sigma; used behind the puzzle so scenery never reads as tiles.
  final double blur;
  final double dim;
  final Color accent;
  final bool drift;
  @override
  State<PhaseBackdrop> createState() => _PhaseBackdropState();
}

class _PhaseBackdropState extends State<PhaseBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24));

  @override
  void initState() {
    super.initState();
    if (widget.drift) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(widget.accent, Colors.black, 0.55)!, widget.accent, Color.lerp(widget.accent, Colors.black, 0.7)!],
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 700),
          child: AnimatedBuilder(
            key: ValueKey(widget.asset),
            animation: _c,
            builder: (_, child) {
              final t = Curves.easeInOut.transform(_c.value);
              return Transform.scale(scale: 1.0 + 0.06 * t, alignment: Alignment(0.2 - 0.4 * t, 0.1), child: child);
            },
            child: ImageFiltered(
              enabled: widget.blur > 0,
              imageFilter: ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur, tileMode: TileMode.clamp),
              child: Image.asset(
                widget.asset,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, __, ___) => fallback,
              ),
            ),
          ),
        ),
        if (widget.dim > 0)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: widget.dim * 0.9),
                  Colors.black.withValues(alpha: widget.dim * 0.35),
                  Colors.black.withValues(alpha: widget.dim),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One shared slow clock (10 ticks a second) for all decorative motion (motes, the logo sun),
/// so they redraw together instead of each on its own timer. Runs only while something listens.
class AmbientClock extends ChangeNotifier {
  AmbientClock._();
  static final instance = AmbientClock._();
  static const fps = 10;
  Timer? _timer;
  int tick = 0;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(const Duration(milliseconds: 1000 ~/ fps), (_) {
      tick++;
      notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  // ignore: must_call_super
  void dispose() {} // app-wide singleton, never disposed
}

/// Floating golden motes over backgrounds.
class AmbientParticles extends StatefulWidget {
  const AmbientParticles({super.key, this.count = 26, this.color = const Color(0xFFFFE8A8)});
  final int count;
  final Color color;
  @override
  State<AmbientParticles> createState() => _AmbientParticlesState();
}

class _AmbientParticlesState extends State<AmbientParticles> {
  // The motes drift slowly (30 s loop), so ~12 updates a second look the same as 60-120
  // and cost a fraction of the battery. Updates pause while the screen is covered.
  static const _period = Duration(seconds: 30);
  final _t = ValueNotifier<double>(0);
  final _rnd = math.Random(4);
  late final List<List<double>> _p = List.generate(widget.count, (_) => [_rnd.nextDouble(), _rnd.nextDouble(), _rnd.nextDouble(), _rnd.nextDouble()]);

  void _onTick() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;
    _t.value = (_t.value + 1 / (_period.inMilliseconds / (1000 / AmbientClock.fps))) % 1.0;
  }

  @override
  void initState() {
    super.initState();
    AmbientClock.instance.addListener(_onTick);
  }

  @override
  void dispose() {
    AmbientClock.instance.removeListener(_onTick);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: _t,
        builder: (_, t, __) => CustomPaint(size: Size.infinite, painter: _MotesPainter(_p, t, widget.color)),
      ),
    ),
  );
}

class _MotesPainter extends CustomPainter {
  _MotesPainter(this.p, this.t, this.color);
  final List<List<double>> p;
  final double t;
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    for (final q in p) {
      final y = (q[1] - t * (0.3 + q[2] * 0.5)) % 1.0;
      final x = q[0] + math.sin((t * 6 + q[3] * 6) * math.pi) * 0.02;
      final a = (math.sin((t * 10 + q[2] * 7) * math.pi) * 0.5 + 0.5) * 0.7;
      canvas.drawCircle(
        Offset(x * s.width, y * s.height),
        1.2 + q[2] * 2.2,
        Paint()
          ..color = color.withValues(alpha: a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MotesPainter old) => old.t != t;
}

/// Brief floating message.
void showToast(BuildContext context, String text, {Color color = const Color(0xE6101828)}) {
  final overlay = Overlay.of(context);
  late OverlayEntry e;
  e = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 70,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 260),
          builder: (_, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, -12 * (1 - v)), child: child),
          ),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(e);
  Future.delayed(const Duration(milliseconds: 1700), e.remove);
}
