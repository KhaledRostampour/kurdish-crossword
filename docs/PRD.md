# Master Blueprint & Product Requirements Document (PRD)

## Part 1 of 4: Product Vision, Brand Identity, Business Model & Cultural Content Strategy

*(Blueprint Roadmap: **Part 1** covers Product Vision, Naming, Business Model, Monetization & Cultural Architecture | **Part 2** covers 1:1 UI/UX Screen Specifications, Gameplay Mechanics, Dual-Script RTL/LTR Rules & Audio/Animation Design | **Part 3** covers Flutter Architecture, Zero-Backend Tech Stack, Data Schemas, Kurdish Dictionary & Crossword Generator Engine, and Direct Ad Slot Engine | **Part 4** covers Policy/QA Edge Cases, Launch Strategy & Ready-to-Use Claude/AI Build Prompts.)*

---

## 1. Executive Product Overview

### 1.1 Product Definition

This product is a cross-platform mobile word-connect crossword game built in **Flutter** (iOS & Android), modeled directly on the proven gameplay loop, visual polish, and progression mechanics of *Words of Wonders: Crossword* (`com.fugo.wow`), reimagined from the ground up for the **Kurdish language and heritage**.

Unlike simple translations of Western word games, the application operates as a **dual-dialect, dual-script native experience**:

* **Sorani Mode (Central Kurdish / کوردیی ناوەندی):** Full Right-to-Left (RTL) interface, adapted Arabic script orthography, native Sorani UI copy, and a dedicated Sorani crossword dictionary.
* **Kurmanji Mode (Northern Kurdish / Kurmancî):** Full Left-to-Right (LTR) interface, 31-letter Hawar Latin script (`a-z` plus `ç, ê, î, ş, û`), native Kurmanji UI copy, and a dedicated Kurmanji crossword dictionary.

When a player selects Sorani or Kurmanji at launch (or switches dialects inside Settings), **100% of the application transforms**—including menus, tutorial tooltips, buttons, crossword grids, letter wheels, bonus-word dictionaries, store screens, cultural descriptions, and sponsor prompts.

### 1.2 Core Value Proposition

1. **For Kurdish Players Worldwide (Homeland & Diaspora):** A relaxing, high-craft daily brain game in their mother tongue that celebrates Kurdish geography, history, literature, music, and cultural icons instead of generic foreign landmarks.
2. **For Younger Generations & Diaspora Learners:** Passive vocabulary reinforcement and spelling mastery in both Sorani and Kurmanji scripts without feeling like a classroom app.
3. **For Local & Diaspora Businesses:** A high-attention, brand-safe, culturally resonant native advertising channel directly inside a beloved Kurdish app—purchasable directly via WhatsApp or Email without complex ad-tech platforms.
4. **For the Product Owner (You):** High-margin, near-zero-backend economics combining automated AdMob + In-App Purchases (RevenueCat) with high-margin direct B2B sponsorship sales.

### 1.3 Key Architectural Differentiators vs. *Words of Wonders*

| Dimension | *Words of Wonders* (`com.fugo.wow`) | This Kurdish Game |
| --- | --- | --- |
| **Language & Script** | Single selected language per session (mostly LTR) | Native dual-dialect engine: **Sorani (RTL)** & **Kurmanji (LTR)** with independent progression states |
| **Visual Journey / Themes** | Global countries & monuments (Egypt, France, Japan, etc.) | **Greater Kurdistan & Kurdish Heritage**: Landscapes, cities, historical castles, poets, classic books, festivals, and cultural milestones across all four regions & diaspora |
| **Cultural Education Layer** | Short landmark title | Rich **Cultural Showcase Card** between phases & expandable info sheet explaining the place, person, book, or historical event |
| **Advertising Model** | Automated ad networks only (interstitials, banners, rewarded video) | **Hybrid Ad Model**: Google AdMob + **Direct-Sold Sponsor Placeholder Cards** ("Place Your Ad Here" with instant WhatsApp/Email contact) managed remotely via lightweight JSON |
| **Backend Footprint** | Heavy proprietary game servers, accounts, leaderboards, live-ops events | **Near-Zero Backend**: 100% offline-playable Flutter app, local state persistence, RevenueCat for IAP/Ad-Free entitlements, Firebase Remote Config (or static CDN JSON) for live sponsor banners |
| **Authentication** | Optional Facebook/Google/Apple login | **Zero Login Required**: Frictionless instant play; purchases restored seamlessly via Google Play / Apple App Store accounts through RevenueCat |

*(Note regarding `app images.zip`: The archive manifest shows 55 screenshots of `com.fugo.wow`, though individual image files inside a `.zip` cannot be visually rendered directly in this interface. Every screen and mechanic in this blueprint is mapped to the full `com.fugo.wow` architecture; if your screenshots include any specific custom layout tweak or specific screen order you want prioritized in Part 2, call it out before we proceed.)*

---

## 2. Brand Identity & Name Proposals

A strong name should work effortlessly across **Sorani**, **Kurmanji**, and **App Store/Play Store English search**, be short enough to look clean beneath an app icon, and evoke both **words** and **wonder/journey/Kurdistan**.

### Top Name Proposals

| Proposed Name | Sorani Script | Kurmanji Script | Literal Meaning & Vibe | Strategic Fit |
| --- | --- | --- | --- | --- |
| **Peyvên Kurdistan** / **Wişey Kurdistan** *(Brand: **Peyvistan**)* | پەیڤستان / وشەستان | Peyvistan | "Land of Words" (blends *Peyv* [word] + *-istan* [land]) | **Top Pick for Brandability.** Unique, memorable, ownable trademark, works across both dialects, sounds warm and iconic. |
| **Wişe û Xewn** / **Peyv û Xewn** | وشە و خەون | Peyv û Xewn | "Words & Dreams" | Poetic, relaxing, matches the serene music and scenic photography aesthetic. |
| **Geryana Peyvan** / **Gera Wişekan** *(Short: **KurdWord** / **KurdPeyv**)* | کوردپەیڤ | KurdPeyv | "Kurdish Words" | **Top Pick for ASO (App Store Search).** Immediately tells users what the app is; easy to spell in English and Kurdish. |
| **Xezîney Wişe** / **Xezîneya Peyvan** | خەزینەی وشە | Xezîneya Peyvan | "Treasure of Words" | Evokes discovery, stars, gems, and cultural treasures of Kurdistan. |
| **Stêrka Peyvan** / **Estêrey Wişe** | ئەستێرەی وشە | Stêrka Peyvan | "Star of Words" | Directly ties the brand name to the in-game **Stars** currency. |
| **Rêwîtîya Peyvan** | ڕێوێتیی وشەکان | Rêwîtiya Peyvan | "Journey of Words" | Mirrors the travel-through-wonders progression of *Words of Wonders*. |

### Recommended Naming Strategy for App Stores

* **App Icon Short Name:** **Peyvistan** (or **KurdPeyv**)
* **Play Store / App Store Title (Localized):**
* **English / Global:** `Peyvistan: Kurdish Crossword`
* **Sorani:** `پەیڤستان: یاری وشەی کوردی`
* **Kurmanji:** `Peyvistan: Lîstika Peyvên Kurdî`



---

## 3. Complete Business Model & Monetization Architecture

### 3.1 Target Market & Audience Segments

The Kurdish-speaking population represents an underserved, deeply loyal mobile gaming market of **35–45 million people** across distinct purchasing-power tiers:

1. **Tier 1 — European, UK, North American & Australian Diaspora (High ARPU):** Strong disposable income, high iOS share, high AdMob eCPM ($8–$20+ for rewarded/interstitial), strong willingness to pay for "Remove Ads" ($3.99–$5.99) and Star packs, and strong nostalgic attachment to Kurdish culture and language preservation for themselves and their children.
2. **Tier 2 — Kurdistan Region of Iraq (KRI — Erbil, Sulaymaniyah, Duhok, Halabja):** High Android penetration, active local mobile payment/gift card adoption, booming local SMB ecosystem (real estate, cafes, clinics, telecom, travel agencies, universities) eager for targeted Kurdish digital advertising.
3. **Tier 3 — Bakur (Turkey) & Regional Urban Centers:** Huge Kurmanji player base, strong Android & iOS mix, high ad-impression volume, high organic social sharing (TikTok/Instagram Reels).
4. **Tier 4 — Rojhelat (Iran) & Rojava (Syria):** Very high engagement and organic word-of-mouth volume; limited international payment card access makes **Rewarded Video Ads** and **Direct Local Sponsor Ads** the primary monetization levers here.

### 3.2 Four-Pillar Revenue Engine

#### Pillar 1: Google AdMob (Automated Programmatic Ads)

Active for all free users (disabled automatically when the user purchases "Remove Ads"):

* **Interstitial Ads:** Shown naturally between levels (strictly frequency-capped—e.g., never on Levels 1–5 to protect Day-1 retention; then every 3–4 completed levels or minimum 120 seconds apart).
* **Rewarded Video Ads (Voluntary, High-eCPM):**
* *"Watch an ad for +25 Stars"* button in the shop and when the player runs out of stars.
* *"Watch an ad to reveal 1 random letter"* when stuck on a word.
* *"Watch an ad to 2x your level completion Stars"* after finishing a landmark phase.
* *"Daily Bonus Spin"* extra spin via rewarded ad.


* **Banner Ads (Optional / Minimal):** Bottom anchor banner *only* on non-gameplay screens (e.g., Chapter list) or omitted entirely during active gameplay to preserve the clean, premium *Words of Wonders* aesthetic.

#### Pillar 2: In-App Purchases (IAP) via RevenueCat

Managed seamlessly through Apple App Store & Google Play Billing with **RevenueCat** handling receipt validation, cross-device entitlement restoration, and analytics without a custom backend:

| Product SKU | Type | Suggested USD Price | Regional Pricing Strategy | Value Delivered |
| --- | --- | --- | --- | --- |
| `remove_ads_forever` | Non-Consumable | **$3.99** | Auto-localized by Google/Apple ($1.99–$3.99 depending on country) | Permanently removes all Google AdMob interstitials & banners (Rewarded ads remain *optional* if user wants free stars) |
| `starter_bundle` | One-Time Offer (Non-Consumable or 1x Promo) | **$1.99** | Shown once after completing Phase 1 (Level 10–12) | **Remove Ads + 300 Stars** (highest-converting impulse offer) |
| `stars_pack_small` | Consumable | **$0.99** | Entry-level impulse buy | **150 Stars** |
| `stars_pack_medium` | Consumable | **$2.99** | Most Popular badge | **550 Stars** (+10% bonus) |
| `stars_pack_large` | Consumable | **$6.99** | Best Value badge | **1,500 Stars** (+25% bonus) |
| `stars_pack_mega` | Consumable | **$14.99** | Whale / Power-player pack | **4,000 Stars** (+40% bonus) |

#### Pillar 3: Direct Sponsor & Native Ad Placement Marketplace (Your Signature Feature)

Between designated milestones (e.g., every 6–8 levels or upon completing a cultural phase), the game displays a sleek, full-screen or modal **Sponsored Cultural Break / Ad Slot**:

* **State A — Unsold / Placeholder Mode:** Displays a tasteful, localized card in the user's selected dialect:
* *Headline:* "Your Brand Could Be Here" (Sorani: `شوێنی ڕیکلامەکەت لێرەیە` / Kurmanji: `Cihê Reklama Te Li Vir E`)
* *Body:* Reach thousands of Kurdish players daily across Kurdistan and the diaspora.
* *Action Buttons:* Direct deep links to **WhatsApp Business** (pre-filled message: *"Hello, I want to advertise in Peyvistan..."*), **Email** (`mailto:ads@yourdomain.com`), and/or **Website/Rate Card**.


* **State B — Active Sponsor Mode:** Remotely updated via a tiny hosted JSON file (Firebase Remote Config or Cloudflare R2/GitHub raw JSON — $0/month cost) without requiring an app store update!
* Displays the sponsor's banner image, title, short localized description (Sorani & Kurmanji versions), and a CTA button (Open Website, WhatsApp, Instagram, or Call).
* Supports **geo/dialect targeting**: Show Sorani sponsors (e.g., an Erbil clinic or Sulaymaniyah café) to Sorani players, and Kurmanji sponsors (e.g., a Duhok business, Diyarbakır brand, or European Kurdish diaspora business) to Kurmanji players.


* **Pricing Model for Direct Sponsors (High Margin — 100% Revenue Kept by You):**
* **Weekly Spotlight Slot:** $50 – $150/week (early stage) scaling to $300 – $1,000+/week at 50k+ MAU.
* **Monthly Exclusive Dialect Takeover:** $300 – $2,500/month depending on Monthly Active Users (MAU).
* **Sponsored Cultural Chapter:** A Kurdish bookstore, telecom, airline, or cultural foundation sponsors an entire themed chapter (e.g., *"Presented by [Brand]"*).



> **Critical Policy & UX Rule ("Remove Ads" vs. Sponsor Placeholder):**
> To guarantee 5-star reviews and avoid Apple App Store / Google Play rejection for misleading IAPs, you must decide and disclose clearly in the Store UI:
> * **Recommended Approach:** Buying **"Remove Ads"** removes **all third-party Google AdMob ads AND removes the interstitial Sponsor/Placeholder popups** so paying users get a truly ad-free experience. Alternatively, if you keep a non-intrusive *"Advertise With Us"* link inside the **Settings Menu**, everyone can still inquire about buying ad space without annoying paying users. If you *do* want Sponsor Cards shown to ad-free users, explicitly label the IAP as *"Remove Google Ads"* (not "Remove All Ads")—though making "Remove Ads" remove *all* popups yields higher ratings and zero refund disputes.
> 
> 

#### Pillar 4: Institutional & Cultural Grants / Partnerships (Optional Upside)

Because the app actively preserves both Sorani and Kurmanji vocabulary and educates players on Kurdish landmarks, authors, and history, it is eligible for sponsorships or partnerships with Kurdish cultural institutes, language academies, publishers, and diaspora organizations.

### 3.3 In-Game Star Economy Design (Balanced for Retention + Revenue)

Stars act as the single unified soft/premium currency (keeping the economy clean and intuitive rather than confusing players with 3 different currencies):

**How Players Earn Stars (Faucets):**

