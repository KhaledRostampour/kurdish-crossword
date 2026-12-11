import '../../core/l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/share/screen_share.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'gulcin.dart';

enum _Filter { all, poems, modern, proverbs, sayings, favs }

/// "Gulçin": poems and beautiful sayings, one per page over a painted landscape.
/// Swipe up for the next one; each page can be saved or shared.
class GulcinScreen extends ConsumerStatefulWidget {
  const GulcinScreen({super.key});
  @override
  ConsumerState<GulcinScreen> createState() => _GulcinScreenState();
}

class _GulcinScreenState extends ConsumerState<GulcinScreen> {
  final _capture = GlobalKey<ShareCaptureState>();
  late final Dialect d = ref.read(dialectProvider);
  late _Filter _filter = _Filter.values.asNameMap()[ref.read(userProvider).prog(d).gulcinAt['_filter']] ?? _Filter.all;
  PageController? _pages;
  int _page = 0;
  bool _chrome = true;
  bool _moved = false;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  List<GulcinItem> _visible(List<GulcinItem> all, Set<String> favs) => switch (_filter) {
    _Filter.all => all,
    _Filter.poems => all.where((g) => g.cat == 'poem').toList(),
    _Filter.modern => all.where((g) => g.cat == 'modern').toList(),
    _Filter.proverbs => all.where((g) => g.cat == 'proverb').toList(),
    _Filter.sayings => all.where((g) => g.cat == 'wisdom').toList(),
    _Filter.favs => all.where((g) => favs.contains(g.id)).toList(),
  };

  /// Where reading resumes in a category: the item read last time, else the first one.
  int _resume(List<GulcinItem> items) {
    final id = ref.read(userProvider).prog(d).gulcinAt[_filter.name];
    return id == null ? 0 : items.indexWhere((g) => g.id == id).clamp(0, items.length);
  }

  void _setFilter(_Filter f, List<GulcinItem> all) {
    ref.read(audioProvider).play(Sfx.tap);
    setState(() {
      _filter = f;
      final items = _visible(all, ref.read(userProvider).prog(d).gulcinFav);
      _page = items.isEmpty ? 0 : _resume(items).clamp(0, items.length - 1);
      _pages?.dispose();
      _pages = PageController(initialPage: _page);
    });
    ref.read(userProvider.notifier).update((u) => u.prog(d).gulcinAt['_filter'] = f.name);
  }

  void _onPage(List<GulcinItem> items, int i) {
    setState(() {
      _page = i;
      _moved = true;
    });
    ref.read(userProvider.notifier).update((u) => u.prog(d).gulcinAt[_filter.name] = items[i].id);
  }

