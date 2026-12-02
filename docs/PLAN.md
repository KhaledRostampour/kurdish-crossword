# Peyvistan / پەیڤستان — Build Plan

A Kurdish word-connect crossword game for **Sorani** (Arabic script, RTL) and **Kurmanji** (Hawar Latin script, LTR).
Source spec: `kurdhis crossword instruction, propmts, example.md` (PRD parts 1–4). Visual/UX reference: the 55 reference screenshots (used for mechanics and screen inventory only; all art, names, sounds and branding are original).

## 1. What we are building (summary of spec + screenshots)

Core loop: swipe letters on a circular wheel → words fill a crossword grid over a scenic background → finish level → earn stars → progress through "phases" (Kurdish landmarks, nature, poets, books, traditions) → collect a postcard per phase.

Every option on the reference screens is mapped to an original equivalent:

| Reference screen | Peyvistan equivalent |
|---|---|
| Splash / logo home with "Voyage" circle, chest progress bar, location progress bar, LEVEL button | Home hub: phase background with slow Ken Burns drift, level badge, **chest progress bar** (every 8 levels → gift chest), **phase progress bar** with postcard icon, breathing PLAY button, side badges (daily puzzle, daily event, no-ads, mystery box, info) |
| Gameplay: grid, wheel with centre shuffle, hint bulb, hammer, extra-words book, currency pills, settings | Gameplay screen: grid (auto-scaled, RTL/LTR aware), magnetic wheel with drag line + backtrack, shuffle, 💡 hint, 🔨 hammer (tap a tile), 🚀 rocket (3 letters), bonus-words jar, star + gem pills, settings, home, info |
| Tutorial tooltips ("Swipe the letters…", "extra word", "shuffle", "hint", "hammer", "tap a tile") | Step-by-step tutorial coach marks in Sorani/Kurmanji on levels 1–4 |
| Extra words modal with progress 1/5 → reward | Bonus words modal: list + progress → claim stars |
| Butterfly on a tile → caught → mystery box with timer ("Open now" for coins) | Golden **Bilbil (nightingale) / butterfly** token on a random tile; solving that word catches it → **mystery gift box** with countdown; open free when timer ends or instantly for gems |
| Gift box "tap to claim", gems fly to counter, welcome gift | Reward reveal overlay with flying-currency animation; welcome gift on first launch |
| Location intro (title + region + postcard + story + CLAIM) & full-screen location reveal | Phase intro showcase + phase complete postcard claim (cultural story card) |
| Postcard album at bottom (EGYPT ? ?) | Postcard album per world (collected / locked "?") |
| Explore list (countries with level ranges, locked) | Journey map: 5 worlds × 6 phases, locked/unlocked/completed |
| Profile (nickname, avatars, stats, butterflies, daily puzzle lock, tournaments) | Profile: editable nickname, Kurdish-motif avatars, stats (levels, phases, words, butterflies caught), achievements |
| Shop (special offer w/ timer, bundles, buy more pay less, gems packs, remove ads, club) | Store: daily special offer with timer, booster bundles, star packs, gem packs, remove ads, starter pack, free stars via rewarded ad (mock IAP until RevenueCat keys exist) |
| Congrats screen with ADS badge and progress bars | Level complete overlay (praise in Kurdish, rewards, chest + phase bars, next level) |
| Rate popup, Remove-ads popup | Rate-us popup (in-app review), remove-ads offer |
| Daily event "Wonderful Monday" (timer, quest 0/3, Let's go, claim on home) | Daily quest event (different theme each weekday, e.g. "Şemiya Newrozê"), countdown to midnight, quest steps, claimable reward |
| Daily puzzle (locked until level N) | Daily puzzle (unlocks at level 5) with calendar streak rewards |
| Ads banners / slot machine | **Skipped.** Spec's Direct Sponsor placeholder card is implemented instead (WhatsApp/email "advertise with us") |

## 2. Technical decisions

- Flutter 3.50 (stable), Dart 3.14. Platforms: Android, iOS, Web (web build used for previews).
- State: `flutter_riverpod` 3 (Notifiers). Navigation: plain `Navigator` with custom fade/scale routes (simpler than go_router for a game).
- Persistence: `shared_preferences` storing one JSON user-state document (shared stars/gems/ad-free; independent progress per dialect; mid-level autosave).
- Audio: `audioplayers` (BGM loop + SFX pool). All SFX and music are **synthesized originally** by `tools/audio/` (Python/numpy): ascending pentatonic plucks per letter, chimes, whooshes, a calm looping ambient track in a Kurdish maqam flavour (tenbûr-like pluck + ney-like pad + daf pulse).
- Fonts: Vazirmatn (Sorani), Nunito (Kurmanji) — both OFL, bundled.
- Words: grid words from a hand-curated common-word list per dialect; bonus words validated against the KurdishHunspell lexicons (Sina Ahmadi, CC BY-SA 4.0, credited in-app).
- Levels: generated offline by `tools/crossword_generator/generate.py` → `assets/data/<dialect>/levels.json` (360 levels per dialect across 30 phases), validated (intersections, no touching, connected, letters ⊆ wheel).
- Art: no image hosts reachable from the build box, so phase backgrounds and postcards are **original procedurally painted landscapes** (layered mountains, citadel/tower silhouettes, water, sky gradients per phase accent colour) generated by `tools/art/`. They can be swapped for licensed photos later by dropping files into `assets/images/phases/` with the same names.
- Monetization: interfaces + mock implementations (`MockPurchaseService`, `MockAdService`), real AdMob/RevenueCat/Firebase wiring listed in `RELEASE_CHECKLIST.md`.

## 3. Folder structure

```
lib/
  main.dart, app.dart
  core/ (l10n: dialect, normalizer, strings; theme; audio; storage; widgets)
  data/ (models, content repository)
  state/ (game state notifiers)
  features/ (onboarding, home, gameplay, journey, profile, store, settings, daily, events, sponsor)
tools/
  crossword_generator/  wordlists/, generate.py, validate.py
  audio/  synth.py
  art/    paint.py
```

## 4. Milestones

1. Content pipeline: word lists, level generator + validator, phases JSON (both dialects).
2. Core engine: models, normalizer, state, persistence, strings (all UI text in Sorani + Kurmanji).
3. Gameplay screen: grid, wheel, preview pill, hints, bonus jar, butterfly, animations, level complete, tutorial.
4. Surrounding screens: splash, dialect select, home, phase intro/complete, journey map, postcards, profile, settings, store, daily puzzle, daily event, mystery box, rate popup, sponsor card.
5. Art + audio generation and integration; app icon.
6. Tests (normalizer, grid placement RTL/LTR, generator validity), web build preview, release checklist.

## 5. Open questions for Khaled (decided provisionally)

- Name "Peyvistan / پەیڤستان" (spec's top pick) — provisional.
- Two currencies (Stars ★ + Gems 💎) like the reference, instead of the spec's single Stars currency — provisional.
- Real photos vs. illustrated backgrounds: illustrated for now (licensing + no access to photo hosts here).
- Native-speaker review of word lists is still recommended before release.