* Starting balance for new players: **100 Stars** (enough to test hints early and feel generous).
* Complete a standard level: **+10 to +15 Stars** (scales slightly with difficulty).
* Complete a full Cultural Phase (e.g., 12–16 levels): **+50 Stars** bonus chest.
* Bonus Words Jar: Every **10 valid extra words** (words in the Kurdish dictionary that aren't on the grid) awards **+20 Stars**.
* Daily Login / Daily Puzzle Streak: **+15 → +25 → +50 Stars**.
* Watch Rewarded Video Ad: **+25 Stars**.

**How Players Spend Stars (Sinks):**

* **Lightbulb Hint (Reveal 1 Random Unsolved Letter):** **25 Stars**.
* **Target / Hammer Booster (Player Taps Any Specific Grid Tile to Reveal It):** **40 Stars**.
* **Rocket / Multi-Reveal Booster (Reveals 3–4 Random Letters Across the Board):** **90 Stars**.
* **Unlock / Skip a Stuck Level (Optional safety valve):** **120 Stars**.

### 3.4 Projected Unit Economics (Illustrative Benchmarks)

* **Fixed Infrastructure Cost (0–100,000 MAU):** **~$0 to $25/month** (Firebase Spark/Blaze free tier for Remote Config/Analytics, RevenueCat free up to $2,500 MTR, Cloudflare R2/Pages free tier for sponsor images, Apple Developer $99/yr, Google Play $25 one-time).
* **Break-Even Point:** Virtually immediate once development is complete—even **1–2 direct local sponsors per month** or **3,000–5,000 active diaspora players** covers all annual store fees and ongoing content curation.

---

## 4. Kurdish Cultural Progression & World Architecture

Just as *Words of Wonders* organizes levels into **Countries → Wonders/Landmarks → Individual Crossword Levels**, your game organizes hundreds (scalable to thousands) of levels into **Kurdish Themes & Regions → Cultural Cards (Phases) → Crossword Steps**.

### 4.1 Hierarchical Progression Structure

```text
WORLD / COLLECTION (e.g., "Jewels of Kurdistan", "Giants of Literature", "Living Heritage")
 └── CHAPTER / PHASE (1 Cultural Landmark, Historical Icon, Book, or Event)
      ├── Background Artwork (Full-screen high-res atmospheric photo/illustration behind the crossword)
      ├── Phase Transition Showcase (Revealed upon unlocking & completing the phase)
      ├── Expandable Cultural Fact Sheet (Localized in Sorani & Kurmanji)
      └── LEVELS / STEPS (4 to 16 Crossword Puzzles per Phase, scaling in difficulty)

```

* **Onboarding Pacing:**
* Phase 1 (Tutorial Landmark): **4 levels** (3-letter & 4-letter simple everyday words so players feel immediate mastery).
* Phase 2–3: **8 levels** each (4–5 letter wheels).
* Phase 4+: **12 to 16 levels** per phase (5–7 letter wheels, denser intersecting grids).


* **Content Target for Launch (MVP → V1.0):**
* **Minimum 25–30 Cultural Phases** per dialect = **300 to 400 handcrafted/algorithmically-verified levels** at launch, with seamless JSON pack updates to scale to **1,000+ levels**.



### 4.2 Curated Cultural Content Blueprint (Across All Regions & Themes)

Every Cultural Phase features a bespoke background visual + a 3-to-5-sentence engaging cultural story written natively in both Sorani and Kurmanji.

| Category | Region / Scope | Example Phases (Backgrounds + Stories) |
| --- | --- | --- |
| **1. Historic Cities & Citadels** | **Bashur** (Iraq) | Erbil Citadel (*Qelay Hewlêr*), Amêdî (*Amedi*) mountain town, Sulaymaniyah (*Silêmanî*) Grand Bazaar, Akre (*Akrê*) terraced hills, Halabja Monument |
| **2. Ancient Heritage & Landscapes** | **Bakur** (Turkey) | Diyarbakır (*Amed*) Fortress & Hevsel Gardens, Hasankeyf (*Heskîf*), Mount Nemrut, Lake Van (*Gola Wanê*) & Akdamar, Mount Ararat (*Çiyayê Agirî*), Mardin (*Mêrdîn*) |
| **3. Mountains, Valleys & Cities** | **Rojhelat** (Iran) | Hawraman (*Hewraman / Uramanat*) terraced villages, Sanandaj (*Sine*), Mahabad (*Mehabad*), Lake Zarivar (*Zrêbar*) in Marivan, Kermanshah (*Kirmaşan*) & Bisotun |
| **4. Plains, Rivers & Heritage** | **Rojava** (Syria) | Qamishlo (*Qamişlo*), Afrin (*Efrîn*) olive groves, Kobanê, Amûdê, the Khabur & Tigris riverbanks |
| **5. Poets & Literary Giants** | **Pan-Kurdish** | Ehmedê Xanî, Melayê Cizîrî, Nalî, Mehwî, Piramêrd, Şêrko Bêkes, Cegerxwîn, Hejar Mukriyani, Hêmin Mukriyani, Mestûre Erdelan |
| **6. Classic Books & Epics** | **Pan-Kurdish** | *Mem û Zîn*, *Şerefname* (Sharafnama), *Dîwana Melayê Cizîrî*, *Las û Xezal*, *Dimdim* epic, *Zembîlfiroş* |
| **7. Cultural Events & Traditions** | **Pan-Kurdish** | Newroz (Spring New Year & Fire Tradition), Dengbêj oral storytelling, Kurdish Music (*Tenbûr*, *Daf*, *Bilûr*), Traditional Kurdish Attire, Govend / Halparke dance |
| **8. Nature & Wonders** | **Pan-Kurdish** | Gali Ali Beg Waterfall, Bekhal Springs, Zagros Mountains (*Çiyayên Zagrosê*), Dukan Lake, Munzur Valley |

### 4.3 Asset & Copyright Strategy for Imagery

To keep the app lightweight, legally clean, and visually cohesive:

1. **Visual Cohesion:** Apply a subtle dark gradient vignette over all background photos during active gameplay so white crossword tiles and glowing letter wheels always have crisp contrast, while showcasing the **full, bright, unobstructed photo** on the Phase Unlock and Phase Complete screens.
2. **Sourcing & Licensing:** Use properly licensed photography (Wikimedia Commons CC-BY-SA with attribution screen in Settings, Unsplash/Pexels, commissioned local Kurdish photographers, or custom high-craft painterly illustrations for historical figures and epics where photographs don't exist).
3. **App Size Optimization:** Compress all backgrounds to **WebP** (approx. 80–150 KB each at 1080×1920). Thirty phases = only ~3.5–4.5 MB bundled inside the app, ensuring **100% offline playability** with a tiny download size.

---

## 5. High-Level "Near-Zero Backend" Philosophy

To fulfill your requirement of keeping almost everything inside the Flutter frontend with zero server maintenance headaches:

| Capability | Solution (No Custom Backend Server Needed) | Cost Tier |
| --- | --- | --- |
| **Core Game, Dictionaries & 400+ Levels** | Pre-generated & bundled inside Flutter assets as compressed JSON/SQLite | **$0** |
| **Player Progress, Stars, Settings, Dialect** | Local device storage (`SharedPreferences` / `Hive` / `Isar`) + optional OS cloud backup (Google Auto Backup / iCloud Key-Value) | **$0** |
| **In-App Purchases & "Remove Ads"** | **RevenueCat SDK** connected to Google Play Billing & Apple StoreKit | **$0** (up to $2.5k/mo revenue) |
| **Automated Ads** | **Google Mobile Ads SDK (AdMob)** | **$0** (revenue share) |
| **Direct Sponsor Ad Slots & Placeholders** | **Firebase Remote Config** (or static JSON hosted on Cloudflare Pages / GitHub) + cached images via `cached_network_image` | **$0** |
| **Analytics & Crash Reporting** | **Firebase Analytics + Crashlytics** | **$0** |

---

# Master Blueprint & Product Requirements Document (PRD)

## Part 2 of 4: Complete UI/UX Screen Specifications, Gameplay Mechanics, Dual-Script (Sorani RTL / Kurmanji LTR) Rules, Motion & Audio Design

---

## 1. Complete Screen Architecture & Navigation Map

Every screen below maps directly to the *Words of Wonders* (`com.fugo.wow`) flow while seamlessly integrating the **Dual-Dialect Selector**, **Kurdish Cultural Info Sheet**, and **Direct Sponsor / Ad Placeholder Interstitial**.

```text
[01. Splash Screen]
       │
       ▼ (First launch only)
[02. Dialect Selection Screen (Sorani / Kurmanji)]
       │
       ▼
[03. Home / World Hub Screen] ◄──────────────────────────┐
   ├── Top Bar: [Settings] [Worlds Map] [Stars + Store]  │
   ├── Center: Current Cultural Card + [PLAY LEVEL X]    │
   ├── Left/Right Floating Icons: [Daily Puzzle] [Remove Ads] [Bonus Chest]
   └── Bottom Bar (Optional subtle): [Collections]       │
       │                                                 │
       ▼ (Tap PLAY)                                      │
[04. Phase Intro Showcase] (Only on first level of a new Cultural Phase)
       │                                                 │
       ▼                                                 │
[05. Core Crossword Gameplay Screen]                     │
   ├── [06. Bonus Words Modal]                           │
   ├── [07. Cultural Info Card Modal]                    │
   ├── [08. Hint / Booster Targeting Mode]               │
   ├── [09. Star Store & Remove Ads Modal]               │
   └── [10. Settings Modal (Audio, Dialect, Ads Inquiry)]│
       │                                                 │
       ▼ (All grid words solved)                         │
[11. Level Complete Celebration Overlay]                 │
       │                                                 │
       ├──► (If final level of Phase) ──► [12. Phase Complete & New Landmark Reveal]
       ├──► (Every N levels, if free user) ──► [13. Direct Sponsor / Ad Placeholder Screen] OR [AdMob Interstitial]
       └──► [Next Level] ──► loops to [05] or returns to [03]

```

---

## 2. Screen-by-Screen UI/UX Specifications

### Screen 01: Splash Screen

* **Visuals:** Atmospheric full-bleed background of Zagros mountains at golden hour with subtle parallax zoom-in, centered glowing app logo (`Peyvistan` / selected dialect subtitle once known), and a minimal smooth loading progress bar at the bottom.
* **Behavior:** Preloads local Hive/SQLite state, audio engine, localized strings, current phase background image, RevenueCat entitlements, and asynchronous Remote Config sponsor payload (non-blocking—timeout after 1.5s so offline launch is instant).

### Screen 02: Dialect Selection Screen (First-Time Launch)

* **Purpose:** Immediately sets 100% of the app's language, script, layout direction (`RTL` vs `LTR`), dictionary, and progress track.
* **Layout:**
* Clean scenic Kurdish landscape backdrop with frosted dark gradient.
* Bilingual header: `زاراوەکەت هەڵبژێرە / Zaravayê Xwe Hilbijêre` (*Choose Your Dialect*).
* **Two Large Tactile Selection Cards** stacked vertically with cultural motif accents:
1. **سۆرانی (کوردیی ناوەندی)** — Subtitle: *ئەلفوبێی عەرەبی • لە ڕاستەوە بۆ چەپ* (RTL Preview icon).
2. **Kurmancî (Kurdîya Bakur)** — Subtitle: *Alfabeya Latînî • Ji çepê ber bi rastê* (LTR Preview icon).


* Reassuring footer note in both dialects: *"You can switch dialects anytime in Settings. Your progress in both dialects is saved separately."*


* **Transition:** Selecting a card plays a warm confirmation chime, flips `Directionality` immediately, awards the **100 Starting Stars**, and flows straight into **Level 1** (with a brief 2-second Phase 1 Intro) to maximize Day-1 retention by getting users into gameplay within 5 seconds.

### Screen 03: Home / World Hub Screen

Modeled closely on *Words of Wonders'* iconic scenic home screen:

* **Background:** Full-bleed high-resolution artwork of the player's **current Cultural Phase** (e.g., *Qelay Hewlêr / Erbil Citadel*) with subtle ambient floating dust/starlight particles.
* **Top Navigation Bar:**
* **Leading edge:** Circular glassmorphic **Settings Gear** button.
* **Center:** **Phase Badge Pill** showing current World & Cultural Phase name (tapping opens **[Screen 14: Worlds & Chapters Map]**).
* **Trailing edge:** **Star Balance Pill** (`★ 240  +`) — tapping opens **[Screen 09: Store]**.


* **Left / Right Side Floating Badges (Compact):**
* **No Ads Badge** (crossed-out ad icon with subtle shimmer; hidden once `remove_ads_forever` is purchased).
* **Daily Puzzle Calendar Icon** (with red notification dot if today's puzzle is unplayed).
* **Cultural Fact Icon (i / Book icon):** Opens the detailed story of the current background landmark/figure/event.


* **Centerpiece Focal Area:**
* App Logo subtly styled at upper-center.
* Phase Progress Indicator: Circular or segmented milestone bar (e.g., `Level 7 / 12` inside *Erbil Citadel*).


* **Primary CTA (Lower Center):**
* Large glossy emerald/gold pill button with gentle breathing pulse animation: **`LEVEL 7` / `قۆناغی ٧` / `QONAXA 7**` with a Play icon.



### Screen 04: Phase Intro Showcase (Between Phases)

Triggered automatically when entering Level 1 of a new Cultural Phase:

* **Visuals:** The dark UI overlay fades away completely so the player admires the unobstructed, crystal-clear artwork of the new Kurdish location, poet, book, or historical event.
* **Animated Typography Overlay (Bottom Sheet / Gradient Card):**
* Category Tag (e.g., *Historic Landmark*, *Classic Literature*, *Kurdish Poet*, *Cultural Festival*).
* Title (e.g., **قەڵای هەولێر** / **Keleha Hewlêrê**).
* Region Badge (e.g., *Bashur — Erbil* / *Bakur — Amed* / *Rojhelat — Hewraman* / *Rojava — Qamişlo* / *Pan-Kurdish*).
* 2–3 concise, evocative sentences explaining its cultural significance.
* Primary button: **`Start Journey` / `دەستپێبکە` / `Dest Pê Bike**`.



### Screen 05: Core Crossword Gameplay Screen (The Hero Screen)

Exact structural parity with *Words of Wonders*, cleanly divided into three ergonomic vertical zones for comfortable one-handed thumb play:

```text
┌─────────────────────────────────────────────┐
│ [⌂ Home]   [★ 240 +]      [i Info] [⚙ Set]  │  ← ZONE 1: Top HUD (~10% height)
│            Phase: Hewraman • Lv. 14         │
├─────────────────────────────────────────────┤
│                                             │
│              ┌───┬───┬───┬───┐              │
│              │ ک │ و │ ر │ د │              │  ← ZONE 2: Dynamic Crossword Grid
│              └───┼───┼───┴───┘              │    (~45% height, auto-scaled to fit
│                  │ و │                      │     without scrolling or clipping)
│              ┌───┼───┼───┐                  │
│              │ گ │ و │ ڵ │                  │
│              └───┴───┴───┘                  │
│                                             │
├─────────────────────────────────────────────┤
│            [  ک و ر د  ]                    │  ← Floating Word Preview Pill
├─────────────────────────────────────────────┤
│  [💡 25]                           [🎯 40]  │
│                ╭───────╮                    │  ← ZONE 3: Interactive Letter Wheel
│                │   ک   │                    │    & Action Boosters (~40% height)
│  [📖 Bonus]    │د  ↻  و│           [🚀 90]  │
│     (3/10)     │   ر   │                    │
│                ╰───────╯                    │
│              [📺 +25 ★]                     │  ← Optional Rewarded Ad Pill (compact)
└─────────────────────────────────────────────┘

```

* **Zone 1 (Top HUD):**
* **Home Button:** Returns to Hub (current mid-level grid progress is auto-saved immediately on every solved word).
* **Star Counter Pill (`★ 240 +`):** Animates smoothly (rolling number ticker + glow burst) whenever stars are gained or spent. Tapping `+` opens the Store.
* **Cultural Info Button (`i`):** Lets curious players read about the background image mid-level without losing progress.
* **Settings Button (`⚙`):** Quick audio mute/unmute, dialect info, and preferences.


* **Zone 2 (Crossword Grid):**
* Automatically centered and dynamically scaled based on grid dimensions (from `3×3` up to `11×11`).
* **Empty Tile:** Translucent frosted cream/ivory rounded square with subtle inner shadow and soft drop shadow so it stands cleanly off any background photograph.
* **Solved Tile:** Solid warm ivory/amber or emerald tile with bold, crisp letter glyph, subtle 3D bottom bevel, and gentle spring-scale pop animation upon entry.
* **Bonus Star Tile (Optional mechanic from WoW):** Specific grid cells marked with a small golden star icon—completing a word passing through that cell grants an instant **+5 Bonus Stars** flying from the tile into the top Star counter.
* **Tap-to-Target Compatibility:** When the Target/Hammer Booster (`🎯`) is active, empty tiles gently pulse with a golden highlight so the player taps the exact tile they want revealed.


* **Floating Word Preview Pill:**
* Appears right above the wheel while dragging fingers across letters.
* Displays the **properly shaped/connected word** in real time (critical for Sorani!) inside a glowing pill matching the wheel accent color.
* On release:
* **Valid Grid Word:** Letters launch as curved glowing trajectories flying directly into their matching crossword tiles.
* **Already Found Grid Word:** Pill pulses softly, and the corresponding tiles on the grid flash white/gold briefly to remind the player.
* **Valid Dictionary Extra Word (Bonus Word):** Pill shrinks and curves cleanly into the **Bonus Words Book/Jar icon** on the bottom-left, incrementing the counter (`3/10 → 4/10`) with a pleasant chime.
* **Invalid Word:** Pill performs a crisp horizontal shake (`±8px`, 250ms) and fades out with a soft muted thud (never harsh).




* **Zone 3 (Interactive Letter Wheel & Side Boosters):**
* **Wheel Container:** Translucent frosted dark-glass circle (`diameter ~220–250px`, responsive to screen size) with `3` to `7` (occasionally `8` in expert levels) evenly spaced letter nodes arranged radially.
* **Center Shuffle Button (`↻`):** Positioned dead-center inside the wheel (or bottom-left edge if preferred; dead-center mirrors modern word-connect ergonomics without accidental taps when drag-threshold is respected, or placed at the bottom-left corner of the wheel as in classic *Words of Wonders*—**recommended: place Shuffle button at the bottom-left beside the wheel** to 100% match *Words of Wonders* and prevent accidental taps while dragging straight across the wheel center!).
* **Side Action Buttons (4 corners around the wheel):**
* **Top-Left:** **Shuffle (`↻`)** — Free, unlimited. Smoothly animates letters orbiting into new circular positions.
* **Bottom-Left:** **Bonus Words Jar (`📖`)** — Shows progress ring toward the next `+20 ★` reward. Tapping opens **[Screen 06]**.
* **Top-Right:** **Lightbulb Hint (`💡` — 25 ★)** — Reveals 1 random unsolved letter on the board. Shows a small green badge with a number if the player owns free hint tokens, otherwise shows `25 ★`.
* **Middle/Bottom-Right:** **Target/Hammer Hint (`🎯` — 40 ★)** — Lets player tap any specific tile to reveal.
* **Multi-Reveal Rocket (`🚀` — 90 ★)** — Reveals 3–4 random letters simultaneously (unlocked after Level 10 so beginners aren't overwhelmed).
* **Rewarded Video Quick-Button:** Appears subtly when Star balance drops below 25 (`📺 +25 ★`).





### Screen 06: Bonus Words Modal

* Displays a scrollable list of all extra valid Kurdish words the player discovered in the current level.
* Features a progress bar (`e.g., 14 / 20 Bonus Words → Claim +20 ★`) and a glowing **`Claim ★`** button when full.
* Reinforces language learning by validating legitimate Kurdish synonyms and inflections that aren't part of the main puzzle grid.

### Screen 07: Cultural Info Card Modal

* Slides up cleanly over the game showing the high-res thumbnail/full artwork of the current Cultural Phase, its Region/Category tag, and a richly written 1–2 paragraph story in the active dialect.
* Includes a **`Share Discovery`** button generating a branded image card (*"I'm exploring Erbil Citadel in Peyvistan!"*) for Instagram Stories, WhatsApp Status, and TikTok.

### Screen 08: Hint / Target Selection Overlay

* Triggered when tapping `🎯` (40 ★).
* Dims the wheel area, displays a tooltip banner at the bottom: *"Tap any empty square to reveal its letter"* (`لە هەر خانەیەکی بەتاڵ بدە بۆ ئاشکراکردنی پیتەکەی` / `Li her çargoşeyeke vala bixe da ku tîpa wê derkeve`), and provides a **`Cancel`** button so players never waste stars accidentally.

### Screen 09: Star Store & "Remove Ads" Modal

* Clean vertical card layout powered live by **RevenueCat Offerings**:
1. **Hero Banner — Remove Ads Forever** (or **Starter Pack: Remove Ads + 300 ★** for eligible new players): Prominent gold/emerald card with clear description (*"Remove all interstitial ads and sponsor popups permanently"*).
2. **Free Stars via Video Ad Card:** *"Watch a short video → +25 ★"* (with cooldown timer if ad inventory is loading).
3. **Star Packs Grid (2×2):** Small (150 ★), Medium (550 ★ — *Most Popular*), Large (1,500 ★ — *Best Value*), Mega (4,000 ★).
4. **Footer Links:** **`Restore Purchases`** button (mandatory for Apple App Store compliance) + Terms/Privacy links.



### Screen 10: Settings Modal

Clean toggle list without clutter (and **no login/account wall**):

* **Sound Effects (SFX):** Toggle ON/OFF (with optional volume slider).
* **Background Music:** Toggle ON/OFF (with optional volume slider).
* **Haptic Feedback (Vibration):** Toggle ON/OFF.
* **Dialect Switcher (`سۆرانی` ↔ `Kurmancî`):** Segmented pill control. Switching prompts a brief confirmation (*"Switch to Kurmanji? Your Sorani progress is safely saved"*), then reloads the app UI and progress state in the chosen dialect seamlessly.
* **Daily Reminder Notification:** Toggle ON/OFF (local scheduled notification, zero backend needed).
* **Restore Purchases:** Restores RevenueCat entitlements on a new device.
* **Advertise With Us (`ڕیکلام بکە` / `Reklam Bide`):** Dedicated button opening the Direct Sponsor Inquiry sheet (WhatsApp / Email) so businesses can contact you anytime even if they bought Remove Ads.
* **About, Photo Credits & Privacy Policy:** Lists CC-BY-SA photographer attributions, version number, and contact email.

### Screen 11: Level Complete Celebration Overlay

* Triggered immediately when the final empty tile is filled.
* **Sequence:**
1. Board tiles perform a cascading golden wave animation.
2. Confetti/star particles burst lightly across the background.
3. Encouraging localized praise appears dynamically (`نایابە!`, `ئافەرین!`, `بژیت!` in Sorani / `Bêhempa!`, `Aferîn!`, `Bijî!` in Kurmanji).
4. **Rewards Summary:** Base Level Stars (`+10 ★`) + Grid Bonus Stars (`+5 ★`) animate flying into the top Star counter.
5. **Phase Progress Bar** advances smoothly by 1 step (e.g., `7/12 → 8/12`).
6. **Buttons:**
* Primary: **`Next Level`** (`قۆناغی دواتر` / `Qonaxa Din`).
* Secondary (optional high-eCPM lever): **`2x Stars (Watch Ad)`** pill when rewarded ad is preloaded.





### Screen 12: Phase Complete & New Landmark Reveal

* Triggered after finishing the last level of a Cultural Phase.
* Plays a celebratory traditional Kurdish chord flourish (soft *Daf* + *Tenbûr/Oud* arpeggio).
* Unlocks a **Phase Treasure Chest** (`+50 ★` + 1 Free Lightbulb Hint).
* Displays a collectible **"Completed" Stamp** over the current landmark card, adds it to the player's **Cultural Gallery**, and transitions directly into **[Screen 04: Phase Intro Showcase]** for the next Kurdish landmark/icon.

### Screen 13: Direct Sponsor / Ad Placeholder Interstitial (Your Custom Feature)

* **Trigger Logic:** Shown on a configurable cadence (default: every **6 completed levels**, never colliding on the same transition as a Google AdMob interstitial—see frequency arbitration rules in Part 3). Skipped automatically if the user purchased `remove_ads_forever`.
* **Layout (Full-Screen Branded Card with Respectful UX):**
* Top-right corner: **`Skip / Close (X)`** button appearing cleanly after a short 2–3 second timer (or immediately dismissible for placeholder mode so it feels respectful and non-spammy).
* **Mode A — Unsold Placeholder Card:**
* Clean, premium Kurdish geometric border frame.
* Badge: `SPONSORED SLOT` (`شوێنی ڕیکلام` / `CIHÊ REKLAMÊ`).
* Headline: *"Your Advertisement Here!"* (`شوێنی ڕیکلامەکەت لێرەیە!` / `Cihê Reklama Te Li Vir E!`).
* Subcopy: *"Promote your business, brand, or event to thousands of Kurdish players every day."*
* **Direct Action Buttons (configurable via Remote Config JSON):**
* Green **WhatsApp** button (`[https://wa.me/](https://wa.me/)<your_number>?text=<pre-encoded_dialect_message>`).
* Blue/Gold **Email** button (`mailto:<your_email>?subject=Ad+Inquiry+Peyvistan`).
* Optional **Copy Contact / Website** button.




* **Mode B — Active Paying Sponsor Card:**
* Displays remotely fetched high-res sponsor banner image (cached locally so it loads instantly with zero flicker).
* Localized Sponsor Name + 1–2 line offer message.
* Single clear CTA button (`Visit Website` / `Message on WhatsApp` / `Call Now` / `Open Instagram`).
* Tracks impression and click events to Firebase Analytics (`sponsor_impression`, `sponsor_click` with `sponsor_id`) so you can send real performance reports to paying advertisers!





### Screen 14: Worlds, Chapters & Cultural Gallery Map

* Vertical scrolling journey map (identical in feel to *Words of Wonders* country/wonder cards).
* Each Cultural Phase card shows:
* Artwork preview (full color if unlocked/completed; tasteful misty grayscale with lock icon if future).
* Phase Name & Region tag.
* Level completion badge (`12/12 ✓` or `4/12`).
* Tapping any completed phase opens its **Cultural Story Card** so players can revisit places, poets, and books they've unlocked—turning the app into a collectible Kurdish cultural encyclopedia.



### Screen 15: Daily Puzzle Screen (Retention Booster)

* Unlocked after completing Level 5.
* One curated daily crossword puzzle per calendar day (stored in local rotating seasonal packs—zero backend needed!).
* Features a special **Butterfly / Golden Star Tile** that moves to a different empty square after each solved word; solving the word containing the star collects it toward monthly calendar trophies (`7 Days`, `14 Days`, `25 Days` = Big Star Chests).

---

## 3. Core Gameplay Mechanics & Physics Specifications

### 3.1 Letter Wheel Gesture & Hit-Testing Engine

The feel of swiping the letter wheel determines 80% of whether the game feels "cheap" or "addictive like *Words of Wonders*":

1. **Hitbox Generosity:** Each letter node renders visually at `~48–56dp`, with a circular magnetic hit radius of `~32–36dp` from its center. Using a circular radius (not square boxes) prevents accidentally grazing adjacent letters when dragging diagonally across the wheel.
2. **Smooth Connecting Line:** A rounded glowing stroke (`8–10dp` wide) follows the user's finger in real time (`60/120fps` via Flutter `CustomPainter`), snapping cleanly to the exact center of each selected letter node.
3. **Backtrack / Undo Gesture:** If the user drags their finger **back onto the second-to-last selected letter**, the last selected letter immediately deselects with a downward pitch tick—allowing effortless mistake correction without lifting the finger.
4. **Rising Musical Scale Feedback:** Each consecutive letter selected plays an ascending pentatonic/Kurdish-mode musical note (Node 1 = C5, Node 2 = D5, Node 3 = E5, Node 4 = G5, Node 5 = A5, Node 6 = C6, Node 7 = D6). This subtle audio psychology makes swiping deeply satisfying.
5. **Single-Tap Protection:** Tapping a single letter and lifting without dragging does *not* trigger an invalid-word error shake; it simply clears quietly.

### 3.2 Crossword Scoring, Hint Logic & Level Persistence

* **Mid-Level Auto-Save:** Every time a word is solved or a hint tile is revealed, persist `solvedWordIds`, `revealedTileCoords`, and `foundBonusWords` locally. If the player gets a phone call or closes the app mid-puzzle, they resume on the exact tile state they left off.
* **Smart Random Hint (`💡`):** Never reveals a tile that is already filled. Prioritizes tiles that sit on **intersections** (or selects uniformly among unsolved tiles, configurable—prioritizing intersections feels more generous to players).
* **Word Completion Cascade:** If revealing a hint tile completes the last missing letter of a grid word, automatically mark that entire word as solved, animate the word glow, and check for level completion!
* **Anti-Deadlock Guarantee:** Because every level is validated offline during puzzle generation (Part 3), every grid word is 100% constructible from the wheel's exact letter multiset (respecting duplicate letters—e.g., if a word uses two `ا` or two `e`, the wheel contains two `ا` or two `e`).

---

## 4. Critical Engineering Spec: Dual-Script (Sorani RTL vs. Kurmanji LTR) Linguistic Rules

This is where generic crossword templates fail—and where specifying exact rules upfront guarantees a flawless Kurdish game.

### 4.1 Sorani (Central Kurdish) — Arabic Script RTL Rules

1. **Global Layout Directionality:** `TextDirection.rtl`. Navigation arrows flip, progress bars fill right-to-left, and modals mirror cleanly.
2. **Crossword Reading Direction:**
* **Horizontal Words:** Read **Right-to-Left** (`col` starts at the rightmost index and decrements to the left: e.g., `ک` at col 4 → `و` at col 3 → `ر` at col 2 → `د` at col 1).
* **Vertical Words:** Read **Top-to-Bottom** (`row` starts at the top index and increments downward).


3. **Letter Rendering on the Wheel & Inside Crossword Tiles (Crucial!):**
* **On the Letter Wheel:** Every letter MUST display in its clean **Isolated Form** (e.g., `ک`, `و`, `ر`, `د`, `ه`, `ە`, `ێ`, `ۆ`, `ڵ`, `ڕ`).
* **Inside Crossword Grid Tiles:** Standard Arabic/Sorani crossword convention (including *Words of Wonders Arabic/Persian*) displays **one isolated letter per square tile**. Why? Because an intersecting vertical letter cannot join horizontally and vertically simultaneously without breaking legibility. Using clean isolated glyphs inside each tile ensures immediate readability and uniform typography.
* **Inside the Floating Word Preview Pill & Bonus Words List:** Render the **full naturally connected Sorani string** (e.g., dragging `ک` → `و` → `ر` → `د` → `س` → `ت` → `ا` → `ن` displays `کوردستان` properly ligatured/connected in the preview pill!).


4. **Sorani Alphabet & Unicode Normalization (Zero Bug Tolerance):**
Kurdish Sorani has **34 letters** and several Unicode lookalikes that break naive string matching if not normalized during dictionary build:
* **Exact Canonical Sorani Character Set (UTF-8):**
`ئ ، ا ، ب ، پ ، ت ، ج ، چ ، ح ، خ ، د ، ر ، ڕ ، ز ، ژ ، س ، ش ، ع ، غ ، ف ، ڤ ، ق ، ک ، گ ، ل ، ڵ ، م ، ن ، ه ، ە ، و ، ۆ ، ی ، ێ` *(Note: `وو` represents the long vowel /uː/ and is treated in crosswords as two sequential `و` tiles so players swipe `و` twice—standard in Kurdish crosswords!)*
* **Mandatory Normalization Rules:**
* Replace Arabic Kaf `ك` (`U+0643`) → Kurdish Keheh `ک` (`U+06A9`).
* Replace Arabic Yeh `ي` (`U+064A`) / Alef Maksura `ى` (`U+0649`) → Farsi/Kurdish Yeh `ی` (`U+06CC`).
* Strictly distinguish consonant **He** `ه` (`U+0647`, rendered visually with a subtle distinction or zero-width joiner form `ھ` `U+06BE` on tiles!) from vowel **Ae** `ە` (`U+06D5`).
> **Pro UX Detail for Sorani Crosswords:** In isolated tile form, `ه` (`U+0647`) and `ە` (`U+06D5`) look nearly identical in many fonts! To prevent player frustration, use a dedicated Kurdish font (like **Rudaw**, **NRT**, **Vazirmatn**, or **Noto Sans Arabic**) AND render the consonant `/h/` as **`ھ`** (`U+06BE`, Heh Doachashmee—the standard Kurdish Sorani visual form for consonant *h* in *هەولێر → ھەولێر*) while keeping vowel `/a/` as **`ە`** (`U+06D5`). That single typographic decision makes Sorani tiles 100% unambiguous!


* Strictly distinguish `ر` vs `ڕ` and `ل` vs `ڵ`, and `و` vs `ۆ`, and `ی` vs `ێ`.





### 4.2 Kurmanji (Northern Kurdish) — Hawar Latin Script LTR Rules

1. **Global Layout Directionality:** `TextDirection.ltr`.
2. **Crossword Reading Direction:**
* **Horizontal Words:** Read **Left-to-Right** (`col` increments left to right).
* **Vertical Words:** Read **Top-to-Bottom** (`row` increments top to bottom).


3. **Exact Canonical Kurmanji Hawar Alphabet (31 Letters):**
* **Uppercase Display (Wheel & Grid Tiles):** `A, B, C, Ç, D, E, Ê, F, G, H, I, Î, J, K, L, M, N, O, P, Q, R, S, Ş, T, U, Û, V, W, X, Y, Z`
* **Critical Case-Folding Bug to Avoid (`I/i` vs `Î/î`):**
Standard English `.toUpperCase()` works for `i → I`, **NOT** Turkish dotted `İ`. In Kurmanji Hawar orthography:
* Lowercase **`i`** (short schwa) maps to Uppercase **`I`** (undotted capital I).
* Lowercase **`î`** (long /iː/) maps to Uppercase **`Î`** (capital I with circumflex).
* **Never** use system locale-dependent `.toUpperCase()` on Turkish-locale Android/iOS devices (which turns `i` into Turkish `İ` and breaks string comparisons!). Write a **deterministic custom `kurmanjiToUpper()` / `kurmanjiToLower()` lookup map** in Dart so behavior is 100% identical whether the user's phone OS is set to Turkish, Arabic, Persian, German, or English.




4. **Diacritic Strictness:** `C ≠ Ç`, `E ≠ Ê`, `I ≠ Î`, `S ≠ Ş`, `U ≠ Û`. Each is a distinct letter on the wheel and grid, preserving authentic Kurmanji spelling.

---

## 5. Visual Design System, Typography, Animation & Audio Specifications

### 5.1 Visual Aesthetic & Color Palette

To match the serene, premium feel of *Words of Wonders* while carrying an unmistakable Kurdish elegance:

* **Surface Overlay:** Semi-transparent deep twilight slate (`rgba(15, 23, 36, 0.35)` gradient vignette over full-bleed background photos) so photos remain vivid while tiles stay high-contrast.
* **Crossword Tiles:**
* Empty Tile: `rgba(255, 252, 245, 0.88)` with crisp `1px` warm border and soft outer shadow.
* Solved Tile: Rich warm gold/amber (`#F5A623` → `#E08E0B` subtle gradient) or Jewel Emerald (`#1B8A5A`) per world theme, with pure white (`#FFFFFF`) bold glyph text.


* **Letter Wheel:** Frosted translucent circular glass (`BackdropFilter` blur sigma `8`, `rgba(255, 255, 255, 0.78)` light frost or dark glass variant depending on world brightness), deep charcoal letters (`#1E293B`), active dragged node turns vivid emerald/gold with glowing ring.
* **Primary CTAs:** Glossy pill buttons with subtle vertical gradient, 3D bottom lip (`3px` darker shade), and tactile press-down depression (`scale: 0.96`).

### 5.2 Typography Stack (Bundled Offline in Flutter)

* **Sorani Font Family:** **Vazirmatn** (open-source, ultra-crisp geometric Arabic/Kurdish curves, impeccable `ە` vs `ھ`, `ۆ`, `ێ`, `ڕ`, `ڵ` support) or **Noto Naskh/Sans Arabic** + **UniQAIDAR / Rudaw** for decorative phase titles.
* **Kurmanji Font Family:** **Nunito** or **Plus Jakarta Sans** / **Montserrat** (ExtraBold for tiles & wheel letters; verified full glyph support for `Ç, Ê, Î, Ş, Û` with well-proportioned circumflex accents that never clip inside square tiles).

### 5.3 Micro-Interactions & Animation Blueprint

All animations run at smooth 60–120fps using Flutter `AnimationController`, `ImplicitlyAnimatedWidget`, and lightweight Lottie/Rive bursts:

* **Button Press:** Tactile spring compression (`scale 1.0 → 0.94`, 80ms) + crisp soft wooden/glass click SFX.
* **Letter Selection:** Selected wheel node scales up (`1.0 → 1.18`), emits subtle radial glow ring, and smoothly joins the glowing spline path.
* **Shuffle Wheel:** All letter nodes animate smoothly along circular arc trajectories to their shuffled angles (320ms, `Curves.easeInOutBack`)—never an abrupt instant text swap.
* **Word Fly-to-Grid:** When a valid word is released, individual letter badges detach from the preview pill and arc via quadratic Bézier curves straight into their target grid cells (`staggered 45ms per letter`, total ~380ms), triggering a bouncy tile flip/pop (`scale 0.8 → 1.12 → 1.0`) upon landing.
* **Bonus Word Capture:** Preview pill shrinks and arcs down-left into the Bonus Jar, which performs a cheerful jelly-bounce (`scaleX/scaleY` squash-and-stretch) and increments its glowing fill ring.
* **Star Gain Trajectory:** Earned stars spawn 3–5 glowing star particles that curve smoothly into the top-right Star Counter pill, triggering a golden pulse and rolling number increment.
* **Phase Transition:** Smooth cross-fade (`600ms`) between old and new Kurdish landmark backgrounds with gentle Ken Burns slow drift (`scale 1.0 → 1.05` over 20s) on the Home & Phase Intro screens.

### 5.4 Audio & Soundscape Direction

Audio is a defining emotional pillar of *Words of Wonders*:

* **Background Music (BGM):** 2–3 seamless looping ambient tracks (compressed `.ogg`/`.mp3`, ~1–1.5MB each) featuring **relaxing, slow-tempo acoustic Kurdish instruments**—soft *Tenbûr*, gentle *Oud*, warm *Ney/Bilûr* pads, and atmospheric strings (no loud vocals or jarring drums). Tracks cross-fade gently across worlds and automatically duck (`-50%` volume) when a video ad plays, resuming seamlessly afterward.
* **Sound Effects (SFX) Library (Short `.wav`/`.ogg` clips preloaded into low-latency audio pool):**
* `sfx_letter_1.ogg` through `sfx_letter_8.ogg` (ascending gentle marimba/plucked string notes during wheel drag).
* `sfx_letter_deselect.ogg` (soft downward wooden tick on backtrack).
* `sfx_word_success.ogg` (warm crystalline harmonic chime).
* `sfx_bonus_word.ogg` (sparkling coin/chime drop into jar).
* `sfx_word_invalid.ogg` (subtle muted soft percussive tap—never an annoying buzzer).
* `sfx_shuffle.ogg` (crisp card/tile swoosh).
* `sfx_hint_reveal.ogg` (magical sparkle pop).
* `sfx_star_collect.ogg` (light metallic star clink).
* `sfx_level_complete.ogg` (uplifting 2-second celebratory Kurdish harmonic cadence).
* `sfx_phase_unlock.ogg` (rich triumphant reveal chord).
* `sfx_ui_tap.ogg` (tactile soft button click).


* **Respectful OS Audio Focus:** Automatically pauses BGM when the app enters background, when a phone call arrives, or if the user is already listening to Spotify/YouTube Music (configurable audio focus handling).

---

# Master Blueprint & Product Requirements Document (PRD)

## Part 3 of 4: Flutter Clean Architecture, Zero-Backend Tech Stack, Data Schemas, Kurdish Dictionary & Crossword Generator Pipeline, and Ad/Sponsor Arbitration Engine

---

## 1. Flutter System Architecture & Project Structure

To keep the codebase modular, testable, and effortless for AI coding assistants (like Claude) to scaffold and extend without breaking unrelated features, the app follows a **Feature-First Clean Architecture** powered by **Riverpod** for reactive state management and **GoRouter** for declarative navigation.

### 1.1 Architectural Layers

1. **Presentation Layer (`ui/`, `widgets/`, `controllers/`):** Pure Flutter widgets, custom painters (letter wheel spline & grid), animations, and Riverpod `Notifier` / `AsyncNotifier` controllers. Zero direct calls to Hive, AdMob, or RevenueCat SDKs.
2. **Domain Layer (`models/`, `services/`):** Pure Dart immutable entities (Freezed or plain `const` classes with `copyWith` & `fromJson/toJson`), linguistic normalizers, crossword state evaluator, and ad-cadence arbitrator.
3. **Data Layer (`repositories/`, `datasources/`):** Asset JSON/gzip loaders, local persistence adapters, RevenueCat wrapper, AdMob wrapper, and Firebase Remote Config sponsor fetcher.

### 1.2 Recommended Project Folder Tree

```text
lib/
├── main.dart
├── app.dart                         # MaterialApp.router, dynamic Directionality & Theme
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── economy_constants.dart   # Star costs, reward values, cooldowns
│   │   └── product_ids.dart         # RevenueCat SKUs & AdMob unit IDs
│   ├── l10n/
│   │   ├── dialect.dart             # Dialect enum (sorani, kurmanji) + helpers
│   │   ├── app_strings.dart         # Complete Sorani & Kurmanji UI string maps
│   │   └── kurdish_normalizer.dart  # Strict UTF-8 Sorani & locale-safe Kurmanji rules
│   ├── audio/
│   │   └── audio_service.dart       # BGM player + low-latency SFX pool + OS focus
│   ├── storage/
│   │   └── local_storage_service.dart # SharedPreferences + Hive local persistence
│   ├── theme/
│   │   └── app_theme.dart           # Dynamic fonts (Vazirmatn / Nunito) & world palettes
│   └── router/
│       └── app_router.dart          # GoRouter routes & modal transitions
├── features/
│   ├── onboarding/
│   │   ├── splash_screen.dart
│   │   └── dialect_selection_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   ├── worlds_map_screen.dart
│   │   └── cultural_info_sheet.dart
│   ├── gameplay/
│   │   ├── models/
│   │   │   ├── level_model.dart
│   │   │   ├── phase_model.dart
│   │   │   └── active_level_state.dart
│   │   ├── repositories/
│   │   │   ├── content_repository.dart    # Loads levels, phases & dictionary sets
│   │   │   └── progress_repository.dart   # Saves/loads dual-dialect user progress
│   │   ├── controllers/
│   │   │   └── gameplay_controller.dart   # Core game loop, hint logic, validation
│   │   └── ui/
│   │       ├── gameplay_screen.dart
│   │       ├── phase_intro_screen.dart
│   │       ├── level_complete_overlay.dart
│   │       ├── phase_complete_overlay.dart
│   │       ├── bonus_words_modal.dart
│   │       └── widgets/
│   │           ├── crossword_grid_widget.dart
│   │           ├── letter_wheel_widget.dart     # CustomPainter + hit-test + backtrack
│   │           ├── word_preview_pill.dart
│   │           ├── flying_letter_overlay.dart   # Bézier letter-to-tile animation
│   │           └── star_fly_overlay.dart
│   ├── daily_puzzle/
│   │   ├── daily_puzzle_controller.dart
│   │   └── daily_puzzle_screen.dart
│   ├── monetization/
│   │   ├── revenuecat_service.dart        # IAP, Remove Ads, Restore Purchases
│   │   ├── admob_service.dart             # Interstitial & Rewarded Video preloading
│   │   ├── ad_arbitrator_service.dart     # Coordinates AdMob vs Direct Sponsor slots
│   │   └── store_modal.dart
│   ├── sponsor/
│   │   ├── models/sponsor_config_model.dart
│   │   ├── sponsor_repository.dart        # Firebase Remote Config + fallback JSON
│   │   ├── sponsor_interstitial_screen.dart
│   │   └── advertise_with_us_sheet.dart
│   └── settings/
│       └── settings_modal.dart
assets/
├── data/
│   ├── sorani/
│   │   ├── phases.json
│   │   ├── levels_pack_01.json            # Levels 1–200
│   │   ├── levels_pack_02.json            # Levels 201–400
│   │   ├── daily_puzzles.json
│   │   └── dictionary.txt.gz              # Compressed valid Sorani bonus word set
│   └── kurmanji/
│       ├── phases.json
│       ├── levels_pack_01.json
│       ├── levels_pack_02.json
│       ├── daily_puzzles.json
│       └── dictionary.txt.gz              # Compressed valid Kurmanji bonus word set
├── images/
│   ├── phases/                            # Compressed WebP Kurdish landmarks/icons
│   └── ui/
├── audio/
│   ├── bgm/                               # 2–3 looping ambient Kurdish tracks (.ogg)
│   └── sfx/                               # Low-latency sound clips (.ogg/.wav)
├── animations/                            # Lightweight Lottie JSON (stars, confetti)
└── fonts/
    ├── Vazirmatn-Bold.ttf
    ├── Vazirmatn-Regular.ttf
    ├── Nunito-ExtraBold.ttf
    └── Nunito-SemiBold.ttf
tools/
└── crossword_generator/                   # Offline Python toolchain (NOT bundled in app)
    ├── normalize_dictionary.py
    ├── generate_levels.py
    └── validate_packs.py

```

---

## 2. Zero-Backend Tech Stack & `pubspec.yaml` Dependencies

Every dependency below is battle-tested in production Flutter games and requires **zero custom backend servers**.

| Layer | Package | Why This Choice |
| --- | --- | --- |
| **State Management** | `flutter_riverpod` | Clean reactive dependency graph, effortless dialect hot-switching, zero boilerplate context issues |
| **Routing** | `go_router` | Predictable route stack, clean deep-linking, smooth custom fade/scale page transitions |
| **Local Persistence** | `shared_preferences` + `hive_ce_flutter` | Instant synchronous reads for settings & structured progress objects without SQLite migration overhead |
| **In-App Purchases** | `purchases_flutter` (RevenueCat) | Server-side receipt validation, automatic cross-device Restore Purchases, offline cached entitlements (`remove_ads_forever`) |
| **Automated Ads** | `google_mobile_ads` | Official AdMob SDK for Interstitials & Rewarded Videos + UMP GDPR/EU consent support (crucial for European Kurdish diaspora!) |
| **Remote Sponsor Config** | `firebase_core`, `firebase_remote_config` | Update live Sponsor banners, WhatsApp contact numbers, or cadence intervals globally in seconds—free tier |
| **Analytics & Stability** | `firebase_analytics`, `firebase_crashlytics` | Tracks sponsor impressions/clicks (to prove ROI to advertisers), level drop-off points, and crashes |
| **Audio Engine** | `audioplayers` (BGM) + `flutter_soloud` (SFX) | `flutter_soloud` guarantees zero-latency polyphonic audio so rapid 7-letter swiping plays ascending musical notes with zero lag or audio drop |
| **Image Caching** | `cached_network_image` | Downloads active sponsor banners once and caches them on disk so Sponsor Cards appear instantaneously offline/online |
| **External Actions** | `url_launcher`, `share_plus` | Opens WhatsApp (`wa.me`), Email (`mailto:`), Instagram, Sponsor URLs, and native share sheet for Cultural Cards |
| **Animations** | `lottie`, `confetti` | Lightweight vector animations for chest unlocks, star bursts, and level celebrations |
| **Local Reminders** | `flutter_local_notifications` | Optional daily play reminder scheduled completely on-device |

---

## 3. Complete Data Models & JSON Schemas

### 3.1 Linguistic Core (`kurdish_normalizer.dart`)

All dictionary lookups, tile displays, and user wheel inputs pass through this deterministic utility:

* **Sorani Normalization Rules:**
1. Strip Unicode control characters, tatweel (`U+0640`), and Arabic diacritics (`U+064B`–`U+065F`).
2. Map `ك` (`U+0643`) → `ک` (`U+06A9`).
3. Map `ي` (`U+064A`) & `ى` (`U+0649`) → `ی` (`U+06CC`).
4. Map consonant He `ه` (`U+0647`) → `ھ` (`U+06BE`) when isolated/initial/medial consonant, while strictly preserving vowel Ae `ە` (`U+06D5`). *(Pre-normalized inside the offline dictionary so runtime matching is exact character-to-character equality!)*
5. Preserve distinct letters: `ر` vs `ڕ`, `ل` vs `ڵ`, `و` vs `ۆ`, `ی` vs `ێ`, `ئ`.


* **Kurmanji Normalization Rules (Locale-Independent):**
1. Never call Dart's locale-sensitive case helpers if integrating platform channels; use a static `Map<String, String>` for all 31 Hawar letters:
* `'i': 'I'`, `'î': 'Î'`, `'ç': 'Ç'`, `'ê': 'Ê'`, `'ş': 'Ş'`, `'û': 'Û'`, plus standard ASCII `a-z → A-Z`.


2. NFC Unicode normalize (`U+00CE` single code point for `Î`, never decomposed `I + combining circumflex`) so string equality and tile glyph counts are always `1 code unit = 1 tile`.



### 3.2 Cultural Phase Schema (`assets/data/<dialect>/phases.json`)

```json
[
  {
    "id": "phase_01_erbil_citadel",
    "order": 1,
    "worldId": "world_01_cities",
    "worldTitle": "شارە دێرینەکان",
    "regionTag": "باشوور • هەولێر",
    "category": "landmark",
    "title": "قەڵای هەولێر",
    "shortTeaser": "یەکێک لە کۆنترین شارە بەردەوام ئاوەدانەکانی جیهان.",
    "fullStory": "قەڵای هەولێر زیاتر لە ٦٠٠٠ ساڵ مێژووی نیشتەجێبوونی بەردەوامی هەیە و لە لیستی کەلەپووری جیهانیی یونسکۆدا تۆمار کراوە...",
    "imageAsset": "assets/images/phases/erbil_citadel.webp",
    "accentColorHex": "#D98A2B",
    "photoCredit": "Wikimedia Commons — CC BY-SA 4.0",
    "levelStart": 1,
    "levelEnd": 4
  }
]

```

*(The Kurmanji `phases.json` shares the exact same `id` and `imageAsset` to avoid duplicating image files in the app bundle, while providing native Kurmanji `worldTitle`, `regionTag`, `title`, `shortTeaser`, and `fullStory`.)*

### 3.3 Crossword Level Schema (`assets/data/<dialect>/levels_pack_01.json`)

> **Critical Grid Coordinate Convention (Zero-Bug RTL/LTR Spec):**
> * The crossword grid widget is **always wrapped in `Directionality(textDirection: TextDirection.ltr)**` internally so `(row, col)` always maps deterministically to physical screen coordinates: `row = 0` is Top, `col = 0` is Left.
> * **Vertical words (`"dir": "V"`):** Always span Top-to-Bottom (`row, row+1, row+2, ...`) in BOTH dialects.
> * **Horizontal words (`"dir": "H"`):**
> * In **Kurmanji (`LTR`)**: Start at `(startRow, startCol)` and increment column (`col, col+1, col+2, ...`).
> * In **Sorani (`RTL`)**: Start at `(startRow, startCol)` (the **rightmost** tile of the word) and **decrement** column (`col, col-1, col-2, ...`).
> 
> 
> 
> 

**Example Sorani Level Object:**

```json
{
  "id": "sor_0001",
  "levelNumber": 1,
  "phaseId": "phase_01_erbil_citadel",
  "wheelLetters": ["ک", "و", "ر", "د"],
  "gridRows": 4,
  "gridCols": 4,
  "rewardStars": 10,
  "bonusStarCells": [
    {"r": 2, "c": 2}
  ],
  "words": [
    {
      "word": "کورد",
      "dir": "H",
      "startRow": 0,
      "startCol": 3
    },
    {
      "word": "دور",
      "dir": "V",
      "startRow": 0,
      "startCol": 0
    },
    {
      "word": "کۆر",
      "dir": "V",
      "startRow": 0,
      "startCol": 3
    }
  ]
}

```

*(In the example above, `کورد` occupies `(0,3)='ک'`, `(0,2)='و'`, `(0,1)='ر'`, `(0,0)='د'`, intersecting cleanly at `(0,0)='د'` with vertical word `دور`!)*

**Example Kurmanji Level Object:**

```json
{
  "id": "kmr_0001",
  "levelNumber": 1,
  "phaseId": "phase_01_erbil_citadel",
  "wheelLetters": ["R", "O", "J", "A"],
  "gridRows": 4,
  "gridCols": 4,
  "rewardStars": 10,
  "bonusStarCells": [
    {"r": 1, "c": 2}
  ],
  "words": [
    {
      "word": "ROJA",
      "dir": "H",
      "startRow": 0,
      "startCol": 0
    },
    {
      "word": "ROJ",
      "dir": "V",
      "startRow": 0,
      "startCol": 0
    }
  ]
}

```

### 3.4 Local User State & Dual-Dialect Persistence Schema (Hive / Local JSON)

Stored cleanly on device with zero login required:

```json
{
  "activeDialect": "sorani",
  "starsBalance": 240,
  "freeHintTokens": 1,
  "isAdFree": false,
  "starterPackPurchased": false,
  "sfxEnabled": true,
  "bgmEnabled": true,
  "hapticsEnabled": true,
  "dailyReminderEnabled": false,
  "totalLevelsCompletedSession": 3,
  "levelsSinceLastAdMob": 2,
  "levelsSinceLastSponsor": 5,
  "lastInterruptionTimestampMs": 1764538200000,
  "dialectProgress": {
    "sorani": {
      "currentLevelNumber": 14,
      "highestUnlockedPhaseOrder": 3,
      "bonusWordsJarCount": 6,
      "bonusWordsJarTarget": 10,
      "activeLevelState": {
        "levelId": "sor_0014",
        "solvedWords": ["کورد", "دور"],
        "revealedHintCells": ["1_2", "3_0"],
        "foundBonusWords": ["ور", "کر"]
      },
      "completedDailyDates": ["2026-12-01"]
    },
    "kurmanji": {
      "currentLevelNumber": 1,
      "highestUnlockedPhaseOrder": 1,
      "bonusWordsJarCount": 0,
      "bonusWordsJarTarget": 10,
      "activeLevelState": null,
      "completedDailyDates": []
    }
  }
}

```

* **Why shared `starsBalance` & `isAdFree` across dialects?** If a player buys `Remove Ads` or `550 Stars` while playing Sorani and later switches to Kurmanji to practice or play with a friend, their purchases immediately carry over—preventing customer complaints and honoring App Store guidelines. Meanwhile, level progression (`dialectProgress`) stays completely independent per dialect.

### 3.5 Direct Sponsor & Placeholder Remote Config Schema (`sponsor_config` JSON)

Stored as a single JSON string parameter inside **Firebase Remote Config** (with an identical default bundled inside the app so it works even on the very first offline launch):

```json
{
  "enabled": true,
  "cadenceLevels": 6,
  "minLevelsAfterOnboarding": 5,
  "closeButtonDelaySeconds": 2,
  "placeholder": {
    "sorani": {
      "badge": "شوێنی ڕیکلام",
      "headline": "شوێنی ڕیکلامەکەت لێرەیە!",
      "body": "بزنس و بەرهەمەکەت بە هەزاران یاریکەری کورد بناسێنە لە کوردستان و دەرەوەی وڵات.",
      "whatsappButton": "پەیوەندی لە واتسئەپ",
      "emailButton": "ناردنی ئیمەیڵ",
      "whatsappPrefill": "سڵاو، دەمەوێت زانیاری وەربگرم دەربارەی دانانی ڕیکلام لە یاری پەیڤستان."
    },
    "kurmanji": {
      "badge": "CIHÊ REKLAMÊ",
      "headline": "Cihê Reklama Te Li Vir E!",
      "body": "Karsazî û marqeya xwe bi hezaran lîstikvanên Kurd li Kurdistan û dîasporayê bide nasîn.",
      "whatsappButton": "Têkilî bi WhatsAppê",
      "emailButton": "E-name Bişîne",
      "whatsappPrefill": "Silav, ez dixwazim derbarê danîna reklamê di lîstika Peyvistan de agahî bistînim."
    },
    "whatsappNumber": "+9647500000000",
    "contactEmail": "ads@peyvistan.com",
    "rateCardUrl": "https://peyvistan.com/advertise"
  },
  "activeCampaigns": [
    {
      "id": "camp_erbil_coffee_dec2026",
      "active": true,
      "targetDialects": ["sorani"],
      "priority": 10,
      "startDate": "2026-12-01",
      "endDate": "2026-12-31",
      "imageUrl": "https://cdn.peyvistan.com/ads/erbil_coffee.webp",
      "title": {
        "sorani": "قاوەخانەی قەڵا — هەولێر",
        "kurmanji": "Qehwexaneya Kelehê — Hewlêr"
      },
      "description": {
        "sorani": "٢٠٪ داشکاندن بۆ هەموو یاریکەرانی پەیڤستان بە کۆدی PEYV20",
        "kurmanji": "20% erzanî ji bo hemû lîstikvanên Peyvistan bi koda PEYV20"
      },
      "ctaText": {
        "sorani": "سەردانی پەڕەکەمان بکە",
        "kurmanji": "Serdana Rûpela Me Bike"
      },
      "actionType": "whatsapp",
      "actionUrl": "https://wa.me/9647501112233?text=PEYV20"
    }
  ]
}

```

* **Zero-Update Campaign Management:** Whenever you sell an ad slot to a business, you upload their WebP image to free Cloudflare R2/Pages (or Firebase Storage) and paste the new object into `activeCampaigns` inside the Firebase Console. Within hours (or immediately on app restart), all active users in the target dialect see the live sponsor card—and if no campaign is active or date-valid for the user's dialect, the app automatically falls back to your **"Place Your Ad Here"** Placeholder card!

---

## 4. Kurdish Dictionary & Offline Crossword Level Generator Pipeline

High-quality word puzzles are the soul of the game. Generating levels **offline** using a Python pipeline (`tools/crossword_generator/`) and shipping verified JSON packs inside Flutter guarantees:

* Instant `0ms` level loading offline.
* Zero unsolvable or awkwardly colliding boards.
* Carefully curated difficulty curves (everyday words in early levels, rich literary/nature vocabulary in advanced levels).

### 4.1 Dictionary Architecture (Two-Tier Lexicon per Dialect)

For both **Sorani** and **Kurmanji**, compile and clean two separate word lists:

| Tier | Size Target | Criteria | Used For |
| --- | --- | --- | --- |
| **Tier 1: Core Puzzle Words** | 3,000 – 6,000 words per dialect | Common, unambiguous everyday nouns, verbs, adjectives, Kurdish nature/culture terms (3–7 letters). Zero obscure slang, zero abbreviations, zero offensive terms. | **Crossword Grid Solutions** (words players *must* find to beat the level). |
| **Tier 2: Extended Valid Dictionary** | 15,000 – 40,000 words per dialect | Includes Tier 1 + valid plurals, conjugated stems, regional dialect variants, poetic words, and recognized compound words (3–8 letters). | **Bonus Words Jar Validation** (bundled as `dictionary.txt.gz` ~250–450 KB; loaded into an in-memory `HashSet<String>` for $O(1)$ instant checking). |

**Open-Source Starting Points for Bootstrapping Your Lexicons:**

* **Sorani:** Asosoft / KLPT (Kurdish Language Processing Toolkit) word frequency lists, Sorani Wiktionary (`ckb.wiktionary.org`) XML dumps, and Sorani Wikipedia word frequency corpora (filtering top 10,000 high-frequency clean lemmas).
* **Kurmanji:** Kurmanji Wiktionary (`ku.wiktionary.org` / *Wîkîferheng*) XML dumps, Kurmanji Wikipedia frequency corpora, and open Hawar spellcheck (`hunspell-ku`) dictionaries.
* **Mandatory Human/Native-Speaker QA Pass:** Always run a final review pass on Tier 1 words (especially Levels 1–100) to remove proper nouns, typos, loanword clutter, or inappropriate terms—first impressions on Levels 1–30 make or break App Store ratings.

### 4.2 Offline Crossword Generation Algorithm (`generate_levels.py`)

Run this automated constraint solver offline to generate **400 to 1,000+ levels** per dialect:

1. **Difficulty Curve Configuration:**
| Level Range | Wheel Size | Target Grid Words | Max Grid Bounds | Word Length Mix |
| --- | --- | --- | --- | --- |
| **1 – 4 (Tutorial)** | 3 – 4 letters | 3 – 4 words | `5 × 5` | 3–4 letters (very common words) |
| **5 – 15 (Easy)** | 4 – 5 letters | 4 – 6 words | `7 × 7` | 3–5 letters |
| **16 – 50 (Medium)** | 5 – 6 letters | 6 – 9 words | `8 × 8` | 3–6 letters |
| **51 – 150 (Engaging)** | 6 letters | 8 – 12 words | `9 × 9` | 3–6 letters |
| **151 – 400+ (Master)** | 6 – 7 letters | 10 – 15 words | `10 × 10` | 3–7 letters |


2. **Step-by-Step Solver Pipeline:**
* **Step A (Seed Selection):** Pick a high-frequency Tier 1 word of length `wheelSize` (never reuse the exact same sorted letter multiset within 50 levels to avoid repetitive puzzles).
* **Step B (Candidate Sub-Words):** Query Tier 1 for all words `w` where `Counter(w) <= Counter(seedWord)` and `len(w) >= 3`. Discard seeds that yield fewer than `minGridWords` valid sub-words.
* **Step C (Connected Grid Placement with Backtracking):**
1. Place the longest word horizontally near the center of an empty canvas.
2. Iteratively select the next candidate word and score every valid intersection point with existing placed words.
3. **Strict Crossword Validity Constraints (MUST enforce all 4):**
* **Exact Intersection Match:** Overlapping cells must hold identical normalized letters.
* **No Side-by-Side Accidental Touching:** A horizontal word cannot touch another parallel horizontal word directly above or below without forming a valid perpendicular intersection (i.e., non-intersecting neighbors perpendicular to the placement direction must be empty).
* **Cap Clearance:** The cell immediately before the start and immediately after the end of a placed word must be empty (prevents accidentally gluing two words into an invalid longer string).
* **Single Connected Graph:** Every word must connect directly or indirectly to the first word (no floating islands).


4. Run 50–100 randomized backtracking attempts per seed and keep the grid with the highest **Quality Score**:

$$\text{Score} = (3.0 \times \text{Intersections}) + (2.0 \times \text{WordCount}) - (0.5 \times \text{BoundingArea}) - (2.0 \times \vert{}\text{Rows} - \text{Cols}\vert{})$$



This formula produces compact, square-ish, tightly interlocking *Words of Wonders*-style boards that render large and crisp on phone screens!


* **Step D (Coordinate Trim & Dialect Output):** Trim empty outer rows/columns so coordinates start cleanly at `0`. If generating **Sorani**, map horizontal `startCol` to the rightmost column of the word and verify right-to-left stepping (`col - i`).
* **Step E (Bonus Star Tile Assignment):** Randomly pick 1–2 non-trivial grid tiles (preferring intersections) on ~40% of levels as `bonusStarCells` (`+5 ★`).


3. **Automated Build-Time Integrity Validator (`validate_packs.py`):**
Before bundling JSON files into Flutter `assets/`, the validator script asserts:
* Every grid word's letters are a strict subset of `wheelLetters` (respecting duplicates).
* Reconstructing the 2D board using the exact Flutter rendering rules produces zero conflicting letters at intersections.
* All `phaseId` references exist in `phases.json` and cover sequential `levelNumber` values with zero gaps.
* Zero words from the profanity/offensive blocklist appear in either grid solutions or `dictionary.txt.gz`.



---

## 5. Monetization, AdMob & Direct Sponsor Arbitration Engine

Showing a Google AdMob interstitial AND your Direct Sponsor Card back-to-back would immediately cause 1-star reviews and uninstalls. The **`AdArbitratorService`** enforces a clean, player-friendly rhythm while maximizing total revenue.

### 5.1 Post-Level Interruption Decision Flow

Executed when the player taps **`Next Level`** on **[Screen 11: Level Complete]** (or finishes **[Screen 12: Phase Complete]**):

```text
User taps [Next Level]
  │
  ├──► Is `isAdFree == true` (RevenueCat entitlement active)?
  │       └── YES ──► Proceed straight to Next Level (Zero ads, zero sponsor popups)
  │
  ├──► Is `currentLevelNumber <= 4` (Onboarding Grace Period)?
  │       └── YES ──► Proceed straight to Next Level (Protect Day-1 retention!)
  │
  ├──► Was ANY interruption (AdMob OR Sponsor) shown < 90 seconds ago?
  │       └── YES ──► Proceed straight to Next Level (Respectful cooldown)
  │
  ├──► Is `sponsorConfig.enabled == true` AND `levelsSinceLastSponsor >= sponsorConfig.cadenceLevels` (e.g., 6)?
  │       └── YES ──► Show [Screen 13: Direct Sponsor / Placeholder Card]
  │                   Reset `levelsSinceLastSponsor = 0`
  │                   Set `levelsSinceLastAdMob = 0` (Guarantees NO AdMob on the very next level!)
  │                   Log Firebase Analytics: `sponsor_impression`
  │
  ├──► Else, is `levelsSinceLastAdMob >= 3` AND AdMob Interstitial is preloaded?
  │       └── YES ──► Pause BGM → Show Google AdMob Interstitial → Resume BGM
  │                   Reset `levelsSinceLastAdMob = 0`
  │
  └──► Otherwise ──► Increment counters & proceed straight to Next Level

```

### 5.2 RevenueCat Zero-Backend Entitlement Flow

1. On app startup (`main.dart`), initialize `Purchases.configure(PurchasesConfiguration(apiKey))` using an **anonymous RevenueCat App User ID** (no login screen needed!).
2. Listen to `Purchases.addCustomerInfoUpdateListener`:
* Check `customerInfo.entitlements.active.containsKey('remove_ads')`.
* Sync that boolean immediately into local Hive storage (`isAdFree`) so even if the user plays offline on a flight or in areas with weak signal, their ad-free status remains intact.


3. **Consumable Star Packs:** When `Purchases.purchasePackage(package)` resolves successfully, immediately credit `starsBalance += packStars`, save to local Hive storage, trigger the celebratory star-burst animation, and log `purchase_stars_completed`.
4. **Restore Purchases Button:** Calls `Purchases.restorePurchases()`, automatically recovering `remove_ads` if the user reinstalls the app or switches phones using the same Apple ID / Google account.

### 5.3 AdMob Best Practices for Kurdish Regional Traffic

* **Preload Quietly:** Always preload 1 Interstitial and 1 Rewarded Video ad upon entering Gameplay so there is zero spinner delay when a user taps *"Watch Ad for +25 ★"*.
* **Graceful Offline / Low-Fill Handling:** In some regions (e.g., Rojhelat or restricted networks) where AdMob fill rate drops, never show an ugly error popup—simply hide the *"Watch Ad"* button gracefully when `isRewardedAdReady == false` and ensure your **Direct Sponsor / Placeholder Card** still displays smoothly using cached assets!
* **EU/UK GDPR Consent (UMP SDK):** Because a large, high-ARPU portion of your audience lives in Germany, Sweden, the UK, Netherlands, and France, integrate Google's **User Messaging Platform (UMP)** consent dialog via `google_mobile_ads` on first launch for EEA/UK users so AdMob stays 100% policy-compliant and serves high-paying personalized ads.

----
# Master Blueprint & Product Requirements Document (PRD)

## Part 4 of 4: Store Compliance, Edge-Case QA Matrix, Launch Playbook & Ready-to-Use Claude/AI Build Prompts

---

## 1. Apple App Store & Google Play Compliance Checklist

Passing App Review smoothly on the first submission requires careful attention to five policy areas that commonly trip up word games with custom sponsor slots:

| Policy Area | Risk if Ignored | Mandatory Implementation Rule |
| --- | --- | --- |
| **Apple Guideline 3.1.1 (In-App Purchases vs. Direct Ad Sales)** | Instant rejection if reviewers think WhatsApp/Email links are used to buy in-app Stars or Remove Ads outside Apple/Google billing. | **Strict separation:** Every player-facing digital item (Stars, Starter Pack, Remove Ads) MUST use **RevenueCat (StoreKit / Google Play Billing)**. The WhatsApp/Email buttons on the Sponsor Placeholder & Settings screen MUST be strictly labeled for **B2B Commercial Advertising Inquiries** (*"Promote your business to our players"*), never for player purchases. |
| **Apple Guideline 4.1 (Copycats) & Google Impersonation Policy** | Rejection if UI graphics, sound clips, icon design, or store screenshots copy *Words of Wonders* (`com.fugo.wow`) directly. | Replicate the **game mechanics and UX ergonomics**, while ensuring **100% original artwork, icons, button textures, Kurdish photography, music, SFX, and brand typography**. Never extract or reuse any file from the reference APK. |
| **iOS App Tracking Transparency (ATT) & EU GDPR (UMP)** | AdMob ad serving suspended or App Store rejection for European diaspora users. | Integrate Google **UMP SDK** (built into `google_mobile_ads`) for EEA/UK consent, and display the iOS **ATT permission dialog** (`app_tracking_transparency`) only *after* onboarding (e.g., on the Home Screen after Level 1) with a clear, friendly explanation—never on the cold splash screen. |
| **Mandatory IAP Disclosures & Restore Button** | Automatic Apple rejection if users cannot restore non-consumables on a new device. | Include a working **`Restore Purchases`** button in both **[Screen 09: Store]** and **[Screen 10: Settings]** wired to `Purchases.restorePurchases()`. Clearly state what `Remove Ads` removes (both Google AdMob interstitials and Sponsor popup breaks). |
| **Cultural Imagery & Audio Copyright** | DMCA takedowns or Play Store suspension. | Maintain an internal `ASSET_LICENSES.csv` documenting the source/license (CC-BY-SA, Unsplash, commissioned, or royalty-free commercial audio) for every landmark WebP image and BGM/SFX file, and display CC-BY-SA photographer attributions inside **Settings → Credits**. |
| **Google Play Data Safety & Apple Privacy Nutrition Labels** | Store rejection during pre-release verification. | Declare zero user login/PII collected by you; accurately declare anonymous device identifiers & diagnostics collected via **Google AdMob**, **Firebase Analytics/Crashlytics**, and **RevenueCat**. Host a clean, one-page static Privacy Policy (free on Cloudflare Pages or GitHub Pages) linked inside the app and store listings. |

---

## 2. Comprehensive Edge-Case & QA Verification Matrix

Before releasing to production, verify every scenario below on **both physical Android and iOS devices** (including small screens like iPhone SE / budget 5.5" Androids and tall screens like Pro Max / Ultra):

| Category | Specific Test Case | Expected Pass Criteria |
| --- | --- | --- |
| **Sorani RTL & Script** | Drag `ک → و → ر → د` on the wheel | Tiles display isolated glyphs right-to-left (`د ر و ک` physically left-to-right on screen, reading `کورد` RTL). Floating preview pill renders connected ligatured **`کورد`**. |
| **Sorani Disambiguation** | Level containing both consonant `ھ` and vowel `ە` (e.g., `ھەولێر`) | Consonant `/h/` (`ھ`) and vowel `/a/` (`ە`) are visually unmistakable on both wheel nodes and grid tiles with zero clipping. |
| **Kurmanji Turkish-Locale Trap** | Set test phone OS language to **Turkish (`tr_TR`)** and play a Kurmanji level with `i` and `î` | Lowercase `i` folds strictly to undotted **`I`** (never Turkish `İ`), and `î` folds to **`Î`**. Zero false "invalid word" rejections. |
| **Dialect Hot-Switching** | Complete Level 5 in Sorani (150 ★), switch to Kurmanji in Settings, complete Level 1, switch back to Sorani | App flips `RTL ↔ LTR`, switches font (`Vazirmatn ↔ Nunito`), loads Kurmanji Level 1 while preserving `150 ★` + `isAdFree`, and resumes Sorani cleanly at Level 6. |
| **Crossword Intersections & Hints** | Use Target Hint (`🎯`) to fill the last empty tile of an unsolved word | The completed word immediately registers as solved, triggers word-completion glow, awards any Bonus Star tile on that word, and finishes the level if it was the final word. |
| **Wheel Physics & Backtrack** | Drag `A → B → C`, then drag back onto `B`, then drag to `D` | `C` cleanly deselects with downward tick SFX; preview reads `ABD`; connecting spline redraws cleanly with zero stuck lines. |
| **Mid-Level App Kill** | Solve 2 of 5 grid words, force-close the app completely, relaunch | Player resumes on the exact same level with those 2 words already filled and any spent hints preserved. |
| **100% Offline Play** | Turn on Airplane Mode on a fresh or mid-progress session | Game launches in `< 2s`, all bundled levels/dictionaries play normally, Rewarded Ad button hides gracefully, and cached Sponsor / Placeholder card still renders without errors. |
| **Ad Arbitration Safety** | Play 12 consecutive levels as a free user | Zero ads on Levels 1–4; AdMob Interstitial and Direct Sponsor Card **never** appear on the same transition or back-to-back within 90 seconds. |
| **Remove Ads Enforcement** | Purchase `remove_ads_forever` (sandbox), complete 10 levels | Zero AdMob interstitials, zero Sponsor popups, Home Screen "No Ads" badge disappears, optional Rewarded Video remains available only if user voluntarily taps it in Store. |
| **Audio & Call Interruption** | Receive a phone call, lock screen, or watch a Rewarded Ad while BGM is playing | BGM pauses/ducks instantly on interruption and resumes cleanly afterward (unless muted in Settings). |
| **Small & Notch Screens** | Test `10×10` expert grid on iPhone SE (375×667) & Android gesture-bar devices | Grid auto-scales cleanly inside `SafeArea` with zero overlap against Top HUD or Letter Wheel; wheel buttons stay reachable by thumb. |

---

## 3. Launch, ASO & Direct-Sponsor Growth Playbook

### 3.1 App Store Optimization (ASO) Strategy

Publish localized store metadata across **English (Default/Global)**, **Arabic/Persian regional listings**, **Turkish (for Bakur Kurmanji searchers)**, and **German/Swedish (for European diaspora)**:

* **Core Search Keywords to Target:**
* *Sorani:* `یاری وشە`, `یاری کوردی`, `خاچەوشە`, `وشەی کوردی`, `مەتەڵ`, `پەیڤستان`, `سۆرانی`
* *Kurmanji:* `lîstika peyvan`, `lîstika kurdî`, `xaçepirs`, `peyvên kurdî`, `kurmancî`, `peyvistan`
* *English / Diaspora:* `Kurdish word game`, `Kurdish crossword`, `learn Kurdish Sorani Kurmanji`, `Kurdistan puzzle`


* **High-Converting Screenshots (First 3 Matter Most):**
1. Gameplay hero shot over **Erbil Citadel** (Sorani) / **Diyarbakır Fortress or Mount Ararat** (Kurmanji) showing glowing connected letters.
2. Dual-Dialect callout badge: **"Both Sorani (سۆرانی) & Kurmanji (Kurmancî) in One App!"**
3. Cultural Journey showcase: **"Explore Kurdistan's Cities, Poets, Books & History as You Play."**



### 3.2 Organic Viral Loops (Zero Paid Ads Needed Initially)

1. **TikTok / Instagram Reels Short-Form Engine:** Post 10-second clips showing a tricky 6-letter Kurdish wheel over relaxing *Tenbûr* music with the caption *"90% of people miss the 4th word—can you spot it?"* This exact format drives massive free downloads in regional word games.
2. **Cultural Share Card:** When players finish a famous phase (e.g., *Ehmedê Xanî*, *Hewraman*, *Mem û Zîn*, *Newroz*), the **"Share Discovery"** button creates an aesthetic vertical story image pre-sized for Instagram/WhatsApp Status with a small app badge at the bottom.
3. **Diaspora & Language Communities:** Share launch announcements respectfully in Kurdish language learning groups, diaspora student associations, and Kurdish tech/design communities—emphasizing free offline play and both dialects.

### 3.3 How to Land Your First Direct Local Sponsors

1. **Launch with Placeholder Mode Active:** For the first 2–4 weeks, let the tasteful **"Your Ad Could Be Here"** card run every 6 levels. Local business owners playing the game themselves will literally message your WhatsApp directly!
2. **Collect 30 Days of Proof:** Pull a clean screenshot from **Firebase Analytics** showing your real `sponsor_impression` count, Daily Active Users, and Sorani vs. Kurmanji split (e.g., *"42,000 monthly Sorani impressions across Erbil, Sulaymaniyah & European diaspora"*).
3. **Introductory Founder Rate:** Offer your first 3–5 local businesses (cafes, clinics, language institutes, Kurdish bookstores, travel agencies, remittance/fintech apps, diaspora restaurants) a low-friction **2-week trial slot ($50–$100)** with a unique discount code (like `PEYV15`) so they see immediate measurable ROI and renew monthly.

---

## 4. Ready-to-Use Phased Implementation Prompts (For Claude / Cursor / AI Builders)

**How to use these prompts for the cleanest, bug-free build:**

1. Create a folder in your new Flutter repo called `docs/` and save **Parts 1, 2, 3, and 4** as `docs/PRD.md`.
2. Paste **Prompt 0** first to establish architectural guardrails (`CLAUDE.md` / project rules).
3. Run **Prompts 1 through 6 sequentially**—test and verify each phase before pasting the next prompt. Never ask an AI to generate all 40+ files in a single message.

---

### Prompt 0 — System Context & Project Rules (`CLAUDE.md`)

```text
You are a Senior Flutter Game Architect and Kurdish Linguistics Engineer building "Peyvistan", a cross-platform iOS/Android word-connect crossword game modeled after Words of Wonders (com.fugo.wow) for Kurdish in two complete dialects: Sorani (RTL, Arabic script) and Kurmanji (LTR, Hawar Latin script).

Read `docs/PRD.md` thoroughly before writing any code. Follow these non-negotiable engineering rules across every task:
1. Architecture: Feature-first Clean Architecture using `flutter_riverpod`, `go_router`, `hive_ce_flutter`, `shared_preferences`, `purchases_flutter`, `google_mobile_ads`, `firebase_remote_config`, `firebase_analytics`, `flutter_soloud`, and `audioplayers`. Zero custom backend servers.
2. Zero-Bug Dual-Script Rules:
   - Sorani: Full RTL UI (`TextDirection.rtl`). Crossword grid internally renders in `TextDirection.ltr` coordinate space `(row, col)` where horizontal words start at rightmost `startCol` and step `col - i`, while vertical words step `row + i`. Grid tiles and wheel nodes render isolated glyphs (`ھ` U+06BE for consonant /h/, `ە` U+06D5 for vowel /a/). The floating word preview pill and bonus words list render naturally connected Sorani strings.
   - Kurmanji: Full LTR UI (`TextDirection.ltr`). Horizontal words step `col + i`, vertical words step `row + i`. NEVER use locale-dependent `.toUpperCase()`/`.toLowerCase()` because Turkish device locales corrupt `i/I` vs `î/Î`. Always use our deterministic static Hawar 31-letter lookup map in `kurdish_normalizer.dart`.
3. Persistence: Independent `dialectProgress` for Sorani and Kurmanji, with shared `starsBalance` and `isAdFree` entitlement. Auto-save mid-level grid state on every solved word or hint.
4. Polish: 60fps CustomPainter wheel with circular hit-testing, backtrack undo, ascending musical scale notes, Bézier flying letter animations, and responsive SafeArea layout for all screen sizes.

First, create the Flutter project skeleton, update `pubspec.yaml` with all required dependencies and asset declarations, and create `CLAUDE.md` summarizing these rules. Confirm when ready for Phase 1.

```

---

### Prompt 1 — Offline Python Dictionary Normalizer & Crossword Level Generator

```text
Build the offline content generation toolchain inside `tools/crossword_generator/` in Python 3 (zero external paid APIs). Do NOT bundle this folder inside Flutter assets.

Implement 3 modular scripts:
1. `normalize_dictionary.py`:
   - Accepts raw Sorani or Kurmanji wordlists and outputs cleaned Tier 1 (Core Puzzle Words, 3-7 chars) and Tier 2 (Extended Bonus Dictionary, 3-8 chars, gzipped as `dictionary.txt.gz`).
   - Enforces exact Sorani UTF-8 canonicalization (`ك`->`ک`, `ي`/`ى`->`ی`, strips Arabic diacritics/tatweel, canonicalizes consonant `ه`->`ھ` while preserving vowel `ە`, distinguishes `ر/ڕ`, `ل/ڵ`, `و/ۆ`, `ی/ێ`).
   - Enforces exact Kurmanji Hawar 31-letter NFC canonicalization with locale-independent uppercase mapping (`i`->`I`, `î`->`Î`, `ç`->`Ç`, `ê`->`Ê`, `ş`->`Ş`, `û`->`Û`).
   - Filters out profanity blocklists, digits, spaces, and punctuation.

2. `generate_levels.py`:
   - Generates progressive crossword levels matching the difficulty curve in `docs/PRD.md` (Levels 1-4: 3-4 wheel letters; scaling smoothly up to 6-7 wheel letters and 10-15 interlocking words).
   - Implements connected-graph backtracking placement with strict crossword rules: exact intersection matches, zero parallel side-by-side touching without valid perpendicular crossing, empty start/end cap cells, and bounding-box compactness scoring.
   - Outputs valid JSON matching the exact `levels_pack_01.json` schema in `docs/PRD.md`, ensuring Sorani horizontal words set `startCol` to the rightmost column (stepping `col - i`) and Kurmanji horizontal words set `startCol` to the leftmost column (stepping `col + i`).
   - Includes a sample starter dataset of 30 realistic Sorani words and 30 realistic Kurmanji words so I can immediately test-generate 20 playable sample levels per dialect right now.

3. `validate_packs.py`:
   - Reconstructs every generated board using exact Flutter coordinate rules and asserts zero intersection conflicts, zero unconstructible words from `wheelLetters`, valid `phaseId` mappings, and sequential level numbering.

Include a short `README.md` inside `tools/crossword_generator/` showing the exact CLI commands to run the pipeline.

```

---

### Prompt 2 — Core Engine, Dual-Dialect Localization, Theme & Local State

```text
Now implement the Flutter Core & Data Foundation following `docs/PRD.md`:

1. `lib/core/l10n/`:
   - `dialect.dart`: `Dialect` enum (`sorani`, `kurmanji`) with `textDirection`, `fontFamily`, and asset folder helpers.
   - `kurdish_normalizer.dart`: Deterministic Sorani and Kurmanji normalization utilities + unit tests (`test/kurdish_normalizer_test.dart`) specifically verifying Sorani `ھ` vs `ە` and Kurmanji `i/I` vs `î/Î` safety.
   - `app_strings.dart`: Complete UI copy dictionary in natural Sorani and Kurmanji covering every screen (Splash, Dialect Select, Home, Gameplay HUD, Boosters, Bonus Jar, Store, Settings, Level/Phase Complete, Cultural Card, Sponsor Placeholder).

2. `lib/features/gameplay/models/` & `lib/core/storage/`:
   - Implement immutable models: `PhaseModel`, `LevelModel`, `PlacedWord`, `ActiveLevelState`, `DialectProgress`, `UserStateModel`, and `SponsorConfigModel` with `fromJson`/`toJson`/`copyWith`.
   - Implement `LocalStorageService` using Hive + SharedPreferences to persist dual-dialect progress, shared `starsBalance` (default 100 for new users), `isAdFree`, audio/haptic toggles, and mid-level `activeLevelState`.
   - Implement `ContentRepository` to load `phases.json`, `levels_pack_01.json`, and decompress `dictionary.txt.gz` into an in-memory `Set<String>` for O(1) bonus-word validation.

3. `lib/app.dart` & `lib/core/router/app_router.dart`:
   - Wire Riverpod providers so switching `Dialect` dynamically updates `Directionality`, font family (`Vazirmatn` vs `Nunito`), active strings, and loaded dialect content instantaneously without restarting the app.
   - Build **[Screen 01: Splash Screen]** and **[Screen 02: Dialect Selection Screen]** with bilingual header and tactile Sorani/Kurmanji cards.

Bundle sample `phases.json` (at least 4 Kurdish cultural phases: Erbil Citadel, Diyarbakır Fortress, Hewraman, and Ehmedê Xanî / Mem û Zîn) and the 20 generated sample levels per dialect into `assets/data/` so the app runs immediately.

```

---

### Prompt 3 — Hero Crossword Gameplay Screen (Grid, Magnetic Wheel & Animations)

```text
Now build the centerpiece **[Screen 05: Core Crossword Gameplay Screen]** and its supporting modals with Words of Wonders-level smoothness and ergonomics:

1. `gameplay_controller.dart` (Riverpod Notifier):
   - Manages active level loading/resuming, word submission validation (checks grid solutions -> already found -> Tier 2 Bonus Dictionary -> invalid), Bonus Words Jar reward cycle (every 10 bonus words -> +20 ★), Star balance updates, and immediate local auto-save.
   - Implements all 3 Boosters:
     * Lightbulb (`💡` 25 ★): reveals 1 random unsolved tile (preferring intersections).
     * Target/Hammer (`🎯` 40 ★): enters targeting mode so player taps any empty tile to reveal (with Cancel button).
     * Rocket (`🚀` 90 ★): reveals up to 3 random unsolved tiles simultaneously.
   - Implements Word Completion Cascade: if a hint fills the last remaining tile of a word, mark that word solved, award any Bonus Star tile (`+5 ★`), and trigger level completion if all words are solved.

2. `crossword_grid_widget.dart`:
   - Wrapped in `Directionality(textDirection: TextDirection.ltr)` internally so `(row, col)` maps deterministically for both Sorani (RTL horizontal stepping) and Kurmanji (LTR horizontal stepping).
   - Dynamically calculates optimal tile size inside `LayoutBuilder` so anything from `3×3` to `11×11` centers cleanly with zero clipping or scrolling.
   - Renders frosted ivory empty tiles, glowing golden/emerald solved tiles with spring-pop entry animation, golden Bonus Star tile indicators, and pulsing golden highlights during Target Hint mode.

3. `letter_wheel_widget.dart` (High-craft CustomPainter):
   - Circular frosted-glass wheel with radial letter nodes, generous circular hit radii, smooth glowing connecting spline following the finger at 60fps, and seamless **backtrack undo** when dragging back onto the second-to-last selected node.
   - Animated **Shuffle button** (bottom-left beside wheel) that smoothly orbits letters into new angles (`320ms`, `Curves.easeInOutBack`).
   - Live **Floating Word Preview Pill** above the wheel showing properly ligatured Sorani or uppercase Kurmanji text, with horizontal error shake on invalid words.

4. `flying_letter_overlay.dart` & Modals:
   - Quadratic Bézier animation launching solved letters from the preview pill into their exact grid tile coordinates, plus animated Star gain trajectories into the top Star Counter pill.
   - Build **[Screen 06: Bonus Words Modal]**, **[Screen 11: Level Complete Overlay]**, and **[Screen 12: Phase Complete Overlay]**.

Write widget and controller tests verifying Sorani RTL placement, Kurmanji LTR placement, backtrack gesture, and hint word-completion cascade.

```

---

### Prompt 4 — Home Hub, Cultural Journey, Daily Puzzle, Settings & Audio Engine

```text
Now build the surrounding player experience and atmospheric polish:

1. `audio_service.dart`:
   - Looping ambient BGM player (`audioplayers`) + zero-latency polyphonic SFX pool (`flutter_soloud`) supporting ascending letter-drag notes (`sfx_letter_1` to `sfx_letter_8`), backtrack tick, word success, bonus jar drop, invalid tap, shuffle swoosh, hint sparkle, level complete, and UI tap.
   - Gracefully handles missing audio files in dev mode (no crashes if placeholder clips aren't added yet) and pauses/resumes cleanly on `AppLifecycleState` changes and ad playback.
   - Respects user SFX, BGM, and Haptics toggles immediately.

2. Scenic Home & Cultural Exploration Screens:
   - **[Screen 03: Home / World Hub Screen]**: Full-bleed current Cultural Phase background with subtle slow Ken Burns drift, Top HUD (Settings, Phase Badge, Star Counter), Floating badges (No Ads, Daily Puzzle, Cultural Info), Phase progress indicator, and breathing `PLAY LEVEL X` CTA.
   - **[Screen 04: Phase Intro Showcase]**: Unobstructed high-res cultural artwork reveal with animated localized story card when starting Level 1 of a new phase.
   - **[Screen 07: Cultural Info Card Modal]**: Expandable landmark/poet/book/event story sheet with `Share Discovery` button (`share_plus`).
   - **[Screen 14: Worlds & Cultural Gallery Map]**: Vertical scrollable journey of all Kurdish phases (colored unlocked cards vs misty locked cards; tapping completed phases opens their Cultural Info Card).
   - **[Screen 15: Daily Puzzle Screen]**: Offline rotating daily puzzle calendar with moving Golden Star tile and monthly milestone rewards.
   - **[Screen 10: Settings Modal]**: Audio/Music/Haptics toggles, Sorani ↔ Kurmanji Dialect Switcher (with confirmation modal), Daily Reminder toggle, Restore Purchases, `Advertise With Us` button, and Photo Credits/Privacy screen.

```

---

### Prompt 5 — Zero-Backend Monetization, RevenueCat, AdMob & Direct Sponsor Engine

```text
Now implement the complete Zero-Backend Monetization & Direct Sponsor Ad system matching `docs/PRD.md`:

1. `revenuecat_service.dart`:
   - Initializes RevenueCat anonymously (no login required) using environment/constant API keys.
   - Fetches live offerings for: `remove_ads_forever`, `starter_bundle`, `stars_pack_small`, `stars_pack_medium`, `stars_pack_large`, and `stars_pack_mega`.
   - Listens to `CustomerInfo` updates, persists `isAdFree` locally in Hive for offline enforcement, credits Stars immediately on consumable purchase, and wires `restorePurchases()`.
   - Includes a clean mock/debug fallback mode when running without store keys so I can test all purchase flows in simulator/emulator.

2. `admob_service.dart`:
   - Integrates `google_mobile_ads` with Google UMP GDPR consent flow and preloaded Interstitial + Rewarded Video ads using official Google test ad unit IDs in debug mode.
   - Automatically pauses BGM before showing an ad and resumes BGM on close.
   - Gracefully hides Rewarded Video buttons if offline or ad fill is unavailable.

3. `sponsor_repository.dart` & **[Screen 13: Direct Sponsor / Ad Placeholder Screen]**:
   - Fetches `sponsor_config` JSON from Firebase Remote Config with instant fallback to a bundled default JSON so offline launch never blocks.
   - Evaluates `activeCampaigns` by `active == true`, date range (`startDate`..`endDate`), and `targetDialects` matching the player's active dialect.
   - If a campaign matches: displays cached high-res banner (`cached_network_image`), localized title/description, CTA button (`url_launcher`), and logs `sponsor_impression` / `sponsor_click` to Firebase Analytics.
   - If no campaign matches: displays the localized **"Place Your Ad Here"** Placeholder Card with instant WhatsApp (`wa.me` with pre-filled dialect message) and Email (`mailto:`) deep links.
   - Also build `advertise_with_us_sheet.dart` accessible anytime from Settings.

4. `ad_arbitrator_service.dart` & **[Screen 09: Star Store Modal]**:
   - Enforces exact post-level interruption rules: skip if `isAdFree == true`, skip on Levels 1-4, enforce 90s global cooldown, prioritize Direct Sponsor card every `cadenceLevels` (resetting AdMob counter so they never collide), otherwise show AdMob Interstitial every 3 levels.
   - Build the polished Store Modal with Remove Ads / Starter Bundle hero card, Rewarded Video free stars card, 2x2 Star Packs grid, and mandatory Restore Purchases button.

```

---

### Prompt 6 — Final QA Audit, Performance & Store Release Readiness

```text
Perform a full pre-release audit across the entire codebase:
1. Verify all unit and widget tests pass, including Sorani RTL grid placement, Kurmanji Turkish-locale case-folding safety, AdArbitrator non-collision rules, and mid-level auto-save recovery.
2. Audit `AndroidManifest.xml`, `android/app/build.gradle`, and `ios/Runner/Info.plist` for AdMob App IDs, iOS SKAdNetworkItems, NSUserTrackingUsageDescription (ATT), URL query schemes (`whatsapp`, `mailto`, `https`), and release ProGuard/R8 rules.
3. Verify asset compression (WebP images, gzipped dictionaries, compressed OGG audio) and print a breakdown of estimated release APK/IPA bundle size.
4. Generate a concise `RELEASE_CHECKLIST.md` listing the exact placeholders I need to replace before uploading to Google Play Console and App Store Connect (AdMob production IDs, RevenueCat keys, Firebase config files, WhatsApp ad inquiry number, and signing keystores).

```

---

Here is the complete Ready-to-Save Starter Pack covering all three deliverables, engineered to drop directly into your Flutter repository and match every specification in Parts 1–4 of your PRD.

Deliverable 1: Dual-Dialect Core, Linguistic Normalizer & Complete UI Translations
1A. lib/core/l10n/dialect.dart
Dart
import 'package:flutter/material.dart';

enum Dialect {
  sorani,
  kurmanji;

  bool get isRtl => this == Dialect.sorani;

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  String get fontFamily => isRtl ? 'Vazirmatn' : 'Nunito';

  String get assetFolder => isRtl ? 'sorani' : 'kurmanji';

  String get code => isRtl ? 'ckb' : 'kmr';

  String get nativeName => isRtl ? 'سۆرانی' : 'Kurmancî';

  String get nativeSubtitle =>
      isRtl ? 'کوردیی ناوەندی • لە ڕاستەوە بۆ چەپ' : 'Kurdîya Bakur • Ji çepê ber bi rastê';

  static Dialect fromStorageKey(String? value) {
    return value == 'kurmanji' ? Dialect.kurmanji : Dialect.sorani;
  }
}
1B. lib/core/l10n/kurdish_normalizer.dart
Dart
import 'dialect.dart';

/// Deterministic Kurdish text normalization for crossword tiles, wheels,
/// and dictionary lookup. Never relies on OS locale case-folding.
class KurdishNormalizer {
  KurdishNormalizer._();

  // Exact 31-letter Kurmanji Hawar mapping (immune to Turkish locale i -> İ bug)
  static const Map<String, String> _kurmanjiLowerToUpper = {
    'a': 'A', 'b': 'B', 'c': 'C', 'ç': 'Ç', 'd': 'D', 'e': 'E', 'ê': 'Ê',
    'f': 'F', 'g': 'G', 'h': 'H', 'i': 'I', 'î': 'Î', 'j': 'J', 'k': 'K',
    'l': 'L', 'm': 'M', 'n': 'N', 'o': 'O', 'p': 'P', 'q': 'Q', 'r': 'R',
    's': 'S', 'ş': 'Ş', 't': 'T', 'u': 'U', 'û': 'Û', 'v': 'V', 'w': 'W',
    'x': 'X', 'y': 'Y', 'z': 'Z',
    // Accept pre-uppercased forms cleanly
    'A': 'A', 'B': 'B', 'C': 'C', 'Ç': 'Ç', 'D': 'D', 'E': 'E', 'Ê': 'Ê',
    'F': 'F', 'G': 'G', 'H': 'H', 'I': 'I', 'Î': 'Î', 'J': 'J', 'K': 'K',
    'L': 'L', 'M': 'M', 'N': 'N', 'O': 'O', 'P': 'P', 'Q': 'Q', 'R': 'R',
    'S': 'S', 'Ş': 'Ş', 'T': 'T', 'U': 'U', 'Û': 'Û', 'V': 'V', 'W': 'W',
    'X': 'X', 'Y': 'Y', 'Z': 'Z',
  };

  static const Set<String> soraniAlphabet = {
    'ئ', 'ا', 'ب', 'پ', 'ت', 'ج', 'چ', 'ح', 'خ', 'د', 'ر', 'ڕ', 'ز', 'ژ',
    'س', 'ش', 'ع', 'غ', 'ف', 'ڤ', 'ق', 'ک', 'گ', 'ل', 'ڵ', 'م', 'ن', 'ھ',
    'ە', 'و', 'ۆ', 'ی', 'ێ',
  };

  static final RegExp _arabicDiacriticsAndTatweel =
      RegExp(r'[\u0640\u064B-\u065F\u0670\u200C\u200D]');

  /// Normalizes a word for crossword matching and tile/wheel rendering.
  /// Note: For Sorani tiles/wheels, consonant He (ه U+0647) is canonicalized
  /// to Heh Doachashmee (ھ U+06BE) so isolated tiles never visually collide
  /// with vowel Ae (ە U+06D5).
  static String normalizeWord(String input, Dialect dialect) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';

    if (dialect == Dialect.kurmanji) {
      return _normalizeKurmanji(trimmed);
    }
    return _normalizeSorani(trimmed);
  }

  static String _normalizeKurmanji(String input) {
    // Handle common decomposed circumflex/cedilla sequences into NFC single code points
    final composed = input
        .replaceAll('c\u0327', 'ç')
        .replaceAll('C\u0327', 'Ç')
        .replaceAll('e\u0302', 'ê')
        .replaceAll('E\u0302', 'Ê')
        .replaceAll('i\u0302', 'î')
        .replaceAll('I\u0302', 'Î')
        .replaceAll('s\u0327', 'ş')
        .replaceAll('S\u0327', 'Ş')
        .replaceAll('u\u0302', 'û')
        .replaceAll('U\u0302', 'Û');

    final buffer = StringBuffer();
    for (final rune in composed.runes) {
      final ch = String.fromCharCode(rune);
      final mapped = _kurmanjiLowerToUpper[ch];
      if (mapped != null) {
        buffer.write(mapped);
      }
    }
    return buffer.toString();
  }

  static String _normalizeSorani(String input) {
    var s = input
        .replaceAll(_arabicDiacriticsAndTatweel, '')
        .replaceAll('\u0643', 'ک') // Arabic Kaf -> Kurdish Keheh
        .replaceAll('\u064A', 'ی') // Arabic Yeh -> Kurdish Yeh
        .replaceAll('\u0649', 'ی') // Alef Maksura -> Kurdish Yeh
        .replaceAll('\u0629', 'ە') // Teh Marbuta -> Sorani Ae
        .replaceAll('\u0647', 'ھ'); // Consonant He -> unambiguous isolated ھ

    // Keep only canonical Sorani characters
    final buffer = StringBuffer();
    for (final rune in s.runes) {
      final ch = String.fromCharCode(rune);
      if (soraniAlphabet.contains(ch)) {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  /// Splits a normalized word into individual tile glyphs (1 string = 1 tile).
  static List<String> toGlyphs(String normalizedWord) {
    return normalizedWord.runes.map(String.fromCharCode).toList(growable: false);
  }

  /// Joins selected wheel glyphs into a naturally shaped preview string.
  /// For Sorani, keeps standard connected typography inside the preview pill.
  static String formatPreview(List<String> selectedGlyphs, Dialect dialect) {
    if (selectedGlyphs.isEmpty) return '';
    return selectedGlyphs.join();
  }
}
1C. lib/core/l10n/app_strings.dart
Dart
import 'dialect.dart';

class AppStrings {
  final Dialect dialect;
  const AppStrings(this.dialect);

  bool get _s => dialect == Dialect.sorani;

  // --- Brand & Onboarding ---
  String get appName => _s ? 'پەیڤستان' : 'Peyvistan';
  String get appTagline => _s ? 'گەشتێک بەناو وشە و کوردستاندا' : 'Rêwîtiyek di nav peyv û Kurdistanê de';
  String get chooseDialectPromptBilingual => 'زاراوەکەت هەڵبژێرە / Zaravayê Xwe Hilbijêre';
  String get dialectSwitchHintBilingual =>
      'هەر کاتێک بتەوێت دەتوانیت لە ڕێکخستنەکاندا زاراوە بگۆڕیت • Tu dikarî her dem di mîhengan de zaravayê biguherî';
  String get startJourney => _s ? 'دەست پێ بکە' : 'Dest Pê Bike';
  String get continueText => _s ? 'بەردەوام بە' : 'Berdewam Bike';
  String get cancel => _s ? 'هەڵوەشاندنەوە' : 'Betal Bike';
  String get close => _s ? 'داخستن' : 'Bigire';
  String get confirm => _s ? 'دڵنیابوونەوە' : 'Piştrast Bike';

  // --- Home & Worlds Map ---
  String playLevel(int level) => _s ? 'ئاستی $level' : 'ASTA $level';
  String phaseProgress(int current, int total) => _s ? 'ئاستی $current لە $total' : 'Ast $current ji $total';
  String get worldsMapTitle => _s ? 'گەشتی کوردستان' : 'Rêwîtiya Kurdistanê';
  String get culturalGallerySubtitle => _s ? 'شوێنەوار، شاعیر و کەلەپووری کوردی' : 'Şûnwar, helbestvan û kelepora Kurdî';
  String get unlocked => _s ? 'کراوەتەوە' : 'Vekirî';
  String get locked => _s ? 'داخراوە' : 'Girtî';
  String get completed => _s ? 'تەواوکراو' : 'Temam Bû';
  String get removeAdsBadge => _s ? 'بێ ڕیکلام' : 'Bê Reklam';
  String get dailyPuzzle => _s ? 'مەتەڵی ڕۆژانە' : 'Xaçepirsa Rojane';

  // --- Core Gameplay & Boosters ---
  String levelHeader(String phaseTitle, int level) => _s ? '$phaseTitle • ئاستی $level' : '$phaseTitle • Ast $level';
  String get shuffle => _s ? 'تێکەڵکردن' : 'Tevlihev';
  String get hintRandom => _s ? 'یارمەتی' : 'Alîkarî';
  String get hintTarget => _s ? 'دیاریکردن' : 'Nîşan';
  String get hintRocket => _s ? 'موشەک' : 'Rokêt';
  String get targetModeBanner =>
      _s ? 'لە هەر خانەیەکی بەتاڵ بدە بۆ ئاشکراکردنی پیتەکەی' : 'Li her çargoşeyeke vala bixe da ku tîpa wê derkeve';
  String get notEnoughStars => _s ? 'ئەستێرەی پێویستت نییە!' : 'Stêrkên te têrê nakin!';
  String get watchAdForStars => _s ? 'سەیری ڤیدیۆ بکە (+٢٥ ★)' : 'Vîdyoyê Temaşe Bike (+25 ★)';
  String get alreadyFoundWord => _s ? 'پێشتر دۆزراوەتەوە' : 'Berê hatiye dîtin';

  // --- Bonus Words Modal ---
  String get bonusWordsTitle => _s ? 'وشە زیادەکان' : 'Peyvên Zêde';
  String get bonusWordsDescription =>
      _s
          ? 'هەر وشەیەکی دروستی کوردی بدۆزیتەوە کە لە خشتەکەدا نییە، ئەستێرەی زیادەت پێ دەبەخشێت!'
          : 'Her peyveke rast a Kurdî ku di tabloyê de tune be, stêrkên zêde dide te!';
  String bonusWordsProgress(int current, int target) => _s ? '$current / $target وشە' : '$current / $target peyv';
  String get claimBonusReward => _s ? 'وەرگرتنی +٢٠ ★' : '+20 ★ Wergire';
  String get noBonusWordsYet => _s ? 'هێشتا هیچ وشەیەکی زیادەت نەدۆزیوەتەوە' : 'Hêj te tu peyveke zêde nedîtiye';

  // --- Cultural Info Card ---
  String get aboutThisCard => _s ? 'دەربارەی ئەم قۆناغە' : 'Derbarê Vê Beşê De';
  String get shareDiscovery => _s ? 'هاوبەشکردن' : 'Parve Bike';
  String shareMessage(String title) =>
      _s
          ? 'من لە یاری پەیڤستاندا گەیشتمە «$title»! وشە کوردییەکان بدۆزەرەوە و کوردستان بناسە.'
          : 'Ez di lîstika Peyvistan de gihîştim «$title»! Peyvên Kurdî bibîne û Kurdistanê nas bike.';
  String categoryLabel(String category) {
    switch (category) {
      case 'landmark':
        return _s ? 'شوێنەواری مێژوویی' : 'Şûnwarê Dîrokî';
      case 'nature':
        return _s ? 'سروشتی کوردستان' : 'Xwezaya Kurdistanê';
      case 'poet':
        return _s ? 'شاعیر و ئەدیب' : 'Helbestvan û Nivîskar';
      case 'book':
        return _s ? 'شاکاری ئەدەبی' : 'Berhema Klasîk';
      case 'culture':
        return _s ? 'کەلەپوور و نەریت' : 'Çand û Kevneşopî';
      default:
        return _s ? 'کوردستان' : 'Kurdistan';
    }
  }

  // --- Level & Phase Complete ---
  List<String> get praiseWords =>
      _s
          ? const ['نایابە!', 'ئافەرین!', 'بژیت!', 'زۆر باشە!', 'سەرکەوتووبیت!']
          : const ['Bêhempa!', 'Aferîn!', 'Bijî!', 'Gelek Baş e!', 'Serkeftin!'];
  String get levelCompleteTitle => _s ? 'ئاستەکە تەواو بوو!' : 'Ast Temam Bû!';
  String get phaseCompleteTitle => _s ? 'قۆناغێکی نوێ کرایەوە!' : 'Beşeke Nû Vebû!';
  String get phaseChestReward => _s ? 'خەڵاتی تەواوکردنی قۆناغ' : 'Xelata Temamkirina Beşê';
  String get nextLevel => _s ? 'ئاستی دواتر' : 'Asta Din';
  String get doubleStarsAd => _s ? '٢ هێندە ئەستێرە (ڤیدیۆ)' : '2x Stêrk (Vîdyo)';

  // --- Store & RevenueCat IAP ---
  String get storeTitle => _s ? 'فرۆشگای ئەستێرە' : 'Firoşgeha Stêrkan';
  String get removeAdsTitle => _s ? 'لابردنی هەموو ڕیکلامەکان' : 'Hemû Reklaman Rake';
  String get removeAdsDesc =>
      _s
          ? 'بۆ هەمیشە ڕیکلامەکانی گووگڵ و پەنجەرەی ڕیکلامەکان لاببە و بێ پچڕان یاری بکە.'
          : 'Reklamên Google û paceyên reklaman herdem rake û bê navber bilîze.';
  String get starterPackTitle => _s ? 'پاکێجی دەستپێک' : 'Pakêta Destpêkê';
  String get starterPackDesc => _s ? 'لابردنی ڕیکلام + ٣٠٠ ئەستێرە' : 'Reklaman Rake + 300 Stêrk';
  String get mostPopular => _s ? 'باوترین' : 'Herî Bijarte';
  String get bestValue => _s ? 'باشترین نرخ' : 'Nirxê Herî Baş';
  String starsAmount(int count) => _s ? '$count ئەستێرە' : '$count Stêrk';
  String get freeStarsTitle => _s ? 'ئەستێرەی بێبەرامبەر' : 'Stêrkên Belaş';
  String get restorePurchases => _s ? 'گەڕاندنەوەی کڕینەکان' : 'Kirînan Vegerîne';
  String get purchaseSuccess => _s ? 'کڕینەکە بە سەرکەوتوویی ئەنجامدرا!' : 'Kirîn bi serkeftî pêk hat!';
  String get restoreSuccess => _s ? 'کڕینەکانت گەڕێندرانەوە.' : 'Kirînên te hatin vegerandin.';
  String get adFreeActive => _s ? 'یارییەکەت بێ ڕیکلامە ✓' : 'Lîstika te bê reklam e ✓';

  // --- Settings ---
  String get settingsTitle => _s ? 'ڕێکخستنەکان' : 'Mîheng';
  String get soundEffects => _s ? 'دەنگە کاریگەرەکان' : 'Dengên Lîstikê';
  String get backgroundMusic => _s ? 'مۆسیقای پاشبنەما' : 'Muzîka Paşxaneyê';
  String get hapticFeedback => _s ? 'لەرینەوەی دەستلێدان' : 'Lerizîn';
  String get dailyReminder => _s ? 'ئاگادارکردنەوەی ڕۆژانە' : 'Bîranîna Rojane';
  String get dialectLabel => _s ? 'زاراوە (سۆرانی / کورمانجی)' : 'Zarava (Soranî / Kurmancî)';
  String switchDialectConfirm(Dialect target) =>
      _s
          ? 'دڵنیایت دەتەوێت بگۆڕیت بۆ ${target.nativeName}؟ پێشکەوتنەکانت لە هەردوو زاراوەکەدا بە جیا دەپارێزرێن.'
          : 'Tu piştrast î ku dixwazî biguherî ser ${target.nativeName}? Pêşketina te di her du zaravayan de cuda tê parastin.';
  String get advertiseWithUs => _s ? 'ڕیکلام لەگەڵ ئێمە بکە' : 'Reklamê Bide';
  String get photoCredits => _s ? 'مافی وێنەکان و دەربارە' : 'Mafên Wêneyan û Derbarê';
  String get privacyPolicy => _s ? 'سیاسەتی پاراستنی نهێنی' : 'Polîtîkaya Nepeniyê';

  // --- Direct Sponsor & Ad Placeholder ---
  String get sponsoredBadge => _s ? 'شوێنی ڕیکلام' : 'CIHÊ REKLAMÊ';
  String get placeholderHeadline => _s ? 'شوێنی ڕیکلامەکەت لێرەیە!' : 'Cihê Reklama Te Li Vir E!';
  String get placeholderBody =>
      _s
          ? 'بزنس، فرۆشگا یان خزمەتگوزارییەکەت بە هەزاران یاریکەری کورد بناسێنە لە کوردستان و دەرەوەی وڵات.'
          : 'Karsazî, firoşgeh an xizmeta xwe bi hezaran lîstikvanên Kurd li Kurdistan û dîasporayê bide nasîn.';
  String get contactWhatsApp => _s ? 'پەیوەندی لە واتسئەپ' : 'Têkilî bi WhatsAppê';
  String get contactEmail => _s ? 'ناردنی ئیمەیڵ' : 'E-name Bişîne';
  String get skipAd => _s ? 'پەڕاندن' : 'Derbas Bike';
  String skipInSeconds(int sec) => _s ? 'پەڕاندن ($sec)' : 'Derbas ($sec)';
  String get whatsappInquiryPrefill =>
      _s
          ? 'سڵاو، دەمەوێت زانیاری وەربگرم دەربارەی دانانی ڕیکلام لە یاری پەیڤستان.'
          : 'Silav, ez dixwazim derbarê danîna reklamê di lîstika Peyvistan de agahî bistînim.';
}
Deliverable 2: First 30 Kurdish Cultural Phases (Sorani & Kurmanji Master JSON)
Save this file as tools/crossword_generator/phases_master.json. It covers 360 levels across 5 Worlds spanning Bashur, Bakur, Rojhelat, Rojava, Poets, Classic Books, Music, and Traditions. The Python pipeline in Deliverable 3 includes a split-phases command that automatically exports separate assets/data/sorani/phases.json and assets/data/kurmanji/phases.json files for Flutter.

JSON
[
  {
    "id": "phase_01_erbil_citadel",
    "order": 1,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/01_erbil_citadel.webp",
    "accentColorHex": "#D98A2B",
    "levelStart": 1,
    "levelEnd": 4,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "باشوور • هەولێر",
      "title": "قەڵای هەولێر",
      "shortTeaser": "یەکێک لە کۆنترین شارە بەردەوام ئاوەدانەکانی جیهان.",
      "fullStory": "قەڵای هەولێر لەسەر گردێکی مێژوویی بە بەرزی زیاتر لە ٣٠ مەتر لە ناوەندی شاری هەولێر هەڵکەوتووە. مێژووی نیشتەجێبوونی بەردەوام تێیدا دەگەڕێتەوە بۆ زیاتر لە ٦٠٠٠ ساڵ پێش ئێستا و لە ساڵی ٢٠١٤ لە لیستی کەلەپووری جیهانیی یونسکۆدا تۆمار کرا."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Başûr • Hewlêr",
      "title": "Keleha Hewlêrê",
      "shortTeaser": "Yek ji kevintirîn bajarên ku bê navber lê jiyan berdewam kiriye.",
      "fullStory": "Keleha Hewlêrê li ser girekî dîrokî yê zêdetirî 30 metre bilind li navenda bajarê Hewlêrê cih digire. Dîroka niştecîbûna wê ya bê navber vedigere zêdetirî 6000 sal berê û di sala 2014an de ket lîsteya mîrateya cîhanî ya UNESCOyê."
    }
  },
  {
    "id": "phase_02_amed_fortress",
    "order": 2,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/02_amed_fortress.webp",
    "accentColorHex": "#8C6239",
    "levelStart": 5,
    "levelEnd": 12,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "باکوور • ئامەد",
      "title": "قەڵای ئامەد و باخچەکانی هەوسەل",
      "shortTeaser": "شوورای بەردی ڕەشی بازاڵت و باخچە سەوزەکانی کەناری دیجلە.",
      "fullStory": "شوورای مێژوویی ئامەد بە درێژایی زیاتر لە پێنج کیلۆمەتر بە بەردی ڕەشی بازاڵت بنیاد نراوە و چەندین دەروازە و بورجی نەخشێنراوی تێدایە. لە تەنیشتی، باخچەکانی هەوسەل هەزاران ساڵە سەرچاوەی سەوزایی و کشتوکاڵن لە کەناری ڕووباری دیجلە."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Bakur • Amed",
      "title": "Keleha Amedê û Baxçeyên Hewselê",
      "shortTeaser": "Sûrên reş ên bazaltê û baxçeyên kesk ên li qeraxa Dîcleyê.",
      "fullStory": "Sûrên dîrokî yên Amedê bi dirêjahiya zêdetirî pênc kîlometreyan ji kevirên reş ên bazaltê hatine avakirin û xwedî gelek derî û bircên xemilandî ne. Li kêleka wê, Baxçeyên Hewselê bi hezaran salan e li qeraxa çemê Dîcleyê çavkaniya keskahiya bajêr in."
    }
  },
  {
    "id": "phase_03_hawraman",
    "order": 3,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/03_hawraman.webp",
    "accentColorHex": "#2E7D5B",
    "levelStart": 13,
    "levelEnd": 20,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "ڕۆژهەڵات و باشوور • هەورامان",
      "title": "هەورامان",
      "shortTeaser": "تەلارسازیی پلەپلەی شاخاوی و باخی هەنار و گوێز.",
      "fullStory": "ناوچەی هەورامان لە نێوان ڕۆژهەڵات و باشووری کوردستاندا بە گوندە بەردینە پلەپلەکانی ناسراوە، کە سەربانی هەر ماڵێک حەوشەی ماڵی سەرووترە. دیمەنی فەرهەنگیی هەورامان بەهۆی هاوسەنگی نێوان مرۆڤ و سروشتی شاخاوی، لە یونسکۆدا تۆمار کراوە."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Rojhilat û Başûr • Hewraman",
      "title": "Hewraman",
      "shortTeaser": "Mîmariya pêpelûkî ya çiyayî û baxên hinar û gûzan.",
      "fullStory": "Herêma Hewramanê li navbera Rojhilat û Başûrê Kurdistanê bi gundên xwe yên kevirî yên pêpelûkî tê nasîn, ku banê her malekê hewşa mala jorîn e. Dîmena çandî ya Hewramanê ji ber ahenga di navbera mirov û xwezaya çiyayî de li UNESCOyê hatiye tomarkirin."
    }
  },
  {
    "id": "phase_04_amedi",
    "order": 4,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/04_amedi.webp",
    "accentColorHex": "#3B7A9E",
    "levelStart": 21,
    "levelEnd": 32,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "باشوور • دهۆک",
      "title": "ئامێدی",
      "shortTeaser": "شارێکی دێرین لەسەر لووتکەی شاخێکی تەخت لە ناو هەورەکاندا.",
      "fullStory": "ئامێدی لەسەر بەرزایی شاخێکی سەخت و تەخت هەڵکەوتووە و سەردەمانێک پایتەختی میرنشینی بادینان بووە. بە دەروازە مێژووییەکەی، منارەی کۆن و خوێندنگەی قوبەهان ناسراوە و دیمەنێکی ئەفسووناوی بەسەر دۆڵی سپنەدا هەیە."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Başûr • Dihok",
      "title": "Amêdî",
      "shortTeaser": "Bajarekî kevnar li ser bilindahiya çiyayekî rast di nav ewran de.",
      "fullStory": "Amêdî li ser serê çiyayekî asê û rast hatiye avakirin û demekê paytexta Mîrektiya Badînan bû. Bi Deriyê Bahdînan, minareya xwe ya kevin û Medreseya Qubehan tê nasîn û dîmeneke bêhempa li ser geliyê Sipneyê pêşkêş dike."
    }
  },
  {
    "id": "phase_05_mardin",
    "order": 5,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/05_mardin.webp",
    "accentColorHex": "#C88D48",
    "levelStart": 33,
    "levelEnd": 44,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "باکوور • مێردین",
      "title": "مێردین",
      "shortTeaser": "شاری بەردی زێڕین کە دەڕوانێت بەسەر دەشتی میزۆپۆتامیادا.",
      "fullStory": "مێردین بە کۆڵانە بەردینە تەسکەکان و خانووە نەخشێنراوەکانی لە بەردی زەردی هەنگوینی بەناوبانگە. لەسەر لاپاڵی شاخێکەوە دەڕوانێتە سەر دەشتی بەرینی میزۆپۆتامیا و سەدان ساڵە سیمبولی پێکەوەژیانی زمان و ئایینە جیاوازەکانە."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Bakur • Mêrdîn",
      "title": "Mêrdîn",
      "shortTeaser": "Bajarê kevirên zêrîn ku li deşta Mezopotamyayê dinêre.",
      "fullStory": "Mêrdîn bi kuçeyên xwe yên kevirî û avahiyên ji kevirên zer ên neqişandî navdar e. Ji pala çiyayekî li deşta fireh a Mezopotamyayê dinêre û bi sedsalan e bûye sembola jiyana hevbeş a çand, ziman û baweriyên cuda."
    }
  },
  {
    "id": "phase_06_qamishlo",
    "order": 6,
    "worldId": "world_01_cities",
    "category": "landmark",
    "imageAsset": "assets/images/phases/06_qamishlo.webp",
    "accentColorHex": "#B5653A",
    "levelStart": 45,
    "levelEnd": 56,
    "sorani": {
      "worldTitle": "شار و قەڵا دێرینەکان",
      "regionTag": "ڕۆژئاوا • جزیرە",
      "title": "قامشلۆ",
      "shortTeaser": "دڵی فەرهەنگی و ئەدەبیی ڕۆژئاوای کوردستان.",
      "fullStory": "قامشلۆ گەورەترین شاری جزیرەی ڕۆژئاوای کوردستانە و لە کەناری چەمی جەقجەقدا هەڵکەوتووە. بە بازاڕە زیندووەکانی، کۆڕە ئەدەبییەکان، مۆسیقای کوردی و میواندۆستیی دانیشتووانەکەی ناسراوە و یادگاریی چەندین شاعیری مەزنی تێدایە."
    },
    "kurmanji": {
      "worldTitle": "Bajar û Kelehên Kevnar",
      "regionTag": "Rojava • Cizîr",
      "title": "Qamişlo",
      "shortTeaser": "Dilê çandî û wêjeyî yê Rojavayê Kurdistanê.",
      "fullStory": "Qamişlo bajarê herî mezin ê herêma Cizîra Rojavayê Kurdistanê ye û li ser çemê Ceqceqê hatiye avakirin. Bi bazarên xwe yên zindî, civatên helbest û muzîka Kurdî û mêvanperweriya xelkê xwe tê nasîn û bîranîna gelek nivîskarên mezin dihewîne."
    }
  },
  {
    "id": "phase_07_zagros",
    "order": 7,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/07_zagros.webp",
    "accentColorHex": "#2C6E63",
    "levelStart": 57,
    "levelEnd": 68,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "کوردستان • زنجیرەچیای زاگرۆس",
      "title": "چیاکانی زاگرۆس",
      "shortTeaser": "بڕبڕەی پشتی کوردستان و لانکەی یەکەم کشتوکاڵی مرۆڤایەتی.",
      "fullStory": "زنجیرەچیای سەرکەشی زاگرۆس بە دارستانە بەڕووە چڕەکان و کانییە سازگارەکانیەوە زیاتر لە ١٥٠٠ کیلۆمەتر درێژ دەبێتەوە. ئەم چیایانە لە سەردەمی بەردینەوە پەناگەی مرۆڤ و سەرچاوەی هەڵقوڵانی ڕووبارە گەورەکانی ناوچەکەن."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Kurdistan • Çiyayên Zagrosê",
      "title": "Çiyayên Zagrosê",
      "shortTeaser": "Stûna pişta Kurdistanê û dergûşa çandiniya yekem a mirovahiyê.",
      "fullStory": "Zincîreçiyayên bilind ên Zagrosê bi daristanên xwe yên berûyê û kaniyên zelal zêdetirî 1500 kîlometreyan dirêj dibin. Ev çiya ji serdemên kevnar ve warê mirovahiyê û çavkaniya çemên mezin ên herêmê ne."
    }
  },
  {
    "id": "phase_08_lake_van",
    "order": 8,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/08_lake_van.webp",
    "accentColorHex": "#1F78B4",
    "levelStart": 69,
    "levelEnd": 80,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "باکوور • وان",
      "title": "گۆلی وان و دوورگەی ئاختامار",
      "shortTeaser": "ئاوێنەی شینی شاخە بەفراوییەکان و گوڵی بادەم لە بەهاردا.",
      "fullStory": "گۆلی وان گەورەترین دەریاچەی باکووری کوردستانە و بە ئاوە شینە قووڵەکەی و چیا بەفراوییەکانی دەوروبەری دەناسرێتەوە. لە ناوەڕاستیدا دوورگەی ئاختامار هەیە کە لە بەهاردا بە گوڵی سپی و پەمەیی دارە بادەمەکان دەڕازێتەوە."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Bakur • Wan",
      "title": "Gola Wanê û Girava Axtamarê",
      "shortTeaser": "Neynika şîn a çiyayên bi berf û kulîlkên behîvan di biharê de.",
      "fullStory": "Gola Wanê gola herî mezin a Bakurê Kurdistanê ye û bi ava xwe ya şîn a kûr û çiyayên bilind ên derdorê tê nasîn. Di nav golê de Girava Axtamarê heye ku her biharê bi kulîlkên spî û pembe yên darên behîvan dixemile."
    }
  },
  {
    "id": "phase_09_ararat",
    "order": 9,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/09_ararat.webp",
    "accentColorHex": "#4B6A88",
    "levelStart": 81,
    "levelEnd": 92,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "باکوور • ئاگری",
      "title": "چیای ئاگری",
      "shortTeaser": "بەرزترین لووتکەی سپیپۆشی ناوچەکە بە بەرزی ٥١٣٧ مەتر.",
      "fullStory": "چیای ئاگری بە دوو لووتکەی گەورە و بچووک و کڵاوە بەفرینە هەمیشەییەکەیەوە لە دووریی چەندین کیلۆمەترەوە دەبینرێت. لە ئەفسانە و فۆلکلۆری کوردیدا هێمای شکۆ، خۆڕاگری و گەورەیی سروشتی کوردستانە."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Bakur • Agirî",
      "title": "Çiyayê Agirî",
      "shortTeaser": "Bilindtirîn lûtkeya spîpoş a herêmê bi bilindahiya 5137 metreyan.",
      "fullStory": "Çiyayê Agirî bi her du lûtkeyên xwe yên mezin û biçûk û berfa xwe ya herdemî ji dûr ve xuya dike. Di efsane, stran û folklora Kurdî de sembola serbilindî, berxwedan û mezinahiya xwezaya Kurdistanê ye."
    }
  },
  {
    "id": "phase_10_zarivar",
    "order": 10,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/10_zarivar.webp",
    "accentColorHex": "#2A8C82",
    "levelStart": 93,
    "levelEnd": 104,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "ڕۆژهەڵات • مەریوان",
      "title": "گۆلی زرێبار",
      "shortTeaser": "گەوهەری ئاوی شیرینی مەریوان لە باوەشی چیا سەوزەکاندا.",
      "fullStory": "گۆلی زرێبار لە ڕۆژئاوای شاری مەریوان هەڵکەوتووە و بەهۆی ئەوەی ئاوەکەی لە کانییەکانی بنی گۆلەکەوە هەڵدەقوڵێت، بە یەکێک لە ناوازەترین دەریاچە ئاو شیرینەکان دادەنرێت. لانکەی چەندین جۆر باڵندەی کۆچەری و نیلووفەڕی ئاوییە."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Rojhilat • Merîwan",
      "title": "Gola Zrêbarê",
      "shortTeaser": "Cewhera ava şîrîn a Merîwanê di hembêza çiyayên kesk de.",
      "fullStory": "Gola Zrêbarê li rojavayê bajarê Merîwanê cih digire û ji ber ku ava wê ji kaniyên binê golê dertê, yek ji golên herî taybet ên ava şîrîn e. Warê gelek cureyên çûkên koçber û kulîlkên avî ye."
    }
  },
  {
    "id": "phase_11_gali_ali_beg",
    "order": 11,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/11_gali_ali_beg.webp",
    "accentColorHex": "#2684A5",
    "levelStart": 105,
    "levelEnd": 116,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "باشوور • سۆران",
      "title": "تاڤگەی گەلی عەلی بەگ",
      "shortTeaser": "دۆڵێکی قووڵ و تاڤگەیەکی سارد لە نێوان چیا سەرکەشەکانی کۆڕەک و برادۆست.",
      "fullStory": "گەلی عەلی بەگ یەکێکە لە بەناوبانگترین سەیرانگە و تاڤگەکانی باشووری کوردستان کە بە درێژایی ١٢ کیلۆمەتر بە نێوان چیای کۆڕەک و برادۆستدا تێدەپەڕێت. دەنگی خوڕەی ئاو و هەوای فێنکی لە هاویندا هەزاران گەشتیار بۆ لای خۆی ڕادەکێشێت."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Başûr • Soran",
      "title": "Sûlava Geliyê Elî Begê",
      "shortTeaser": "Geliyekî kûr û sûlaveke hênik di navbera çiyayên Korek û Biradostê de.",
      "fullStory": "Geliyê Elî Begê yek ji sûlav û seyrangehên herî navdar ên Başûrê Kurdistanê ye ku 12 kîlometreyan di navbera çiyayên Korek û Biradostê re derbas dibe. Dengê avê û hewaya wê ya hênik di havînê de bi hezaran geştyaran dikişîne."
    }
  },
  {
    "id": "phase_12_afrin",
    "order": 12,
    "worldId": "world_02_nature",
    "category": "nature",
    "imageAsset": "assets/images/phases/12_afrin.webp",
    "accentColorHex": "#5C8A3D",
    "levelStart": 117,
    "levelEnd": 128,
    "sorani": {
      "worldTitle": "سروشتی کوردستان",
      "regionTag": "ڕۆژئاوا • چیای کورمێنج",
      "title": "باخەکانی زەیتوونی عەفرین",
      "shortTeaser": "گردە سەوزەکانی دار زەیتوون و بۆنی سابوونی خۆماڵیی غار.",
      "fullStory": "ناوچەی عەفرین و چیای کورمێنج بە ملیۆنان داری زەیتوون ناسراون کە تەمەنی هەندێکیان دەگاتە سەدان ساڵ. لە وەرزی پاییزدا ڕنینەوەی زەیتوون دەبێتە جەژنێکی خێزانی و گۆرانیی فۆلکلۆری لە ناو باخەکاندا دەنگ دەداتەوە."
    },
    "kurmanji": {
      "worldTitle": "Xwezaya Kurdistanê",
      "regionTag": "Rojava • Çiyayê Kurmênc",
      "title": "Baxên Zeytûnan ên Efrînê",
      "shortTeaser": "Girên kesk ên darên zeytûnê û bêhna sabûna xwezayî ya xarê.",
      "fullStory": "Herêma Efrînê û Çiyayê Kurmênc bi bi mîlyonan darên xwe yên zeytûnan navdar in ku temenê hinekan digihîje sedsalan. Di payîzê de çinîna zeytûnan dibe şahiyeke malbatî û stranên folklorî li nav baxan deng vedidin."
    }
  },
  {
    "id": "phase_13_sulaymaniyah",
    "order": 13,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/13_sulaymaniyah.webp",
    "accentColorHex": "#9E5A3C",
    "levelStart": 129,
    "levelEnd": 140,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "باشوور • سلێمانی",
      "title": "سلێمانی و چیای گۆیژە",
      "shortTeaser": "پایتەختی ڕۆشنبیری، چایخانەی شەعب و مەڵبەندی شیعر و ڕۆژنامەگەری.",
      "fullStory": "شاری سلێمانی لە ساڵی ١٧٨٤ لەلایەن ئیبراهیم پاشای بابانەوە لە بناری چیای ئەزمەڕ و گۆیژەدا بنیاد نرا. هەر لە سەرەتاوە بووە مەڵبەندی گەشەکردنی ئەدەبی کوردی، مۆسیقا، کتێبخانە و بیری نوێخوازی."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Başûr • Silêmanî",
      "title": "Silêmanî û Çiyayê Goyjeyê",
      "shortTeaser": "Paytexta çandê, çayxaneyên dîrokî û navenda helbest û rojnamegeriyê.",
      "fullStory": "Bajarê Silêmaniyê di sala 1784an de ji aliyê Îbrahîm Paşayê Baban ve li quntara çiyayên Ezmer û Goyjeyê hate avakirin. Ji destpêkê ve bû navenda geşbûna wêjeya Kurdî, muzîk, pirtûkxane û ramana nûjen."
    }
  },
  {
    "id": "phase_14_hasankeyf",
    "order": 14,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/14_hasankeyf.webp",
    "accentColorHex": "#A67B5B",
    "levelStart": 141,
    "levelEnd": 152,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "باکوور • ئێلح (باتمان)",
      "title": "حەسەنکێف (هەسکیف)",
      "shortTeaser": "ئەشکەوتە تاشراوەکان و یادگاری ١٢ هەزار ساڵەی کەناری دیجلە.",
      "fullStory": "حەسەنکێف بە هەزاران ئەشکەوتی دەستکردی ناو تاشەبەردەکان، پردە مێژووییەکەی سەر دیجلە و قەڵا سەرکەشەکەیەوە یەکێک لە کۆنترین ناوەندە مێژووییەکانی میزۆپۆتامیای سەروو بووە و مێژووی زیاتر لە دە شارستانیەت دەگێڕێتەوە."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Bakur • Êlih",
      "title": "Heskîf",
      "shortTeaser": "Şikeftên kevirî û bîranîna 12 hezar salî ya li ser çemê Dîcleyê.",
      "fullStory": "Heskîf bi bi hezaran şikeftên xwe yên di nav zinaran de, pira xwe ya dîrokî ya li ser Dîcleyê û keleha xwe ya bilind yek ji navendên herî kevnar ên Mezopotamyaya Jorîn e û şopên zêdetirî deh şaristaniyan hildigire."
    }
  },
  {
    "id": "phase_15_sanandaj",
    "order": 15,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/15_sanandaj.webp",
    "accentColorHex": "#7D4E57",
    "levelStart": 153,
    "levelEnd": 164,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "ڕۆژهەڵات • سنە",
      "title": "سنە و چیای ئاویەر",
      "shortTeaser": "شاری دەف و مۆسیقا، کۆشکی خەسرەوئاوا و دۆستایەتی.",
      "fullStory": "سنە پایتەختی مێژوویی میرنشینی ئەردەڵان بووە و بە شاری داهێنەری مۆسیقا لە لایەن یونسکۆوە ناسێنراوە. کۆشکی خەسرەوئاوا، بازاڕی مێژوویی سنە و پارکی دارستانی ئاویەر لە دیارترین هێما جوانەکانی ئەم شارەن."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Rojhilat • Sine",
      "title": "Sine û Çiyayê Awyerê",
      "shortTeaser": "Bajarê def û muzîkê, Koşka Xesrewava û dilgermiyê.",
      "fullStory": "Sine paytexta dîrokî ya Mîrektiya Erdelanê bû û ji aliyê UNESCOyê ve wekî bajarê dahêner ê muzîkê hatiye naskirin. Koşka Xesrewava, bazara kevnar a Sineyê û çiyayê Awyerê ji nîşanên herî bedew ên vî bajarî ne."
    }
  },
  {
    "id": "phase_16_mahabad",
    "order": 16,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/16_mahabad.webp",
    "accentColorHex": "#3E6B48",
    "levelStart": 165,
    "levelEnd": 176,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "ڕۆژهەڵات • موکریان",
      "title": "مەهاباد",
      "shortTeaser": "مەڵبەندی ئەدەبی موکریان، چوارچرا و هونەری ڕەسەن.",
      "fullStory": "شاری مەهاباد لە ناوچەی موکریان بە مێژووە دەوڵەمەندەکەی، گۆڕەپانی چوارچرا و بەنداوی جوانەکەی دەناسرێتەوە. ئەم شارە لانکەی چەندین شاعیر، وەرگێڕ و هونەرمەندی گەورەی وەک هەژار، هێمن و محەمەد ماملێ بووە."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Rojhilat • Mukriyan",
      "title": "Mehabad",
      "shortTeaser": "Navenda wêjeya Mukriyanê, Çarçira û hunera resen.",
      "fullStory": "Bajarê Mehabadê li herêma Mukriyanê bi dîroka xwe ya dewlemend, Meydana Çarçirayê û bendava xwe ya bedew tê nasîn. Ev bajar warê gelek helbestvan, wergêr û hunermendên mezin ên wekî Hejar, Hêmin û Mihemed Mamlê bûye."
    }
  },
  {
    "id": "phase_17_akre",
    "order": 17,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/17_akre.webp",
    "accentColorHex": "#D96B27",
    "levelStart": 177,
    "levelEnd": 188,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "باشوور • ئاکرێ",
      "title": "ئاکرێ",
      "shortTeaser": "پایتەختی مەشخەڵانی نەورۆز و خانووە هەڵواسراوەکانی بناری شاخ.",
      "fullStory": "شاری دێرینی ئاکرێ لەسەر لاپاڵی چیا وەک قەڵایەکی سپی دەدرەوشێتەوە و بە باخە هەنجیر و هەنارەکانی ناسراوە. هەموو ساڵێک لە ئێوارەی نەورۆزدا، هەزاران گەنج بە مەشخەڵی ئاگرەوە سەردەکەونە سەر چیاکانی و دیمەنێکی جیهانی دروست دەکەن."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Başûr • Akrê",
      "title": "Akrê",
      "shortTeaser": "Paytexta meşaleyên Newrozê û xaniyên li pala çiyê.",
      "fullStory": "Bajarê kevnar ê Akrê li pala çiyê mîna keleheke spî dibiriqe û bi baxên xwe yên hêjîr û hinaran navdar e. Her sal êvara Newrozê bi hezaran ciwan bi meşaleyên agir hildikişin ser çiyayên wê û dîmeneke cîhanî diafirînin."
    }
  },
  {
    "id": "phase_18_nemrut",
    "order": 18,
    "worldId": "world_03_heritage",
    "category": "landmark",
    "imageAsset": "assets/images/phases/18_nemrut.webp",
    "accentColorHex": "#B36A3E",
    "levelStart": 189,
    "levelEnd": 200,
    "sorani": {
      "worldTitle": "دڵی مێژوو و شارستانیەت",
      "regionTag": "باکوور • سەمسوور (ئادیامان)",
      "title": "چیای نەمروود",
      "shortTeaser": "پەیکەرە زەبەلاحەکان لە بەرزایی ٢١٣٤ مەتردا لە کاتی خۆرهەڵاتن.",
      "fullStory": "لەسەر لووتکەی چیای نەمروود، پەیکەرە بەردینە مەزنەکانی شانشینی کۆماجین زیاتر لە دوو هەزار ساڵە بەرەو ئاسمان و خۆرهەڵاتن دەڕوانن. ئەم شوێنەوارە جیهانییەی یونسکۆ بە جوانترین دیمەنی خۆرهەڵاتن و خۆرئاوابوون ناسراوە."
    },
    "kurmanji": {
      "worldTitle": "Dilê Dîrok û Şaristaniyê",
      "regionTag": "Bakur • Semsûr",
      "title": "Çiyayê Nemrûdê",
      "shortTeaser": "Peykerên mezin li bilindahiya 2134 metreyan di hilatina rojê de.",
      "fullStory": "Li ser lûtkeya Çiyayê Nemrûdê, peykerên kevirî yên mezin ên Şahnişîna Komagenê zêdetirî du hezar sal in li rojhilatinê dinêrin. Ev şûnwarê mîrateya UNESCOyê bi dîmenên xwe yên bêhempa yên hilatin û avabûna rojê navdar e."
    }
  },
  {
    "id": "phase_19_ehmede_xani",
    "order": 19,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/19_ehmede_xani.webp",
    "accentColorHex": "#7A542E",
    "levelStart": 201,
    "levelEnd": 212,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٦٥٠ – ١٧٠٧",
      "title": "ئەحمەدی خانی",
      "shortTeaser": "فەیلەسووف، شاعیر و دانەری یەکەم فەرهەنگی شیعری بۆ منداڵان.",
      "fullStory": "ئەحمەدی خانی یەکێکە لە مەزنترین بیرمەند و شاعیرانی کورد کە لە شاری بایەزید ژیاوە. جگە لە شاکاری «مەم و زین»، فەرهەنگی «نۆبارا بچووکان»ی بە شیعر نووسی بۆ ئەوەی منداڵانی کورد بە زمانی دایکی خۆیان بخوێنن و فێر بن."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1650 – 1707",
      "title": "Ehmedê Xanî",
      "shortTeaser": "Feylesof, helbestvan û nivîskarê yekem ferhenga helbestî ji bo zarokan.",
      "fullStory": "Ehmedê Xanî yek ji mezintirîn ramangêr û helbestvanên Kurd e ku li Bazîdê jiyaye. Ji bilî şahesera «Mem û Zîn», wî ferhenga «Nûbara Biçûkan» bi helbestî nivîsand da ku zarokên Kurd bi zimanê xwe yê dayikê bixwînin û fêr bibin."
    }
  },
  {
    "id": "phase_20_melaye_ciziri",
    "order": 20,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/20_melaye_ciziri.webp",
    "accentColorHex": "#5E4B8B",
    "levelStart": 213,
    "levelEnd": 224,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٥٧٠ – ١٦٤٠",
      "title": "مەلای جزیری",
      "shortTeaser": "پێشەنگی شیعری کلاسیک و عیرفانیی کوردی لە جزیرەی بۆتان.",
      "fullStory": "شێخ ئەحمەد ناسراو بە مەلای جزیری لە جزیرەی بۆتان ژیاوە و دیوانە مەزنەکەی بە لوتکەی زمانەوانی، عەشق و عیرفان لە شیعری کلاسیکی کوردیدا دادەنرێت. شیعرەکانی تا ئەمڕۆش بە ئاوازی ڕەسەنی کوردی دەوترێنەوە."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1570 – 1640",
      "title": "Melayê Cizîrî",
      "shortTeaser": "Pêşengê helbesta klasîk û îrfanî ya Kurdî li Cizîra Botan.",
      "fullStory": "Şêx Ehmed ê bi navê Melayê Cizîrî li Cizîra Botan jiyaye û dîwana wî ya mezin lûtkeya ziman, evîn û îrfanê di helbesta klasîk a Kurdî de ye. Helbestên wî heta îro jî bi awazên resen ên Kurdî tên xwendin û gotin."
    }
  },
  {
    "id": "phase_21_nali",
    "order": 21,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/21_nali.webp",
    "accentColorHex": "#33658A",
    "levelStart": 225,
    "levelEnd": 236,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٨٠٠ – ١٨٧٧",
      "title": "نالی",
      "shortTeaser": "دامەزرێنەری قوتابخانەی شیعری بابان و ئەندازیاری زمانی سۆرانی.",
      "fullStory": "مەلا خدر کوڕی ئەحمەدی شاوەیسی میکایلی ناسراو بە «نالی» لە شارەزوور لەدایک بووە. نالی زمانی کوردیی ناوەندی گەیاندە لوتکەی بەرزی شیعری و نامە شیعرییە بەناوبانگەکەی بۆ سالم و یادکردنی سلێمانی لە شاکارەکانی ئەدەبی کوردییە."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1800 – 1877",
      "title": "Nalî",
      "shortTeaser": "Damezrînerê dibistana helbesta Babanê û hostayê zimanê Soranî.",
      "fullStory": "Mela Xidirê Şaweysê Mîkayîlî ku bi navê «Nalî» tê nasîn li Şarezûrê ji dayik bûye. Nalî zimanê Kurdiya Navendî gihand asteke bilind a wêjeyî û nameya wî ya helbestî ya ji bo Salim û bîranîna Silêmaniyê yek ji şaheserên wêjeya Kurdî ye."
    }
  },
  {
    "id": "phase_22_cegerxwin",
    "order": 22,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/22_cegerxwin.webp",
    "accentColorHex": "#A8383B",
    "levelStart": 237,
    "levelEnd": 248,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٩٠٣ – ١٩٨٤",
      "title": "جگەرخوێن",
      "shortTeaser": "دەنگی هیوا، زانست و نیشتمانپەروەری لە شیعری هاوچەرخدا.",
      "fullStory": "شێخمووس حەسەن ناسراو بە جگەرخوێن هەشت دیوانی شیعری، فەرهەنگ و ڕێزمانی کوردیی نووسیوە. شیعرە پڕ لە سۆز و وزەکانی بۆ خوێندن، یەکڕیزی و جوانیی کوردستان بوونەتە هەوێنی دەیان گۆرانیی نەمری کوردی."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1903 – 1984",
      "title": "Cegerxwîn",
      "shortTeaser": "Dengê hêvî, zanist û welatparêziyê di helbesta hemdem de.",
      "fullStory": "Şêxmûs Hesen ê bi nasnavê Cegerxwîn heşt dîwanên helbestan, ferheng û rêzimana Kurdî nivîsandine. Helbestên wî yên tijî coş ji bo xwendin, yekîtî û bedewiya Kurdistanê bûne çavkaniya bi dehan stranên nemir ên Kurdî."
    }
  },
  {
    "id": "phase_23_sherko_bekas",
    "order": 23,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/23_sherko_bekas.webp",
    "accentColorHex": "#2F5D62",
    "levelStart": 249,
    "levelEnd": 260,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٩٤٠ – ٢٠١٣",
      "title": "شێرکۆ بێکەس",
      "shortTeaser": "ئیمپراتۆری شیعری نوێی کوردی و خاوەنی خەڵاتی توخۆلسکی.",
      "fullStory": "شێرکۆ بێکەس یەکێکە لە دیارترین شاعیرە نوێخوازەکانی کورد کە زیاتر لە ٤٠ دیوانی شیعری بڵاو کردووەتەوە و بەرهەمەکانی بۆ زیاتر لە ١٥ زمان وەرگێڕدراون. بە شیعرەکانی دەربارەی ئازادی، سروشت و مرۆڤدۆستی ناسراوە."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1940 – 2013",
      "title": "Şêrko Bêkes",
      "shortTeaser": "Împaratorê helbesta nûjen a Kurdî û xwediyê Xelata Tucholsky.",
      "fullStory": "Şêrko Bêkes yek ji helbestvanên herî navdar ên nûjen ên Kurd e ku zêdetirî 40 pirtûkên helbestan weşandine û berhemên wî ji bo zêdetirî 15 zimanan hatine wergerandin. Bi helbestên xwe yên li ser azadî, xweza û mirovahiyê tê nasîn."
    }
  },
  {
    "id": "phase_24_mesture_erdelan",
    "order": 24,
    "worldId": "world_04_poets",
    "category": "poet",
    "imageAsset": "assets/images/phases/24_mesture_erdelan.webp",
    "accentColorHex": "#8F4F6E",
    "levelStart": 261,
    "levelEnd": 272,
    "sorani": {
      "worldTitle": "ئەستێرەکانی ئەدەبی کوردی",
      "regionTag": "کوردستان • ١٨٠٥ – ١٨٤٨",
      "title": "مەستوورەی ئەردەڵان",
      "shortTeaser": "یەکەم ژنە مێژوونووسی ڕۆژهەڵاتی ناوەڕاست و شاعیرێکی بلیمەت.",
      "fullStory": "ماهشەرەف خانمی کوردستانی ناسراو بە مەستوورەی ئەردەڵان لە سنە لەدایک بووە و لە تەمەنێکی کورتدا دیوانی شیعر و کتێبی «مێژووی ئەردەڵان»ی نووسی. وەک یەکێک لە ژنە پێشەنگەکانی زانست و ئەدەب لە مێژووی کوردستاندا دەناسرێت."
    },
    "kurmanji": {
      "worldTitle": "Stêrkên Wêjeya Kurdî",
      "regionTag": "Kurdistan • 1805 – 1848",
      "title": "Mestûre Erdelan",
      "shortTeaser": "Yekem dîroknasa jin a Rojhilata Navîn û helbestvaneke jêhatî.",
      "fullStory": "Mahşeref Xanîma Kurdistanî ya bi navê Mestûre Erdelan li Sineyê ji dayik bûye û di temenekî kurt de dîwana helbestan û pirtûka «Dîroka Erdelanê» nivîsand. Wekî yek ji jinên pêşeng ên zanist û wêjeyê di dîroka Kurdistanê de tê nasîn."
    }
  },
  {
    "id": "phase_25_mem_u_zin",
    "order": 25,
    "worldId": "world_05_culture",
    "category": "book",
    "imageAsset": "assets/images/phases/25_mem_u_zin.webp",
    "accentColorHex": "#993D52",
    "levelStart": 273,
    "levelEnd": 284,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "ئەدەبی کلاسیک • ١٦٩٢",
      "title": "مەم و زین",
      "shortTeaser": "داستانی نەمری ئەڤین، وەفاداری و فەلسەفەی ئەحمەدی خانی.",
      "fullStory": "داستانی «مەم و زین» بە زیاتر لە ٢٦٠٠ بەیتە شیعر لە لایەن ئەحمەدی خانییەوە نووسراوەتەوە و بە شاکاری نیشتمانیی ئەدەبی کوردی دادەنرێت. چیرۆکی ئەڤینی پاک و ڕۆحیی مەم و زین لە جەژنی نەورۆزدا دەست پێ دەکات و بووەتە هێمای کەلتووری کوردی."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Wêjeya Klasîk • 1692",
      "title": "Mem û Zîn",
      "shortTeaser": "Destana nemir a evîn, wefadarî û felsefeya Ehmedê Xanî.",
      "fullStory": "Destana «Mem û Zîn» bi zêdetirî 2600 malikên helbestî ji aliyê Ehmedê Xanî ve hatiye nivîsandin û şahesera neteweyî ya wêjeya Kurdî ye. Çîroka evîna paqij a Mem û Zîn di cejna Newrozê de dest pê dike û bûye sembola çanda Kurdî."
    }
  },
  {
    "id": "phase_26_sharafnama",
    "order": 26,
    "worldId": "world_05_culture",
    "category": "book",
    "imageAsset": "assets/images/phases/26_sharafnama.webp",
    "accentColorHex": "#6B4F3B",
    "levelStart": 285,
    "levelEnd": 296,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "مێژوو • ١٥٩٧",
      "title": "شەرەفنامە",
      "shortTeaser": "یەکەم سەرچاوەی گشتگیری مێژووی میرنشینە کوردییەکان.",
      "fullStory": "کتێبی «شەرەفنامە» لە ساڵی ١٥٩٧ لە لایەن میر شەرەفخانی بەدلیسییەوە تەواو کراوە. ئەم شاکارە مێژووییە باسی جوگرافیا، دابونەریت و مێژووی میرنشینە کوردییەکان دەکات و بە بناغەی مێژوونووسینی کورد دادەنرێت."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Dîrok • 1597",
      "title": "Şerefname",
      "shortTeaser": "Yekem çavkaniya berfireh a dîroka mîrektiyên Kurdan.",
      "fullStory": "Pirtûka «Şerefname» di sala 1597an de ji aliyê Mîr Şerefxanê Bedlîsî ve hatiye temamkirin. Ev berhema girîng behsa erdnîgarî, kevneşopî û dîroka mîrektiyên Kurdan dike û wekî bingeha dîroknivîsiya Kurdî tê pejirandin."
    }
  },
  {
    "id": "phase_27_newroz",
    "order": 27,
    "worldId": "world_05_culture",
    "category": "culture",
    "imageAsset": "assets/images/phases/27_newroz.webp",
    "accentColorHex": "#E05A2B",
    "levelStart": 297,
    "levelEnd": 308,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "جەژنی نیشتمانی • ٢١ی ئازار",
      "title": "جەژنی نەورۆز",
      "shortTeaser": "سەری ساڵی کوردی، ئاگری سەرکەوتن و هاتنی بەهار.",
      "fullStory": "نەورۆز واتە «ڕۆژی نوێ»، جەژنی نەتەوەیی کورد و سەرەتای بەهارە کە لە ٢١ی ئازاردا بە داگیرساندنی ئاگر، پۆشینی جلی ڕەنگاوڕەنگی کوردی و هەڵپەڕکێ لە ناو سروشتدا پیرۆز دەکرێت و هێمای نوێبوونەوە و هیوایە."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Cejna Neteweyî • 21ê Adarê",
      "title": "Cejna Newrozê",
      "shortTeaser": "Sersala Kurdî, agirê azadiyê û hatina biharê.",
      "fullStory": "Newroz tê wateya «Roja Nû», cejna neteweyî ya Kurdan û destpêka biharê ye ku di 21ê Adarê de bi vêxistina agir, lixwekirina cilên rengîn ên Kurdî û govendê di nav xwezayê de tê pîrozkirin û sembola nûbûn û hêviyê ye."
    }
  },
  {
    "id": "phase_28_dengbej",
    "order": 28,
    "worldId": "world_05_culture",
    "category": "culture",
    "imageAsset": "assets/images/phases/28_dengbej.webp",
    "accentColorHex": "#7F5A3B",
    "levelStart": 309,
    "levelEnd": 320,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "کەلەپووری زارەکی • کوردستان",
      "title": "هونەری دەنگبێژی",
      "shortTeaser": "کتێبخانەی زیندووی مێژوو، داستان و سۆزی کوردی لە ڕێگەی دەنگەوە.",
      "fullStory": "دەنگبێژەکان لە دیوەخان و کۆڕە کوردەوارییەکاندا بێ ئامێری مۆسیقا و تەنها بە هێزی دەنگ و وشە، داستانەکانی ئەڤین، قارەمانێتی و مێژووی نەوەکانیان پاراستووە. دیوانە دەنگبێژییەکان یادەوەری زیندووی زمانی کوردین."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Kelepora Devkî • Kurdistan",
      "title": "Hunera Dengbêjiyê",
      "shortTeaser": "Pirtûkxaneya zindî ya dîrok, destan û hestên Kurdî bi rêya deng.",
      "fullStory": "Dengbêjan di dîwan û civatên Kurdan de bê amûrên muzîkê, tenê bi hêza deng û peyvên xwe destanên evîn, mêrxasî û bîranînên gelê xwe parastine. Kilamên dengbêjan hafizeya zindî ya ziman û çanda Kurdî ne."
    }
  },
  {
    "id": "phase_29_tenbur_daf",
    "order": 29,
    "worldId": "world_05_culture",
    "category": "culture",
    "imageAsset": "assets/images/phases/29_tenbur_daf.webp",
    "accentColorHex": "#B87A2E",
    "levelStart": 321,
    "levelEnd": 336,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "مۆسیقای ڕەسەن • کوردستان",
      "title": "تەمبوور، دەف و بلوێر",
      "shortTeaser": "ئامێرە ڕەسەنەکانی ڕۆح و ئارامی لە مۆسیقای کوردیدا.",
      "fullStory": "تەمبووری دار توو، دەفی پڕ لە ڕیتم و بلوێری شوانانە هەزاران ساڵە هاوڕێی شادی، خەم و تێڕامانی خەڵکی کوردستانن. ئەم ئامێرە دێرینانە مەقام و ئاوازی تایبەتیان بۆ هەموو ناوچە جیاوازەکانی کوردستان هەیە."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Muzîka Resen • Kurdistan",
      "title": "Tenbûr, Def û Bilûr",
      "shortTeaser": "Amûrên resen ên giyan û aramiyê di muzîka Kurdî de.",
      "fullStory": "Tenbûra ji dara tûyê, defa bi rîtm û bilûra şivanan bi hezaran salan e hevalên şahî, xem û ramanên gelê Kurdistanê ne. Ev amûrên kevnar xwedî meqam û awazên taybet in ku her herêmeke Kurdistanê dixemilînin."
    }
  },
  {
    "id": "phase_30_govend_attire",
    "order": 30,
    "worldId": "world_05_culture",
    "category": "culture",
    "imageAsset": "assets/images/phases/30_govend_attire.webp",
    "accentColorHex": "#1F8A70",
    "levelStart": 337,
    "levelEnd": 360,
    "sorani": {
      "worldTitle": "شاکار و کەلەپووری زیندوو",
      "regionTag": "نەریتی زیندوو • کوردستان",
      "title": "هەڵپەڕکێ و جلوبەرگی کوردی",
      "shortTeaser": "ڕەنگینی سروشت لە جلوبەرگ و یەکڕیزیی دەست لە ناو دەستدا.",
      "fullStory": "جلوبەرگی کوردی بە ڕەنگە گەشەکانی لە سروشتی بەهاری کوردستانەوە وەرگیراوە و هەر ناوچەیەک شێوازی تایبەتی خۆی هەیە. هەڵپەڕکێ یان گۆڤەندیش بە گرتنی دەستی یەکتر و هاوئاهەنگیی هەنگاوەکان، هێمای شادی، یەکگرتوویی و ژیاندۆستییە."
    },
    "kurmanji": {
      "worldTitle": "Şaheser û Çanda Zindî",
      "regionTag": "Kevneşopiya Zindî • Kurdistan",
      "title": "Govend û Cilûbergên Kurdî",
      "shortTeaser": "Rengîniya xwezayê di cilan de û yekîtiya dest bi dest.",
      "fullStory": "Cilûbergên Kurdî bi rengên xwe yên geş ji xwezaya bihara Kurdistanê hatine wergirtin û her herêm xwedî şêwaza xwe ya taybet e. Govend jî bi girtina destên hev û ahenga gavan, sembola şahî, yekîtî û hezkirina jiyanê ye."
    }
  }
]
Deliverable 3: Complete Offline Python Crossword Generator, Normalizer, Validator & Phase Splitter
Save this script as tools/crossword_generator/pipeline.py. It requires Python 3.9+ and zero external pip packages (pure Python standard library).

