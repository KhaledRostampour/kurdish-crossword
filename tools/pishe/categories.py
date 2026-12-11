"""The Pîşe categories: SOC groups of the O*NET careers, regrouped into families a young
person would recognise, each with Sorani and Kurmanji names, an English name and an icon."""

# (id, matching code prefixes, English, Sorani, Kurmanji, Material icon name, colour)
CATEGORIES = [
    ('it', ['15-12'], 'Computers & IT', 'کۆمپیوتەر و تەکنەلۆژیای زانیاری', 'Kompîtur û teknolojiya agahiyê', 'computer', 0xFF3B82F6),
    ('data', ['15-2'], 'Math, data & AI', 'بیرکاری، داتا و زیرەکی دەستکرد', 'Matematîk, dane û zekaya çêkirî', 'insights', 0xFF6366F1),
    ('engineering', ['17-2'], 'Engineering', 'ئەندازیاری', 'Endezyarî', 'engineering', 0xFF0EA5E9),
    ('eng_tech', ['17-3'], 'Drafting & engineering technicians', 'تەکنیکاری ئەندازیاری و نەخشەکێشان', 'Teknîsyenên endezyariyê û nexşekêşî', 'architecture', 0xFF0284C7),
    ('architecture', ['17-1'], 'Architecture & surveying', 'تەلارسازی و ڕووپێوی', 'Mîmarî û pîvana erdê', 'apartment', 0xFF7C3AED),
    ('medicine', ['29-12'], 'Medicine & surgery', 'پزیشکی و نەشتەرگەری', 'Bijîşkî û neştergerî', 'medical_services', 0xFFEF4444),
    ('health_pro', ['29-10', '29-11'], 'Health professions & therapy', 'پیشە تەندروستییەکان و چارەسەری', 'Pîşeyên tenduristiyê û dermankirin', 'healing', 0xFFF43F5E),
    ('health_tech', ['29-2', '29-9'], 'Health technicians', 'تەکنیکاری تەندروستی', 'Teknîsyenên tenduristiyê', 'biotech', 0xFFE11D48),
    ('care', ['31-'], 'Health & care support', 'یارمەتیدەری تەندروستی و چاودێری', 'Alîkariya tenduristî û lênêrînê', 'volunteer_activism', 0xFFFB7185),
    ('life_sci', ['19-1'], 'Life sciences', 'زانستەکانی ژیان', 'Zanistên jiyanê', 'eco', 0xFF16A34A),
    ('phys_sci', ['19-2'], 'Physical & earth sciences', 'زانستە سروشتییەکان و زەویناسی', 'Zanistên fizîkî û erdnasî', 'science', 0xFF059669),
    ('social_sci', ['19-3'], 'Social sciences & psychology', 'زانستە کۆمەڵایەتییەکان و دەروونناسی', 'Zanistên civakî û derûnnasî', 'psychology', 0xFF0D9488),
    ('sci_tech', ['19-4', '19-5'], 'Lab, science & safety technicians', 'تەکنیکاری تاقیگە، زانست و سەلامەتی', 'Teknîsyenên laboratuwar, zanist û ewlehiyê', 'science_outlined', 0xFF14B8A6),
    ('management', ['11-1', '11-3'], 'Management & leadership', 'بەڕێوەبردن و سەرکردایەتی', 'Rêveberî û serokatî', 'leaderboard', 0xFF9333EA),
    ('managers', ['11-9'], 'Sector & project managers', 'بەڕێوەبەری کەرت و پڕۆژە', 'Rêveberên sektor û projeyan', 'account_tree', 0xFFA855F7),
    ('business', ['13-1'], 'Business, HR & operations', 'بازرگانی، سەرچاوە مرۆییەکان و کارگێڕی', 'Karsazî, çavkaniyên mirovî û kargêrî', 'business_center', 0xFF8B5CF6),
    ('finance', ['13-2'], 'Finance, banking & accounting', 'دارایی، بانک و ژمێریاری', 'Darayî, bank û hesabdarî', 'account_balance', 0xFF10B981),
    ('marketing', ['11-2', '41-3', '41-4', '41-9'], 'Marketing & sales', 'بازاڕگەری و فرۆشتن', 'Bazarkirin û firotin', 'campaign', 0xFFF59E0B),
    ('retail', ['41-1', '41-2'], 'Shops & retail', 'دوکان و فرۆشتنی ڕاستەوخۆ', 'Dikan û firotina rasterast', 'storefront', 0xFFFBBF24),
    ('law', ['23-'], 'Law & justice', 'یاسا و دادوەری', 'Qanûn û dadwerî', 'gavel', 0xFF78716C),
    ('social', ['21-'], 'Social work & community', 'کاری کۆمەڵایەتی و کۆمەڵگە', 'Karê civakî û civak', 'diversity_3', 0xFFEC4899),
    ('univ', ['25-1'], 'University teaching', 'مامۆستای زانکۆ', 'Mamostetiya zanîngehê', 'school', 0xFF2563EB),
    ('teaching', ['25-2', '25-3', '25-4', '25-9'], 'Teaching, libraries & museums', 'مامۆستایەتی، کتێبخانە و مۆزەخانە', 'Mamostetî, pirtûkxane û mûze', 'menu_book', 0xFF1D4ED8),
    ('design', ['27-1'], 'Art & design', 'هونەر و دیزاین', 'Huner û dîzayn', 'palette', 0xFFD946EF),
    ('performing', ['27-2'], 'Performing arts & sport', 'هونەری نمایش و وەرزش', 'Hunerên pêşandanê û werziş', 'theater_comedy', 0xFFC026D3),
    ('media', ['27-3'], 'Media, writing & languages', 'میدیا، نووسین و زمان', 'Medya, nivîsandin û ziman', 'record_voice_over', 0xFFDB2777),
    ('media_tech', ['27-4'], 'Photo, video & sound', 'وێنە، ڤیدیۆ و دەنگ', 'Wêne, vîdyo û deng', 'videocam', 0xFFBE185D),
    ('protective', ['33-'], 'Safety, security & firefighting', 'سەلامەتی، ئاسایش و ئاگرکوژێنەوە', 'Ewlehî, asayîş û agirvemirandin', 'local_fire_department', 0xFFDC2626),
    ('food', ['35-'], 'Food & hospitality', 'خواردن و میوانداری', 'Xwarin û mêvandarî', 'restaurant', 0xFFEA580C),
    ('grounds', ['37-'], 'Cleaning, gardening & landscaping', 'پاککردنەوە، باخچەوانی و دیمەنسازی', 'Paqijkirin, baxçevanî û dîmensazî', 'yard', 0xFF65A30D),
    ('personal', ['39-'], 'Personal care, beauty & tourism', 'چاودێری کەسی، جوانکاری و گەشتیاری', 'Lênêrîna kesane, bedewî û geştiyarî', 'spa', 0xFFF472B6),
    ('office', ['43-1', '43-2', '43-3', '43-4'], 'Office & customer service', 'کاری ئۆفیس و خزمەتگوزاری کڕیار', 'Karê ofîsê û xizmeta xerîdaran', 'support_agent', 0xFF64748B),
    ('admin', ['43-5', '43-6', '43-9'], 'Admin, records & dispatch', 'کارگێڕی، تۆمار و ناردن', 'Kargêrî, tomar û şandin', 'inventory', 0xFF475569),
    ('farming', ['45-'], 'Farming, fishing & forestry', 'کشتوکاڵ، ماسیگرتن و دارستان', 'Çandinî, masîgirtin û daristan', 'agriculture', 0xFF4D7C0F),
    ('construction', ['47-1', '47-2'], 'Construction trades', 'پیشەکانی بیناسازی', 'Pîşeyên avahîsaziyê', 'construction', 0xFFCA8A04),
    ('build_special', ['47-3', '47-4'], 'Building helpers & special trades', 'یارمەتیدەر و پیشە تایبەتەکانی بیناسازی', 'Alîkar û pîşeyên taybet ên avahîsaziyê', 'handyman', 0xFFA16207),
    ('mining', ['47-5'], 'Mining, oil & gas', 'کانزا، نەوت و گاز', 'Maden, petrol û gaz', 'oil_barrel', 0xFF57534E),
    ('electronics', ['49-1', '49-2'], 'Electronics & telecom repair', 'چاککردنەوەی ئەلیکترۆنی و پەیوەندی', 'Tamîra elektronîk û telekomê', 'settings_input_antenna', 0xFF0891B2),
    ('mechanics', ['49-3'], 'Vehicle & machine mechanics', 'میکانیکی ئۆتۆمبێل و ئامێر', 'Mekanîka erebe û makîneyan', 'car_repair', 0xFF0F766E),
    ('maintenance', ['49-9'], 'Installation & maintenance', 'دامەزراندن و چاککردنەوە', 'Sazkirin û lênêrîna teknîkî', 'build', 0xFF155E75),
    ('assembly', ['51-1', '51-2', '51-3'], 'Assembly & food production', 'کۆکردنەوەی بەرهەم و بەرهەمهێنانی خواردن', 'Civandina berheman û hilberîna xwarinê', 'precision_manufacturing', 0xFF6D28D9),
    ('metal', ['51-4'], 'Metal, machining & welding', 'کانزا، ئامێرکاری و جۆشدان', 'Metal, makînekarî û qeynakkirin', 'hardware', 0xFF52525B),
    ('textile', ['51-5', '51-6'], 'Printing, textiles & sewing', 'چاپ، چنین و دروومان', 'Çap, tevn û dirûtin', 'checkroom', 0xFFBE123C),
    ('wood', ['51-7'], 'Woodworking & furniture', 'دارتاشی و کەلوپەلی ماڵ', 'Darkarî û mobîlya', 'chair', 0xFF92400E),
    ('plant', ['51-8'], 'Power, water & plant operators', 'کارەبا، ئاو و بەڕێوەبردنی وێستگە', 'Elektrîk, av û xebitandina santralan', 'bolt', 0xFFEAB308),
    ('production', ['51-9'], 'Production & quality control', 'بەرهەمهێنان و کۆنترۆڵی جۆری', 'Hilberîn û kontrola kalîteyê', 'factory', 0xFF7E22CE),
    ('aviation', ['53-1', '53-2'], 'Aviation & transport supervision', 'فڕۆکەوانی و سەرپەرشتی گواستنەوە', 'Firokevanî û çavdêriya veguhestinê', 'flight', 0xFF0369A1),
    ('driving', ['53-3'], 'Driving & road transport', 'شۆفێری و گواستنەوەی ڕێگاوبان', 'Ajotin û veguhestina rêyan', 'local_shipping', 0xFF1E40AF),
    ('sea_rail', ['53-4', '53-5'], 'Rail, ships & ports', 'شەمەندەفەر، کەشتی و بەندەر', 'Trên, keştî û bender', 'directions_boat', 0xFF1E3A8A),
    ('logistics', ['53-6', '53-7'], 'Warehouses & moving goods', 'کۆگا و گواستنەوەی کاڵا', 'Embar û veguhestina kelûpelan', 'forklift', 0xFF334155),
]


def category_for(code):
    best = None
    for c in CATEGORIES:
        for p in c[1]:
            if code.startswith(p) and (best is None or len(p) > best[0]):
                best = (len(p), c[0])
    if best is None:
        raise SystemExit('no category for ' + code)
    return best[1]
