"""Learn Kurdish, part 3: words around us, sounds without vowels, and harder grammar.

Same card kinds and practice format as learn_content_2.py. Every practice word is one
word (no spaces) so it can be spelled on the letter wheel.
"""
from learn_content import N, P, S, T  # noqa: F401

UNITS_3 = {
    "vocab": ("وشەکانی دەوروبەر", "Peyvên derdorê", "Words around us"),
    "sounds": ("دەنگەکان", "Deng", "Sounds"),
    "grammar": ("ڕێزمانی پێشکەوتوو", "Rêzimana pêşketî", "Advanced grammar"),
    "stories": ("خوێندنەوە", "Xwendin", "Reading"),
}

# ---------------------------------------------------------------- Sorani ----

SORANI_3 = [
    # ---- words around us
    {
        "id": "s_fruit", "icon": "restaurant", "unit": "vocab",
        "title": "میوە", "titleEn": "Fruit",
        "cards": [
            T("میوەکان", "Fruit", [["سێو", "apple"], ["هەنار", "pomegranate"], ["هەنجیر", "fig"], ["ترێ", "grapes"], ["قەیسی", "apricot"], ["شووتی", "watermelon"],
                                   ["گێلاس", "cherry"], ["پرتەقاڵ", "orange"]]),
            N("هەناری کوردستان", "هەنار و هەنجیر و ترێ لە باخەکانی کوردستاندا زۆرن. هەناری هەڵەبجە ناوبانگی هەیە.",
              "Pomegranates, figs and grapes grow all over Kurdistan's gardens; Halabja's pomegranates are famous."),
            S("سێوێکم خوارد.", "I ate an apple."),
            S("ئەم ترێیە زۆر شیرینە.", "These grapes are very sweet."),
        ],
        "practice": [["سێو", "apple"], ["هەنار", "pomegranate"], ["هەنجیر", "fig"], ["ترێ", "grapes", "ئەم ___یە شیرینە."], ["قەیسی", "apricot"], ["شووتی", "watermelon"], ["پرتەقاڵ", "orange"]],
    },
    {
        "id": "s_food", "icon": "restaurant", "unit": "vocab",
        "title": "خواردن و سەوزە", "titleEn": "Food and vegetables",
        "cards": [
            T("سەوزە", "Vegetables", [["تەماتە", "tomato"], ["پەتاتە", "potato"], ["پیاز", "onion"], ["خەیار", "cucumber"], ["سیر", "garlic"], ["باینجان", "aubergine"]]),
            T("سەر سفرە", "On the table", [["نان", "bread"], ["برنج", "rice"], ["ماست", "yoghurt"], ["پەنیر", "cheese"], ["چا", "tea"], ["دۆ", "ayran"]]),
            N("دۆڵمە", "دۆڵمە و برنج و شلەی سەوزە خواردنی ناسراوی ماڵانی کوردین.", "Dolma, rice and vegetable stew are well-known dishes of Kurdish homes."),
            S("نان و ماست و چا، نانی بەیانی ئێمەیە.", "Bread, yoghurt and tea are our breakfast."),
        ],
        "practice": [["تەماتە", "tomato"], ["پەتاتە", "potato"], ["پیاز", "onion"], ["برنج", "rice"], ["ماست", "yoghurt"], ["پەنیر", "cheese"], ["دۆڵمە", "dolma"]],
    },
    {
        "id": "s_body", "icon": "back_hand", "unit": "vocab",
        "title": "لەش", "titleEn": "The body",
        "cards": [
            T("سەر و دەموچاو", "Head and face", [["سەر", "head"], ["چاو", "eye"], ["گوێ", "ear"], ["لووت", "nose"], ["دەم", "mouth"], ["ددان", "tooth"]]),
            T("لەش", "The body", [["دەست", "hand"], ["پێ", "foot"], ["دڵ", "heart"], ["قاچ", "leg"], ["پشت", "back"], ["قژ", "hair"]]),
            S("سەرم دێشێت.", "I have a headache (my head hurts)."),
            S("دەستەکانت بشۆ.", "Wash your hands."),
        ],
        "practice": [["چاو", "eye"], ["گوێ", "ear"], ["لووت", "nose"], ["ددان", "tooth"], ["دەست", "hand", "___ەکانت بشۆ."], ["دڵ", "heart"], ["قژ", "hair"]],
    },
    {
        "id": "s_animals", "icon": "auto_awesome", "unit": "vocab",
        "title": "گیانلەبەران", "titleEn": "Animals",
        "cards": [
            T("گیانلەبەری کێوی", "Wild animals", [["شێر", "lion"], ["گورگ", "wolf"], ["ورچ", "bear"], ["ڕێوی", "fox"], ["کەروێشک", "rabbit"], ["بزنەکێوی", "wild goat"]]),
            T("ماڵی", "Farm animals", [["مەڕ", "sheep"], ["بزن", "goat"], ["مانگا", "cow"], ["ئەسپ", "horse"], ["کەر", "donkey"], ["سەگ", "dog"]]),
            S("ڕێوی زۆر زیرەکە.", "The fox is very clever."),
            N("بزنەکێوی", "بزنەکێوی لە شاخە بەرزەکانی کوردستاندا دەژی.", "The wild goat lives high in Kurdistan's mountains."),
        ],
        "practice": [["شێر", "lion"], ["گورگ", "wolf"], ["ڕێوی", "fox", "___ زۆر زیرەکە."], ["کەروێشک", "rabbit"], ["مەڕ", "sheep"], ["مانگا", "cow"], ["ئەسپ", "horse"]],
    },
    {
        "id": "s_birds", "icon": "auto_awesome", "unit": "vocab",
        "title": "باڵندە", "titleEn": "Birds",
        "cards": [
            T("باڵندەکان", "Birds", [["بولبول", "nightingale"], ["کەو", "partridge"], ["هەڵۆ", "eagle"], ["کۆتر", "dove"], ["قەلەڕەش", "crow"], ["مریشک", "hen"], ["قاز", "goose"]]),
            N("کەو", "کەو باڵندەیەکی ناسراوی شاخەکانی کوردستانە و لە گۆرانی و شیعردا زۆر هاتووە.",
              "The partridge is a well-known bird of Kurdistan's mountains and appears in many songs and poems."),
            S("بولبول لەسەر لقی گوڵەکە دەخوێنێت.", "The nightingale sings on the rose branch."),
        ],
        "practice": [["بولبول", "nightingale"], ["کەو", "partridge"], ["هەڵۆ", "eagle"], ["کۆتر", "dove"], ["مریشک", "hen"], ["قاز", "goose"]],
    },
    {
        "id": "s_nature", "icon": "place", "unit": "vocab",
        "title": "سروشت", "titleEn": "Nature",
        "cards": [
            T("سروشت", "Nature", [["شاخ", "mountain"], ["ڕووبار", "river"], ["دەریاچە", "lake"], ["دار", "tree"], ["گوڵ", "flower"], ["کانی", "spring"],
                                  ["دەشت", "plain"], ["دارستان", "forest"]]),
            T("ئاسمان", "The sky", [["خۆر", "sun"], ["مانگ", "moon"], ["ئەستێرە", "star"], ["هەور", "cloud"]]),
            S("ئاوی کانییەکە سارد و ڕوونە.", "The spring water is cold and clear."),
        ],
        "practice": [["شاخ", "mountain"], ["ڕووبار", "river"], ["دەریاچە", "lake"], ["کانی", "spring", "ئاوی ___یەکە ساردە."], ["دارستان", "forest"], ["ئەستێرە", "star"], ["هەور", "cloud"]],
    },
    {
        "id": "s_weather", "icon": "calendar_month", "unit": "vocab",
        "title": "کەشوهەوا و وەرزەکان", "titleEn": "Weather and seasons",
        "cards": [
            T("وەرزەکان", "The seasons", [["بەهار", "spring"], ["هاوین", "summer"], ["پاییز", "autumn"], ["زستان", "winter"]]),
            T("کەشوهەوا", "Weather", [["باران", "rain"], ["بەفر", "snow"], ["با", "wind"], ["گەرم", "hot"], ["سارد", "cold"], ["هەتاو", "sunshine"]]),
            N("نەورۆز", "نەورۆز، یەکەمی بەهار، جەژنی ساڵی نوێی کوردییە.", "Newroz, the first day of spring, is the Kurdish New Year."),
            S("ئەمڕۆ باران دەبارێت.", "It is raining today."),
        ],
        "practice": [["بەهار", "spring"], ["هاوین", "summer"], ["پاییز", "autumn"], ["زستان", "winter"], ["باران", "rain", "ئەمڕۆ ___ دەبارێت."], ["بەفر", "snow"], ["سارد", "cold"]],
    },
    {
        "id": "s_home", "icon": "place", "unit": "vocab",
        "title": "ماڵ", "titleEn": "At home",
        "cards": [
            T("ماڵ", "Rooms and things", [["ژوور", "room"], ["دەرگا", "door"], ["پەنجەرە", "window"], ["مێز", "table"], ["کورسی", "chair"], ["چێشتخانە", "kitchen"],
                                         ["جێگا", "bed"], ["چرا", "lamp"]]),
            S("کتێبەکە لەسەر مێزەکەیە.", "The book is on the table."),
            S("پەنجەرەکە بکەرەوە.", "Open the window."),
        ],
        "practice": [["ژوور", "room"], ["دەرگا", "door"], ["پەنجەرە", "window", "___کە بکەرەوە."], ["مێز", "table"], ["کورسی", "chair"], ["چێشتخانە", "kitchen"], ["چرا", "lamp"]],
    },
    {
        "id": "s_jobs", "icon": "badge", "unit": "vocab",
        "title": "پیشەکان", "titleEn": "Jobs",
        "cards": [
            T("پیشەکان", "Jobs", [["مامۆستا", "teacher"], ["پزیشک", "doctor"], ["جووتیار", "farmer"], ["شوان", "shepherd"], ["نانەوا", "baker"], ["ئەندازیار", "engineer"],
                                 ["نووسەر", "writer"], ["هونەرمەند", "artist"]]),
            S("باوکم مامۆستایە.", "My father is a teacher."),
            S("دەمەوێت ببم بە پزیشک.", "I want to become a doctor."),
        ],
        "practice": [["مامۆستا", "teacher", "باوکم ___یە."], ["پزیشک", "doctor"], ["جووتیار", "farmer"], ["شوان", "shepherd"], ["نانەوا", "baker"], ["نووسەر", "writer"], ["ئەندازیار", "engineer"]],
    },
    {
        "id": "s_feelings", "icon": "favorite", "unit": "vocab",
        "title": "هەست", "titleEn": "Feelings",
        "cards": [
            T("هەستەکان", "How do you feel?", [["دڵخۆش", "happy"], ["خەمگین", "sad"], ["ماندوو", "tired"], ["برسی", "hungry"], ["تینوو", "thirsty"], ["تووڕە", "angry"],
                                              ["ترساو", "afraid"]]),
            S("ئەمڕۆ زۆر دڵخۆشم.", "I am very happy today."),
            S("ماندووم، دەمەوێت بنووم.", "I'm tired; I want to sleep."),
        ],
        "practice": [["دڵخۆش", "happy", "ئەمڕۆ زۆر ___م."], ["خەمگین", "sad"], ["ماندوو", "tired"], ["برسی", "hungry"], ["تینوو", "thirsty"], ["تووڕە", "angry"]],
    },
    # ---- sounds
    {
        "id": "s_clusters", "icon": "hearing", "unit": "sounds",
        "title": "پیتی بێ بزوێن", "titleEn": "Consonants without a vowel",
        "cards": [
            N("دەنگێکی نەنووسراو", "لە سۆرانیدا دەنگێکی کورت هەیە کە نانووسرێت: «ی»یەکی زۆر کورت. «کتێب» دەخوێنرێتەوە k(i)têb.",
              "Sorani has a very short vowel that is never written, like the 'i' in 'bit'. کتێب is read k(i)têb."),
            T("خوێندنەوە", "How it is read", [["کتێب", "k(i)têb", "book"], ["سپی", "s(i)pî", "white"], ["ژن", "j(i)n", "woman"], ["دڵ", "d(i)ll", "heart"],
                                             ["گرنگ", "g(i)ring", "important"], ["زمان", "z(i)man", "language"]]),
            N("دوو یان سێ پیت پێکەوە", "زۆر جار دوو یان سێ پیتی بێدەنگ پێکەوە دێن، وەک ئینگلیزی: «دەست» (dest)، «ئەسپ» (esp)، «گۆشت» (gośt).",
              "Kurdish, like English, often puts two or three consonants together: dest (hand), esp (horse), goşt (meat)."),
            T("کۆتایی وشە", "Clusters at the end of a word", [["دەست", "dest", "hand"], ["ئەسپ", "esp", "horse"], ["گۆشت", "goşt", "meat"], ["بیست", "bîst", "twenty"],
                                                              ["مەست", "mest", "full; drunk with joy"]]),
            N("فێربوون", "ئەم دەنگە کورتە لە کرمانجیدا بە «i» دەنووسرێت: kitêb, spî, jin.", "Kurmanji writes this short vowel as i: kitêb, spî, jin."),
        ],
        "practice": [["کتێب", "book"], ["سپی", "white"], ["زمان", "language"], ["گرنگ", "important"], ["دەست", "hand"], ["ئەسپ", "horse"], ["گۆشت", "meat"], ["بیست", "twenty"]],
    },
    # ---- advanced grammar
    {
        "id": "s_clitics", "icon": "link", "unit": "grammar",
        "title": "جێناوی لکاو: م، ت، ی", "titleEn": "Attached pronouns: -m, -t, -y",
        "cards": [
            N("جێناوی لکاو", "لە سۆرانیدا جێناو زۆر جار بە وشەکەوە دەلکێت: کتێبەکەم (my book)، دەستت (your hand).",
              "In Sorani, pronouns are often attached to a word: کتێبەکەم (my book), دەستت (your hand)."),
            T("کتێبەکە…", "The book of…", [["کتێبەکەم", "my book"], ["کتێبەکەت", "your book"], ["کتێبەکەی", "his/her book"], ["کتێبەکەمان", "our book"],
                                         ["کتێبەکەتان", "your (pl.) book"], ["کتێبەکەیان", "their book"]]),
            N("لە ڕابردوودا", "لە ڕابردووی کردارە تێپەڕەکاندا، ئەم پاشگرانە بکەر نیشان دەدەن: نانم خوارد (I ate bread).",
              "In the past of transitive verbs these endings show who did it: نانم خوارد = I ate bread."),
            S("ناوت چییە؟", "What is your name?"),
        ],
        "practice": [["کتێبەکەم", "my book"], ["کتێبەکەت", "your book"], ["کتێبەکەمان", "our book"], ["ناوت", "your name", "___ چییە؟"], ["ماڵەکەیان", "their house"]],
    },
    {
        "id": "s_perfect", "icon": "history", "unit": "grammar",
        "title": "ڕابردووی نزیک: چوومە", "titleEn": "Present perfect: I have gone",
        "cards": [
            N("ڕابردووی نزیک", "بۆ کارێک کە تەواو بووە و ئەنجامەکەی ئێستاش ماوە: «ەوە» یان «ە» دەخرێتە سەر ڕابردوو.",
              "For something done whose result still holds, Sorani adds -e to the past form: چووە (he has gone)."),
            T("چوون", "To go", [["چوومە", "I have gone"], ["چوویتە", "you have gone"], ["چووە", "he/she has gone"], ["چووینە", "we have gone"]]),
            T("نووسین", "To write (transitive)", [["نووسیومە", "I have written"], ["نووسیوتە", "you have written"], ["نووسیویەتی", "he/she has written"]]),
            S("هەرگیز نەچوومەتە سلێمانی.", "I have never been to Sulaymaniyah."),
        ],
        "practice": [["چووە", "has gone", "باوکم ___ بازاڕ."], ["چوومە", "I have gone"], ["نووسیومە", "I have written", "نامەیەکم ___."], ["هاتووە", "has come"], ["بینیومە", "I have seen"]],
    },
    {
        "id": "s_past_cont", "icon": "history", "unit": "grammar",
        "title": "ڕابردووی بەردەوام: دەچووم", "titleEn": "Past continuous: I was going",
        "cards": [
            N("دە + ڕابردوو", "بۆ کارێکی بەردەوام لە ڕابردوودا، «دە» دەخرێتە پێش ڕابردوو: دەچووم (I was going / I used to go).",
              "Put دە before the past to say 'was doing' or 'used to do': دەچووم = I was going / I used to go."),
            T("نموونە", "Examples", [["دەچووم", "I was going"], ["دەخوێندم", "I was reading"], ["دەهاتن", "they were coming"], ["یاریمان دەکرد", "we were playing"]]),
            S("کە منداڵ بووم، هەموو هاوینێک دەچووینە گوند.", "When I was a child, we went to the village every summer."),
        ],
        "practice": [["دەچووم", "I was going"], ["دەهاتن", "they were coming"], ["دەچووینە", "we used to go", "هەموو هاوینێک ___ گوند."], ["دەخوێندم", "I was reading"]],
    },
    {
        "id": "s_modals", "icon": "emoji_objects", "unit": "grammar",
        "title": "دەبێت و دەتوانم", "titleEn": "Must, can and want",
        "cards": [
            N("کرداری داخوازی", "دوای «دەبێت»، «دەتوانم» و «دەمەوێت»، کردار بە «ب» دێت: دەبێت بڕۆم (I must go).",
              "After دەبێت (must), دەتوانم (I can) and دەمەوێت (I want), the verb takes ب-: دەبێت بڕۆم = I must go."),
            T("نموونە", "Examples", [["دەبێت بخوێنم.", "I must study."], ["دەتوانم مەلە بکەم.", "I can swim."], ["دەمەوێت بڕۆم.", "I want to go."],
                                    ["ناتوانم بێم.", "I can't come."]]),
            S("دەبێت زوو بخەوین.", "We must sleep early."),
        ],
        "practice": [["دەبێت", "must", "___ بخوێنم."], ["دەتوانم", "I can", "___ مەلە بکەم."], ["ناتوانم", "I can't", "___ بێم."], ["بخوێنم", "(that I) study"], ["بڕۆم", "(that I) go"]],
    },
    {
        "id": "s_if", "icon": "help", "unit": "grammar",
        "title": "ئەگەر", "titleEn": "If: conditionals",
        "cards": [
            N("ئەگەر", "«ئەگەر» + کرداری داخوازی: ئەگەر باران ببارێت، ناچم (If it rains, I won't go).",
              "ئەگەر (if) + the ب- verb: ئەگەر باران ببارێت، ناچم = If it rains, I won't go."),
            T("نموونە", "Examples", [["ئەگەر بێیت…", "if you come…"], ["ئەگەر کاتم هەبێت…", "if I have time…"], ["ئەگەر بمزانیایە…", "if I had known…"]]),
            S("ئەگەر کاتم هەبێت، سەردانت دەکەم.", "If I have time, I'll visit you."),
        ],
        "practice": [["ئەگەر", "if", "___ بێیت، دڵخۆش دەبم."], ["هەبێت", "(if) there is"], ["ببارێت", "(if) it rains"], ["بێیت", "(if) you come"]],
    },
    {
        "id": "s_compound", "icon": "link", "unit": "grammar",
        "title": "کرداری لێکدراو", "titleEn": "Compound verbs: kar kirdin",
        "cards": [
            N("ناو + کردن", "زۆر کردار لە ناوێک و «کردن» یان «بوون» دروست دەبن: کار کردن (to work)، یاری کردن (to play).",
              "Many verbs are a noun + کردن (do) or بوون (be): کار کردن = to work, یاری کردن = to play."),
            T("نموونە", "Examples", [["کار کردن", "to work"], ["یاری کردن", "to play"], ["قسە کردن", "to speak"], ["سەیر کردن", "to watch"], ["دروست کردن", "to make"],
                                    ["گەورە بوون", "to grow up"]]),
            S("منداڵەکان لە باخچەکەدا یاری دەکەن.", "The children are playing in the garden."),
        ],
        "practice": [["کار", "work", "من ___ دەکەم."], ["یاری", "play", "منداڵەکان ___ دەکەن."], ["قسە", "speech", "بە کوردی ___ دەکەم."], ["دروست", "made; right"]],
    },
    {
        "id": "s_relative", "icon": "link", "unit": "grammar",
        "title": "کە: ئەو کەسەی کە…", "titleEn": "Who, which, that: ke",
        "cards": [
            N("کە", "«کە» دوو ڕستە پێکەوە دەبەستێت: ئەو پیاوەی کە دوێنێ هات (the man who came yesterday).",
              "کە joins two sentences: ئەو پیاوەی کە دوێنێ هات = the man who came yesterday."),
            T("ەی کە", "The noun takes -ey before کە", [["کتێبەکەی کە خوێندمەوە", "the book (that) I read"], ["ئەو شارەی کە لێی دەژیم", "the city I live in"]]),
            S("ئەو کچەی کە گۆرانی دەڵێت، خوشکمە.", "The girl who is singing is my sister."),
        ],
        "practice": [["کە", "that; who", "ئەو کچەی ___ گۆرانی دەڵێت"], ["خوشکمە", "is my sister"], ["خوێندمەوە", "I read (it)"], ["دەژیم", "I live"]],
    },
    {
        "id": "s_linkers", "icon": "forum", "unit": "grammar",
        "title": "چونکە، کاتێک، بەڵام", "titleEn": "Because, when, but",
        "cards": [
            T("بەستەرەکان", "Linking words", [["چونکە", "because"], ["کاتێک", "when"], ["بەڵام", "but"], ["بۆیە", "so; that's why"], ["پێش ئەوەی", "before"],
                                                ["دوای ئەوەی", "after"]]),
            S("ناچم، چونکە ماندووم.", "I'm not going, because I'm tired."),
            S("کاتێک گەیشتم، تەلەفۆنت بۆ دەکەم.", "When I arrive, I'll call you."),
        ],
        "practice": [["چونکە", "because", "ناچم، ___ ماندووم."], ["کاتێک", "when"], ["بەڵام", "but"], ["بۆیە", "so; that's why"]],
    },
    {
        "id": "s_passive", "icon": "sync_alt", "unit": "grammar",
        "title": "کرداری نادیار", "titleEn": "The passive: it was written",
        "cards": [
            N("ڕا / را", "بۆ نادیار «ر» یان «را» دەخرێتە ناو کردارەکە: نووسی (wrote) ← نووسرا (was written).",
              "The passive adds -r- / -ra-: نووسی (wrote) → نووسرا (was written), دەنووسرێت (is written)."),
            T("نموونە", "Examples", [["نووسرا", "was written"], ["دەنووسرێت", "is written"], ["کرا", "was done"], ["خورا", "was eaten"], ["بیسترا", "was heard"]]),
            S("ئەم شیعرە ساڵی ١٩٥٠ نووسرا.", "This poem was written in 1950."),
        ],
        "practice": [["نووسرا", "was written", "ئەم شیعرە ___."], ["دەنووسرێت", "is written"], ["کرا", "was done"], ["خورا", "was eaten"]],
    },
    # ---- reading
    {
        "id": "s_story", "icon": "forum", "unit": "stories",
        "title": "چیرۆکی نەورۆز", "titleEn": "A short story: Newroz",
        "cards": [
            S("بەهار هات و شاخەکان سەوز بوون.", "Spring came and the mountains turned green."),
            S("خەڵک لەسەر گردەکە ئاگریان کردەوە.", "People lit a fire on the hill."),
            S("منداڵەکان جلی کوردییان لەبەر کرد و هەڵپەڕین.", "The children wore Kurdish clothes and danced."),
            S("داپیرم وتی: نەورۆز ڕۆژی نوێیە.", "My grandmother said: Newroz is a new day."),
            N("وشەکان", "هات = came، سەوز بوون = turned green، ئاگر = fire، هەڵپەڕین = danced.", "hat = came, sewz bûn = turned green, agir = fire, helperrîn = danced."),
        ],
        "practice": [["بەهار", "spring"], ["شاخەکان", "the mountains"], ["ئاگر", "fire"], ["هەڵپەڕین", "they danced"], ["نوێیە", "is new", "نەورۆز ڕۆژی ___."]],
    },
    {
        "id": "s_review_3", "icon": "emoji_events", "unit": "stories", "review": True,
        "title": "تاقیکردنەوەی گەورە", "titleEn": "Big review",
        "cards": [
            N("ئامادەیت؟", "ئەمجارە وشەکان شاراوەن. واتاکەی بخوێنەوە و لەسەر بازنەی پیتەکان بینووسە.",
              "The words are hidden this time. Read the meaning and spell it on the letter wheel."),
        ],
        "practice": [["هەنار", "pomegranate"], ["هەڵۆ", "eagle"], ["دارستان", "forest"], ["زستان", "winter"], ["پزیشک", "doctor"], ["خەمگین", "sad"],
                     ["کتێبەکەم", "my book"], ["دەتوانم", "I can"], ["چونکە", "because"], ["نووسرا", "was written"]],
    },
]