It supports:

python3 pipeline.py split-phases → Splits phases_master.json into assets/data/sorani/phases.json and assets/data/kurmanji/phases.json.

python3 pipeline.py demo → Immediately normalizes the built-in starter Sorani & Kurmanji dictionaries, generates valid progressive crossword levels for both dialects (with exact Sorani RTL col - i and Kurmanji LTR col + i coordinates), compresses dictionary.txt.gz, and runs full automated integrity validation!

python3 pipeline.py build --dialect sorani --raw raw_sorani.txt --phases assets/data/sorani/phases.json --count 360 → Scales straight up to 360–1,000+ production levels once you plug in your full wordlists.

Python
#!/usr/bin/env python3
"""
Peyvistan — Offline Kurdish Crossword Pipeline (Sorani RTL & Kurmanji LTR)
Zero external dependencies (Python 3.9+ stdlib only).

Usage:
  python3 pipeline.py split-phases
  python3 pipeline.py demo
  python3 pipeline.py build --dialect sorani --raw sorani_words.txt --count 360
  python3 pipeline.py validate --dialect sorani --pack assets/data/sorani/levels_pack_01.json
"""

from __future__ import annotations

import argparse
import gzip
import json
import random
import re
import sys
import unicodedata
from collections import Counter, deque
from pathlib import Path
from typing import Dict, List, Optional, Set, Tuple

