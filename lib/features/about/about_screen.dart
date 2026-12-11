import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/dialect.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui_kit.dart';
import '../../state/providers.dart';
import '../glossary/glossary.dart' show suggestionsEmail;
import '../onboarding/splash_screen.dart' show BrandLogo;

/// People behind the app.
const developerName = (ckb: 'خالید ڕۆستەمپوور', kmr: 'Khaled Rostampour');
const developerBio = (ckb: 'ئەندازیاری باڵای نەرمەکاڵا لە Sojern', kmr: 'Endezyarê payebilind ê nermalavê li Sojern');
const developerLinkedIn = 'https://www.linkedin.com/in/khaledrostampour/';
const reviewerLinkedIn = 'https://www.linkedin.com/in/somayeh-karimi-720380255/';
const reviewerName = (ckb: 'سومەیە کەریمی', kmr: 'Somayeh Karimi');
const reviewerBio = (ckb: 'وەرگێڕ و پسپۆڕی خۆماڵیکردنی سەربەخۆ، ئینگلیزی ⇄ کوردی', kmr: 'Wergêr û pispora herêmîkirinê ya serbixwe, Îngilîzî ⇄ Kurdî');
const appVersion = '1.0.0';

/// Settings → About: who made the game, why, privacy policy, terms, sources, licences.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dialectProvider);
    final s = ref.watch(stringsProvider);
    final so = d == Dialect.sorani;
    final t = _AboutText(so);
    return Directionality(
      textDirection: d.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF173A5C), Color(0xFF1B2638), Color(0xFF0F1724)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: [
                      RoundButton(icon: d.isRtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 40, onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 8),
                      Text(t.title, style: AppTheme.title(d, 22)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      Center(child: BrandLogo(size: 0.8, only: d)),
                      const SizedBox(height: 6),
                      Center(child: Text('${s.version} $appVersion', style: AppText.onDarkCaption)),
                      const SizedBox(height: 14),
                      _Card(
                        icon: Icons.groups_rounded,
                        title: t.team,
                        child: Column(
                          children: [
                            _Person(
                              role: t.developer,
                              name: so ? developerName.ckb : developerName.kmr,
                              bio: so ? developerBio.ckb : developerBio.kmr,
                              icon: Icons.code_rounded,
                              link: developerLinkedIn,
                            ),
                            const SizedBox(height: 12),
                            _Person(
                              role: t.reviewer,
                              name: so ? reviewerName.ckb : reviewerName.kmr,
                              bio: so ? reviewerBio.ckb : reviewerBio.kmr,
                              icon: Icons.spellcheck_rounded,
                              link: reviewerLinkedIn,
                            ),
                          ],
                        ),
                      ),
                      _Card(icon: Icons.favorite_rounded, title: t.aboutUs, body: t.aboutUsBody),
                      _Card(icon: Icons.privacy_tip_rounded, title: t.privacy, body: t.privacyBody, initiallyOpen: false),
                      _Card(icon: Icons.gavel_rounded, title: t.terms, body: t.termsBody, initiallyOpen: false),
                      _Card(icon: Icons.menu_book_rounded, title: t.sources, body: s.creditsBody, initiallyOpen: false),
                      _Card(icon: Icons.mail_rounded, title: t.contact, body: suggestionsEmail.isEmpty ? t.contactSoon : '${t.contactBody}\n$suggestionsEmail'),
                      const SizedBox(height: 4),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => showLicensePage(context: context, applicationName: so ? 'خەزێنە' : 'Xezêne', applicationVersion: appVersion),
                          icon: const Icon(Icons.description_rounded, color: Colors.white70, size: 18),
                          label: Text(t.licences, style: AppText.onDarkCaption),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.icon, required this.title, this.body, this.child, this.initiallyOpen = true});
  final IconData icon;
  final String title;
  final String? body;
  final Widget? child;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(AppRadius.card - 6),
      boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 3))],
    ),
    clipBehavior: Clip.antiAlias,
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyOpen,
        leading: Icon(icon, color: AppColors.emeraldDeep),
        iconColor: AppColors.brown,
        collapsedIconColor: AppColors.brownSoft,
        title: Text(title, style: AppText.rowLabel),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [child ?? Text(body ?? '', style: AppText.body)],
      ),
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({required this.role, required this.name, required this.bio, required this.icon, this.link});
  final String? link;
  final String role;
  final String bio;
  final String name;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 20,
        backgroundColor: AppColors.gold.withValues(alpha: 0.25),
        child: Icon(icon, color: AppColors.brown, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: AppText.bodyStrong),
            Text(role, style: AppText.bodyStrong.copyWith(fontSize: 13.5, color: AppColors.emeraldDeep)),
            Text(bio, style: AppText.caption),
          ],
        ),
      ),
      if (link != null)
        IconButton(
          tooltip: 'LinkedIn',
          onPressed: () => launchUrl(Uri.parse(link!), mode: LaunchMode.externalApplication),
          icon: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: const Color(0xFF0A66C2), borderRadius: BorderRadius.circular(6)),
            child: const Text(
              'in',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, fontFamily: 'Nunito'),
            ),
          ),
        ),
    ],
  );
}

