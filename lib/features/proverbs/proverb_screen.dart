import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/share/screen_share.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../gameplay/widgets/letter_wheel.dart';
import '../gameplay/widgets/word_preview.dart';
import '../store/store_screen.dart';
import 'proverb.dart';

/// Daily proverb puzzle: a riddle-style clue, the proverb as rows of empty
/// tiles, and a letter wheel holding the letters of the selected word.
///
/// Pops with `true` when the player taps "continue the game".
class ProverbScreen extends ConsumerStatefulWidget {
  const ProverbScreen({super.key, required this.proverb, required this.day, required this.slot, required this.reward, this.title});
  final Proverb proverb;

  /// Calendar day (yyyy-mm-dd) and its slot: which of that day's proverbs this is.
  final String day;
  final int slot;
  final int reward;

  /// Shown instead of "proverb of the day" (e.g. for an earlier day).
  final String? title;

  @override
  ConsumerState<ProverbScreen> createState() => _ProverbScreenState();
}

class _ProverbScreenState extends ConsumerState<ProverbScreen> {
  static const accent = Color(0xFFE0A030);
  final _capture = GlobalKey<ShareCaptureState>();
  final _wheelKey = GlobalKey<LetterWheelState>();

  late final Dialect d = ref.read(dialectProvider);
  late final AudioService audio = ref.read(audioProvider);
  Proverb get p => widget.proverb;

