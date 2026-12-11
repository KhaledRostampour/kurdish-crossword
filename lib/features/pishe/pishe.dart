import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';

/// Pîşe (careers): thousands of careers and job titles from around the world, in Kurdish and
/// English. Built by tools/pishe/build_pishe.py into assets/data/pishe/: meta.json (categories,
/// vocabulary, advice), index.json (every career, small) and c/CATEGORY.json (full careers,
/// loaded only when a category or a career is opened, so the app starts as fast as before).

/// A text in both dialects and English.
class Tri {
  const Tri(this.en, this.ckb, this.kmr);
  factory Tri.fromList(List l) => Tri(l[0] as String, l[1] as String, l[2] as String);
  final String en, ckb, kmr;

  /// The Kurdish text for [d], or the English one while it is not translated yet.
  String ku(Dialect d) {
    final k = d == Dialect.sorani ? ckb : kmr;
    return k.isEmpty ? en : k;
  }

  bool hasKu(Dialect d) => (d == Dialect.sorani ? ckb : kmr).isNotEmpty;
}

class PisheCategory {
  PisheCategory({required this.id, required this.name, required this.icon, required this.color, required this.careers, required this.titles});
  factory PisheCategory.fromJson(Map<String, dynamic> j) => PisheCategory(
    id: j['id'] as String,
    name: Tri(j['en'] as String, j['ckb'] as String, j['kmr'] as String),
    icon: pisheIcon(j['icon'] as String),
    color: Color(j['color'] as int),
    careers: j['n'] as int,
    titles: j['t'] as int,
  );
  final String id;
  final Tri name;
  final IconData icon;
  final Color color;
  final int careers;
  final int titles;
}

/// Category icons by their Material name (kept in the data so the list can grow without code).
IconData pisheIcon(String name) => switch (name) {
  'computer' => Icons.computer_rounded,
  'insights' => Icons.insights_rounded,
  'engineering' => Icons.engineering_rounded,
  'architecture' => Icons.architecture_rounded,
  'apartment' => Icons.apartment_rounded,
  'medical_services' => Icons.medical_services_rounded,
  'healing' => Icons.healing_rounded,
  'biotech' => Icons.biotech_rounded,
  'volunteer_activism' => Icons.volunteer_activism_rounded,
  'eco' => Icons.eco_rounded,
  'science' => Icons.science_rounded,
  'psychology' => Icons.psychology_rounded,
  'science_outlined' => Icons.science_outlined,
  'leaderboard' => Icons.leaderboard_rounded,
  'account_tree' => Icons.account_tree_rounded,
  'business_center' => Icons.business_center_rounded,
  'account_balance' => Icons.account_balance_rounded,
  'campaign' => Icons.campaign_rounded,
  'storefront' => Icons.storefront_rounded,
  'gavel' => Icons.gavel_rounded,
  'diversity_3' => Icons.diversity_3_rounded,
  'school' => Icons.school_rounded,
  'menu_book' => Icons.menu_book_rounded,
  'palette' => Icons.palette_rounded,
  'theater_comedy' => Icons.theater_comedy_rounded,
  'record_voice_over' => Icons.record_voice_over_rounded,
  'videocam' => Icons.videocam_rounded,
  'local_fire_department' => Icons.local_fire_department_rounded,
  'restaurant' => Icons.restaurant_rounded,
  'yard' => Icons.yard_rounded,
  'spa' => Icons.spa_rounded,
  'support_agent' => Icons.support_agent_rounded,
  'inventory' => Icons.inventory_2_rounded,
  'agriculture' => Icons.agriculture_rounded,
  'construction' => Icons.construction_rounded,
  'handyman' => Icons.handyman_rounded,
  'oil_barrel' => Icons.oil_barrel_rounded,
  'settings_input_antenna' => Icons.settings_input_antenna_rounded,
  'car_repair' => Icons.car_repair_rounded,
  'build' => Icons.build_rounded,
  'precision_manufacturing' => Icons.precision_manufacturing_rounded,
  'hardware' => Icons.hardware_rounded,
  'checkroom' => Icons.checkroom_rounded,
  'chair' => Icons.chair_rounded,
  'bolt' => Icons.bolt_rounded,
  'factory' => Icons.factory_rounded,
  'flight' => Icons.flight_rounded,
  'local_shipping' => Icons.local_shipping_rounded,
  'directions_boat' => Icons.directions_boat_rounded,
  'forklift' => Icons.forklift,
  _ => Icons.work_rounded,
};

/// Shared texts: categories, vocabulary tables and the advice blocks.
class PisheMeta {
  PisheMeta(Map<String, dynamic> j)
    : cats = [for (final c in j['cats'] as List) PisheCategory.fromJson(c as Map<String, dynamic>)],
      vocab = {
        for (final e in (j['vocab'] as Map<String, dynamic>).entries) e.key: [for (final r in e.value as List) Tri.fromList(r as List)],
      },
      edu = {for (final e in (j['edu'] as Map<String, dynamic>).entries) int.parse(e.key): _tri(e.value as List)},
      zones = {for (final e in (j['zones'] as Map<String, dynamic>).entries) int.parse(e.key): _tri(e.value as List)},
      guide = j['guide'] as Map<String, dynamic>;

