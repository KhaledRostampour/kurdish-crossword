import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'pishe.dart';
import 'pishe_job_screen.dart';
import 'pishe_widgets.dart';

enum _Filter { all, saved, isNew, remote, growing, recent }

/// One searchable job title (a career's own title, a common title or an English alternative).
class _TitleHit {
  _TitleHit(this.careerId, this.cat, this.title, this.key);
  final String careerId;
  final String cat;
  final Tri title;
  final String key;
}

/// Every job title of every category, folded for search. Loaded the first time someone searches.
final _allTitlesProvider = FutureProvider<List<_TitleHit>>((ref) async {
  final meta = await ref.watch(pisheMetaProvider.future);
  final out = <_TitleHit>[];
  for (final c in meta.cats) {
    final careers = await ref.watch(pisheCategoryProvider(c.id).future);
    for (final k in careers) {
      for (final t in k.titles) {
        out.add(_TitleHit(k.id, c.id, t, pisheFold('${t.en} ${t.ckb} ${t.kmr}')));
      }
      for (final a in k.altTitles) {
        out.add(_TitleHit(k.id, c.id, Tri(a, '', ''), pisheFold(a)));
      }
    }
  }
  return out;
});

/// Pîşe: the careers library. Categories, search, saved careers; nothing to unlock.
class PisheScreen extends ConsumerStatefulWidget {
  const PisheScreen({super.key});
  @override
  ConsumerState<PisheScreen> createState() => _PisheScreenState();
}

