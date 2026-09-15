# CryptoHighway iOS — Bug/UX Analizi Planı

## Görev
- Statik kod taraması (salt-okunur) + iOS simülatörde canlı tur
- Rapor: /Users/ustareader/Documents/CryptoHighwayRaporlari/2026-08-27/05-ios-bug-ux-analizi.md (TÜRKÇE)
- Screenshot: /Users/ustareader/.claude/jobs/706cca3b/tmp/ios-shots/

## Durum
- Plan modu aktif → şu an yalnızca salt-okunur keşif yapılıyor; bulgular bu dosyada birikiyor.
- Depo: 598 Swift dosyası, ~124.954 satır.

## Yürütme planı (onay sonrası)
1. Statik bulguları rapora yaz (bu dosyada biriktirilenler).
2. `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -version` + `-list` (scheme öğren).
3. `xcrun simctl list devices runtimes` → iPhone sim boot.
4. `xcodebuild -scheme <scheme> -destination 'platform=iOS Simulator,...' -derivedDataPath build/klt-dd build` (arka planda).
5. `simctl install booted` + `launch`; sim-probe.sh / tools/feel güvenliyse kullan; Info.plist URL scheme deeplink'leriyle ekran gez.
6. Her ekran: `simctl io booted screenshot` → Read ile görsel inceleme.
7. Konsol logları topla; `simctl shutdown booted`.
8. YASAK: device-deploy.sh, testflight.sh, push-verify.sh, asc-upload-appstore-screens.py çalıştırılmayacak. Prod'a yazan hiçbir adım atılmayacak.

## Statik bulgular (biriktiriliyor)
(aşağıya eklenecek)
