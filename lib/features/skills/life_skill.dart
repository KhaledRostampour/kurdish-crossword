import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';

/// A "skill for life" card (critical thinking, empathy, ...) shown between places.
class LifeSkill {
  LifeSkill(this.id, this.icon, this.colors, this.text);

  factory LifeSkill.fromJson(Map<String, dynamic> j) => LifeSkill(
    j['id'] as String,
    j['icon'] as String,
    [for (final c in (j['colors'] as List).cast<String>()) Color(int.parse('FF${c.substring(1)}', radix: 16))],
    {Dialect.sorani: (j['sorani'] as Map).cast<String, String>(), Dialect.kurmanji: (j['kurmanji'] as Map).cast<String, String>()},
  );

  final String id;
  final String icon;
  final List<Color> colors;
  final Map<Dialect, Map<String, String>> text;

  String title(Dialect d) => text[d]!['title']!;
  String tagline(Dialect d) => text[d]!['tagline']!;
  String why(Dialect d) => text[d]!['why']!;
  List<String> tips(Dialect d) => [text[d]!['tip1']!, text[d]!['tip2']!, text[d]!['tip3']!];
  String source(Dialect d) => text[d]!['source']!;

  IconData get iconData => _icons[icon] ?? Icons.auto_awesome_rounded;

  static const _icons = <String, IconData>{
    'alt_route': Icons.alt_route_rounded,
    'diversity_3': Icons.diversity_3_rounded,
    'eco': Icons.eco_rounded,
    'extension': Icons.extension_rounded,
    'fact_check': Icons.fact_check_rounded,
    'favorite': Icons.favorite_rounded,
    'flag': Icons.flag_rounded,
    'forum': Icons.forum_rounded,
    'groups': Icons.groups_rounded,
    'handshake': Icons.handshake_rounded,
    'hearing': Icons.hearing_rounded,
    'landscape': Icons.landscape_rounded,
    'lightbulb': Icons.lightbulb_rounded,
    'local_fire_department': Icons.local_fire_department_rounded,
    'menu_book': Icons.menu_book_rounded,
    'psychology': Icons.psychology_rounded,
    'query_stats': Icons.query_stats_rounded,
    'room_service': Icons.room_service_rounded,
    'savings': Icons.savings_rounded,
    'schedule': Icons.schedule_rounded,
    'self_improvement': Icons.self_improvement_rounded,
    'sentiment_satisfied': Icons.sentiment_satisfied_alt_rounded,
    'shield': Icons.shield_rounded,
    'smart_toy': Icons.smart_toy_rounded,
    'spa': Icons.spa_rounded,
    'supervisor_account': Icons.supervisor_account_rounded,
    'sync_alt': Icons.sync_alt_rounded,
    'track_changes': Icons.track_changes_rounded,
    'trending_up': Icons.trending_up_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
  };
}

final lifeSkillsProvider = FutureProvider<List<LifeSkill>>((ref) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/data/skills.json')) as List;
  return [for (final s in raw) LifeSkill.fromJson(s as Map<String, dynamic>)];
});

/// When a life-skill card appears: after a random number of finished levels (so it is never
/// predictable), each card once before any repeats, in random order.
class SkillSchedule {
  static const minGap = 5;
  static const maxGap = 14;

  static int drawGap([math.Random? rng]) => minGap + (rng ?? math.Random()).nextInt(maxGap - minGap + 1);

  static bool due({required int levelsSince, required int gap}) => gap > 0 && levelsSince >= gap;

  /// A random card not yet seen; null when every card was shown (the caller starts a new round).
  static LifeSkill? next(List<LifeSkill> all, List<String> seen, [math.Random? rng]) {
    final left = [
      for (final s in all)
        if (!seen.contains(s.id)) s,
    ];
    if (left.isEmpty) return null;
    return left[(rng ?? math.Random()).nextInt(left.length)];
  }
}
