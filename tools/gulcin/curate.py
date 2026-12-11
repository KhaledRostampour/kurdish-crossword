#!/usr/bin/env python3
"""Picks the Gulçin items from the raw open-source dumps in tools/gulcin/sources/.

Sorani: the plainest couplets of each Sorani poet (Gorani divans left out), minus wine,
clerics, scripture and weapons; plus the short modern excerpts. Kurmanji: sayings of
well-known people from ku.wikiquote, plus modern excerpts.
Writes tools/gulcin/sources/{ckb,kmr}_gulcin.tsv for build_gulcin.py.
"""
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent / "sources"
PER_POET = 30
KMR_MAX = 450
GORANI = {"مەولەوی", "خانای قوبادی"}
SKIP_CKB = re.compile("مەی|ساقی|شەراب|مەیخانە|بادە|مەست|شێخ|مەلا|سۆفی|زاهید|واعیز|قورعان|قورئان|مزگەوت|نوێژ|پەیەمبەر|پێغەمبەر|"
                      "تفەنگ|لەعنەت|کافر|جیهاد|کوشتن|خوێن|گوو|کێر|قوون|ئەڵڵا|عەرەب|تورک|عەجەم|فارس")
SKIP_KMR = re.compile(r"\b(Xwedê|Xweda|xwedê|dîn|şerab|mey|şer|kuştin|xwîn|cihû|ereb|tirk|faris)\b", re.I)


def rows(name):
    lines = [l for l in (HERE / name).read_text(encoding="utf-8").splitlines() if l.strip() and not l.startswith("#")]
    head = lines[0].split("\t")
    return [dict(zip(head, l.split("\t"))) for l in lines[1:]]


# Couplets read and picked by hand (row numbers in ckb_poems.tsv, header excluded):
# self-contained, clear and kind; no satire of people, wine, clerics or obscure riddles.
PICKED_CKB = [6, 16, 22, 38, 48, 607, 612, 632, 638, 901, 908, 909, 919, 924, 927, 931, 1201, 1215, 1216, 1223, 1225, 1227, 1235,
              1500, 1505, 1513, 1517, 1524, 1529, 1828, 1835, 1840, 2100, 2125, 2127, 2128, 2141, 2146, 2405, 2407, 2413, 2417, 2421,
              2428, 2436, 2449, 2701, 2720, 2721, 2723, 2741, 3612, 3615, 3625, 3907, 3925, 3934, 4500, 4516, 4520, 4531, 4541, 4543,
              4802, 4803, 4838, 4840, 4842]

MODERN_CKB = ["ئەوێستە تۆی لە شەوی تار", "ھەموو ئاواتی ئاکامم", "ئەمڕۆ ھەندێ وشەم", "دەزانن من کچێکم", "خەمم سەربەرز و شاییم"]


def ckb():
    out = []
    all_rows = rows("ckb_poems.tsv")
    for i in PICKED_CKB:
        r = all_rows[i]
        work = re.sub(r"\s*—.*$", "", r.get("work", ""))
        out.append([r["text"], r["author"], work, r.get("licence", ""), "poem"])
    for r in rows("ckb_poems_modern.tsv"):
        t = r["text"]
        if not any(t.startswith(k) for k in MODERN_CKB):
            continue
        out.append([t, r["author"], r.get("work", ""), "copyright - permission needed", "poem"])
    out += picked_lines("gulcin_new_ckb.tsv", NEW_CKB, kind="poem_modern")
    out += proverbs("sorani.tsv", "sorani_wikipedia.tsv", "پەندی پێشینان", 200)
    out += translated("ckb_new_translated.tsv")
    seen = {x[0] for x in out}
    out += [x for x in translated("gulcin_more_ckb.tsv") if x[0] not in seen]  # sourced en.wikiquote sayings, translated
    out += [x for x in translated("gulcin_more2_ckb.tsv") if x[0] not in seen]  # more of the same + Pîremêrd verse proverbs (ckb.wikipedia)
    out += [r_[:5] for r_ in (l.split("\t") for l in (HERE / "ckb_sayings_translated.tsv").read_text(encoding="utf-8").splitlines()[1:]) if r_[0]]
    write("ckb_gulcin.tsv", out)


