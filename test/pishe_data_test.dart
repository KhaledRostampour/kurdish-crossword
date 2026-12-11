import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Pîşe data: every career has Kurdish titles and lives in its category file', () {
    final meta = jsonDecode(File('assets/data/pishe/meta.json').readAsStringSync()) as Map;
    final index = jsonDecode(File('assets/data/pishe/index.json').readAsStringSync()) as List;
    final cats = (meta['cats'] as List).map((c) => (c as Map)['id'] as String).toSet();
    expect(cats.length, greaterThanOrEqualTo(40));
    expect(index.length, greaterThanOrEqualTo(900));
    final seen = <String>{};
    for (final cat in cats) {
      final list = jsonDecode(File('assets/data/pishe/c/$cat.json').readAsStringSync()) as List;
      for (final c in list.cast<Map>()) {
        expect((c['ckb'] as String).isNotEmpty, true, reason: '${c['id']} ckb');
        expect((c['kmr'] as String).isNotEmpty, true, reason: '${c['id']} kmr');
        expect(seen.add(c['id'] as String), true, reason: 'duplicate ${c['id']}');
      }
    }
    for (final row in index.cast<List>()) {
      expect(seen.contains(row[0]), true, reason: 'index row ${row[0]} has no record');
    }
  });
}
