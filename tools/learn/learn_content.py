"""Hand-written "Learn Kurdish" lessons for Sorani and Kurmanji.

Every text here is our own. Example words are everyday words that are also
grid words or common dictionary words. build_learn.py turns this into
assets/data/<dialect>/learn.json and adds practice words for the letter wheel.

Card kinds:
  letter   g, lat, en (English sound tip), ex, exEn, [note, noteEn]
  note     h, b, en
  table    h, en, rows (list of [a, b, c]), [heads]
  pair     h, en, a, aEn, b, bEn, [b2 note]
  build    parts, w, en
  sentence s, en
"""

# ---------------------------------------------------------------- Sorani ----


def L(g, lat, en, ex, ex_en, note=None, note_en=None):
    c = {"k": "letter", "g": g, "lat": lat, "en": en, "ex": ex, "exEn": ex_en}
    if note:
        c["note"], c["noteEn"] = note, note_en
    return c


def N(h, b, en):
    return {"k": "note", "h": h, "b": b, "en": en}


def T(h, en, rows, heads=None):
    c = {"k": "table", "h": h, "en": en, "rows": rows}
    if heads:
        c["heads"] = heads
    return c


def P(h, en, a, a_en, b, b_en):
    return {"k": "pair", "h": h, "en": en, "a": a, "aEn": a_en, "b": b, "bEn": b_en}


def B(parts, w, en):
    return {"k": "build", "parts": parts, "w": w, "en": en}


def S(s, en):
    return {"k": "sentence", "s": s, "en": en}