# ==============================================================================
# 1. KURDISH LINGUISTIC NORMALIZERS (Exact parity with kurdish_normalizer.dart)
# ==============================================================================

KURMANJI_UPPER_MAP: Dict[str, str] = {
    "a": "A", "b": "B", "c": "C", "ç": "Ç", "d": "D", "e": "E", "ê": "Ê",
    "f": "F", "g": "G", "h": "H", "i": "I", "î": "Î", "j": "J", "k": "K",
    "l": "L", "m": "M", "n": "N", "o": "O", "p": "P", "q": "Q", "r": "R",
    "s": "S", "ş": "Ş", "t": "T", "u": "U", "û": "Û", "v": "V", "w": "W",
    "x": "X", "y": "Y", "z": "Z",
    "A": "A", "B": "B", "C": "C", "Ç": "Ç", "D": "D", "E": "E", "Ê": "Ê",
    "F": "F", "G": "G", "H": "H", "I": "I", "Î": "Î", "J": "J", "K": "K",
    "L": "L", "M": "M", "N": "N", "O": "O", "P": "P", "Q": "Q", "R": "R",
    "S": "S", "Ş": "Ş", "T": "T", "U": "U", "Û": "Û", "V": "V", "W": "W",
    "X": "X", "Y": "Y", "Z": "Z",
}

