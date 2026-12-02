import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../core/theme/app_theme.dart';
import '../../state/providers.dart';
import '../store/purchase_service.dart';
import 'sponsor_screen.dart';

/// Remote-config-shaped sponsor settings (bundled default; swap for Firebase Remote Config).
class SponsorConfig {
  SponsorConfig(this.json);
  final Map<String, dynamic> json;

  bool get enabled => json['enabled'] as bool? ?? true;
  int get cadence => json['cadenceLevels'] as int? ?? 6;
  int get minLevel => json['minLevel'] as int? ?? 5;
  int get cooldownMs => (json['cooldownSeconds'] as int? ?? 90) * 1000;
  int get adMobEvery => json['adMobEvery'] as int? ?? 3;
  int get closeDelay => json['closeButtonDelaySeconds'] as int? ?? 2;
  String get whatsapp => json['whatsappNumber'] as String? ?? '';
  String get email => json['contactEmail'] as String? ?? '';

  /// First campaign valid today for [d], or null → placeholder card.
  Map<String, dynamic>? campaignFor(Dialect d, DateTime now) {
    final list = (json['activeCampaigns'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    final today = now.toIso8601String().substring(0, 10);
    final valid = list.where((c) {
      if (c['active'] != true) return false;
      final dialects = (c['targetDialects'] as List?)?.cast<String>() ?? const [];
      if (dialects.isNotEmpty && !dialects.contains(d.name)) return false;
      final s = c['startDate'] as String? ?? '0000';
      final e = c['endDate'] as String? ?? '9999';
      return s.compareTo(today) <= 0 && e.compareTo(today) >= 0;
    }).toList()
      ..sort((a, b) => (b['priority'] as int? ?? 0).compareTo(a['priority'] as int? ?? 0));
    return valid.isEmpty ? null : valid.first;
  }
}

final sponsorConfigProvider = FutureProvider<SponsorConfig>((ref) async {
  final raw = await rootBundle.loadString('assets/data/sponsor_config.json');
  return SponsorConfig(jsonDecode(raw) as Map<String, dynamic>);
});

enum Interruption { none, sponsor, adMob }

/// Pure decision logic (spec Part 3 §5.1), unit-tested.
Interruption decideInterruption({
  required bool adFree,
  required int level,
  required int nowMs,
  required int lastInterruptMs,
  required int levelsSinceSponsor,
  required int levelsSinceAd,
  required bool interstitialReady,
  required SponsorConfig cfg,
}) {
  if (adFree) return Interruption.none;
  if (level < cfg.minLevel) return Interruption.none;
  if (nowMs - lastInterruptMs < cfg.cooldownMs) return Interruption.none;
  if (cfg.enabled && levelsSinceSponsor >= cfg.cadence) return Interruption.sponsor;
  if (levelsSinceAd >= cfg.adMobEvery && interstitialReady) return Interruption.adMob;
  return Interruption.none;
}

/// Called when the player taps "next level".
Future<void> runAdBreakIfDue(BuildContext context, WidgetRef ref) async {
  final cfg = ref.read(sponsorConfigProvider).value;
  if (cfg == null) return;
  final u = ref.read(userProvider);
  final d = ref.read(dialectProvider);
  final now = DateTime.now().millisecondsSinceEpoch;
  final kind = decideInterruption(
    adFree: u.adFree,
    level: u.prog(d).level,
    nowMs: now,
    lastInterruptMs: u.lastInterruptMs,
    levelsSinceSponsor: u.levelsSinceSponsor,
    levelsSinceAd: u.levelsSinceAd,
    interstitialReady: true,
    cfg: cfg,
  );
  switch (kind) {
    case Interruption.none:
      return;
    case Interruption.sponsor:
      ref.read(userProvider.notifier).update((u) {
        u.levelsSinceSponsor = 0;
        u.levelsSinceAd = 0;
        u.lastInterruptMs = now;
      });
      await Navigator.of(context).push(FadeScaleRoute(child: SponsorScreen(config: cfg)));
    case Interruption.adMob:
      ref.read(userProvider.notifier).update((u) {
        u.levelsSinceAd = 0;
        u.lastInterruptMs = now;
      });
      await ref.read(adServiceProvider).showInterstitial();
  }
}