class _PisheScreenState extends ConsumerState<PisheScreen> {
  final _search = TextEditingController();
  String _q = '';
  _Filter _filter = _Filter.all;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!ref.read(userProvider).pisheOpened) ref.read(userProvider.notifier).update((u) => u.pisheOpened = true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () => setState(() => _q = pisheFold(v.trim())));
  }

  void _setFilter(_Filter f) {
    ref.read(audioProvider).play(Sfx.tap);
    setState(() => _filter = _filter == f && f != _Filter.all ? _Filter.all : f);
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    final meta = ref.watch(pisheMetaProvider);
    final index = ref.watch(pisheIndexProvider);
    final saved = ref.watch(userProvider.select((u) => u.pisheFav));
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            const PisheBackdrop(),
            SafeArea(
              child: switch ((meta, index)) {
                (AsyncData(value: final m), AsyncData(value: final all)) => _body(context, d, s, m, all, saved),
                (AsyncError(:final error), _) || (_, AsyncError(:final error)) => Center(
                  child: Text('$error', style: const TextStyle(color: Colors.white)),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Dialect d, S s, PisheMeta m, List<CareerEntry> all, List<String> saved) {
    final searching = _q.length >= 2;
    final showCats = !searching && _filter == _Filter.all;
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
                  icon: Icons.favorite_rounded,
                  size: 40,
                  iconColor: saved.isEmpty ? Colors.white : AppColors.ruby,
                  badge: saved.isEmpty ? null : KurdishText.number(saved.length, d),
                  onTap: () => _setFilter(_Filter.saved),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _Header(d: d, s: s, meta: m)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              controller: _search,
              onChanged: _onQuery,
              textInputAction: TextInputAction.search,
              style: TextStyle(fontFamily: d.fontFamily, color: AppColors.ink, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: s.pisheSearch,
                hintStyle: TextStyle(fontFamily: d.fontFamily, color: AppColors.brownSoft),
                filled: true,
                fillColor: AppColors.ivory,
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.brownSoft),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.brownSoft),
                        onPressed: () {
                          _search.clear();
                          setState(() => _q = '');
                        },
                      ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.pill + 6), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                PisheChip(d: d, label: s.pisheAll, selected: _filter == _Filter.all, onTap: () => _setFilter(_Filter.all), icon: Icons.grid_view_rounded),
                PisheChip(d: d, label: s.pisheSaved, selected: _filter == _Filter.saved, onTap: () => _setFilter(_Filter.saved), icon: Icons.favorite_rounded),
                PisheChip(d: d, label: s.pisheNew, selected: _filter == _Filter.isNew, onTap: () => _setFilter(_Filter.isNew), icon: Icons.auto_awesome_rounded),
                PisheChip(d: d, label: s.pisheRemote, selected: _filter == _Filter.remote, onTap: () => _setFilter(_Filter.remote), icon: Icons.wifi_rounded),
                PisheChip(d: d, label: s.pisheGrowing, selected: _filter == _Filter.growing, onTap: () => _setFilter(_Filter.growing), icon: Icons.trending_up_rounded),
                PisheChip(d: d, label: s.pisheRecent, selected: _filter == _Filter.recent, onTap: () => _setFilter(_Filter.recent), icon: Icons.history_rounded),
              ],
            ),
          ),
        ),
        if (showCats) ..._categoryGrid(context, d, s, m) else ..._results(context, d, s, m, all, saved),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Text(s.pisheSource, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 11, height: 1.5)),
          ),
        ),
      ],
    );
  }

  List<Widget> _categoryGrid(BuildContext context, Dialect d, S s, PisheMeta m) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisExtent: 128, mainAxisSpacing: 10, crossAxisSpacing: 10),
        delegate: SliverChildBuilderDelegate((context, i) {
          final c = m.cats[i];
          return Pressable(
            onTap: () {
              ref.read(audioProvider).play(Sfx.tap);
              Navigator.of(context).push(FadeScaleRoute(child: PisheCategoryScreen(cat: c)));
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.card - 4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [c.color, Color.lerp(c.color, Colors.black, 0.45)!],
                ),
                boxShadow: [BoxShadow(color: c.color.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Stack(
                children: [
                  PositionedDirectional(end: -8, bottom: -10, child: Icon(c.icon, size: 72, color: Colors.white.withValues(alpha: 0.16))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(c.icon, color: Colors.white, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        c.name.ku(d),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, height: 1.25),
                      ),
                      const Spacer(),
                      Text(
                        s.titlesN(c.titles),
                        style: TextStyle(fontFamily: d.fontFamily, color: const Color(0xD9FFFFFF), fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }, childCount: m.cats.length),
      ),
    ),
  ];

  List<Widget> _results(BuildContext context, Dialect d, S s, PisheMeta m, List<CareerEntry> all, List<String> saved) {
    final byId = {for (final e in all) e.id: e};
    final savedIds = {for (final f in saved) f.split('|').first};
    final recent = ref.read(userProvider).pisheRecent;
    Iterable<CareerEntry> list = switch (_filter) {
      _Filter.all => all,
      _Filter.saved => [for (final f in saved.reversed) ?byId[f.split('|').first]],
      _Filter.isNew => all.where((e) => e.tags.contains('new')),
      _Filter.remote => all.where((e) => e.tags.contains('remote')),
      _Filter.growing => all.where((e) => e.growth >= 4).toList()..sort((a, b) => b.growth.compareTo(a.growth)),
      _Filter.recent => [for (final id in recent.reversed) ?byId[id]],
    };
    if (_filter == _Filter.saved) {
      // a saved job title shows under its own name
      final seen = <String>{};
      list = [
        for (final f in saved.reversed)
          if (byId[f.split('|').first] != null && seen.add(f)) byId[f.split('|').first]!,
      ];
    }
    final searching = _q.length >= 2;
    final careers = searching
        ? list.where((e) => pisheFold('${e.title.en} ${e.title.ckb} ${e.title.kmr}').contains(_q)).toList()
        : list.toList();
    final widgets = <Widget>[];
    if (_filter == _Filter.saved && saved.isEmpty) {
      widgets.add(_Empty(text: s.pisheNoSaved, d: d));
    }
    for (var i = 0; i < careers.length; i++) {
      final e = careers[i];
      final cat = m.cat(e.cat);
      String? sub;
      Tri title = e.title;
      if (_filter == _Filter.saved) {
        final f = saved.reversed.elementAt(i);
        final parts = f.split('|');
        if (parts.length > 1) {
          title = Tri(parts[1], '', '');
          sub = s.pisheCareerOf(e.title.ku(d));
        }
      }
      widgets.add(
        CareerTile(
          d: d,
          s: s,
          title: title,
          subtitle: sub ?? cat.name.ku(d),
          growth: e.growth,
          tags: e.tags,
          color: cat.color,
          icon: cat.icon,
          saved: savedIds.contains(e.id) && _filter != _Filter.saved,
          onTap: () => openCareer(context, ref, e.id, e.cat, highlight: sub == null ? null : title.en),
        ),
      );
    }
    if (searching) {
      final more = ref.watch(_allTitlesProvider);
      final shown = careers.map((e) => e.id).toSet();
      more.when(
        loading: () => widgets.add(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Text(s.pisheSearching, style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70)),
              ],
            ),
          ),
        ),
        error: (_, _) {},
        data: (hits) {
          final allowed = _filter == _Filter.all ? null : list.map((e) => e.id).toSet();
          var n = 0;
          final seenTitle = <String>{};
          for (final h in hits) {
            if (n >= 300) break;
            if (allowed != null && !allowed.contains(h.careerId)) continue;
            if (!h.key.contains(_q) || !seenTitle.add('${h.careerId}|${h.title.en}')) continue;
            final e = byId[h.careerId];
            if (e == null) continue;
            if (shown.contains(e.id) && h.title.en == e.title.en) continue;
            final cat = m.cat(h.cat);
            n++;
            widgets.add(
              CareerTile(
                d: d,
                s: s,
                title: h.title,
                subtitle: s.pisheCareerOf(e.title.ku(d)),
                growth: e.growth,
                tags: e.tags,
                color: cat.color,
                icon: cat.icon,
                onTap: () => openCareer(context, ref, e.id, e.cat, highlight: h.title.en),
              ),
            );
          }
        },
      );
      if (widgets.isEmpty || (more.hasValue && widgets.isEmpty)) widgets.add(_Empty(text: s.pisheNoResults, d: d));
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        sliver: SliverList(delegate: SliverChildBuilderDelegate((_, i) => widgets[i], childCount: widgets.length)),
      ),
    ];
  }
}