  void _goPage(int i) {
    ref.read(audioProvider).play(Sfx.tap);
    _pages?.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  /// Jump anywhere in the category with a slider.
  Future<void> _jump(S s, int count) async {
    if (count < 2) return;
    var v = _page.clamp(0, count - 1).toDouble();
    final go = await showGamePopup<int>(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) => GamePopup(
          title: s.gulcin,
          onClose: () => Navigator.pop(ctx),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${s.n(v.round() + 1)} / ${s.n(count)}', style: AppText.bodyStrong),
              Directionality(
                textDirection: d.textDirection,
                child: Slider(
                  value: v,
                  min: 0,
                  max: (count - 1).toDouble(),
                  divisions: count - 1,
                  activeColor: AppColors.gold,
                  onChanged: (x) => set(() => v = x),
                ),
              ),
              const SizedBox(height: 6),
              GlossyButton(label: s.open, onTap: () => Navigator.pop(ctx, v.round()), kind: ButtonKind.primary, size: ButtonSize.small, width: 180),
            ],
          ),
        ),
      ),
    );
    if (go != null) _pages?.jumpToPage(go);
  }

  int _countOf(List<GulcinItem> all, _Filter f) {
    final keep = _filter;
    _filter = f;
    final n = _visible(all, const {}).length;
    _filter = keep;
    return n;
  }

  void _toggleFav(GulcinItem g) {
    final s = ref.read(stringsProvider);
    final has = ref.read(userProvider).prog(d).gulcinFav.contains(g.id);
    ref.read(audioProvider).play(has ? Sfx.tap : Sfx.star);
    ref.read(userProvider.notifier).update((u) {
      final f = u.prog(d).gulcinFav;
      has ? f.remove(g.id) : f.add(g.id);
    });
    if (!has) showToast(context, s.addedToFavs);
  }

  Future<void> _share(GulcinItem g) async {
    final s = ref.read(stringsProvider);
    setState(() => _chrome = false);
    await WidgetsBinding.instance.endOfFrame;
    final ok = await _capture.currentState?.share('«${g.text.replaceAll('\n', ' / ')}»\n${s.shareGulcin(g.author)}') ?? false;
    if (mounted) setState(() => _chrome = true);
    if (ok && mounted) showToast(context, s.captionCopied);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final favs = ref.watch(userProvider.select((u) => u.prog(d).gulcinFav));
    final all = ref.watch(gulcinProvider(d)).value;
    final items = all == null ? const <GulcinItem>[] : _visible(all, favs);
    if (all != null && _pages == null) {
      _page = items.isEmpty ? 0 : _resume(items).clamp(0, items.length - 1);
      _pages = PageController(initialPage: _page);
    }
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: ShareCapture(
          key: _capture,
          brand: s.shareBrand,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (items.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      all == null ? '' : (_filter == _Filter.favs ? s.noFavsYet : s.gulcinComing),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.6, fontWeight: FontWeight.w700),
                    ),
                  ),
                )
              else
                PageView.builder(
                  key: ValueKey(_filter),
                  controller: _pages,
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  onPageChanged: (i) => _onPage(items, i),
                  itemBuilder: (_, i) => GestureDetector(
                    onDoubleTap: () => _toggleFav(items[i]),
                    child: _Page(item: items[i], dialect: d),
                  ),
                ),
              if (_chrome && items.length > 1)
                PositionedDirectional(
                  end: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RoundButton(icon: Icons.keyboard_arrow_up_rounded, size: 40, onTap: _page > 0 ? () => _goPage(_page - 1) : null),
                        const SizedBox(height: 10),
                        RoundButton(icon: Icons.keyboard_arrow_down_rounded, size: 40, onTap: _page < items.length - 1 ? () => _goPage(_page + 1) : null),
                      ],
                    ),
                  ),
                ),
              if (_chrome)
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
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.gulcin, style: AppTheme.title(d, 22)),
                                  Text(
                                    s.gulcinSub,
                                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            if (items.isNotEmpty)
                              // where the reader is in this category, so they know they resumed
                              Pressable(
                                onTap: () => _jump(s, items.length),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0x66000000),
                                    borderRadius: BorderRadius.circular(AppRadius.pill),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Text(
                                    '${s.n(_page.clamp(0, items.length - 1) + 1)} / ${s.n(items.length)}',
                                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // all filters stay visible (a scrolling row hid the last ones on narrow phones)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          runSpacing: 6,
                          children: [
                            for (final (f, label) in [
                              (_Filter.all, s.filterAll),
                              (_Filter.poems, s.filterPoems),
                              (_Filter.modern, s.filterModern),
                              (_Filter.proverbs, s.filterProverbs),
                              (_Filter.sayings, s.filterSayings),
                              (_Filter.favs, s.filterFavs),
                            ])
                              if (all != null && (f == _Filter.all || f == _Filter.favs || _countOf(all, f) > 0))
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: Pressable(
                                    onTap: () => _setFilter(f, all),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _filter == f ? AppColors.gold : const Color(0x66000000),
                                        borderRadius: BorderRadius.circular(AppRadius.pill),
                                        border: Border.all(color: Colors.white24),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (f == _Filter.favs) ...[
                                            Icon(Icons.favorite_rounded, size: 15, color: _filter == f ? AppColors.brown : Colors.white),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            label,
                                            style: TextStyle(color: _filter == f ? AppColors.brown : Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (items.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RoundButton(
                                icon: favs.contains(items[_page.clamp(0, items.length - 1)].id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                iconColor: favs.contains(items[_page.clamp(0, items.length - 1)].id) ? AppColors.ruby : Colors.white,
                                size: 52,
                                onTap: () => _toggleFav(items[_page.clamp(0, items.length - 1)]),
                              ),
                              const SizedBox(width: 22),
                              RoundButton(icon: Icons.ios_share_rounded, size: 52, onTap: () => _share(items[_page.clamp(0, items.length - 1)])),
                            ],
                          ),
                        ),
                      if (items.length > 1 && !_moved)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.keyboard_double_arrow_up_rounded, color: Colors.white70, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                s.swipeUp,
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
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
}

/// One item: painted landscape, darkened, with the lines centred over it.
class _Page extends StatelessWidget {
  const _Page({required this.item, required this.dialect});
  final GulcinItem item;
  final Dialect dialect;

  @override
  Widget build(BuildContext context) {
    final lines = item.text.split('\n');
    final longest = lines.fold<int>(0, (m, l) => l.length > m ? l.length : m);
    // Several short lines (verse): one row each, shrunk to fit. Long prose wraps normally.
    final fitLines = lines.length > 1 && longest <= 60;
    final size = fitLines ? (lines.length > 4 ? 19.0 : 21.0) : (item.text.length > 160 ? 17.0 : (item.text.length > 90 ? 20.0 : 23.0));
    // Poems keep their own direction (a Kurmanji excerpt inside the Sorani app reads left to right).
    final rtl = RegExp('[؀-ۿ]').hasMatch(item.text);
    final style = TextStyle(
      fontFamily: rtl ? 'Vazirmatn' : 'Nunito',
      color: Colors.white,
      fontSize: size,
      height: fitLines ? 1.9 : 1.7,
      fontWeight: FontWeight.w800,
      shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 12, offset: Offset(0, 2))],
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(item.bgAsset, fit: BoxFit.cover, alignment: Alignment.bottomCenter, cacheWidth: 720),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99000000), Color(0x8C0F1724), Color(0xB30F1724), Color(0xE60F1724)],
              stops: [0.0, 0.35, 0.7, 1.0],
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 130, 22, 130),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.isPoem ? Icons.local_florist_rounded : Icons.format_quote_rounded, color: AppColors.gold, size: 34),
                const SizedBox(height: 14),
                Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: fitLines
                      // a verse line stays one line: it shrinks to fit instead of breaking in two
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final l in item.text.split('\n'))
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(l, maxLines: 1, softWrap: false, textAlign: TextAlign.center, style: style),
                              ),
                          ],
                        )
                      : Text(item.text, textAlign: TextAlign.center, style: style),
                ),
                const SizedBox(height: 22),
                Container(
                  width: 46,
                  height: 3,
                  decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 12),
                if (item.author.isNotEmpty)
                  Text(
                    item.author,
                    textAlign: TextAlign.center,
                    style: AppTheme.title(dialect, 20, color: AppColors.gold),
                  ),
                if (item.work.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.work,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
