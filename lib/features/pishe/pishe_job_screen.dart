import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'pishe.dart';
import 'pishe_widgets.dart';

/// One career: what it is, what it takes, how to learn it, how to grow, where to find work.
class PisheJobScreen extends ConsumerWidget {
  const PisheJobScreen({super.key, required this.careerId, required this.cat, this.highlight});
  final String careerId;
  final String cat;

  /// The English job title the player tapped, when it is not the career's own title.
  final String? highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    final meta = ref.watch(pisheMetaProvider).value;
    final careers = ref.watch(pisheCategoryProvider(cat));
    final c = meta?.cat(cat);
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            PisheBackdrop(accent: c?.color),
            SafeArea(
              child: careers.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e', style: const TextStyle(color: Colors.white))),
                data: (list) {
                  final k = list.where((x) => x.id == careerId).firstOrNull;
                  if (k == null || meta == null || c == null) return const Center(child: CircularProgressIndicator());
                  return _Body(d: d, s: s, meta: meta, cat: c, k: k, highlight: highlight);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.d, required this.s, required this.meta, required this.cat, required this.k, this.highlight});
  final Dialect d;
  final S s;
  final PisheMeta meta;
  final PisheCategory cat;
  final Career k;
  final String? highlight;
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _tasks = false;
  bool _allTitles = false;
  bool _descEn = false;

  Dialect get d => widget.d;
  S get s => widget.s;
  Career get k => widget.k;
  PisheMeta get meta => widget.meta;

  /// The title shown on top: the tapped job title (with its Kurdish name when known) or the career's.
  Tri get _shown {
    final h = widget.highlight;
    if (h == null) return k.title;
    return k.titles.where((t) => t.en == h).firstOrNull ?? Tri(h, '', '');
  }

