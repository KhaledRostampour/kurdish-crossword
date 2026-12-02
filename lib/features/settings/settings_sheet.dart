import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../home/rate_popup.dart';
import '../sponsor/sponsor_screen.dart';
import '../store/purchase_service.dart';

Future<void> showSettingsSheet(BuildContext context) => showGamePopup(context, (_) => const _Settings());

/// Pick 'auto' (music follows the place) or one fixed track; the choice plays at once.
Future<void> showMusicPicker(BuildContext context) => showGamePopup(context, (_) => const _MusicPicker());

class _MusicPicker extends ConsumerWidget {
  const _MusicPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final current = ref.watch(userProvider.select((u) => u.musicTrack));
    final audio = ref.read(audioProvider);
    const icons = {
      'auto': Icons.auto_awesome_rounded,
      'ambient_1': Icons.fort_rounded,
      'ambient_2': Icons.route_rounded,
      'mountain': Icons.landscape_rounded,
      'meadow': Icons.grass_rounded,
      'govend': Icons.celebration_rounded,
      'festival': Icons.festival_rounded,
      'poet': Icons.history_edu_rounded,
    };
    return Directionality(
      textDirection: d.textDirection,
      child: GamePopup(
        title: s.musicPick,
        onClose: () => Navigator.of(context).pop(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final id in ['auto', ...AudioService.tracks])
              Pressable(
                onTap: () {
                  ref.read(userProvider.notifier).update((u) => u.musicTrack = id);
                  audio.setMusicChoice(id);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: id == current ? AppColors.emerald.withValues(alpha: 0.16) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: id == current ? AppColors.emerald : AppColors.creamDeep, width: 1.5),
                  ),
                  child: Row(children: [
                    Icon(icons[id], color: id == current ? AppColors.emeraldDeep : AppColors.brownSoft),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        id == 'auto' ? s.musicAuto : s.trackName(id),
                        style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    if (id == current) const Icon(Icons.check_circle_rounded, color: AppColors.emerald),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
    final d = ref.watch(dialectProvider);
    final audio = ref.read(audioProvider);
    final n = ref.read(userProvider.notifier);

    Widget toggle(IconData icon, String label, bool value, ValueChanged<bool> onChanged) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brownSoft),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: AppColors.emerald),
        ],
      ),
    );
    Widget link(IconData icon, String label, VoidCallback onTap, {Color color = AppColors.brown}) => Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, color: color.withValues(alpha: 0.75)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            Icon(d.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: AppColors.brownSoft),
          ],
        ),
      ),
    );

    return Directionality(
      textDirection: d.textDirection,
      child: GamePopup(
        title: s.settings,
        onClose: () => Navigator.of(context).pop(),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.68),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                toggle(Icons.volume_up_rounded, s.soundEffects, u.sfx, (v) {
                  audio.sfxEnabled = v;
                  n.update((u) => u.sfx = v);
                }),
                toggle(Icons.music_note_rounded, s.music, u.music, (v) {
                  audio.setMusic(v);
                  n.update((u) => u.music = v);
                }),
                if (u.music)
                  Pressable(
                    onTap: () => showMusicPicker(context),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.creamDeep.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        const Icon(Icons.queue_music_rounded, color: AppColors.brownSoft, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.trackName(u.musicTrack),
                            style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                        Icon(d.isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: AppColors.brownSoft),
                      ]),
                    ),
                  ),
                toggle(Icons.vibration_rounded, s.haptics, u.haptics, (v) {
                  audio.hapticsEnabled = v;
                  n.update((u) => u.haptics = v);
                }),
                toggle(Icons.notifications_active_rounded, s.dailyReminder, u.reminder, (v) => n.update((u) => u.reminder = v)),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    s.dialectLabel,
                    style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 6),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SegmentedButton<Dialect>(
                    segments: const [
                      ButtonSegment(
                        value: Dialect.kurmanji,
                        label: Text(
                          'Kurmancî',
                          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900),
                        ),
                      ),
                      ButtonSegment(
                        value: Dialect.sorani,
                        label: Text(
                          'سۆرانی',
                          style: TextStyle(fontFamily: 'Vazirmatn', fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                    selected: {d},
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? AppColors.emerald : Colors.white),
                      foregroundColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? Colors.white : AppColors.brown),
                    ),
                    onSelectionChanged: (sel) async {
                      final target = sel.first;
                      if (target == d) return;
                      final ok = await showGamePopup<bool>(
                        context,
                        (ctx) => GamePopup(
                          title: s.dialectLabel,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.switchDialectConfirm(target),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.brown, fontSize: 16, height: 1.4),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: GlossyButton(
                                      label: s.cancel,
                                      height: 46,
                                      fontSize: 17,
                                      color: Colors.grey.shade500,
                                      deep: Colors.grey.shade700,
                                      onTap: () => Navigator.pop(ctx, false),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GlossyButton(label: s.yes, height: 46, fontSize: 17, onTap: () => Navigator.pop(ctx, true)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                      if (ok == true && context.mounted) {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        n.setDialect(target);
                      }
                    },
                  ),
                ),
                const Divider(height: 26, color: AppColors.creamDeep, thickness: 2),
                link(Icons.restore_rounded, s.restorePurchases, () async {
                  await ref.read(purchaseServiceProvider).restore(ref);
                  if (context.mounted) showToast(context, s.restoreDone, color: AppColors.emeraldDeep);
                }),
                link(Icons.campaign_rounded, s.advertiseWithUs, () => showAdvertiseSheet(context)),
                link(Icons.star_rate_rounded, s.rateUs, () => showRatePopup(context, ref)),
                link(Icons.info_outline_rounded, s.credits, () {
                  showGamePopup(
                    context,
                    (ctx) => GamePopup(
                      title: s.credits,
                      onClose: () => Navigator.pop(ctx),
                      child: Text(s.creditsBody, style: const TextStyle(color: AppColors.brown, fontSize: 15, height: 1.6)),
                    ),
                  );
                }),
                link(Icons.privacy_tip_outlined, s.privacy, () {
                  showGamePopup(
                    context,
                    (ctx) => GamePopup(
                      title: s.privacy,
                      onClose: () => Navigator.pop(ctx),
                      child: Text(
                        d.isRtl
                            ? 'پەیڤستان هیچ هەژمار و زانیاریی کەسی کۆ ناکاتەوە. پێشکەوتنەکەت تەنها لەسەر ئامێرەکەت پاشەکەوت دەکرێت.'
                            : 'Peyvistan tu hesab û agahiyên kesane berhev nake. Pêşketina te tenê li ser cîhaza te tê tomarkirin.',
                        style: const TextStyle(color: AppColors.brown, fontSize: 15, height: 1.6),
                      ),
                    ),
                  );
                }),
                link(Icons.delete_forever_rounded, s.resetProgress, () async {
                  final ok = await showGamePopup<bool>(
                    context,
                    (ctx) => GamePopup(
                      title: s.resetProgress,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.resetConfirm,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.brown, fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: GlossyButton(label: s.no, height: 46, fontSize: 17, onTap: () => Navigator.pop(ctx, false)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: GlossyButton(
                                  label: s.yes,
                                  height: 46,
                                  fontSize: 17,
                                  color: AppColors.ruby,
                                  deep: AppColors.rubyDeep,
                                  onTap: () => Navigator.pop(ctx, true),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                  if (ok == true && context.mounted) {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    n.resetDialect(d);
                  }
                }, color: AppColors.rubyDeep),
                const SizedBox(height: 8),
                Text('${s.version} 1.0.0', style: const TextStyle(color: AppColors.brownSoft, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
