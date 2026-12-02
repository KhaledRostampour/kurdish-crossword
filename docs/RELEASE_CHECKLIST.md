# Release checklist

- [ ] Native-speaker review of `wordlists/*_core.txt`, phase titles/stories and UI strings (both dialects)
- [ ] Replace procedural backgrounds with commissioned illustrations or licensed photos (same file names, 1080×1920)
- [ ] Wire real IAP (`in_app_purchase`) in place of `MockPurchaseService`; create products in Play Console / App Store Connect
- [ ] Wire AdMob (`google_mobile_ads`) in place of `MockAdService`; add app IDs to AndroidManifest / Info.plist
- [ ] Host `sponsor_config.json` remotely (Firebase Remote Config or a static URL) so campaigns change without a release
- [ ] Local notifications for the daily reminder (`flutter_local_notifications`)
- [ ] Set applicationId / bundle id, signing keys, version
- [ ] Privacy policy URL and store listings in Kurmancî, سۆرانی and English
- [ ] Test on small Android phones (360×640) and iPad
