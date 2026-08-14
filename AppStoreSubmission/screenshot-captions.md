# Ekran Görüntüsü Caption'ları — 6'lı Set (EN + TR)

> Kaynak: strategic-marketing skill koşusu (2026-08-09, hasım-denetimli).
> Kural ailesi: alt başlıkla ("Real prices. Real discipline.") aynı ses —
> Real/Earn/Kazanılır. Zahmetsizlik iması sıfır; her sayı kod-kaynaklı.
> Kullanıcıların çoğu açıklamayı okumaz — konumlama yükünü fiilen bu yüzey
> taşır. Sıra kritik: kart önizlemesinde İLK 3 görünür.
>
> Görüntü çekimi USER TASK (cihazda build 232+; caption'lar ASC'de görüntü
> üzerine ya da altına). Çekimden önce yüzeyin bugünkü haliyle eşleştiğini
> doğrula.

| # | Ekran (kaynak yüzey) | EN (≤5 kelime) | TR | Taşıdığı eşik |
|---|---|---|---|---|
| 1 | LFA oyunu — `NewComponents/Activity/InstantComboView.swift` | LFA. Earn every combo. | LFA. Her combo kazanılır. | arzu (kalp mekanik, kazanılmış güç) |
| 2 | Terminal — `View/Main/Terminal/` | Live prices. Simulated money. | Canlı fiyat. Sanal para. | kesinlik+güven (gerçek mekanizma + sim çerçevesi) |
| 3 | P1X anı — `Components/LFAGame/LFAOmegatsuResultHost.swift` | P1X is never sold. | P1X asla satılmaz. | güven (kanun; `tier-grant.config.ts:101`) |
| 4 | Quantum Forge — `View/Main/Forge/QuantumForgeView.swift` | Forge: odds shown up front. | Forge: olasılık baştan açık. | kesinlik (adil sistem) |
| 5 | Lider tablosu — `View/Main/LeaderBoard/` | Climb. Every rank earned. | Tırman. Her sıra kazanılmış. | arzu (statü, zahmetsizlik-karşıtı) |
| 6 | Kurucu töreni — `View/MainTabView.swift:930` (`presentEarlySupporterPop` → RealizePop) | First 10,000: founder gear. | İlk 10.000: kurucu teçhizatı. | arzu/aciliyet (sunucu-sayaçlı kıtlık; `early-user-reward.service.ts:34`) |

> ⚠️ **#6 KAYNAK DÜZELTMESİ (2026-08-12).** Bu satır `WelcomeCarouselHost.swift`
> diyordu — **o dosyada kurucu içeriği SIFIR** (`grep 'ounder'` → 0 isabet).
> Çekim oraya gitseydi caption'ın söylediği şeyi göstermeyen bir kare üretilirdi.
> Gerçek teslim yüzeyi kurucu RealizePop töreni.
>
> Aynı turda töreni DOĞRU söyleyecek hâle getirmek gerekti (İ-07): alt yazı
> `"BASIC — YOURS FOR LIFE"` idi — doğru ama grant'ın **1/5'i**. Sunucunun
> fiilen verdiği: **3.000 Gold · KEYBOARD · FIRE_MASTER · REFINE_MASTER ·
> ömür boyu Basic**. Alt yazı `"3,000 GOLD · KEYBOARD · TWO MASTERS"` oldu ve
> aynı hediyeyi ikinci kez kutlayan 2,2 sn'lik ikinci vuruş silindi.
>
> **Çekim notu:** bu tören ilk oturumda TEK SEFER basılır. Kare için ya temiz
> kurulum + ilk-10.000 slotu olan taze hesap gerekir, ya `earlySupporterToastShown`
> UserDefaults anahtarı sıfırlanır. Sayaç gerçek durumla çelişmemeli.

## Cihaz boyutları + zorunlu kareler

**Cihaz boyutları (ASC upload):**
- **6.9" ZORUNLU** — iPhone 17 Pro Max (simülatör kabul). ASC'nin istediği
  zorunlu iPhone boyutu bu; küçük boyutlar 6.9" setinden otomatik ölçeklenebilir.
- Ayrı küçük-boyut seti opsiyonel; yüklenecekse aynı 6 kare, aynı sıra.

**Her karede zorunlu kontrol (çekim ANI checklist'i):**
- [ ] **SIMULATED çipi görünür** — özellikle **#2 (Terminal)** ve **#3 (P1X anı)**
  karelerinde çip/footer kadraj İÇİNDE olmalı (compliance kanıtı görselde).
- [ ] **Gerçek-para iması YOK** — kazanç/para çekme/yatırım çağrışımı yapan
  hiçbir öğe, rakam veya metin kadraja girmez.
- [ ] **EN storefront için EN UI** — cihaz dili English ile çekilir; TR
  storefront seti ayrıca TR UI ile çekilir (dil karışımı tek karede bile olmaz).

## Çekim notları
- Cihaz: iPhone Air (6.9" gereksinimi için 17 Pro Max sim de kabul); Release
  build; HUD KAPALI; kimlik kuşanılmış (worn doktrin) — jenerik neon değil.
- #2 ve #3 SIMULATED çipini görünür kadraja al (compliance kanıtı görselde).
- #6 kurucu RealizePop töreni (kaynak düzeltmesi yukarıda); çekim reçetesi `screenshots-6.9/DURUM.md`de.
- Alt başlık "discipline" der — görüntüler jenerik kalırsa konum tek kartta
  çöker; caption + görüntü + alt başlık tek aile konuşur.