NAME_TAIL = re.compile(r"^(.*[.!?])\s+((?:[A-ZÇÊÎŞÛ][\w.'’-]*|pendek|nenas)(?:\s+(?:[A-ZÇÊÎŞÛa-zçêîşû][\w.'’()|-]*)){0,4})$")
SKIP_KMR_THEME = re.compile(r"\b(jin|jinê|jinan|jinek|keç|keçan|zelam|mêr|ebe|şampanya|leşker|siltan|padişah|şûr|siyasî|mirin|miribam|zincîr|Simpson|Byron)\b", re.I)


def clean_kmr(text, author):
    text = text.strip().lstrip("*").strip().strip('"')
    author = author.strip()
    if author.lower() == "nenas":
        author = ""
    if author and (author[0].islower() and not author.startswith(("pendek", "nenas")) or len(author) > 45):
        text, author = text + "\n" + author, ""  # the dump split a two-line saying
    if not author:
        m = NAME_TAIL.match(text)
        if m:
            text, author = m.group(1), m.group(2)
    author = author.split("|")[-1].strip()
    if author.lower() in ("nenas", ""):
        author = ""
    elif author.lower().startswith("pendek"):
        author = "Gotina pêşiyan" + author[6:].replace("pendek", "")  # "pendek fînlendî" -> proverb
    return text.replace('""', '"'), author


THEMES = {"Dost û dijmin", "Perwerde", "Kar û xebat", "Wêrekî û tirsokî", "Şînî û şadî", "Biserketin û têkçûn",
          "Bi hev re û bi tenê", "Zarrok", "Evîn", "Jiyan", "Bawerî", "Aştî", "Azadî", "Zanîn"}


