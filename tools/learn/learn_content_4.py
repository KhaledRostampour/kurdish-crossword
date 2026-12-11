"""Learn Kurdish, part 4: everyday life (clothes, school, the city, time, the calendar,
health, shopping, the way, the kitchen, sport, celebrations), a market dialogue, a fable
and a review. Same card kinds and practice format as learn_content_2.py; every practice
word is one word so it can be spelled on the letter wheel.
"""
from learn_content import N, S, T  # noqa: F401

UNITS_4 = {
    "life": ("ژیانی ڕۆژانە", "Jiyana rojane", "Everyday life"),
    "talk": ("گفتوگۆ و چیرۆک", "Axaftin û çîrok", "Talking and stories"),
}

# ---------------------------------------------------------------- Sorani ----

SORANI_4 = [
    {
        "id": "s_clothes", "icon": "checkroom", "unit": "life",
        "title": "جلوبەرگ", "titleEn": "Clothes",
        "cards": [
            T("جلوبەرگ", "Clothes", [["کراس", "shirt"], ["پانتۆڵ", "trousers"], ["چاکەت", "jacket"], ["کڵاو", "hat"], ["پێڵاو", "shoes"], ["گۆرەوی", "socks"]]),
            N("جلی کوردی", "پیاوان لە جەژن و بۆنەکاندا ڕانک و چۆخە لەبەر دەکەن، ئافرەتانیش کراس و کەوای ڕەنگاوڕەنگ.",
              "At holidays and celebrations men wear the ranik u chokhe suit, and women wear colourful dresses and long coats."),
            S("ئەم کراسە جوانە.", "This shirt is beautiful."),
            S("پێڵاوەکانت لە پێ بکە.", "Put your shoes on."),
        ],
        "practice": [["کراس", "shirt", "ئەم ___ە جوانە."], ["پانتۆڵ", "trousers"], ["چاکەت", "jacket"], ["کڵاو", "hat"], ["پێڵاو", "shoes"], ["گۆرەوی", "socks"], ["ڕانک", "ranik (Kurdish trousers)"]],
    },
    {
        "id": "s_school", "icon": "menu_book", "unit": "life",
        "title": "قوتابخانە", "titleEn": "School",
        "cards": [
            T("لە قوتابخانە", "At school", [["قوتابخانە", "school"], ["مامۆستا", "teacher"], ["قوتابی", "pupil"], ["پۆل", "class"], ["وانە", "lesson"]]),
            T("ناو جانتاکەم", "In my bag", [["کتێب", "book"], ["دەفتەر", "notebook"], ["پێنووس", "pen"], ["ڕەنگ", "colour pencil"], ["خەتکێش", "ruler"]]),
            S("مامۆستا وانەکە دەڵێتەوە.", "The teacher is teaching the lesson."),
            S("کتێبەکەت بکەرەوە.", "Open your book."),
        ],
        "practice": [["مامۆستا", "teacher"], ["قوتابی", "pupil"], ["کتێب", "book", "___ەکەت بکەرەوە."], ["پێنووس", "pen"], ["دەفتەر", "notebook"], ["وانە", "lesson"], ["پۆل", "class"]],
    },
    {
        "id": "s_city", "icon": "directions_bus", "unit": "life",
        "title": "شار و هاتوچۆ", "titleEn": "Town and transport",
        "cards": [
            T("لە شار", "In town", [["شەقام", "street"], ["بازاڕ", "market"], ["نەخۆشخانە", "hospital"], ["پارک", "park"], ["پرد", "bridge"], ["مزگەوت", "mosque"]]),
            T("هاتوچۆ", "Getting around", [["ئۆتۆمبێل", "car"], ["پاس", "bus"], ["تەکسی", "taxi"], ["پاسکیل", "bicycle"], ["شەمەندەفەر", "train"], ["فڕۆکە", "plane"]]),
            S("بە پاس دەچمە سەر کار.", "I go to work by bus."),
            S("نەخۆشخانە لە کوێیە؟", "Where is the hospital?"),
        ],
        "practice": [["شەقام", "street"], ["بازاڕ", "market"], ["پرد", "bridge"], ["پاس", "bus", "بە ___ دەچمە سەر کار."], ["تەکسی", "taxi"], ["پاسکیل", "bicycle"], ["فڕۆکە", "plane"]],
    },
    {
        "id": "s_time", "icon": "schedule", "unit": "life",
        "title": "کات", "titleEn": "Telling the time",
        "cards": [
            T("کات", "Time", [["کاتژمێر", "hour, clock"], ["خولەک", "minute"], ["چرکە", "second"], ["نیو", "half"], ["چارەک", "quarter"]]),
            T("بەشەکانی ڕۆژ", "Parts of the day", [["بەیانی", "morning"], ["نیوەڕۆ", "noon"], ["ئێوارە", "evening"], ["شەو", "night"], ["دوێنێ", "yesterday"], ["ئەمڕۆ", "today"], ["سبەینێ", "tomorrow"]]),
            S("کاتژمێر چەندە؟", "What time is it?"),
            S("کاتژمێر سێ و نیوە.", "It's half past three."),
        ],
        "practice": [["خولەک", "minute"], ["چرکە", "second"], ["بەیانی", "morning"], ["ئێوارە", "evening"], ["شەو", "night"], ["دوێنێ", "yesterday"], ["سبەینێ", "tomorrow"]],
    },
    {
        "id": "s_months", "icon": "calendar_month", "unit": "life",
        "title": "وەرز و مانگ", "titleEn": "Seasons and months",
        "cards": [
            T("وەرزەکان", "Seasons", [["بەهار", "spring"], ["هاوین", "summer"], ["پاییز", "autumn"], ["زستان", "winter"]]),
            T("مانگە کوردییەکان", "Kurdish months", [["خاکەلێوە", "Mar–Apr"], ["گوڵان", "Apr–May"], ["جۆزەردان", "May–Jun"], ["پووشپەڕ", "Jun–Jul"], ["گەلاوێژ", "Jul–Aug"], ["خەرمانان", "Aug–Sep"],
                                                ["ڕەزبەر", "Sep–Oct"], ["گەڵاڕێزان", "Oct–Nov"], ["سەرماوەز", "Nov–Dec"], ["بەفرانبار", "Dec–Jan"], ["ڕێبەندان", "Jan–Feb"], ["ڕەشەمە", "Feb–Mar"]]),
            N("سەری ساڵ", "ساڵی کوردی بە یەکی خاکەلێوە دەست پێ دەکات، کە ڕۆژی نەورۆزە.", "The Kurdish year begins on the first of Xakelêwe, which is Newroz day."),
            N("ناوی جوان", "زۆر لە ناوی مانگەکان باسی سروشت دەکەن: گەڵاڕێزان = کاتی وەرینی گەڵا، بەفرانبار = کاتی بەفر.",
              "Many month names describe nature: Gełarêzan = when the leaves fall, Befranbar = the time of snow."),
        ],
        "practice": [["بەهار", "spring"], ["هاوین", "summer"], ["پاییز", "autumn"], ["زستان", "winter"], ["گوڵان", "Gulan (Apr–May)"], ["گەلاوێژ", "Gelawêj (Jul–Aug)"], ["ڕەشەمە", "Reşeme (Feb–Mar)"]],
    },
    {
        "id": "s_health", "icon": "medical_services", "unit": "life",
        "title": "تەندروستی", "titleEn": "Health",
        "cards": [
            T("لای دکتۆر", "At the doctor's", [["دکتۆر", "doctor"], ["نەخۆش", "ill, patient"], ["دەرمان", "medicine"], ["تا", "fever"], ["کۆکە", "cough"], ["برین", "wound"], ["سەرئێشە", "headache"]]),
            S("نەخۆشم، دەچمە لای دکتۆر.", "I'm ill; I'm going to the doctor."),
            S("ئەم دەرمانە ڕۆژی سێ جار بخۆ.", "Take this medicine three times a day."),
            S("خێرا چاک بیتەوە!", "Get well soon!"),
        ],
        "practice": [["دکتۆر", "doctor"], ["نەخۆش", "ill"], ["دەرمان", "medicine", "ئەم ___ە ڕۆژی سێ جار بخۆ."], ["کۆکە", "cough"], ["برین", "wound"], ["سەرئێشە", "headache"], ["تەندروست", "healthy"]],
    },
    {
        "id": "s_shopping", "icon": "shopping_bag", "unit": "life",
        "title": "کڕین", "titleEn": "Shopping",
        "cards": [
            T("لە دوکان", "In the shop", [["دوکان", "shop"], ["پارە", "money"], ["نرخ", "price"], ["هەرزان", "cheap"], ["گران", "expensive"], ["کیلۆ", "kilo"]]),
            S("ئەمە بە چەندە؟", "How much is this?"),
            S("زۆر گرانە، هەرزانتری بکە.", "It's too expensive, make it cheaper."),
            N("بازاڕی کۆن", "بازاڕە کۆنەکانی شارەکانی کوردستان پڕن لە دوکانی بەهارات، پارچە و شیرینی.", "The old bazaars of Kurdish towns are full of spice, cloth and sweet shops."),
        ],
        "practice": [["دوکان", "shop"], ["پارە", "money"], ["نرخ", "price"], ["هەرزان", "cheap"], ["گران", "expensive", "زۆر ___ە!"], ["کیلۆ", "kilo"]],
    },
    {
        "id": "s_way", "icon": "explore", "unit": "life",
        "title": "پرسینی ڕێگا", "titleEn": "Asking the way",
        "cards": [
            T("ئاراستە", "Directions", [["ڕاست", "right"], ["چەپ", "left"], ["ڕاستەوخۆ", "straight on"], ["نزیک", "near"], ["دوور", "far"], ["بەرامبەر", "opposite"]]),
            S("ببورە، بازاڕ لە کوێیە؟", "Excuse me, where is the market?"),
            S("ڕاستەوخۆ بڕۆ، پاشان بپێچەرەوە بۆ لای چەپ.", "Go straight on, then turn left."),
            S("زۆر دوور نییە.", "It isn't far."),
        ],
        "practice": [["ڕاست", "right"], ["چەپ", "left"], ["نزیک", "near"], ["دوور", "far", "زۆر ___ نییە."], ["ڕێگا", "way, road"], ["بەرامبەر", "opposite"]],
    },
    {
        "id": "s_kitchen", "icon": "kitchen", "unit": "life",
        "title": "چێشتخانە", "titleEn": "The kitchen",
        "cards": [
            T("کەلوپەلی چێشتخانە", "Kitchen things", [["مەنجەڵ", "pot"], ["کەوچک", "spoon"], ["چەقۆ", "knife"], ["قاپ", "plate"], ["پەرداخ", "glass"], ["کەتری", "kettle"]]),
            T("کار لە چێشتخانە", "Kitchen verbs", [["لێنان", "to cook"], ["بڕین", "to cut"], ["شوشتن", "to wash"], ["کوڵاندن", "to boil"]]),
            S("دایکم دۆڵمە لێدەنێت.", "My mother is cooking dolma."),
            S("قاپەکان دەشۆم.", "I'm washing the plates."),
        ],
        "practice": [["مەنجەڵ", "pot"], ["کەوچک", "spoon"], ["قاپ", "plate", "___ەکان دەشۆم."], ["پەرداخ", "glass"], ["کەتری", "kettle"], ["برنج", "rice"]],
    },
    {
        "id": "s_sport", "icon": "sports_soccer", "unit": "life",
        "title": "وەرزش", "titleEn": "Sport",
        "cards": [
            T("وەرزش", "Sport", [["تۆپ", "ball"], ["یاری", "game"], ["تیم", "team"], ["یاریگا", "stadium"], ["ڕاکردن", "running"], ["مەلە", "swimming"], ["پاڵەوان", "champion"]]),
            S("هەموو هەینییەک تۆپێن دەکەین.", "We play football every Friday."),
            S("تیمەکەمان بردییەوە!", "Our team won!"),
        ],
        "practice": [["تۆپ", "ball"], ["یاری", "game"], ["تیم", "team", "___ەکەمان بردییەوە!"], ["یاریگا", "stadium"], ["مەلە", "swimming"], ["پاڵەوان", "champion"]],
    },
    {
        "id": "s_celebrate", "icon": "celebration", "unit": "life",
        "title": "جەژن و نەورۆز", "titleEn": "Holidays and Newroz",
        "cards": [
            T("جەژن", "Celebrations", [["جەژن", "holiday"], ["نەورۆز", "Newroz"], ["ئاگر", "fire"], ["هەڵپەڕکێ", "folk dance"], ["دیاری", "gift"], ["سەیران", "picnic"]]),
            N("کاوەی ئاسنگەر", "بەپێی داستانی نەورۆز، کاوەی ئاسنگەر خەڵکی لە دژی زۆرداری زوحاک ڕاپەڕاند، ئاگری سەر شاخەکان نیشانەی سەرکەوتن بوو.",
              "In the Newroz legend, Kawa the blacksmith led the people against the tyrant Zahhak; fires on the mountains were the sign of victory."),
            S("نەورۆزتان پیرۆز بێت!", "Happy Newroz!"),
            S("جەژنتان پیرۆز بێت!", "Happy holiday!"),
        ],
        "practice": [["جەژن", "holiday"], ["ئاگر", "fire"], ["هەڵپەڕکێ", "folk dance"], ["دیاری", "gift"], ["سەیران", "picnic"], ["کاوە", "Kawa"]],
    },
    {
        "id": "s_market_talk", "icon": "forum", "unit": "talk",
        "title": "لە بازاڕ", "titleEn": "Dialogue: at the market",
        "cards": [
            S("— بەیانیت باش! سێوت هەیە؟", "— Good morning! Do you have apples?"),
            S("— بەڵێ، سێوی سووری تازەمان هەیە.", "— Yes, we have fresh red apples."),
            S("— کیلۆی بە چەندە؟", "— How much is a kilo?"),
            S("— کیلۆی بە دوو هەزار دینار.", "— Two thousand dinars a kilo."),
            S("— دوو کیلۆم بدەرێ. فەرموو، ئەمەش پارەکەت.", "— Give me two kilos. Here you are, this is your money."),
            S("— سوپاس، دەستت خۆش بێت!", "— Thank you, well done!"),
        ],
        "practice": [["سێو", "apple"], ["تازە", "fresh"], ["کیلۆ", "kilo"], ["پارە", "money"], ["سوپاس", "thank you"]],
    },
    {
        "id": "s_fable", "icon": "forum", "unit": "talk",
        "title": "ڕێوی و قەلەڕەش", "titleEn": "A fable: the fox and the crow",
        "cards": [
            S("قەلەڕەشێک پارچەیەک پەنیری بە دەنووکەوە بوو و لەسەر دارێک نیشتەوە.", "A crow had a piece of cheese in its beak and landed on a tree."),
            S("ڕێوییەک هات و وتی: چەند جوانی! دەبێت دەنگیشت زۆر خۆش بێت.", "A fox came and said: how beautiful you are! Your voice must be lovely too."),
            S("قەلەڕەشەکە دەمی کردەوە بۆ گۆرانی، پەنیرەکە کەوتە خوارەوە.", "The crow opened its beak to sing, and the cheese fell down."),
            S("ڕێوییەکە پەنیرەکەی برد و وتی: باوەڕ بە هەموو قسەیەکی شیرین مەکە.", "The fox took the cheese and said: don't believe every sweet word."),
            N("وشەکان", "دەنووک = beak، نیشتەوە = landed، کەوتە خوارەوە = fell down، باوەڕ = belief.", "dendûk = beak, nîştewe = landed, kewte xwarewe = fell down, bawerr = belief."),
        ],
        "practice": [["ڕێوی", "fox"], ["قەلەڕەش", "crow"], ["پەنیر", "cheese"], ["دەنووک", "beak"], ["گۆرانی", "song"], ["شیرین", "sweet", "باوەڕ بە هەموو قسەیەکی ___ مەکە."]],
    },
    {
        "id": "s_review_4", "icon": "emoji_events", "unit": "talk", "review": True,
        "title": "تاقیکردنەوەی ژیانی ڕۆژانە", "titleEn": "Everyday life review",
        "cards": [N("ئامادەیت؟", "وشەکان شاراوەن. واتاکەی بخوێنەوە و لەسەر بازنەی پیتەکان بینووسە.", "The words are hidden. Read the meaning and spell it on the letter wheel.")],
        "practice": [["کراس", "shirt"], ["مامۆستا", "teacher"], ["پرد", "bridge"], ["خولەک", "minute"], ["پاییز", "autumn"], ["دەرمان", "medicine"], ["هەرزان", "cheap"], ["چەپ", "left"], ["کەوچک", "spoon"], ["دیاری", "gift"]],
    },
]