  String get _favKey => widget.highlight == null ? k.id : '${k.id}|${widget.highlight}';

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ref.read(audioProvider).play(Sfx.tap);
    showToast(context, s.pisheCopied);
  }

  Future<void> _web() async {
    ref.read(audioProvider).play(Sfx.tap);
    final uri = Uri.https('www.google.com', '/search', {'q': '${_shown.en} career'});
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) _copy(_shown.en);
  }

  void _toggleSave() {
    final key = _favKey;
    final was = ref.read(userProvider).pisheFav.contains(key);
    ref.read(userProvider.notifier).update((u) => was ? u.pisheFav.remove(key) : u.pisheFav.add(key));
    ref.read(audioProvider).play(was ? Sfx.tap : Sfx.coin);
    showToast(context, was ? s.pisheRemovedToast : s.pisheSavedToast);
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(userProvider.select((u) => u.pisheFav.contains(_favKey)));
    final t = _shown;
    final ku = t.ku(d);
    final cat = widget.cat;
    final vocab = meta.vocab;
    String v(String table, int i) => vocab[table]![i].ku(d);
    String vEn(String table, int i) => vocab[table]![i].en;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Row(
              children: [
                RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                const Spacer(),
                RoundButton(
                  icon: Icons.ios_share_rounded,
                  size: 40,
                  label: s.pisheShare,
                  onTap: () => SharePlus.instance.share(ShareParams(text: s.pisheShareText(ku, t.en))),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 30),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // ---- hero
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [cat.color, Color.lerp(cat.color, Colors.black, 0.5)!],
                  ),
                  boxShadow: [BoxShadow(color: cat.color.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(cat.icon, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            cat.name.ku(d),
                            style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      ku,
                      style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.3),
                    ),
                    if (ku != t.en)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SelectableText(
                          t.en,
                          style: const TextStyle(fontFamily: 'Nunito', color: Color(0xE6FFFFFF), fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ),
                    if (widget.highlight != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          s.pisheCareerOf('${k.title.ku(d)}${k.title.hasKu(d) ? ' (${k.title.en})' : ''}'),
                          style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (k.tags.contains('new')) _Tag(icon: Icons.auto_awesome_rounded, text: s.pisheTagNew, d: d),
                        if (k.tags.contains('remote')) _Tag(icon: Icons.wifi_rounded, text: s.pisheTagRemote, d: d),
                        if (k.tags.contains('outdoor')) _Tag(icon: Icons.wb_sunny_rounded, text: s.pisheTagOutdoor, d: d),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _Action(
                            icon: Icons.copy_rounded,
                            label: s.pisheCopy,
                            onTap: () => _showCopyMenu(ku, t.en),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _Action(icon: Icons.travel_explore_rounded, label: s.pisheWebSearch, onTap: _web),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _Action(
                            icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            iconColor: saved ? const Color(0xFFFF6B6B) : Colors.white,
                            label: s.pisheSaved,
                            onTap: _toggleSave,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // ---- what is it
              _Section(
                icon: Icons.info_rounded,
                title: s.pisheWhat,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (k.desc.hasKu(d)) ...[
                      Text(k.desc.ku(d), style: _body(d)),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => setState(() => _descEn = !_descEn),
                        child: Text(
                          _descEn ? s.pisheShowLess : 'English ▾',
                          style: const TextStyle(color: AppColors.sky, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ] else
                      Text(s.pisheEnglishOnly, style: _body(d).copyWith(color: Colors.white60, fontSize: 13)),
                    if (_descEn || !k.desc.hasKu(d))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: SelectableText(k.desc.en, style: _en()),
                        ),
                      ),
                  ],
                ),
              ),
              // ---- future
              _Section(
                icon: Icons.trending_up_rounded,
                title: s.pisheFuture,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GrowthBars(band: k.growth, size: 1.6),
                        const SizedBox(width: 12),
                        Text(
                          s.growthLabel(k.growth),
                          style: TextStyle(fontFamily: d.fontFamily, color: GrowthBars.colorFor(k.growth), fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    if (k.growthPct != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          s.pisheGrowthNote('\u2066${k.growthPct! > 0 ? '+' : ''}${KurdishText.number(k.growthPct!.round(), d)}${d.isRtl ? '٪' : '%'}\u2069'),
                          style: _small(d),
                        ),
                      ),
                  ],
                ),
              ),
              // ---- duties
              if (k.activities.isNotEmpty)
                _Section(
                  icon: Icons.checklist_rounded,
                  title: s.pisheDuties,
                  d: d,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final i in k.activities) _Bullet(text: v('acts', i), en: vEn('acts', i), d: d),
                      if (k.tasks.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => setState(() => _tasks = !_tasks),
                          child: Row(
                            children: [
                              Text(
                                s.pisheTasksEn,
                                style: TextStyle(fontFamily: d.fontFamily, color: AppColors.sky, fontWeight: FontWeight.w800, fontSize: 13.5),
                              ),
                              Icon(_tasks ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: AppColors.sky, size: 20),
                            ],
                          ),
                        ),
                        if (_tasks)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [for (final t in k.tasks) _Bullet(text: t, d: Dialect.kurmanji, latin: true)],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              // ---- what it takes
              _Section(
                icon: Icons.psychology_alt_rounded,
                title: s.pisheSkills,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Chips(items: [for (final i in k.skills) (v('skills', i), vEn('skills', i))], d: d, color: AppColors.gem),
                    if (k.knowledge.isNotEmpty) ...[
                      _Label(text: s.pisheKnowledge, d: d),
                      _Chips(items: [for (final i in k.knowledge) (v('know', i), vEn('know', i))], d: d, color: AppColors.sky),
                    ],
                    if (k.styles.isNotEmpty) ...[
                      _Label(text: s.pisheStyles, d: d),
                      _Chips(items: [for (final i in k.styles) (v('styles', i), vEn('styles', i))], d: d, color: AppColors.gold),
                    ],
                    if (k.interests.isNotEmpty) ...[
                      _Label(text: s.pisheSuits, d: d),
                      for (final i in k.interests) _Bullet(text: v('interests', i), en: vEn('interests', i), d: d),
                    ],
                  ],
                ),
              ),
              // ---- education
              if (k.edu > 0 || k.zone > 0)
                _Section(
                  icon: Icons.school_rounded,
                  title: s.pisheEducation,
                  d: d,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (k.edu > 0 && meta.edu[k.edu] != null) _Bullet(text: meta.edu[k.edu]!.ku(d), en: meta.edu[k.edu]!.en, d: d),
                      if (k.zone > 0 && meta.zones[k.zone] != null)
                        _Bullet(text: '${s.pishePrep}: ${meta.zones[k.zone]!.ku(d)}', en: 'Job Zone ${k.zone}: ${meta.zones[k.zone]!.en}', d: d),
                    ],
                  ),
                ),
              if (k.tech.isNotEmpty)
                _Section(
                  icon: Icons.devices_rounded,
                  title: s.pisheTech,
                  d: d,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final t in k.tech) _EnChip(text: t, onTap: () => _copy(t))],
                    ),
                  ),
                ),
              // ---- learn / grow / find
              _Section(
                icon: Icons.lightbulb_rounded,
                title: s.pisheLearn,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (k.zone > 0) _Step(n: 1, text: meta.zoneLearn(k.zone, d), d: d),
                    _Step(n: k.zone > 0 ? 2 : 1, text: meta.catLearn(k.cat, d), d: d),
                    _Step(n: k.zone > 0 ? 3 : 2, text: s.pisheSearchTip(t.en), d: d, copy: () => _copy('${t.en} course')),
                  ],
                ),
              ),
              _Section(
                icon: Icons.workspace_premium_rounded,
                title: s.pishePro,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (k.zone > 0) _Step(n: 1, text: meta.zonePro(k.zone, d), d: d),
                    if (k.skills.isNotEmpty)
                      _Step(n: k.zone > 0 ? 2 : 1, text: s.pisheStrengthen([for (final i in k.skills.take(3)) v('skills', i)].join(d.isRtl ? '، ' : ', ')), d: d),
                    _Step(n: k.zone > 0 ? 3 : 2, text: meta.englishTip(d), d: d),
                  ],
                ),
              ),
              _Section(
                icon: Icons.travel_explore_rounded,
                title: s.pisheFind,
                d: d,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bullet(text: meta.catFind(k.cat, d), d: d),
                    if (k.tags.contains('remote')) _Bullet(text: meta.findRemote(d), d: d),
                    _Bullet(text: meta.findCommon(d), d: d),
                  ],
                ),
              ),
              // ---- other titles
              if (k.titles.isNotEmpty || k.altTitles.isNotEmpty) _otherTitles(),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _otherTitles() {
    final named = k.titles;
    final limit = _allTitles ? 100000 : 12;
    final alts = k.altTitles;
    final shownAlts = alts.take(_allTitles ? alts.length : (limit - named.length).clamp(0, 12)).toList();
    final hidden = (named.length > limit ? named.length - limit : 0) + alts.length - shownAlts.length;
    return _Section(
      icon: Icons.badge_rounded,
      title: s.pisheOtherTitles,
      d: d,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in named.take(limit))
            _TitleRow(
              t: t,
              d: d,
              onTap: () => _copy(t.hasKu(d) ? '${t.ku(d)} (${t.en})' : t.en),
            ),
          if (shownAlts.isNotEmpty) ...[
            _Label(text: s.pisheOtherTitlesEn, d: d),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final a in shownAlts) _EnChip(text: a, onTap: () => _copy(a))],
              ),
            ),
          ],
          if (hidden > 0 || _allTitles)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: () => setState(() => _allTitles = !_allTitles),
                child: Text(
                  _allTitles ? s.pisheShowLess : s.pisheMoreTitles(hidden),
                  style: TextStyle(fontFamily: d.fontFamily, color: AppColors.sky, fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showCopyMenu(String ku, String en) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))),
      builder: (ctx) => Directionality(
        textDirection: d.textDirection,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              for (final (label, text) in [(s.pisheCopyKu, ku), (s.pisheCopyEn, en), (s.pisheCopyBoth, '$ku ($en)')])
                ListTile(
                  leading: const Icon(Icons.copy_rounded, color: AppColors.brown),
                  title: Text(label, style: TextStyle(fontFamily: d.fontFamily, color: AppColors.brown, fontWeight: FontWeight.w800)),
                  subtitle: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.brownSoft)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _copy(text);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle _body(Dialect d) => TextStyle(fontFamily: d.fontFamily, color: const Color(0xF2FFFFFF), fontSize: 15.5, height: 1.65, fontWeight: FontWeight.w600);
TextStyle _small(Dialect d) => TextStyle(fontFamily: d.fontFamily, color: Colors.white60, fontSize: 12.5, height: 1.5);
TextStyle _en() => const TextStyle(fontFamily: 'Nunito', color: Color(0xCCFFFFFF), fontSize: 14, height: 1.5);

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.child, required this.d});
  final IconData icon;
  final String title;
  final Widget child;
  final Dialect d;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(
      color: const Color(0x17FFFFFF),
      borderRadius: BorderRadius.circular(AppRadius.card - 4),
      border: Border.all(color: Colors.white12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontFamily: d.fontFamily, color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.d});
  final String text;
  final Dialect d;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      text,
      style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
    ),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.d, this.en, this.latin = false});
  final String text;
  final String? en;
  final Dialect d;
  final bool latin;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Icon(Icons.circle, size: 6, color: AppColors.gold),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: latin ? _en() : _body(d).copyWith(fontSize: 14.5, height: 1.55)),
              if (en != null && en != text)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(en!, style: const TextStyle(fontFamily: 'Nunito', color: Colors.white54, fontSize: 11.5, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text, required this.d, this.copy});
  final int n;
  final String text;
  final Dialect d;
  final VoidCallback? copy;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.only(top: 2),
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
          child: Text(
            KurdishText.number(n, d),
            style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 13),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: _body(d).copyWith(fontSize: 14.5, height: 1.55))),
        if (copy != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.copy_rounded, color: Colors.white70, size: 18),
            onPressed: copy,
          ),
      ],
    ),
  );
}

