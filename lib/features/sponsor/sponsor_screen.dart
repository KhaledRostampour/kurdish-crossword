import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'ad_arbitrator.dart';

/// Direct sponsor slot: shows an active campaign or the "your ad here" placeholder.
class SponsorScreen extends ConsumerStatefulWidget {
  const SponsorScreen({super.key, required this.config});
  final SponsorConfig config;
  @override
  ConsumerState<SponsorScreen> createState() => _SponsorScreenState();
}

class _SponsorScreenState extends ConsumerState<SponsorScreen> {
  late int _left = widget.config.closeDelay;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 0) {
        t.cancel();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final campaign = widget.config.campaignFor(d, DateTime.now());
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: AmbientParticles(count: 18)),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: campaign == null ? _SponsorPlaceholder(config: widget.config) : _Campaign(campaign: campaign),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: _left > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(16)),
                        child: Text('${s.skip} (${KurdishText.number(_left, d)})', style: const TextStyle(fontWeight: FontWeight.w800)),
                      )
                    : RoundButton(icon: Icons.close_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SponsorPlaceholder extends ConsumerWidget {
  const _SponsorPlaceholder({required this.config});
  final SponsorConfig config;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold, width: 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KilimStrip(height: 12),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppColors.brown, borderRadius: BorderRadius.circular(10)),
              child: Text(
                s.sponsoredBadge,
                style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5),
              ),
            ),
            const SizedBox(height: 16),
            const SunMark(size: 84),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                s.sponsorHeadline,
                textAlign: TextAlign.center,
                style: AppTheme.title(d, 26, color: AppColors.brown),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
              child: Text(
                s.sponsorBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.brownSoft, fontSize: 16, height: 1.5),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: GlossyButton(
                label: s.contactWhatsApp,
                icon: Icons.chat_rounded,
                height: 52,
                fontSize: 18,
                color: const Color(0xFF25D366),
                deep: const Color(0xFF128C4A),
                onTap: () => launchUrl(
                  Uri.parse('https://wa.me/${config.whatsapp.replaceAll('+', '')}?text=${Uri.encodeComponent(s.whatsappPrefill)}'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: GlossyButton(
                label: s.contactEmail,
                icon: Icons.mail_rounded,
                height: 52,
                fontSize: 18,
                color: AppColors.sky,
                deep: AppColors.skyDeep,
                onTap: () => launchUrl(Uri.parse('mailto:${config.email}?subject=${Uri.encodeComponent('Peyvistan ad inquiry')}')),
              ),
            ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }
}

class _Campaign extends ConsumerWidget {
  const _Campaign({required this.campaign});
  final Map<String, dynamic> campaign;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    String loc(String k) => ((campaign[k] as Map?)?[d.name] as String?) ?? '';
    return Container(
      decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (campaign['imageUrl'] != null)
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                campaign['imageUrl'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.creamDeep),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  loc('title'),
                  textAlign: TextAlign.center,
                  style: AppTheme.title(d, 24, color: AppColors.brown),
                ),
                const SizedBox(height: 8),
                Text(
                  loc('description'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.brownSoft, fontSize: 16),
                ),
                const SizedBox(height: 16),
                GlossyButton(
                  label: loc('ctaText'),
                  height: 52,
                  fontSize: 18,
                  onTap: () => launchUrl(Uri.parse(campaign['actionUrl'] as String), mode: LaunchMode.externalApplication),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Advertise with us" from settings (always available, even when ad-free).
Future<void> showAdvertiseSheet(BuildContext context) => showGamePopup(
  context,
  (ctx) => Consumer(
    builder: (ctx, ref, _) {
      final cfg = ref.watch(sponsorConfigProvider).value;
      if (cfg == null) return const SizedBox();
      return Directionality(
        textDirection: ref.watch(dialectProvider).textDirection,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              // Material gives the text a proper default style (no debug underline).
              child: Material(
                type: MaterialType.transparency,
                child: Stack(
                  children: [
                    _SponsorPlaceholder(config: cfg),
                    PositionedDirectional(
                      top: 22,
                      end: 12,
                      child: Pressable(
                        onTap: () => Navigator.of(ctx).pop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(color: AppColors.creamDeep, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, color: AppColors.brown, size: 22),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  ),
);