# -------------------------------------------------------------- Kurmanji ----

KURMANJI_4 = [
    {
        "id": "k_clothes", "icon": "checkroom", "unit": "life",
        "title": "Cil û berg", "titleEn": "Clothes",
        "cards": [
            T("Cil û berg", "Clothes", [["kiras", "shirt"], ["pantol", "trousers"], ["çakêt", "jacket"], ["kum", "hat"], ["pêlav", "shoes"], ["gore", "socks"]]),
            N("Cilên kurdî", "Di cejn û şahiyan de mêr şal û şapik li xwe dikin, jin jî kiras û fîstanên rengîn.",
              "At holidays and weddings men wear the shal u shapik suit, and women wear colourful dresses."),
            S("Ev kiras xweşik e.", "This shirt is beautiful."),
            S("Pêlavên xwe li xwe bike.", "Put your shoes on."),
        ],
        "practice": [["KIRAS", "shirt", "Ev ___ xweşik e."], ["PANTOL", "trousers"], ["ÇAKÊT", "jacket"], ["KUM", "hat"], ["PÊLAV", "shoes"], ["GORE", "socks"], ["ŞAPIK", "shapik (Kurdish jacket)"]],
    },
    {
        "id": "k_school", "icon": "menu_book", "unit": "life",
        "title": "Dibistan", "titleEn": "School",
        "cards": [
            T("Li dibistanê", "At school", [["dibistan", "school"], ["mamoste", "teacher"], ["xwendekar", "pupil, student"], ["pol", "class"], ["ders", "lesson"]]),
            T("Di çenteyê min de", "In my bag", [["pirtûk", "book"], ["defter", "notebook"], ["pênûs", "pen"], ["qelemrenga", "colour pencil"], ["rastek", "ruler"]]),
            S("Mamoste dersê dide.", "The teacher is giving the lesson."),
            S("Pirtûka xwe veke.", "Open your book."),
        ],
        "practice": [["MAMOSTE", "teacher"], ["XWENDEKAR", "pupil"], ["PIRTÛK", "book", "___a xwe veke."], ["PÊNÛS", "pen"], ["DEFTER", "notebook"], ["DERS", "lesson"], ["DIBISTAN", "school"]],
    },
    {
        "id": "k_city", "icon": "directions_bus", "unit": "life",
        "title": "Bajar û hatûçû", "titleEn": "Town and transport",
        "cards": [
            T("Li bajêr", "In town", [["kolan", "street"], ["bazar", "market"], ["nexweşxane", "hospital"], ["park", "park"], ["pir", "bridge"], ["mizgeft", "mosque"]]),
            T("Hatûçû", "Getting around", [["erebe", "car"], ["otobûs", "bus"], ["taksî", "taxi"], ["duçerxe", "bicycle"], ["trên", "train"], ["balafir", "plane"]]),
            S("Ez bi otobûsê diçim kar.", "I go to work by bus."),
            S("Nexweşxane li ku ye?", "Where is the hospital?"),
        ],
        "practice": [["KOLAN", "street"], ["BAZAR", "market"], ["PIR", "bridge"], ["OTOBÛS", "bus"], ["TAKSÎ", "taxi"], ["DUÇERXE", "bicycle"], ["BALAFIR", "plane"]],
    },
    {
        "id": "k_time", "icon": "schedule", "unit": "life",
        "title": "Dem", "titleEn": "Telling the time",
        "cards": [
            T("Dem", "Time", [["saet", "hour, clock"], ["deqîqe", "minute"], ["çirke", "second"], ["nîv", "half"], ["çaryek", "quarter"]]),
            T("Beşên rojê", "Parts of the day", [["sibeh", "morning"], ["nîvro", "noon"], ["êvar", "evening"], ["şev", "night"], ["duh", "yesterday"], ["îro", "today"], ["sibe", "tomorrow"]]),
            S("Saet çend e?", "What time is it?"),
            S("Saet sê û nîv e.", "It's half past three."),
        ],
        "practice": [["DEQÎQE", "minute"], ["ÇIRKE", "second"], ["SIBEH", "morning"], ["ÊVAR", "evening"], ["ŞEV", "night"], ["DUH", "yesterday"], ["SIBE", "tomorrow"]],
    },
    {
        "id": "k_months", "icon": "calendar_month", "unit": "life",
        "title": "Demsal û meh", "titleEn": "Seasons and months",
        "cards": [
            T("Demsal", "Seasons", [["bihar", "spring"], ["havîn", "summer"], ["payîz", "autumn"], ["zivistan", "winter"]]),
            T("Mehên salê", "Months", [["Rêbendan", "January"], ["Reşemî", "February"], ["Adar", "March"], ["Avrêl", "April"], ["Gulan", "May"], ["Pûşper", "June"],
                                        ["Tîrmeh", "July"], ["Gelawêj", "August"], ["Rezber", "September"], ["Kewçêr", "October"], ["Sermawez", "November"], ["Berfanbar", "December"]]),
            N("Newroz", "Newroz di 21ê Adarê de ye, roja ku bihar dest pê dike.", "Newroz is on 21 March, the day spring begins."),
            N("Navên xweşik", "Gelek navên mehan behsa xwezayê dikin: Gulan = meha gulan, Berfanbar = dema berfê.", "Many month names describe nature: Gulan = month of roses, Berfanbar = the time of snow."),
        ],
        "practice": [["BIHAR", "spring"], ["HAVÎN", "summer"], ["PAYÎZ", "autumn"], ["ZIVISTAN", "winter"], ["ADAR", "March"], ["GULAN", "May"], ["TÎRMEH", "July"]],
    },
    {
        "id": "k_health", "icon": "medical_services", "unit": "life",
        "title": "Tendurist", "titleEn": "Health",
        "cards": [
            T("Li cem bijîşk", "At the doctor's", [["bijîşk", "doctor"], ["nexweş", "ill, patient"], ["derman", "medicine"], ["ta", "fever"], ["kuxik", "cough"], ["birîn", "wound"], ["serêş", "headache"]]),
            S("Ez nexweş im, ez diçim cem bijîşk.", "I'm ill; I'm going to the doctor."),
            S("Vî dermanî rojê sê caran bixwe.", "Take this medicine three times a day."),
            S("Derbas be!", "Get well soon!"),
        ],
        "practice": [["BIJÎŞK", "doctor"], ["NEXWEŞ", "ill"], ["DERMAN", "medicine"], ["KUXIK", "cough"], ["BIRÎN", "wound"], ["SERÊŞ", "headache"], ["SAXLEM", "healthy"]],
    },
    {
        "id": "k_shopping", "icon": "shopping_bag", "unit": "life",
        "title": "Kirîn", "titleEn": "Shopping",
        "cards": [
            T("Li dikanê", "In the shop", [["dikan", "shop"], ["pere", "money"], ["biha", "price"], ["erzan", "cheap"], ["giran", "expensive"], ["kîlo", "kilo"]]),
            S("Ev bi çiqasî ye?", "How much is this?"),
            S("Pir giran e, erzantir bike.", "It's too expensive, make it cheaper."),
            N("Bazara kevn", "Bazarên kevn ên bajarên Kurdistanê tijî dikanên biharat, qumaş û şîraniyan in.", "The old bazaars of Kurdish towns are full of spice, cloth and sweet shops."),
        ],
        "practice": [["DIKAN", "shop"], ["PERE", "money"], ["BIHA", "price"], ["ERZAN", "cheap"], ["GIRAN", "expensive", "Pir ___ e!"], ["KÎLO", "kilo"]],
    },
    {
        "id": "k_way", "icon": "explore", "unit": "life",
        "title": "Rê pirsîn", "titleEn": "Asking the way",
        "cards": [
            T("Alî", "Directions", [["rast", "right"], ["çep", "left"], ["rasterast", "straight on"], ["nêzîk", "near"], ["dûr", "far"], ["beramber", "opposite"]]),
            S("Bibore, bazar li ku ye?", "Excuse me, where is the market?"),
            S("Rasterast here, paşê li aliyê çepê bizivire.", "Go straight on, then turn left."),
            S("Ne pir dûr e.", "It isn't far."),
        ],
        "practice": [["RAST", "right"], ["ÇEP", "left"], ["NÊZÎK", "near"], ["DÛR", "far", "Ne pir ___ e."], ["RÊ", "way, road"], ["BERAMBER", "opposite"]],
    },
    {
        "id": "k_kitchen", "icon": "kitchen", "unit": "life",
        "title": "Metbex", "titleEn": "The kitchen",
        "cards": [
            T("Tiştên metbexê", "Kitchen things", [["beroş", "pot"], ["kevçî", "spoon"], ["firaq", "dish"], ["piyale", "glass"], ["çaydan", "teapot"]]),
            T("Kar li metbexê", "Kitchen verbs", [["çêkirin", "to make, cook"], ["birîn", "to cut"], ["şuştin", "to wash"], ["kelandin", "to boil"]]),
            S("Diya min dolme çêdike.", "My mother is making dolma."),
            S("Ez firaqan dişom.", "I'm washing the dishes."),
        ],
        "practice": [["BEROŞ", "pot"], ["KEVÇÎ", "spoon"], ["FIRAQ", "dish"], ["PIYALE", "glass"], ["ÇAYDAN", "teapot"], ["BIRINC", "rice"]],
    },
    {
        "id": "k_sport", "icon": "sports_soccer", "unit": "life",
        "title": "Werziş", "titleEn": "Sport",
        "cards": [
            T("Werziş", "Sport", [["gog", "ball"], ["lîstik", "game"], ["tîm", "team"], ["stadyum", "stadium"], ["bezîn", "running"], ["avjenî", "swimming"], ["şampiyon", "champion"]]),
            S("Em her înê gogê dilîzin.", "We play football every Friday."),
            S("Tîma me bi ser ket!", "Our team won!"),
        ],
        "practice": [["GOG", "ball"], ["LÎSTIK", "game"], ["TÎM", "team"], ["BEZÎN", "running"], ["AVJENÎ", "swimming"], ["ŞAMPIYON", "champion"]],
    },
    {
        "id": "k_celebrate", "icon": "celebration", "unit": "life",
        "title": "Cejn û Newroz", "titleEn": "Holidays and Newroz",
        "cards": [
            T("Cejn", "Celebrations", [["cejn", "holiday"], ["Newroz", "Newroz"], ["agir", "fire"], ["govend", "folk dance"], ["diyarî", "gift"], ["seyran", "picnic"]]),
            N("Kawayê Hesinkar", "Li gorî çîroka Newrozê, Kawayê Hesinkar gel li dijî zordariya Dehaq rakir; agirê li ser çiyayan nîşana serkeftinê bû.",
              "In the Newroz legend, Kawa the blacksmith led the people against the tyrant Dehaq; fires on the mountains were the sign of victory."),
            S("Newroza we pîroz be!", "Happy Newroz!"),
            S("Cejna we pîroz be!", "Happy holiday!"),
        ],
        "practice": [["CEJN", "holiday"], ["AGIR", "fire"], ["GOVEND", "folk dance"], ["DIYARÎ", "gift"], ["SEYRAN", "picnic"], ["KAWA", "Kawa"]],
    },
    {
        "id": "k_market_talk", "icon": "forum", "unit": "talk",
        "title": "Li bazarê", "titleEn": "Dialogue: at the market",
        "cards": [
            S("— Rojbaş! Sêvên te hene?", "— Good morning! Do you have apples?"),
            S("— Erê, sêvên me yên sor û teze hene.", "— Yes, we have fresh red apples."),
            S("— Kîloyek bi çiqasî ye?", "— How much is a kilo?"),
            S("— Kîloyek bi sî lîreyî ye.", "— Thirty lira a kilo."),
            S("— Du kîloyan bide min. Fermo, ev jî pereyê te.", "— Give me two kilos. Here you are, this is your money."),
            S("— Spas, destê te xweş be!", "— Thank you, well done!"),
        ],
        "practice": [["SÊV", "apple"], ["TEZE", "fresh"], ["KÎLO", "kilo"], ["PERE", "money"], ["SPAS", "thank you"]],
    },
    {
        "id": "k_fable", "icon": "forum", "unit": "talk",
        "title": "Rovî û qelareş", "titleEn": "A fable: the fox and the crow",
        "cards": [
            S("Qelareşekê perçeyek penîr bi nikilê xwe girtibû û li ser darekê danîştibû.", "A crow held a piece of cheese in its beak and sat on a tree."),
            S("Roviyek hat û got: Tu çiqas xweşik î! Divê dengê te jî pir xweş be.", "A fox came and said: how beautiful you are! Your voice must be lovely too."),
            S("Qelareşê devê xwe vekir da ku stranekê bibêje, û penîr ket erdê.", "The crow opened its beak to sing a song, and the cheese fell to the ground."),
            S("Rovî penîr bir û got: Ji her gotineke şîrîn bawer neke.", "The fox took the cheese and said: don't believe every sweet word."),
            N("Peyv", "nikil = beak, danîştibû = had sat, ket erdê = fell to the ground, bawer = belief.", "nikil = beak, danîştibû = had sat, ket erdê = fell to the ground, bawer = belief."),
        ],
        "practice": [["ROVÎ", "fox"], ["QELAREŞ", "crow"], ["PENÎR", "cheese"], ["NIKIL", "beak"], ["STRAN", "song"], ["ŞÎRÎN", "sweet", "Ji her gotineke ___ bawer neke."]],
    },
    {
        "id": "k_review_4", "icon": "emoji_events", "unit": "talk", "review": True,
        "title": "Ceribandina jiyana rojane", "titleEn": "Everyday life review",
        "cards": [N("Amade yî?", "Peyv veşartî ne. Wateyê bixwîne û li ser çerxa tîpan binivîse.", "The words are hidden. Read the meaning and spell it on the letter wheel.")],
        "practice": [["KIRAS", "shirt"], ["MAMOSTE", "teacher"], ["PIR", "bridge"], ["DEQÎQE", "minute"], ["PAYÎZ", "autumn"], ["DERMAN", "medicine"], ["ERZAN", "cheap"], ["ÇEP", "left"], ["KEVÇÎ", "spoon"], ["DIYARÎ", "gift"]],
    },
]
