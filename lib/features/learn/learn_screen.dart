import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import 'learn.dart';
import 'lesson_screen.dart';

/// "Learn Kurdish": the dialect's lessons as a step-by-step path.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, List<Lesson> all, int i) async {
    final s = ref.read(stringsProvider);
    if (!lessonUnlocked(all, i, ref.read(userProvider).prog(ref.read(dialectProvider)).learnDone)) {
      ref.read(audioProvider).play(Sfx.invalid);
      showToast(context, s.lessonLocked);
      return;
    }
    ref.read(audioProvider).play(Sfx.tap);
    final next = await Navigator.of(context).push<bool>(
      FadeScaleRoute(
        child: LessonScreen(lesson: all[i], number: i + 1, hasNext: i + 1 < all.length),
      ),
    );
    if (next == true && i + 1 < all.length && context.mounted) await _open(context, ref, all, i + 1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    final u = ref.watch(userProvider);
    final done = u.prog(d).learnDone;
    final lessons = ref.watch(lessonsProvider(d));
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF173A5C), Color(0xFF1B2638), Color(0xFF0F1724)],
                  ),
                ),
              ),
            ),
            const Positioned.fill(child: IgnorePointer(child: AmbientParticles(count: 14))),
            SafeArea(
              child: lessons.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text('$e', style: const TextStyle(color: Colors.white)),
                ),
                data: (all) {
                  final finished = all.where((l) => done.contains(l.id)).length;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                        child: Row(
                          children: [
                            RoundButton(
                              icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
                              size: 40,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            CurrencyPill(value: u.stars, gem: false),
                          ],
                        ),
                      ),
                      const Icon(Icons.school_rounded, color: AppColors.gold, size: 44),
                      Text(s.learnKurdish, style: AppTheme.title(d, 28)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
                        child: Text(
                          s.learnIntro,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: all.isEmpty ? 0 : finished / all.length,
                                  minHeight: 10,
                                  backgroundColor: Colors.white12,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${KurdishText.number(finished, d)} / ${KurdishText.number(all.length, d)}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: all.length,
                          itemBuilder: (_, i) {
                            final l = all[i];
                            final isDone = done.contains(l.id);
                            final open = lessonUnlocked(all, i, done);
                            final current = open && !isDone;
                            final header = l.unitTitle.isNotEmpty && (i == 0 || all[i - 1].unit != l.unit);
                            final tile = Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Pressable(
                                onTap: () => _open(context, ref, all, i),
                                child: Opacity(
                                  opacity: open ? 1 : 0.55,
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.cream,
                                      borderRadius: BorderRadius.circular(AppRadius.card - 4),
                                      border: Border.all(color: current ? AppColors.gold : Colors.transparent, width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: current ? const Color(0x88F5B83D) : const Color(0x55000000),
                                          blurRadius: current ? 14 : 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isDone ? AppColors.emerald : (open ? AppColors.sky : Colors.grey),
                                          ),
                                          child: Icon(isDone ? Icons.check_rounded : (open ? l.iconData : Icons.lock_rounded), color: Colors.white, size: 28),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.lessonN(i + 1),
                                                style: const TextStyle(color: AppColors.brownSoft, fontSize: 12, fontWeight: FontWeight.w800),
                                              ),
                                              Text(
                                                l.title,
                                                style: TextStyle(fontFamily: d.fontFamily, color: AppColors.brown, fontSize: 18, fontWeight: FontWeight.w900),
                                              ),
                                              Directionality(
                                                textDirection: TextDirection.ltr,
                                                child: Text(
                                                  l.titleEn,
                                                  style: const TextStyle(color: AppColors.brownSoft, fontSize: 12.5, fontStyle: FontStyle.italic),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isDone)
                                          const StarIcon(size: 26)
                                        else if (current)
                                          const Icon(Icons.play_circle_fill_rounded, color: AppColors.goldDeep, size: 34),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                            if (!header) return tile;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(4, i == 0 ? 2 : 12, 4, 8),
                                  child: Row(
                                    children: [
                                      const Expanded(child: Divider(color: Colors.white24, thickness: 1.5)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: Column(
                                          children: [
                                            Text(l.unitTitle, style: AppTheme.title(d, 18, color: AppColors.gold)),
                                            Text(
                                              l.unitEn,
                                              style: const TextStyle(color: Colors.white60, fontSize: 11.5, fontStyle: FontStyle.italic),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Expanded(child: Divider(color: Colors.white24, thickness: 1.5)),
                                    ],
                                  ),
                                ),
                                tile,
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
