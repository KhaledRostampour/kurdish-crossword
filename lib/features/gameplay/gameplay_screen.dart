import 'dart:async';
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
import '../../data/content_repository.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../glossary/word_info_sheet.dart';
import '../journey/cultural_info_sheet.dart';
import '../journey/phase_screens.dart';
import '../settings/settings_sheet.dart';
import '../skills/life_skill.dart';
import '../skills/life_skill_screen.dart';
import '../sponsor/ad_arbitrator.dart';
import '../store/store_screen.dart';
import 'bonus_words_sheet.dart';
import 'game_session.dart';
import 'level_complete_view.dart';
import 'level_flow.dart';
import 'widgets/crossword_grid.dart';
import 'widgets/letter_wheel.dart';
import 'widgets/word_preview.dart';

/// The hero screen: crossword grid, letter wheel, boosters.
class GameplayScreen extends ConsumerStatefulWidget {
  const GameplayScreen({super.key, required this.content, required this.levelNumber, this.daily = false});
  final Content content;
  final int levelNumber;
  final bool daily;

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _Flight {
  _Flight(this.glyph, this.from, this.to, this.delay, this.color);
  final String glyph;
  final Offset from;
  final Rect to;
  final double delay; // 0..1 of controller
  final Color color;
}

class _StarFlight {
  _StarFlight(this.from, this.to, this.delay, this.gem);
  final Offset from;
  final Offset to;
  final double delay;
  final bool gem;
}

class _GameplayScreenState extends ConsumerState<GameplayScreen> with TickerProviderStateMixin {
  late Level _level;
  late GameSession _s;
  late int _levelNumber = widget.levelNumber;

  final _stackKey = GlobalKey();
  final _gridKey = GlobalKey();
  final _pillKey = GlobalKey();
  final _starPillKey = GlobalKey();
  final _jarKey = GlobalKey();
  final _hintKey = GlobalKey();
  final _hammerKey = GlobalKey();
  final _wheelKey = GlobalKey<LetterWheelState>();

  String _preview = '';
  PreviewMood _mood = PreviewMood.typing;
  final _capture = GlobalKey<ShareCaptureState>();
  int _tick = 0;
  bool _targetMode = false;
  final Set<Cell> _hidden = {};
  Set<Cell> _flash = {};
  final List<_Flight> _flights = [];
  final List<_StarFlight> _stars = [];
  AnimationController? _flightC;
  AnimationController? _starC;
  // glow for hammer target mode and the tutorial spotlight; runs only while one is showing
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _jarBounce = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

  LevelOutcome? _outcome;
  bool _dailyDone = false;
  String? _coach;
  VoidCallback? _coachAction;

  /// What the current tip talks about, in stack coordinates (null: no spotlight).
  Rect? Function()? _coachTarget;
  List<int>? _demo;

  Dialect get d => widget.content.dialect;
  S get s => ref.read(stringsProvider);
  AudioService get audio => ref.read(audioProvider);

  @override
  void initState() {
    super.initState();
    _load(_levelNumber);
  }

