import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/features/sponsor/ad_arbitrator.dart';

void main() {
  final cfg = SponsorConfig({'enabled': true, 'cadenceLevels': 6, 'minLevel': 5, 'cooldownSeconds': 90, 'adMobEvery': 3});
  Interruption run({bool adFree = false, int level = 20, int now = 1000000, int last = 0, int sinceSponsor = 0, int sinceAd = 0, bool ready = true}) =>
      decideInterruption(
        adFree: adFree,
        level: level,
        nowMs: now,
        lastInterruptMs: last,
        levelsSinceSponsor: sinceSponsor,
        levelsSinceAd: sinceAd,
        interstitialReady: ready,
        cfg: cfg,
      );

  test('ad-free players are never interrupted', () {
    expect(run(adFree: true, sinceSponsor: 9, sinceAd: 9), Interruption.none);
  });
  test('early levels are protected', () {
    expect(run(level: 4, sinceSponsor: 9, sinceAd: 9), Interruption.none);
  });
  test('cooldown blocks back-to-back interruptions', () {
    expect(run(last: 1000000 - 30000, sinceSponsor: 9, sinceAd: 9), Interruption.none);
  });
  test('sponsor card wins over AdMob when due', () {
    expect(run(sinceSponsor: 6, sinceAd: 5), Interruption.sponsor);
  });
  test('AdMob every 3 levels when loaded', () {
    expect(run(sinceSponsor: 2, sinceAd: 3), Interruption.adMob);
    expect(run(sinceSponsor: 2, sinceAd: 3, ready: false), Interruption.none);
    expect(run(sinceSponsor: 2, sinceAd: 2), Interruption.none);
  });
  test('the sponsor card follows the random gap when one is drawn', () {
    Interruption gap(int since, int g) => decideInterruption(
      adFree: false,
      level: 20,
      nowMs: 1000000,
      lastInterruptMs: 0,
      levelsSinceSponsor: since,
      levelsSinceAd: 0,
      sponsorGap: g,
      interstitialReady: false,
      cfg: cfg,
    );
    expect(gap(2, 3), Interruption.none);
    expect(gap(3, 3), Interruption.sponsor);
    expect(gap(9, 10), Interruption.none);
    final rng = math.Random(2);
    final drawn = {for (var i = 0; i < 300; i++) cfg.drawGap(rng)};
    expect(drawn.reduce(math.min), 2);
    expect(drawn.reduce(math.max), 10);
  });
  test('sponsor disabled falls back to AdMob', () {
    final off = SponsorConfig({'enabled': false});
    expect(
      decideInterruption(
        adFree: false,
        level: 20,
        nowMs: 1000000,
        lastInterruptMs: 0,
        levelsSinceSponsor: 9,
        levelsSinceAd: 3,
        interstitialReady: true,
        cfg: off,
      ),
      Interruption.adMob,
    );
  });
}
