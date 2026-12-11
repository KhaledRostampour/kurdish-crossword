import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/audio/audio_service.dart';
import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_icons.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../learn/learn.dart';
import 'glossary.dart';

String learnKey(Dialect d, String word) => '${d.name}:$word';

/// Slide-up card with a word's meaning in Kurdish and English, dictionary and
/// Wikipedia links, and a button to keep it in "My words".
Future<void> showWordInfo(BuildContext context, String word) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WordInfo(word: word),
  );
}

class _WordInfo extends ConsumerWidget {
  const _WordInfo({required this.word});
  final String word;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final d = ref.watch(dialectProvider);
    final g = ref.watch(glossaryProvider(d)).value;
    final key = learnKey(d, word);
    final base = g?.lookup(word) ?? const WordInfo();
    final mine = ref.watch(userProvider.select((u) => u.myMeanings[key]));
    final info = base.withMine(mine);
    final saved = ref.watch(userProvider.select((u) => u.learnWords.contains(key)));
    final mq = MediaQuery.of(context);

    Future<void> open(Uri uri) async {
      ref.read(audioProvider).play(Sfx.tap);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }

    return Directionality(
      textDirection: d.textDirection,
      child: Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.85),
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KilimStrip(height: 9),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 18 + mq.padding.bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(KurdishText.titleCase(word, d), style: AppTheme.title(d, 34, color: AppColors.brown)),
                        ),
                        if (wordClip(word, d, ref.watch(voiceClipsProvider).value ?? const {}) case final clip?)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: RoundButton(icon: Icons.volume_up_rounded, size: 36, onTap: () => ref.read(audioProvider).playVoice(clip)),
                          ),
                        RoundButton(icon: Icons.close_rounded, size: 36, iconColor: AppColors.brown, onTap: () => Navigator.of(context).pop()),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // three languages: this dialect, the other dialect, English
                    if (info.ku?.isNotEmpty ?? false)
                      _Meaning(label: s.kurdishMeaning, text: info.ku!, dir: TextDirection.ltr, flag: d == Dialect.sorani ? 'SO' : 'KU'),
                    if (info.alt?.isNotEmpty ?? false)
                      _Meaning(label: s.otherDialectWord, text: info.alt!, dir: TextDirection.ltr, flag: d == Dialect.sorani ? 'KU' : 'SO'),
                    if (info.en?.isNotEmpty ?? false) _Meaning(label: s.englishMeaning, text: info.en!, dir: TextDirection.ltr, flag: 'EN'),
                    if (mine != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.emeraldDeep),
                            const SizedBox(width: 6),
                            Expanded(child: Text(s.yourMeaning, style: AppText.caption)),
                          ],
                        ),
                      ),
                    // players can correct a meaning: kept on the phone, and they can send it to us
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _editMeaning(context, ref, word, base, info),
                          icon: const Icon(Icons.edit_rounded, size: 18, color: AppColors.skyDeep),
                          label: Text(
                            s.editMeaning,
                            style: const TextStyle(color: AppColors.skyDeep, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _sendSuggestion(ref, word, info),
                          icon: const Icon(Icons.send_rounded, size: 18, color: AppColors.skyDeep),
                          label: Text(
                            s.sendSuggestion,
                            style: const TextStyle(color: AppColors.skyDeep, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    if (mine == null && info.draft && info.hasMeaning)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.rate_review_rounded, size: 16, color: AppColors.goldDeep),
                            const SizedBox(width: 6),
                            Expanded(child: Text(s.draftMeaning, style: AppText.caption)),
                          ],
                        ),
                      ),
                    if (!info.hasMeaning)
                      Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(color: AppColors.creamDeep.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(AppRadius.tile)),
                        child: Row(
                          children: [
                            const Icon(Icons.travel_explore_rounded, color: AppColors.brownSoft),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s.noMeaningYet, style: AppText.body)),
                          ],
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (info.wikt != null)
                          _LinkChip(icon: Icons.menu_book_rounded, label: s.openWiktionary, onTap: () => open(Uri.parse(info.wikt!)))
                        else if (g != null)
                          _LinkChip(icon: Icons.search_rounded, label: s.searchDictionary, onTap: () => open(g.searchUri(word))),
                        if (info.vejin != null)
                          _LinkChip(icon: Icons.translate_rounded, label: s.openOnlineDictionary, onTap: () => open(Uri.parse(info.vejin!))),
                        if (info.wiki != null) _LinkChip(icon: Icons.public_rounded, label: s.openWikipedia, onTap: () => open(Uri.parse(info.wiki!))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GlossyButton(
                      label: saved ? s.inMyWords : s.addToMyWords,
                      icon: saved ? Icons.bookmark_added_rounded : Icons.bookmark_add_rounded,
                      kind: saved ? ButtonKind.neutral : ButtonKind.primary,
                      size: ButtonSize.medium,
                      onTap: () {
                        ref.read(audioProvider).play(saved ? Sfx.tap : Sfx.star);
                        ref.read(userProvider.notifier).update((u) {
                          if (saved) {
                            u.learnWords.remove(key);
                          } else {
                            u.learnWords.add(key);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meaning extends StatelessWidget {
  const _Meaning({required this.label, required this.text, required this.dir, required this.flag});
  final String label;
  final String text;
  final TextDirection dir;
  final String flag;
  @override
  Widget build(BuildContext context) {
    // Kurdish definitions come from the Kurmanji Wiktionary or are Sorani text; let the text pick its own direction.
    final rtl = RegExp('[؀-ۿ]').hasMatch(text);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: AppColors.creamDeep, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.brownSoft, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  flag,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: AppText.sectionLabel),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: Text(text, textDirection: rtl ? TextDirection.rtl : dir, style: AppText.bodyStrong),
          ),
        ],
      ),
    );
  }
}

class _LinkChip extends StatelessWidget {
  const _LinkChip({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.sky.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.sky, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.skyDeep),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(color: AppColors.skyDeep, fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.skyDeep),
          ],
        ),
      ),
    );
  }
}