  /// [ckb, kmr, en] lists become a Tri.
  static Tri _tri(List l) => Tri(l[2] as String, l[0] as String, l[1] as String);

  final List<PisheCategory> cats;
  final Map<String, List<Tri>> vocab;
  final Map<int, Tri> edu;
  final Map<int, Tri> zones;
  final Map<String, dynamic> guide;

  PisheCategory cat(String id) => cats.firstWhere((c) => c.id == id, orElse: () => cats.first);
  int get careerCount => cats.fold(0, (a, c) => a + c.careers);
  int get titleCount => cats.fold(0, (a, c) => a + c.titles);

  String _pick(List l, Dialect d) => l[d == Dialect.sorani ? 0 : 1] as String;
  String zoneLearn(int z, Dialect d) => z == 0 ? '' : _pick((guide['zone'] as Map)['$z']['learn'] as List, d);
  String zonePro(int z, Dialect d) => z == 0 ? '' : _pick((guide['zone'] as Map)['$z']['pro'] as List, d);
  String catLearn(String c, Dialect d) => _pick((guide['cat'] as Map)[c]['learn'] as List, d);
  String catFind(String c, Dialect d) => _pick((guide['cat'] as Map)[c]['find'] as List, d);
  String findCommon(Dialect d) => _pick(guide['findCommon'] as List, d);
  String findRemote(Dialect d) => _pick(guide['findRemote'] as List, d);
  String englishTip(Dialect d) => _pick(guide['english'] as List, d);
}

/// One line of index.json: enough to list, search and filter a career without its details.
class CareerEntry {
  CareerEntry(List r)
    : id = r[0] as String,
      cat = r[1] as String,
      title = Tri(r[2] as String, r[3] as String, r[4] as String),
      growth = r[5] as int,
      tags = (r[6] as List).cast<String>().toSet(),
      otherTitles = r[7] as int;
  final String id;
  final String cat;
  final Tri title;

  /// 0 unknown, 1 shrinking … 5 growing much faster than average.
  final int growth;
  final Set<String> tags;
  final int otherTitles;
}

/// A full career, from its category file.
class Career {
  Career(Map<String, dynamic> j, this.cat)
    : id = j['id'] as String,
      title = Tri(j['en'] as String, j['ckb'] as String, j['kmr'] as String),
      desc = Tri(j['den'] as String, j['dckb'] as String, j['dkmr'] as String),
      zone = j['z'] as int,
      edu = j['e'] as int,
      growthPct = (j['g'] as num?)?.toDouble(),
      growth = j['b'] as int,
      skills = (j['sk'] as List).cast<int>(),
      knowledge = (j['kn'] as List).cast<int>(),
      activities = (j['ac'] as List).cast<int>(),
      styles = (j['st'] as List).cast<int>(),
      interests = (j['in'] as List).cast<int>(),
      tech = (j['tech'] as List).cast<String>(),
      tasks = (j['tasks'] as List).cast<String>(),
      tags = (j['tags'] as List).cast<String>().toSet(),
      titles = [for (final t in j['t'] as List) Tri.fromList(t as List)],
      altTitles = (j['a'] as List).cast<String>();

  final String id;
  final String cat;
  final Tri title;
  final Tri desc;
  final int zone;
  final int edu;
  final double? growthPct;
  final int growth;
  final List<int> skills, knowledge, activities, styles, interests;
  final List<String> tech;
  final List<String> tasks;
  final Set<String> tags;

  /// Common job titles of this career, most with Kurdish names.
  final List<Tri> titles;

  /// More English job titles (searchable, shown on the career page).
  final List<String> altTitles;
}

final pisheMetaProvider = FutureProvider<PisheMeta>((ref) async {
  final j = jsonDecode(await rootBundle.loadString('assets/data/pishe/meta.json')) as Map<String, dynamic>;
  return PisheMeta(j);
});

final pisheIndexProvider = FutureProvider<List<CareerEntry>>((ref) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/data/pishe/index.json')) as List;
  return [for (final r in raw) CareerEntry(r as List)];
});

/// Full careers of one category; kept in memory once opened.
final pisheCategoryProvider = FutureProvider.family<List<Career>, String>((ref, cat) async {
  ref.keepAlive();
  final text = await rootBundle.loadString('assets/data/pishe/c/$cat.json');
  final raw = await compute(_decodeList, text);
  return [for (final r in raw) Career(r as Map<String, dynamic>, cat)];
});

List _decodeList(String s) => jsonDecode(s) as List;

/// Lower-cased text with Kurdish letter variants folded together, for forgiving search.
String pisheFold(String s) {
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final c = String.fromCharCode(r);
    b.write(switch (c) {
      'ê' => 'e',
      'î' => 'i',
      'û' => 'u',
      'ç' => 'c',
      'ş' => 's',
      'ي' || 'ى' => 'ی',
      'ك' => 'ک',
      'ە' || 'ه' || 'ھ' => 'ە',
      'ۆ' => 'و',
      'ێ' => 'ی',
      'ڕ' => 'ر',
      'ڵ' => 'ل',
      '‌' => '',
      _ => c,
    });
  }
  return b.toString();
}
