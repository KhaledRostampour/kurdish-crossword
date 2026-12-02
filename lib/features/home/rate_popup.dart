import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';

Future<void> showRatePopup(BuildContext context, WidgetRef ref) {
  ref.read(userProvider.notifier).update((u) => u.rated = true);
  return showGamePopup(context, (_) => const _RatePopup());
}

class _RatePopup extends ConsumerStatefulWidget {
  const _RatePopup();
  @override
  ConsumerState<_RatePopup> createState() => _RatePopupState();
}

class _RatePopupState extends ConsumerState<_RatePopup> {
  int _stars = 0;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return GamePopup(
      title: s.rateTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  Pressable(
                    onTap: () => setState(() => _stars = i),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: AnimatedOpacity(duration: const Duration(milliseconds: 150), opacity: i <= _stars ? 1 : 0.3, child: const StarIcon(size: 44)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlossyButton(
            label: s.rate,
            width: 200,
            height: 50,
            fontSize: 19,
            onTap: _stars == 0
                ? null
                : () {
                    Navigator.of(context).pop();
                    showToast(context, s.thanks, color: AppColors.emeraldDeep);
                  },
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              s.later,
              style: const TextStyle(color: AppColors.brownSoft, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
