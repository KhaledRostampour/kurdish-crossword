import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'glossary.dart';
import 'word_info_sheet.dart';

/// The player's "learn later" list for the current dialect, newest first.
class MyWordsScreen extends ConsumerWidget {
  const MyWordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final g = ref.watch(glossaryProvider(d)).value;
    final prefix = '${d.name}:';
    final words = [
      for (final k in ref.watch(userProvider.select((u) => u.learnWords)).reversed)
        if (k.startsWith(prefix)) k.substring(prefix.length),
    ];
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            const Positioned.fill(child: AmbientParticles(count: 14)),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                    child: Row(
                      children: [
                        RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                        Expanded(
                          child: Center(child: Text(s.myWords, style: AppTheme.title(d, 24))),
                        ),
                        const SizedBox(width: 52),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: words.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bookmarks_rounded, size: 64, color: Colors.white38),
                                  const SizedBox(height: 14),
                                  Text(s.myWordsEmpty, textAlign: TextAlign.center, style: AppText.onDarkBody),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                            itemCount: words.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final w = words[i];
                              final info = g?.lookup(w) ?? const WordInfo();
                              final gloss = info.en ?? info.ku;
                              return Pressable(
                                onTap: () => showWordInfo(context, w),
                                child: Container(
                                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
                                  decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(AppRadius.tile)),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(KurdishText.titleCase(w, d), style: AppText.cardTitle),
                                            if (gloss != null) Text(gloss, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: s.removeWord,
                                        icon: const Icon(Icons.bookmark_remove_rounded, color: AppColors.brownSoft),
                                        onPressed: () => ref.read(userProvider.notifier).update((u) => u.learnWords.remove('$prefix$w')),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