SORANI = [
    {
        "id": "vowels", "icon": "record_voice_over",
        "title": "بزوێنەکان", "titleEn": "Vowels",
        "new": "ئاەێۆوی",
        "extra": [["ئێوە", "you (plural)"]],
        "cards": [
            N("بزوێنەکان", "بزوێنەکان دەنگی وشەکان دەکەنەوە. لە کوردیدا زۆربەیان دەنووسرێن.",
              "Vowels open up the sound of a word. Sorani writes almost all of them, unlike Arabic and Persian."),
            L("ا", "a", "a long 'a', as in 'father'", "ئاو", "water"),
            L("ە", "e", "a short 'e', as in 'bet'", "دەست", "hand"),
            L("ێ", "ê", "like 'ay' in 'day'", "شێر", "lion"),
            L("ۆ", "o", "like 'o' in 'go'", "ڕۆژ", "day; sun"),
            L("و", "u / w", "'u' as in 'put', or 'w' as in 'wet'", "گوڵ", "flower",
              "دوو «و» پێکەوە دەبنە «û»ی درێژ: خانوو", "Two و together make a long 'oo' (û), as in خانوو 'house'."),
            L("ی", "î / y", "'ee' as in 'see', or 'y' as in 'yes'", "ماسی", "fish"),
            L("ئ", "-", "a silent seat: a word that starts with a vowel begins with ئ", "ئێمە", "we",
              "ھیچ وشەیەک بە بزوێن دەست پێ ناکات؛ ئ دەکەوێتە پێشی: ئاو، ئێمە", "No word starts with a bare vowel: ئ always comes first."),
            N("دەنگی شاراوە", "تەنیا یەک بزوێن نانووسرێت: «i»ی کورت. بۆ نموونە: ژن (jin)، دڵ (dil).",
              "Only one vowel is not written: the short 'i'. ژن is read 'jin' (woman), دڵ is read 'dil' (heart)."),
        ],
    },
    {
        "id": "b_p_t_n_m", "icon": "abc",
        "title": "پیتەکان: ب پ ت ن م", "titleEn": "Letters: b p t n m",
        "new": "بپتنم",
        "extra": [["وتن", "to say"], ["بەن", "string"]],
        "cards": [
            L("ب", "b", "like 'b' in 'book'", "باران", "rain"),
            L("پ", "p", "like 'p' in 'pen'", "پەنجەرە", "window"),
            L("ت", "t", "like 't' in 'tea'", "کتێب", "book"),
            L("ن", "n", "like 'n' in 'no'", "نان", "bread"),
            L("م", "m", "like 'm' in 'moon'", "مانگ", "moon; month"),
        ],
    },
    {
        "id": "d_r_rr_z_zh", "icon": "abc",
        "title": "پیتەکان: د ر ڕ ز ژ", "titleEn": "Letters: d r rr z zh",
        "new": "درڕزژ",
        "extra": [["یاد", "memory"], ["دەم", "mouth"]],
        "cards": [
            L("د", "d", "like 'd' in 'door'", "دار", "tree"),
            L("ر", "r", "a light 'r': one quick tap of the tongue", "شار", "city"),
            L("ڕ", "rr", "a strong, rolled 'r'", "ڕێگا", "road",
              "ھەر وشەیەک بە دەنگی ڕ دەست پێ بکات، بە «ڕ» دەنووسرێت.", "A word that starts with an r sound is always written with ڕ."),
            L("ز", "z", "like 'z' in 'zoo'", "زمان", "language; tongue"),
            L("ژ", "j", "like 's' in 'pleasure'", "ژوور", "room"),
        ],
    },
    {
        "id": "s_sh_k_g_q", "icon": "abc",
        "title": "پیتەکان: س ش ک گ ق", "titleEn": "Letters: s sh k g q",
        "new": "سشکگق",
        "extra": [["شوێن", "place"], ["شادی", "joy"]],
        "cards": [
            L("س", "s", "like 's' in 'sun'", "سێو", "apple"),
            L("ش", "ş", "like 'sh' in 'ship'", "شاخ", "mountain"),
            L("ک", "k", "like 'k' in 'kite'", "کوڕ", "boy; son"),
            L("گ", "g", "like 'g' in 'go'", "گورگ", "wolf"),
            L("ق", "q", "a deep 'k' from the back of the throat", "قەڵەم", "pen"),
        ],
    },
    {
        "id": "f_v_l_ll_h", "icon": "abc",
        "title": "پیتەکان: ف ڤ ل ڵ ھ", "titleEn": "Letters: f v l ll h",
        "new": "فڤلڵھ",
        "extra": [["کیسەڵ", "tortoise"], ["ھێلکە", "egg"]],
        "cards": [
            L("ف", "f", "like 'f' in 'fish'", "فڕۆکە", "airplane"),
            L("ڤ", "v", "like 'v' in 'van'; rare in Sorani", "ڤیدیۆ", "video"),
            L("ل", "l", "a light 'l', as in 'leaf'", "لانە", "nest"),
            L("ڵ", "ll", "a heavy, dark 'l', as in 'ball'", "باڵ", "wing",
              "ڵ ھەرگیز لە سەرەتای وشەدا نایەت.", "ڵ never starts a word."),
            L("ھ", "h", "like 'h' in 'hat'", "ھەور", "cloud",
              "لە نووسینی ئاسایی و کیبۆرددا زۆرجار وەک «ه» دەنووسرێت.", "In everyday typing it is often written as ه."),
        ],
    },
    {
        "id": "j_ch_x_gh_ayn_hh", "icon": "abc",
        "title": "پیتەکان: ج چ خ غ ع ح", "titleEn": "Letters: j ch x gh ' ḧ",
        "new": "جچخغعح",
        "extra": [["چوار", "four"], ["ورچ", "bear"]],
        "cards": [
            L("ج", "c", "like 'j' in 'jam'", "جوان", "beautiful"),
            L("چ", "ç", "like 'ch' in 'chair'", "چاو", "eye"),
            L("خ", "x", "like 'ch' in Scottish 'loch'", "خانوو", "house"),
            L("غ", "ẍ", "a soft gargled 'g', like a French 'r'", "باغ", "garden"),
            L("ع", "'", "a tight sound from deep in the throat", "شیعر", "poem"),
            L("ح", "ḧ", "a breathy 'h' from the throat", "حەوت", "seven"),
            N("ھەموو پیتەکان", "ئێستا ھەموو ٣٣ پیتی ئەلفوبێی کوردیت ناسی. دەستخۆش!",
              "You now know all 33 letters of the Sorani alphabet. Well done!"),
        ],
    },
    {
        "id": "kurdish_letters", "icon": "translate",
        "title": "کوردی، فارسی و عەرەبی", "titleEn": "Kurdish vs Persian and Arabic letters",
        "cards": [
            N("ئەلفوبێی کوردی", "ئەلفوبێی سۆرانی لە ئەلفوبێی عەرەبی وەرگیراوە، بەڵام کوردی بزوێنەکان دەنووسێت و پیتی تایبەتی خۆی ھەیە.",
              "The Sorani alphabet comes from the Arabic script, but Kurdish writes its vowels and has letters of its own."),
            T("تەنیا لە کوردیدا", "Letters only Kurdish has (not in standard Arabic or Persian)",
              [["ڕ", "rr", "ڕۆژ"], ["ڵ", "ll", "گوڵ"], ["ۆ", "o", "ڕۆژ"], ["ێ", "ê", "شێر"], ["ە", "e", "دەست"], ["ڤ", "v", "ڤیدیۆ"]]),
            T("وەک فارسی", "Shared with Persian, not used in Arabic",
              [["پ", "p", "پەنجەرە"], ["چ", "ç", "چاو"], ["ژ", "j", "ژوور"], ["گ", "g", "گورگ"]]),
            T("پیتە عەرەبییەکان لە کوردیدا", "Arabic letters Kurdish does not use, and what it writes instead",
              [["ث ص", "←", "س"], ["ذ ض ظ", "←", "ز"], ["ط", "←", "ت"], ["ة", "←", "ە"], ["ك ي", "←", "ک ی"]]),
            N("نموونە", "وشەی عەرەبی «صابون» لە کوردیدا دەبێتە «سابوون»: ص دەبێتە س و بزوێنی درێژیش دەنووسرێت.",
              "Arabic «صابون» (soap) is written «سابوون» in Kurdish: ص becomes س and the long vowel is written out."),
        ],
        "practice": [["ڕۆژ", "day"], ["گوڵ", "flower"], ["شێر", "lion"], ["پەنجەرە", "window"], ["سابوون", "soap"]],
    },
    {
        "id": "two_r_two_l", "icon": "hearing",
        "title": "دوو ڕ و دوو ل", "titleEn": "Two R sounds and two L sounds",
        "cards": [
            N("ر و ڕ", "کوردی دوو دەنگی «ر»ی ھەیە: «ر»ی سووک و «ڕ»ی قورس. گۆڕینیان واتای وشە دەگۆڕێت.",
              "Kurdish has two R sounds: a light ر and a strong rolled ڕ. Swapping them changes the word."),
            P("ر یان ڕ؟", "Light r or rolled rr?", "کەر", "donkey", "کەڕ", "deaf"),
            N("ڕ لە سەرەتادا", "لە سەرەتای وشەدا ھەمیشە «ڕ» دێت: ڕۆژ، ڕێگا، ڕەنگ.",
              "At the start of a word it is always ڕ: ڕۆژ (day), ڕێگا (road), ڕەنگ (colour)."),
            N("ل و ڵ", "«ل» سووکە وەک لە «لانە»، «ڵ» قورسە وەک لە «گوڵ» و «باڵ».",
              "ل is light, as in لانە (nest). ڵ is heavy and dark, as in گوڵ (flower) and باڵ (wing)."),
            T("ڵ لە وشەدا", "Words with the heavy ڵ",
              [["گوڵ", "gull", "flower"], ["ماڵ", "mall", "home"], ["باڵ", "ball", "wing"], ["قەڵەم", "qellem", "pen"]]),
        ],
        "practice": [["کەر", "donkey"], ["کەڕ", "deaf"], ["ڕەنگ", "colour"], ["ماڵ", "home"], ["لانە", "nest"]],
    },
    {
        "id": "joining", "icon": "link",
        "title": "لکاندنی پیتەکان", "titleEn": "Joining letters",
        "cards": [
            N("پیتەکان دەلکێن", "لە نووسینی کوردیدا زۆربەی پیتەکان بە پیتی دواتر دەلکێن، بۆیە شێوەیان دەگۆڕێت.",
              "In written Kurdish most letters join the next letter, so their shape changes."),
            T("چوار شێوە", "One letter, four shapes: alone, start, middle, end",
              [["ب", "بـ", "ـبـ", "ـب"], ["ک", "کـ", "ـکـ", "ـک"], ["ێ", "ێـ", "ـێـ", "ـێ"]],
              ["تەنیا", "سەرەتا", "ناوەڕاست", "کۆتایی"]),
            N("نۆ پیتی نەلکاو", "ئەم پیتانە بە پیتی دواتر نالکێن: ا د ر ڕ ز ژ و ۆ ە",
              "These nine letters never join the letter after them: ا د ر ڕ ز ژ و ۆ ە"),
            B(["ک", "ت", "ێ", "ب"], "کتێب", "book"),
            B(["د", "ا", "ر"], "دار", "tree (no letter joins)"),
            B(["ن", "ا", "ن"], "نان", "bread"),
            B(["ق", "ە", "ڵ", "ە", "م"], "قەڵەم", "pen"),
        ],
        "practice": [["کتێب", "book"], ["دار", "tree"], ["نان", "bread"], ["قەڵەم", "pen"], ["مانگ", "moon"]],
    },
    {
        "id": "two_alphabets", "icon": "sync_alt",
        "title": "دوو ئەلفوبێ، یەک زمان", "titleEn": "Two alphabets, one language",
        "cards": [
            N("لاتینی و عەرەبی", "کوردی بە دوو ئەلفوبێ دەنووسرێت: سۆرانی زیاتر بە ئەلفوبێی عەرەبی، کرمانجی بە ئەلفوبێی لاتینی.",
              "Kurdish is written in two alphabets: Sorani mostly in the Arabic-based script, Kurmanji in the Latin one."),
            T("ھەمان وشە", "The same word in both alphabets",
              [["ئاو", "av", "water"], ["دەست", "dest", "hand"], ["چاو", "çav", "eye"], ["باران", "baran", "rain"],
               ["زمان", "ziman", "language"], ["ماڵ", "mal", "home"]]),
            T("بزوێنەکان", "Vowels side by side",
              [["ا", "a", "ە e"], ["ێ", "ê", "ی î"], ["ۆ", "o", "و u"], ["وو", "û", "- i"]]),
        ],
        "practice": [["ئاو", "water"], ["دەست", "hand"], ["چاو", "eye"], ["باران", "rain"], ["زمان", "language"]],
    },
    {
        "id": "sentences", "icon": "forum",
        "title": "ڕستەی سادە", "titleEn": "Simple sentences",
        "cards": [
            N("لە وشەوە بۆ ڕستە", "وشەکان لە نووسیندا بە بۆشایی لێک جیا دەکرێنەوە. کردار زۆرجار لە کۆتایی ڕستەدا دێت.",
              "Words are separated by spaces. The verb usually comes at the end of the sentence."),
            S("من کوردم.", "I am Kurdish."),
            S("ئەمە کتێبە.", "This is a book."),
            S("ئاوەکە ساردە.", "The water is cold."),
            S("ناوت چییە؟", "What is your name?"),
            S("چۆنی؟", "How are you?"),
            S("بەیانیت باش.", "Good morning."),
            S("زۆر سوپاس.", "Thank you very much."),
        ],
        "practice": [["من", "I", "من کوردم."], ["کوردم", "I am Kurdish", "من کوردم."], ["ئەمە", "this", "ئەمە کتێبە."],
                     ["کتێبە", "is a book", "ئەمە کتێبە."], ["ناوت", "your name", "ناوت چییە؟"], ["سوپاس", "thanks", "زۆر سوپاس."]],
    },
    {
        "id": "review", "icon": "emoji_events",
        "title": "تاقیکردنەوە", "titleEn": "Review",
        "review": True,
        "cards": [
            N("بیرت ماوە؟", "ئەم جارە وشەکە نابینیت. واتاکەی بخوێنەوە و بە پیتەکانی سەر بازنەکە بینووسە.",
              "This time the word is hidden. Read its meaning and spell it on the letter wheel."),
        ],
        "practice": [["شێر", "lion"], ["سێو", "apple"], ["گورگ", "wolf"], ["چاو", "eye"], ["ھەور", "cloud"], ["خانوو", "house"],
                     ["باغ", "garden"], ["ژوور", "room"]],
    },
]

