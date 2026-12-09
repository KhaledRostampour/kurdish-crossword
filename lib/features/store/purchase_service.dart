import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/providers.dart';

/// A store product sold for real money (via RevenueCat in production).
class Product {
  const Product({required this.id, required this.price, this.stars = 0, this.gems = 0, this.removesAds = false, this.badge});
  final String id;
  final String price;
  final int stars;
  final int gems;
  final bool removesAds;
  final String? badge; // 'popular' | 'best'
}

class Products {
  static const removeAds = Product(id: 'remove_ads_forever', price: r'$3.99', removesAds: true);
  static const starter = Product(id: 'starter_bundle', price: r'$1.99', stars: 300, removesAds: true);
  static const starPacks = [
    Product(id: 'stars_pack_small', price: r'$0.99', stars: 150),
    Product(id: 'stars_pack_medium', price: r'$2.99', stars: 550, badge: 'popular'),
    Product(id: 'stars_pack_large', price: r'$6.99', stars: 1500, badge: 'best'),
    Product(id: 'stars_pack_mega', price: r'$14.99', stars: 4000),
  ];
  static const gemPacks = [
    Product(id: 'gems_pack_small', price: r'$0.99', gems: 50),
    Product(id: 'gems_pack_medium', price: r'$2.99', gems: 170, badge: 'popular'),
    Product(id: 'gems_pack_large', price: r'$6.99', gems: 450, badge: 'best'),
  ];
}

/// Purchase abstraction. [MockPurchaseService] grants items instantly so every
/// flow can be tested without store keys; swap for a RevenueCat implementation
/// (see RELEASE_CHECKLIST.md).
abstract class PurchaseService {
  bool get isTestMode;
  Future<bool> buy(WidgetRef ref, Product p);
  Future<void> restore(WidgetRef ref);
}

class MockPurchaseService implements PurchaseService {
  @override
  bool get isTestMode => true;

  @override
  Future<bool> buy(WidgetRef ref, Product p) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    ref.read(userProvider.notifier).update((u) {
      u.stars += p.stars;
      u.gems += p.gems;
      if (p.removesAds) u.adFree = true;
    });
    return true;
  }

  @override
  Future<void> restore(WidgetRef ref) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}

final purchaseServiceProvider = Provider<PurchaseService>((ref) => MockPurchaseService());

/// Rewarded/interstitial ads abstraction (AdMob in production).
abstract class AdService {
  bool get rewardedReady;

  /// A real interstitial is loaded (the mock has none, so the sponsor card is the only break).
  bool get interstitialReady;
  Future<bool> showRewarded();
  Future<void> showInterstitial();
}

class MockAdService implements AdService {
  @override
  bool get rewardedReady => true;
  @override
  bool get interstitialReady => false;
  @override
  Future<bool> showRewarded() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    return true;
  }

  @override
  Future<void> showInterstitial() async {}
}

final adServiceProvider = Provider<AdService>((ref) => MockAdService());
