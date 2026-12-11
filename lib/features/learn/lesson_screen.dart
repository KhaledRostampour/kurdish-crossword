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
import 'learn.dart';

/// A lesson: swipeable teaching cards, then spelling its words on the letter
/// wheel. Every screen can be shared. Pops `true` when the player asks for the
/// next lesson.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lesson, required this.number, required this.hasNext, this.initialPage = 0, this.startPractice = false});
  final Lesson lesson;

  /// For previews and tests: open on a given card, or straight at the practice.
  final int initialPage;
  final bool startPractice;
  final int number;
  final bool hasNext;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

enum _Stage { cards, practice, done }

class _LessonScreenState extends ConsumerState<LessonScreen> {
  static const accent = Color(0xFF3BA8E0);
  final _capture = GlobalKey<ShareCaptureState>();
  final _wheelKey = GlobalKey<LetterWheelState>();
  late final _pages = PageController(initialPage: widget.initialPage);

  late final Dialect d = ref.read(dialectProvider);
  late final AudioService audio = ref.read(audioProvider);
  Lesson get les => widget.lesson;

  late _Stage _stage = widget.startPractice ? _Stage.practice : _Stage.cards;
  late int _page = widget.initialPage;
  int _word = 0;
  final Set<int> _shown = {};
  bool _solved = false;
  bool _earned = false;
  String _preview = '';
  PreviewMood _mood = PreviewMood.typing;
  int _tick = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  PracticeWord get _pw => les.practice[_word];

  List<String> get _wheelLetters {
    final g = [..._pw.glyphs];
    final rnd = math.Random(_pw.word.hashCode);
    for (var tries = 0; tries < 6 && g.length > 1; tries++) {
      g.shuffle(rnd);
      if (g.join() != _pw.word) break;
    }
    return g;
  }

  void _nextCard() {
    audio.play(Sfx.tap);
    if (_page < les.cards.length - 1) {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    } else {
      setState(() => _stage = les.practice.isEmpty ? _Stage.done : _Stage.practice);
      if (les.practice.isEmpty) _finish();
    }
  }

  void _onChanged(List<String> letters) {
    if (letters.isNotEmpty) audio.letterNote(letters.length);
    setState(() {
      _preview = letters.join();
      _mood = PreviewMood.typing;
    });
  }

