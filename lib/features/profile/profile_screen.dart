import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/content_repository.dart';
import '../../state/providers.dart';
import '../glossary/my_words_screen.dart';

/// Kurdish-motif avatars: (icon, background color).
const avatars = <(IconData, Color)>[
  (Icons.landscape_rounded, Color(0xFF2E7D5B)),
  (Icons.local_florist_rounded, Color(0xFFB0412E)),
  (Icons.music_note_rounded, Color(0xFF7A542E)),
  (Icons.auto_stories_rounded, Color(0xFF5E4B8B)),
  (Icons.wb_sunny_rounded, Color(0xFFD98A2B)),
  (Icons.castle_rounded, Color(0xFF8C6239)),
  (Icons.water_rounded, Color(0xFF1F78B4)),
  (Icons.local_fire_department_rounded, Color(0xFFE05A2B)),
];

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.index, this.size = 80, this.selected = false});
  final int index;
  final double size;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final a = avatars[index % avatars.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color.lerp(a.$2, Colors.white, 0.3)!, a.$2]),
        border: Border.all(color: selected ? AppColors.gold : Colors.white, width: selected ? 4 : 3),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8)],
      ),
      child: Icon(a.$1, color: Colors.white, size: size * 0.5),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.content});
  final Content content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final u = ref.watch(userProvider);
    final p = u.prog(d);
    final levelsDone = (p.level - 1).clamp(0, content.levelCount);
    String num(int v) => KurdishText.number(v, d);
    final stats = <(IconData, String, String)>[
      (Icons.flag_rounded, s.statLevels, num(levelsDone)),
      (Icons.spellcheck_rounded, s.statWords, num(p.wordsFound)),
      (Icons.photo_album_rounded, s.statPostcards, '${num(p.postcards.length)}/${num(content.phases.length)}'),
      (Icons.auto_stories_rounded, s.statBonus, num(p.bonusFound)),
      (Icons.flutter_dash_rounded, s.statBirds, num(p.birds)),
      (Icons.calendar_month_rounded, s.dailyPuzzle, num(p.dailyDates.length)),
    ];
    final achievements = <(String, bool)>[
      ('${s.statLevels} ${num(10)}', levelsDone >= 10),
      ('${s.statLevels} ${num(100)}', levelsDone >= 100),
      ('${s.statWords} ${num(500)}', p.wordsFound >= 500),
      ('${s.statBonus} ${num(50)}', p.bonusFound >= 50),
      ('${s.statBirds} ${num(10)}', p.birds >= 10),
      ('${s.statPostcards} ${num(6)}', p.postcards.length >= 6),
    ];
    final name = u.nickname ?? s.defaultNickname;
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          children: [
            const Positioned.fill(child: AmbientParticles(count: 16)),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                children: [
                  Row(
                    children: [
                      RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                      const Spacer(),
                    ],
                  ),
                  Center(
                    child: Pressable(
                      onTap: () => _pickAvatar(context, ref),
                      child: Stack(
                        children: [
                          AvatarCircle(index: u.avatar, size: 104),
                          const Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.emerald,
                              child: Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      s.nickname.toUpperCase(),
                      style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                  Center(
                    child: Pressable(
                      onTap: () => _editName(context, ref, name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white54),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                            const SizedBox(width: 6),
                            const Icon(Icons.edit_note_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(18)),
                    child: GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.05,
                      children: [
                        for (final st in stats)
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(st.$1, color: AppColors.brownSoft),
                              Text(
                                st.$3,
                                style: AppText.cardTitle,
                              ),
                              Text(
                                st.$2,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlossyButton(
                    label: '${s.myWords} (${KurdishText.number(u.learnWords.where((k) => k.startsWith('${d.name}:')).length, d)})',
                    icon: Icons.bookmarks_rounded,
                    kind: ButtonKind.secondary,
                    size: ButtonSize.medium,
                    onTap: () => Navigator.of(context).push(FadeScaleRoute(child: const MyWordsScreen())),
                  ),
                  const SizedBox(height: 16),
                  Text(s.achievements, style: AppTheme.title(d, 20)),
                  const SizedBox(height: 8),
                  for (final a in achievements)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: a.$2 ? const Color(0xFF1E4D3A) : Colors.white10,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: a.$2 ? AppColors.gold : Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Icon(a.$2 ? Icons.emoji_events_rounded : Icons.lock_outline_rounded, color: a.$2 ? AppColors.gold : Colors.white38),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                          if (a.$2) const StarIcon(size: 22),
                        ],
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

  void _pickAvatar(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    showGamePopup(
      context,
      (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final cur = ref.watch(userProvider).avatar;
          return GamePopup(
            title: s.chooseAvatar,
            onClose: () => Navigator.pop(ctx),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < avatars.length; i++)
                  Pressable(
                    onTap: () => ref.read(userProvider.notifier).update((u) => u.avatar = i),
                    child: AvatarCircle(index: i, size: 64, selected: i == cur),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _editName(BuildContext context, WidgetRef ref, String current) {
    final s = ref.read(stringsProvider);
    final ctrl = TextEditingController(text: current);
    showGamePopup(
      context,
      (ctx) => GamePopup(
        title: s.nickname,
        onClose: () => Navigator.pop(ctx),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              maxLength: 18,
              autofocus: true,
              style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 18),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            GlossyButton(label: s.save, onTap: () {
                final v = ctrl.text.trim();
                ref.read(userProvider.notifier).update((u) => u.nickname = v.isEmpty ? null : v);
                Navigator.pop(ctx);
              }, kind: ButtonKind.primary, size: ButtonSize.medium),
          ],
        ),
      ),
    );
  }
}
