import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'purchase_service.dart';

Future<void> showStore(BuildContext context) => Navigator.of(context).push(FadeScaleRoute(child: const StoreScreen(), opaque: false));

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});
  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  bool _watching = false;

  Duration get _untilMidnight {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  String _fmt(Duration d) => '${d.inHours.toString().padLeft(2, '0')}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';

  Future<void> _buy(Product p) async {
    final s = ref.read(stringsProvider);
    final ok = await ref.read(purchaseServiceProvider).buy(ref, p);
    if (!mounted || !ok) return;
    ref.read(audioProvider).play(Sfx.coin);
    showToast(context, '${s.purchaseSuccess}\n${s.testModeNote}', color: AppColors.emeraldDeep);
  }

  void _buyWithGems(int cost, void Function() grant) {
    final s = ref.read(stringsProvider);
    if (!ref.read(userProvider.notifier).spendGems(cost)) {
      showToast(context, s.notEnoughGems, color: AppColors.rubyDeep);
      return;
    }
    grant();
    ref.read(audioProvider).play(Sfx.coin);
    showToast(context, s.purchaseSuccess, color: AppColors.emeraldDeep);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final u = ref.watch(userProvider);
    final n = ref.read(userProvider.notifier);
    String num(int v) => KurdishText.number(v, d);

    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xF20B1220),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                child: Row(
                  children: [
                    CurrencyPill(value: u.stars, gem: false),
                    const SizedBox(width: 6),
                    CurrencyPill(value: u.gems, gem: true),
                    const Spacer(),
                    RoundButton(icon: Icons.close_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Text(s.storeTitle, style: AppTheme.title(d, 28)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                  children: [
                    // ---- special offer (gems, daily timer)
                    _Card(
                      color: const Color(0xFF6A3FD0),
                      child: Column(
                        children: [
                          Text(s.specialOffer, style: AppTheme.title(d, 22, color: const Color(0xFFFFE08A))),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.schedule_rounded, size: 16),
                                const SizedBox(width: 4),
                                Text('${s.endsIn} ${_fmt(_untilMidnight)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _ItemTile(
                                icon: const Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 34),
                                label: '×${num(10)}',
                              ),
                              _ItemTile(
                                icon: const Icon(Icons.gavel_rounded, color: AppColors.goldDeep, size: 32),
                                label: '×${num(6)}',
                              ),
                              _ItemTile(
                                icon: const Icon(Icons.rocket_launch_rounded, color: AppColors.ruby, size: 32),
                                label: '×${num(3)}',
                              ),
                              _ItemTile(icon: const StarIcon(size: 34), label: '×${num(300)}'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _PriceButton(
                            gem: true,
                            text: num(160),
                            onTap: () => _buyWithGems(
                              160,
                              () => n.update((u) {
                                u.hints += 10;
                                u.hammers += 6;
                                u.rockets += 3;
                                u.stars += 300;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ---- buy more save more (gems)
                    _Header(s.buyMoreSaveMore),
                    Row(
                      children: [
                        Expanded(
                          child: _BundleCard(
                            icon: const Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 38),
                            count: '×${num(5)}',
                            price: num(30),
                            onTap: () => _buyWithGems(30, () => n.update((u) => u.hints += 5)),
                          ),
                        ),
                        Expanded(
                          child: _BundleCard(
                            icon: const Icon(Icons.gavel_rounded, color: AppColors.goldDeep, size: 36),
                            count: '×${num(5)}',
                            price: num(45),
                            onTap: () => _buyWithGems(45, () => n.update((u) => u.hammers += 5)),
                          ),
                        ),
                        Expanded(
                          child: _BundleCard(
                            icon: const Icon(Icons.rocket_launch_rounded, color: AppColors.ruby, size: 36),
                            count: '×${num(3)}',
                            price: num(60),
                            onTap: () => _buyWithGems(60, () => n.update((u) => u.rockets += 3)),
                          ),
                        ),
                      ],
                    ),
                    // ---- free stars
                    _Header(s.freeStars),
                    _Card(
                      color: const Color(0xFF16805A),
                      child: Row(
                        children: [
                          const Icon(Icons.ondemand_video_rounded, size: 40),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s.watchVideo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                          _PriceButton(
                            text: _watching ? '…' : '+${num(25)}',
                            onTap: _watching
                                ? null
                                : () async {
                                    setState(() => _watching = true);
                                    final ok = await ref.read(adServiceProvider).showRewarded();
                                    if (!mounted) return;
                                    setState(() => _watching = false);
                                    if (ok) {
                                      n.addStars(25);
                                      ref.read(audioProvider).play(Sfx.coin);
                                    }
                                  },
                          ),
                        ],
                      ),
                    ),
                    // ---- star packs
                    _Header(s.starPacks),
                    for (final p in Products.starPacks) _PackRow(product: p, s: s, onBuy: () => _buy(p)),
                    _Header(s.gemPacks),
                    for (final p in Products.gemPacks) _PackRow(product: p, s: s, onBuy: () => _buy(p)),
                    // ---- extras
                    _Header(s.extras),
                    if (!u.adFree) ...[
                      _Card(
                        color: AppColors.cream,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.starterPack,
                                    style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 19),
                                  ),
                                  Text(
                                    s.starterPackDesc,
                                    style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            _PriceButton(text: Products.starter.price, onTap: () => _buy(Products.starter)),
                          ],
                        ),
                      ),
                      _Card(
                        color: AppColors.cream,
                        child: Row(
                          children: [
                            const _NoAdsBadge(size: 56),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.removeAdsTitle,
                                    style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 19),
                                  ),
                                  Text(s.removeAdsDesc, style: const TextStyle(color: AppColors.brownSoft, fontSize: 12.5, height: 1.35)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _PriceButton(text: Products.removeAds.price, onTap: () => _buy(Products.removeAds)),
                          ],
                        ),
                      ),
                    ] else
                      _Card(
                        color: AppColors.cream,
                        child: Center(
                          child: Text(
                            s.adFreeActive,
                            style: const TextStyle(color: AppColors.emeraldDeep, fontWeight: FontWeight.w900, fontSize: 17),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () async {
                          await ref.read(purchaseServiceProvider).restore(ref);
                          if (context.mounted) showToast(context, s.restoreDone, color: AppColors.emeraldDeep);
                        },
                        child: Text(
                          s.restorePurchases,
                          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(s.testModeNote, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Row(
      children: [
        const Expanded(child: Divider(color: AppColors.gold, thickness: 1.2)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            text,
            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.gold, thickness: 1.2)),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.color});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 10, offset: Offset(0, 4))],
    ),
    child: child,
  );
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.icon, required this.label});
  final Widget icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    width: 68,
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
    child: Column(
      children: [
        SizedBox(height: 36, child: Center(child: icon)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
      ],
    ),
  );
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({required this.icon, required this.count, required this.price, required this.onTap});
  final Widget icon;
  final String count;
  final String price;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 4),
    padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
    decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(16)),
    child: Column(
      children: [
        SizedBox(height: 40, child: Center(child: icon)),
        Text(
          count,
          style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        const SizedBox(height: 6),
        _PriceButton(text: price, gem: true, onTap: onTap, compact: true),
      ],
    ),
  );
}

class _PackRow extends StatelessWidget {
  const _PackRow({required this.product, required this.s, required this.onBuy});
  final Product product;
  final S s;
  final VoidCallback onBuy;
  @override
  Widget build(BuildContext context) {
    final isGem = product.gems > 0;
    final amount = isGem ? product.gems : product.stars;
    return _Card(
      color: AppColors.cream,
      child: Row(
        children: [
          isGem ? const GemIcon(size: 40) : const StarIcon(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  KurdishText.number(amount, s.dialect),
                  style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 22),
                ),
                if (product.badge != null)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(color: product.badge == 'best' ? AppColors.ruby : AppColors.sky, borderRadius: BorderRadius.circular(8)),
                    child: Text(product.badge == 'best' ? s.bestValue : s.mostPopular, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
              ],
            ),
          ),
          _PriceButton(text: product.price, onTap: onBuy),
        ],
      ),
    );
  }
}

class _PriceButton extends StatelessWidget {
  const _PriceButton({required this.text, this.onTap, this.gem = false, this.compact = false});
  final String text;
  final VoidCallback? onTap;
  final bool gem;
  final bool compact;
  @override
  Widget build(BuildContext context) => GlossyButton(
    label: text,
    height: compact ? 38 : 46,
    fontSize: compact ? 15 : 18,
    width: compact ? null : 118,
    trailing: gem ? const GemIcon(size: 20) : null,
    onTap: onTap,
  );
}

class _NoAdsBadge extends StatelessWidget {
  const _NoAdsBadge({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      border: Border.all(color: AppColors.ruby, width: size * 0.09),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.campaign_rounded, color: AppColors.ink, size: size * 0.5),
        Transform.rotate(
          angle: -0.75,
          child: Container(width: size * 0.9, height: size * 0.09, color: AppColors.ruby),
        ),
      ],
    ),
  );
}

/// Exposed for the home screen badge.
class NoAdsBadge extends StatelessWidget {
  const NoAdsBadge({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => _NoAdsBadge(size: size);
}
