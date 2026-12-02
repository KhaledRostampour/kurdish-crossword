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
        {
          Dialect.sorani: (j['sorani'] as Map).cast<String, String>(),
          Dialect.kurmanji: (j['kurmanji'] as Map).cast<String, String>(),
        },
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

/// How often the in-between screens appear: a skill card after every
/// [placesPerSkill] finished places, and a full-screen ad slot after every
/// [skillsPerAd] skill cards.
class SkillSchedule {
  static const placesPerSkill = 2;
  static const skillsPerAd = 4;

  static bool skillDueAfter(int phaseOrder) => phaseOrder % placesPerSkill == 0;

  /// The next card to show: the first one not yet seen, or null when all were shown.
  static LifeSkill? next(List<LifeSkill> all, List<String> seen) {
    for (final s in all) {
      if (!seen.contains(s.id)) return s;
    }
    return null;
  }

  static bool adDueAfter(int skillsSeen) => skillsSeen > 0 && skillsSeen % skillsPerAd == 0;
}