SORANI_ALPHABET: Set[str] = {
    "ئ", "ا", "ب", "پ", "ت", "ج", "چ", "ح", "خ", "د", "ر", "ڕ", "ز", "ژ",
    "س", "ش", "ع", "غ", "ف", "ڤ", "ق", "ک", "گ", "ل", "ڵ", "م", "ن", "ھ",
    "ە", "و", "ۆ", "ی", "ێ",
}

ARABIC_STRIP_RE = re.compile(r"[\u0640\u064B-\u065F\u0670\u200C\u200D]")


def normalize_word(word: str, dialect: str) -> Optional[str]:
    """Returns canonical normalized word or None if it contains invalid chars."""
    w = word.strip()
    if not w:
        return None

    if dialect == "kurmanji":
        w = unicodedata.normalize("NFC", w)
        out = []
        for ch in w:
            mapped = KURMANJI_UPPER_MAP.get(ch)
            if mapped is None:
                return None  # Reject digits, punctuation, non-Hawar chars
            out.append(mapped)
        return "".join(out)

    if dialect == "sorani":
        w = ARABIC_STRIP_RE.sub("", w)
        w = (
            w.replace("\u0643", "ک")  # Arabic Kaf -> Kurdish Keheh
            .replace("\u064A", "ی")   # Arabic Yeh -> Kurdish Yeh
            .replace("\u0649", "ی")   # Alef Maksura -> Kurdish Yeh
            .replace("\u0629", "ە")   # Teh Marbuta -> Sorani Ae
            .replace("\u0647", "ھ")   # Consonant He -> unambiguous isolated ھ
        )
        for ch in w:
            if ch not in SORANI_ALPHABET:
                return None
        return w

    raise ValueError(f"Unsupported dialect: {dialect}")


