# CryptoHighway RN — Android Bug/UX Analizi Planı

## Ön keşif tespitleri (salt-okunur, tamamlandı)
- Depo: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayRN` — 719 TS/TSX dosyası, ~86.861 satır kaynak kod.
- **Backend: `API_URL=https://api.cryptohighway.app` → UZAK/PROD sunucu.** Canlı testte prod'a YAZAN hiçbir adım atılmayacak (hesap oluşturma, form submit, işlem gönderme yasak). Salt gezinme + ekran görüntüsü serbest; auth duvarı ardında kalan ekranlar "gezilemedi" olarak raporlanacak.
- Java 17 kurulu (OpenJDK 17.0.18), adb çalışıyor, AVD: `Medium_Phone` mevcut varsayımıyla ilerlenecek.
- Depoda hazır eslint çıktıları var: `eslint_output.txt`, `eslint_terminal.json`, `eslint_terminal_utf8.json`, `eslint-errors-unstable.txt` → rapor için değerlendirilecek.
- Test altyapısı: yalnızca `__tests__/App.test.tsx` görünüyor; jest.config.js var.
- Mimari: RN 0.81 + React 19, Zustand + React Query v5, React Navigation v7, Firebase Auth, WebSocket sağlayıcı, Unity oyun katmanı (UnityGameLayer), IAP + AdMob.

## Bölüm 1 — Statik tarama (önce bitecek)
1. Çekirdek dosyalar tam okuma: `App.tsx`, `index.js`, `src/providers/*`, `src/navigations/*` (16), `src/store/*` (17), `src/hook/*` + `src/hooks/*` (~24), `src/services/apiClient.ts` (okundu), `src/utils/*`, `src/theme/*`, `src/localization/*`.
2. `src/screens/**` ve `src/components/**` dosya dosya inceleme; hedef %100 kapsam:
   - Büyük/kritik dosyalar: satır satır okuma.
   - Tüm dosyalar üzerinde desen taramaları: `setTimeout/setInterval` cleanup eksikleri, listener remove eksikleri, `useEffect` bağımlılık hataları, boş `catch`, unhandled promise, `any`/`@ts-ignore`, `TODO/FIXME/HACK`, `console.log`, key olarak index/Math.random, `navigation.reset/replace` döngüleri, race condition desenleri (async setState after unmount), re-render tetikleyicileri (inline obje/fonksiyon prop, selector'suz zustand kullanımı).
3. **RENK BOZUKLUKLARI**: grep ile tüm `#hex`/`rgba(`/named renkleri çıkar → `src/theme/colors.ts` paletiyle karşılaştır → hard-coded sapmalar, tutarsız tonlar (ör. birbirine yakın ama farklı griler/yeşiller) listelenecek.
4. **AUTHENTIC OLMAYAN TUŞLAR**: `Button.tsx`, `GradientButton.tsx`, `AddItemButton.tsx`, `SocialButton*` vb. + ekran-içi ad-hoc `TouchableOpacity/Pressable` implementasyonları karşılaştırılacak: farklı touchable türleri, activeOpacity tutarsızlığı, basılma geri bildirimi (haptic/opacity) farkları, aynı işlevde farklı görünüm.
5. Spacing/typography tutarlılığı: `src/theme/spacing.ts`, `typography.ts`, `src/constants/fonts.ts` vs hard-coded değerler; fontFamily sapmaları.
6. Hazır eslint çıktı dosyalarının özet değerlendirmesi; test durumu (`__tests__`, jest config, kapsam).
7. Bulgular ilerledikçe rapora yazılacak: her bulgu `dosya:satır` kanıtlı, Kritik/Orta/Düşük sınıflı.

## Bölüm 2 — Canlı test (statikten sonra)
1. Emülatör: `emulator -avd Medium_Phone -no-snapshot-load -no-audio -no-boot-anim` (arka plan) → `adb wait-for-device` + `sys.boot_completed` beklenir.
2. Depoda Metro arka planda (`yarn start`), sonra `yarn android` (10 dk aşarsa arka planda beklenir; build hatası olursa çıktı rapora, canlı test bırakılır, statikle devam).
3. Gezinme: erişilebilen TÜM ekranlar `adb shell input tap/swipe` + `uiautomator dump` ile gezilecek; her ekranda `adb exec-out screencap -p > /Users/ustareader/.claude/jobs/706cca3b/tmp/android-shots/NN-ekranadi.png` alınıp Read ile GÖRSEL inceleme (renk bozukluğu, hizalama, taşma, kesik metin, authentic olmayan tuş görünümü).
4. **PROD GÜVENLİĞİ**: Kayıt/giriş/işlem SUBMIT edilmeyecek (backend prod). Form ekranları görsel olarak incelenir ama gönderilmez; Google Sign-In denenmez. Bu engel ve auth ardında gezilemeyen ekranlar raporda ayrıca listelenir.
5. `adb logcat -d *:E ReactNativeJS:V | tail -200` ile hata/crash toplama (ara ara tekrar).
6. Temizlik: `adb emu kill` + Metro process durdurma.

## Rapor
- Yol: `/Users/ustareader/Documents/CryptoHighwayRaporlari/2026-08-27/02-android-bug-ux-analizi.md` (TÜRKÇE, ilerledikçe yazılır).
- Yapı: (1) Kritik, (2) Orta, (3) Düşük, (4) Renk bozuklukları, (5) Authentic olmayan tuşlar, (6) Diğer UX, (7) Eksikler, (8) Bozuk yapı/ölü kod, (9) Canlı test sonuçları (ekran listesi + screenshot yolları + gezilemeyenler), (10) Kapsam muhasebesi (719 dosya hedef %100).

## Kısıtlar / riskler
- Hiçbir depo dosyası değiştirilmeyecek/silinmeyecek; git yazma komutu yok; bug düzeltme yok.
- .env sırları rapora yazılmayacak (yalnız backend'in prod olduğu bilgisi).
- Unity katmanı emülatörde sorun çıkarabilir; çıkarırsa logcat kanıtıyla rapora.
- Auth duvarı canlı kapsamı sınırlayacak → statik tarama ana omurga, canlı test doğrulama katmanı.
