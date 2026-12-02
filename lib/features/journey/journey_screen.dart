import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import 'cultural_info_sheet.dart';
import 'phase_screens.dart';

/// Vertical journey through the five worlds and 30 phases, plus the postcard album.
class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key, required this.content});
  final Content content;
  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  bool _album = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final p = ref.watch(userProvider).prog(d);
    final level = p.level;
    final worlds = widget.content.worlds;
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(
                  children: [
                    RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                    Expanded(
                      child: Column(
                        children: [
                          Text(s.journeyTitle, style: AppTheme.title(d, 22)),
                          Text(
                            s.journeySubtitle,
                            style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 52),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(24)),
                child: Row(
                  children: [
                    _Tab(label: s.journey, selected: !_album, onTap: () => setState(() => _album = false)),
                    _Tab(
                      label: '${s.postcards} ${s.postcardCount(p.postcards.length, widget.content.phases.length)}',
                      selected: _album,
                      onTap: () => setState(() => _album = true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _album
                    ? _Album(content: widget.content, collected: p.postcards)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        children: [
                          for (final w in worlds) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                              child: Row(
                                children: [
                                  Container(width: 4, height: 22, color: w.first.accent),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(w.first.worldTitle, style: AppTheme.title(d, 20))),
                                  Text(
                                    s.levelsRange(w.first.levelStart, w.last.levelEnd),
                                    style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.w700, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            for (final ph in w) _PhaseCard(phase: ph, level: level),
                          ],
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

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: selected ? AppColors.cream : Colors.transparent, borderRadius: BorderRadius.circular(20)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w900, color: selected ? AppColors.brown : Colors.white70),
        ),
      ),
    ),
  );
}

class _PhaseCard extends ConsumerWidget {
  const _PhaseCard({required this.phase, required this.level});
  final Phase phase;
  final int level;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final done = level > phase.levelEnd;
    final current = level >= phase.levelStart && level <= phase.levelEnd;
    final locked = level < phase.levelStart;
    final progress = done ? phase.levelCount : (current ? level - phase.levelStart : 0);
    Widget img = Image.asset(
      phase.thumbAsset,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => ColoredBox(color: phase.accent),
    );
    if (locked) {
      img = ColorFiltered(
        colorFilter: const ColorFilter.matrix([0.25, 0.25, 0.25, 0, 30, 0.25, 0.25, 0.25, 0, 30, 0.25, 0.25, 0.25, 0, 34, 0, 0, 0, 1, 0]),
        child: img,
      );
    }
    return Pressable(
      onTap: locked ? null : () => showCulturalInfo(context, phase),
      child: Container(
        height: 104,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: current ? AppColors.gold : Colors.white12, width: current ? 2.5 : 1),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            img,
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [Colors.black.withValues(alpha: 0.8), Colors.black.withValues(alpha: 0.1)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(phase.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.title(d, 20)),
                        Text(
                          phase.regionTag,
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.levelsRange(phase.levelStart, phase.levelEnd),
                          style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  if (locked)
                    const Icon(Icons.lock_rounded, color: Colors.white70, size: 30)
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: done ? AppColors.emerald : const Color(0xCC0F1724), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (done) const Icon(Icons.check_rounded, size: 16),
                          Text(
                            ' ${KurdishText.number(progress, d)}/${KurdishText.number(phase.levelCount, d)}',
                            style: const TextStyle(fontWeight: FontWeight.w900),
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
    );
  }
}

class _Album extends ConsumerWidget {
  const _Album({required this.content, required this.collected});
  final Content content;
  final Set<String> collected;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
      children: [
        for (final w in content.worlds) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Text(w.first.worldTitle, style: AppTheme.title(d, 18)),
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.62,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final ph in w)
                Pressable(
                  onTap: collected.contains(ph.id) ? () => showCulturalInfo(context, ph) : null,
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (_, c) => Postcard(phase: ph, width: c.maxHeight / 1.55, stamped: true, locked: !collected.contains(ph.id)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        collected.contains(ph.id) ? ph.title : '?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