def load_and_normalize_dictionary(
    raw_words: List[str], dialect: str, blocklist: Optional[Set[str]] = None
) -> Tuple[List[str], List[str]]:
    """
    Returns (tier1_core_words [3..7 chars], tier2_bonus_words [3..8 chars]).
    Input list order is preserved (put higher-frequency everyday words earlier).
    """
    blocked = blocklist or set()
    seen: Set[str] = set()
    tier1: List[str] = []
    tier2: List[str] = []

    for raw in raw_words:
        norm = normalize_word(raw, dialect)
        if not norm or norm in seen or norm in blocked:
            continue
        seen.add(norm)
        n = len(norm)
        if 3 <= n <= 8:
            tier2.append(norm)
            if 3 <= n <= 7:
                tier1.append(norm)

    return tier1, tier2


# ==============================================================================
# 2. DIFFICULTY CURVE & CONNECTED CROSSWORD BACKTRACKING SOLVER
# ==============================================================================

def get_difficulty_spec(level_number: int) -> dict:
    """Progressive Words-of-Wonders pacing curve."""
    if level_number <= 4:
        return {"wheel_min": 3, "wheel_max": 4, "min_words": 3, "max_words": 4, "max_dim": 6, "reward": 10}
    if level_number <= 15:
        return {"wheel_min": 4, "wheel_max": 5, "min_words": 4, "max_words": 6, "max_dim": 7, "reward": 10}
    if level_number <= 50:
        return {"wheel_min": 5, "wheel_max": 6, "min_words": 5, "max_words": 8, "max_dim": 8, "reward": 12}
    if level_number <= 150:
        return {"wheel_min": 5, "wheel_max": 6, "min_words": 7, "max_words": 11, "max_dim": 9, "reward": 12}
    return {"wheel_min": 6, "wheel_max": 7, "min_words": 8, "max_words": 14, "max_dim": 10, "reward": 15}