  void _onSubmit(List<String> letters) {
    if (_solved || letters.isEmpty) return;
    if (letters.join() == _pw.word) {
      _solve();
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

  /// Learning is free: the hint shows the next letter of the word.
  void _hint() {
    if (_solved) return;
    audio.play(Sfx.hint);
    final len = _pw.glyphs.length;
    final next = List.generate(len, (k) => k).firstWhere((k) => !_shown.contains(k), orElse: () => -1);
    if (next >= 0) _shown.add(next);
    if (_shown.length >= len) {
      _solve();
    } else {
      setState(() {});
    }
  }

  void _solve() {
    final clip = wordClip(_pw.word, d, ref.read(voiceClipsProvider).value ?? const {});
    if (clip != null) {
      audio.playVoice(clip);
    } else {
      audio.play(Sfx.wordSuccess);
    }
    audio.haptic(HapticKind.light);
    setState(() {
      _solved = true;
      _preview = _pw.word;
      _mood = PreviewMood.success;
      _tick++;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_word < les.practice.length - 1) {
        setState(() {
          _word++;
          _solved = false;
          _shown.clear();
          _preview = '';
        });
      } else {
        _finish();
      }
    });
  }

  void _finish() {
    final already = ref.read(userProvider).prog(d).learnDone.contains(les.id);
    if (!already) {
      ref.read(userProvider.notifier).update((u) {
        u.prog(d).learnDone.add(les.id);
        u.stars += Economy.lessonReward;
      });
      _earned = true;
    }
    audio.play(Sfx.levelComplete);
    setState(() => _stage = _Stage.done);
  }

  Future<void> _share() async {
    final s = ref.read(stringsProvider);
    final ok = await _capture.currentState?.share(s.shareLesson(les.title)) ?? false;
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
                      colors: [Color(0xFF173A5C), Color(0xFF1B2638), Color(0xFF0F1724)],
                    ),
                  ),
                ),
              ),
              const Positioned.fill(child: IgnorePointer(child: AmbientParticles(count: 14))),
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
                          RoundButton(icon: Icons.ios_share_rounded, size: 40, onTap: _share),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.lessonN(widget.number)} • ${_stage == _Stage.practice ? s.practice : les.title}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.title(d, 20),
                    ),
                    const SizedBox(height: 6),
                    Expanded(child: _stage == _Stage.cards ? _cardsView(s) : _practiceView(s)),
                  ],
                ),
              ),
              if (_stage == _Stage.done)
                Positioned.fill(
                  child: _DoneView(
                    lesson: les,
                    earned: _earned,
                    hasNext: widget.hasNext,
                    onNext: () => Navigator.of(context).pop(true),
                    onShare: _share,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardsView(S s) {
    final last = _page == les.cards.length - 1;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pages,
            itemCount: les.cards.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: _CardView(card: les.cards[i], dialect: d),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < les.cards.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: i == _page ? 18 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: i == _page ? AppColors.gold : Colors.white30, borderRadius: BorderRadius.circular(4)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GlossyButton(
          label: last ? (les.practice.isEmpty ? s.lessonDone : s.startPractice) : s.nextCard,
          icon: last ? Icons.edit_rounded : Icons.arrow_forward_rounded,
          width: 260,
          pulse: last,
          onTap: _nextCard,
          kind: last ? ButtonKind.primary : ButtonKind.secondary,
          size: ButtonSize.medium,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _practiceView(S s) {
    if (les.practice.isEmpty) return const SizedBox.shrink();
    final pw = _pw;
    final hidden = (les.review || pw.isBlank) && !_solved;
    return Column(
      children: [
        Text(
          '${KurdishText.number(_word + 1, d)} / ${KurdishText.number(les.practice.length, d)}',
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 13),
        ),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(AppRadius.card - 4),
            border: const BorderDirectional(start: BorderSide(color: accent, width: 5)),
            boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: Column(
            children: [
              Text(
                les.review || pw.isBlank ? s.hiddenHint : s.traceHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.brownSoft, fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  hidden ? '?' : KurdishText.display(pw.word, d),
                  key: ValueKey('$_word$hidden'),
                  style: AppTheme.title(d, 34, color: _solved ? AppColors.emeraldDeep : AppColors.brown),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  pw.en,
                  style: const TextStyle(color: AppColors.brownSoft, fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              if (pw.context != null) ...[
                const SizedBox(height: 4),
                Text(
                  pw.isBlank ? pw.context!.replaceAll('___', _solved ? KurdishText.display(pw.word, d) : '_____') : pw.context!,
                  style: TextStyle(fontFamily: d.fontFamily, color: AppColors.brown, fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Tiles(glyphs: pw.glyphs, solved: _solved, shown: _shown, dialect: d),
        SizedBox(
          height: 46,
          child: Center(
            child: WordPreview(text: _preview, mood: _mood, dialect: d, accent: accent, tick: _tick),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const btn = 50.0;
              // as big as fits while the corner buttons stay outside the circle
              final size = fitWheelSize(box.biggest, btn: btn, max: 290);
              return Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(width: box.maxWidth, height: box.maxHeight),
                  LetterWheel(
                    key: _wheelKey,
                    letters: _wheelLetters,
                    dialect: d,
                    size: size,
                    accent: accent,
                    enabled: !_solved,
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
                    child: RoundButton(icon: Icons.lightbulb_rounded, iconColor: AppColors.gold, size: btn, onTap: _hint),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The practice word as a row of tiles.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.glyphs, required this.solved, required this.shown, required this.dialect});
  final List<String> glyphs;
  final bool solved;
  final Set<int> shown;
  final Dialect dialect;

  @override
  Widget build(BuildContext context) {
    final tile = math.min(46.0, (MediaQuery.of(context).size.width - 40) / glyphs.length - 4);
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

/// One teaching card on a cream panel.
class _CardView extends ConsumerWidget {
  const _CardView({required this.card, required this.dialect});
  final LessonCard card;
  final Dialect dialect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final clips = ref.watch(voiceClipsProvider).value ?? const <String>{};
    final d = dialect;
    final ku = TextStyle(fontFamily: d.fontFamily, color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 18, height: 1.6);
    const en = TextStyle(color: AppColors.brownSoft, fontSize: 14, height: 1.4, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600);
    Widget english(String t) => t.isEmpty
        ? const SizedBox.shrink()
        : Directionality(
            textDirection: TextDirection.ltr,
            child: Text(t, textAlign: TextAlign.center, style: en),
          );
    Widget heading(String t) => Text(
      t,
      textAlign: TextAlign.center,
      style: AppTheme.title(d, 24, color: AppColors.goldDeep),
    );

    final children = <Widget>[];
    switch (card.kind) {
      case 'letter':
        final g = card.str('g');
        final big = d.isRtl ? g : '$g ${KurdishText.display(g, d)}';
        children.addAll([
          Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [Colors.white, AppColors.creamDeep]),
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Text(big, style: AppTheme.title(d, d.isRtl ? 64 : 52, color: AppColors.brown)),
          ),
          if (letterClip(g, d, clips) case final clip?) _Speaker(path: clip),
          const SizedBox(height: 10),
          _Chip(label: s.otherScript, value: card.str('lat')),
          const SizedBox(height: 8),
          english(card.str('en')),
          if (d.isRtl) ...[
            const SizedBox(height: 12),
            Text(
              s.letterShapes,
              style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final f in soraniForms(g))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.tile)),
                    child: Text(f, style: AppTheme.title(d, 30, color: AppColors.brown)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text(
            s.example,
            style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800, fontSize: 13),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(KurdishText.display(card.str('ex'), d), style: AppTheme.title(d, 34, color: AppColors.brown)),
              if (wordClip(card.str('ex'), d, clips) case final clip?) _Speaker(path: clip, size: 34),
            ],
          ),
          english(card.str('exEn')),
          if (card.str('note').isNotEmpty) ...[const SizedBox(height: 12), _NoteBox(text: card.str('note'), en: card.str('noteEn'), dialect: d)],
        ]);
      case 'note':
        children.addAll([
          const Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 40),
          const SizedBox(height: 6),
          heading(card.str('h')),
          const SizedBox(height: 12),
          Text(card.str('b'), textAlign: TextAlign.center, style: ku.copyWith(fontSize: 20)),
          const SizedBox(height: 12),
          english(card.str('en')),
        ]);
      case 'table':
        // Columns that are empty in every row are left out (they showed as blank strips).
        final rows = card.rows;
        final allHeads = card.list('heads');
        final width = rows.fold<int>(allHeads.length, (m, r) => r.length > m ? r.length : m);
        final keep = [
          for (var k = 0; k < width; k++)
            if (rows.any((r) => k < r.length && r[k].trim().isNotEmpty) || (k < allHeads.length && allHeads[k].trim().isNotEmpty)) k,
        ];
        String at(List<String> r, int k) => k < r.length ? r[k] : '';
        final heads = allHeads.isEmpty ? const <String>[] : [for (final k in keep) at(allHeads, k)];
        Widget cell(String text, bool main) {
          final style = main ? AppTheme.title(d, 22, color: AppColors.brown) : ku.copyWith(fontSize: 17, fontWeight: FontWeight.w800);
          final t = Text(
            text,
            textAlign: TextAlign.center,
            maxLines: text.length <= 16 ? 1 : 3,
            style: style.copyWith(fontFamily: _fontFor(text)),
          );
          // short words never break in the middle: they shrink a little instead
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: text.length <= 16 ? FittedBox(fit: BoxFit.scaleDown, child: t) : t,
          );
        }

        children.addAll([
          heading(card.str('h')),
          const SizedBox(height: 4),
          english(card.str('en')),
          const SizedBox(height: 12),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder.symmetric(inside: const BorderSide(color: AppColors.creamDeep, width: 1.5)),
            children: [
              if (heads.isNotEmpty)
                TableRow(
                  children: [
                    for (final h in heads)
                      Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          h,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              for (final r in rows)
                TableRow(children: [for (var i = 0; i < keep.length; i++) cell(at(r, keep[i]), i == 0 || (heads.isNotEmpty && at(r, keep[i]).length <= 8))]),
            ],
          ),
        ]);
      case 'pair':
        children.addAll([
          heading(card.str('h')),
          english(card.str('en')),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PairBox(word: card.str('a'), en: card.str('aEn'), dialect: d, color: AppColors.sky),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '≠',
                  style: TextStyle(color: AppColors.ruby, fontSize: 34, fontWeight: FontWeight.w900),
                ),
              ),
              _PairBox(word: card.str('b'), en: card.str('bEn'), dialect: d, color: AppColors.purple),
            ],
          ),
        ]);
      case 'build':
        final parts = card.list('parts');
        children.addAll([
          const Icon(Icons.link_rounded, color: AppColors.sky, size: 36),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 6,
            children: [
              for (var k = 0; k < parts.length; k++) ...[
                if (k > 0)
                  const Text(
                    '+',
                    style: TextStyle(color: AppColors.brownSoft, fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.creamDeep, width: 2),
                  ),
                  child: Text(KurdishText.display(parts[k], d), style: AppTheme.title(d, 24, color: AppColors.brown)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          const Icon(Icons.arrow_downward_rounded, color: AppColors.goldDeep, size: 30),
          Text(KurdishText.display(card.str('w'), d), style: AppTheme.title(d, 44, color: AppColors.emeraldDeep)),
          english(card.str('en')),
        ]);
      case 'sentence':
        children.addAll([
          const Icon(Icons.format_quote_rounded, color: AppColors.gold, size: 40),
          Text(
            card.str('s'),
            textAlign: TextAlign.center,
            style: AppTheme.title(d, 34, color: AppColors.brown),
          ),
          const SizedBox(height: 10),
          english(card.str('en')),
        ]);
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          children: [
            const KilimStrip(height: 8),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Column(mainAxisSize: MainAxisSize.min, children: children),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Table cells mix Arabic-script and Latin text; pick a font that shows each well.
  static String _fontFor(String t) => RegExp('[؀-ۿ]').hasMatch(t) ? 'Vazirmatn' : 'Nunito';
}

/// Plays a pronunciation clip.
class _Speaker extends ConsumerWidget {
  const _Speaker({required this.path, this.size = 40});
  final String path;
  final double size;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.all(6),
    child: Pressable(
      onTap: () => ref.read(audioProvider).playVoice(path),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.sky),
        child: Icon(Icons.volume_up_rounded, color: Colors.white, size: size * 0.6),
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(color: AppColors.sky.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(color: AppColors.skyDeep, fontWeight: FontWeight.w700, fontSize: 13),
          ),
          TextSpan(
            text: value,
            style: TextStyle(fontFamily: _CardView._fontFor(value), color: AppColors.skyDeep, fontWeight: FontWeight.w900, fontSize: 20),
          ),
        ],
      ),
    ),
  );
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({required this.text, required this.en, required this.dialect});
  final String text;
  final String en;
  final Dialect dialect;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFE7B0),
      borderRadius: BorderRadius.circular(AppRadius.tile),
      border: Border.all(color: AppColors.gold, width: 1.5),
    ),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: dialect.fontFamily, color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 15, height: 1.5),
        ),
        if (en.isNotEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              en,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.brownSoft, fontSize: 12.5, fontStyle: FontStyle.italic),
            ),
          ),
      ],
    ),
  );
}

