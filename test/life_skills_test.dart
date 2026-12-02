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

  test('a skill card after every 2 places, an ad slot after every 4 cards', () {
    expect([for (var p = 1; p <= 8; p++) SkillSchedule.skillDueAfter(p)], [false, true, false, true, false, true, false, true]);
    expect([for (var n = 0; n <= 8; n++) SkillSchedule.adDueAfter(n)], [false, false, false, false, true, false, false, false, true]);
    expect(SkillSchedule.next(all, [all[0].id])!.id, all[1].id);
    expect(SkillSchedule.next(all, [for (final s in all) s.id]), isNull);
  });
}