class PlacedEntry:
    __slots__ = ("word", "direction", "start_row", "start_col")

    def __init__(self, word: str, direction: str, start_row: int, start_col: int):
        self.word = word
        self.direction = direction  # "H" or "V"
        self.start_row = start_row
        self.start_col = start_col


def step_delta(direction: str, dialect: str) -> Tuple[int, int]:
    """
    Physical screen coordinate step (dr, dc):
      - Vertical ('V'): always top-to-bottom (+1, 0)
      - Horizontal ('H') Kurmanji: left-to-right (0, +1)
      - Horizontal ('H') Sorani: right-to-left (0, -1)
    """
    if direction == "V":
        return (1, 0)
    return (0, -1) if dialect == "sorani" else (0, 1)


def can_place_word(
    board: Dict[Tuple[int, int], str],
    cell_dirs: Dict[Tuple[int, int], Set[str]],
    word: str,
    direction: str,
    start_row: int,
    start_col: int,
    dialect: str,
) -> Optional[int]:
    """
    Validates all 4 crossword rules:
      1. Exact letter match on intersections (never parallel overlap).
      2. Cap clearance (cell before start & after end must be empty).
      3. No accidental side-by-side touching on non-intersecting cells.
      4. Must intersect existing board at least once (when board is non-empty).
    Returns number of intersections if valid, else None.
    """
    dr, dc = step_delta(direction, dialect)
    length = len(word)

    # Cap clearance
    if (start_row - dr, start_col - dc) in board:
        return None
    if (start_row + length * dr, start_col + length * dc) in board:
        return None

    intersections = 0
    for i, ch in enumerate(word):
        r = start_row + i * dr
        c = start_col + i * dc
        pos = (r, c)

        if pos in board:
            if board[pos] != ch:
                return None
            if direction in cell_dirs[pos]:
                return None  # Parallel overlap forbidden
            intersections += 1
        else:
            # Check perpendicular neighbors are empty
            if direction == "H":
                if (r - 1, c) in board or (r + 1, c) in board:
                    return None
            else:
                if (r, c - 1) in board or (r, c + 1) in board:
                    return None

    if board and intersections == 0:
        return None
    return intersections