Future<void> _sendSuggestion(WidgetRef ref, String word, WordInfo info) async {
  final s = ref.read(stringsProvider);
  final d = ref.read(dialectProvider);
  final body = s.suggestionBody(KurdishText.display(word, d), info.ku ?? '', info.alt ?? '', info.en ?? '');
  if (suggestionsEmail.isNotEmpty) {
    final uri = Uri(
      scheme: 'mailto',
      path: suggestionsEmail,
      query: 'subject=${Uri.encodeComponent('Peyvistan: ${KurdishText.display(word, d)}')}&body=${Uri.encodeComponent(body)}',
    );
    if (await launchUrl(uri)) return;
  }
  await SharePlus.instance.share(ShareParams(text: body));
}

Future<void> _editMeaning(BuildContext context, WidgetRef ref, String word, WordInfo base, WordInfo current) async {
  final s = ref.read(stringsProvider);
  final d = ref.read(dialectProvider);
  final key = learnKey(d, word);
  final ku = TextEditingController(text: current.ku ?? '');
  final alt = TextEditingController(text: current.alt ?? '');
  final en = TextEditingController(text: current.en ?? '');
  // Explicit dark text on white: the app theme is dark, which made typed text white on white.
  const fieldText = TextStyle(color: AppColors.brown, fontSize: 16, fontWeight: FontWeight.w600);
  InputDecoration deco(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.brownSoft),
    floatingLabelStyle: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w700),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.tile)),
  );
  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => Theme(
      data: Theme.of(ctx).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.brown,
          selectionColor: AppColors.gold.withValues(alpha: 0.45),
          selectionHandleColor: AppColors.emeraldDeep,
        ),
      ),
      child: Directionality(
        textDirection: d.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.cream,
          title: Text('${s.editMeaning}: ${KurdishText.titleCase(word, d)}', style: AppTheme.title(d, 20, color: AppColors.brown)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.editMeaningHint, style: AppText.caption),
                const SizedBox(height: 10),
                TextField(controller: ku, maxLines: 3, minLines: 1, style: fieldText, cursorColor: AppColors.brown, decoration: deco(s.kurdishMeaning)),
                const SizedBox(height: 8),
                TextField(
                  controller: alt,
                  style: fieldText,
                  cursorColor: AppColors.brown,
                  maxLines: 2,
                  minLines: 1,
                  textDirection: d == Dialect.sorani ? TextDirection.ltr : TextDirection.rtl,
                  decoration: deco(s.labelOtherDialect),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: en,
                  maxLines: 3,
                  minLines: 1,
                  style: fieldText,
                  cursorColor: AppColors.brown,
                  textDirection: TextDirection.ltr,
                  decoration: deco(s.englishMeaning),
                ),
              ],
            ),
          ),
          actions: [
            if (ref.read(userProvider).myMeanings.containsKey(key))
              TextButton(
                onPressed: () {
                  ref.read(userProvider.notifier).update((u) => u.myMeanings.remove(key));
                  Navigator.of(ctx).pop(false);
                },
                child: Text(s.resetMeaning, style: const TextStyle(color: AppColors.rubyDeep)),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                s.cancel,
                style: const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.emeraldDeep, foregroundColor: Colors.white),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.save, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
  if (saved == true) {
    final m = <String, String>{};
    void put(String k, String v, String? orig) {
      final t = v.trim();
      if (t.isNotEmpty && t != (orig ?? '')) m[k] = t;
    }

    put('ku', ku.text, base.ku);
    put('alt', alt.text, base.alt);
    put('en', en.text, base.en);
    ref.read(userProvider.notifier).update((u) {
      if (m.isEmpty) {
        u.myMeanings.remove(key);
      } else {
        u.myMeanings[key] = m;
      }
    });
    if (context.mounted) showToast(context, s.meaningSaved, color: AppColors.emeraldDeep);
  }
  ku.dispose();
  alt.dispose();
  en.dispose();
}