  final Set<int> _solved = {};
  final Map<int, Set<int>> _revealed = {};
  int _active = 0;
  bool _done = false;
  bool _earned = false;
  String _preview = '';
  PreviewMood _mood = PreviewMood.typing;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    if (ref.read(userProvider).prog(d).proverbsSolved.contains(proverbKey(widget.day, widget.slot))) {
      _solved.addAll(List.generate(p.words.length, (i) => i));
      _done = true;
    } else {
      // Little words (و, لە, ji, bi…) start filled in.
      for (var i = 0; i < p.words.length; i++) {
        if (p.glyphs[i].length <= 2) _solved.add(i);
      }
      _active = _nextUnsolved(-1);
      if (_active < 0) _finish();
    }
  }

  int _nextUnsolved(int from) {
    for (var k = 1; k <= p.words.length; k++) {
      final i = (from + k) % p.words.length;
      if (!_solved.contains(i)) return i;
    }
    return -1;
  }

  /// The selected word's letters, in a fixed shuffled order (never spelling the word).
  List<String> get _wheelLetters {
    if (_active < 0) return const [];
    final g = [...p.glyphs[_active]];
    final rnd = math.Random(p.text.hashCode ^ _active);
    for (var tries = 0; tries < 6; tries++) {
      g.shuffle(rnd);
      if (g.join() != p.words[_active]) break;
    }
    return g;
  }

  void _select(int i) {
    if (_done || _solved.contains(i) || i == _active) return;
    audio.play(Sfx.tap);
    setState(() {
      _active = i;
      _preview = '';
      _mood = PreviewMood.typing;
    });
  }

  void _onChanged(List<String> letters) {
    if (letters.isNotEmpty) audio.letterNote(letters.length);
    setState(() {
      _preview = letters.join();
      _mood = PreviewMood.typing;
    });
  }

  void _onSubmit(List<String> letters) {
    if (_active < 0 || letters.isEmpty) return;
    final w = letters.join();
    if (w == p.words[_active]) {
      _solve(_active);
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

  void _solve(int i) {
    audio.play(Sfx.wordSuccess);
    audio.haptic(HapticKind.light);
    setState(() {
      _solved.add(i);
      _preview = p.words[i];
      _mood = PreviewMood.success;
      _tick++;
      _active = _nextUnsolved(i);
    });
    if (_active < 0) _finish();
  }

  void _hint() {
    if (_done || _active < 0) return;
    final u = ref.read(userProvider);
    final n = ref.read(userProvider.notifier);
    final cost = Economy.hintCost(1);
    if (u.hints > 0) {
      n.update((u) => u.hints -= 1);
    } else if (!n.spendStars(cost)) {
      showToast(context, ref.read(stringsProvider).notEnoughStars);
      showStore(context);
      return;
    }
    audio.play(Sfx.hint);
    final shown = _revealed.putIfAbsent(_active, () => {});
    final len = p.glyphs[_active].length;
    final next = List.generate(len, (k) => k).firstWhere((k) => !shown.contains(k), orElse: () => -1);
    if (next >= 0) shown.add(next);
    if (shown.length >= len) {
      _solve(_active);
    } else {
      setState(() {});
    }
  }

  void _finish() {
    final key = proverbKey(widget.day, widget.slot);
    final already = ref.read(userProvider).prog(d).proverbsSolved.contains(key);
    if (!already) {
      ref.read(userProvider.notifier).update((u) {
        u.prog(d).proverbsSolved.add(key);
        // streaks count days played on the day itself
        if (widget.day == dayKey(DateTime.now())) u.prog(d).dailyDates.add(widget.day);
        u.stars += widget.reward;
      });
      _earned = true;
    }
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      audio.play(Sfx.levelComplete);
      setState(() => _done = true);
    });
  }

  Future<void> _share(String caption) async {
    final s = ref.read(stringsProvider);
    final ok = await _capture.currentState?.share(caption) ?? false;
    if (ok && mounted) showToast(context, s.captionCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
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
                      colors: [Color(0xFF3A1E4F), Color(0xFF1B2638), Color(0xFF0F1724)],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(child: IgnorePointer(child: AmbientParticles(count: 18))),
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
                          CurrencyPill(value: u.stars, gem: false, onTap: () => showStore(context)),
                          const Spacer(),
                          if (!_done) _AskButton(label: s.askFriends, onTap: () => _share(s.shareStuckProverb)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.title ?? s.dailyPuzzle, style: AppTheme.title(d, 24)),
                    const SizedBox(height: 8),
                    _ClueCard(label: s.proverbClue, clue: p.clue, help: s.proverbHowTo),
                    Expanded(
                      flex: 40,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                        child: _Board(proverb: p, dialect: d, solved: _solved, revealed: _revealed, active: _done ? -1 : _active, onTap: _select),
                      ),
                    ),
                    SizedBox(
                      height: 48,
                      child: Center(
                        child: WordPreview(text: _preview, mood: _mood, dialect: d, accent: accent, tick: _tick),
                      ),
                    ),
                    Expanded(flex: 44, child: _wheelArea(u.hints)),
                  ],
                ),
              ),
              if (_done)
                Positioned.fill(
                  child: _SolvedView(
                    proverb: p,
                    earned: _earned,
                    reward: widget.reward,
                    onShare: () => _share(s.shareSolvedProverb(p.text)),
                    onContinue: () => Navigator.of(context).pop(true),
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wheelArea(int hints) {
    return LayoutBuilder(
      builder: (context, box) {
        const btn = 50.0;
        // as big as fits while the corner buttons stay outside the circle
        final size = fitWheelSize(box.biggest, btn: btn);
        return SizedBox(
          width: box.maxWidth,
          height: box.maxHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_active >= 0)
                LetterWheel(
                  key: _wheelKey,
                  letters: _wheelLetters,
                  dialect: d,
                  size: size,
                  accent: accent,
                  enabled: !_done,
                  onChanged: _onChanged,
                  onSubmit: _onSubmit,
                  onShuffle: () {
                    audio.play(Sfx.shuffle);
                    _wheelKey.currentState?.shuffle();
                  },
                ),
              PositionedDirectional(
                end: 4,
                bottom: box.maxHeight * 0.04,
                child: RoundButton(
                  icon: Icons.lightbulb_rounded,
                  iconColor: AppColors.gold,
                  size: btn,
                  badge: hints > 0 ? KurdishText.number(hints, d) : null,
                  badgeColor: AppColors.emerald,
                  bottomTag: hints > 0 ? null : PriceTag(text: KurdishText.number(Economy.hintCost(1), d)),
                  onTap: _hint,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AskButton extends StatelessWidget {
  const _AskButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.sky, AppColors.skyDeep]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ios_share_rounded, size: 18, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClueCard extends StatelessWidget {
  const _ClueCard({required this.label, required this.clue, required this.help});
  final String label;
  final String clue;
  final String help;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
        border: const BorderDirectional(start: BorderSide(color: AppColors.gold, width: 5)),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_alt_rounded, color: AppColors.goldDeep, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: AppColors.goldDeep, fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            clue,
            style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 16, height: 1.45),
          ),
          const SizedBox(height: 4),
          Text(help, style: const TextStyle(color: AppColors.brownSoft, fontSize: 12.5, height: 1.4)),
        ],
      ),
    );
  }
}

/// The proverb as word groups of tiles, wrapping like a line of text.
class _Board extends StatelessWidget {
  const _Board({required this.proverb, required this.dialect, required this.solved, required this.revealed, required this.active, required this.onTap});
  final Proverb proverb;
  final Dialect dialect;
  final Set<int> solved;
  final Map<int, Set<int>> revealed;
  final int active;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Largest tile size whose wrapped lines still fit the box.
        var tile = 40.0;
        for (; tile > 16; tile -= 1) {
          final gap = tile * 0.55;
          var lines = 1;
          var x = 0.0;
          var fits = true;
          for (final g in proverb.glyphs) {
            final w = g.length * (tile + 3) + 10;
            if (w > box.maxWidth) {
              fits = false;
              break;
            }
            if (x > 0 && x + gap + w > box.maxWidth) {
              lines++;
              x = w;
            } else {
              x += (x > 0 ? gap : 0) + w;
            }
          }
          if (fits && lines * (tile + 12) + (lines - 1) * 12 <= box.maxHeight) break;
        }
        return Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center,
            spacing: tile * 0.55,
            runSpacing: 12,
            children: [
              for (var i = 0; i < proverb.words.length; i++)
                GestureDetector(
                  onTap: () => onTap(i),
                  child: AnimatedScale(
                    scale: i == active ? 1.06 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: i == active ? AppColors.gold : Colors.transparent, width: 2),
                        boxShadow: i == active ? const [BoxShadow(color: Color(0x88F5B83D), blurRadius: 12)] : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var k = 0; k < proverb.glyphs[i].length; k++)
                            _Tile(
                              size: tile,
                              letter: proverb.glyphs[i][k],
                              state: solved.contains(i)
                                  ? _TileState.solved
                                  : (revealed[i]?.contains(k) ?? false)
                                  ? _TileState.hinted
                                  : (i == active ? _TileState.active : _TileState.empty),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

enum _TileState { empty, active, hinted, solved }

class _Tile extends StatelessWidget {
  const _Tile({required this.size, required this.letter, required this.state});
  final double size;
  final String letter;
  final _TileState state;
  @override
  Widget build(BuildContext context) {
    final show = state == _TileState.solved || state == _TileState.hinted;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: switch (state) {
          _TileState.solved => AppColors.cream,
          _TileState.hinted => const Color(0xFFFFE7B0),
          _TileState.active => Colors.white.withValues(alpha: 0.28),
          _TileState.empty => Colors.white.withValues(alpha: 0.14),
        },
        borderRadius: BorderRadius.circular(size * 0.2),
        border: Border.all(color: state == _TileState.hinted ? AppColors.gold : Colors.white.withValues(alpha: 0.25), width: 1.5),
      ),
      child: show
          ? Text(
              letter,
              style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: size * 0.56, height: 1.1),
            )
          : null,
    );
  }
}

/// Shown when the proverb is complete: the proverb in full, the reward and a share button.
class _SolvedView extends ConsumerWidget {
  const _SolvedView({required this.proverb, required this.earned, required this.reward, required this.onShare, required this.onContinue, required this.onBack});
  final Proverb proverb;
  final bool earned;
  final int reward;
  final VoidCallback onShare;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.scale(scale: 0.85 + 0.15 * v, child: child),
      ),
      child: Container(
        color: const Color(0xEB0F1724),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SunMark(size: 74),
            const SizedBox(height: 10),
            Text(
              s.proverbSolved,
              textAlign: TextAlign.center,
              style: AppTheme.title(d, 24, color: AppColors.gold),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 8))],
              ),
              child: Column(
                children: [
                  const KilimStrip(height: 8),
                  const SizedBox(height: 12),
                  Text(
                    '«${proverb.text}»',
                    textAlign: TextAlign.center,
                    style: AppTheme.title(d, 24, color: AppColors.brown),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    proverb.clue,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.brownSoft, fontSize: 15, height: 1.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  const KilimStrip(height: 8),
                ],
              ),
            ),
            if (earned) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StarIcon(size: 30),
                  const SizedBox(width: 6),
                  Text('+${KurdishText.number(reward, d)}', style: AppTheme.title(d, 24)),
                ],
              ),
            ],
            const SizedBox(height: 18),
            GlossyButton(
              label: s.continueGame,
              icon: Icons.play_arrow_rounded,
              width: 260,
              pulse: true,
              onTap: onContinue,
              kind: ButtonKind.primary,
              size: ButtonSize.medium,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlossyButton(label: s.share, icon: Icons.ios_share_rounded, width: 125, onTap: onShare, kind: ButtonKind.secondary, size: ButtonSize.small),
                const SizedBox(width: 10),
                GlossyButton(
                  label: s.moreProverbs,
                  icon: Icons.calendar_month_rounded,
                  width: 125,
                  onTap: onBack,
                  kind: ButtonKind.neutral,
                  size: ButtonSize.small,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