# -------------------------------------------------------------- Kurmanji ----

KURMANJI = [
    {
        "id": "vowels", "icon": "record_voice_over",
        "title": "Dengdêr", "titleEn": "Vowels",
        "new": "AEÊIÎOUÛ",
        "extra": [["ÎRO", "today"]],
        "cards": [
            N("Dengdêr", "Di Kurmancî de heşt dengdêr hene: a, e, ê, i, î, o, u, û. Ê, î û û dengên dirêj in.",
              "Kurmanji has eight vowels. Ê, î and û are long sounds."),
            L("A", "ا", "a long 'a', as in 'father'", "av", "water"),
            L("E", "ە", "a short 'e', as in 'bet'", "dest", "hand"),
            L("Ê", "ێ", "like 'ay' in 'day'", "şêr", "lion"),
            L("I", "-", "a very short 'i', as in 'bit'", "dil", "heart",
              "Di tîpên Erebî yên Soranî de ev deng nayê nivîsîn.", "Sorani's Arabic-based script does not write this sound."),
            L("Î", "ی", "'ee' as in 'see'", "şîr", "milk"),
            L("O", "ۆ", "like 'o' in 'go'", "roj", "day; sun"),
            L("U", "و", "like 'u' in 'put'", "gul", "flower; rose"),
            L("Û", "وو", "a long 'oo', as in 'moon'", "dûr", "far"),
        ],
    },
    {
        "id": "b_c_d_f_g", "icon": "abc",
        "title": "Tîp: B C Ç D F G", "titleEn": "Letters: b c ç d f g",
        "new": "BCÇDFG",
        "extra": [["BAV", "father"], ["GA", "ox"]],
        "cards": [
            L("B", "ب", "like 'b' in 'book'", "baran", "rain"),
            L("C", "ج", "like 'j' in 'jam' (not like English 'c')", "cil", "clothes"),
            L("Ç", "چ", "like 'ch' in 'chair'", "çav", "eye"),
            L("D", "د", "like 'd' in 'door'", "dar", "tree"),
            L("F", "ف", "like 'f' in 'fish'", "fêkî", "fruit"),
            L("G", "گ", "like 'g' in 'go' (always hard)", "gur", "wolf"),
        ],
    },
    {
        "id": "h_j_k_l_m_n", "icon": "abc",
        "title": "Tîp: H J K L M N", "titleEn": "Letters: h j k l m n",
        "new": "HJKLMN",
        "extra": [["DEH", "ten"], ["MEH", "month"]],
        "cards": [
            L("H", "ھ", "like 'h' in 'hat'", "hesp", "horse"),
            L("J", "ژ", "like 's' in 'pleasure' (not like English 'j')", "jin", "woman"),
            L("K", "ک", "like 'k' in 'kite'", "kur", "boy; son"),
            L("L", "ل", "like 'l' in 'leaf'", "lêv", "lip"),
            L("M", "م", "like 'm' in 'moon'", "mal", "house; home"),
            L("N", "ن", "like 'n' in 'no'", "nan", "bread"),
        ],
    },
    {
        "id": "p_q_r_s_t", "icon": "abc",
        "title": "Tîp: P Q R S Ş T", "titleEn": "Letters: p q r s ş t",
        "new": "PQRSŞT",
        "extra": [["PÊ", "foot"], ["TAS", "bowl"]],
        "cards": [
            L("P", "پ", "like 'p' in 'pen'", "pirtûk", "book"),
            L("Q", "ق", "a deep 'k' from the back of the throat", "qelem", "pen"),
            L("R", "ر / ڕ", "a tapped or rolled 'r'", "rê", "road; way"),
            L("S", "س", "like 's' in 'sun'", "sêv", "apple"),
            L("Ş", "ش", "like 'sh' in 'ship'", "şev", "night"),
            L("T", "ت", "like 't' in 'tea'", "tav", "sunshine"),
        ],
    },
    {
        "id": "v_w_x_y_z", "icon": "abc",
        "title": "Tîp: V W X Y Z", "titleEn": "Letters: v w x y z",
        "new": "VWXYZ",
        "extra": [["ZER", "yellow"], ["REZ", "vineyard"]],
        "cards": [
            L("V", "ڤ", "like 'v' in 'van'", "kevir", "stone"),
            L("W", "و", "like 'w' in 'wet'", "welat", "country; homeland"),
            L("X", "خ", "like 'ch' in Scottish 'loch'", "xanî", "house"),
            L("Y", "ی", "like 'y' in 'yes'", "yek", "one"),
            L("Z", "ز", "like 'z' in 'zoo'", "ziman", "language; tongue"),
            N("Hemû tîp", "Te her 31 tîpên alfabeya Kurmancî nas kirin. Destxweş!",
              "You now know all 31 letters of the Kurmanji alphabet. Well done!"),
        ],
    },
    {
        "id": "kurdish_letters", "icon": "translate",
        "title": "Tîpên taybet", "titleEn": "Letters that are special to Kurmanji",
        "cards": [
            N("Alfabeya Hawarê", "Kurmancî bi alfabeya latînî tê nivîsîn. Celadet Bedirxan ev alfabe di kovara Hawarê de (1932) belav kir.",
              "Kurmanji uses a Latin alphabet, published by Celadet Bedirxan in the magazine Hawar (1932)."),
            T("Ne wek Îngilîzî", "Letters that sound different from English",
              [["C", "j", "cil"], ["J", "zh", "jin"], ["Ç", "ch", "çav"], ["Ş", "sh", "şev"], ["X", "kh", "xanî"], ["Q", "deep k", "qelem"]]),
            T("Dengên dirêj", "Long vowels with a hat",
              [["Ê", "ay", "şêr"], ["Î", "ee", "şîr"], ["Û", "oo", "dûr"]]),
            N("Kurmancî û Tirkî", "Di Kurmancî de ê, î, û, q, w û x hene; ı, ö, ü û ğ ya Tirkî tune ne. «i» ya Kurmancî kurt e, «î» dirêj e.",
              "Kurmanji has ê, î, û, q, w and x, and none of Turkish ı, ö, ü, ğ. Kurmanji 'i' is short; 'î' is long."),
        ],
        "practice": [["CIL", "clothes"], ["JIN", "woman"], ["ÇAV", "eye"], ["ŞEV", "night"], ["XANÎ", "house"], ["QELEM", "pen"]],
    },
    {
        "id": "two_r", "icon": "hearing",
        "title": "R û RR", "titleEn": "The two R sounds",
        "cards": [
            N("Du deng", "Di Kurmancî de du dengên R hene: r ya sivik û rr ya giran (lerzok). Pir caran herdu jî bi yek «r» tên nivîsîn.",
              "Kurmanji has two R sounds: a light tapped r and a strong rolled rr. They are often both written with a single r."),
            P("R an RR?", "Light r or rolled rr?", "ker", "donkey", "kerr", "deaf"),
            N("Destpêka peyvê", "R di destpêka peyvê de bi gelemperî giran tê gotin: roj, rê, reng.",
              "At the start of a word, r is usually rolled: roj (day), rê (road), reng (colour)."),
            T("Bi Soranî", "In Sorani, the two R's are two letters",
              [["ker", "کەر", "donkey"], ["kerr", "کەڕ", "deaf"], ["roj", "ڕۆژ", "day"]]),
        ],
        "practice": [["KER", "donkey"], ["ROJ", "day"], ["RÊ", "road"], ["RENG", "colour"], ["BAR", "load"]],
    },
    {
        "id": "words", "icon": "link",
        "title": "Kîte û peyv", "titleEn": "Syllables and words",
        "cards": [
            N("Kîte", "Peyv ji kîteyan çêdibin. Her kîte dengdêrek tê de heye: ba-ran, pir-tûk, zi-man.",
              "Words are made of syllables, and every syllable has a vowel: ba-ran, pir-tûk, zi-man."),
            B(["B", "A", "R", "A", "N"], "BARAN", "rain"),
            B(["P", "I", "R", "T", "Û", "K"], "PIRTÛK", "book"),
            B(["Z", "I", "M", "A", "N"], "ZIMAN", "language"),
            N("Tîpa mezin", "Navên taybet û destpêka hevokê bi tîpa mezin dest pê dikin: Kurdistan, Hewlêr, Dîcle.",
              "Names and the first word of a sentence start with a capital letter: Kurdistan, Hewlêr, Dîcle."),
        ],
        "practice": [["BARAN", "rain"], ["PIRTÛK", "book"], ["ZIMAN", "language"], ["MAL", "home"], ["ÇAV", "eye"]],
    },
    {
        "id": "two_alphabets", "icon": "sync_alt",
        "title": "Du alfabe, yek ziman", "titleEn": "Two alphabets, one language",
        "cards": [
            N("Latînî û Erebî", "Kurdî bi du alfabeyan tê nivîsîn: Kurmancî bi latînî, Soranî bi piranî bi tîpên Erebî.",
              "Kurdish is written in two alphabets: Kurmanji in Latin letters, Sorani mostly in the Arabic-based script."),
            T("Heman peyv", "The same word in both alphabets",
              [["av", "ئاو", "water"], ["dest", "دەست", "hand"], ["çav", "چاو", "eye"], ["baran", "باران", "rain"],
               ["ziman", "زمان", "language"], ["mal", "ماڵ", "home"]]),
            T("Dengdêr", "Vowels side by side",
              [["a", "ا", "e ە"], ["ê", "ێ", "î ی"], ["o", "ۆ", "u و"], ["û", "وو", "i -"]]),
        ],
        "practice": [["AV", "water"], ["DEST", "hand"], ["ÇAV", "eye"], ["BARAN", "rain"], ["ZIMAN", "language"]],
    },
    {
        "id": "sentences", "icon": "forum",
        "title": "Hevokên sade", "titleEn": "Simple sentences",
        "cards": [
            N("Ji peyvê ber bi hevokê", "Lêker bi piranî li dawiya hevokê tê.",
              "The verb usually comes at the end of the sentence."),
            S("Ez Kurd im.", "I am Kurdish."),
            S("Ev pirtûk e.", "This is a book."),
            S("Av sar e.", "The water is cold."),
            S("Navê te çi ye?", "What is your name?"),
            S("Tu çawa yî?", "How are you?"),
            S("Rojbaş.", "Good morning; hello."),
            S("Gelek spas.", "Thank you very much."),
        ],
        "practice": [["EZ", "I", "Ez Kurd im."], ["KURD", "Kurd", "Ez Kurd im."], ["EV", "this", "Ev pirtûk e."],
                     ["NAVÊ", "the name of", "Navê te çi ye?"], ["ÇAWA", "how", "Tu çawa yî?"], ["SPAS", "thanks", "Gelek spas."]],
    },
    {
        "id": "review", "icon": "emoji_events",
        "title": "Ceribandin", "titleEn": "Review",
        "review": True,
        "cards": [
            N("Te bi bîr tê?", "Vê carê peyv veşartî ye. Wateya wê bixwîne û li ser çerxa tîpan binivîse.",
              "This time the word is hidden. Read its meaning and spell it on the letter wheel."),
        ],
        "practice": [["ŞÊR", "lion"], ["SÊV", "apple"], ["GUR", "wolf"], ["HESP", "horse"], ["ŞEV", "night"], ["XANÎ", "house"],
                     ["WELAT", "country"], ["KEVIR", "stone"]],
    },
]
