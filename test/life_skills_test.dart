import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/features/skills/life_skill.dart';

void main() {
  final raw = jsonDecode(File('assets/data/skills.json').readAsStringSync()) as List;
  final all = [for (final s in raw) LifeSkill.fromJson(s as Map<String, dynamic>)];

  test('every skill card is complete in both dialects, with no repeats', () {
    expect(all.length, greaterThanOrEqualTo(30));
    expect(all.map((s) => s.id).toSet().length, all.length);
    for (final d in Dialect.values) {
      expect(all.map((s) => s.title(d)).toSet().length, all.length);
      for (final s in all) {
        expect(s.tagline(d), isNotEmpty);
        expect(s.why(d).length, greaterThan(40), reason: s.id);
        expect(s.tips(d).every((t) => t.isNotEmpty), isTrue);
        expect(s.source(d), isNotEmpty);
        expect(s.iconData, isNot(Icons.auto_awesome_rounded), reason: 'missing icon ${s.icon}');
      }
    }
  });

  test('skill cards come after a random 5-14 levels, each once per round', () {
    final rng = math.Random(1);
    final gaps = {for (var i = 0; i < 200; i++) SkillSchedule.drawGap(rng)};
    expect(gaps.reduce(math.min), SkillSchedule.minGap);
    expect(gaps.reduce(math.max), SkillSchedule.maxGap);
    expect(SkillSchedule.due(levelsSince: 4, gap: 5), isFalse);
    expect(SkillSchedule.due(levelsSince: 5, gap: 5), isTrue);
    final seen = <String>[];
    for (var i = 0; i < all.length; i++) {
      seen.add(SkillSchedule.next(all, seen, rng)!.id);
    }
    expect(seen.toSet().length, all.length);
    expect(SkillSchedule.next(all, seen), isNull);
  });
}
