"""Learn Kurdish, part 2: words, grammar, verbs, sentences and everyday Kurdish.

Same card kinds as learn_content.py. Practice items are [word, English, context];
a context with ___ is shown as a fill-in-the-blank sentence (the word stays hidden
until it is spelled).
"""
from learn_content import B, N, P, S, T  # noqa: F401

# ---------------------------------------------------------------- Sorani ----

SORANI_2 = [
    # ---- nouns
    {
        "id": "s_a_the", "icon": "label", "unit": "nouns",
        "title": "ێک و ەکە", "titleEn": "A and the: -êk and -eke",
        "cards": [
            N("ناسراو و نەناسراو", "کوردی وشەی جیای وەک «a» و «the»ی ئینگلیزی نییە. لە جیاتی ئەوە پاشگر دەخاتە کۆتایی ناو.",
              "Sorani has no separate words for 'a' and 'the'. It adds an ending to the noun instead."),
            T("ێک = a", "-êk makes a noun indefinite: a book, a house",
              [["کتێب", "کتێبێک", "a book"], ["ماڵ", "ماڵێک", "a house"], ["کوڕ", "کوڕێک", "a boy"]]),
            T("ەکە = the", "-eke makes a noun definite: the book, the house",
              [["کتێب", "کتێبەکە", "the book"], ["ماڵ", "ماڵەکە", "the house"], ["کوڕ", "کوڕەکە", "the boy"]]),
            N("دوای بزوێن", "ئەگەر ناوەکە بە بزوێن کۆتایی بێت: «یەک» و «کە»: دەرگایەک، دەرگاکە.",
              "After a vowel the endings become -yek and -ke: دەرگایەک (a door), دەرگاکە (the door)."),
            S("کتێبەکە لەسەر مێزەکەیە.", "The book is on the table."),
        ],
        "practice": [["کتێبێک", "a book", "من ___م هەیە."], ["کتێبەکە", "the book", "___ جوانە."], ["ماڵەکە", "the house", "___ گەورەیە."],
                     ["کوڕێک", "a boy", "___ هات."], ["دەرگاکە", "the door", "___ بکەرەوە."]],
    },
    {
        "id": "s_plural", "icon": "filter_none", "unit": "nouns",
        "title": "کۆ: ان و ەکان", "titleEn": "Plurals: -an and -ekan",
        "cards": [
            N("زیاتر لە یەک", "بۆ کۆ کردنەوەی ناو «ان» یان «ەکان» بەکاردێت.", "To make a noun plural, add -an or -ekan."),
            T("ەکان = the …s", "-ekan: the books, the houses",
              [["کتێب", "کتێبەکان", "the books"], ["منداڵ", "منداڵەکان", "the children"], ["شار", "شارەکان", "the cities"]]),
            T("ان", "-an: plural in general, and after ئەم / ئەو (these / those)",
              [["ئەم کتێبانە", "these books", ""], ["ئەو منداڵانە", "those children", ""], ["هاوڕێیان", "friends", ""]]),
            N("ژمارە", "دوای ژمارە ناو بە تاک دەمێنێتەوە: سێ کتێب، پێنج منداڵ.",
              "After a number the noun stays singular: سێ کتێب (three books), پێنج منداڵ (five children)."),
        ],
        "practice": [["کتێبەکان", "the books", "___ لێرەن."], ["منداڵەکان", "the children", "___ یاری دەکەن."],
                     ["شارەکان", "the cities", "___ گەورەن."], ["کتێبانە", "(these) books", "ئەم ___ نوێن."], ["هاوڕێیان", "friends", "سڵاو ___!"]],
    },
    {
        "id": "s_numbers", "icon": "pin", "unit": "nouns",
        "title": "ژمارەکان", "titleEn": "Numbers",
        "cards": [
            T("١ تا ٥", "One to five", [["١", "یەک", "1"], ["٢", "دوو", "2"], ["٣", "سێ", "3"], ["٤", "چوار", "4"], ["٥", "پێنج", "5"]]),
            T("٦ تا ١٠", "Six to ten", [["٦", "شەش", "6"], ["٧", "حەوت", "7"], ["٨", "هەشت", "8"], ["٩", "نۆ", "9"], ["١٠", "دە", "10"]]),
            T("دەیان", "Tens and more", [["٢٠", "بیست", "20"], ["١٠٠", "سەد", "100"], ["١٠٠٠", "هەزار", "1000"]]),
            N("ژمارەی تێکەڵ", "ژمارەکان بە «و» پێکەوە دەبەسترێن: بیست و یەک (٢١)، سەد و پێنج (١٠٥).",
              "Numbers are joined with و (and): بیست و یەک = 21, سەد و پێنج = 105."),
        ],
        "practice": [["یەک", "one"], ["دوو", "two"], ["چوار", "four"], ["پێنج", "five"], ["حەوت", "seven"], ["هەشت", "eight"], ["بیست", "twenty"], ["هەزار", "thousand"]],
    },
    {
        "id": "s_colors", "icon": "palette", "unit": "nouns",
        "title": "ڕەنگەکان", "titleEn": "Colours",
        "cards": [
            T("ڕەنگەکان", "Colours", [["سوور", "red", ""], ["زەرد", "yellow", ""], ["سەوز", "green", ""], ["شین", "blue", ""], ["سپی", "white", ""], ["ڕەش", "black", ""]]),
            N("ئاڵای کوردستان", "ئاڵای کوردستان سوور و سپی و سەوزە، خۆرێکی زەردیشی لە ناوەڕاستە.",
              "The flag of Kurdistan is red, white and green, with a yellow sun in the middle."),
            S("ئاسمان شینە.", "The sky is blue."),
            S("گوڵەکە سوورە.", "The flower is red."),
        ],
        "practice": [["سوور", "red", "گوڵەکە ___ە."], ["شین", "blue", "ئاسمان ___ە."], ["سەوز", "green", "دارەکە ___ە."], ["زەرد", "yellow", "خۆر ___ە."],
                     ["سپی", "white", "بەفر ___یە."], ["ڕەش", "black", "شەو ___ە."]],
    },
    {
        "id": "s_family", "icon": "family_restroom", "unit": "nouns",
        "title": "خێزان", "titleEn": "Family",
        "cards": [
            T("خێزان", "The family", [["دایک", "mother", ""], ["باوک", "father", ""], ["برا", "brother", ""], ["خوشک", "sister", ""],
                                      ["کوڕ", "son; boy", ""], ["کچ", "daughter; girl", ""]]),
            T("گەورەکان", "Grandparents and more", [["باپیر", "grandfather", ""], ["داپیر", "grandmother", ""], ["مام", "uncle (father's side)", ""], ["خاڵ", "uncle (mother's side)", ""]]),
            S("ئەمە دایکمە.", "This is my mother."),
            S("دوو برام هەیە.", "I have two brothers."),
        ],
        "practice": [["دایک", "mother"], ["باوک", "father"], ["برا", "brother"], ["خوشک", "sister"], ["کچ", "daughter"], ["باپیر", "grandfather"], ["داپیر", "grandmother"]],
    },
    {
        "id": "s_days", "icon": "calendar_month", "unit": "nouns",
        "title": "ڕۆژەکانی هەفتە", "titleEn": "Days of the week",
        "cards": [
            T("هەفتە", "The week starts on Saturday",
              [["شەممە", "Saturday", ""], ["یەکشەممە", "Sunday", ""], ["دووشەممە", "Monday", ""], ["سێشەممە", "Tuesday", ""],
               ["چوارشەممە", "Wednesday", ""], ["پێنجشەممە", "Thursday", ""], ["هەینی", "Friday", ""]]),
            T("کات", "Time words", [["ئەمڕۆ", "today", ""], ["دوێنێ", "yesterday", ""], ["سبەی", "tomorrow", ""], ["ئێستا", "now", ""]]),
            S("ئەمڕۆ هەینییە.", "Today is Friday."),
        ],
        "practice": [["شەممە", "Saturday"], ["هەینی", "Friday"], ["ئەمڕۆ", "today", "___ هەینییە."], ["سبەی", "tomorrow", "___ دەبینمت."], ["دوێنێ", "yesterday"], ["ئێستا", "now"]],
    },
    # ---- pronouns and "to be"
    {
        "id": "s_pronouns", "icon": "people", "unit": "pronouns",
        "title": "جێناوەکان", "titleEn": "Personal pronouns",
        "cards": [
            T("جێناوی کەسی", "I, you, he/she, we, you (plural), they",
              [["من", "I", ""], ["تۆ", "you", ""], ["ئەو", "he; she; it", ""], ["ئێمە", "we", ""], ["ئێوە", "you (plural)", ""], ["ئەوان", "they", ""]]),
            N("ئەو بۆ هەموو", "«ئەو» بۆ نێر و مێ وەک یەکە؛ کوردی جیاوازی ناکات لە نێوان he و she.",
              "ئەو means both 'he' and 'she': Sorani does not mark gender here."),
            T("ئەمە و ئەوە", "This and that", [["ئەمە", "this", ""], ["ئەوە", "that", ""], ["ئەمانە", "these", ""], ["ئەوانە", "those", ""]]),
        ],
        "practice": [["من", "I"], ["تۆ", "you"], ["ئێمە", "we"], ["ئێوە", "you (plural)"], ["ئەوان", "they"], ["ئەمە", "this", "___ کتێبە."]],
    },
    {
        "id": "s_to_be", "icon": "badge", "unit": "pronouns",
        "title": "بوون: کوردم، کوردیت", "titleEn": "To be: I am, you are",
        "cards": [
            N("کرداری بوون", "لە کوردیدا «بوون» وەک پاشگرێک دەلکێتە کۆتایی وشەکە.",
              "In Sorani 'to be' is a little ending attached to the end of the word."),
            T("کوردم", "I am, you are…",
              [["من", "کوردم", "I am Kurdish"], ["تۆ", "کوردیت", "you are Kurdish"], ["ئەو", "کوردە", "he/she is Kurdish"],
               ["ئێمە", "کوردین", "we are Kurdish"], ["ئێوە", "کوردن", "you are Kurdish"], ["ئەوان", "کوردن", "they are Kurdish"]]),
            N("دوای بزوێن", "دوای بزوێن «ە» دەبێتە «یە»: ئەو مامۆستایە، ئەمە چایە.",
              "After a vowel ە becomes یە: ئەو مامۆستایە (he/she is a teacher)."),
            S("من خوێندکارم.", "I am a student."),
            S("ئەو مامۆستایە.", "He / she is a teacher."),
        ],
        "practice": [["کوردم", "I am Kurdish", "من ___."], ["کوردیت", "you are Kurdish", "تۆ ___."], ["کوردین", "we are Kurdish", "ئێمە ___."],
                     ["ماندووم", "I am tired", "من ___."], ["خوێندکارم", "I am a student", "من ___."]],
    },
    {
        "id": "s_possessive", "icon": "back_hand", "unit": "pronouns",
        "title": "هی من: کتێبەکەم", "titleEn": "My, your: possessive endings",
        "cards": [
            N("دوو ڕێگا", "بۆ «my» دوو ڕێگا هەیە: «کتێبی من» یان «کتێبەکەم». هەردووکیان دروستن.",
              "There are two ways to say 'my book': کتێبی من or کتێبەکەم. Both are correct."),
            T("پاشگری خاوەنداریەتی", "Possessive endings",
              [["کتێبەکەم", "my book", "م"], ["کتێبەکەت", "your book", "ت"], ["کتێبەکەی", "his/her book", "ی"],
               ["کتێبەکەمان", "our book", "مان"], ["کتێبەکەتان", "your (pl.) book", "تان"], ["کتێبەکەیان", "their book", "یان"]]),
            T("بە ی", "With ی and a pronoun", [["ماڵی من", "my house", ""], ["ناوی تۆ", "your name", ""], ["باوکی ئەو", "his/her father", ""]]),
            S("ناوت چییە؟ ناوم ئارامە.", "What is your name? My name is Aram."),
        ],
        "practice": [["ناوم", "my name", "___ ئارامە."], ["ناوت", "your name", "___ چییە؟"], ["ماڵەکەم", "my house", "___ نزیکە."],
                     ["دایکم", "my mother", "ئەمە ___ە."], ["کتێبەکەت", "your book", "___ لێرەیە."]],
    },
    # ---- adjectives
    {
        "id": "s_adjectives", "icon": "auto_awesome", "unit": "adjectives",
        "title": "ئاوەڵناو", "titleEn": "Adjectives",
        "cards": [
            N("ئاوەڵناو دوای ناو", "ئاوەڵناو دوای ناو دێت و بە «ی» پێکەوە دەبەسترێن: ماڵی گەورە.",
              "The adjective comes after the noun, joined with ی: ماڵی گەورە (a big house)."),
            T("دژەکان", "Opposites", [["گەورە", "big", "بچووک small"], ["نوێ", "new", "کۆن old"], ["گەرم", "hot", "سارد cold"],
                                     ["درێژ", "long", "کورت short"], ["خۆش", "nice", "ناخۆش unpleasant"], ["جوان", "beautiful", "ناشیرین ugly"]]),
            T("ناو + ی + ئاوەڵناو", "Noun + ی + adjective", [["ماڵی گەورە", "a big house", ""], ["ئاوی سارد", "cold water", ""], ["کتێبی نوێ", "a new book", ""]]),
            N("لەگەڵ ەکە", "کە ناسراو بێت: ماڵە گەورەکە (the big house).", "With 'the': ماڵە گەورەکە = the big house."),
        ],
        "practice": [["گەورە", "big", "ماڵی ___"], ["بچووک", "small"], ["سارد", "cold", "ئاوی ___"], ["گەرم", "hot"], ["جوان", "beautiful"], ["نوێ", "new", "کتێبی ___"]],
    },
    {
        "id": "s_compare", "icon": "leaderboard", "unit": "adjectives",
        "title": "تر و ترین", "titleEn": "Bigger and biggest",
        "cards": [
            T("بەراورد", "-tir = -er, -tirîn = -est",
              [["گەورە", "گەورەتر", "گەورەترین"], ["جوان", "جوانتر", "جوانترین"], ["باش", "باشتر", "باشترین"]], ["big", "bigger", "biggest"]),
            N("لە … تر", "بۆ بەراورد «لە» بەکاردێت: هەولێر لە کۆیە گەورەترە.",
              "Use لە (than): هەولێر لە کۆیە گەورەترە (Erbil is bigger than Koya)."),
            N("ترین پێش ناو", "«ترین» پێش ناو دێت: گەورەترین شار (the biggest city).", "-tirîn goes before the noun: گەورەترین شار = the biggest city."),
        ],
        "practice": [["گەورەتر", "bigger", "ئەم ماڵە ___ە."], ["باشتر", "better"], ["جوانترین", "most beautiful", "___ گوڵ"], ["باشترین", "best", "___ هاوڕێ"], ["گەورەترین", "biggest", "___ شار"]],
    },
    # ---- verbs
    {
        "id": "s_present", "icon": "directions_run", "unit": "verbs",
        "title": "ڕانەبردوو: دەخوێنم", "titleEn": "Present tense: I read",
        "cards": [
            N("دە + ڕەگ + کۆتایی", "کاری ڕانەبردوو بە «دە» دەست پێ دەکات: دە + خوێن + م = دەخوێنم.",
              "The present tense starts with دە: دە + خوێن (read) + م (I) = دەخوێنم (I read)."),
            T("خوێندن", "To read: xwêndin",
              [["من", "دەخوێنم", "I read"], ["تۆ", "دەخوێنیت", "you read"], ["ئەو", "دەخوێنێت", "he/she reads"],
               ["ئێمە", "دەخوێنین", "we read"], ["ئێوە", "دەخوێنن", "you read"], ["ئەوان", "دەخوێنن", "they read"]]),
            T("کرداری باو", "Common verbs (I …)", [["دەچم", "I go", "چوون"], ["دێم", "I come", "هاتن"], ["دەکەم", "I do", "کردن"],
                                                 ["دەخۆم", "I eat", "خواردن"], ["دەبینم", "I see", "بینین"], ["دەنووسم", "I write", "نووسین"]]),
            S("من کوردی دەخوێنم.", "I am learning (reading) Kurdish."),
        ],
        "practice": [["دەخوێنم", "I read", "من کوردی ___."], ["دەچم", "I go", "من بۆ قوتابخانە ___."], ["دێم", "I come", "سبەی ___."],
                     ["دەنووسم", "I write", "من نامە ___."], ["دەبینم", "I see", "من چیا ___."], ["دەخۆین", "we eat", "ئێمە نان ___."]],
    },
    {
        "id": "s_negative", "icon": "do_not_disturb_on", "unit": "verbs",
        "title": "نا و نە", "titleEn": "Saying no: na- and ne-",
        "cards": [
            N("نەرێ", "لە ڕانەبردوودا «دە» دەبێتە «نا»: دەچم ← ناچم.", "In the present, دە becomes نا: دەچم (I go) → ناچم (I don't go)."),
            T("نا", "Present negative", [["دەزانم", "نازانم", "I don't know"], ["دەچم", "ناچم", "I don't go"], ["دەخۆم", "ناخۆم", "I don't eat"]]),
            N("نە", "لە ڕابردوودا «نە» دێتە پێش کار: چووم ← نەچووم.", "In the past, نە comes first: چووم (I went) → نەچووم (I didn't go)."),
            P("بەڵێ یان نا؟", "Yes or no?", "بەڵێ", "yes", "نەخێر", "no"),
        ],
        "practice": [["نازانم", "I don't know", "ببورە، ___."], ["ناچم", "I don't go", "ئەمڕۆ ___."], ["نەچووم", "I didn't go", "دوێنێ ___."],
                     ["بەڵێ", "yes"], ["نەخێر", "no"]],
    },
    {
        "id": "s_past", "icon": "history", "unit": "verbs",
        "title": "ڕابردوو: چووم، هاتم", "titleEn": "Past tense: I went, I came",
        "cards": [
            N("ڕابردووی تێنەپەڕ", "لە کاری وەک چوون و هاتن، کۆتایی کەس دەلکێتە دوای ڕەگی ڕابردوو.",
              "For verbs like go and come, the person ending goes after the past stem."),
            T("چوون", "To go: chûn",
              [["من", "چووم", "I went"], ["تۆ", "چوویت", "you went"], ["ئەو", "چوو", "he/she went"],
               ["ئێمە", "چووین", "we went"], ["ئێوە", "چوون", "you went"], ["ئەوان", "چوون", "they went"]]),
            T("هاتن", "To come: hatin", [["هاتم", "I came", ""], ["هاتیت", "you came", ""], ["هات", "he/she came", ""], ["هاتین", "we came", ""]]),
            S("دوێنێ چووم بۆ هەولێر.", "Yesterday I went to Erbil."),
        ],
        "practice": [["چووم", "I went", "دوێنێ ___ بۆ بازاڕ."], ["هاتم", "I came", "من ___."], ["چوویت", "you went", "تۆ کەی ___؟"], ["هات", "he came", "ئەو ___."],
                     ["چووین", "we went", "ئێمە ___ بۆ چیا."]],
    },
    {
        "id": "s_past_trans", "icon": "restaurant", "unit": "verbs",
        "title": "ڕابردوو: خواردم، بینیم", "titleEn": "Past of 'eat, see, do': khwardim",
        "cards": [
            N("کاری تێپەڕ", "لە کاری وەک خواردن و بینین، نیشانەی کەس (م، ت، ی…) دەچێتە سەر یەکەم وشەی ڕستەکە.",
              "With verbs like eat and see, the person marker (-m, -t, -y…) sticks to the first word of the sentence."),
            T("خواردن", "To eat, in the past", [["خواردم", "I ate", "م"], ["خواردت", "you ate", "ت"], ["خواردی", "he/she ate", "ی"],
                                               ["خواردمان", "we ate", "مان"], ["خواردیان", "they ate", "یان"]]),
            T("لەگەڵ وشەی تر", "The marker moves to the first word", [["نانم خوارد", "I ate bread", ""], ["کتێبەکەم خوێندەوە", "I read the book", ""], ["چیات بینی؟", "What did you see?", ""]]),
        ],
        "practice": [["خواردم", "I ate", "___ ، زۆر بەتام بوو."], ["نانم", "(I) bread", "___ خوارد."], ["بینی", "saw", "فیلمەکەم ___."],
                     ["کرد", "did", "کارەکەمان ___."], ["خواردیان", "they ate"]],
    },
    {
        "id": "s_want", "icon": "favorite", "unit": "verbs",
        "title": "دەمەوێت بچم", "titleEn": "I want to go: the b- form",
        "cards": [
            N("ب", "دوای «دەمەوێت» (I want) و «دەتوانم» (I can) کار بە «ب» دەست پێ دەکات: بچم، بخوێنم.",
              "After 'I want' and 'I can' the verb starts with ب: بچم (that I go), بخوێنم (that I read)."),
            T("دەمەوێت", "I want…", [["دەمەوێت بچم", "I want to go", ""], ["دەمەوێت بخوێنم", "I want to read", ""], ["دەتەوێت بێیت؟", "Do you want to come?", ""]]),
            T("دەتوانم", "I can…", [["دەتوانم بنووسم", "I can write", ""], ["دەتوانیت یارمەتیم بدەیت؟", "Can you help me?", ""]]),
        ],
        "practice": [["دەمەوێت", "I want", "___ بچم."], ["بچم", "(to) go", "دەمەوێت ___."], ["بخوێنم", "(to) read", "دەمەوێت ___."],
                     ["دەتوانم", "I can", "___ بنووسم."], ["بنووسم", "(to) write", "دەتوانم ___."]],
    },
    {
        "id": "s_imperative", "icon": "campaign", "unit": "verbs",
        "title": "فەرمان: وەرە!", "titleEn": "Commands: come! go!",
        "cards": [
            N("فەرمان", "فەرمان بە «ب» دەست پێ دەکات و بە «ە» کۆتایی دێت: بخوێنە! بۆ زیاتر لە کەسێک: بخوێنن!",
              "Commands start with ب and end in ە: بخوێنە! (read!). For more than one person: بخوێنن!"),
            T("فەرمانی باو", "Everyday commands", [["وەرە!", "come!", ""], ["بڕۆ!", "go!", ""], ["دانیشە!", "sit down!", ""], ["ببینە!", "look!", ""], ["بنووسە!", "write!", ""]]),
            N("مە", "بۆ «مەکە» (don't) «ب» دەبێتە «مە»: مەڕۆ! مەترسە!", "For 'don't', ب becomes مە: مەڕۆ! (don't go!), مەترسە! (don't be afraid!)"),
        ],
        "practice": [["وەرە", "come!", "___ ئێرە!"], ["بڕۆ", "go!"], ["دانیشە", "sit down!", "فەرموو، ___."], ["بنووسە", "write!"], ["مەترسە", "don't be afraid!"]],
    },
    # ---- sentences
    {
        "id": "s_questions", "icon": "help", "unit": "sentences",
        "title": "پرسیار", "titleEn": "Asking questions",
        "cards": [
            T("وشەی پرسیار", "Question words", [["چی", "what", ""], ["کێ", "who", ""], ["کەی", "when", ""], ["لە کوێ", "where", ""],
                                              ["بۆچی", "why", ""], ["چۆن", "how", ""], ["چەند", "how many; how much", ""]]),
            S("ناوت چییە؟", "What is your name?"),
            S("خەڵکی کوێیت؟", "Where are you from?"),
            S("چەند ساڵیت؟", "How old are you?"),
            N("بێ وشەی پرسیار", "پرسیاری بەڵێ/نا وەک ڕستەی ئاسایییە، تەنیا دەنگ بەرز دەبێتەوە: کوردیت؟",
              "A yes/no question is said like a normal sentence with a rising voice: کوردیت؟ (Are you Kurdish?)"),
        ],
        "practice": [["چی", "what", "ئەمە ___یە؟"], ["کێ", "who", "ئەوە ___یە؟"], ["کەی", "when", "___ دێیت؟"], ["بۆچی", "why", "___ ناخۆیت؟"], ["چۆن", "how", "___ی؟"], ["چەند", "how many", "___ ساڵیت؟"]],
    },
    {
        "id": "s_prepositions", "icon": "place", "unit": "sentences",
        "title": "لە، بۆ، لەگەڵ", "titleEn": "In, to, with: prepositions",
        "cards": [
            T("پێشبەند", "Prepositions", [["لە", "in; from", ""], ["بۆ", "to; for", ""], ["بە", "with; by", ""], ["لەگەڵ", "together with", ""],
                                         ["لەسەر", "on", ""], ["لەژێر", "under", ""]]),
            T("لە … دا", "In something: le … da", [["لە ماڵدا", "in the house", ""], ["لە شاردا", "in the city", ""]]),
            S("کتێبەکە لەسەر مێزەکەیە.", "The book is on the table."),
            S("لەگەڵ هاوڕێکەم دەچم.", "I'm going with my friend."),
        ],
        "practice": [["لەگەڵ", "with", "___ هاوڕێکەم دەچم."], ["لەسەر", "on", "کتێبەکە ___ مێزەکەیە."], ["لەژێر", "under", "پشیلەکە ___ مێزەکەیە."], ["بۆ", "to", "دەچم ___ بازاڕ."]],
    },
    # ---- everyday Kurdish
    {
        "id": "s_idioms", "icon": "emoji_objects", "unit": "everyday",
        "title": "دەستەواژە و ئیدیۆم", "titleEn": "Idioms and set phrases",
        "cards": [
            T("وتەی جوان", "Kind everyday phrases", [["بەخێر بێیت", "welcome", ""], ["فەرموو", "please; here you are", ""], ["دەستت خۆش", "well done; thank you", ""],
                                                  ["ماندوو نەبیت", "thanks for your effort", ""], ["قەیناکە", "no problem", ""]]),
            T("ئیدیۆم", "Idioms", [["لەسەر چاو", "gladly (lit. on my eyes)", ""], ["چاوت ڕوون", "congratulations (lit. may your eyes be bright)", ""],
                                  ["دڵم تەنگە", "I feel low (lit. my heart is narrow)", ""], ["لە دڵەوە", "from the heart; sincerely", ""]]),
            N("لەسەر چاو", "کاتێک کەسێک داوای شتێکت لێ دەکات، دەڵێیت «لەسەر چاو»: واتە بە خۆشییەوە دەیکەم.",
              "When someone asks you for something you can say لەسەر چاو: 'gladly, with pleasure'."),
        ],
        "practice": [["فەرموو", "please"], ["قەیناکە", "no problem"], ["دەستت", "(your) hand", "___ خۆش!"], ["چاوت", "your eyes", "___ ڕوون!"], ["بەخێر", "welcome", "___ بێیت!"]],
    },
    {
        "id": "s_dialogue", "icon": "forum", "unit": "everyday",
        "title": "گفتوگۆ: ناسین", "titleEn": "Conversation: meeting someone",
        "cards": [
            S("— سڵاو، چۆنی؟", "— Hello, how are you?"),
            S("— سوپاس، باشم. تۆ چۆنی؟", "— Thanks, I'm fine. How are you?"),
            S("— منیش باشم. ناوت چییە؟", "— I'm fine too. What's your name?"),
            S("— ناوم شیلانە. خەڵکی سلێمانیم.", "— My name is Shilan. I'm from Slemani."),
            S("— زۆر خۆشحاڵم بە ناسینت.", "— Very pleased to meet you."),
        ],
        "practice": [["سڵاو", "hello"], ["باشم", "I'm fine", "سوپاس، ___."], ["ناوم", "my name", "___ شیلانە."], ["خۆشحاڵم", "I'm glad", "زۆر ___ بە ناسینت."], ["چۆنی", "how are you", "سڵاو، ___؟"]],
    },
    {
        "id": "s_review_2", "icon": "emoji_events", "unit": "everyday",
        "title": "تاقیکردنەوەی گەورە", "titleEn": "Big review", "review": True,
        "cards": [N("هەموو شت پێکەوە", "ئەم جارە وشەکان بە پێی واتاکەیان بنووسە.", "Spell each word from its meaning.")],
        "practice": [["دەخوێنم", "I read"], ["چووم", "I went"], ["گەورەتر", "bigger"], ["کتێبەکان", "the books"], ["نازانم", "I don't know"],
                     ["خوشک", "sister"], ["سبەی", "tomorrow"], ["وەرە", "come!"]],
    },
]