# Read by hand: unclear translations, jokes, cynicism, war, politics, gender, wine and duplicates.
DROP_KMR = [
    'Rondik qedera mirovan in.',
    'Bar hevberî hêza hespî ye.',
    'Xem her saetekê dikin deh.',
    'Her tişt wa ne wek tu dikî.',
    'Kurrê bavê çirûk felîte ye.',
    'Şerrê hemiyan dijî hemiyan.',
    'Wêrek berdiliyên Felekê ne.',
    'Tirsê wêrekiya wî zêde kir.',
    'Kes ji karî bi xwe hez nake.',
    'Karê bo karî dij-siriştî ye.',
    'Wêrekî belkî êşek dijwar be.',
    'Di girî de cûnek zewqê heye.',
    'Optîmîzm Baweriya Şorreşê ye.',
    'Piçek dostanî heye lê dost na.',
    'Baş e mirov bijî daku bielime.',
    'Bila xelk bikêlin, em binivin.',
    'Kesê ti neke, şaşiyan jî nake.',
    'Feneke ecêbiyan - tu ecêbî yî.',
    'Her dewlet ji malbatan pêk tê.',
    'Gel jibîrkirî, gelî jibîrkirî.',
    'Bitenê mîna fenergeha deryayê.',
    'Kêf avis dikin, xem diafirînin',
    'Ti tişt bo mirbaran ne dijwar ',
    'Yê tembel herdem biniyet e bik',
    'Jiyan asan e bo wî yê şerm nak',
    'Li Xemistanê em hemî bi tenê n',
    'Ji xanîkî dibe giremêrek derke',
    'Xebat yek ji şêweyên hêrsbûnê ',
    'Dinivîsim ji ber ku ne mecbûr ',
    'Tenêtî bendewariya li Yezdanî ',
    'Ew dijî yê wêrekiya xwe radigi',
    'Okyanos ne bêqirax e - xem jî ',
    'Ji pirtûkan kes fêrî mirovan n',
    'Kesê şaşiyan neke, ti din jî n',
    'Erkê xwe yê nêzîk baş bi cih b',
    'Em nikarin bêyî jan perwerde b',
    'Kar bi xwe bikirê xwe kêfxweş ',
    'Madem hemî çewt in, hemî diris',
    'Dinya jibîrkirî, dinyayê jibîr',
    'Ti tişt wek rondikan zû ziwa n',
    'Giriyê mirovan baştirîn mafê w',
    'Zimanê dostan ne tenê peyvên p',
    'Bêyî coşdariyê ti tişt peyda n',
    'Tişta bênvedan bo nebe xwe ran',
    'Xema me resen e ger kes ne şah',
    'Ji karî direvim tevî ku xelk b',
    'Wek em dibêjin bike, ne wek em',
    'Tenêtî vedijîne, vederbûn vedi',
    'Bawer bike kêfa resen tiştek c',
    'Jidestdana kêfê jidestdana hem',
    'Hikûmet em in, em hikûmet in, ',
    'Deng divê bên pîvandin, ne hes',
    'Bo yê têr bisteh her welat war',
    'Tirskar bi xwe ji xelkê pitir ',
    'Mirov heywanek e ku amûran bi ',
    'Ji karê hinan hinên dî mifa we',
    'Tenêtî hingê herî kêm e dema b',
    'Bo belayan felsefe vexwirakek ',
    'Pirr plan tenê pêşbîniyên nebi',
    'Diyarî digihin wî yê xeyalan d',
    'Bitenêbûn baştirîn qûtê berhem',
    'Ji felsefeyê li dermanê derdan',
    'Ti tiştek ne wek teoriyek baş ',
    'Her mirov mirovatî ye, dîroka ',
    'Mirov ji civakê li mifa û pena',
    'Tarî ye xanîkê bêbav, sar e sa',
    'Razber û jixwetêr, û bitenê mî',
    'Min ti dost ji tenêtiyê dostti',
    'Di navbera dostan de ti tişt n',
    'Mirov bi her tiştî dikerrixe j',
    'Ew erkê min e û herwiha wisan ',
    'Wêrekî qet tine ye; hemî piley',
    'Kêm tirsonekî hay ji hemî tirs',
    'Ma ti kes dibe kole ger ji mir',
    'Di mirinê de dinivî bêyî ku xe',
    'Ne baş e bextreş bî lê baş e b',
    'Dibe salê carekê mirov heyto-h',
    'Tenê kêf malê resen e, tiştên ',
    'Zîrekî êşek e ya ku ciwan û ca',
    'Bicihanîna erkan ew e ya em ji',
    'Min erkê xwe kiriye, qet ne ti',
    'Dostên rast bi hev re li cudah',
    'Ji bilî hêbitînê ti destpêk bo',
    'Em hemî têk çûne - bi kêmî ji ',
    'Nan ne bi xwarinê lê bi xwesti',
    'Kar baştirîn yarê min e. Lê ne',
    'Ger tiştekî îro û sibê nekî, d',
    'Yê xelk jê ditirse, divê ji ge',
    'Pirtûk pirr kêm tiştên dinyayî',
    'Canîkên herî neqet (şûm) dibin',
    'Mirovê bi tenê hertim di civat',
    'Dê bêt dîtin ku dewlet hejî ta',
    'Seredana tenêtiyê xweş e lê ma',
    'Wek hemî tirsonekan, wî jî xwe',
    'Rexek dinyayê nikare di kêfa r',
    'Ger kêlîka dawiyê neba, ti tiş',
    'Çi yê te be yê min e, û çi yê ',
    'Ger mirov bi tenê biêşe, dilê ',
    'Jiyan kurt e lê bela wê dirêj ',
    'Hemî karên bimeaş mejî dimêjin',
    'Sava - ax çi destpêkek xweş e ',
    'Çepikên tenê kesekî jî xwedî b',
    'Xwe ji bîr bike! Mereqa xwe bi',
    'Yên bawer dikin ku dê ebedî bi',
    'Min dibistana dijwar ya bivê-n',
    'Em hêdîka fêr dibin ji bîr bik',
    'Tirsa ji berpirsiyariyê nisaxi',
    'Diogenesî li bavî dida dema ku',
    'Ne xirab e azad bî yan kole bî',
    'Encax di mirina xwe de mirov b',
    'Xeternak e xwe biavêjî ser tex',
    'Bawer im ku seksuelîtî bingeha',
    'Jixwe zarrok jî vê fam dikin. ',
    'Divê bistehiyê hem çav û hem j',
    'Tirsa ji jiyanê êşa xweşdivî y',
    'Talûketî tirsê diafirînin, û t',
    'Hin tişt hene nikarî jê birevî',
    'Wey li derdên mirovan, ax çend',
    'Ferheng tek cih e ku lê biserk',
    'Bikoşe bêna xwe fire bikî û ji',
    'Tek cihê lê biserkeftin ji ber',
    'Mal bi hinêrê tê parastin, ne ',
    'Tu erkê xwe bi cih bîne, ya ma',
    'Wêrekî ew e ku ji du xirabiyan',
    'Nan û meya xwe bi baştirîn dos',
    'Niqte û piwan digihin wî yê ka',
    'Kurrê herî biçûk neçar e keman',
    'Hişyar be li her xebatê ya hew',
    'Demokrasî rê dide her kesî ku ',
    'Min hê ti hevalên ji tenêtiyê ',
    'Hêvî dikim bizanim ku ji goriy',
    'Ta pêşî ne newêrek bî, nikarî ',
    'Tirsa ji pêşerojê rastiya vê g',
    'Birecife tu yê ku tawan kirine',
    'Dost carine bi wateya xwe ve v',
    'Vegerrîna berdewam li tiştek n',
    'Yên bi rêyên cuda dimeşin bi h',
    'Dewlet hin makîneyên mezin in ',
    'Xwehezî hertim hevrêya tenêtiy',
    'Mêrek wêrek bo peydakirina hel',
    'Bêguman bo yên ditirsin ev din',
    'Dost ne tenê di harmoniyê lê d',
    'Gazinan li dostê xwe bike ger ',
    'Dostaniya qut bibe ti car dest',
    'Ger dijwarî bên jî, ma çi feyd',
    'Ta em ne amadeyî mirinê bin, e',
    'Ger du mirov mîna hev biramin,',
    'Ev e me savayek: ji serek hût ',
    'Bi rastî wêrek bûye yê yekem k',
    'Kesê pirr êş kişandiye, pirr f',
    'Yên dibêjin ku li gupikê teng ',
    'Ger nehatibî perwerdekirin, di',
    'Ger ji ji fêrbûnê hez bikî, he',
    'Min ji gupikê dest pê kir û tê',
    'Li kêlîka bextreşiyê bipûnije:',
    'Di hezkirinê de ew başî heye k',
    'Gelek kes bawer dikin ku xem b',
    'Dema zarrok tê perwerdekirin, ',
    'Hişmendî herdem kêrî mirovî tê',
    'Belayê em ji miriyan veqetandi',
    'Dewlet ne tenê ji lebx û libin',
    'Ger min hindî xelkê xwendiba, ',
    'Zarroyên miskîn ti naxwazin: z',
    'Mirov dê neçar bibe jiyanek bê',
    'Armancek mezin ya fêrbûnê gerr',
    'Nîne xemgîntir dîmen ji pesîmî',
    'Berevajî mezinan, zarrok ne he',
    'Xwezî bi dengdana gel neyêm me',
    'Nîne ti tişt yê nikare bibe se',
    'Divê bi cidî li tiştekî binerî',
    'Ma ne ecêb e ku kesê zarro nîn',
    'Em ne bo jiyanê fêr dibin lê b',
    'Nijada mirovan dê biruxiya ege',
    'Ma çima hest bi tenêtiyê bikim',
    'Civak ji zindanan ya herî teng',
    'Demokrasî bi kurtî tê wateya p',
    'Ma dê çi ji xewnên têrxem bo t',
    'Her bidestxistiya dahîtiyê ji ',
    'Biserketin herdem berdemî ye; ',
    'Neqettirîn zarrok jî bi gotin ',
    'Rondik zû ziwa dibe, bi taybet',
    'Nîv ji zarrokên cîhanê gorî dî',
    'Dûriya ji mirovan tê wateya hi',
    'Civakê mirov guherrandiye. Êdî',
    'Biwêre rastî dijwariyan bêyî d',
    'Sava - firişteyek e ku çengên ',
    'Mirovê tenê ji xwe hez bike, j',
    'Takekes dikarin civatan pêk bî',
    'Li gor demokratan heqî ew e ya',
    'Xweşiya zarrokiyê ew e ku speh',
    'Ti civat nikare razemeniyek ji',
    'Belê, bihêlin zarrok ji xwe re',
    'Dest ji belayan bernede lê wêr',
    'Ger bixwazî kurrî binasî, fêrî',
    'Bîna sîran ji devê yek bedew /',
]


