import '../../state/reminder_context.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../state/providers.dart';
import '../proverbs/proverb.dart';
import '../daily/daily_puzzle_screen.dart';
import '../events/daily_event.dart';
import '../events/mystery_box.dart';
import '../gameplay/gameplay_screen.dart';
import '../gameplay/level_flow.dart';
import '../challenge/challenge_screen.dart';
import '../gulcin/gulcin_screen.dart';
import '../pishe/pishe.dart';
import '../pishe/pishe_screen.dart';
import '../learn/learn_screen.dart';
import 'feature_tour.dart';
import '../journey/cultural_info_sheet.dart';
import '../journey/journey_screen.dart';
import '../journey/phase_screens.dart';
import '../onboarding/splash_screen.dart';
import '../profile/profile_screen.dart';
import '../rewards/reward_reveal.dart';
import '../settings/settings_sheet.dart';
import '../store/store_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _tick;
  final _kPlay = GlobalKey(), _kDaily = GlobalKey(), _kLearn = GlobalKey(), _kGulcin = GlobalKey(), _kEvent = GlobalKey(), _kChallenge = GlobalKey(), _kPishe = GlobalKey();
  final _kJourney = GlobalKey(), _kProfile = GlobalKey(), _kStore = GlobalKey(), _kInfo = GlobalKey(), _kAlbum = GlobalKey();
  bool _touring = false;

  List<TourStep> _tourSteps() {
    final s = ref.read(stringsProvider);
    return [
      TourStep(id: 'play', target: _kPlay, icon: Icons.play_arrow_rounded, title: s.tourPlayT, body: s.tourPlayB),
      TourStep(id: 'daily', target: _kDaily, icon: Icons.calendar_month_rounded, title: s.tourDailyT, body: s.tourDailyB),
      TourStep(id: 'learn', target: _kLearn, icon: Icons.school_rounded, title: s.tourLearnT, body: s.tourLearnB),
      TourStep(id: 'gulcin', target: _kGulcin, icon: Icons.local_florist_rounded, title: s.tourGulcinT, body: s.tourGulcinB),
      TourStep(id: 'pishe', target: _kPishe, icon: Icons.work_rounded, title: s.tourPisheT, body: s.tourPisheB),
      TourStep(id: 'challenge', target: _kChallenge, icon: Icons.emoji_events_rounded, title: s.tourChallengeT, body: s.tourChallengeB),
      TourStep(id: 'event', target: _kEvent, icon: Icons.celebration_rounded, title: s.tourEventT, body: s.tourEventB),
      TourStep(id: 'journey', target: _kJourney, icon: Icons.map_rounded, title: s.tourJourneyT, body: s.tourJourneyB),
      TourStep(id: 'profile', target: _kProfile, icon: Icons.person_rounded, title: s.tourProfileT, body: s.tourProfileB),
      TourStep(id: 'store', target: _kStore, icon: Icons.storefront_rounded, title: s.tourStoreT, body: s.tourStoreB),
      TourStep(id: 'info', target: _kInfo, icon: Icons.menu_book_rounded, title: s.tourInfoT, body: s.tourInfoB),
      TourStep(id: 'album', target: _kAlbum, icon: Icons.photo_library_rounded, title: s.tourAlbumT, body: s.tourAlbumB),
    ];
  }

  /// Introduces the home features: on every visit, the ones not shown yet; with [all], every one.
  Future<void> _tour({bool all = false}) async {
    if (_touring || !mounted) return;
    final seen = ref.read(userProvider).toursSeen;
    final steps = _tourSteps().where((t) => all || !seen.contains(t.id)).toList();
    if (steps.isEmpty) return;
    _touring = true;
    final s = ref.read(stringsProvider);
    final shown = await runFeatureTour(context, steps, ref.read(dialectProvider), TourLabels(next: s.tourNext, skip: s.tourSkip, done: s.tourDone));
    _touring = false;
    if (mounted && shown.isNotEmpty) ref.read(userProvider.notifier).update((u) => u.toursSeen.addAll(shown));
    await _askNotificationsOnce();
  }

  /// Until Pîşe is opened once, a bubble points at it each day the player comes back home
  /// (not on the day the tour introduced it, and at most 12 times).
  void _nudgePishe() {
    if (!mounted || _touring) return;
    final u = ref.read(userProvider);
    final today = dayKey(DateTime.now());
    if (u.pisheOpened || u.pisheNudges >= 12 || u.pisheNudgeDay == today) return;
    final s = ref.read(stringsProvider);
    ref.read(userProvider.notifier).update((u) {
      u.pisheNudges++;
      u.pisheNudgeDay = today;
    });
    showNudgeBubble(context, _kPishe, u.pisheNudges.isEven ? s.pisheNudge : s.pisheNudge2, ref.read(dialectProvider), onTap: _openPishe);
  }

  Future<void> _openPishe() async {
    ref.read(audioProvider).play(Sfx.tap);
    await Navigator.of(context).push(FadeScaleRoute(child: const PisheScreen()));
  }

  /// After the first tour, ask once for permission to send the daily reminder (Android 13+).
  Future<void> _askNotificationsOnce() async {
    if (!mounted || ref.read(userProvider).notifAsked) return;
    ref.read(userProvider.notifier).update((u) => u.notifAsked = true);
    final reminders = ref.read(reminderProvider);
    await reminders.requestPermission();
    final u = ref.read(userProvider);
    await reminders.reschedule(enabled: u.reminder, dialect: ref.read(dialectProvider), ctx: reminderContext(ref, ref.read(dialectProvider)));
  }

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _onEnter());
    // the career list is small; loading it early lets the reminders name a career
    ref.read(pisheIndexProvider);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _onEnter() async {
    // Returning players skip the dialect screen, so the music has to start here.
    unawaited(ref.read(audioProvider).startMusic());
    final u = ref.read(userProvider);
    if (!u.welcomeClaimed) {
      ref.read(userProvider.notifier).update((u) => u.welcomeClaimed = true);
      await showGamePopup(context, (ctx) => const _WelcomeGift());
    }
    await Future.delayed(const Duration(milliseconds: 500));
    final introduced = !ref.read(userProvider).toursSeen.contains('pishe');
    await _tour();
    if (introduced) {
      // the tour just showed Pîşe: count today as reminded
      if (mounted) ref.read(userProvider.notifier).update((u) => u.pisheNudgeDay = dayKey(DateTime.now()));
    } else {
      await Future.delayed(const Duration(milliseconds: 900));
      _nudgePishe();
    }
  }

  Future<void> _play(Content content) async {
    final audio = ref.read(audioProvider);
    audio.startMusic();
    final d = content.dialect;
    final p = ref.read(userProvider).prog(d);
    final level = p.level.clamp(1, content.levelCount);
    final phase = content.phaseForLevel(level);
    final nav = Navigator.of(context);
    if (!p.introsSeen.contains(phase.id) && level == phase.levelStart) {
      await nav.push(FadeScaleRoute(child: PhaseIntroScreen(phase: phase)));
      if (!mounted) return;
    }
    await nav.push(
      FadeScaleRoute(
        child: GameplayScreen(content: content, levelNumber: level),
      ),
    );
    _nudgePishe();
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dialectProvider);
    final contentAsync = ref.watch(contentProvider(d));
    final content = contentAsync.value;
    if (content == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
    final p = u.prog(d);
    final finished = p.level > content.levelCount;
    final level = p.level.clamp(1, content.levelCount);
    final phase = content.phaseForLevel(level);
    final phaseDone = finished ? phase.levelCount : level - phase.levelStart;
    final chest = (level - 1) % Economy.chestEvery;
    final dailyUnlocked = level > Economy.dailyPuzzleUnlock;
    final todayKey = dayKey(DateTime.now());
    final dailyDoneToday = [for (var k = 0; k < proverbsPerDay; k++) proverbKey(todayKey, k)].every(p.proverbsSolved.contains);
    final now = DateTime.now().millisecondsSinceEpoch;
    final boxes = [...u.mysteryReadyAt]..sort();
    final boxReady = boxes.isNotEmpty && boxes.first <= now;
    final eventReady = eventClaimable(u);
    final world = content.worlds.firstWhere((w) => w.any((ph) => ph.id == phase.id));

    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            PhaseBackdrop(asset: phase.imageAsset, dim: 0.18, accent: phase.accent),
            // soft dark edges so the side buttons and their labels read on any picture
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0x8C000000), Color(0x00000000), Color(0x00000000), Color(0x8C000000)], stops: [0.0, 0.28, 0.72, 1.0]),
                ),
              ),
            ),
            const AmbientParticles(),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                    child: Row(
                      children: [
                        CurrencyPill(value: u.stars, gem: false, onTap: () => showStore(context)),
                        const SizedBox(width: 6),
                        CurrencyPill(value: u.gems, gem: true, onTap: () => showStore(context)),
                        const Spacer(),
                        RoundButton(icon: Icons.help_outline_rounded, size: 40, onTap: () => _tour(all: true)),
                        const SizedBox(width: 6),
                        RoundButton(icon: Icons.settings_rounded, size: 40, onTap: () => showSettingsSheet(context)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  BrandLogo(size: 0.7, only: ref.watch(dialectProvider)),
                  Expanded(
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // progress block
                              Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.16),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(KurdishText.number(level, d), style: AppTheme.title(d, 46)),
                                    Text(s.level, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _SlimMeter(
                                value: chest,
                                max: Economy.chestEvery,
                                color: AppColors.emerald,
                                icon: const GiftBox(size: 26, color: AppColors.purple),
                                d: d,
                              ),
                              const SizedBox(height: 8),
                              _SlimMeter(
                                value: phaseDone,
                                max: phase.levelCount,
                                color: phase.accent,
                                icon: SizedBox(
                                  width: 24,
                                  height: 30,
                                  child: FittedBox(
                                    child: _MiniPostcard(asset: phase.thumbAsset, color: phase.accent),
                                  ),
                                ),
                                title: phase.title,
                                d: d,
                              ),
                              const SizedBox(height: 16),
                              GlossyButton(
                                key: _kPlay,
                                label: finished ? s.completed : s.levelN(level),
                                width: 260,
                                pulse: !finished,
                                onTap: finished ? null : () => _play(content),
                                kind: ButtonKind.primary,
                                size: ButtonSize.hero,
                              ),
                            ],
                          ),
                        ),
                        // start-side badges
                        PositionedDirectional(
                          top: 4,
                          start: 0,
                          child: Column(
                            children: [
                              _SideBadge(
                                key: _kDaily,
                                icon: Icons.calendar_month_rounded,
                                label: s.dailyPuzzle,
                                dot: dailyUnlocked && !dailyDoneToday,
                                locked: !dailyUnlocked,
                                onTap: () async {
                                  final cont = await Navigator.of(context).push<bool>(FadeScaleRoute(child: DailyPuzzleScreen(content: content)));
                                  if (cont == true && mounted) _play(content);
                                },
                              ),
                              _SideBadge(
                                key: _kLearn,
                                icon: Icons.school_rounded,
                                label: s.learnShort,
                                dot: p.learnDone.isEmpty,
                                onTap: () async {
                                  // lessons speak: no background music while they are open
                                  final audio = ref.read(audioProvider)..holdMusic();
                                  await Navigator.of(context).push(FadeScaleRoute(child: const LearnScreen()));
                                  audio.releaseMusic();
                                },
                              ),
                              _SideBadge(
                                key: _kGulcin,
                                icon: Icons.local_florist_rounded,
                                label: s.gulcin,
                                onTap: () => Navigator.of(context).push(FadeScaleRoute(child: const GulcinScreen())),
                              ),
                            ],
                          ),
                        ),
                        PositionedDirectional(
                          top: 4,
                          end: 0,
                          child: Column(
                            children: [
                              _SideBadge(
                                key: _kChallenge,
                                icon: Icons.emoji_events_rounded,
                                label: s.challenge,
                                dot: p.challengeAt == 0,
                                onTap: () => Navigator.of(context).push(FadeScaleRoute(child: const ChallengeScreen())),
                              ),
                              _SideBadge(
                                key: _kPishe,
                                icon: Icons.work_rounded,
                                label: s.pishe,
                                dot: !u.pisheOpened,
                                onTap: _openPishe,
                              ),
                              _SideBadge(
                                key: _kEvent,
                                icon: Icons.celebration_rounded,
                                label: s.eventName(DateTime.now().weekday),
                                dot: eventReady,
                                caption: _hms(_untilMidnight()),
                                onTap: () => showDailyEvent(context),
                              ),
                              if (boxes.isNotEmpty)
                                _SideBadge(
                                  custom: GiftBox(size: 34, color: AppColors.purple, lidOpen: boxReady ? 0.3 : 0),
                                  label: s.mysteryBox,
                                  dot: boxReady,
                                  caption: boxReady ? s.open : _hms(Duration(milliseconds: boxes.first - now)),
                                  onTap: () => showMysteryBoxes(context),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // everyday tools sit together in one calm bar instead of a second column of circles
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x8C0F1724),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _DockItem(
                          key: _kJourney,
                          icon: Icons.map_rounded,
                          label: s.journey,
                          onTap: () => Navigator.of(context).push(FadeScaleRoute(child: JourneyScreen(content: content))),
                        ),
                        _DockItem(
                          key: _kProfile,
                          icon: Icons.person_rounded,
                          label: s.profile,
                          onTap: () => Navigator.of(context).push(FadeScaleRoute(child: ProfileScreen(content: content))),
                        ),
                        _DockItem(key: _kStore, icon: Icons.storefront_rounded, label: s.store, onTap: () => showStore(context)),
                        _DockItem(key: _kInfo, icon: Icons.menu_book_rounded, label: s.info, onTap: () => showCulturalInfo(context, phase)),
                        if (!u.adFree) _DockItem(custom: const NoAdsBadge(size: 24), label: s.noAds, onTap: () => showStore(context)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AlbumStrip(key: _kAlbum, content: content, world: world.map((e) => e.id).toList(), collected: p.postcards, title: phase.worldTitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Duration _untilMidnight() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  String _hms(Duration d) {
    if (d.isNegative) return '00:00';
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    return h > 0 ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}' : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

/// One tool in the bottom bar: small icon over its label, the whole cell tappable.
class _DockItem extends StatelessWidget {
  const _DockItem({super.key, this.icon, this.custom, required this.label, required this.onTap});
  final IconData? icon;
  final Widget? custom;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Pressable(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 28,
            child: Center(child: custom ?? Icon(icon, color: Colors.white, size: 26)),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SideBadge extends StatelessWidget {
  const _SideBadge({super.key, this.icon, this.custom, required this.label, required this.onTap, this.dot = false, this.locked = false, this.caption});
  final IconData? icon;
  final Widget? custom;
  final String label;
  final VoidCallback onTap;
  final bool dot;
  final bool locked;
  final String? caption;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            Opacity(
              opacity: locked ? 0.55 : 1,
              child: RoundButton(icon: locked ? Icons.lock_rounded : icon, size: 48, dot: dot, onTap: onTap, child: locked ? null : custom),
            ),
            const SizedBox(height: 3),
            // the label opens the same thing as the icon (players tap the word, not only the circle)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(AppRadius.tile)),
                // long labels ("Gotina rojê") shrink a little instead of being cut off
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    caption ?? label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, shadows: [Shadow(blurRadius: 3)]),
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

class _MiniPostcard extends StatelessWidget {
  const _MiniPostcard({required this.asset, required this.color});
  final String asset;
  final Color color;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 0.12,
    child: Container(
      width: 32,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white, width: 2.5),
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6)],
      ),
      child: Image.asset(asset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
    ),
  );
}

class _AlbumStrip extends ConsumerWidget {
  const _AlbumStrip({super.key, required this.content, required this.world, required this.collected, required this.title});
  final Content content;
  final List<String> world;
  final Set<String> collected;
  final String title;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Pressable(
      onTap: () => Navigator.of(context).push(FadeScaleRoute(child: JourneyScreen(content: content))),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: const Offset(0, -12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                decoration: BoxDecoration(color: AppColors.creamDeep, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  title,
                  style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ),
            // every postcard of this world fits the width; big worlds get smaller cards or scroll
            LayoutBuilder(
              builder: (context, box) {
                const gap = 6.0;
                final n = world.length;
                final fit = (box.maxWidth - gap * (n + 1)) / n;
                final w = fit.clamp(28.0, 40.0);
                final h = w * 1.4;
                Widget card(String id) => Container(
                  width: w,
                  height: h,
                  margin: const EdgeInsets.symmetric(horizontal: gap / 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9DFC8),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3)],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: collected.contains(id)
                      ? Image.asset(
                          content.phaseById(id).thumbAsset,
                          fit: BoxFit.cover,
                          cacheWidth: 120,
                          errorBuilder: (_, __, ___) => ColoredBox(color: content.phaseById(id).accent),
                        )
                      : Icon(Icons.question_mark_rounded, size: w * 0.5, color: const Color(0xFFBFAE8A)),
                );
                return SizedBox(
                  height: h + 4,
                  child: fit >= 28
                      ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final id in world) card(id)])
                      : ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: gap),
                          children: [for (final id in world) card(id)],
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeGift extends ConsumerWidget {
  const _WelcomeGift();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
    return GamePopup(
      title: s.welcomeGift,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RewardChips(
            reward: Reward(stars: u.stars, gems: u.gems, hints: u.hints, hammers: u.hammers),
          ),
          const SizedBox(height: 8),
          const GiftBox(size: 130, lidOpen: 0.25),
          const SizedBox(height: 8),
          Text(
            s.welcomeGiftDesc,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.brownSoft, fontSize: 15, height: 1.45),
          ),
          const SizedBox(height: 14),
          GlossyButton(
            label: s.collect,
            width: 200,
            onTap: () {
              ref.read(audioProvider).play(Sfx.coin);
              Navigator.of(context).pop();
            },
            kind: ButtonKind.primary,
            size: ButtonSize.medium,
          ),
        ],
      ),
    );
  }
}

/// A quiet progress line for the home screen: small icon, thin bar, count.
class _SlimMeter extends StatelessWidget {
  const _SlimMeter({required this.value, required this.max, required this.color, required this.icon, required this.d, this.title});
  final int value;
  final int max;
  final Color color;
  final Widget icon;
  final Dialect d;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final f = max == 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return SizedBox(
      width: 210,
      child: Row(
        children: [
          SizedBox(width: 30, height: 32, child: Center(child: icon)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: d.fontFamily,
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        shadows: const [Shadow(blurRadius: 4)],
                      ),
                    ),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: f),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) =>
                        LinearProgressIndicator(value: v, minHeight: 7, backgroundColor: const Color(0x66000000), valueColor: AlwaysStoppedAnimation(color)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${KurdishText.number(value, d)}/${KurdishText.number(max, d)}',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, shadows: [Shadow(blurRadius: 4)]),
          ),
        ],
      ),
    );
  }
}