class _AboutText {
  _AboutText(this.so);
  final bool so;

  String get title => so ? 'دەربارەی ئێمە' : 'Derbarê me';
  String get team => so ? 'دروستکەران' : 'Çêkerên lîstikê';
  String get developer => so ? 'دیزاین و پەرەپێدان' : 'Sêwirandin û pêşxistin';
  String get reviewer => so ? 'پێداچوونەوەی زمانی کوردی' : 'Sererastkirina zimanê kurdî';
  String get aboutUs => so ? 'بۆچی خەزێنە؟' : 'Çima Xezêne?';
  String get aboutUsBody => so
      ? '«خەزێنە» واتە گەنجینە: گەنجینەیەکی وشە، پەندی پێشینان، شیعر، نووسەر، کتێب، شوێن و مێژووی کوردی، لە یارییەکی خۆشدا.\n'
            'خەزێنە یارییەکی وشەیی کوردییە بۆ هەموو تەمەنێک. ئامانجمان ئەوەیە زمانی کوردی بە شێوەیەکی خۆش و جوان بژی و گەشە بکات: '
            'وشە بدۆزیتەوە، پەندی پێشینان فێر بیت، شیعر بخوێنیتەوە و بە ناو شوێنە جوانەکانی کوردستاندا گەشت بکەیت.\n'
            'هەموو وێنە، دەنگ و مۆسیقاکانی یارییەکە تایبەت بۆ خەزێنە دروست کراون.'
      : '«Xezêne» tê wateya gencîneyê: gencîneyeke peyv, gotinên pêşiyan, helbest, nivîskar, pirtûk, cih û dîroka kurdî, di lîstikeke xweş de.\n'
            'Xezêne lîstikeke peyvan a kurdî ye ji bo her temenî. Armanca me ew e ku zimanê kurdî bi awayekî xweş û delal bijî û geş bibe: '
            'peyvan bibînî, gotinên pêşiyan hîn bibî, helbestan bixwînî û li cihên xweşik ên Kurdistanê bigerî.\n'
            'Hemû wêne, deng û muzîkên lîstikê bi taybetî ji bo Xezêneyê hatine çêkirin.';
  String get privacy => so ? 'سیاسەتی تایبەتمەندی' : 'Polîtîkaya nepeniyê';
  String get privacyBody => so
      ? '• خەزێنە هیچ هەژمارێک داوا ناکات و ناو، ژمارە یان ئیمەیڵت کۆ ناکاتەوە.\n'
            '• پێشکەوتن، ئەستێرە و وشە پاشەکەوتکراوەکانت تەنها لەسەر ئامێرەکەت دەمێننەوە. ئەگەر یارییەکە بسڕیتەوە، ئەوانیش دەسڕێنەوە.\n'
            '• بیرخستنەوەکان لەسەر ئامێرەکەت خۆیان ڕێکدەخەن و هیچ زانیارییەک نانێرن. لە ڕێکخستنەکاندا دەتوانیت بیانکوژێنیتەوە.\n'
            '• کڕین لە ڕێگەی Google Playەوە دەکرێت؛ ئێمە زانیاریی پارەدانت نابینین.\n'
            '• ڕیکلامەکان لەلایەن Google AdMobەوە پیشان دەدرێن، کە لەوانەیە ناسنامەی ڕیکلامی ئامێرەکەت بەکاربهێنێت. پێش ڕیکلامی کەسیکراو ڕەزامەندیت لێ وەردەگیرێت و دەتوانیت ڕەتی بکەیتەوە.\n'
            '• کاتێک پێشنیاری واتایەک دەنێریت، خۆت دیاری دەکەیت کە بە کام ئەپ بینێریت.\n'
            '• یارییەکە بۆ منداڵانیش گونجاوە و وشە ناشیرینەکان لێی دەرهێنراون.'
      : '• Xezêne hesabekê naxwaze û nav, hejmar an e-maîla te berhev nake.\n'
            '• Pêşketin, stêrk û peyvên te yên tomarkirî tenê li ser cîhaza te dimînin. Heke tu lîstikê jê bibî, ew jî tên jêbirin.\n'
            '• Bîranîn li ser cîhaza te bi xwe tên plankirin û tu agahî naşînin. Tu dikarî wan di mîhengan de vemirînî.\n'
            '• Kirîn bi riya Google Playê tên kirin; em agahiyên dayîna te nabînin.\n'
            '• Reklam ji aliyê Google AdMobê ve tên nîşandan, ku dibe ku nasnameya reklamê ya cîhaza te bi kar bîne. Berî reklamên kesane razîbûna te tê xwestin û tu dikarî red bikî.\n'
            '• Gava tu pêşniyara wateyekê dişînî, tu bi xwe hildibijêrî ku bi kîjan sepanê bişînî.\n'
            '• Lîstik ji bo zarokan jî guncav e û peyvên nexweş jê hatine derxistin.';
  String get terms => so ? 'مەرجەکانی بەکارهێنان' : 'Mercên bikaranînê';
  String get termsBody => so
      ? '• خەزێنە بۆ کاتبەسەربردن و فێربوونە. هەوڵمان داوە زانیارییەکان ڕاست بن، بەڵام ئەگەر هەڵەیەکت بینی، پێمان بڵێ.\n'
            '• ئەستێرە و گەوهەرەکان تەنها لەناو یارییەکەدا بەکاردێن و بە پارە ناگۆڕدرێنەوە.\n'
            '• کڕینەکان بەپێی یاساکانی Google Play دەگەڕێنرێنەوە. «گەڕاندنەوەی کڕینەکان» لە ڕێکخستنەکاندا کڕینە کۆنەکانت دەگەڕێنێتەوە.\n'
            '• دەقی شیعر و وتەکان هی خاوەنەکانیانن و سەرچاوەکانیان لە «سەرچاوەکان»دا هاتووە.'
      : '• Xezêne ji bo kêf û fêrbûnê ye. Me hewl daye ku agahî rast bin, lê heke tu şaşiyekê bibînî, ji me re bibêje.\n'
            '• Stêrk û gewher tenê di nav lîstikê de tên bikaranîn û bi pereyan nayên guhertin.\n'
            '• Kirîn li gorî rêzikên Google Playê tên vegerandin. «Kirînan vegerîne» di mîhengan de kirînên te yên berê vedigerîne.\n'
            '• Helbest û gotin yên xwediyên wan in û çavkaniyên wan di «Çavkanî» de hatine nivîsîn.';
  String get sources => so ? 'سەرچاوەکان' : 'Çavkanî';
  String get contact => so ? 'پەیوەندی' : 'Têkilî';
  String get contactBody => so ? 'بۆ پرسیار، پێشنیار یان ڕیکلام:' : 'Ji bo pirs, pêşniyar an reklamê:';
  String get contactSoon => so ? 'ئیمەیڵی پەیوەندی بەم زووانە لێرە دادەنرێت.' : 'E-maîla têkiliyê dê di demeke nêzîk de li vir be.';
  String get licences => so ? 'مۆڵەتی بەرنامە کراوەکان' : 'Lîsansên nermalavên vekirî';
}