SAADI = [1073, 1076, 1077, 1090, 1092, 1093, 1097, 1101, 1108, 1110, 1113, 1121, 1126, 1128]


def kmr():
    out = []
    for r in rows("kmr_sayings.tsv"):
        if r.get("theme", "") not in THEMES or '"' in r["author"]:
            continue  # rows the dump shifted into the wrong columns
        t, a = clean_kmr(r["text"], r["author"])
        if SKIP_KMR.search(t) or SKIP_KMR_THEME.search(t + " " + a) or not 25 <= len(t) <= 200:
            continue
        out.append([t, a, r.get("theme", ""), r.get("licence", ""), "saying"])
    # Se'dî's Gulistan, in Kurmanji: two-line advice the dump split over two columns (file line numbers)
    lines = (HERE / "kmr_sayings.tsv").read_text(encoding="utf-8").splitlines()
    for n in SAADI:
        c = lines[n - 1].split("\t")
        out.append([c[0].strip() + " / " + c[1].strip(), "Se'diyê Şîrazî", "Gulistan", c[3], "saying"])
    # spread over themes, shortest first within each theme
    out.sort(key=lambda x: len(x[0]))
    seen_theme, picked = {}, []
    for x in out:
        if x[2] == "Gulistan" or seen_theme.get(x[2], 0) < 60:
            seen_theme[x[2]] = seen_theme.get(x[2], 0) + 1
            picked.append(x)
    out = [x for x in picked[:KMR_MAX] if not any(x[0].startswith(d) for d in DROP_KMR)]
    # the theme column only spread the picks; it is not a book title
    out = [[x[0].replace("kêrxweş", "kêfxweş"), x[1], x[2] if x[2] == "Gulistan" else ""] + x[3:] for x in out]
    out += picked_lines("gulcin_new_kmr.tsv", NEW_KMR, kind="saying", work="")
    out += translated("kmr_new_translated.tsv")
    seen = {x[0] for x in out}
    out += [x for x in translated("gulcin_more_kmr.tsv") if x[0] not in seen]  # sourced en.wikiquote sayings, translated
    out += [x for x in translated("gulcin_more2_kmr.tsv") if x[0] not in seen]
    out += proverbs("kurmanji.tsv", "kurmanji_wiktionary.tsv", "Gotina pêşiyan a kurdî", 80)
    out += [[r["text"], r["author"], r.get("work", ""), "copyright - permission needed", "poem"] for r in rows("kmr_poems_modern.tsv")]
    write("kmr_gulcin.tsv", out)


