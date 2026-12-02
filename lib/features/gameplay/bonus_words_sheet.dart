import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'game_session.dart';
import 'level_flow.dart';

Future<void> showBonusWords(BuildContext context, GameSession session) => showGamePopup(context, (_) => _BonusWords(session: session));

class _BonusWords extends ConsumerWidget {
  const _BonusWords({required this.session});
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final jar = ref.watch(userProvider.select((u) => u.prog(d).bonusJar));
    final words = session.bonusFound;
    final full = jar >= Economy.bonusJarTarget;
    return GamePopup(
      title: s.bonusTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_stories_rounded, size: 56, color: AppColors.purple),
          const SizedBox(height: 6),
          Text(
            s.bonusDesc,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.brownSoft, fontSize: 14, height: 1.35),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 90, maxHeight: 180),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.creamDeep, width: 2),
            ),
            child: words.isEmpty
                ? Center(
                    child: Text(
                      s.noBonusYet,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.brownSoft),
                    ),
                  )
                : SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final w in words)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFFEDE3FF), borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              KurdishText.display(w, d),
                              style: const TextStyle(color: AppColors.purple, fontWeight: FontWeight.w800, fontSize: 17),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          Text(
            s.bonusAvailable(words.length, session.level.bonus.length),
            style: const TextStyle(color: AppColors.brownSoft, fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (jar / Economy.bonusJarTarget).clamp(0, 1).toDouble(),
                    minHeight: 18,
                    backgroundColor: AppColors.creamDeep,
                    color: full ? AppColors.gold : AppColors.emerald,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const StarIcon(size: 26),
              Text(
                ' ${KurdishText.number(Economy.bonusJarReward, d)}',
                style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${KurdishText.number(jar.clamp(0, Economy.bonusJarTarget), d)}/${KurdishText.number(Economy.bonusJarTarget, d)}',
            style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800),
          ),
          if (full) ...[
            const SizedBox(height: 10),
            GlossyButton(
              label: '${s.claim}  +${KurdishText.number(Economy.bonusJarReward, d)}',
              height: 50,
              fontSize: 19,
              color: AppColors.gold,
              deep: AppColors.goldDeep,
              onTap: () {
                ref.read(userProvider.notifier).update((u) {
                  u.prog(d).bonusJar -= Economy.bonusJarTarget;
                  u.stars += Economy.bonusJarReward;
                });
                ref.read(audioProvider).play(Sfx.coin);
              },
            ),
          ],
        ],
      ),
    );
  }
}