# -------------------------------------------------------------- Kurmanji ----

KURMANJI_2 = [
    # ---- nouns
    {
        "id": "k_gender", "icon": "label", "unit": "nouns",
        "title": "Navdêr: nêr û mê", "titleEn": "Nouns: masculine and feminine",
        "cards": [
            N("Zayend", "Di Kurmancî de her navdêr nêr an mê ye. Ev yek bandorê li qertafan dike.",
              "Every Kurmanji noun is masculine or feminine, and this changes its endings."),
            T("Nêr û mê", "Some masculine and feminine nouns", [["bav", "father", "nêr (m)"], ["dar", "tree", "mê (f)"], ["mal", "house", "mê (f)"],
                                                             ["kur", "boy", "nêr (m)"], ["keç", "girl", "mê (f)"], ["nan", "bread", "nêr (m)"]]),
            T("-ek = a", "-ek makes a noun indefinite", [["pirtûk", "pirtûkek", "a book"], ["mal", "malek", "a house"], ["sêv", "sêvek", "an apple"]]),
            N("Bê 'the'", "Kurmancî ji bo «the» tiştekî cuda nanivîse: pirtûk = the book an book.",
              "Kurmanji has no word for 'the': pirtûk means 'the book' or just 'book'."),
        ],
        "practice": [["pirtûkek", "a book", "___ li ser masê ye."], ["malek", "a house"], ["sêvek", "an apple", "Min ___ xwar."], ["keç", "girl"], ["bav", "father"]],
    },
    {
        "id": "k_ezafe", "icon": "link", "unit": "nouns",
        "title": "Ezafe: -ê, -a, -ên", "titleEn": "Joining words: -ê, -a, -ên",
        "cards": [
            N("Ezafe", "Navdêr bi peyva li pey xwe ve bi qertafekê tê girêdan: -ê (nêr), -a (mê), -ên (pirjimar).",
              "A noun is linked to the word after it with an ending: -ê (masculine), -a (feminine), -ên (plural)."),
            T("Ezafe", "Examples", [["bavê min", "my father", "-ê"], ["mala min", "my house", "-a"], ["hevalên min", "my friends", "-ên"]]),
            T("Bi rengdêr", "With adjectives", [["kurê baş", "the good boy", ""], ["mala mezin", "the big house", ""], ["pirtûkên nû", "the new books", ""]]),
            N("Piştî dengdêrê", "Piştî dengdêrê: -yê, -ya, -yên: zarokên min, deriyê malê.", "After a vowel the endings take a y: -yê, -ya, -yên (deriyê malê = the door of the house)."),
        ],
        "practice": [["bavê", "father (of)", "___ min"], ["mala", "house (of)", "___ min"], ["hevalên", "friends (of)", "___ min"], ["kurê", "boy (of)", "___ baş"], ["navê", "name (of)", "___ te çi ye?"]],
    },
    {
        "id": "k_plural", "icon": "filter_none", "unit": "nouns",
        "title": "Pirjimar", "titleEn": "Plurals",
        "cards": [
            N("Pirjimar", "Navdêr bi tena serê xwe di pirjimarê de nayê guhertin: zarok = child / children. Lê qertaf diguherin.",
              "On its own a noun looks the same in the plural: zarok = child or children. Its endings change instead."),
            T("-an", "-an: the plural with prepositions and objects", [["ji zarokan", "from the children", ""], ["bi hevalan re", "with friends", ""], ["sêvan", "apples (object)", ""]]),
            T("-ên", "-ên: plural + another word", [["zarokên baş", "good children", ""], ["hevalên min", "my friends", ""]]),
            N("Hejmar", "Piştî hejmarê navdêr wek xwe dimîne: sê pirtûk, pênc zarok.", "After a number the noun stays as it is: sê pirtûk (three books)."),
        ],
        "practice": [["zarokan", "the children", "ji ___"], ["hevalan", "friends", "bi ___ re"], ["zarokên", "children (of)", "___ baş"], ["sêvan", "apples", "Ez ___ dixwim."]],
    },
    {
        "id": "k_numbers", "icon": "pin", "unit": "nouns",
        "title": "Hejmar", "titleEn": "Numbers",
        "cards": [
            T("1 heta 5", "One to five", [["1", "yek", ""], ["2", "du", ""], ["3", "sê", ""], ["4", "çar", ""], ["5", "pênc", ""]]),
            T("6 heta 10", "Six to ten", [["6", "şeş", ""], ["7", "heft", ""], ["8", "heşt", ""], ["9", "neh", ""], ["10", "deh", ""]]),
            T("Bêtir", "Tens and more", [["20", "bîst", ""], ["100", "sed", ""], ["1000", "hezar", ""]]),
            N("Hejmarên tevlihev", "Hejmar bi «û» tên girêdan: bîst û yek (21), sed û pênc (105).", "Numbers are joined with û (and): bîst û yek = 21."),
        ],
        "practice": [["yek", "one"], ["sê", "three"], ["çar", "four"], ["pênc", "five"], ["heft", "seven"], ["deh", "ten"], ["bîst", "twenty"], ["hezar", "thousand"]],
    },
    {
        "id": "k_colors", "icon": "palette", "unit": "nouns",
        "title": "Reng", "titleEn": "Colours",
        "cards": [
            T("Reng", "Colours", [["sor", "red", ""], ["zer", "yellow", ""], ["kesk", "green", ""], ["şîn", "blue", ""], ["spî", "white", ""], ["reş", "black", ""]]),
            N("Ala Kurdistanê", "Ala Kurdistanê sor, spî û kesk e; li navê rojeke zer heye.", "The flag of Kurdistan is red, white and green with a yellow sun in the middle."),
            S("Ezman şîn e.", "The sky is blue."),
            S("Gul sor e.", "The rose is red."),
        ],
        "practice": [["sor", "red", "Gul ___ e."], ["şîn", "blue", "Ezman ___ e."], ["kesk", "green"], ["zer", "yellow"], ["spî", "white", "Berf ___ ye."], ["reş", "black"]],
    },
    {
        "id": "k_family", "icon": "family_restroom", "unit": "nouns",
        "title": "Malbat", "titleEn": "Family",
        "cards": [
            T("Malbat", "The family", [["dayik", "mother", ""], ["bav", "father", ""], ["bira", "brother", ""], ["xwişk", "sister", ""], ["kur", "son; boy", ""], ["keç", "daughter; girl", ""]]),
            T("Mezin", "Grandparents and more", [["bapîr", "grandfather", ""], ["dapîr", "grandmother", ""], ["ap", "uncle (father's side)", ""], ["xal", "uncle (mother's side)", ""]]),
            S("Ev dayika min e.", "This is my mother."),
            S("Du birayên min hene.", "I have two brothers."),
        ],
        "practice": [["dayik", "mother"], ["bav", "father"], ["bira", "brother"], ["xwişk", "sister"], ["keç", "daughter"], ["bapîr", "grandfather"], ["dapîr", "grandmother"]],
    },
    {
        "id": "k_days", "icon": "calendar_month", "unit": "nouns",
        "title": "Rojên hefteyê", "titleEn": "Days of the week",
        "cards": [
            T("Hefte", "The week", [["Duşem", "Monday", ""], ["Sêşem", "Tuesday", ""], ["Çarşem", "Wednesday", ""], ["Pêncşem", "Thursday", ""],
                                   ["În", "Friday", ""], ["Şemî", "Saturday", ""], ["Yekşem", "Sunday", ""]]),
            T("Dem", "Time words", [["îro", "today", ""], ["duh", "yesterday", ""], ["sibê", "tomorrow", ""], ["niha", "now", ""]]),
            S("Îro În e.", "Today is Friday."),
        ],
        "practice": [["duşem", "Monday"], ["în", "Friday"], ["îro", "today", "___ În e."], ["sibê", "tomorrow", "Em ___ hev dibînin."], ["duh", "yesterday"], ["niha", "now"]],
    },
    # ---- pronouns and "to be"
    {
        "id": "k_pronouns", "icon": "people", "unit": "pronouns",
        "title": "Cînav", "titleEn": "Personal pronouns",
        "cards": [
            T("Cînavên kesane", "I, you, he/she, we, you (pl.), they",
              [["ez", "I", "min"], ["tu", "you", "te"], ["ew", "he; she", "wî / wê"], ["em", "we", "me"], ["hûn", "you (pl.)", "we"], ["ew", "they", "wan"]],
              ["", "", "oblique"]),
            N("Du teşe", "Her cînavek du teşeyên wê hene: ez / min, tu / te. Teşeya duyem piştî daçekan û di dema borî de tê bikaranîn.",
              "Each pronoun has two forms: ez / min, tu / te. The second is used after prepositions and in the past tense."),
            T("Ev û ew", "This and that", [["ev", "this; these", ""], ["ew", "that; those", ""]]),
        ],
        "practice": [["ez", "I"], ["tu", "you"], ["em", "we"], ["hûn", "you (pl.)"], ["min", "me", "Bi ___ re were."], ["ev", "this", "___ pirtûk e."]],
    },
    {
        "id": "k_to_be", "icon": "badge", "unit": "pronouns",
        "title": "Bûn: im, î, e", "titleEn": "To be: I am, you are",
        "cards": [
            N("Lêkera bûnê", "«Bûn» li dawiya hevokê wek peyveke kurt tê: Ez Kurd im.", "'To be' comes as a short word at the end of the sentence: Ez Kurd im."),
            T("Kurd im", "I am Kurdish, you are…", [["ez", "Kurd im", "I am Kurdish"], ["tu", "Kurd î", "you are"], ["ew", "Kurd e", "he/she is"],
                                                 ["em", "Kurd in", "we are"], ["hûn", "Kurd in", "you are"], ["ew", "Kurd in", "they are"]]),
            N("Piştî dengdêrê", "Piştî dengdêrê: me, yî, ye, ne: Ez mamoste me, tu mamoste yî, ew mamoste ye.",
              "After a vowel: me, yî, ye, ne. Ez mamoste me (I am a teacher), Ew mamoste ye."),
            S("Ez xwendekar im.", "I am a student."),
        ],
        "practice": [["im", "am", "Ez Kurd ___."], ["e", "is", "Ew Kurd ___."], ["in", "are", "Em Kurd ___."], ["ye", "is", "Ew mamoste ___."], ["xwendekar", "student", "Ez ___ im."]],
    },
    {
        "id": "k_possessive", "icon": "back_hand", "unit": "pronouns",
        "title": "Ya min: pirtûka min", "titleEn": "My, your",
        "cards": [
            N("Xwedîtî", "Ji bo «my» ezafe û cînava duyem tên bikaranîn: pirtûka min (my book).", "'My' = ezafe + the oblique pronoun: pirtûka min (my book)."),
            T("Pirtûka …", "The book of…", [["pirtûka min", "my book", ""], ["pirtûka te", "your book", ""], ["pirtûka wî / wê", "his / her book", ""],
                                           ["pirtûka me", "our book", ""], ["pirtûka we", "your (pl.) book", ""], ["pirtûka wan", "their book", ""]]),
            S("Navê te çi ye? Navê min Rojîn e.", "What is your name? My name is Rojîn."),
        ],
        "practice": [["navê", "name (of)", "___ min Rojîn e."], ["te", "your", "Navê ___ çi ye?"], ["min", "my", "Ev mala ___ ye."], ["wan", "their", "pirtûka ___"]],
    },
    # ---- adjectives
    {
        "id": "k_adjectives", "icon": "auto_awesome", "unit": "adjectives",
        "title": "Rengdêr", "titleEn": "Adjectives",
        "cards": [
            N("Rengdêr piştî navdêrê", "Rengdêr piştî navdêrê tê, bi ezafeyê: mala mezin, kurê baş.", "The adjective follows the noun, linked by ezafe: mala mezin (the big house)."),
            T("Dij", "Opposites", [["mezin", "big", "biçûk small"], ["nû", "new", "kevn old"], ["germ", "hot", "sar cold"],
                                  ["dirêj", "long", "kurt short"], ["xweş", "nice", "nexweş ill; unpleasant"], ["baş", "good", "xirab bad"]]),
            T("Mînak", "Examples", [["ava sar", "cold water", ""], ["pirtûka nû", "the new book", ""], ["bajarê mezin", "the big city", ""]]),
        ],
        "practice": [["mezin", "big", "mala ___"], ["biçûk", "small"], ["sar", "cold", "ava ___"], ["germ", "hot"], ["nû", "new", "pirtûka ___"], ["xweş", "nice"]],
    },
    {
        "id": "k_compare", "icon": "leaderboard", "unit": "adjectives",
        "title": "-tir û herî", "titleEn": "Bigger and biggest",
        "cards": [
            T("Berhevdan", "-tir = -er; herî = most", [["mezin", "mezintir", "herî mezin"], ["baş", "baştir", "herî baş"], ["xweş", "xweştir", "herî xweş"]], ["big", "bigger", "biggest"]),
            N("Ji … -tir", "Ji bo berhevdanê «ji» tê bikaranîn: Hewlêr ji Dihokê mezintir e.", "Use ji (than): Hewlêr ji Dihokê mezintir e (Erbil is bigger than Duhok)."),
            S("Ev bajarê herî xweş e.", "This is the nicest city."),
        ],
        "practice": [["mezintir", "bigger", "Hewlêr ji Dihokê ___ e."], ["baştir", "better"], ["xweştir", "nicer"], ["herî", "most", "bajarê ___ xweş"]],
    },
    # ---- verbs
    {
        "id": "k_present", "icon": "directions_run", "unit": "verbs",
        "title": "Dema niha: dixwînim", "titleEn": "Present tense: I read",
        "cards": [
            N("di + reh + qertaf", "Dema niha bi «di» dest pê dike: di + xwîn + im = dixwînim.", "The present starts with di: di + xwîn (read) + im (I) = dixwînim (I read)."),
            T("Xwendin", "To read", [["ez", "dixwînim", "I read"], ["tu", "dixwînî", "you read"], ["ew", "dixwîne", "he/she reads"],
                                    ["em", "dixwînin", "we read"], ["hûn", "dixwînin", "you read"], ["ew", "dixwînin", "they read"]]),
            T("Lêkerên gelemperî", "Common verbs (I …)", [["diçim", "I go", "çûn"], ["têm", "I come", "hatin"], ["dikim", "I do", "kirin"],
                                                         ["dixwim", "I eat", "xwarin"], ["dibînim", "I see", "dîtin"], ["dinivîsim", "I write", "nivîsîn"]]),
            S("Ez Kurdî dixwînim.", "I am learning (reading) Kurdish."),
        ],
        "practice": [["dixwînim", "I read", "Ez Kurdî ___."], ["diçim", "I go", "Ez ___ dibistanê."], ["têm", "I come", "Ez sibê ___."],
                     ["dinivîsim", "I write", "Ez nameyê ___."], ["dibînim", "I see", "Ez çiyê ___."], ["dixwin", "we eat", "Em nan ___."]],
    },
    {
        "id": "k_negative", "icon": "do_not_disturb_on", "unit": "verbs",
        "title": "Na û ne", "titleEn": "Saying no",
        "cards": [
            N("Neyînî", "Di dema niha de «di» dibe «na»: diçim → naçim.", "In the present, di becomes na: diçim (I go) → naçim (I don't go)."),
            T("Na-", "Present negative", [["dizanim", "nizanim", "I don't know (irregular)"], ["diçim", "naçim", "I don't go"], ["dixwim", "naxwim", "I don't eat"]]),
            N("Ne-", "Di dema borî de «ne» tê pêşiyê: çûm → neçûm.", "In the past, ne comes first: çûm (I went) → neçûm (I didn't go)."),
            P("Erê an na?", "Yes or no?", "erê", "yes", "na", "no"),
        ],
        "practice": [["nizanim", "I don't know", "Bibore, ___."], ["naçim", "I don't go", "Îro ___."], ["neçûm", "I didn't go", "Duh ___."], ["erê", "yes"], ["belê", "yes (polite)"]],
    },
    {
        "id": "k_past", "icon": "history", "unit": "verbs",
        "title": "Dema borî: çûm, hatim", "titleEn": "Past tense: I went, I came",
        "cards": [
            N("Lêkerên negerguhêz", "Bi lêkerên wek çûn û hatin, qertafa kesê li pey koka borî tê.", "With verbs like go and come, the person ending follows the past stem."),
            T("Çûn", "To go", [["ez", "çûm", "I went"], ["tu", "çûyî", "you went"], ["ew", "çû", "he/she went"], ["em", "çûn", "we went"], ["hûn", "çûn", "you went"], ["ew", "çûn", "they went"]]),
            T("Hatin", "To come", [["hatim", "I came", ""], ["hatî", "you came", ""], ["hat", "he/she came", ""], ["hatin", "we/they came", ""]]),
            S("Duh ez çûm Hewlêrê.", "Yesterday I went to Erbil."),
        ],
        "practice": [["çûm", "I went", "Duh ez ___ bazarê."], ["hatim", "I came", "Ez ___."], ["çû", "he went", "Ew ___."], ["hat", "she came", "Ew ___."], ["çûn", "we went", "Em ___ çiyê."]],
    },
    {
        "id": "k_ergative", "icon": "restaurant", "unit": "verbs",
        "title": "Min xwar: dema borî ya gerguhêz", "titleEn": "Past of 'eat, see': min xwar",
        "cards": [
            N("Ergatîv", "Bi lêkerên wek xwarin, dîtin û kirin, di dema borî de kirde bi teşeya duyem tê: min, te, wî…",
              "With verbs like eat, see and do, the past tense uses the second pronoun form: min, te, wî…"),
            T("Xwarin", "To eat, in the past", [["min xwar", "I ate", ""], ["te xwar", "you ate", ""], ["wî / wê xwar", "he / she ate", ""], ["me xwar", "we ate", ""], ["wan xwar", "they ate", ""]]),
            T("Mînak", "Examples", [["Min nan xwar.", "I ate bread.", ""], ["Te çi dît?", "What did you see?", ""], ["Me kar kir.", "We did the work.", ""]]),
        ],
        "practice": [["min", "I (past)", "___ nan xwar."], ["xwar", "ate", "Min nan ___."], ["dît", "saw", "Te çi ___?"], ["kir", "did", "Me kar ___."], ["wan", "they (past)", "___ xwar."]],
    },
    {
        "id": "k_future", "icon": "update", "unit": "verbs",
        "title": "Dema bê: ez ê biçim", "titleEn": "Future: I will go",
        "cards": [
            N("ê + bi-", "Dema bê bi «ê» û lêkera bi «bi» çêdibe: ez ê biçim (I will go).", "The future = ê + the verb with bi-: ez ê biçim (I will go)."),
            T("Çûn", "To go, future", [["ez ê biçim", "I will go", ""], ["tu yê biçî", "you will go", ""], ["ew ê biçe", "he/she will go", ""], ["em ê biçin", "we will go", ""]]),
            T("Dixwazim", "I want to…", [["Ez dixwazim biçim.", "I want to go.", ""], ["Ez dikarim binivîsim.", "I can write.", ""]]),
        ],
        "practice": [["biçim", "(that I) go", "Ez ê ___."], ["dixwazim", "I want", "Ez ___ biçim."], ["dikarim", "I can", "Ez ___ binivîsim."], ["binivîsim", "(that I) write", "Ez dikarim ___."]],
    },
    {
        "id": "k_imperative", "icon": "campaign", "unit": "verbs",
        "title": "Fermanî: were!", "titleEn": "Commands: come! go!",
        "cards": [
            N("Fermanî", "Fermanî bi «bi» û «-e» çêdibe: bixwîne! Ji bo bêtir kesan: bixwînin!", "Commands: bi- + stem + -e: bixwîne! (read!). Plural: bixwînin!"),
            T("Fermanên gelemperî", "Everyday commands", [["were!", "come!", ""], ["here!", "go!", ""], ["rûne!", "sit down!", ""], ["binêre!", "look!", ""], ["binivîse!", "write!", ""]]),
            N("Me-", "Ji bo «neke!» «me-» tê bikaranîn: meçe! meke! metirse!", "For 'don't', use me-: meçe! (don't go!), metirse! (don't be afraid!)"),
        ],
        "practice": [["were", "come!", "___ vir!"], ["here", "go!"], ["rûne", "sit down!", "Kerem bike, ___."], ["binivîse", "write!"], ["metirse", "don't be afraid!"]],
    },
    # ---- sentences
    {
        "id": "k_questions", "icon": "help", "unit": "sentences",
        "title": "Pirs", "titleEn": "Asking questions",
        "cards": [
            T("Peyvên pirsê", "Question words", [["çi", "what", ""], ["kî", "who", ""], ["kengî", "when", ""], ["li ku", "where", ""], ["çima", "why", ""], ["çawa", "how", ""], ["çend", "how many", ""]]),
            S("Navê te çi ye?", "What is your name?"),
            S("Tu ji ku yî?", "Where are you from?"),
            S("Tu çend salî yî?", "How old are you?"),
        ],
        "practice": [["çi", "what", "Ev ___ ye?"], ["kî", "who", "Ew ___ ye?"], ["kengî", "when", "Tu ___ têyî?"], ["çima", "why", "___ tu naxwî?"], ["çawa", "how", "Tu ___ yî?"], ["çend", "how many", "Tu ___ salî yî?"]],
    },
    {
        "id": "k_prepositions", "icon": "place", "unit": "sentences",
        "title": "Li, ji, bi", "titleEn": "In, from, with: prepositions",
        "cards": [
            T("Daçek", "Prepositions", [["li", "at; in", ""], ["ji", "from", ""], ["bi", "with; by", ""], ["bo", "for", ""], ["li ser", "on", ""], ["li bin", "under", ""]]),
            T("Du beş", "Two-part prepositions", [["di malê de", "in the house", ""], ["bi min re", "with me", ""], ["ji bo te", "for you", ""]]),
            S("Pirtûk li ser masê ye.", "The book is on the table."),
            S("Ez bi hevalê xwe re diçim.", "I'm going with my friend."),
        ],
        "practice": [["li", "at", "Ez ___ malê me."], ["ji", "from", "Ez ___ Amedê me."], ["ser", "on", "Pirtûk li ___ masê ye."], ["bin", "under", "Pisîk li ___ masê ye."]],
    },
    # ---- everyday Kurdish
    {
        "id": "k_idioms", "icon": "emoji_objects", "unit": "everyday",
        "title": "Biwêj û gotinên xweş", "titleEn": "Idioms and set phrases",
        "cards": [
            T("Gotinên xweş", "Kind everyday phrases", [["bi xêr hatî", "welcome", ""], ["kerem bike", "please; here you are", ""], ["destê te xweş", "well done; thank you", ""],
                                                       ["ne xem e", "no problem", ""], ["şeva te bi xêr", "good night", ""]]),
            T("Biwêj", "Idioms", [["ser çavan", "gladly (lit. on the eyes)", ""], ["çavê te ronî", "congratulations (lit. may your eyes be bright)", ""],
                                 ["dilê min teng e", "I feel low (lit. my heart is narrow)", ""], ["ji dil", "from the heart; sincerely", ""]]),
            N("Ser çavan", "Dema yek tiştekî ji te dixwaze, tu dikarî bibêjî «ser çavan»: bi kêfxweşî.", "When someone asks you for something you can say ser çavan: 'gladly'."),
        ],
        "practice": [["kerem", "please", "___ bike."], ["xêr", "good", "Bi ___ hatî!"], ["destê", "(your) hand", "___ te xweş!"], ["çavan", "eyes", "Ser ___!"], ["xem", "worry", "Ne ___ e."]],
    },
    {
        "id": "k_dialogue", "icon": "forum", "unit": "everyday",
        "title": "Axaftin: nasîn", "titleEn": "Conversation: meeting someone",
        "cards": [
            S("— Silav, tu çawa yî?", "— Hello, how are you?"),
            S("— Spas, ez baş im. Tu çawa yî?", "— Thanks, I'm fine. How are you?"),
            S("— Ez jî baş im. Navê te çi ye?", "— I'm fine too. What's your name?"),
            S("— Navê min Rojîn e. Ez ji Amedê me.", "— My name is Rojîn. I'm from Amed."),
            S("— Ez kêfxweş bûm.", "— Pleased to meet you."),
        ],
        "practice": [["silav", "hello"], ["baş", "fine; good", "Ez ___ im."], ["navê", "name (of)", "___ min Rojîn e."], ["kêfxweş", "pleased", "Ez ___ bûm."], ["çawa", "how", "Tu ___ yî?"]],
    },
    {
        "id": "k_review_2", "icon": "emoji_events", "unit": "everyday",
        "title": "Ceribandina mezin", "titleEn": "Big review", "review": True,
        "cards": [N("Hemû bi hev re", "Vê carê her peyvê li gor wateya wê binivîse.", "Spell each word from its meaning.")],
        "practice": [["dixwînim", "I read"], ["çûm", "I went"], ["mezintir", "bigger"], ["nizanim", "I don't know"], ["xwişk", "sister"], ["sibê", "tomorrow"], ["were", "come!"], ["hevalên", "friends (of)"]],
    },
]

UNITS = {
    "letters": ("پیتەکان", "Tîp", "Letters"),
    "reading": ("خوێندن و نووسین", "Xwendin û nivîsîn", "Reading and writing"),
    "nouns": ("وشە و ناو", "Peyv û navdêr", "Words and nouns"),
    "pronouns": ("جێناو و بوون", "Cînav û bûn", "Pronouns and 'to be'"),
    "adjectives": ("ئاوەڵناو", "Rengdêr", "Adjectives"),
    "verbs": ("کردار", "Lêker", "Verbs"),
    "sentences": ("ڕستە", "Hevok", "Sentences"),
    "everyday": ("قسەی ڕۆژانە", "Axaftina rojane", "Everyday Kurdish"),
}