  void _load(int n) {
    final u = ref.read(userProvider);
    final p = u.prog(d);
    _level = widget.daily ? widget.content.dailyLevel(DateTime.now()) : widget.content.level(n);
    final saved = widget.daily ? (p.dailyDate == dayKey(DateTime.now()) ? p.daily : null) : p.active;
    _s = GameSession(level: _level, dialect: d, saved: saved, allowBird: !widget.daily);
    _outcome = null;
    _dailyDone = false;
    _preview = '';
    _hidden.clear();
    _flights.clear();
    _targetMode = false;
    if (widget.daily && p.dailyDate != dayKey(DateTime.now())) {
      ref.read(userProvider.notifier).update((u) {
        u.prog(d)
          ..dailyDate = dayKey(DateTime.now())
          ..daily = null;
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeTutorial());
    final phase = widget.content.phaseForLevel(_level.number);
    audio.playForPhase(phase.category, phase.order);
  }

  @override
  void dispose() {
    _flightC?.dispose();
    _starC?.dispose();
    _pulse.dispose();
    _jarBounce.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ tutorials
  bool _seen(String k) => ref.read(userProvider).tutorials.contains('${d.name}:$k');
  void _markSeen(String k) => ref.read(userProvider.notifier).update((u) => u.tutorials.add('${d.name}:$k'));

  void _showCoach(String key, String text, {List<int>? demo, bool needsTap = true, Rect? Function()? target}) {
    setState(() {
      _coach = text;
      _coachTarget = target;
      _demo = demo;
      _coachAction = needsTap
          ? () {
              _markSeen(key);
              setState(() {
                _coach = null;
                _demo = null;
                _coachTarget = null;
              });
            }
          : null;
    });
    if (!needsTap) _markSeen(key);
  }

  void _maybeTutorial() {
    if (!mounted || widget.daily) return;
    final n = _level.number;
    if (n == 1 && !_seen('swipe') && _s.found.isEmpty) {
      final w = _level.words.reduce((a, b) => a.glyphs.length <= b.glyphs.length ? a : b);
      final used = <int>[];
      for (final g in w.glyphs) {
        for (var i = 0; i < _level.letters.length; i++) {
          if (_level.letters[i] == g && !used.contains(i)) {
            used.add(i);
            break;
          }
        }
      }
      setState(() {
        _coach = s.tutSwipe(KurdishText.display(w.word, d));
        _demo = used;
        _coachAction = null;
      });
    } else if (n == 2 && !_seen('shuffle')) {
      _showCoach('shuffle', s.tutShuffle, target: _shuffleRect);
    } else if (n == 3 && !_seen('hint')) {
      _showCoach('hint', s.tutHint, target: () => _rectOf(_hintKey));
    } else if (n == 6 && !_seen('hammer')) {
      _showCoach('hammer', s.tutHammer, target: () => _rectOf(_hammerKey));
    } else if (_s.bird != null && !_seen('bird')) {
      _showCoach('bird', s.tutBird, target: _birdRect);
    }
  }

  // ------------------------------------------------------------ geometry helpers
  Offset _toStack(GlobalKey k, [Alignment a = Alignment.center]) {
    final box = k.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null) return Offset.zero;
    return stack.globalToLocal(box.localToGlobal(a.alongSize(box.size)));
  }

  Rect? _rectOf(GlobalKey k) {
    final box = k.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null || !box.hasSize) return null;
    return stack.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
  }

  Rect? _shuffleRect() {
    final r = _rectOf(_wheelKey);
    if (r == null) return null;
    return Rect.fromCenter(center: r.center, width: r.width * 0.3, height: r.width * 0.3);
  }

  Rect? _birdRect() {
    final b = _s.bird;
    return b == null ? null : _cellRect(b).inflate(4);
  }

  Rect _cellRect(Cell c) {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null) return Rect.zero;
    final g = GridGeometry(_level.rows, _level.cols, box.size);
    final r = g.rect(c);
    final o = stack.globalToLocal(box.localToGlobal(Offset.zero));
    return r.shift(o);
  }

  // ------------------------------------------------------------ wheel callbacks
  void _onChanged(List<String> letters) {
    if (_coach != null && _coachAction == null && _demo != null) {
      setState(() => _demo = null);
    }
    final prevLen = KurdishText.glyphs(_preview).length;
    setState(() {
      _preview = letters.join();
      _mood = PreviewMood.typing;
    });
    if (letters.length > prevLen) {
      audio.letterNote(letters.length);
      audio.haptic();
    } else if (letters.length < prevLen) {
      audio.play(Sfx.deselect, volume: 0.3);
    }
  }

  void _onSubmit(List<String> letters) {
    final word = letters.join();
    if (letters.length < 2) {
      setState(() => _preview = '');
      return;
    }
    final r = _s.submit(word);
    switch (r.kind) {
      case SubmitKind.tooShort:
        setState(() => _preview = '');
      case SubmitKind.newWord:
        _celebrateWord(r);
      case SubmitKind.already:
        audio.play(Sfx.already);
        setState(() {
          _mood = PreviewMood.already;
          _tick++;
          _flash = r.word!.cells.toSet();
        });
        showToast(context, s.alreadyFound);
      case SubmitKind.bonus:
        _onBonus(word);
      case SubmitKind.bonusAlready:
        audio.play(Sfx.already);
        setState(() {
          _mood = PreviewMood.already;
          _tick++;
        });
      case SubmitKind.invalid:
        audio.play(Sfx.invalid);
        audio.haptic(HapticKind.light);
        setState(() {
          _mood = PreviewMood.invalid;
          _tick++;
        });
    }
  }

