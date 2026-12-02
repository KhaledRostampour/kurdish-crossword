import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../gameplay/level_flow.dart';
import '../rewards/reward_reveal.dart';

/// Mystery boxes earned by catching the golden nightingale. Each unlocks after a
/// timer, or instantly for a few gems.
Future<void> showMysteryBoxes(BuildContext context) => showGamePopup(context, (_) => const _MysteryBoxes());

class _MysteryBoxes extends ConsumerStatefulWidget {
  const _MysteryBoxes();
  @override
  ConsumerState<_MysteryBoxes> createState() => _MysteryBoxesState();
}

class _MysteryBoxesState extends ConsumerState<_MysteryBoxes> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _open({required bool paid}) async {
    final s = ref.read(stringsProvider);
    if (paid && !ref.read(userProvider.notifier).spendGems(Economy.mysteryOpenGemCost)) {
      showToast(context, s.notEnoughGems, color: AppColors.rubyDeep);
      return;
    }
    ref.read(userProvider.notifier).update((u) {
      u.mysteryReadyAt.sort();
      if (u.mysteryReadyAt.isNotEmpty) u.mysteryReadyAt.removeAt(0);
    });
    final nav = Navigator.of(context);
    nav.pop();
    await showRewardReveal(nav.context, reward: Reward.random(math.Random(), tier: 2), title: s.mysteryBox, boxColor: AppColors.purple);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final boxes = [...ref.watch(userProvider).mysteryReadyAt]..sort();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (boxes.isEmpty) {
      return GamePopup(
        title: s.mysteryBox,
        onClose: () => Navigator.of(context).pop(),
        child: Text(
          s.tutBird,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.brown, fontSize: 16),
        ),
      );
    }
    final left = Duration(milliseconds: boxes.first - now);
    final ready = left.inMilliseconds <= 0;
    final t =
        '${left.inHours.toString().padLeft(2, '0')}:${(left.inMinutes % 60).toString().padLeft(2, '0')}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    return GamePopup(
      title: s.mysteryBox,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 190,
            height: 190,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [Color(0xFF3B2A6B), Color(0xFF15102A)]),
            ),
            alignment: Alignment.center,
            child: GiftBox(size: 130, color: AppColors.purple, lidOpen: ready ? 0.25 : 0),
          ),
          const SizedBox(height: 10),
          if (boxes.length > 1)
            Text(
              '×${KurdishText.number(boxes.length, d)}',
              style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900, fontSize: 18),
            ),
          const SizedBox(height: 6),
          if (ready)
            GlossyButton(label: s.open, width: 220, height: 52, pulse: true, onTap: () => _open(paid: false))
          else ...[
            GlossyButton(
              label: s.openNow,
              width: 240,
              height: 52,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GemIcon(size: 22),
                  Text(' ${KurdishText.number(Economy.mysteryOpenGemCost, d)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                ],
              ),
              onTap: () => _open(paid: true),
            ),
            const SizedBox(height: 10),
            Text(
              s.opensIn(t),
              style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800),
            ),
          ],
        ],
      ),
    );
  }
}
