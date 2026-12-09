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

/// Background of the sample ad (an existing place picture, shown full-bleed).
const _sampleBackground = 'assets/images/phases/phase_11_gali_ali_beg.webp';

/// Full-screen ad slot: an active campaign, or a sample that shows advertisers how
/// their ad would look (full-bleed picture, headline, text, their action buttons).
class SponsorScreen extends ConsumerStatefulWidget {
  const SponsorScreen({super.key, required this.config, this.closeDelay});
  final SponsorConfig config;

  /// Seconds before the close button appears (defaults to the config's delay; 0 from settings).
  final int? closeDelay;

  @override
  ConsumerState<SponsorScreen> createState() => _SponsorScreenState();
}

class _SponsorScreenState extends ConsumerState<SponsorScreen> {
  late int _left = widget.closeDelay ?? widget.config.closeDelay;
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
        body: Stack(
          fit: StackFit.expand,
          children: [
            campaign == null ? _SampleAd(config: widget.config) : _Campaign(campaign: campaign),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _left > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(color: const Color(0x66000000), borderRadius: BorderRadius.circular(AppRadius.pill)),
                          child: Text('${s.skip} (${KurdishText.number(_left, d)})', style: AppText.onDarkLabel),
                        )
                      : RoundButton(icon: Icons.close_rounded, size: 40, label: s.close, onTap: () => Navigator.of(context).pop()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-bleed picture with a dark gradient so the text and buttons read clearly.
class _FullBleed extends StatelessWidget {
  const _FullBleed({required this.background, required this.children});
  final Widget background;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        background,
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x33000000), Color(0x11000000), Color(0xCC0B1220), Color(0xF20B1220)],
              stops: [0, 0.35, 0.68, 1],
            ),
          ),
        ),
        SafeArea(
          // Content sits at the bottom; on small screens it scrolls instead of overflowing.
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 88),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SampleAd extends ConsumerWidget {
  const _SampleAd({required this.config});
  final SponsorConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    return _FullBleed(
      background: Image.asset(
        _sampleBackground,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.nightSoft),
      ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Text(
              s.sampleAdBadge,
              style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const SunMark(size: 44),
            const SizedBox(width: 12),
            Expanded(child: Text(s.sponsorHeadline, style: AppTheme.title(d, 28))),
          ],
        ),
        const SizedBox(height: 10),
        Text(s.sponsorBody, style: AppText.onDarkBody),
        const SizedBox(height: 8),
        Text(s.sampleAdNote, style: AppText.onDarkCaption),
        const SizedBox(height: 22),
        GlossyButton(
          label: s.contactWhatsApp,
          icon: Icons.chat_rounded,
          size: ButtonSize.large,
          onTap: () => launchUrl(
            Uri.parse('https://wa.me/${config.whatsapp.replaceAll('+', '')}?text=${Uri.encodeComponent(s.whatsappPrefill)}'),
            mode: LaunchMode.externalApplication,
          ),
        ),
        const SizedBox(height: 12),
        GlossyButton(
          label: s.contactEmail,
          icon: Icons.mail_rounded,
          kind: ButtonKind.secondary,
          size: ButtonSize.large,
          onTap: () => launchUrl(Uri.parse('mailto:${config.email}?subject=${Uri.encodeComponent('Peyvistan ad inquiry')}')),
        ),
      ],
    );
  }
}

class _Campaign extends ConsumerWidget {
  const _Campaign({required this.campaign});
  final Map<String, dynamic> campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    String loc(String k) => ((campaign[k] as Map?)?[d.name] as String?) ?? '';
    final img = campaign['imageUrl'] as String?;
    return _FullBleed(
      background: img == null
          ? const ColoredBox(color: AppColors.nightSoft)
          : Image.network(
              img,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(color: AppColors.nightSoft),
            ),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0x66000000), borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Text(s.sponsoredBadge, style: AppText.onDarkCaption),
          ),
        ),
        const SizedBox(height: 12),
        Text(loc('title'), style: AppTheme.title(d, 28)),
        const SizedBox(height: 10),
        Text(loc('description'), style: AppText.onDarkBody),
        const SizedBox(height: 22),
        GlossyButton(
          label: loc('ctaText'),
          size: ButtonSize.large,
          onTap: () => launchUrl(Uri.parse(campaign['actionUrl'] as String), mode: LaunchMode.externalApplication),
        ),
      ],
    );
  }
}

/// "Advertise with us" from settings (always available, even when ad-free):
/// the full-screen sample ad, closable right away.
Future<void> showAdvertiseSheet(BuildContext context) async {
  final cfg = await ProviderScope.containerOf(context).read(sponsorConfigProvider.future);
  if (!context.mounted) return;
  await Navigator.of(context).push(FadeScaleRoute(child: SponsorScreen(config: _sampleOnly(cfg), closeDelay: 0)));
}

/// The settings entry always shows the sample, never a running campaign.
SponsorConfig _sampleOnly(SponsorConfig cfg) => SponsorConfig({...cfg.json, 'activeCampaigns': const []});