def place_on_board(
    board: Dict[Tuple[int, int], str],
    cell_dirs: Dict[Tuple[int, int], Set[str]],
    entry: PlacedEntry,
    dialect: str,
) -> None:
    dr, dc = step_delta(entry.direction, dialect)
    for i, ch in enumerate(entry.word):
        pos = (entry.start_row + i * dr, entry.start_col + i * dc)
        board[pos] = ch
        cell_dirs.setdefault(pos, set()).add(entry.direction)


def build_best_grid(
    candidate_words: List[str],
    dialect: str,
    min_words: int,
    max_words: int,
    max_dim: int,
    rng: random.Random,
    attempts: int = 45,
) -> Optional[Tuple[List[PlacedEntry], int, int, List[Tuple[int, int]]]]:
    """
    Runs randomized greedy+scored placement attempts and picks the most compact,
    tightly intersecting crossword grid.
    """
    best_result = None
    best_score = -1e9

    # Sort longest words first as strong backbones
    sorted_candidates = sorted(candidate_words, key=len, reverse=True)

    for _ in range(attempts):
        board: Dict[Tuple[int, int], str] = {}
        cell_dirs: Dict[Tuple[int, int], Set[str]] = {}
        placed: List[PlacedEntry] = []

        # Pick longest seed word horizontally at origin
        backbone = sorted_candidates[0]
        start_c = (len(backbone) - 1) if dialect == "sorani" else 0
        first_entry = PlacedEntry(backbone, "H", 0, start_c)
        place_on_board(board, cell_dirs, first_entry, dialect)
        placed.append(first_entry)

        remaining = sorted_candidates[1:]
        rng.shuffle(remaining)
        # Keep slight preference for longer words first
        remaining.sort(key=lambda w: len(w) + rng.uniform(-1.5, 1.5), reverse=True)

        total_intersections = 0

        for word in remaining:
            if len(placed) >= max_words:
                break

            # Gather all valid placement positions by matching letters on board
            options: List[Tuple[float, PlacedEntry, int]] = []
            for idx, ch in enumerate(word):
                for (br, bc), bch in board.items():
                    if bch != ch:
                        continue
                    for direction in ("H", "V"):
                        dr, dc = step_delta(direction, dialect)
                        sr = br - idx * dr
                        sc = bc - idx * dc
                        inter = can_place_word(board, cell_dirs, word, direction, sr, sc, dialect)
                        if inter is None:
                            continue

                        # Check prospective bounding box does not exceed max_dim
                        new_rows = [r for (r, _) in board] + [sr, sr + (len(word) - 1) * dr]
                        new_cols = [c for (_, c) in board] + [sc, sc + (len(word) - 1) * dc]
                        h = max(new_rows) - min(new_rows) + 1
                        w_span = max(new_cols) - min(new_cols) + 1
                        if h > max_dim or w_span > max_dim:
                            continue

                        local_score = (inter * 4.0) - (h * w_span * 0.15) - abs(h - w_span) * 0.5
                        options.append((local_score, PlacedEntry(word, direction, sr, sc), inter))

            if options:
                options.sort(key=lambda x: x[0], reverse=True)
                # Pick among top 2 for layout variety
                pick = options[0] if len(options) == 1 else rng.choice(options[:2])
                _, chosen_entry, inter = pick
                place_on_board(board, cell_dirs, chosen_entry, dialect)
                placed.append(chosen_entry)
                total_intersections += inter

        if len(placed) < min_words:
            continue

        # Normalize coordinates to start at (0, 0)
        min_r = min(r for (r, _) in board)
        max_r = max(r for (r, _) in board)
        min_c = min(c for (_, c) in board)
        max_c = max(c for (_, c) in board)
        grid_rows = max_r - min_r + 1
        grid_cols = max_c - min_c + 1

        score = (
            (3.0 * total_intersections)
            + (2.5 * len(placed))
            - (0.45 * grid_rows * grid_cols)
            - (2.0 * abs(grid_rows - grid_cols))
        )

        if score > best_score:
            best_score = score
            trimmed = [
                PlacedEntry(e.word, e.direction, e.start_row - min_r, e.start_col - min_c)
                for e in placed
            ]
            inter_cells = [
                (r - min_r, c - min_c)
                for (r, c), dirs in cell_dirs.items()
                if len(dirs) == 2
            ]
            best_result = (trimmed, grid_rows, grid_cols, inter_cells)

    return best_result


def generate_level_pack(
    tier1_words: List[str],
    dialect: str,
    target_count: int,
    phases: Optional[List[dict]] = None,
    seed: int = 2026,
) -> List[dict]:
    """Generates a complete sequential pack of validated crossword levels."""
    rng = random.Random(seed)
    word_counters = {w: Counter(w) for w in tier1_words}

    # Pre-index seeds by length
    words_by_len: Dict[int, List[str]] = {}
    for w in tier1_words:
        words_by_len.setdefault(len(w), []).append(w)

    def phase_for_level(level_num: int) -> str:
        if not phases:
            return f"phase_{(level_num - 1) // 10 + 1:02d}"
        for p in phases:
            if p["levelStart"] <= level_num <= p["levelEnd"]:
                return p["id"]
        return phases[-1]["id"]

    levels: List[dict] = []
    recent_multisets: deque = deque(maxlen=40)
    prefix = "sor" if dialect == "sorani" else "kmr"

    for level_num in range(1, target_count + 1):
        spec = get_difficulty_spec(level_num)
        wheel_sizes = list(range(spec["wheel_min"], spec["wheel_max"] + 1))

        # Gather eligible seed words
        pool: List[str] = []
        for sz in wheel_sizes:
            pool.extend(words_by_len.get(sz, []))
        rng.shuffle(pool)

        built = None
        chosen_seed = None

        for seed_word in pool:
            sig = "".join(sorted(seed_word))
            if sig in recent_multisets:
                continue

            sc = word_counters[seed_word]
            sub_words = [
                w for w, wc in word_counters.items()
                if len(w) <= len(seed_word) and not (wc - sc)
            ]
            if len(sub_words) < spec["min_words"]:
                continue

            # Ensure seed_word itself is in candidate list
            if seed_word not in sub_words:
                sub_words.append(seed_word)

            res = build_best_grid(
                candidate_words=sub_words,
                dialect=dialect,
                min_words=spec["min_words"],
                max_words=spec["max_words"],
                max_dim=spec["max_dim"],
                rng=rng,
            )
            if res is not None:
                built = res
                chosen_seed = seed_word
                recent_multisets.append(sig)
                break

        if built is None or chosen_seed is None:
            print(
                f"[WARN] Stopped early at level {level_num}/{target_count} for {dialect}: "
                f"add more Tier 1 dictionary words to generate more unique levels."
            )
            break

        placed_entries, grid_rows, grid_cols, inter_cells = built

        # Wheel letters must cover the minimal multiset union of all placed words
        needed = Counter()
        for e in placed_entries:
            wc = Counter(e.word)
            for ch, cnt in wc.items():
                if cnt > needed[ch]:
                    needed[ch] = cnt
        wheel_letters = list(needed.elements())
        rng.shuffle(wheel_letters)

        # Assign 1 bonus star cell on ~45% of levels (preferring intersections)
        bonus_cells = []
        if level_num >= 3 and inter_cells and rng.random() < 0.45:
            br, bc = rng.choice(inter_cells)
            bonus_cells.append({"r": br, "c": bc})

        levels.append(
            {
                "id": f"{prefix}_{level_num:04d}",
                "levelNumber": level_num,
                "phaseId": phase_for_level(level_num),
                "wheelLetters": wheel_letters,
                "gridRows": grid_rows,
                "gridCols": grid_cols,
                "rewardStars": spec["reward"],
                "bonusStarCells": bonus_cells,
                "words": [
                    {
                        "word": e.word,
                        "dir": e.direction,
                        "startRow": e.start_row,
                        "startCol": e.start_col,
                    }
                    for e in placed_entries
                ],
            }
        )

    return levels


# ==============================================================================
# 3. STRICT INTEGRITY VALIDATOR (Matches exact Flutter runtime rules)
# ==============================================================================

def validate_pack(levels: List[dict], dialect: str) -> List[str]:
    """Returns a list of error strings (empty list = 100% valid)."""
    errors: List[str] = []

    for idx, lvl in enumerate(levels):
        lid = lvl.get("id", f"index_{idx}")
        expected_num = idx + 1
        if lvl.get("levelNumber") != expected_num:
            errors.append(f"{lid}: expected levelNumber {expected_num}, got {lvl.get('levelNumber')}")

        wheel_counter = Counter(lvl["wheelLetters"])
        rows = lvl["gridRows"]
        cols = lvl["gridCols"]
        board: Dict[Tuple[int, int], str] = {}

        for wobj in lvl["words"]:
            word = wobj["word"]
            direction = wobj["dir"]
            sr = wobj["startRow"]
            sc = wobj["startCol"]

            # Rule 1: Word must be constructible from wheelLetters
            if Counter(word) - wheel_counter:
                errors.append(f"{lid}: word '{word}' cannot be formed from wheel {lvl['wheelLetters']}")

            # Rule 2: Bounds & exact intersection agreement
            dr, dc = step_delta(direction, dialect)
            for i, ch in enumerate(word):
                r = sr + i * dr
                c = sc + i * dc
                if not (0 <= r < rows and 0 <= c < cols):
                    errors.append(f"{lid}: word '{word}' out of bounds at ({r},{c}) for {rows}x{cols}")
                    continue
                if (r, c) in board and board[(r, c)] != ch:
                    errors.append(f"{lid}: conflict at ({r},{c}): '{board[(r,c)]}' vs '{ch}'")
                board[(r, c)] = ch

        # Rule 3: Single connected graph check (BFS)
        if board:
            start_cell = next(iter(board))
            visited = {start_cell}
            q = deque([start_cell])
            while q:
                cr, cc = q.popleft()
                for nr, nc in ((cr - 1, cc), (cr + 1, cc), (cr, cc - 1), (cr, cc + 1)):
                    if (nr, nc) in board and (nr, nc) not in visited:
                        visited.add((nr, nc))
                        q.append((nr, nc))
            if len(visited) != len(board):
                errors.append(f"{lid}: disconnected crossword islands ({len(visited)}/{len(board)} cells connected)")

    return errors


# ==============================================================================
# 4. PHASE SPLITTER & BUILT-IN DEMO WORDLISTS
# ==============================================================================

DEMO_SORANI_WORDS = [
    # Rich overlapping Sorani words (everyday nouns, verbs, nature, culture)
    "کوردستان", "کورد", "ستان", "دەست", "دارستان", "دار", "سارد", "ڕاست", "دۆست",
    "شاخ", "باخ", "ئاو", "باو", "تار", "مار", "کار", "یار", "شار", "بار", "نار",
    "گوڵ", "دڵ", "ئاگر", "بەفر", "باران", "ئاسمان", "مانگ", "خۆر", "شەو", "ڕۆژ",
    "نان", "چا", "ماڵ", "ساڵ", "خاڵ", "باڵ", "کال", "دایک", "باوک", "برا", "خوشک",
    "دەریا", "چیا", "دۆڵ", "کانی", "ڕێگا", "شارەزا", "زانا", "دانا", "وانە", "خانە",
    "نەورۆز", "زۆر", "نۆر", "ڕۆز", "بەهار", "هەوا", "سەما", "دەنگ", "ڕەنگ", "تەنگ",
    "سەنگ", "جوان", "ژوان", "شوان", "ڕەوان", "کەوان", "میوان", "دیوان", "کێو", "لێو",
    "سێو", "شێو", "نێو", "خەو", "چاو", "تاو", "ناو", "ڕاو", "داو", "پاو", "سەر",
    "دەر", "بەر", "پەر", "تەر", "گەر", "مەر", "نەر", "فەر", "کەر", "وەر", "زەر",
    "گەرم", "نەرم", "شەرم", "فەرم", "دەرم", "کەرم", "بەرد", "دەرد", "زەرد", "مەرد",
    "سەرد", "گەرد", "پەرد", "تەرد", "ئازاد", "شادی", "بادی", "دادی", "یادی", "وادی",
    "سپی", "ڕەش", "سوور", "شین", "سەوز", "زەرد", "دوور", "نوور", "پوور", "خوور",
    "کوردی", "دەستی", "شاری", "کاری", "یاری", "تاری", "باری", "ماری", "ناری",
    "هەولێر", "ئامەد", "سنە", "دهۆک", "وان", "زاگرۆس", "مەم", "زین", "خانی", "نالی",
]

DEMO_KURMANJI_WORDS = [
    # Rich overlapping Kurmanji Hawar words
    "KURDISTAN", "KURD", "STAN", "DEST", "DARISTAN", "DAR", "SAR", "RAST", "DOST",
    "ÇIYA", "BAX", "AV", "BAV", "TAR", "MAR", "KAR", "YAR", "ŞAR", "BAR", "NAR",
    "GUL", "DIL", "AGIR", "BERF", "BARAN", "ESMAN", "HEYV", "ROJ", "ŞEV", "ROJA",
    "NAN", "MAL", "SAL", "XAL", "BAL", "KAL", "DAYIK", "BAVIK", "BIRA", "XWIŞK",
    "DERYA", "GELÎ", "KANÎ", "RÊ", "ZANA", "DANA", "WANE", "XANE", "STRAN", "JÎN",
    "NEWROZ", "ZOR", "ROZ", "BIHAR", "HEWA", "SEMA", "DENG", "RENG", "TENG", "SENG",
    "CIWAN", "ŞIVAN", "REWAN", "KEWAN", "MÊVAN", "DÎWAN", "LÊV", "SÊV", "ŞÊV",
    "XEW", "ÇAV", "TAV", "NAV", "RAV", "DAV", "SER", "DER", "BER", "PER", "TER",
    "GER", "MER", "NER", "FER", "KER", "WER", "ZER", "GERM", "NERM", "ŞERM",
    "BERD", "DERD", "ZERD", "MERD", "AZAD", "ŞADÎ", "YADÎ", "SPÎ", "REŞ", "SOR",
    "ŞÎN", "KESK", "DÛR", "NÛR", "XÛR", "KURDÎ", "DESTÎ", "KARÎ", "YARÎ", "BARÎ",
    "MARÎ", "NARÎ", "HEWLÊR", "AMED", "SINE", "DIHOK", "WAN", "ZAGROS", "MEM", "ZÎN",
    "PEYV", "STÊRK", "XEWNA", "BÊRÎ", "DILÊ", "ROJÊ", "ŞEVÊ", "MALÊ", "SALÊ", "DARÊ",
    "BARÊ", "KARÊ", "SARÊ", "TARÊ", "MARÊ", "NARÊ", "YARÊ", "BERÊ", "SERÊ", "DERÊ",
    "GERÊ", "PERÊ", "TERÊ", "WERÊ", "ZERÊ", "KURDAN", "DARAN", "BARAN", "KARAN", "MARAN",
]


def split_phases_master(master_path: Path, out_base: Path) -> None:
    data = json.loads(master_path.read_text(encoding="utf-8"))
    for dialect in ("sorani", "kurmanji"):
        localized = []
        for item in data:
            loc = item[dialect]
            localized.append(
                {
                    "id": item["id"],
                    "order": item["order"],
                    "worldId": item["worldId"],
                    "worldTitle": loc["worldTitle"],
                    "regionTag": loc["regionTag"],
                    "category": item["category"],
                    "title": loc["title"],
                    "shortTeaser": loc["shortTeaser"],
                    "fullStory": loc["fullStory"],
                    "imageAsset": item["imageAsset"],
                    "accentColorHex": item["accentColorHex"],
                    "levelStart": item["levelStart"],
                    "levelEnd": item["levelEnd"],
                }
            )
        target = out_base / dialect / "phases.json"
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(json.dumps(localized, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"[OK] Wrote {len(localized)} {dialect} phases -> {target}")


def save_outputs(
    dialect: str, levels: List[dict], tier2_words: List[str], out_base: Path
) -> None:
    out_dir = out_base / dialect
    out_dir.mkdir(parents=True, exist_ok=True)

    pack_path = out_dir / "levels_pack_01.json"
    pack_path.write_text(json.dumps(levels, ensure_ascii=False, indent=2), encoding="utf-8")

    dict_path = out_dir / "dictionary.txt.gz"
    with gzip.open(dict_path, "wt", encoding="utf-8") as gz:
        gz.write("\n".join(sorted(tier2_words)))

    print(f"[OK] {dialect}: {len(levels)} levels -> {pack_path}")
    print(f"[OK] {dialect}: {len(tier2_words)} dictionary words -> {dict_path}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Peyvistan Offline Crossword Toolchain")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_split = sub.add_parser("split-phases", help="Split phases_master.json into sorani/ & kurmanji/")
    p_split.add_argument("--master", default="tools/crossword_generator/phases_master.json")
    p_split.add_argument("--out", default="assets/data")

    p_demo = sub.add_parser("demo", help="Generate & validate 20 demo levels for both dialects")
    p_demo.add_argument("--out", default="assets/data")
    p_demo.add_argument("--count", type=int, default=20)

    p_build = sub.add_parser("build", help="Generate production level pack from a raw wordlist")
    p_build.add_argument("--dialect", choices=["sorani", "kurmanji"], required=True)
    p_build.add_argument("--raw", required=True, help="UTF-8 text file, 1 word per line (freq-ordered)")
    p_build.add_argument("--blocklist", default=None, help="Optional profanity/exclusion file")
    p_build.add_argument("--phases", default=None, help="Optional localized phases.json")
    p_build.add_argument("--count", type=int, default=360)
    p_build.add_argument("--out", default="assets/data")

    p_val = sub.add_parser("validate", help="Validate an existing JSON level pack")
    p_val.add_argument("--dialect", choices=["sorani", "kurmanji"], required=True)
    p_val.add_argument("--pack", required=True)

    args = parser.parse_args()

    if args.cmd == "split-phases":
        split_phases_master(Path(args.master), Path(args.out))
        return

    if args.cmd == "demo":
        out_base = Path(args.out)
        master = Path("tools/crossword_generator/phases_master.json")
        if master.exists():
            split_phases_master(master, out_base)

        for dialect, raw_list in (("sorani", DEMO_SORANI_WORDS), ("kurmanji", DEMO_KURMANJI_WORDS)):
            t1, t2 = load_and_normalize_dictionary(raw_list, dialect)
            phases_file = out_base / dialect / "phases.json"
            phases = json.loads(phases_file.read_text(encoding="utf-8")) if phases_file.exists() else None
            levels = generate_level_pack(t1, dialect, target_count=args.count, phases=phases)
            errors = validate_pack(levels, dialect)
            if errors:
                print(f"[FAIL] {dialect} validation errors:\n" + "\n".join(errors))
                sys.exit(1)
            save_outputs(dialect, levels, t2, out_base)
            print(f"[PASS] {dialect}: 0 validation errors!")
        return

    if args.cmd == "build":
        raw_words = Path(args.raw).read_text(encoding="utf-8").splitlines()
        blocklist = None
        if args.blocklist:
            blocklist = {
                w
                for line in Path(args.blocklist).read_text(encoding="utf-8").splitlines()
                if (w := normalize_word(line, args.dialect))
            }
        t1, t2 = load_and_normalize_dictionary(raw_words, args.dialect, blocklist)
        phases = json.loads(Path(args.phases).read_text(encoding="utf-8")) if args.phases else None
        levels = generate_level_pack(t1, args.dialect, target_count=args.count, phases=phases)
        errors = validate_pack(levels, args.dialect)
        if errors:
            print(f"[FAIL] {len(errors)} validation errors:\n" + "\n".join(errors[:25]))
            sys.exit(1)
        save_outputs(args.dialect, levels, t2, Path(args.out))
        print(f"[PASS] Production build succeeded with 0 errors!")
        return

    if args.cmd == "validate":
        levels = json.loads(Path(args.pack).read_text(encoding="utf-8"))
        errors = validate_pack(levels, args.dialect)
        if errors:
            print(f"[FAIL] {len(errors)} errors:\n" + "\n".join(errors))
            sys.exit(1)
        print(f"[PASS] {len(levels)} {args.dialect} levels validated with 0 errors.")


if __name__ == "__main__":
    main()
Quick-Start Commands Once Saved
Bash
# 1. Split the 30 bilingual Kurdish phases into Flutter asset folders
python3 tools/crossword_generator/pipeline.py split-phases

# 2. Generate and validate playable Sorani & Kurmanji demo packs immediately
python3 tools/crossword_generator/pipeline.py demo

# 3. Later, build 360+ production levels from full Sorani & Kurmanji wordlists
python3 tools/crossword_generator/pipeline.py build --dialect sorani --raw sorani_freq.txt --phases assets/data/sorani/phases.json --count 360
python3 tools/crossword_generator/pipeline.py build --dialect kurmanji --raw kurmanji_freq.txt --phases assets/data/kurmanji/phases.json --count 360
You now have the full business model, complete 4-part PRD, phased AI build prompts, dual-dialect Flutter localization & normalizer engine, all 30 Kurdish cultural phases written natively in Sorani and Kurmanji, and a working offline Python crossword generator and validator ready to drop straight into your repo.