  void _celebrateWord(SubmitResult r, {bool fly = true}) {
    final pw = r.word!;
    audio.play(Sfx.wordSuccess);
    audio.haptic(HapticKind.medium);
    if (!widget.daily && _level.number >= 3 && !_seen('meaning')) {
      _markSeen('meaning');
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) showToast(context, s.tapWordTip);
      });
    }
    if (_coach != null && _coachAction == null) {
      _markSeen('swipe');
      setState(() {
        _coach = null;
        _demo = null;
      });
    }
    setState(() {
      _mood = PreviewMood.success;
      _tick++;
    });
    if (fly) {
      final from = _toStack(_pillKey);
      final newCells = pw.cells.where((c) => !_hidden.contains(c)).toList();
      _hidden.addAll(newCells);
      _launchFlights([for (var i = 0; i < pw.cells.length; i++) _Flight(pw.glyphs[i], from, _cellRect(pw.cells[i]), i * 0.08, _accent)], () {
        setState(() => _hidden.removeAll(newCells));
      });
    }
    if (r.starCells.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        ref.read(userProvider.notifier).addStars(Economy.starCellReward * r.starCells.length);
        _flyStars([for (final c in r.starCells) _cellRect(c).center], count: 4);
      });
    }
    if (r.birdCaught) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        audio.play(Sfx.bird);
        showToast(context, s.birdCaught, color: const Color(0xE6B0412E));
      });
    }
    _afterProgress(r.completedLevel);
  }

  void _afterProgress(bool completed) {
    if (completed) {
      _onLevelComplete();
    } else {
      autosave(ref, d, _s, daily: widget.daily);
      if (_s.bird != null && !_seen('bird') && _coach == null) _showCoach('bird', s.tutBird, target: _birdRect);
    }
  }

  void _onBonus(String word) {
    audio.play(Sfx.bonusWord);
    setState(() {
      _mood = PreviewMood.bonus;
      _tick++;
    });
    final from = _toStack(_pillKey);
    final to = _toStack(_jarKey);
    _launchFlights([_Flight('★', from, Rect.fromCenter(center: to, width: 30, height: 30), 0, AppColors.purple)], () {
      _jarBounce.forward(from: 0);
    });
    ref.read(userProvider.notifier).update((u) {
      final p = u.prog(d);
      p.bonusJar += 1;
      p.bonusFound += 1;
    });
    autosave(ref, d, _s, daily: widget.daily);
    if (!_seen('extra')) _showCoach('extra', s.tutExtra, target: () => _rectOf(_jarKey));
  }

  // ------------------------------------------------------------ animations
  Color get _accent => widget.content.phaseForLevel(_level.number).accent;

  void _launchFlights(List<_Flight> flights, VoidCallback onDone) {
    _flightC?.dispose();
    final c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 420 + 45 * flights.length),
    );
    _flightC = c;
    setState(() {
      _flights
        ..clear()
        ..addAll(flights);
    });
    c.addListener(() => setState(() {}));
    c.forward().whenComplete(() {
      if (!mounted) return;
      setState(_flights.clear);
      onDone();
    });
  }

  void _flyStars(List<Offset> from, {int count = 5, bool gem = false}) {
    final to = _toStack(_starPillKey);
    _starC?.dispose();
    final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _starC = c;
    final rnd = math.Random();
    setState(() {
      _stars
        ..clear()
        ..addAll([
          for (final f in from)
            for (var i = 0; i < count; i++) _StarFlight(f + Offset(rnd.nextDouble() * 30 - 15, rnd.nextDouble() * 30 - 15), to, i * 0.07, gem),
        ]);
    });
    c.addListener(() => setState(() {}));
    c.forward().whenComplete(() {
      if (!mounted) return;
      audio.play(Sfx.star);
      setState(_stars.clear);
    });
  }

  // ------------------------------------------------------------ boosters
  bool _pay({required int tokens, required int cost, required void Function() useToken}) {
    if (tokens > 0) {
      useToken();
      return true;
    }
    if (ref.read(userProvider.notifier).spendStars(cost)) return true;
    showToast(context, s.notEnoughStars, color: const Color(0xE6B02A22));
    showStore(context);
    return false;
  }

  void _useHint() {
    if (_s.complete || _outcome != null) return;
    final u = ref.read(userProvider);
    if (!_pay(tokens: u.hints, cost: Economy.hintCost(_level.number), useToken: () => ref.read(userProvider.notifier).update((u) => u.hints -= 1))) return;
    final (cell, results) = _s.revealRandom();
    if (cell == null) return;
    audio.play(Sfx.hint);
    _sparkle({cell});
    _handleCascade(results);
  }

  void _useHammer() {
    if (_s.complete || _outcome != null) return;
    if (_targetMode) {
      setState(() => _targetMode = false);
      return;
    }
    final u = ref.read(userProvider);
    if (u.hammers <= 0 && u.stars < Economy.hammerCost(_level.number)) {
      showToast(context, s.notEnoughStars, color: const Color(0xE6B02A22));
      showStore(context);
      return;
    }
    setState(() => _targetMode = true);
  }

  void _onTapCell(Cell c) {
    if (!_targetMode) {
      _showMeaningAt(c);
      return;
    }
    if (_s.filled.contains(c)) return;
    final u = ref.read(userProvider);
    if (!_pay(tokens: u.hammers, cost: Economy.hammerCost(_level.number), useToken: () => ref.read(userProvider.notifier).update((u) => u.hammers -= 1))) {
      setState(() => _targetMode = false);
      return;
    }
    setState(() => _targetMode = false);
    audio.play(Sfx.hammer);
    audio.haptic(HapticKind.heavy);
    final results = _s.revealCell(c);
    _sparkle({c});
    _handleCascade(results);
  }

  /// Tapping a found word opens its meaning; where two found words cross, taps alternate between them.
  void _showMeaningAt(Cell c) {
    final found = [
      for (final w in _level.words)
        if (_s.found.contains(w.word) && w.cells.contains(c)) w.word,
    ];
    if (found.isEmpty) return;
    _meaningFlip = !_meaningFlip;
    final word = found.length > 1 && _meaningFlip ? found[1] : found[0];
    audio.play(Sfx.tap);
    showWordInfo(context, word);
  }

  bool _meaningFlip = true;

  void _useRocket() {
    if (_s.complete || _outcome != null) return;
    if (_level.number < Economy.rocketUnlockLevel && !widget.daily) {
      showToast(context, s.rocketLocked);
      return;
    }
    final u = ref.read(userProvider);
    if (!_pay(tokens: u.rockets, cost: Economy.rocketCost(_level.number), useToken: () => ref.read(userProvider.notifier).update((u) => u.rockets -= 1))) {
      return;
    }
    final (cells, results) = _s.revealMany(3);
    audio.play(Sfx.whoosh);
    _sparkle(cells.toSet());
    _handleCascade(results);
  }

  void _sparkle(Set<Cell> cells) => setState(() => _flash = cells);

  void _handleCascade(List<SubmitResult> results) {
    var completed = false;
    for (final r in results) {
      if (r.starCells.isNotEmpty) {
        ref.read(userProvider.notifier).addStars(Economy.starCellReward * r.starCells.length);
        _flyStars([for (final c in r.starCells) _cellRect(c).center], count: 3);
      }
      if (r.birdCaught) audio.play(Sfx.bird);
      completed |= r.completedLevel;
    }
    if (results.isNotEmpty) audio.play(Sfx.wordSuccess, volume: 0.6);
    _afterProgress(completed || _s.complete);
  }

  void _shuffle() {
    audio.play(Sfx.shuffle);
    _wheelKey.currentState?.shuffle();
  }

  // ------------------------------------------------------------ completion
  void _onLevelComplete() {
    if (_outcome != null || _dailyDone) return;
    Future.delayed(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      audio.play(Sfx.levelComplete);
      if (widget.daily) {
        ref.read(userProvider.notifier).update((u) {
          final p = u.prog(d);
          p.dailyDates.add(dayKey(DateTime.now()));
          p.daily = null;
          u.stars += Economy.dailyReward;
        });
        setState(() => _dailyDone = true);
        return;
      }
      final o = commitLevel(ref, widget.content, _s);
      setState(() => _outcome = o);
    });
  }

  Future<void> _next() async {
    final o = _outcome;
    if (o == null) return;
    final nav = Navigator.of(context);
    if (o.phaseDone) {
      await nav.push(
        FadeScaleRoute(
          child: PhaseCompleteScreen(phase: o.phase, content: widget.content),
        ),
      );
      if (!mounted) return;
    }
    // One break at most between levels: a life-skill card when its random gap is up,
    // otherwise the ad / sponsor check (never right after a finished place).
    final showedSkill = await _lifeSkillBreak();
    if (!mounted) return;
    if (!showedSkill && !o.phaseDone) await runAdBreakIfDue(context, ref);
    if (!mounted) return;
    if (o.allDone) {
      nav.pop();
      return;
    }
    final nextPhase = widget.content.phaseForLevel(o.nextLevel);
    final seen = ref.read(userProvider).prog(d).introsSeen.contains(nextPhase.id);
    if (o.nextLevel == nextPhase.levelStart && !seen) {
      await nav.push(FadeScaleRoute(child: PhaseIntroScreen(phase: nextPhase)));
      if (!mounted) return;
    }
    setState(() {
      _levelNumber = o.nextLevel;
      _load(_levelNumber);
    });
  }

  /// A life-skill card after a random number of levels. Returns whether one was shown.
  Future<bool> _lifeSkillBreak() async {
    final u0 = ref.read(userProvider);
    if (u0.skillGap == 0) {
      ref.read(userProvider.notifier).update((u) => u.skillGap = SkillSchedule.drawGap());
      return false;
    }
    if (!SkillSchedule.due(levelsSince: u0.levelsSinceSkill, gap: u0.skillGap)) return false;
    final nav = Navigator.of(context);
    final all = await ref.read(lifeSkillsProvider.future).catchError((_) => <LifeSkill>[]);
    if (all.isEmpty || !mounted) return false;
    var seen = ref.read(userProvider).skillsSeen;
    var skill = SkillSchedule.next(all, seen);
    if (skill == null) {
      // every card was shown: start a new round
      ref.read(userProvider.notifier).update((u) => u.skillsSeen.clear());
      seen = const [];
      skill = SkillSchedule.next(all, seen)!;
    }
    final pick = skill;
    final number = all.indexOf(pick) + 1;
    ref.read(userProvider.notifier).update((u) {
      u.skillsSeen.add(pick.id);
      u.levelsSinceSkill = 0;
      u.skillGap = SkillSchedule.drawGap();
      u.lastInterruptMs = DateTime.now().millisecondsSinceEpoch;
    });
    await nav.push(
      FadeScaleRoute(
        child: LifeSkillScreen(skill: pick, number: number, total: all.length),
      ),
    );
    return true;
  }

  // ------------------------------------------------------------ build
  @override
  Widget build(BuildContext context) {
    final needPulse = _targetMode || (_coach != null && _coachTarget != null);
    if (needPulse && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!needPulse && _pulse.isAnimating) {
      _pulse.stop();
    }
    final u = ref.watch(userProvider);
    final str = ref.watch(stringsProvider);
    final phase = widget.content.phaseForLevel(_level.number);
    final accent = phase.accent;
    final solvedCells = <Cell>{
      for (final w in _level.words)
        if (_s.found.contains(w.word)) ...w.cells,
    };
    final jar = u.prog(d).bonusJar;
    final mq = MediaQuery.of(context);

    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        body: ShareCapture(
          key: _capture,
          brand: str.shareBrand,
          child: Stack(
            key: _stackKey,
            children: [
              Positioned.fill(
                child: PhaseBackdrop(asset: phase.imageAsset, dim: 0.5, blur: 7, accent: accent),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _topBar(u.stars, u.gems, str),
                    _titleRow(phase, str),
                    Expanded(
                      flex: 52,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: KeyedSubtree(
                          key: _gridKey,
                          child: CrosswordGrid(
                            level: _level,
                            dialect: d,
                            filled: _s.filled,
                            solvedCells: solvedCells,
                            hidden: _hidden,
                            accent: accent,
                            bird: _s.bird,
                            starCells: _level.starCells.toSet().difference(_s.claimedStars),
                            targetMode: _targetMode,
                            onTapCell: _onTapCell,
                            flash: _flash,
                            pulse: _pulse,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 48,
                      child: Center(
                        child: KeyedSubtree(
                          key: _pillKey,
                          child: WordPreview(text: _preview, mood: _mood, dialect: d, accent: accent, tick: _tick),
                        ),
                      ),
                    ),
                    Expanded(flex: 48, child: _wheelArea(u, str, accent, jar, mq.size)),
                  ],
                ),
              ),
              if (_targetMode) _targetBanner(str),
              if (_coach != null) ..._coachLayer(mq.size, str),

              // flying letters
              for (final f in _flights) _flightWidget(f),
              for (final f in _stars) _starWidget(f),
              if (_outcome != null)
                Positioned.fill(
                  child: LevelCompleteView(
                    outcome: _outcome!,
                    content: widget.content,
                    onNext: _next,
                    onHome: () => Navigator.of(context).pop(),
                    onShare: widget.daily ? null : () => _shareScreen(str.shareLevelDone(_outcome!.level)),
                  ),
                ),
              if (_dailyDone) Positioned.fill(child: DailyCompleteView(onHome: () => Navigator.of(context).pop())),
            ],
          ),
        ),
      ),
    );
  }

  /// Tip card; when the tip is about a specific control, the rest of the screen
  /// dims, the control gets a pulsing ring and a bouncing arrow points at it.
  List<Widget> _coachLayer(Size screen, S str) {
    final card = CoachCard(text: _coach!, onGotIt: _coachAction, gotItLabel: str.gotIt);
    final target = _coachTarget?.call();
    if (target == null) {
      return [
        Positioned(
          left: 16,
          right: 16,
          top: screen.height * 0.36,
          child: Center(child: card),
        ),
      ];
    }
    final below = target.center.dy < screen.height * 0.45; // target near the top: card goes under it
    const arrowGap = 64.0;
    return [
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => CustomPaint(painter: _SpotlightPainter(target, _pulse.value, below)),
          ),
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        top: below ? target.bottom + arrowGap : null,
        bottom: below ? null : screen.height - target.top + arrowGap,
        child: Center(child: card),
      ),
    ];
  }

  /// Shares a picture of the whole screen with a Kurdish caption (also copied).
  Future<void> _shareScreen(String caption) async {
    audio.play(Sfx.tap);
    final ok = await _capture.currentState?.share(caption) ?? false;
    if (ok && mounted) showToast(context, ref.read(stringsProvider).captionCopied);
  }

  /// "place • level" with two small buttons at its end: place info and "ask friends" share.
  Widget _titleRow(Phase phase, S str) {
    Widget mini(IconData icon, VoidCallback? onTap) => Pressable(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        margin: const EdgeInsetsDirectional.only(start: 6),
        decoration: BoxDecoration(
          color: const Color(0x55101828),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: Icon(icon, size: 17, color: Colors.white),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 12, 0),
      child: Row(
        children: [
          const SizedBox(width: 72), // balances the two buttons so the title stays centred
          Expanded(
            child: Text(
              widget.daily ? str.dailyPuzzle : '${phase.title}  •  ${str.levelShort(_level.number)}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white70),
            ),
          ),
          mini(Icons.museum_rounded, () => showCulturalInfo(context, phase)),
          if (widget.daily)
            const SizedBox(width: 36)
          else
            mini(Icons.ios_share_rounded, _outcome != null ? null : () => _shareScreen(str.shareStuckLevel(_level.number))),
        ],
      ),
    );
  }

  Widget _topBar(int stars, int gems, S str) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      // Home and settings always stay visible: the currency pills shrink for big numbers.
      // The place-info and share buttons live on the title line below (see _titleRow).
      child: Row(
        children: [
          RoundButton(icon: Icons.home_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CurrencyPill(value: stars, gem: false, pillKey: _starPillKey, onTap: () => showStore(context)),
                    const SizedBox(width: 6),
                    CurrencyPill(value: gems, gem: true, onTap: () => showStore(context)),
                  ],
                ),
              ),
            ),
          ),
          RoundButton(icon: Icons.settings_rounded, size: 40, onTap: () => showSettingsSheet(context)),
        ],
      ),
    );
  }

  Widget _wheelArea(dynamic u, S str, Color accent, int jar, Size screen) {
    return LayoutBuilder(
      builder: (context, box) {
        // Booster buttons sit in the side gutters, never on the wheel itself, so a
        // swipe across the letters can't brush them.
        const btn = 50.0;
        const gutter = btn + 12 + 10; // button box width + edge margin + gap to wheel
        final wheel = math.min(math.min(box.maxWidth - 2 * gutter, box.maxHeight * 0.94), 330.0);
        final rocketUnlocked = widget.daily || _level.number >= Economy.rocketUnlockLevel;
        return SizedBox(
          width: box.maxWidth,
          height: box.maxHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              LetterWheel(
                key: _wheelKey,
                letters: _level.letters,
                dialect: d,
                size: wheel,
                accent: accent,
                enabled: !_targetMode && _outcome == null,
                onChanged: _onChanged,
                onSubmit: _onSubmit,
                onShuffle: _shuffle,
                demo: _demo,
              ),
              // start side (left in LTR, right in RTL): hammer + bonus jar
              PositionedDirectional(
                start: 4,
                top: box.maxHeight * 0.04,
                child: RoundButton(
                  key: _hammerKey,
                  icon: Icons.hardware_rounded,
                  size: btn,
                  glow: _targetMode,
                  badge: u.hammers > 0 ? KurdishText.number(u.hammers, d) : null,
                  badgeColor: AppColors.emerald,
                  bottomTag: u.hammers > 0 ? null : PriceTag(text: KurdishText.number(Economy.hammerCost(_level.number), d)),
                  onTap: _useHammer,
                ),
              ),
              PositionedDirectional(
                start: 4,
                bottom: box.maxHeight * 0.04,
                child: AnimatedBuilder(
                  animation: _jarBounce,
                  builder: (_, child) {
                    final t = _jarBounce.value;
                    final sq = math.sin(t * math.pi * 2) * (1 - t) * 0.18;
                    return Transform.scale(scaleX: 1 + sq, scaleY: 1 - sq, child: child);
                  },
                  child: KeyedSubtree(
                    key: _jarKey,
                    child: RoundButton(
                      icon: Icons.savings_rounded,
                      iconColor: const Color(0xFFD9B8FF),
                      size: btn,
                      glow: jar >= Economy.bonusJarTarget,
                      badge: _s.bonusFound.isEmpty ? null : KurdishText.number(_s.bonusFound.length, d),
                      badgeColor: AppColors.purple,
                      bottomTag: _JarProgress(value: jar, max: Economy.bonusJarTarget),
                      onTap: () => showBonusWords(context, _s),
                    ),
                  ),
                ),
              ),
              // end side: hint + rocket
              PositionedDirectional(
                end: 4,
                top: box.maxHeight * 0.04,
                child: RoundButton(
                  key: _hintKey,
                  icon: Icons.lightbulb_rounded,
                  iconColor: const Color(0xFFFFE07A),
                  size: btn,
                  badge: u.hints > 0 ? KurdishText.number(u.hints, d) : null,
                  badgeColor: AppColors.emerald,
                  bottomTag: u.hints > 0 ? null : PriceTag(text: KurdishText.number(Economy.hintCost(_level.number), d)),
                  onTap: _useHint,
                ),
              ),
              PositionedDirectional(
                end: 4,
                bottom: box.maxHeight * 0.04,
                child: Opacity(
                  opacity: rocketUnlocked ? 1 : 0.45,
                  child: RoundButton(
                    icon: rocketUnlocked ? Icons.rocket_launch_rounded : Icons.lock_rounded,
                    iconColor: const Color(0xFFFF8A7A),
                    size: btn,
                    badge: u.rockets > 0 ? KurdishText.number(u.rockets, d) : null,
                    badgeColor: AppColors.emerald,
                    bottomTag: u.rockets > 0 || !rocketUnlocked ? null : PriceTag(text: KurdishText.number(Economy.rocketCost(_level.number), d)),
                    onTap: _useRocket,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _targetBanner(S str) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 14 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(
          color: Color(0xF2101828),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          children: [
            const Icon(Icons.hardware_rounded, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(str.targetBanner, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            TextButton(
              onPressed: () => setState(() => _targetMode = false),
              child: Text(
                str.cancel,
                style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _flightWidget(_Flight f) {
    final c = _flightC;
    if (c == null) return const SizedBox.shrink();
    final span = 1.0 - f.delay * 0.6;
    final raw = ((c.value - f.delay * 0.6) / span).clamp(0.0, 1.0);
    final t = Curves.easeInOutCubic.transform(raw);
    final to = f.to.center;
    final ctrl = Offset((f.from.dx + to.dx) / 2 + (to.dx - f.from.dx) * 0.2, math.min(f.from.dy, to.dy) - 60);
    final p = Offset(
      (1 - t) * (1 - t) * f.from.dx + 2 * (1 - t) * t * ctrl.dx + t * t * to.dx,
      (1 - t) * (1 - t) * f.from.dy + 2 * (1 - t) * t * ctrl.dy + t * t * to.dy,
    );
    final size = f.to.width == 0 ? 40.0 : (40 + (f.to.width - 40) * t);
    return Positioned(
      left: p.dx - size / 2,
      top: p.dy - size / 2,
      width: size,
      height: size,
      child: IgnorePointer(
        child: Opacity(
          opacity: raw == 0 ? 0 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: f.color,
              borderRadius: BorderRadius.circular(size * 0.18),
              boxShadow: [BoxShadow(color: f.color.withValues(alpha: 0.6), blurRadius: 10)],
            ),
            alignment: Alignment.center,
            child: Text(
              f.glyph,
              textDirection: d.textDirection,
              style: AppTheme.tile(d, size * 0.55, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _starWidget(_StarFlight f) {
    final c = _starC;
    if (c == null) return const SizedBox.shrink();
    final raw = ((c.value - f.delay) / (1 - f.delay)).clamp(0.0, 1.0);
    final t = Curves.easeInCubic.transform(raw);
    final ctrl = Offset(f.from.dx + 60, f.from.dy - 80);
    final p = Offset(
      (1 - t) * (1 - t) * f.from.dx + 2 * (1 - t) * t * ctrl.dx + t * t * f.to.dx,
      (1 - t) * (1 - t) * f.from.dy + 2 * (1 - t) * t * ctrl.dy + t * t * f.to.dy,
    );
    return Positioned(
      left: p.dx - 14,
      top: p.dy - 14,
      child: IgnorePointer(
        child: Opacity(opacity: raw == 0 ? 0 : 1, child: f.gem ? const GemIcon(size: 28) : const StarIcon(size: 28)),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(this.target, this.t, this.arrowDown);
  final Rect target;
  final double t; // 0..1 pulse
  final bool arrowDown; // card is below the target, so the arrow points up at it

  @override
  void paint(Canvas canvas, Size size) {
    final hole = RRect.fromRectAndRadius(target.inflate(8), Radius.circular(math.min(target.width, target.height) / 2 + 8));
    final dim = Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRRect(hole));
    canvas.drawPath(dim, Paint()..color = const Color(0x99000000));

    // pulsing gold ring
    final ring = hole.inflate(2 + 6 * t);
    canvas.drawRRect(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.gold.withValues(alpha: 0.95 - 0.5 * t),
    );

    // bouncing arrow between the card and the target
    final bob = 8 * t;
    final x = target.center.dx;
    final tip = arrowDown ? Offset(x, target.bottom + 14 + bob) : Offset(x, target.top - 14 - bob);
    final dir = arrowDown ? 1.0 : -1.0; // +1: shaft extends downward from the tip
    final tail = tip + Offset(0, 34 * dir);
    final paint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(tail, tip + Offset(0, 6 * dir), paint);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 13, tip.dy + 15 * dir)
      ..lineTo(tip.dx + 13, tip.dy + 15 * dir)
      ..close();
    canvas.drawPath(head, Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.target != target || old.t != t || old.arrowDown != arrowDown;
}

class _JarProgress extends StatelessWidget {
  const _JarProgress({required this.value, required this.max});
  final int value;
  final int max;
  @override
  Widget build(BuildContext context) {
    final f = (value / max).clamp(0.0, 1.0);
    return Container(
      width: 44,
      height: 8,
      decoration: BoxDecoration(color: const Color(0xCC0F1724), borderRadius: BorderRadius.circular(6)),
      padding: const EdgeInsets.all(1.5),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: f,
          child: DecoratedBox(
            decoration: BoxDecoration(color: f >= 1 ? AppColors.gold : AppColors.purple, borderRadius: BorderRadius.circular(5)),
          ),
        ),
      ),
    );
  }
}
