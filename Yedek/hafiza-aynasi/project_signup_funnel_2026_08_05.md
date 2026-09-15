---
name: signup-funnel-fixed-2026-08-05
description: "5 Ağustos 2026 — kayıt hunisi: büyük harfli e-posta kilidi, sessiz ekranlar, AuthTelemetry görünürlüğü ve kapıdaki üçüncü-taraf marka görselleri"
metadata:
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-05T18:00:12.788Z
---

**Tetikleyici:** "Dostlarım üye olamıyorum diyor." Prod'da uçtan uca kayıt testi
yapıldı (check-email → verifications → Redis'ten kod → confirm `pre-verify` →
Firebase signUp → POST /users) → **201, kayıt ÇALIŞIYOR**; test hesabı DB+Firebase'den
tamamen silindi. Arkadaşın cihazından sunucuya **hiç istek ulaşmamış**.

**KRİTİK YANLIŞ-TEŞHİS DERSİ:** Loglarda 15:42'de "gerçek kullanıcı denemesi"
sandığım kayıt **kendi sondajlarımdı** (avatar `?kind=` denemeleri birebir eşleşti).
Log'daki IP'yi kullanıcı sanmadan önce kendi test izlerinle karşılaştır.

**Ayrıca:** prod'da `src/logs/application-*.log` **21 Temmuz'dan beri yazmıyor**;
gerçek loglar `~/.pm2/logs/cryptohighway-out*.log` içinde. Log ararken oraya bak.

## LANDED — iOS (f2d1d3b, 63e1982, build 227)

- **DETERMİNİSTİK KAYIT KATİLİ:** `sendVerificationCode` HAM e-posta yolluyordu,
  `confirmVerificationCode` lowercase. Sunucu Redis anahtarını e-postadan birebir
  kuruyor ⇒ e-postasında **tek bir büyük harf** olan hiç kimse kayıt olamıyordu ve
  "kodun süresi doldu" yalanını görüyordu. Autofill/şifre yöneticisi/yapıştırma
  klavyedeki `.never` autocapitalization'ı atlar. Tek nokta: `AuthViewModel.normalizedEmail`.
- **Sessiz ekranlar konuşuyor:** ForgotPassword (hata hiç yazılmıyordu),
  ResetPassword (tamamen sessizdi), AvatarSelection (boş grid + "Try again" yok),
  ForgotPasswordVerify (sebep `{ _ in }` ile atılıyordu). Hepsine in-flight kilidi.
- **Kalıcı donma:** `getAuthUser`'ın `currentUser=nil` dalı hiçbir callback
  çağırmıyordu ⇒ OAuth'ta "THE GATE IS OPENING" spinner'ında sonsuz asılma.
- **`AuthViewModel.funnelMessage(step:error:)`** — adımı bilen hata dili (EN+TR).
  Genel ErrorMapper yanlış şey söylüyordu: OTP hatası `EXPIRED_TOKEN`'a düşüp
  "oturumunuz doldu" diyordu. OAuth **iptali artık hata değil**.
- **`AuthTelemetry.swift`** — public `POST /logs/error` (authenticator'dan ÖNCE
  mount, `.strict()` şema). `/analytics/events` **yapısal olarak kullanılamaz**:
  token ister + buffer yalnız bellekte ⇒ giriş yapamayan kullanıcıdan asla event
  gelmez. Diske kuyruklar, çevrimdışıysa bekler. **Prod'a karşı doğrulandı: 201,
  `userId: null`.** `extra` alanları temizlenmez, **REDDEDİLİR** (karakter
  değiştirmek PII kalkanı değil).
- **PrivacyInfo.xcprivacy:** `OtherDiagnosticData` + `DeviceID` eklendi. DeviceID
  **Linked=true** — push jetonu hesaba bağlı ve **bugüne dek hiç beyan
  edilmemişti**. Politikanın 3 yüzeyi de güncellendi (web + uygulama içi EN/TR).

## LANDED — Backend (7619ee0, prod'a DEPLOY EDİLMEDİ)

`src/utils/redisKey.ts` → `normalizeEmail` + `getPreVerifiedKey`; `pre-verified:`
iki yerde elle kuruluyordu ve **yazanla okuyan farklı kaynaklardan besleniyordu**
(gövde e-postası vs Firebase jetonu). 3 test **mutasyonla kanıtlandı** (tam o 3'ü
kırmızı, diğer 20 yeşil), `git diff -- src/` temiz.

## KAPIDAKİ YABANCI MARKA (kullanıcı "kediyi kaldır" dedi, bulunan daha ağır)

`authoptions1/2/3` bize ait değildi: biri **"Pro/Ultra/DRiP/Studio/Portfolio/
Lend/Stake/Perps"** (hiçbiri uygulamada YOK), diğeri **Jupiter'in pazarlama
görseli** — gerçek token'lar, gerçek dolar fiyatları, "DAO Resolution / Vote Now".
App Store hakeminin gördüğü İLK yüzey hem olmayan finansal ürün vaat ediyor hem
"gerçek para yok" çerçevesini kapıda yalanlıyordu. **Depodan silindi.** Yerine
`BrandGateMark.swift`: Logo.svg yörünge geometrisi Canvas'ta çizilir, 60 Hz'e
sabit (tur ~24 sn), stateless. Simülatörde **iki cihaz boyutunda gözle
doğrulandı**, üç turda düzeltildi (yaylar birbirine giriyordu / ortada boşluk
deliği / ayrılan alandan taşma).

**Binance:** kullanıcı "powered by binance" istedi, **YAZILMADI** — ortaklık ima
eder. Ekranda "MARKET DATA · BINANCE PUBLIC API". Disclaimer'a EN+TR
bağlantısızlık beyanı eklendi (repoda hiç yoktu). Şirket unvanı 3 dosyada 3 farklı
yazılmıştı, kanonik: **PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ**.

**Why:** Bulunan her şey ÖNCEDEN vardı ve hiçbiri görünmüyordu — çünkü auth
hunisinden sunucuya raporlanan hata sayısı SIFIRDI. Görünürlük olmadan "kayıt
çalışıyor mu" sorusu ancak elle sondajla cevaplanabiliyordu.

**How to apply:** Kullanıcı bir semptom bildirdiğinde önce **kendi izlerini ele**,
sonra kod oku. Yeni auth yüzeyi eklerken: hata ya "bakılıyor" ya "sebep"
göstermeli, in-flight kilidi olmalı, `AuthTelemetry.report` çağırmalı.
İlgili: [[deploy-discipline]], [[solve-dont-diagnose]], [[canvas-stateless]],
[[project-launch-audit-2026-06-11]].
