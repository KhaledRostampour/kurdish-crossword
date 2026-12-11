import 'package:flutter/material.dart';

import '../../core/l10n/dialect.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import 'pishe.dart';

/// The deep blue-to-teal backdrop every Pîşe page shares.
class PisheBackdrop extends StatelessWidget {
  const PisheBackdrop({super.key, this.accent});
  final Color? accent;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(const Color(0xFF0E4A5C), accent, accent == null ? 0 : 0.35)!, const Color(0xFF13293D), AppColors.night],
            ),
          ),
        ),
      ),
      const Positioned.fill(child: IgnorePointer(child: AmbientParticles(count: 10))),
    ],
  );
}

/// Five small bars: how fast the career is expected to grow.
class GrowthBars extends StatelessWidget {
  const GrowthBars({super.key, required this.band, this.size = 1});
  final int band;
  final double size;
  static Color colorFor(int b) => switch (b) {
    1 => const Color(0xFFEF6B5E),
    2 => const Color(0xFFF5B83D),
    3 => const Color(0xFF9AD05A),
    4 => const Color(0xFF3CCB7F),
    5 => const Color(0xFF2ED3B7),
    _ => Colors.white38,
  };
  @override
  Widget build(BuildContext context) {
    final c = colorFor(band);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 1; i <= 5; i++)
            Container(
              width: 4 * size,
              height: (5 + i * 2.6) * size,
              margin: EdgeInsets.symmetric(horizontal: 0.9 * size),
              decoration: BoxDecoration(color: i <= band ? c : Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
        ],
      ),
    );
  }
}

/// Small round tag icons: online, new opportunity, outdoors.
class TagIcons extends StatelessWidget {
  const TagIcons({super.key, required this.tags});
  final Set<String> tags;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (tags.contains('new')) const _Dot(icon: Icons.auto_awesome_rounded, color: AppColors.gold),
      if (tags.contains('remote')) const _Dot(icon: Icons.wifi_rounded, color: AppColors.sky),
      if (tags.contains('outdoor')) const _Dot(icon: Icons.wb_sunny_rounded, color: Color(0xFF9AD05A)),
    ],
  );
}

class _Dot extends StatelessWidget {
  const _Dot({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 1.5),
    child: Icon(icon, size: 15, color: color),
  );
}

/// One career (or one job title of a career) in a list.
class CareerTile extends StatelessWidget {
  const CareerTile({
    super.key,
    required this.d,
    required this.s,
    required this.title,
    required this.growth,
    required this.tags,
    required this.color,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.saved = false,
  });
  final Dialect d;
  final S s;
  final Tri title;
  final int growth;
  final Set<String> tags;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final ku = title.ku(d);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(AppRadius.tile + 4),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ku,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: d.fontFamily, color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800, height: 1.3),
                    ),
                    if (ku != title.en)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          title.en,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'Nunito', color: Color(0xB3FFFFFF), fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: d.fontFamily, color: const Color(0x99FFFFFF), fontSize: 11.5),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (saved) const Icon(Icons.favorite_rounded, size: 15, color: AppColors.ruby),
                      TagIcons(tags: tags),
                    ],
                  ),
                  const SizedBox(height: 4),
                  GrowthBars(band: growth),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chip of the filter row.
class PisheChip extends StatelessWidget {
  const PisheChip({super.key, required this.label, required this.selected, required this.onTap, this.icon, this.d});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Dialect? d;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? AppColors.goldDeep : Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 15, color: selected ? AppColors.brown : Colors.white), const SizedBox(width: 4)],
            Text(
              label,
              style: TextStyle(fontFamily: d?.fontFamily, color: selected ? AppColors.brown : Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