PROVERB_SKIP = re.compile(r"Xwedê|Xweda|xwedê|gur dixwe|kuştin|jin|keç|mêr|خودا|خوا|ژن|کچ|پیاو|کوشت|گوو|قوون")


def proverbs(own, wiki, author, limit):
    """Kurdish proverbs from tools/proverbs (our own list and the Wiktionary/Wikipedia one)."""
    base = HERE.parent.parent / "proverbs"
    out = []
    for name in (own, wiki):
        lic = "CC BY-SA 4.0" if name == wiki else "own"
        for l in (base / name).read_text(encoding="utf-8").splitlines():
            if not l.strip() or l.startswith("#"):
                continue
            t = l.split("\t")[0].strip().rstrip(".")
            if 12 <= len(t) <= 70 and not PROVERB_SKIP.search(t):
                out.append([t, author, "", lic, "saying"])
    return out[:limit]


# Newer voices, read by hand (file line numbers in the PC's gulcin_new_*.tsv dumps).
# Sorani: 20th-century poets (Goran, Faiq Bêkes, Sheikh Nuri, Zêwer); riddles, politics, wine and satire left out.
NEW_CKB = [8, 9, 19, 63, 90, 102, 103, 105, 107, 118, 124, 130, 136, 143, 152, 164, 178, 186, 190, 198, 214, 233, 243, 248,
           256, 260, 272, 302, 307]
# Kurmanji: sayings of people born after 1850 (ku.wikiquote); Wilde mostly left out (cynical), gender jokes dropped.
NEW_KMR = [5, 9, 23, 45, 63, 85, 86, 87, 88, 89, 91, 92, 93, 96, 98, 100, 104, 110, 112, 114, 116, 120, 125, 127, 129, 131, 135,
           141, 146, 152, 159, 162, 163, 168, 173, 176, 181, 191, 193, 195, 199, 200, 202, 205, 218, 219, 220, 227, 234, 235, 236,
           238, 241, 242, 244, 245, 248, 250, 255, 259]


def picked_lines(name, numbers, kind, work=None):
    lines = (HERE / name).read_text(encoding="utf-8").splitlines()
    out = []
    for n in numbers:
        c = lines[n - 1].split("\t")
        text = c[0].strip().strip('"').replace('""', '"').replace("\\n", " / ")
        text = text[0].upper() + text[1:] if text and text[0].islower() else text
        out.append([text, c[1].strip(), c[2].strip() if work is None else work, c[3].strip(), kind])
    return out


def translated(name):
    """Sayings of modern people that we translated from en.wikiquote (CC BY-SA 4.0)."""
    lines = (HERE / name).read_text(encoding="utf-8").splitlines()[1:]
    return [l.split("\t")[:5] for l in lines if l.strip()]


def write(name, out):
    body = "text\tauthor\twork\tlicence\tkind\n" + "\n".join("\t".join(x) for x in out) + "\n"
    (HERE / name).write_text(body, encoding="utf-8")
    print(name, len(out))


ckb()
kmr()