# -------------------------------------------------------------- Kurmanji ----

KURMANJI_3 = [
    {
        "id": "k_fruit", "icon": "restaurant", "unit": "vocab",
        "title": "Fêkî", "titleEn": "Fruit",
        "cards": [
            T("Fêkî", "Fruit", [["sêv", "apple"], ["hinar", "pomegranate"], ["hejîr", "fig"], ["tirî", "grapes"], ["mişmiş", "apricot"], ["zebeş", "watermelon"],
                                ["gêlas", "cherry"], ["porteqal", "orange"]]),
            N("Rez û bexçe", "Li Kurdistanê hinar, hejîr û tirî pir in; tiriyê Amedê û hinarên Sêrtê navdar in.",
              "Pomegranates, figs and grapes grow all over Kurdistan; the grapes of Amed and the pomegranates of Sêrt are famous."),
            S("Min sêvek xwar.", "I ate an apple."),
            S("Ev tirî pir şîrîn e.", "These grapes are very sweet."),
        ],
        "practice": [["SÊV", "apple"], ["HINAR", "pomegranate"], ["HEJÎR", "fig"], ["TIRÎ", "grapes", "Ev ___ pir şîrîn e."], ["MIŞMIŞ", "apricot"], ["ZEBEŞ", "watermelon"], ["PORTEQAL", "orange"]],
    },
    {
        "id": "k_food", "icon": "restaurant", "unit": "vocab",
        "title": "Xwarin û sebze", "titleEn": "Food and vegetables",
        "cards": [
            T("Sebze", "Vegetables", [["bacanê sor", "tomato"], ["kartol", "potato"], ["pîvaz", "onion"], ["xiyar", "cucumber"], ["sîr", "garlic"], ["bacanê reş", "aubergine"]]),
            T("Li ser sifrê", "On the table", [["nan", "bread"], ["birinc", "rice"], ["mast", "yoghurt"], ["penîr", "cheese"], ["çay", "tea"], ["dew", "ayran"]]),
            N("Dolme", "Dolme, birinc û şorbe xwarinên naskirî yên malên kurdan in.", "Dolma, rice and soup are well-known dishes of Kurdish homes."),
            S("Nan, mast û çay taştêya me ne.", "Bread, yoghurt and tea are our breakfast."),
        ],
        "practice": [["KARTOL", "potato"], ["PÎVAZ", "onion"], ["XIYAR", "cucumber"], ["BIRINC", "rice"], ["MAST", "yoghurt"], ["PENÎR", "cheese"], ["DOLME", "dolma"]],
    },
    {
        "id": "k_body", "icon": "back_hand", "unit": "vocab",
        "title": "Beden", "titleEn": "The body",
        "cards": [
            T("Ser û rû", "Head and face", [["ser", "head"], ["çav", "eye"], ["guh", "ear"], ["poz", "nose"], ["dev", "mouth"], ["diran", "tooth"]]),
            T("Beden", "The body", [["dest", "hand"], ["pê", "foot"], ["dil", "heart"], ["ling", "leg"], ["pişt", "back"], ["por", "hair"]]),
            S("Serê min diêşe.", "I have a headache (my head hurts)."),
            S("Destên xwe bişo.", "Wash your hands."),
        ],
        "practice": [["ÇAV", "eye"], ["GUH", "ear"], ["POZ", "nose"], ["DIRAN", "tooth"], ["DEST", "hand", "___ên xwe bişo."], ["LING", "leg"], ["POR", "hair"]],
    },
    {
        "id": "k_animals", "icon": "auto_awesome", "unit": "vocab",
        "title": "Ajal", "titleEn": "Animals",
        "cards": [
            T("Ajalên kovî", "Wild animals", [["şêr", "lion"], ["gur", "wolf"], ["hirç", "bear"], ["rovî", "fox"], ["kêvroşk", "rabbit"], ["pezkovî", "wild goat"]]),
            T("Ajalên malê", "Farm animals", [["mî", "sheep"], ["bizin", "goat"], ["çêlek", "cow"], ["hesp", "horse"], ["ker", "donkey"], ["kûçik", "dog"]]),
            S("Rovî pir jîr e.", "The fox is very clever."),
            N("Pezkovî", "Pezkovî li çiyayên bilind ên Kurdistanê dijî.", "The wild goat lives high in Kurdistan's mountains."),
        ],
        "practice": [["ŞÊR", "lion"], ["GUR", "wolf"], ["HIRÇ", "bear"], ["ROVÎ", "fox", "___ pir jîr e."], ["KÊVROŞK", "rabbit"], ["ÇÊLEK", "cow"], ["HESP", "horse"]],
    },
    {
        "id": "k_birds", "icon": "auto_awesome", "unit": "vocab",
        "title": "Teyr û çûk", "titleEn": "Birds",
        "cards": [
            T("Teyr", "Birds", [["bilbil", "nightingale"], ["kew", "partridge"], ["helo", "eagle"], ["kevok", "dove"], ["qijik", "magpie"], ["mirîşk", "hen"], ["qaz", "goose"]]),
            N("Kew", "Kew teyrekî naskirî yê çiyayên Kurdistanê ye û di stran û helbestan de pir derbas dibe.",
              "The partridge is a well-known bird of Kurdistan's mountains and appears in many songs and poems."),
            S("Bilbil li ser şaxa gulê dixwîne.", "The nightingale sings on the rose branch."),
        ],
        "practice": [["BILBIL", "nightingale"], ["KEW", "partridge"], ["HELO", "eagle"], ["KEVOK", "dove"], ["MIRÎŞK", "hen"], ["QAZ", "goose"]],
    },
    {
        "id": "k_nature", "icon": "place", "unit": "vocab",
        "title": "Xweza", "titleEn": "Nature",
        "cards": [
            T("Xweza", "Nature", [["çiya", "mountain"], ["çem", "river"], ["gol", "lake"], ["dar", "tree"], ["gul", "flower"], ["kanî", "spring"], ["deşt", "plain"],
                                  ["daristan", "forest"]]),
            T("Ezman", "The sky", [["roj", "sun"], ["heyv", "moon"], ["stêr", "star"], ["ewr", "cloud"]]),
            S("Ava kaniyê sar û zelal e.", "The spring water is cold and clear."),
        ],
        "practice": [["ÇIYA", "mountain"], ["ÇEM", "river"], ["GOL", "lake"], ["KANÎ", "spring"], ["DARISTAN", "forest"], ["STÊR", "star"], ["EWR", "cloud"]],
    },
    {
        "id": "k_weather", "icon": "calendar_month", "unit": "vocab",
        "title": "Hewa û demsal", "titleEn": "Weather and seasons",
        "cards": [
            T("Demsal", "The seasons", [["bihar", "spring"], ["havîn", "summer"], ["payîz", "autumn"], ["zivistan", "winter"]]),
            T("Hewa", "Weather", [["baran", "rain"], ["berf", "snow"], ["ba", "wind"], ["germ", "hot"], ["sar", "cold"], ["tav", "sunshine"]]),
            N("Newroz", "Newroz, roja yekem a biharê, cejna sala nû ya kurdî ye.", "Newroz, the first day of spring, is the Kurdish New Year."),
            S("Îro baran dibare.", "It is raining today."),
        ],
        "practice": [["BIHAR", "spring"], ["HAVÎN", "summer"], ["PAYÎZ", "autumn"], ["ZIVISTAN", "winter"], ["BARAN", "rain", "Îro ___ dibare."], ["BERF", "snow"], ["SAR", "cold"]],
    },
    {
        "id": "k_home", "icon": "place", "unit": "vocab",
        "title": "Mal", "titleEn": "At home",
        "cards": [
            T("Mal", "Rooms and things", [["ode", "room"], ["derî", "door"], ["pencere", "window"], ["mase", "table"], ["kursî", "chair"], ["metbex", "kitchen"],
                                         ["nivîn", "bed"], ["çira", "lamp"]]),
            S("Pirtûk li ser masê ye.", "The book is on the table."),
            S("Pencereyê veke.", "Open the window."),
        ],
        "practice": [["ODE", "room"], ["DERÎ", "door"], ["PENCERE", "window"], ["MASE", "table"], ["KURSÎ", "chair"], ["METBEX", "kitchen"], ["ÇIRA", "lamp"]],
    },
    {
        "id": "k_jobs", "icon": "badge", "unit": "vocab",
        "title": "Pîşe", "titleEn": "Jobs",
        "cards": [
            T("Pîşe", "Jobs", [["mamoste", "teacher"], ["bijîşk", "doctor"], ["cotkar", "farmer"], ["şivan", "shepherd"], ["nanpêj", "baker"], ["endezyar", "engineer"],
                               ["nivîskar", "writer"], ["hunermend", "artist"]]),
            S("Bavê min mamoste ye.", "My father is a teacher."),
            S("Ez dixwazim bibim bijîşk.", "I want to become a doctor."),
        ],
        "practice": [["MAMOSTE", "teacher", "Bavê min ___ ye."], ["BIJÎŞK", "doctor"], ["COTKAR", "farmer"], ["ŞIVAN", "shepherd"], ["NANPÊJ", "baker"], ["NIVÎSKAR", "writer"], ["HUNERMEND", "artist"]],
    },
    {
        "id": "k_feelings", "icon": "favorite", "unit": "vocab",
        "title": "Hest", "titleEn": "Feelings",
        "cards": [
            T("Hest", "How do you feel?", [["kêfxweş", "happy"], ["xemgîn", "sad"], ["westiyayî", "tired"], ["birçî", "hungry"], ["tî", "thirsty"], ["hêrs", "angry"],
                                           ["tirsiyayî", "afraid"]]),
            S("Ez îro pir kêfxweş im.", "I am very happy today."),
            S("Ez westiyayî me, dixwazim razêm.", "I'm tired; I want to sleep."),
        ],
        "practice": [["KÊFXWEŞ", "happy", "Ez îro pir ___ im."], ["XEMGÎN", "sad"], ["WESTIYAYÎ", "tired"], ["BIRÇÎ", "hungry"], ["TÎ", "thirsty"]],
    },
    {
        "id": "k_clusters", "icon": "hearing", "unit": "sounds",
        "title": "Tîpên bê dengdêr", "titleEn": "Consonants without a vowel",
        "cards": [
            N("Du sê tîp bi hev re", "Kurmancî jî wek Îngilîzî dikare du an sê tîpên bêdeng bîne cem hev: spî, stêr, dest, goşt.",
              "Like English, Kurmanji can put two or three consonants together: spî (white), stêr (star), dest (hand), goşt (meat)."),
            T("Destpêka peyvê", "At the start of a word", [["spî", "white"], ["stêr", "star"], ["bra", "brother (spoken)"], ["şkeft", "cave"]]),
            T("Dawiya peyvê", "At the end of a word", [["dest", "hand"], ["hesp", "horse"], ["goşt", "meat"], ["bîst", "twenty"], ["heft", "seven"], ["deşt", "plain"]]),
            N("i ya kurt", "Di axaftinê de «i» ya kurt pir caran hema nayê bihîstin: kitêb → k'têb, zimanê → z'man.",
              "In speech the short i is often barely heard: kitêb sounds like k'têb."),
        ],
        "practice": [["SPÎ", "white"], ["STÊR", "star"], ["ŞKEFT", "cave"], ["DEST", "hand"], ["HESP", "horse"], ["GOŞT", "meat"], ["BÎST", "twenty"], ["DEŞT", "plain"]],
    },
    {
        "id": "k_perfect", "icon": "history", "unit": "grammar",
        "title": "Dema borî ya domdar: çûye", "titleEn": "Present perfect: has gone",
        "cards": [
            N("-iye / -e", "Ji bo karekî qediyayî ku encama wî hê heye: çûye (he has gone), hatiye (she has come).",
              "For something done whose result still holds: çûye (he has gone), hatiye (she has come)."),
            T("Çûn", "To go", [["ez çûme", "I have gone"], ["tu çûyî", "you have gone"], ["ew çûye", "he/she has gone"], ["em çûne", "we have gone"]]),
            T("Bi lêkerên gerguhêz", "With transitive verbs", [["min nivîsiye", "I have written"], ["te dîtiye", "you have seen"], ["wî kiriye", "he has done"]]),
            S("Ez qet neçûme Wanê.", "I have never been to Van."),
        ],
        "practice": [["ÇÛYE", "has gone", "Bavê min ___ bazarê."], ["HATIYE", "has come"], ["NIVÎSIYE", "has written", "Min name ___."], ["DÎTIYE", "has seen"]],
    },
    {
        "id": "k_past_cont", "icon": "history", "unit": "grammar",
        "title": "Dema borî ya berdewam: diçûm", "titleEn": "Past continuous: I was going",
        "cards": [
            N("di + borî", "Ji bo karekî berdewam di dema borî de «di» tê pêşiya lêkera borî: diçûm (I was going / I used to go).",
              "Put di before the past to say 'was doing' or 'used to do': diçûm = I was going / I used to go."),
            T("Mînak", "Examples", [["diçûm", "I was going"], ["dixwend", "he was reading"], ["dihatin", "they were coming"], ["me dilîst", "we were playing"]]),
            S("Dema ez zarok bûm, her havîn em diçûn gund.", "When I was a child, we went to the village every summer."),
        ],
        "practice": [["DIÇÛM", "I was going"], ["DIHATIN", "they were coming"], ["DIÇÛN", "we used to go", "Her havîn em ___ gund."], ["DIXWEND", "was reading"]],
    },
    {
        "id": "k_modals", "icon": "emoji_objects", "unit": "grammar",
        "title": "Divê û dikarim", "titleEn": "Must, can and want",
        "cards": [
            N("Bi- piştî divê", "Piştî «divê», «dikarim» û «dixwazim» lêker bi «bi» tê: divê ez biçim (I must go).",
              "After divê (must), dikarim (I can) and dixwazim (I want) the verb takes bi-: divê ez biçim = I must go."),
            T("Mînak", "Examples", [["Divê ez bixwînim.", "I must study."], ["Ez dikarim avjeniyê bikim.", "I can swim."], ["Ez dixwazim biçim.", "I want to go."],
                                   ["Ez nikarim werim.", "I can't come."]]),
            S("Divê em zû razên.", "We must sleep early."),
        ],
        "practice": [["DIVÊ", "must", "___ ez bixwînim."], ["DIKARIM", "I can"], ["NIKARIM", "I can't", "Ez ___ werim."], ["BIXWÎNIM", "(that I) study"], ["WERIM", "(that I) come"]],
    },
    {
        "id": "k_if", "icon": "help", "unit": "grammar",
        "title": "Heke / eger", "titleEn": "If: conditionals",
        "cards": [
            N("Heke", "«Heke» an «eger» + lêkera bi «bi»: Heke baran bibare, ez naçim (If it rains, I won't go).",
              "heke / eger (if) + the bi- verb: Heke baran bibare, ez naçim = If it rains, I won't go."),
            T("Mînak", "Examples", [["heke tu werî…", "if you come…"], ["heke wextê min hebe…", "if I have time…"], ["heke min zanîba…", "if I had known…"]]),
            S("Heke wextê min hebe, ez ê serdana te bikim.", "If I have time, I'll visit you."),
        ],
        "practice": [["HEKE", "if", "___ tu werî, ez kêfxweş dibim."], ["EGER", "if"], ["HEBE", "(if) there is"], ["BIBARE", "(if) it rains"], ["WERÎ", "(if) you come"]],
    },
    {
        "id": "k_compound", "icon": "link", "unit": "grammar",
        "title": "Lêkerên hevedudanî", "titleEn": "Compound verbs: kar kirin",
        "cards": [
            N("Nav + kirin", "Gelek lêker ji navdêrekê û «kirin» an «bûn» çêdibin: kar kirin (to work), yarî kirin (to play a game), alîkarî kirin (to help).",
              "Many verbs are a noun + kirin (do) or bûn (be): kar kirin = to work, axaftin kirin = to talk."),
            T("Mînak", "Examples", [["kar kirin", "to work"], ["alîkarî kirin", "to help"], ["temaşe kirin", "to watch"], ["çêkirin", "to make"], ["mezin bûn", "to grow up"],
                                   ["hez kirin", "to love; to like"]]),
            S("Ez ji muzîka kurdî hez dikim.", "I love Kurdish music."),
        ],
        "practice": [["KAR", "work", "Ez ___ dikim."], ["ALÎKARÎ", "help"], ["TEMAŞE", "watching"], ["HEZ", "love", "Ez ji muzîkê ___ dikim."]],
    },
    {
        "id": "k_relative", "icon": "link", "unit": "grammar",
        "title": "Ku: ew kesê ku…", "titleEn": "Who, which, that: ku",
        "cards": [
            N("Ku", "«Ku» du hevokan bi hev ve girê dide: mêrê ku duh hat (the man who came yesterday).",
              "ku joins two sentences: mêrê ku duh hat = the man who came yesterday."),
            T("-ê / -a ku", "The noun takes ezafe before ku", [["pirtûka ku min xwend", "the book (that) I read"], ["bajarê ku ez lê dijîm", "the city I live in"]]),
            S("Keça ku stranê dibêje xwişka min e.", "The girl who is singing is my sister."),
        ],
        "practice": [["KU", "that; who", "Keça ___ stranê dibêje"], ["XWIŞKA", "sister (of)"], ["XWEND", "read (past)"], ["DIJÎM", "I live"]],
    },
    {
        "id": "k_linkers", "icon": "forum", "unit": "grammar",
        "title": "Ji ber ku, dema ku, lê", "titleEn": "Because, when, but",
        "cards": [
            T("Peyvên girêdanê", "Linking words", [["ji ber ku", "because"], ["dema ku", "when"], ["lê", "but"], ["loma", "so; that's why"], ["berî ku", "before"],
                                                  ["piştî ku", "after"]]),
            S("Ez naçim, ji ber ku ez westiyayî me.", "I'm not going, because I'm tired."),
            S("Dema ku ez gihîştim, ez ê li te bigerim.", "When I arrive, I'll call you."),
        ],
        "practice": [["LOMA", "so; that's why"], ["DEMA", "when (dema ku)"], ["LÊ", "but"], ["BERÎ", "before (berî ku)"], ["PIŞTÎ", "after (piştî ku)"]],
    },
    {
        "id": "k_passive", "icon": "sync_alt", "unit": "grammar",
        "title": "Lêkera nediyar: hat nivîsîn", "titleEn": "The passive: it was written",
        "cards": [
            N("hatin + lêker", "Pasîv bi «hatin» û navdêra lêkerê çêdibe: hat nivîsîn (was written), tê nivîsîn (is written).",
              "The passive uses hatin (come) + the infinitive: hat nivîsîn = was written, tê nivîsîn = is written."),
            T("Mînak", "Examples", [["hat nivîsîn", "was written"], ["tê gotin", "is said"], ["hat kirin", "was done"], ["hat xwarin", "was eaten"]]),
            S("Ev helbest di sala 1950an de hat nivîsîn.", "This poem was written in 1950."),
        ],
        "practice": [["HAT", "came; was (passive)", "Ev helbest ___ nivîsîn."], ["TÊ", "comes; is (passive)", "Wisa ___ gotin."], ["NIVÎSÎN", "writing"], ["GOTIN", "saying"]],
    },
    {
        "id": "k_story", "icon": "forum", "unit": "stories",
        "title": "Çîroka Newrozê", "titleEn": "A short story: Newroz",
        "cards": [
            S("Bihar hat û çiya kesk bûn.", "Spring came and the mountains turned green."),
            S("Mirovan li ser girê agir vêxist.", "People lit a fire on the hill."),
            S("Zarokan cilên kurdî li xwe kirin û govend girtin.", "The children wore Kurdish clothes and danced."),
            S("Dapîra min got: Newroz roja nû ye.", "My grandmother said: Newroz is a new day."),
            N("Peyv", "hat = came, kesk bûn = turned green, agir = fire, govend girtin = danced in a line.",
              "hat = came, kesk bûn = turned green, agir = fire, govend girtin = danced in a line."),
        ],
        "practice": [["BIHAR", "spring"], ["ÇIYA", "mountains"], ["AGIR", "fire"], ["GOVEND", "line dance"], ["NÛ", "new", "Newroz roja ___ ye."]],
    },
    {
        "id": "k_review_3", "icon": "emoji_events", "unit": "stories", "review": True,
        "title": "Ceribandina mezin", "titleEn": "Big review",
        "cards": [
            N("Amade yî?", "Vê carê peyv veşartî ne. Wateyê bixwîne û li ser çerxa tîpan binivîse.",
              "The words are hidden this time. Read the meaning and spell it on the letter wheel."),
        ],
        "practice": [["HINAR", "pomegranate"], ["HELO", "eagle"], ["DARISTAN", "forest"], ["ZIVISTAN", "winter"], ["BIJÎŞK", "doctor"], ["XEMGÎN", "sad"],
                     ["DIKARIM", "I can"], ["LOMA", "so; that's why"], ["HEKE", "if"], ["STÊR", "star"]],
    },
]