/// Opens a career page; [highlight] is the job title the player tapped, if not the career's own.
Future<void> openCareer(BuildContext context, WidgetRef ref, String id, String cat, {String? highlight}) {
  ref.read(audioProvider).play(Sfx.tap);
  ref.read(userProvider.notifier).update((u) {
    u.pisheRecent
      ..remove(id)
      ..add(id);
    if (u.pisheRecent.length > 30) u.pisheRecent.removeAt(0);
  });
  return Navigator.of(context).push(FadeScaleRoute(child: PisheJobScreen(careerId: id, cat: cat, highlight: highlight)));
}

class _Header extends StatelessWidget {
  const _Header({required this.d, required this.s, required this.meta});
  final Dialect d;
  final S s;
  final PisheMeta meta;
  @override
  Widget build(BuildContext context) {
    Widget stat(int v, String label) => Expanded(
      child: Column(
        children: [
          Text(KurdishText.number(v, d), style: AppTheme.title(d, 20, color: AppColors.gold)),
          Text(
            label,
            style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldDeep]),
            boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 16)],
          ),
          child: const Icon(Icons.work_rounded, color: Colors.white, size: 34),
        ),
        const SizedBox(height: 4),
        Text(s.pishe, style: AppTheme.title(d, 30)),
        Text(
          s.pisheSub,
          style: TextStyle(fontFamily: d.fontFamily, color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w800),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 6, 26, 8),
          child: Text(
            s.pisheIntro,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70, fontSize: 13.5, height: 1.5, fontWeight: FontWeight.w600),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 22),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: const Color(0x1AFFFFFF), borderRadius: BorderRadius.circular(AppRadius.card - 6)),
          child: Row(
            children: [
              stat(meta.titleCount, s.pisheStatTitles),
              stat(meta.careerCount, s.pisheStatCareers),
              stat(meta.cats.length, s.pisheStatCats),
            ],
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, required this.d});
  final String text;
  final Dialect d;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
    child: Column(
      children: [
        const Icon(Icons.travel_explore_rounded, color: Colors.white38, size: 48),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: d.fontFamily, color: Colors.white70, fontSize: 14.5, height: 1.5),
        ),
      ],
    ),
  );
}

/// One category: its careers (best future first), or every job title in it.
class PisheCategoryScreen extends ConsumerStatefulWidget {
  const PisheCategoryScreen({super.key, required this.cat});
  final PisheCategory cat;
  @override
  ConsumerState<PisheCategoryScreen> createState() => _PisheCategoryScreenState();
}

class _PisheCategoryScreenState extends ConsumerState<PisheCategoryScreen> {
  bool _titles = false;

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    final c = widget.cat;
    final careers = ref.watch(pisheCategoryProvider(c.id));
    final savedIds = {for (final f in ref.watch(userProvider.select((u) => u.pisheFav))) f.split('|').first};
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            PisheBackdrop(accent: c.color),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                    child: Row(
                      children: [
                        RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                        const SizedBox(width: 4),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(12)),
                          child: Icon(c.icon, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name.ku(d),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, height: 1.25),
                              ),
                              Text(
                                c.name.en,
                                style: const TextStyle(fontFamily: 'Nunito', color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: Row(
                      children: [
                        PisheChip(d: d, label: s.careersN(c.careers), selected: !_titles, onTap: () => setState(() => _titles = false), icon: Icons.work_rounded),
                        PisheChip(d: d, label: s.titlesN(c.titles), selected: _titles, onTap: () => setState(() => _titles = true), icon: Icons.list_rounded),
                      ],
                    ),
                  ),
                  Expanded(
                    child: careers.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e', style: const TextStyle(color: Colors.white))),
                      data: (list) {
                        if (!_titles) {
                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final k = list[i];
                              final n = k.titles.length + k.altTitles.length;
                              return CareerTile(
                                d: d,
                                s: s,
                                title: k.title,
                                subtitle: n == 0 ? null : s.pisheMoreTitles(n),
                                growth: k.growth,
                                tags: k.tags,
                                color: c.color,
                                icon: c.icon,
                                saved: savedIds.contains(k.id),
                                onTap: () => openCareer(context, ref, k.id, c.id),
                              );
                            },
                          );
                        }
                        // every job title of the category: Kurdish-named ones first
                        final rows = <(Career, Tri)>[
                          for (final k in list) ...[(k, k.title), for (final t in k.titles) (k, t)],
                          for (final k in list)
                            for (final a in k.altTitles) (k, Tri(a, '', '')),
                        ];
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          itemCount: rows.length,
                          itemBuilder: (_, i) {
                            final (k, t) = rows[i];
                            final own = identical(t, k.title);
                            return CareerTile(
                              d: d,
                              s: s,
                              title: t,
                              subtitle: own ? null : s.pisheCareerOf(k.title.ku(d)),
                              growth: k.growth,
                              tags: k.tags,
                              color: c.color,
                              icon: c.icon,
                              onTap: () => openCareer(context, ref, k.id, c.id, highlight: own ? null : t.en),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