class _PairBox extends StatelessWidget {
  const _PairBox({required this.word, required this.en, required this.dialect, required this.color});
  final String word;
  final String en;
  final Dialect dialect;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 120,
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: color, width: 3),
    ),
    child: Column(
      children: [
        Text(word, style: AppTheme.title(dialect, 36, color: AppColors.brown)),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            en,
            style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15),
          ),
        ),
      ],
    ),
  );
}

/// Shown when the lesson is finished: stars, share, next lesson.
class _DoneView extends ConsumerWidget {
  const _DoneView({required this.lesson, required this.earned, required this.hasNext, required this.onNext, required this.onShare, required this.onBack});
  final Lesson lesson;
  final bool earned;
  final bool hasNext;
  final VoidCallback onNext;
  final VoidCallback onShare;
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
              hasNext ? s.lessonDone : s.courseDone,
              textAlign: TextAlign.center,
              style: AppTheme.title(d, 26, color: AppColors.gold),
            ),
            const SizedBox(height: 6),
            Text(lesson.title, textAlign: TextAlign.center, style: AppTheme.title(d, 20)),
            if (earned) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StarIcon(size: 30),
                  const SizedBox(width: 6),
                  Text('+${KurdishText.number(Economy.lessonReward, d)}', style: AppTheme.title(d, 24)),
                ],
              ),
            ],
            const SizedBox(height: 18),
            if (hasNext) ...[
              GlossyButton(
                label: s.nextLesson,
                icon: Icons.school_rounded,
                width: 260,
                pulse: true,
                onTap: onNext,
                kind: ButtonKind.primary,
                size: ButtonSize.medium,
              ),
              const SizedBox(height: 10),
            ],
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlossyButton(label: s.share, icon: Icons.ios_share_rounded, width: 125, onTap: onShare, kind: ButtonKind.secondary, size: ButtonSize.small),
                const SizedBox(width: 10),
                GlossyButton(label: s.allLessons, icon: Icons.list_rounded, width: 125, onTap: onBack, kind: ButtonKind.neutral, size: ButtonSize.small),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