class _Chips extends StatelessWidget {
  const _Chips({required this.items, required this.d, required this.color});
  final List<(String, String)> items;
  final Dialect d;
  final Color color;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final (ku, en) in items)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.tile),
            border: Border.all(color: color.withValues(alpha: 0.55)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ku, style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
              if (en != ku)
                Text(en, style: const TextStyle(fontFamily: 'Nunito', color: Colors.white60, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
    ],
  );
}

class _EnChip extends StatelessWidget {
  const _EnChip({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: const Color(0x22FFFFFF), borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(text, style: const TextStyle(fontFamily: 'Nunito', color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
    ),
  );
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.t, required this.d, required this.onTap});
  final Tri t;
  final Dialect d;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(Icons.work_outline_rounded, size: 16, color: Colors.white54),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (t.hasKu(d))
                  Text(t.ku(d), style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800)),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    t.en,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      color: t.hasKu(d) ? Colors.white60 : Colors.white,
                      fontSize: t.hasKu(d) ? 12 : 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.copy_rounded, size: 15, color: Colors.white38),
        ],
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, required this.d});
  final IconData icon;
  final String text;
  final Dialect d;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: const Color(0x33000000), borderRadius: BorderRadius.circular(AppRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap, this.iconColor = Colors.white});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );
}
