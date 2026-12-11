import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/l10n/strings.dart';
import '../../core/share/screen_share.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../gameplay/widgets/letter_wheel.dart';
import '../gameplay/widgets/word_preview.dart';
import 'challenge.dart';

/// The knowledge challenge: hundreds of steps (quotes, places, history, authors,
/// science). Each answer is spelled on the letter wheel; a short fact follows.
/// Progress is saved after every step, so the player always resumes where they left off.
class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  static const accent = Color(0xFFE0883B);
  final _capture = GlobalKey<ShareCaptureState>();
  final _wheelKey = GlobalKey<LetterWheelState>();

  late final Dialect d = ref.read(dialectProvider);
  late final AudioService audio = ref.read(audioProvider);

  late int _index = ref.read(userProvider).prog(d).challengeAt;
  final Set<int> _shown = {};
  bool _solved = false;
  int _earned = 0;
  bool _milestone = false;
  String _preview = '';
  PreviewMood _mood = PreviewMood.typing;
  int _tick = 0;

  List<String> _lettersFor(ChallengeItem it) {
    final g = [...it.glyphs];
    final rnd = math.Random(it.answer.hashCode ^ it.id.hashCode);
    for (var tries = 0; tries < 6 && g.length > 1; tries++) {
      g.shuffle(rnd);
      if (g.join() != it.answer) break;
    }
    return g;
  }

  void _onChanged(List<String> letters) {
    if (letters.isNotEmpty) audio.letterNote(letters.length);
    setState(() {
      _preview = letters.join();
      _mood = PreviewMood.typing;
    });
  }

  void _onSubmit(ChallengeItem it, List<String> letters) {
    if (_solved || letters.isEmpty) return;
    if (letters.join() == it.answer) {
      _solve(it);
    } else if (letters.length > 1) {
      audio.play(Sfx.invalid);
      audio.haptic(HapticKind.medium);
      setState(() {
        _mood = PreviewMood.invalid;
        _tick++;
      });
    } else {
      setState(() => _preview = '');
    }
  }

  /// Shows the next hidden letter. Each hint lowers this step's reward a little.
  void _hint(ChallengeItem it) {
    if (_solved) return;
    audio.play(Sfx.hint);
    final len = it.glyphs.length;
    final next = List.generate(len, (k) => k).firstWhere((k) => !_shown.contains(k), orElse: () => -1);
    if (next >= 0) _shown.add(next);
    if (_shown.length >= len) {
      _solve(it);
    } else {
      setState(() {});
    }
  }

  void _solve(ChallengeItem it) {
    final reward = math.max(2, Economy.challengeReward - 3 * _shown.length);
    final step = _index + 1;
    final milestone = step % 25 == 0;
    ref.read(userProvider.notifier).update((u) {
      final p = u.prog(d);
      if (p.challengeAt < step) {
        p.challengeAt = step;
        u.stars += reward + (milestone ? Economy.challengeMilestone : 0);
      }
    });
    audio.play(milestone ? Sfx.levelComplete : Sfx.wordSuccess);
    audio.haptic(HapticKind.light);
    setState(() {
      _solved = true;
      _earned = reward;
      _milestone = milestone;
      _preview = it.answer;
      _mood = PreviewMood.success;
      _tick++;
    });
  }

  void _next() {
    audio.play(Sfx.tap);
    _goto(_index + 1);
  }

  /// Opens step [i]. Steps already solved open read-only with their answer and facts.
  void _goto(int i) {
    final items = ref.read(challengeProvider(d)).value ?? const [];
    final at = ref.read(userProvider).prog(d).challengeAt;
    final target = i.clamp(0, math.min(at, items.isEmpty ? 0 : items.length - 1)).toInt();
    setState(() {
      _index = target;
      _solved = target < at;
      _shown.clear();
      _preview = _solved && target < items.length ? items[target].answer : '';
      _mood = _solved ? PreviewMood.success : PreviewMood.typing;
      _earned = 0;
      _milestone = false;
    });
  }

  /// Pick any step already reached with a slider.
  Future<void> _jump(S s, int total) async {
    final at = ref.read(userProvider).prog(d).challengeAt;
    final last = math.min(at, total - 1);
    if (last <= 0) return;
    var v = _index.toDouble();
    final go = await showGamePopup<int>(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) => GamePopup(
          title: s.challenge,
          onClose: () => Navigator.pop(ctx),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.challengeStep(v.round() + 1, total), style: AppText.bodyStrong),
              Directionality(
                textDirection: d.textDirection,
                child: Slider(value: v, min: 0, max: last.toDouble(), divisions: last, activeColor: accent, onChanged: (x) => set(() => v = x)),
              ),
              const SizedBox(height: 6),
              GlossyButton(label: s.open, onTap: () => Navigator.pop(ctx, v.round()), kind: ButtonKind.primary, size: ButtonSize.small, width: 180),
            ],
          ),
        ),
      ),
    );
    if (go != null) _goto(go);
  }

  Future<void> _share() async {
    final s = ref.read(stringsProvider);
    final ok = await _capture.currentState?.share(s.shareChallenge()) ?? false;
    if (ok && mounted) showToast(context, s.captionCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
    final items = ref.watch(challengeProvider(d)).value;
    final total = items?.length ?? 0;
    final it = items != null && _index < total ? items[_index] : null;
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: ShareCapture(
          key: _capture,
          brand: s.shareBrand,
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF4A2A1A), Color(0xFF2A1F2E), Color(0xFF0F1724)],
                    ),
                  ),
                ),
              ),
              if (it?.imageAsset != null)
                Positioned.fill(
                  child: _PictureBackdrop(key: ValueKey(it!.imageAsset), asset: it.imageAsset!),
                ),
              const Positioned.fill(child: IgnorePointer(child: AmbientParticles(count: 12))),
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                      child: Row(
                        children: [
                          RoundButton(
                            icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                            size: 40,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          CurrencyPill(value: u.stars, gem: false),
                          const Spacer(),
                          if (it != null) RoundButton(icon: Icons.ios_share_rounded, size: 40, onTap: _share),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(s.challenge, style: AppTheme.title(d, 22)),
                    if (total > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _NavArrow(
                            icon: d.isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                            onTap: _index > 0 ? () => _goto(_index - 1) : null,
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _jump(s, total),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              child: Text(
                                s.challengeStep(math.min(_index + 1, total), total),
                                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                          ),
                          _NavArrow(
                            icon: d.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                            onTap: _index < math.min(u.prog(d).challengeAt, total - 1) ? () => _goto(_index + 1) : null,
                          ),
                          if (_index < u.prog(d).challengeAt - 1 && u.prog(d).challengeAt < total)
                            IconButton(
                              tooltip: s.backToCurrentStep,
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _goto(u.prog(d).challengeAt),
                              icon: Icon(
                                d.isRtl ? Icons.keyboard_double_arrow_left_rounded : Icons.keyboard_double_arrow_right_rounded,
                                color: AppColors.gold,
                                size: 24,
                              ),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(40, 2, 40, 4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (u.prog(d).challengeAt / total).clamp(0, 1).toDouble(),
                            minHeight: 6,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: items == null
                          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                          : it == null
                          ? _endView(s, total == 0 ? s.challengeEmpty : s.challengeAllDone)
                          : _stepView(s, it),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _endView(S s, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SunMark(size: 80),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTheme.title(d, 22, color: AppColors.gold),
          ),
          const SizedBox(height: 18),
          GlossyButton(label: s.close, width: 200, onTap: () => Navigator.of(context).pop(), kind: ButtonKind.secondary, size: ButtonSize.medium),
        ],
      ),
    ),
  );

  Widget _stepView(S s, ChallengeItem it) {
    final quote = it.cat == 'quote';
    final h = MediaQuery.of(context).size.height;
    return Column(
      children: [
        const SizedBox(height: 4),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: it.imageAsset != null ? AppColors.cream.withValues(alpha: 0.93) : AppColors.cream,
            borderRadius: BorderRadius.circular(AppRadius.card - 4),
            boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CatChip(label: s.challengeCat(it.cat), cat: it.cat),
                        if (it.level.isNotEmpty) ...[const SizedBox(width: 6), _LevelDots(level: it.level, label: _levelLabel(s, it.level))],
                      ],
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: h * 0.22),
                      child: SingleChildScrollView(
                        child: Text(
                          it.prompt,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: d.fontFamily,
                            color: AppColors.brown,
                            fontSize: quote ? 18 : 17,
                            height: 1.45,
                            fontWeight: FontWeight.w700,
                            fontStyle: quote && !d.isRtl ? FontStyle.italic : FontStyle.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _AnswerTiles(glyphs: it.glyphs, solved: _solved, shown: _shown, dialect: d),
        Expanded(child: _solved ? _factView(s, it) : _wheelView(s, it)),
      ],
    );
  }

  Widget _wheelView(S s, ChallengeItem it) => Column(
    children: [
      SizedBox(
        height: 44,
        child: Center(
          child: WordPreview(text: _preview, mood: _mood, dialect: d, accent: accent, tick: _tick),
        ),
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) {
            const btn = 50.0;
            // as big as fits while the corner buttons stay outside the circle
            final size = fitWheelSize(box.biggest, btn: btn, max: 340);
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(width: box.maxWidth, height: box.maxHeight),
                LetterWheel(
                  key: _wheelKey,
                  letters: _lettersFor(it),
                  dialect: d,
                  size: size,
                  accent: accent,
                  enabled: !_solved,
                  onChanged: _onChanged,
                  onSubmit: (l) => _onSubmit(it, l),
                  onShuffle: () {
                    audio.play(Sfx.shuffle);
                    _wheelKey.currentState?.shuffle();
                  },
                ),
                PositionedDirectional(
                  end: 4,
                  bottom: box.maxHeight * 0.04,
                  child: RoundButton(icon: Icons.lightbulb_rounded, iconColor: AppColors.gold, size: btn, onTap: () => _hint(it)),
                ),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _factView(S s, ChallengeItem it) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (_, v, child) => Opacity(
      opacity: v.clamp(0, 1),
      child: Transform.translate(offset: Offset(0, 30 * (1 - v)), child: child),
    ),
    child: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: Column(
              children: [
                if (_earned > 0 || _milestone)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const StarIcon(size: 20),
                      const SizedBox(width: 5),
                      Text('+${KurdishText.number(_earned + (_milestone ? Economy.challengeMilestone : 0), d)}', style: AppTheme.title(d, 18)),
                    ],
                  ),
                if (_milestone) ...[const SizedBox(height: 4), Text(s.challengeMilestone(_index + 1), style: AppTheme.title(d, 16, color: AppColors.gold))],
                if (it.fact.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(AppRadius.card - 6),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      children: [
                        Text(s.didYouKnow, style: AppTheme.title(d, 16, color: AppColors.gold)),
                        const SizedBox(height: 4),
                        Text(
                          it.fact,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 15, height: 1.4, fontWeight: FontWeight.w600),
                        ),
                        if (it.info.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(height: 1, width: 60, color: Colors.white24),
                          const SizedBox(height: 8),
                          Text(
                            it.info,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontFamily: d.fontFamily,
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 14,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 14),
          child: GlossyButton(
            label: s.nextStep,
            icon: d.isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
            width: 240,
            pulse: true,
            onTap: _next,
            kind: ButtonKind.primary,
            size: ButtonSize.medium,
          ),
        ),
      ],
    ),
  );
}

String _levelLabel(S s, String l) => switch (l) {
  'hard' => s.challengeHard,
  'medium' => s.challengeMedium,
  _ => s.challengeEasy,
};

/// Difficulty: one, two or three dots with a word.
class _LevelDots extends StatelessWidget {
  const _LevelDots({required this.level, required this.label});
  final String level;
  final String label;

  @override
  Widget build(BuildContext context) {
    final n = switch (level) {
      'hard' => 3,
      'medium' => 2,
      _ => 1,
    };
    const c = Color(0xFF8A6A4A);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: i < n ? c : c.withValues(alpha: 0.25)),
          ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _CatChip extends StatelessWidget {
  const _CatChip({required this.label, required this.cat});
  final String label;
  final String cat;

  static IconData iconFor(String c) => switch (c) {
    'place' => Icons.place_rounded,
    'history' => Icons.history_edu_rounded,
    'person' => Icons.person_rounded,
    'author' => Icons.edit_note_rounded,
    'book' => Icons.menu_book_rounded,
    'science' => Icons.science_rounded,
    'nature' => Icons.park_rounded,
    'quote' => Icons.format_quote_rounded,
    'space' => Icons.public_rounded,
    'body' => Icons.favorite_rounded,
    'tech' => Icons.lightbulb_rounded,
    'geo' => Icons.flag_rounded,
    'food' => Icons.restaurant_rounded,
    'mind' => Icons.psychology_rounded,
    _ => Icons.auto_awesome_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: const Color(0x22E0883B), borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(iconFor(cat), size: 16, color: const Color(0xFFB8621E)),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Color(0xFFB8621E), fontSize: 13.5, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

/// The answer as a row of tiles: empty until found, hinted letters shown.
class _AnswerTiles extends StatelessWidget {
  const _AnswerTiles({required this.glyphs, required this.solved, required this.shown, required this.dialect});
  final List<String> glyphs;
  final bool solved;
  final Set<int> shown;
  final Dialect dialect;

  @override
  Widget build(BuildContext context) {
    final tile = math.min(42.0, (MediaQuery.of(context).size.width - 40) / glyphs.length - 4);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var k = 0; k < glyphs.length; k++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            width: tile,
            height: tile,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: solved
                  ? AppColors.cream
                  : shown.contains(k)
                  ? const Color(0xFFFFE7B0)
                  : Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(tile * 0.2),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: solved || shown.contains(k)
                ? Text(
                    glyphs[k],
                    style: TextStyle(fontFamily: dialect.fontFamily, color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: tile * 0.56, height: 1.1),
                  )
                : null,
          ),
      ],
    );
  }
}

/// The step's picture behind the top of the screen: the band of the painting that holds the
/// place itself (the paintings keep sky at the top), fading into the night colour below so
/// the card, wheel and text stay easy to read.
class _PictureBackdrop extends StatelessWidget {
  const _PictureBackdrop({super.key, required this.asset});
  final String asset;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: box.maxHeight * 0.5,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.62, 1],
                colors: [Colors.white, Colors.white, Colors.transparent],
              ).createShader(r),
              child: Image.asset(asset, fit: BoxFit.cover, alignment: const Alignment(0, 0.3), errorBuilder: (_, _, _) => const SizedBox()),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.16, 0.3],
                  colors: [Color(0x8C140E14), Color(0x0D140E14), Color(0x00140E14)],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    visualDensity: VisualDensity.compact,
    onPressed: onTap,
    icon: Icon(icon, color: onTap == null ? Colors.white24 : Colors.white, size: 26),
  );
}
