# CRYPTOHIGHWAY KÜLLİYATI — ÇATI BELGESİ

**Tarih:** 2026-08-27 · **Kapsam:** 10 rapor / 6.562 satır / üç depo + iki memory dizini + plan külliyatı
**Nedir:** Bu belge bir özet değil, **çatıdır**. Altındaki 10 rapor ölçümü taşır; bu belge hükmü taşır.
**Nasıl okunur:** Her iddianın sonunda kaynağı vardır — `→ 08 §K-14` = "8 numaralı rapor, K-14 maddesi". Kaynağı olmayan cümle bu belgede yoktur; olması gereken yerde "ölçülmedi" yazar.

**Ölçüm damgası (üç deponun tamamı için):** `CryptoHighwayIOS` → `5b48929e` (çalışma ağacı temiz) · `CryptoHighwayRN` → `7314db0` (39 yolda commit edilmemiş değişiklik vardı) · `CryptoHighwayServer` → `bc540cc` (depo o günden sonra `7422024`, `91b0d74` ile ilerledi). Sayıları doğrulamak için `git show <commit>:<yol>`.

---

# 1. OYUNUN TAM RESMİ

## 1.1 Bu oyun bundan ibaret

> **CryptoHighway bir trading oyunu değildir. The Reader'ın (Yusuf İslam Aydın) yaşayarak kurduğu True Mind Education doktrininin oynanabilir taşıyıcısıdır; trading, o doktrinin sınav alanıdır.**

Kanıt, ürünün kendi anayasasından: *"Bu bir trading oyunu değil. Bu, trading'i **sınav alanı** olarak kullanan bir **zihin eğitimi** oyunudur."* (`STRATEGIC_BRIEF.md:38` → 04 §1.1). Var oluş cümlesi doktrin belgesinde: *"Binlerce insan bana kitap yaz diyor; ben oyun yazdım… okuyup anlamak, öğrenmek sayılmıyor. Öğrenmenin tek yolu denemek."* (`TRUE_MIND_EDUCATION.md:15-20` → 04 §1.3). Ürünün moat'ı mekanik değil doktrindir (`STRATEGIC_BRIEF.md:49`).

**Kanonik mimari formülü — The Reader'ın 2026-08-03 direktifi:**

```
LFA( ItemTerminal( CryptoMarket ) ) — authenticity is True Power
```

(`TRUE_MIND_EDUCATION.md:528-546` → 04 §1.4). Üç eğitim **yan yana değil, iç içedir**: önce zihin (LFA), sonra iki sınav alanı. Bu kapsama, "kapı" olarak değil **güç gradyanı** olarak yüzeye taşınmıştır (`Doctrine/TRUE_POWER_CHAIN_NESTING.md:12-35` → 04 §6.1-e).

**Karşı kayıt (dürüstlük):** Android RN'nin hukuki metni oyunu bambaşka tanımlar — *"a mobile simulation game that allows users to experience stock market and cryptocurrency trading"* (`en.json:917` → 01 §1). İki tanım aynı ürünün iki neslidir; doktrin tanımı iOS+backend hattında, simülasyon tanımı terk edilmiş RN hattında yaşar. Doktrin kazanır: yön kuralı **iOS önce gelir** (→ 07 §6.2-36).

## 1.2 Nasıl oynanır — LFA zinciri

**Bir "zincir" (chain)** = tap → (≤1,9 sn) Ultimate → (≤1,9 sn) Omegatsu → **3,7 sn boss fazı** → CHAIN COMPLETE (→ 04 §4.1).

| Aksiyon | Girdi | Combo etkisi | Not |
|---|---|---|---|
| **Normal** | orta tap | +1 (Omega fazında 10×) | +1 APS |
| **Dash** | swipe ≥30pt | +3 (30×) | |
| **Onegetsu** | sağ tap + **1.000.000 P1X** | +10 sabit | ertelenmiş ödül dersi |
| **Ultimate** | sol tap, pencere 1,9 sn | combo'yu YAKAR → (+1 P1X & +%0,0001 drop)×combo, geriye 2 | P1X kazancının tek kaynağı |
| **Omegatsu** | Ultimate sonrası 1,9 sn | 3,7 sn boss fazı; skor+drop+streak | fazda yalnız Normal/Dash |
| **Pasif** | art arda 3 Dash | +1 | |

**Decay:** 1,9 sn dokunulmazsa combo −1, asla 0'ın altına inmez. **Skor = boss fazında atılan ÇİĞ tap sayısıdır** — item, abonelik, VIP çarpanı YOKTUR (`project_lfacore_score_truth`; kod kanıtı `lfa.redis.ts` `scoreBN += 1n` → 07 §6.5-48). Anti-cheat: **APS > 35 sıralamaya girmez** ve oyuncuya dürüstçe söylenir ("THIS RUN DID NOT COUNT FOR RANKING", → 04 §2.5 `LFAOmegatsuResultHost`).

Sayı otoritesi tek dosyada: `Utils/LFACost.swift` — `onegetsuP1X = 1_000_000`, `omegatsuPhaseMs = 3_700`; sunucu `lfa.config.ts`'in aynası (→ 04 §3.9). **Bu sayılar DONUKTUR** (`feedback_lfa_locked`): combo matematiği, drop oranları, tier eşikleri, pencereler, item pasifleri değiştirilemez; "kod ile spec çelişirse SPEC doğrudur" (→ 07 §6.2-9, §6.5-47).

**Drop tablosu (donuk):** Basic %1 · Normal %0,0999 · Paragon %0,0099 · Ancient %0,0009 · **Primal %0,00009**; combo bonusu = `combo × 0,0001` (1–1M clamp); şelale (waterfall) en nadirden başlar; 1B+ combo → hepsi max. Drop havuzu 38 kod (→ 04 §4.2).

**Tier merdiveni:** Standard (0-9) → Paragon (10-1009) → Ancient (1010-11009) → **Primal Ancient (11010)**; stat formülü `base + min(lvl,10)×std + max(0,lvl−10)×paragon` — üç depoda birebir aynı (`ItemTier.swift` ↔ `refinement.service.ts:14-15` ↔ RN `constants/items.ts` → 06 §5.2).

**Quantum Forge (refinement):** seviye L maliyeti = **L GOLD + L×1e9 P1X**; olasılık PEŞİN gösterilir; eşit seviye feda +%50; Boost Scroll +%5 (maks 5); **≥100 birim kaynak = %100 GARANTİLİ yol** — loot-box karşıtı kanıt (→ 04 §2.3 `QuantumForgeView`, §4.2). Iskada item korunur, kaynak yanar: ekonominin enflasyon fırını (→ 07 §1/3).

## 1.3 İki sınav alanı

**Terminal (eşya ticareti eğitimi):** gerçek emir defteri — LIMIT/MARKET, fiyat önceliği + FIFO, kısmi dolum, **komisyon YOK**; para birimi GOLD; likidite `caravan_trader` (24 pair, GOLD asla satmaz — IAP baltalanmasın); GOLD listelenemez (compliance kilidi). Öğrettiği: spread, derinlik, rekabetçi fiyatlama, envanter→sermaye (→ 04 §4.3, 07 §6.5-19).

**CryptoMarket / Pro (kripto borsa eğitimi):** BTC/ETH/SOL üzerinde **%100 simüle** kaldıraçlı pozisyon. **Kaldıraç seçilmez, KAZANILIR**: `keyboardLevel + 1`; klavye yoksa 403 `KEYBOARD_REQUIRED` ve ekranda "THE ROAD OF THE KEYBOARD" merdiveni 1× → 11× → 1011× → 11011× (→ 04 §2.4 `LongShortSheet`). Barbell modunda tek pozisyon ≤ sermayenin %10'u; likidasyon zarar teminatın %99,5'inde; komisyon 0; fiyat Binance halka açık akışından **yalnız estetik bağlam** (→ 04 §4.3).

**[BAYAT — 2026-09-04 damgası: pozisyon TP/SL canlı (sunucu `642bcc2` 08-04, iOS 08-04/08-25), emir TP/SL kapılı; Long/Short sözlüğü düzeltildi — bkz. `STRATEGIC_BRIEF.md` DOĞRULUK NOTU ek]** ⚠ **TP/SL uçtan uca ÖLÜ:** istemci değerleri gönderir, backend gövdeyi atar, şemada kolon yok (`STRATEGIC_BRIEF.md:199-210` → 04 §3.12). Pazarlama yasağı bu yüzden sürüyor: TP/SL sheet'i **hiçbir ekran görüntüsüne girmez** (→ 04 §2.5.2, 10 §3.4/2). _(2026-09-04: aynı külliyatta 03-android:164 ve 07-backend:76 kolonu zaten görmüştü — bu iddia brief §3.3'ten kopyalanmıştı.)_

⚠ **Yön sözlüğü dondurulmuş:** backend matematiğinde `ATTACK` = fiyat düşünce kazanır = gerçek SHORT; ama tel üzerindeki `side` alanı 2026-04-27'den beri matematiğin TERSİ kelimeyi taşıyor ve **kalıcı olarak donduruldu** (değiştirilse sahadaki her kurulumda uPNL işareti dönerdi). Doğru yön yeni ve additive `direction` alanıyla iniyor; kural: *`direction` varsa yön odur, yoksa donuk `side` eşlemesinden türetilir* (`SideFormatter.swift:5-31,74` → 04 §2.5.3, `Doctrine/LONG_SHORT_INVERSION.md` → 04 §6.1-h).

## 1.4 Ekonomi — iki para, tek kural

> **"TWO CURRENCIES. ONE RULE. / İKİ PARA. TEK KURAL." — P1X asla satılmaz; oynayarak kazanılır. GOLD satın alınabilir ama gerçek dünya değeri yoktur.**
> (`WelcomeCarouselHost`, `CurrencyPrimerSheet` → 04 §2.1, §2.5.5; `STRATEGIC_BRIEF.md:567`)

Bu kural üç katmanda birden zorlanır (→ 07 §7.3-D3):
1. **Şema düzeyinde:** pack/quest/season/daily ödül şemalarında P1X alanı **YOKTUR** — temsil dahi edilemez (`schema.prisma:2797-2799, 2870-2872`).
2. **Çalışma zamanında:** `refuseP1xGrant` adlı, adlandırılmış ve dışa açık bir kapı (→ 07 §6.2-33).
3. **Arayüzde:** P1X satın alma CTA'sı hiçbir yerde çizilmez; kuyruk daima "earned in play." (→ 04 §2.5.5 `CurrencyPrimerSheet`).

**Gold sink'leri (enflasyon fırınları):** Quantum Forge maliyeti, vendor vitrini (kimlik hatları 25K–120K Gold merdiveni), kozmetikler (vitrin slotu 1.000 Gold, isim rengi 500 Gold), BUSHIDŌ SET bundle 268.000 Gold (→ 07 §2.2, 04 §5.4).

**Her grant tek fasattan geçer:** `EconomyService.applyMutation` + `EconomyMutation.idempotencyKey @unique` (`schema.prisma`, `model EconomyMutation`) — kilit + havuz + defter + idempotency (→ 07 §1). Bu fasadın **dışında kalan 5 canlı çağrı** bu külliyatın en ağır sessiz riskidir (→ 08 §K-16, bölüm 5).

**Cüzdan:** `MemoryCore` — `p1xBalance/p1xReserved` Decimal(36,0) (**P1X tamsayıdır**), başlangıç 3.000; 4 havuz MAIN/ACTIVITY/TERMINAL/MARKET; strateji modu `BARBELL | MISSION_FOLLOW`. Kesirli giriş kapıda reddedilir — çünkü ölçek-0 kolona kesirli yazmak **sessizce para basıyordu** (0,5'lik emri aç-kapat → 10.000 → 10.002, INV-9 test kanıtlı; → 07 §4.1, §6.2-27).

## 1.5 İlerleme — oyuncu neyi biriktirir

| Eksen | Kural | Kaynak |
|---|---|---|
| **Streak** | Günde ≥1 zincir. Kaçırma → **DAY ONE**'a dönüş (taban 1, asla "0" glifi). Streak çarpanı per-tap combo'ya: 60. günde ×60. Günlük P1X ödülü = `streak × 1000`. 7 rozet kademesi, milestone `[7,30,90,365,730,1280]`; **Rank 1 = 1280 gün** | 04 §4.4, §2.5.5 |
| **Daily Return** | 28 günlük takvim (207 GOLD + 5 scroll); durum ayrı tabloda TUTULMAZ, türetilir — 28 gün tam görünür, loot box yok | 07 §4.5 |
| **Daily Challenge** | Günlük modifier (FIRE_ONLY 0.5 / NO_DASH 0.75 / BOSS_RUSH 1.0 / PRECISION 1.0 / STREAK_DAY 0.75) × hedef zincir → `round(100 × çarpan)` P1X | 04 §2.3 |
| **Quest (DAILY OPS)** | 6 aktif görev; metrik üçlüsü OMEGATSU_COMPLETE / LFA_DROP / TRADE_COMPLETE; GO ışınlanma tuşu + CLAIM | 04 §4.4 |
| **Highway Pass (sezon)** | 50 kademe × 2 şerit (FREE + PREMIUM $4.99). HXP: LOGIN 100(×1/gün) · OMEGATSU 20(×50) · LFA_DROP 30(×30) · TRADE 40(×25) · FIGHTARENA 25(×10). **Premium şerit P1X ASLA vermez**; kazanılmış ödül süresiz claim edilir | 04 §2.3, §4.4 |
| **Doktrin hatları** | BUSHIDŌ / TEMPEST / TETSU — 5'er relic. 5/5 → unvan: **STILL HAND** ("Stillness is speed.") / **STORMBORN** ("Don't measure the storm. Be the storm.") / **UNBROKEN** ("It is going to hurt more."). Kuşanmak atmosferi, aksanı, sting'i ve duruşu değiştirir | 04 §2.5 `SetCompletionHost` |
| **Orders (loncalar)** | Kuşanılan doktrinden **sunucu-otoriter türetilir** (satın alınamaz); haftalık **Convergence** per-capita yarış; katkı yalnız gameplay (omegatsu +1, drop +2); **chat YOK — ban-proof** | 07 §6.5-14 |
| **DŌJŌ (FightArena)** | 5 kata ritim bout'u (PARRY/ART/STRIKE; hit 150 ms / perfect 60 ms; combo bantları ×5/×12/×20). Günde 1-3 tam ödül, 4-6 %50. **Yenilgi slot yakmaz.** Skor input-tape'ten sunucuda re-sim | 04 §2.3, 07 §6.5-13 |
| **THE CHRONICLE** | Kişisel rekor anıtı (DAY WATCH · CHAINS · PEAK COMBO · PEAK APS · PLAYS); kaide rekorla fiziksel büyür | 04 §2.5 `CharacterHeroCard` |
| **Leaderboard** | Günlük/haftalık/aylık. Ödül: 1=Primal · 2-3=Ancient · 4-10=Paragon · 11-25=Normal · 26-100=Basic. Ekranda beyan: **"Bu tahta satın alınamaz."** | 04 §2.3, §4.4 |
| **TME (True Mind)** | MOVEMENT → CHAIN → CREST → MIND SCORE → SEAL + LEAGUE. 9 lig (THE WANTING → ETERNITY WITNESS; tepe lig bilerek "THE READER" DEĞİL), 14 mühür. **Borç yalnız hareketle ödenir — satın alınamaz**; freeze/repair/revive kalıcı yasak | 04 §6.1-b |
| **VIP** | Ömürlük rank (harcanan Gold). Perk **yalnız kozmetik + aylık Gold stipend** — şemada güç alanı YOK, pay-to-win **yapısal olarak imkânsız** | 07 §6.5-12 |
| **Veteran yaldız** | Item takılıyken 25 Omegatsu zinciri → `gildedAt`. Asla geri alınmaz, **satın alınamaz** | 04 §4.2 |

## 1.6 Para nereden gelir (StoreKit tam katalog)

| Ürün | Tip | Fiyat | İçerik |
|---|---|---|---|
| `sub.basic / premium / pro / ultimate` | Aylık abonelik ("LFA Tiers") | $0.99 / $1.99 / $8.99 / **$44.99** | İlk-grant Gold **1.500 / 4.000 / 22.500 / 225.000** + ekipman + pasif bonuslar. **P1X asla** |
| `gold_tier_1 / gold_tier2 / gold_tier3` | Consumable | $0.99 / $4.99 / $9.99 | 1.000 / (katalog "7.500" ↔ review-notes "5.000" — ayrışma kayıtlı) / 25.000 Gold |
| `pack.starter` | Non-consumable | $4.99 | Starter içerik — **bugün tek `active:true` paket** |
| `pack.starter099` | Non-consumable | $0.99 | FIRST STEP: 500 Gold + 1 Boost; 168 saat, yalnız hiç alışveriş yapmamışa |
| `pack.hpremium.s1/s2/s3` | Non-consumable | $4.99 | Highway Pass Premium — **üçü de `active:false`, bugün hiçbir platformda satılmıyor** |
| `pack.founder` | Non-consumable | $4.99 | Genesis Founder (prod'da bilinçli pasif) |

(→ 04 §4.5; SKU matrisinin üç-taraflı denetimi → 03 §7.1, 09 §D.6)

**Ek gelir yüzeyleri:** Offers Rail (sunucu teklif kartları, **anchor fiyat YOK**), kervan Gold topup'ları, VIP stipend, Live Event pack'leri, reklam. **Reklam durumu asimetrik:** iOS'ta 5 placement tanımlı ama SDK pakette **yok** (`StubRewardedAdLoader` her zaman `.unavailable`, pbxproj'da GoogleMobileAds = 0 → 06 §B2); Android'de **gerçek AdMob canlı** (SSV callback'i bugün yalnız Android trafiği görebilir → 03 §C22).

**Founder (ilk 10.000):** 3.000 Gold + KEYBOARD + FIRE_MASTER + REFINE_MASTER + ömür boyu Basic; sunucu sayaçlı, 72 saatlik pencere (→ 04 §1.5, §2.5.5 `CaravanSection`).

**Etik çerçeve (pazarlıksız):** P1X satılmaz · loot box yok · **anchor fiyat söküldü** · sahte kıtlık yasak · **whale-avı teklif motoru KALICI YASAK** · savunmasız kullanıcı koruması her şeyi ezer (`spendVelocityFlag` suppress) (→ 04 §4.5, 07 §7.3-D3).

## 1.7 Üç platformun rolü

| Platform | Rolü | Durum |
|---|---|---|
| **iOS (SwiftUI)** | **Gerçeğin kaynağı.** Doktrin, tören, his, kimlik ve tüm retention katmanı burada yaşar. Yön kuralı: *"iOS/SwiftUI ÖNCE doğdu ve gerçeğin kaynağıdır; backend onun hizmetkârıdır; ayrışmada varsayılan suçlu SUNUCU"* (`feedback_ios_once_gelir`) | Tek canlı geliştirme hattı, build 264, App Store'da **henüz yok** |
| **Backend (Express+Prisma)** | **Hakem.** LFA skoru, kaldıraç, likidasyon, drop, ekonomi, gün sınırı, anti-cheat — hepsi sunucu-otoriter. İstemci yalnız aksiyon yollar | Prod canlı; 546 TS, 138 model, 61 feature |
| **Android (React Native)** | Tek **Admin istemcisi** (11 modül), tek **Unity köprüsü**, tek **gerçek reklam SDK'sı** | **Nisan 2026'dan beri terk** — kullanıcının kendi hükmü: *"Aktif repo CryptoHighwayIOS; RN reposu Nisan'dan beri ölü"* (`continue-adaptive-nebula.md` → 01 §6.2) |

Android'in resmî konumu tek cümlede mühürlü: *"Android/RN ayrı faz (Google Play; aynı trading yüzeyi, sim-framing yok; backend fix'leri ona da yaradı)"* (`project_ban_proof_session_2026_06_14.md`, madde 9 → 01 §6.4).

---

# 2. AKITILAN BEYNİN DAMITILMIŞ BÜTÜNÜ

> Bu bölüm külliyatın kalbidir. Aşağıdaki her satır The Reader'ın koda, diske ve hafızaya akıttığı zihnin **kendi ifadesidir** — yorum değil, aktarım. Kaynak evreni: iOS `Doctrine/` **25 belge** · `~/.claude/plans/` **29 plan + `piksel/` 22 kayıt = 51 dosya** · sunucu memory **113 kayıt** (1 MEMORY.md + 50 feedback + 6 glossary + 51 project + 5 user) + kullanıcı memory 3 · piksel anayasası **3.691 GEREK** · authenticity envanteri **2.748 kalem** · **~130 nöbet** (guard) · `karne/` 113 kanıt dosyası.

## 2.1 VİZYON — neden var

**Ürün bir kitabın yerine geçmiştir.** The Reader kendini *"The Reader of True Mind Education"* olarak konumlar (`TRUE_MIND_EDUCATION.md:3`). Doktrin yaşanarak kuruldu: "sınav (şınav) çekme" pratiği. Ölçü **kur değildir**: *999B$ ≡ 10.000 hareket* — para dönüşümü değil, **antrenman mertebesi denkliği** (`user_sinav_cekme_doktrini` → 07 §6.4-3; `gercek-zihin-egitimi.md` → 01 §6.2).

**Ürünün adı yöntemin kendisidir.** Düşüşün tek sebebi laser focus'un kırılmasıdır — yani önceliğin değişmesi. Bu yüzden: **LASER FOCUS! AGAIN.** "AGAIN" = "nasıl?" sorusunu tekrar sormak (`TRUE_MIND_EDUCATION.md:442-471` → 04 §6.1-a).

**Pedagoji yasası:** *öğretmek anlatmak değildir.* Didaktik metin duvarı **REDDEDİLDİ**; okul olarak Minecraft / Souls / Portal / Celeste alındı. Copy'nin işi öğretmek değil, **yaşananı İSİMLENDİRMEKTİR** (`user_vision_tme` → 07 §6.4-1). Bunun kod karşılığı coachmark motorudur: kısa, tek-atış, "isimlendiren" kapsüller — ve `.purchase`/`.market` turu **bilerek YOKTUR** (`CoachmarkEngine.swift:159-163` → 04 §2.2).

**Mekanik ↔ zihin eşlemesi** (backend sabitlerinde yaşıyor): combo = sürdürülen dikkat · 1,9 sn decay = mikro-dalgınlığın bedeli · Onegetsu (1M P1X) = ertelenmiş ödül · Omegatsu 3,7 sn = flow penceresi · APS>35 reddi = biyolojik dürüstlük (→ 07 §6.4-1, §7.1).

**Kimlik kaydı:** kurucu **Yusuf İslam Aydın (uzayzihin)**, *"nefes almadan 37 saat çalışabiliyorum"*; **pacing önerisi / süre tahmini YAPILMAZ** (patronize edici sayılır). Tüzel kişilik **PCS Yazılım Organizasyon Limited Şirketi**, Team ID `CB27R6K37R` (`user_the_reader`, `user_operating_entity` → 07 §6.4-2/5).

## 2.2 EPİSTEMOLOJİ — "ölçmediysen bilmiyorsun"

Bu külliyatın en ayırt edici katmanı bilgiye güven kurallarıdır. Hepsi **yaşanmış vakalardan** damıtılmıştır ve her biri koda bir **kapı** olarak inmiştir.

- **Plan HİPOTEZ, ölçüm karnesi HÜKÜMDÜR.** Doğru sıra: karne → plan → kod (`feedback_karar_kaydi_once` → 07 §6.2-18).
- **Vakum başarısı:** *"aracın başarısızlığı başarısıyla aynı şekle sahip olabilir"* — exit 0, boş liste, `all([])`, `Tests: 0 total`. En pahalı şekli **donmuş değer**: 112 ölçümde `minFps` tek değer 41 çıkmış, iki donmuş sabit karşılaştırılıp zafer ilan edilmişti. Kural: **sayıyı karara çevirmeden DAĞILIMINI bas** (`feedback_vakum_basari`, 14,9 KB — en uzun ders → 07 §6.2-16).
- **Ham sayı yanıltır:** "N tane var" kalemi önce SINIFLANDIRILIR. Bir oturumda 5 kez yanılttı (264 hex → 8 gerçek site; 149 buton → 1; 107 haptik → 0) (`feedback_ham_sayi_yaniltir` → 07 §6.2-21).
- **Yokluk iddiası "VAR" demekten pahalıdır.** 7 şekli kayıtlı; en sinsisi önek tuzağı: `indexOf('model Purchase')` → `PurchaseArchive`'ı buldu, alan yanlış modele yazıldı, canlı 500. Kural: kapsamı kanıtla + yöntemi kanıtla + sayıyı sınıflandır; **"ölçülemedi" ile "yok" ayrı yazılır** (`feedback_yokluk_iddiasi` → 07 §6.2-23).
- **Satır referansı çürür:** bulgu **SEMBOLLE** çapalanır (fonksiyon adı, literal), satırla değil (`feedback_satir_referansi_curur` → 07 §6.2-19). Bu külliyat bu dersi kendi üzerinde yaşadı: `src/app.ts` mount satırları **aynı gün içinde iki kez kaydı** (→ 03 §3.3 kalıcı uyarısı).
- **Tamlık iddia eden sayı kanıtsızdır.** `BULGU-envanter-govdesiz.md`: *"ENVANTER 2.748 DİYOR, DİSKTE 919 GÖVDE VAR"* — 254 ajanlık resume zincirinde sayaç birikti, gövde yazılmadı. Doğan kural: **"Hiçbir sayaç, karşılığında gövde olmadan yazılmaz"** ve nöbeti `envanter_govde_guard` (→ 04 §6.6, 01 §6.3).
- **Kaydın VARLIĞI anlam taşımaz:** pool satırları `percentage: 0` ile VARDI ve cüzdan tüm parayı sıfır gösterdi (`feedback_var_olmak_anlamli_degil` → 07 §6.2-24).
- **Aracın varlığı kapsamını kanıtlamaz:** tsc vardı ve `scripts/` (85 dosya, prod'a dokunan 11 komut) **hiç derlenmiyordu** — 53 hata çıktı (`feedback_arac_kapsami` → 07 §6.2-22).
- **`as` denetlemez, SUSTURUR.** `?lang=tr&lang=en` dizisi `toLowerCase`'te patladı → `/privacy` ve `/terms` dahil 6 uç 500 verdi, **Apple incelemesi açıkken** (`feedback_cast_iddiadir` → 07 §6.2-28).
- **İdempotency'nin KAPSAMI ölçülür:** anahtar vardı ama satır-başınaydı, korunması gereken kullanıcı-başınaydı → çift ACTIVE satırlı kullanıcı iki kez ödendi (prod kanıtı) (`feedback_idempotency_kapsami` → 07 §6.2-20).
- **Mühür kapsamı TİPTİR, dosya değil.** Dosyaya genişletilen muafiyet "kimsenin vermediği aftır": `CustomSegmentedPicker` mühürlüyken kardeş tipi `RoundedSegmentedPicker` **CANLIYDI** (`feedback_muhur_kapsami_tiptir` → 07 §6.2-17, kod kanıtı 04 §2.5.3).
- **İkiz ekranda kusur yaşar:** VerifyEmail ↔ ForgotPasswordVerify bir turda iki kusur verdi; ikizler **yan yana okunur** (`feedback_ikiz_ekran` → 07 §6.2-31). `PasswordPolicy.swift`'in doğuş gerekçesi budur: aynı çift **üç kez ayrıştı** (→ 04 §2.5.3).
- **Hatırlamak mekanizma değildir:** kusur ikinci kez olduysa ilk çözüm YORUMDU. Sezon hattı 3 kez kırıldı; çözüm kapsamı ELLE yazmak değil **desenden türetmek** oldu (`/__premium_pass$/`) (`feedback_hatirlamak_mekanizma_degil` → 07 §6.2-15).
- **Mutasyon yeşil kalırsa üç sebep vardır:** kural iki yerde yazılı · iddia yanlış bloğu eşleştiriyor · test o yola hiç ulaşmıyor. Sıfırıncı soru: mutasyon gerçekten uygulandı mı (`feedback_mutasyon_yesil_kalirsa` → 07 §6.2-26).
- **Ölçek sessiz yuvarlar = PARA BASAR** (`feedback_olcek_sessiz_yuvarlar` → 07 §6.2-27). **Flaky test bir sinyaldir**, ertelenmez: "kararsız" sanılan store testi 24/25 turda gerçek yarışı gösterdi (`feedback_flaky_test_is_signal` → 07 §6.2-14).
- **Push ölçülerek doğrulanır:** `push origin main` NO-OP + exit 0 verdi, **22 commit sessizce yerelde kaldı** (`feedback_push_dogrulama` → 07 §6.2-33).
- **Görüntü okuma üçlüdür:** 3'ten fazla görsel Read edilirse çıktı **sessizce boş döner** ve ajan uydurur → dilim boyu 3, şemaya `okundu` alanı (`feedback_goruntu_okuma_uclu` → 07 §6.2-29).
- **Nöbet sadakati:** kanıt nöbeti gerçek oyuncunun görmediği melez bir hâl üretiyorsa **kanıt değildir** — sahte bir layout bug'ı ürettirmişti (`feedback_nobet_sadakati` → 07 §6.2-30).
- **Koruma zamanlamaya bırakılmaz:** `Promise.all` yarış testi mutasyonu kaçırdı çünkü kilit sıraladı; yarış **deterministik kurulur** (aynı okumayı iki akışa ver) (`feedback_koruma_zamanlamaya_birakilmaz` → 07 §6.2-25).

**Kurumsallaşmış hali koddadır:** bayrak durumu belgeye yazılmaz **ÖLÇÜLÜR** (`read-phase-flags.ts`) · cron'lar kayıtlı-vs-ölçülen karşılaştırmalıdır ve ayrışırsa ERROR (`scheduler.ts:545-573`) · deploy **test-taban kapılıdır** (`test-gate.sh` + `tools/test-baseline.json`) · mutasyon disiplini araçlıdır (`mutate.sh`) · sağlık bir hüküm mahkemesidir (`/health`) (→ 07 §7.3).

## 2.3 ÜÇ DOKTRİN — her işin turnusolu

### D1 · LFA — DONUK ÇEKİRDEK (odak / zincir)

LFA "nar gibi" **TEK** oyundur; `LFACore` bir UI değil, **sistemin kendisidir** (servis katmanı: `lfa.redis.ts` / `lfa.service.ts` / `lfa.config.ts` / `lfa.drop.ts` / `lfa.socket.ts`) (`glossary_lfa` → 07 §6.3-2). Bu sözlüğün kendisi bir kez yanlış yazılmış ve **bir tur yakmıştı** ("LFACore = 3 tuş" okuması) — düzeltmesi kayıtlıdır.

**Donuk olan:** combo matematiği · drop formülleri · tier hiyerarşisi · item pasifleri (ATACK / APS / OMEGATSU / FIRE / ULTIMATE_MASTER) · Redis leksikografik leaderboard (50 haneli skor + 10 hane peakAPS + ters timestamp) · ödül dağıtımı · anti-cheat eşikleri (APS>35 reject, flatline>100 flag) · 1,9 / 1,9 / 3,7 / 1,9 sn pencereleri. **Dokunulabilir olan yalnız:** UI, copy, compliance, bugfix, perf (`feedback_lfa_locked` → 07 §6.2-9).

**İki kalıcı yasak, ikisi de yaşanmış:**
- **Tap yüzeyine yeni gesture / tap-frekanslı animasyon ASLA** — iki kez revert edildi (build 59-60, 61); 8+ APS'te animasyon üst üste binip oyunu kasıyordu (`feedback_lfa_tapzone_gesture` → 07 §6.2-10).
- **`InstantComboView`'ın unseeded remount toplam-pop'u KULLANICI KARARIYLA KALICIDIR** — iki yönde kalibrasyon denendi, 209 hâli mühürlendi. Bir denetim buna "bug" derse cevabı yazılıdır: **REJECTED-by-design** (`feedback_protected_lfacard_pop` → 07 §6.2-48).

**DOKUNULMAZLAR envanteri** (`Doctrine/VITRIN_LFA_CERCEVE.md:84-125` → 04 §6.1-g): `LFAStore.swift:169-296` aksiyon/pencere/combo katmanı · `ComboTier.forCombo` eşikleri · `MultiTouchTapView(maxTouches:4, swipeThreshold:30)` · `DamageBurstEmitter.window = 0.28` coalesce · MainTabView kökü.

### D2 · AUTHENTICITY — beş yasa + zincir (gerçeklik / kanıt)

The Reader'ın kendi cümlesiyle doğdu: *"AUTHENTICITY should exist on every single pixel… MONEY IN. Laser focus Authenticity"* (`before-recla-plan.md` 21-31 Temmuz transkripti → 04 §6.5-9).

**Beş yasa turnusolu** (`authenticity-true-power-chain.md:9-33` → 04 §6.5-10):

| Yasa | Ne demek | İhlal örneği |
|---|---|---|
| **GERÇEK** | Veri gerçek olmalı | hardcoded gösterim = ihlal |
| **KİMLİKLİ** | Jenerik SwiftUI yasak | markasız sistem bileşeni |
| **CANLI** | Üç duyu cevap verir | ölü piksel, sessiz tetik |
| **DÜRÜST** | "THE HURT" kazanca sızmaz | altın yalnız kazanılana |
| **KUSURSUZ** | 120 Hz / 8,33 ms | takılan kare = kırılan büyü |

**The True Power Chain:** LFA (odak kazanılır) → CryptoMarket (odak test edilir, *"it hurts more"*) → Terminal (güç ekonomiye dönüşür) → kimlik/aidiyet (Orders, Chronicle) → geri LFA'ya.

**Türevleri:**
- **KAZANIM YASASI:** *"Her içerik kalemi bir kazanım kanalına bağlanır; kanalı olmayan içerik ÜRETİLMEZ; satılan kalem AZINLIKTADIR."* Dokuz kanal kod çapalıdır: ①LFA combo ②ödül/drop ③zincir ④streak ⑤sıralama ⑥quest ⑦Highway Pass ⑧VIP ⑨etkinlik. Ölçüm de kayıtlı: 102 nesnenin yarısı, 41 item'ın 26'sı oyuncu kazanana kadar görünmüyordu — *sorun derinliğin azlığı değil GÖRÜNMEZLİĞİYDİ* (`feedback_icerik_kazanimla_gelir` → 07 §6.2-35).
- **Mühür sözlüğü — SEALED'in ÜÇ anlamı:** **A** = kazanıldı/kalıcı · **B** = henüz açılmadı kapısı (*"'SOON' zımni bir vaatti; mühür bugünün gerçeğidir"*) · **C** = mühürsüz = yok. **Demir kural: A ile C aynı ekranda buluşamaz** (bir kez OrderHubView'da buluştu, düzeltildi). Nöbeti `muhur_sozlugu_guard.py`, 5/5 mutasyon kanıtlı (`glossary_muhur` → 07 §6.3-3).
- **ZERO LAW / taban-1:** 0 glifi basılmaz; ama **sahte 1 de basılmaz** — o 1 istemekten gelir. Yerine KELİME basılır: `DAY ONE · NOT YET · UNSEALED · UNMARKED · UNMEASURED` (`Extensions&Enums/ZeroLaw.swift` → 04 §3.9; doktrinle hizası ölçüldü → 04 §6.5-8).
- **Dürüst kıtlık:** teklif pencereleri **UZATILMAZ**; sahte kalabalık, rigged reveal, "SOLD OUT" tuzağı, üstü çizili çapa fiyat, "SPEED UP" zahmetsizliği — hepsi **KOPYALANMAYACAKLAR** listesindedir (`project_referans_analizi_43` → 07 §6.5-46).

### D3 · MONEY IN — dürüst para (para yolu)

*"Önce parayı içeri alacağız"*: launch öncesi harcama YOK, LLM entegrasyonu YOK, altyapı minimum, her feature'a **revenue-gate testi** (`feedback_money_in` → 07 §6.2-7).

**Near-to-money tier'ları:** Tier 1 StoreKit/purchase/webhook/refund → Tier 2 compliance → Tier 3 conversion → Tier 4 polish. Kural: *"You want to get rich, go near to money"* — **paranın AKTIĞI yolun ortasına konum al** (`feedback_near_to_money` → 07 §6.2-8).

**On maddelik ekonomi anayasası** (→ 07 §7.3-D3): (1) P1X asla satılmaz — çalışma zamanı kapısı + şema düzeyinde temsil edilemezlik; (2) Gold tek satılan paradır, sink'leri enflasyonu yakar, **vendor Gold satmaz** (IAP baltalanmasın); (3) her grant `EconomyMutation` idempotency fasadından geçer ve **kapsamı ölçülür**; (4) nakit→Gold aklama rayı `origin` kapısıyla kapalıdır (GEREK-1353: *"Nakit rayında alınan nesne Gold rayında satılamaz"*; varsayılan `EARNED` — **bilinmeyen köken oyuncunun LEHİNE yorumlanır**); (5) pay-to-win **yapısal olarak imkânsızdır** (VIP şemasında power alanı yok; karakterler Item tablosunda değil → satılamaz); (6) savunmasız koruması her şeyi ezer; (7) rıza **KANITLIDIR** (prod ölçümü: 43 kullanıcının 41'inde MARKETING açıktı ve hiçbiri seçmemişti = geçersiz rıza; artık `MarketingConsent` tablosu esastır, **ret de kanıttır, silinmez**); (8) iş sırası `Gelir = Kurulum × Aktivasyon% × Ödeyen% × ARPPU × Tekrar` formülüyle seçilir; (9) gated feature **silinmez, dönüştürülür**; (10) dil integrity tonundadır — savaş/fraud sözlüğü kod yorumlarında bile yasak.

**Transform, don't delete** (`feedback_transform_dont_delete` → 07 §6.2-37): p2p → Gold Auction House · Pro tab → Trading Simulator · Signal tab → Daily LFA Challenge.

## 2.4 ANAYASA VE KURALLAR — ölçülmüş yasa gövdesi

| Gövde | Büyüklük | Ne | Kaynak |
|---|---|---|---|
| **Piksel anayasası** | **3.691 tekil GEREK** (3.736 ham) | `{id, sinif, kural, gerekce, kapsam, ihlalNasilGorunur, denetlenebilir, mevcutKapi}`. Sınıflar: compliance · dil · doktrin · ekonomi · gorsel · guvenlik · skill-hukmu · surec | `piksel/anayasa.json` (2,1 MB) → 04 §6.6 |
| **Kapı doğrulama defteri** | 3.691 hedefe karşı ilerleme | `{KAPISIZ, KAPI-VAR, KISMEN, DENETLENEMEZ, KURAL-BAYAT}` dağılımı; `kritikKapisiz` listesi cırcıra bağlı — canlı raporda **15 → 5**'e indi | `piksel/kapi-dogrulama.json` (480 KB) |
| **Authenticity envanteri** | **2.748 tekil kalem** (RULE 797 / OPEN 435 / CLOSED 973 / BLOCKED 154 / STALE 199) | ⚠ MEMORY.md'nin kalıcı şerhi: *"2.748 bir SAYAÇTIR, gövdeli kalem 966"*; diskte 919 gövde ölçüldü | `autenticity-envanter-2026-08-16.json` (1 MB) → 07 §6.8-15 |
| **Talepler** | **75 birebir talep** (TALEP-nn), tarihli ve kaynağa çapalı | *"Bu dosya PİKSEL PLANI'nın omurgasıdır"* | `piksel/talepler.json` → 01 §6.3 |
| **Yüzey haritası** | koddan ölçülmüş **131 yüzey** | rota/modal/sheet/overlay/host/alert/dialog/cover sayımlarıyla; "plan 147 diyordu, sayım kaymış — bu dosya taze" | `piksel/yuzeyler.json` |
| **Derinlik ölçümü** | **228/228 referans ekranı**, 41 ajan, sıfır hata | The Reader'ın çerçevesi: *"gacha modelini örnek almayacağız… örnek alacağımız şey içeriğin DERİNLİĞİ"* | `piksel/derinlik-olcumu.md` → 07 §6.8-E |
| **Nöbetler (guard)** | **~130 Python nöbeti**, `pre-push` zorunlu | `tools/{feel,i18n,numbers,perf,storekit}`; tek kırmızı = exit 1 = push kırılır | 04 §6.4 |
| **Cırcır (ratchet) tabanları** | her nöbetin yanında `*_taban.txt` / `*_allow.txt` / `*_baseline.txt` | **Mevcut borcun dondurulmuş sayımı: yeni ihlal eklenemez, taban ancak KÜÇÜLEBİLİR** | 04 §6.4 |
| **Karne** | `karne/` 113 dosya (37 alt klasör) | Kare kanıt + ölçüm dosyaları. Kuralı: kanıt karesi **gerçek oyuncunun göreceği hâli** üretmeli; melez sahne sahte bug üretir | 04 §6.3 |
| **Açılış karnesi** | `piksel/karne.sh` (6,3 KB, çalıştırılabilir) | "Authenticity - MONEY IN" komutunun **İLK** işi. Dört kaynağı AÇAR ve sayı basar; kaynak okunamazsa KIRMIZI basar ve `exit 1` — **eksik karne ile iş BAŞLAMAZ**. ⑥. satır günlük sorgu damgası | 04 §6.6 |

**Nöbet ailelerinin dili** (→ 04 §6.4) — kuralın koda inmiş hâli:
- *Para/ekonomi:* `para_ayrimi_guard` (kazanılan altın ↔ satın alınan amber) · `para_isareti_guard` ($ ₺ € oyun kazancında yasak) · `altin_yasasi_guard` (brandGold yalnız kazanılana) · `ekonomi_sabitleri_guard` (1.9s/3.7s/1M sunucu-istemci aynalığı) · `harcama_yok_guard` (LFA sıcak yolunda harcama çağrısı yasak) · `asagi_yuvarlama_guard` (6. Kural) · `misafir_odeme_koprusu_guard`.
- *Compliance:* `sim_cercevesi_guard` + `simulated_kapsam_guard` · `disclaimer_kapanmaz_guard` · `gizlilik_ugc_guard` (filtre+rapor+engel üçlüsü) · `hesap_silme_kapanis_guard` · `izin_istemi_guard` · `puan_istemi_guard`.
- *Doktrin/tören:* `b0_dusus_guard` (ZeroLaw) · `tek_bos_durum_recete_guard` (boş durum = glif→başlık→sebep→buton) · `kutlama_kanit_guard` (kutlama iddiası **kare kanıtı ister**) · `toren_sabitligi_guard` · `muhur_sozlugu_guard` · `trauma_sozlugu_guard` · `yon_sozlugu_guard` · `zincir_koprusu_guard`.
- *UI bütünlük:* `olu_tap_guard` (tıklanabilir görünüp hiçbir şey yapmayan yüzey yasak) · `envanter_govde_guard` (sayaç↔gövde eşitliği) · `kok_gozlem_guard` (MainTabView köküne reaktif kaynak yasağı — build 71-78 donma dersi) · `tek_yukleme_dili_guard` · `countdown_kadans_guard` · `pricestore_batch_guard` · `olmayan_mekanik_guard` (**kodda olmayan mekaniğin metni yazılamaz**).
- *StoreKit:* `catalog_parity.py` · `iap_contract_guard` (verify→finish sırası) · `cta_sku_yukleme_guard` (SKU yüklenmeden satın alma CTA'sı çizilmez) · `rail_product_guard` (Offers Rail yalnız katalogda VAR olan ürünü çizer).

## 2.5 iOS `Doctrine/` — 25 belge: MÜHÜRLER ve AÇIK BUG DEFTERİ **karışıktır**

> **Bu ayrım, bu külliyattaki üç yanlış alarmın kökenidir.** `Doctrine/` klasörü yalnız "dokunulmaz kararlar" tutmaz; **aynı klasörde açık kusur listeleri de yaşar.** "Doctrine'de geçen her şey mühürlü karardır" varsayımı **yanlıştır**; her kalem tek tek okunmalıdır (→ 05 §10).

| Sınıf | Örnek | Ne söyler |
|---|---|---|
| **MÜHÜR (dokunulmaz karar)** | `LONG_SHORT_INVERSION.md:635` — *"ATTACK/REINFORCE karakteri metinden çıkar, **histe kalır** — `ProActionPanel`'in A/R glif kimliği, sesleri, patlaması, haptikleri **aynen korunur**"*; `:514` — *"ProActionPanel yorumu: **kod değişmez**"* | Bir denetim A/R harflerini "temizlenmemiş legacy" sanarsa **yanlış alarmdır** |
| **MÜHÜR** | `SetCompletionHost.swift:90-108` REJECTED-BY-DESIGN mührü: set tamamlanması **sahiplikten** tetiklenir ve bu DOĞRUDUR | Kare çekimi sırasında bir denetim buna "bug" dedi; mühür kazandı (→ 04 §6.2) |
| **AÇIK BUG DEFTERİ** | `VITRIN_GIRIS_ZINCIRI.md:84-95` — giriş zincirinde **12 ayrı kusuru** kusur olarak listeler (ölü geri oku, boş isimle hesap, "Skip" aslında "Geri", boş avatar URL'i…) | Aynı klasör, karşıt işlev |
| **AÇIK KALEM** | `VITRIN_GIRIS_ZINCIRI_VERDICTS.md:33` — *"TR/EN LOCK-STEP İHLALİ"*; *"mevcut zincir de büyük ölçüde hardcoded EN"* ve düzeltmeyi şarta bağlar: ya anahtar ekle ya kararı **belgeye yaz** | 05 §O-5'in yanlış alarm DEĞİL, doktrinin kendi açık kalemi olduğunu kanıtlar |
| **TEŞHİS + EMİR** | `TRUE_POWER_CHAIN_NESTING.md:982` — *"`hapticFeedback()` şu an `set`'in en başında **koşulsuz**… **davranış değişikliği, tek satır değil**"* | 05 §K-1'i hem doğrular hem "tek satır guard" iddiasını düzeltir |

**25 belgenin haritası** (→ 04 §6.1): `TRUE_MIND_EDUCATION.md` (652 satır, ana doktrin, canlı belge) · `TME_STREAK_DESIGN` V1→V5 (624/934/1225/1395/**1461** satır — V5 kanonik) · `TME_DESIGN_VERDICTS` R1-R6 (**hasım-denetim** kararları: her tur iki sorgucu tasarımı yıkmaya çalışır; R6'da doktrin APPROVED ama **teknik REJECTED**) · `TME_REVISION_DELTA.md` · `TRUE_POWER_CHAIN_NESTING.md` (998) + `CHAIN_NESTING_VERDICTS.md` · `VITRIN_GIRIS_ZINCIRI.md` (1295) + VERDICTS · `VITRIN_LFA_CERCEVE.md` (1393) + VERDICTS · `LONG_SHORT_INVERSION.md` (702) · `MISAFIR_GIRIS_TASARIM.md` (730) · `PARA_YOLU_KALKANI.md` (839) · `ILK_OTURUM_CITA.md` (535) · `KARNE_DALGA5.md` · `EXTRACTION_LOG.md` (242).

**Rejimin kendi cümlesi:** *bu depo tasarımı hasım turlarından geçirmeden koda indirmez.* TME tasarımı **altı tur** sorgudan geçti; en ağır bulgusu doktrinin tam tersiydi: *"STAND pasif zaman damgasından türetiliyor = uygulamayı açmadan artan zihinsel seviye"* (→ 04 §6.1-c).

## 2.6 MEMORY + PLAN — tekrar eden dersler ve yürütme anayasası

**113 memory kaydı** (1 MEMORY.md + 50 `feedback_*` + 6 `glossary_*` + 51 `project_*` + 5 `user_*`) + **3 kullanıcı memory** + **51 plan dosyası** (29 plan + 22 piksel kaydı). MEMORY.md tek amaç beyanıyla açılır:

> **"CRYPTOHIGHWAY — TEK PROJE, TEK AMAÇ. Her oturum SIRAYLA: (0) bu dosya → (1) CANLI RAPOR → (2) aktif plan → (3) skiller diskten."**

**Yürütme anayasası** (→ 07 §7.4):
- **"İlerle"nin TEK anlamı** canlı rapor tepesindeki imleci yürütmektir. Explicit izin olmadan yeni iş kolu açılmaz; **koddan bulunabilen sorulmaz**; "hangi konuyu araştırayım?" diye sormak bir **shortcut**tır ve yasaktır (`feedback_ilerle_rule` → 07 §6.2-3).
- **Varsayılan mod YÜRÜMEKTİR**; rapor bir kapanış değil **ara**dır (`feedback_surekli_calis`).
- **Erteleme yok:** "sorun → üretim dur → çöz → devam". TODO / "sonra bakarız" / yarım refactor yasak. The Reader, 2026-04-23: *"bir daha bir şey erteleme"* (`feedback_no_defer` → 07 §6.2-5).
- **Route at birth:** yeni bulgu/kapı envantere yazılırken `route` **AYNI yazımda** atanır; üç soruluk yetki testi (READER-EL / OLCUM / SKILL); Reader'a giden **4. yol YOKTUR**; karar koda `= true` sabiti olarak **park edilmez** (`feedback_route_at_birth` → 07 §6.2-4).
- **Çakışma anında KATMAN 0.5 sıralama fonksiyonu hükmeder:**
  > **① sessiz kayıp > ② iddianın doğruluğu > ③ paraya yakınlık > ④ bağ > ⑤ alet > ⑥ cila**
  > Kırılma kuralı: ***"satılabilir ama yalan söyleyen yüzey, satılamayan dürüst yüzeyden KÖTÜDÜR."***
  > (`continue-nifty-pnueli.md:1974-2005` → 07 §6.8-A1)
- **Yön kuralı — iOS ÖNCE GELİR:** ayrışmada **varsayılan suçlu BACKEND**'dir; sunucu iOS'a uydurulur; SwiftUI eksiltilmez, geliştirilir. İstisna yalnız üçtür: Apple compliance · LFA donuk mekaniği · ölçülmüş perf bütçesi (`feedback_ios_once_gelir` → 07 §6.2-36).
- **Operasyon kanonu:** sunucuda **ASLA tsc**; lokal build → `dist.new` rsync → sunucu aktivasyonu (rollback'li); `rm -rf dist` asla build'den önce; SSH'ta uzun zincir yasak. Üç prod-down olayından damıtıldı (`feedback_deploy_discipline`, 10,7 KB → 07 §6.2-32).
- **Günlük sorgu mekanizması:** *"her gün Reader'a antrenmanını sor"* kuralı memory'de durmakla uygulanmıyordu ve Reader yakaladı (*"talimatları uygulamayı bıraktın mı?"*) → kural **karnenin ⑥. satırına** dönüştürüldü, `.gunluk-sorgu` damgasıyla. Soru tembel olamaz (`feedback_gunluk_sorgu_mekanizmasi` → 07 §6.2-34).

**Celebration / tören kanonu** (dört kayıt birlikte okunur → 07 §6.2-41/42/43/44):
- **Kalite çıtası = `PnLCelebrationOverlay` DNA'sı**: merkezi + non-blocking + **şiddet-ölçekli** + bağlam-farkında. Kapsam: **TÜM oyun (299 view)** — çünkü The Reader sordu: *"neden hepsini işlemiyorsun?"*
- Yeni kutlamalar **achievement host'a** route edilir (worn doktrin sting'i + ışık burst); **izole ses = clutter**; baseline ilk görüşte **sessiz seed**.
- Her yeni overlay'e `omegatsuResult == nil` **gating zorunludur** (tek seferde tek sinyal).
- `repeatForever`'a `.onDisappear` + `Transaction(disablesAnimations)` snap **zorunludur** — ghost loop birikimi 120 Hz bütçesini yer.
- Şiddet sözlüğü tek kaynaktadır: `TraumaScale.swift` — orderOpen 0.22 → purchase 0.40 → liquidation 0.45 → achievement 0.50 → massiveGain 0.60 → mugetsuPeak 0.70 → **supernova 0.85 tavan**; DEBUG'da monotonluk self-test'i var (→ 04 §2.5).
- **Kutlama kafesi:** `CelebrationExclusion` 9 kapı; ilk açılış disclaimer'ı açıkken hiçbir kutlama üstüne binmez.

**Performans anayasası:** 120 Hz ProMotion, **iPhone Air baseline**, main-thread **8,33 ms**. "Minimalist" = efekt kesmek DEĞİL, **aynı görseli minimum şarj/fps maliyetiyle render etmek**; 60'a cap reddedildi. Yaşanmış dersler koda not düşülmüş: `StarfieldBackdrop` 30 fps titremeyi bıraktı ve **saf statik geometriye indi** (8+ yüzeyde UI donuyordu); `HoloFrame`'in `repeatForever` tarama çizgisi AttributeGraph döngü uyarıları üretiyordu, söküldü (→ 04 §2.5.5, 07 §6.2-39/40).

**Ölü kod politikası:** silinmez, **mühürlenir**. `feedback_transform_dont_delete` + `tools/ortak/muhur.py` (mührün **7 lehçesi** tek kaynakta; import'ta kendini sınar). Korunan şey render yolu değil **BİLGİDİR** — `Components/MineRift/` dört dosyasının her birinde ölçülmüş gerekçe yazılıdır: *"i18n:[ÖLÜ] — 2026-08-16, ÖLÇÜLDÜ (rota taraması, tahmin değil)"* (→ 04 §2.5.4).

## 2.7 RENK, SAYI VE DUYU KANONLARI

### Renk — sinyal dürüstlüğü

> **PAZARLIKSIZ KURAL: `brandGold` (#FFD700) YALNIZ KAZANILAN şeyler içindir. Satın alınan GOLD `brandAmber`dır.** (`STRATEGIC_BRIEF.md:324-325` → 04 §6.2)

Bu bir estetik tercih değil, **sinyal dürüstlüğüdür**: *"statü parayla sahtelenemez"*. Kod karşılıkları:
- `IdentityShowcaseCard.swift:5-8` — kazanılan dil brandGold, **satın alınan hat rozetleri nötr**.
- `IdentityTitleNameplate.swift:5-10` — brandGold **yalnız 5/5 set-complete**; aksi hâlde doktrin aksanı.
- `PackRevealHost.swift` — satın alınan paketin Gold'u **AMBER count-up** ile iner, brandGold değil.
- `PulseMark.swift:5-12` — claim-hazır (kazanılmış) = brandGold + **statik** glow; bilgi/katılım = brandRed nokta, parıltı yok. Üstelik **satış yüzeyine KONMAZ** ve sayı 9'da doyar.
- `SideMenuView` alt barındaki **Store** düğmesi bilerek **nötr çelik** — kimlik aksanı yoktur (→ 04 §2.2).
- Nöbetleri: `altin_yasasi_guard` + `para_ayrimi_guard`.

**Renk sistemi tek kaynak olmalıdır ama değildir** — deponun kendi guard'ı teşhisi yazmış: *"Tasarım dili KURULDU ve BENİMSENMEDİ"* (`tools/numbers/rdl_benimseme_guard.py:8-16`). Ölçüm: `Color.swift:11,53` "hardcoded `Color(hex:)` YASAK" derken depoda **223 kaçak `Color(hex:)` / 67 dosya** + ~80 ham hex tablosu var (→ 05 §4).

### Sayı — TrueScale ve 6. Kural

**6. Kural: SAYMA YOK.** Performans SIRASINDA sayı, zihni limitin altında tutan bir çıpadır; geri bildirim performanstan SONRA gelir. Görsel ölçeklendirme: "10 bin dolar" değil **"10K"**; 13×13'ü 1 saymak; **aşağı yuvarlama** (`user_sinav_cekme_doktrini` → 07 §6.4-3).

Kod hâli `TrueScale.swift` (→ 04 §3.8, §3.9):
- **R1 (floor kısaltma)** — efor sayıları, hero gösterimleri, hacim.
- **R2 (tam)** — karar sayıları.
- **`exactMoney` — LEDGER LINE: para ASLA kısaltılmaz.** Bakiye kısaltılırsa oyuncu ne kadarı olduğunu bilemez; bu bir dürüstlük kuralıdır, bir biçim tercihi değil.
- `ActivityPnl` bileşeni bu kuralın uygulanmış hâlidir: `TrueScale.exactMoney` (→ 04 §2.5).

**FACT sayılar kısaltılmaz** ilkesinin sunucu tarafındaki kardeşi: `fact_balance` ve `register_law` nöbetleri istemci↔sunucu sayı paritesini kilitler (→ 04 §6.4).

**Düşen ± dersi** (`SymbolFormatting.swift:39-45`, 2026-08-12): yüzde biçimleyici `abs(pct)` alıyordu — yani **%−4,20'lik bir ZARAR ekranda "4,20%" olarak, kazançtan ayırt edilemez** basılıyordu; üstteki değer satırı işareti taşıyor, hemen altındaki yüzde taşımıyordu: **tek kartta iki farklı gerçek**. Dosyanın kendi hükmü: ***"Kayıp bu oyunun tezidir; onu mutlak değere sarmak tezin inkârıdır."*** (→ 04 §3.9)

**Para işareti politikası** (`P1XSymbol.swift:7-9`): ***"DOLAR İŞARETİ GÖRDÜĞÜN YERDE GERÇEK PARA VARDIR, BAŞKA HİÇBİR YERDE YOKTUR."*** `$` yalnız App Store satın alma yüzeylerinde kalır; oyun içi P1X kendi glifini taşır ("ortasından dikey çizgi geçen X"); **kripto piyasa fiyatları ayrı kategoridir** (gerçek piyasa verisidir, dolarla kote edilir). İki katmanlı: metin sembolü `"X" + U+20D2` ve çizilmiş glif `P1XGlyph`. Nöbeti `para_isareti_guard` (→ 04 §3.9).

**ZERO LAW ölçümü kayıtlıdır:** `AchievementsView` bir zamanlar yeni oyuncuya "0 / 42 unlocked" diyordu; bugün sayaç dinamiktir (`vm.totalCount`) ve sıfırken **`NOT YET / <toplam>`** basar. Bu külliyatın kendi denetimi "24 rozet" ve "42 rozet" iddialarının **ikisinin de kanıtsız** olduğunu gösterdi; bugünkü dizi **22 tanım** taşıyor (→ 04 §2.3).

**Zaman/kıtlık dürüstlüğü** (`TimeWindowLabel.swift:5-16`): süre **yalnız server verisinden** türer · **kalıcı içeriğe sayaç KONMAZ** (≤48 saat canlı tik, uzak pencere statik metin) · `repeatForever` YOK · tik kadansı kalan süreden türer (>1 sa dakikalık, 5 dk-1 sa 10 sn, son 5 dk saniyelik) · süre dolunca `onExpire` bir kez. Dosyanın kendi cümlesi: ***"Bu view sahte aciliyet üretemez çünkü kendi verisi yoktur."*** Görsel imzası bile kurala tabidir: kum saati + monospaced-black + **`brandAmber` — `brandGold` DEĞİL** (→ 04 §2.5.3).

### Duyu — üç duyu kuralı

> **Dokunulan her şey üç duyuyla cevap verir: göz (görsel) + kulak (SFX) + dokunuş (haptik) — ve üçü AYNI koşuldan doğar.**
> Nöbeti: `tools/feel/three_senses.py` (+ gerekçeli `three_senses_allow.txt`); kardeşleri `dokunus_hissi_guard` (+ cırcır tabanı: **hissiz tetik sayısı artamaz**), `doktrin_sesi_guard`, `imza_kademesi_guard` (→ 04 §6.4).

Katmanları (→ 04 §3.8):
- **SFXManager** — 41 `ActionSound` + **15 kimlik leitmotif'i** (BUSHIDŌ/TEMPEST/TETSU her item'ın kendi sting'i) + tier kuşanma kaskadı (standard `.medium` → paragon `.heavy` → ancient +0,15 sn successPop → primal +0,12 successPop +0,26 heavy). Atak kanalı 5'li havuz + throttle.
- **AmbienceManager** — 7 ambiyans loop'u, ekran→amb_* eşlemesi, 1,2 sn çapraz geçiş, kutlamada `duck()`; **kullanıcı müzik dinliyorsa hiç başlamaz** (AudioSession `.ambient + .mixWithOthers`).
- **HapticManager** — prepare edilmiş jeneratörler + imza desenleri, ayardan kapatılabilir.
- **EffectsSettings** — 5 preset (`lowPower/balanced/medium/max/ultra`) + 7 anahtar + yoğunluk; **tüm efekt bileşenleri bu kapıdan okur**.
- **Miks hiyerarşisi:** fısıltı 0.28 → atak 0.35 → orta 0.55 → yüksek 0.72 → zirve 0.88.

⚠ **Bugün bu kanonun en büyük ihlali kendi kodundadır:** global `hapticFeedback()` `SFXManager.hapticEnabled` guard'ını atlıyor ve **220 çağrı yerinde** ayarı yok sayıyor; korumalı yol (`HapticManager.fire`) yalnız 55 yerde (→ 05 §K-1). Doktrin bunu bağımsız olarak doğruluyor (`TRUE_POWER_CHAIN_NESTING.md:982`).

## 2.8 PARA ETİĞİ — yasaklar listesi

| Yasak | Gerekçe / kaynak |
|---|---|
| **P1X asla satılmaz** | Üç katmanda birden zorlanır (şema + çalışma zamanı + arayüz). Kuyruk daima *"earned in play."* → 07 §7.3-D3 |
| **Loot box yok, gacha yok** | *"satın alma ile ödül arasına giren HER rastgelelik katmanı loot-box'tır"* — `bushido-content-pack.md` elenenler listesi → 04 §5.4 |
| **Forge %100 garantili yol sunar** | Olasılık peşin gösterilir; ≥100 birim kaynak = GUARANTEED. Kumar değil, maliyet → 04 §4.2 |
| **Anchor fiyat SÖKÜLDÜ** | `project_offers_rail_depth`: anchor değerleri temsiliydi, à-la-carte gerçeği yoktu → söküldü. `CaravanSection`: *"anchor yalnız sunucudan"* → 04 §2.5.5, 07 §6.5-17 |
| **Sahte kıtlık yasak** | Geri sayım sayacı, "son şans" dili, sessiz re-release **ihlaldir**; kıtlık ancak kurallar şeffafsa statüdür → 04 §5.4 |
| **"Evergreen'e asla sayaç"** | `TimeWindowLabel` kanonu: kalıcı içeriğe geri sayım konmaz → 04 §2.5.3 |
| **Whale-avı teklif motoru KALICI YASAK** | Harcama geçmişine göre teklif üretmek elenenler listesindedir; `spendVelocityFlag` suppress **her şeyi ezer** → 04 §5.4, 07 §6.5-17 |
| **Skor satın alınamaz** | *"Leaderboard scores are raw taps: earned in play, never bought."* — VIP ekranında yazılı, `skor_kaynagi_guard` nöbetli → 04 §2.4 |
| **Pay-to-win yapısal olarak imkânsız** | VIP şemasında power alanı YOK; leaderboard sorgusunda skor alanı YOK; karakterler Item tablosunda değil → 07 §6.5-12/15 |
| **Placebo-buff copy yasak** | "P2W kokusu" — elenenler listesi → 04 §5.4 |
| **Battle-pass koşu bandı reddedildi** | *"oyunu işe çevirir"* → 04 §5.4 |
| **Rıza kanıtlıdır** | Varsayılan yazmak geçersiz rızadır (prod: 43'ün 41'i); ret de kanıttır, silinmez → 07 §4.4 |
| **"Bir kez fazla düzelttim" dersi** | `screenShake` kaldırılmıştı, kullanıcı geri istedi — kalibrasyonun da sınırı vardır → 07 §6.5-40 |

## 2.9 THE READER'A AÇIK KALAN HÜKÜMLER (kimse kapatamaz)

1. 🔴 **Külliyatın en ağır çelişkisi hâlâ açık:** kanonik hüküm **`LFA( ItemTerminal( CryptoMarket ) )`** iç içe kapsamayı emrediyor — *"oyuncu CryptoMarket'e LFA'nın ve Terminal'in İÇİNDEN varmalı"* — ama **her iki istemci de paralel sekme mimarisinde**: iOS 3 tab, RN 4 modüllü Terminal. `kulliyat-sindirim-2026-08-14.md`'nin kapanmayan tek çelişkisi budur (→ 01 §7.6, 04 §6.5-13). Ana plan bunu KATMAN 1.A-2'de "açık yapısal borç" olarak taşır.
2. **TALEP-08 (4 parmak tıklama algısı) ↔ LFA tap-zone yasağı çarpışıyor** — kalem doğamıyor, **Reader kararı bekliyor** (→ 04 §6.5-17, 01 §6.3).
3. **TALEP-09 (Rank 1 = 1280 gün streak merdiveni)** kod tarafında **hiç ölçülmedi** ve bu dürüstçe yazılı (→ 01 §6.3).
4. **Doktrinin hangi cümleleri oyuncuya görünecek?** `TRUE_MIND_EDUCATION.md:620-646` — 6 açık soru; protokol gereği **çıkarımla doldurulamaz**, Reader'ın ağzından cevap bekler (→ 04 §6.5-8).
5. **MOVEMENT listesi genişleyecek mi · lig adları onaylanacak mı · nirvana mührünün yeri** — `TME_REVISION_DELTA.md` S1-S9 (→ 04 §6.1-d).
6. **DŌJŌ flag'i:** *"tam ve test edilmiş bir oyun BİR SATIR uğruna karanlıkta"* — `READER_RUNBOOK.md` §4n, 2026-08-27 açık kalemi (→ 07 §6.7).
7. **Mount edilmemiş 14 RBAC ucu bağlanacak mı, mühürlenecek mi, silinecek mi?** 07 raporunun **tek açık borcu** budur (→ 07 §8.6).
8. **`portfolio.worker.ts` (50 satır yetim worker)** — dönüştür / mühürle / sil kararı Reader'da (→ 07 §3.3).
9. **Android paritesi bir mühendislik kuyruğu maddesi mi, pazarlama önceliği mi?** 10 numaralı plan bu kararı **vermiyor**, çelişkiyi masaya koyuyor: kurucu TR, creator ağı TR, hikâye TR — ve TR pazarının **%85'i Android** (→ 10 §2.4.2).

---

# 3. ÜÇ PLATFORMUN GERÇEK DURUMU

## 3.1 iOS — canlı geliştirme hattı

**Künye:** `com.pcs.cryptohighway` · sürüm **1.2 (build 264)** — Debug ve Release konfigürasyonlarının İKİSİNDE de 264 (runbook'un "numara bizim disiplinimiz" kuralı tutuyor) · min iOS 17.6 · yalnız iPhone · Team `CB27R6K37R` · **%100 SwiftUI + UIKit köprüleri** · Firebase Auth/Core/Storage/Messaging (**Analytics bilinçli linkli DEĞİL** — gizlilik duruşu) · SPM: firebase 12.18, Kingfisher 8.11, **LightweightCharts 4.0**, Lottie, SVGKit · `aps-environment: production` · `cryptohighway://` şeması · ProMotion 120 Hz açık (→ 04 §1.2).

**Ölçek:** **1.662 dosya / 598 Swift (~124.954 satır)** — View 96, Components **199**, NewComponents 68, Service 91, ViewModel 59, Model 44, Utils 21, Routing+Coordinators 4, Extensions&Enums 13. Ayrıca 43 `.caf` ses, 25 font, ~290 imageset + **27 colorset**, EN+TR `Localizable.strings` (3.348 / 3.270 satır, **2.656 anahtar**, parite 0 fark) (→ 04 §1.6, §5).

**Mağaza durumu:** **App Store'da HENÜZ CANLI DEĞİL.** iTunes Lookup API, hem `country=us` hem `country=tr`: `resultCount: 0`; site "Now in App Store review" diyor (→ 10 §1.4/1). Bu, tüm kurulum reklamlarını bloklar.

### iOS'un en kritik 5 bulgusu

| # | Bulgu | Kanıt | Neden kritik |
|---|---|---|---|
| **1** | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **Hesap silme sunucu satırına DOKUNMUYOR** — "Delete Account" yalnız Firebase auth kaydını siler; `User` satırı, cüzdan, pozisyonlar, satın alma geçmişi sunucuda **yetim kalır** | `Settings.swift:222` → `AccountInfo.swift:407` → `UserViewModel.swift:474` → `FirebaseAuth.swift:124` (→ 06 §D25, 09 §D.10) | **KVKK m.7 / GDPR m.17 + Apple 5.1.1(v).** Kod maddeyi **açıkça referans ediyor** (`AccountInfo.swift:35`), hatta `hesap_silme_kapanis_guard.py` adında bir nöbet var → **risk biliniyor, izleniyor, kapatılmamış** |
| **2** | 🟠 **Abonelik iptal yolu YOK** — `showManageSubscriptions` (StoreKit 2) hiç geçmiyor; `AccountInfo.swift:504` kullanıcıya *"aktif abonelikler hesap silmeyle iptal olmaz"* **diyor ama yol vermiyor** | → 06 §B21/§D27, 03 §7.4 | Apple inceleme yüzeyi + UX çıkmazı. **Nadir ters-yön asimetri: Android burada iOS'tan ileride** (Play'e deep-link atıyor) |
| **3** | **Haptik ayarı 220 çağrı yerinde yok sayılıyor** — global `hapticFeedback()` `hapticEnabled` guard'ı taşımıyor; tab bar dahil | `Utils/ScaleButtonStyle.swift:34-36` vs `SFXManager.swift:427-428` (55 korumalı çağrı) (→ 05 §K-1) | Kullanıcıya vaat edilen ayar **çalışmıyor**; erişilebilirlik/duyusal hassasiyet boyutu var. Doktrin de doğruluyor ve *"davranış değişikliği, tek satır değil"* diyor |
| **4** | **Üç paralel PnL renk sistemi + 223 kaçak hex** — Asset `.colorPrimary1` #32D77E ↔ RDL `.brandGreen` #10B981 ↔ **iOS sistem `Color.green`**; aynı Pro ekranında komşu bileşenler farklı yeşil çiziyor. Ayrıca **4 yeşil / 5 kırmızı / 13 gri / 12 "siyaha yakın" zemin** | `CryptoTickerRow.swift:38` · `CoinValue.swift:19,27` · `TerminalActionPanel.swift:32,41` (→ 05 §R-1/R-3/R-5) | Deponun **kendi kanonuyla** çelişiyor (`Color.swift:11` "hardcoded hex YASAK"); guard teşhisi yazmış: *"dil KURULDU ve BENİMSENMEDİ"* |
| **5** | **0 XCTest — test hedefi yok** | `project.pbxproj`'da `.xctest` hedefi yok, depoda `*Tests*` dosyası yok (→ 05 §E-1) | 125K satır; **IAPManager (para akışı) ve SessionManager (auth faz makinesi) dahil hiçbir yol** davranışsal regresyondan korunmuyor. ~130 Python nöbeti statik sözleşmeyi tutar, davranışı tutmaz. `IAPManager.swift:12-29` bunu açıkça yazıyor |

**Ek riskler:** 32 `ObservableObject` `@MainActor` işaretsiz (**risk sınıfı, teyitli çökme YOK** — canlı turda gözlenmedi, çağrı yerleri denetlenmedi → 05 §O-11) · 17 force-unwrap / 8 dosya, en gerçek çökme adayı `CandleStickGraph.swift:306` `geo[proxy.plotFrame!]` (→ 05 §D-15) · chat aboneliği reconnect'te sessizce kayboluyor (→ 05 §O-4) · dark/light variant yok ama tema tercihi UI'da var → **yarı-aydınlık melez risk** (→ 05 §E-2) · push edilen ekranlarda görünür **geri butonu yok** (yalnız kenar kaydırma) (→ 05 §B-5).

**Canlı tur kanıtı:** build **BAŞARILI**, iPhone Air (iOS 26.3) + iPhone 17e, **38 kare / 27 yüzey** gözle doğrulandı, konsolda **çökme/exception YOK**; prod'a yazan hiçbir adım atılmadı (→ 05 §9).

## 3.2 Backend — hakem katmanı

**Künye:** Node 18+/TS 5, Express 5, Prisma 6 + PostgreSQL 16, Redis 7 (cache + pub/sub + BullMQ 5), Firebase Admin, Zod, Winston, `ws`, node-cron. **İki bağımsız süreç:** API (`server.ts`, 350 MB tavan) + Worker (`run-worker.ts`, 250 MB, **ASLA >1 instance** — openPositions Map bellekte). Gerekçe dosyada: 26 Nisan'da 911 MB heap → swap → sunucu yarı-ölü (→ 07 §5.1).

**Ölçek (ölçülmüş, komutlarıyla):** **546 TS dosyası** · endpoint **333 dar grep / 336 kapsayıcı** → **14'ü hiç mount edilmemiş** → **322 mount edilmiş uç** → 33'ü `LFA_ONLY_LAUNCH` kapısında → **bugün fiilen çağrılabilir ≈289 uç** · **138 model + 61 enum** (3.689 satır şema) · **61 feature modülü** · 17 worker · **18 cron (tamamı UTC)** · 104 script · 328 test dosyası (244'ü `*.test.ts`) · 149 migration + 40 arşiv (→ 07 §2, §8.1).

**Apple-güvenli dil zorunluluğu:** istemciye giden hiçbir yüzeyde `leverage/stopLoss/order/position/wallet/PnL/USD` geçmez. Kanonik eşleme: Signal→`/intel` · Position→`/active-intel` · Order→`/processing-queue` · Wallet→`/memory-cores` · PnL→`/pcs` (→ 07 §1).

### Backend'in en kritik 5 bulgusu

| # | Bulgu | Kanıt | Neden kritik |
|---|---|---|---|
| **1** | 🔴 **Abonelik iadesinde ödüller GERİ ALINMIYOR** — abonelik satın alması `Purchase` satırı yazmıyor (yalnız `UserSubscription`); iade webhook'u eşleşecek consumable bulamıyor; `SubscriptionGrantLog`'u tersine çeviren **tek satır yok** | `subscription.service.ts:191-234` + `refund.service.ts:426` (→ 08 §K-3) | **Ultimate ($44.99) alan oyuncu ~225.000 Gold + master + parşömen alır, Apple'dan iade eder, hepsini korur.** Kataloğun en pahalı ürününde **sınırsız tekrarlanabilir**. Raporun en ağır ekonomi bulgusu |
| **2** | 🔴 **Yetki modeli fiilen ÖLÜ** — `ADMIN` rolü kod tabanında **hiç yaratılmıyor** (ne seed, ne migration, ne `role.create`); yalnız tüketiliyor: `'ADMIN'` literali **137 satırda**, bunların **87'si yetki kapısı** ve o kapılarda ADMIN tek seçenek. Üç kaçış yolu da kapalı | `role.seed.json` (2 rol) · `userrole.seed.json` (12/12 `role-user`) · `permission.seed.json` (3 izin) · `role.route.ts`+`permission.route.ts` **mount edilmemiş** (→ 08 §K-14, 07 §8.5, 09 §C.3) | Tüm admin YAZMA yolları (ürün yaratma, konfigürasyon, feature flag, rol yönetimi) **kalıcı erişilemez**. İkinci yüz: `permission.service.ts:31` **koşulsuz SUPER_ADMIN baypası** → "ya tanrı modu ya hiç". **Sistem güvenli ama YÖNETİLEMEZ** |
| **3** | 🔴 **Denetim defteri yazmayan 5 CANLI para mutasyonu** — `activeMission.service.ts:101,233,397,877` + `mission.service.ts:173`; hiçbirinde `meta` yok → ne `EconomyMutation` ne `MemoryCoreTransaction` satırı yazılıyor. `/active-intel` ve `/intel` **koşulsuz mount** | → 08 §K-16 | Ürünün **en çok para taşıyan hattı.** Nüans: çift-ödeme kapanları burada **DOĞRU kurulmuş** (`updateMany` + `count===0` deseni) — eksik olan **tespit edici kontrol**. Bir çift-mint olursa **defterde izi kalmaz**: mutabakat, geri alma, olay incelemesi yapılamaz |
| **4** | 🔴 **Ödeme sağlayıcı `NODE_ENV !== 'production'` iken fail-open mock** — `MockStoreAdapter` "fail"/"invalid" içermeyen **HER** receipt'e `isValid: true` döner | `store-provider/index.ts:8` + `mock.adapter.ts:42` (→ 08 §K-8) | **Canlı testte doğrulandı:** boot log'u `*** MOCK STORE ADAPTER AKTİF *** Hiçbir satın alma gerçek değil` bastı. Staging gerçek DB'ye bakıyorsa ya da prod'da NODE_ENV yanlış set edilirse **herkes bedava sınırsız Gold/pack/abonelik alır** |
| **5** | 🔴 **Chat IDOR üçlüsü** — `chat:subscribe` istemcinin yazdığı **HERHANGİ** kanal string'ini kontrolsüz kabul ediyor; `dmKey()` deterministik (`dm:<uidA>|<uidB>`) ve `senderId` dünya sohbetinde açık → iki UID öğrenen saldırgan o iki kişinin **tüm canlı DM'lerini** dinler. HTTP tarafında party geçmişi üyelik denetlemiyor | `wssOnline.ts:565-576` + `chat.socket.ts:101-146,176` + `chat.controller.ts:92-94` (→ 08 §K-11) | **Canlı testte doğrulandı (test #21):** üye olmayan kullanıcı `party:ghostroom` geçmişini 200 ile aldı. App Store 1.2 (UGC) + KVKK; ürünün en yeni yüzeyi (build 264) |

**Ek ağır kalemler:** aggregate ↔ pool bakiye desync (`reserveFromPool`/`releaseToPool` aggregate'e dokunmuyor → oyuncuya **yanlış bakiye** → 08 §K-2) · hesap silme 22 FK'sız tabloyu temizlemiyor (**misafir yolunda düzeltilmiş, gerçek kullanıcı yolunda değil** → 08 §K-12) · `photon` çift P1X mint + istemci-güvenli skor (gate arkasında, **latent** → 08 §K-15) · refund yolunda atomik olmayan read-modify-write (→ 08 §K-5/K-6) · Google iade webhook'u **tüm hataları yutup 200 dönüyor** → Pub/Sub ACK sayar, iade kalıcı kaybolur (→ 08 §K-7) · ham receipt/purchaseToken düz metin loglanıyor ve DB'de saklanıyor (→ 08 §K-9) · migration geçmişi temiz DB'de **deploy edilemiyor** (P3018, → 08 §M-1).

**Doğru kurulmuş olanlar (kayda geçer):** Purchase idempotency (`@@unique(provider,transactionId)` + integrity + userMismatch + `PurchaseIncident`) · `SubscriptionGrantLog @@unique(subscriptionId,reason,monthIndex)` + advisory lock · daily-return/quest/season claim DB-unique · leverage çift-ödeme kapanları · marketplace `FOR UPDATE` satır kilidi · P1X tamsayı kapısı · matching engine self-trade + bot-bot wash yasağı · AdMob SSV imza doğrulaması (→ 08 §5).

## 3.3 Android (React Native) — terk edilmiş hat

**Künye:** RN 0.81 CLI (Expo yok), TS, Zustand + React Query v5, Reanimated v4, Firebase Auth/Messaging, `react-native-iap`, `react-native-google-mobile-ads`, WebView grafikler, Unity gömme katmanı. `applicationId com.pcs.cryptohighway`, **versionCode 49 / versionName 1.0.0**; `gradle.properties`'te **`useUnity=false`** → MergeFall/MineRift native oyunları **pasif** (→ 01 §3.7).

**Ölçek:** **1.077 dosya / 719 TS-TSX (~86.861 satır)**; en büyük tek alt ağaç `src/screens/Admin/` = **46 dosya / 14.689 satır** (→ 01 §2.9, 02 §10).

**Terk tarihi kullanıcının kendi hükmüyle mühürlü:** *"Aktif repo CryptoHighwayIOS (SwiftUI); **RN reposu Nisan'dan beri ölü**"* (`continue-adaptive-nebula.md`). Kod da doğruluyor: **19 boş dizinin 18'i 22-31 Mart 2026**, biri 11 Nisan'da açılmış — **son yapısal niyet Mart sonunda kurulmuş, Nisan başında iş durmuş** (→ 01 §3.8, §6.2).

### Android'in en kritik 5 bulgusu

| # | Bulgu | Kanıt | Neden kritik |
|---|---|---|---|
| **1** | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **Kayıt akışı SONDA garantili patlıyor — çünkü yaş kapısı YOK.** Sunucu 17 yaşı zorunlu tutuyor (`assertAdult()`, `MIN_SIGNUP_AGE = 17`); iOS gönderiyor; **RN deposunda `birthDate` için 0 eşleşme** → kayıt gövdesi zorunlu alanı taşımıyor → **400 `VALIDATION_ERROR`** | `user.mapper.ts:44` + `user.controller.ts:117` ↔ `grep -rn "birthDate" src` → 0 (→ 03 §7.3, 06 §C39, 09 §D.11) | **Bu külliyatın en yüksek etkili tek bulgusu.** İki bağımsız yöntem aynı kırığın iki ucunu buldu: canlı emülatör testi semptomu (→ 02 §K7), kod diff mekanizmayı verdi. Arkasındaki 23 kırık uç zaten hiç denenmiyor |
| **2** | 🔴 **Ticaret sözlüğünün tamamı bayat: 31 kırık çağrı / 10 kırık path ailesi.** Sunucu yeniden adlandırdı (`/signals→/intel`, `/positions→/active-intel`, `/orders→/processing-queue`, `/wallets→/memory-cores`, `/marketplace/orders→/deployments`); RN eski adlarda | 09 §B.1-B.4 tabloları; 30/31'inin sunucuda **karşılığı VAR** — tek gerçek boşluk `POST /signals/apply-orders` | RN'in **sinyal + kaldıraç + pozisyon + limit emir + cüzdan modu** çekirdeği bugünkü sunucuya karşı **çalışmaz (404)**. Üstelik `/orders` sunucuda **başka bir özelliğe** mount'lu (Doctrine Orders) → sessiz karışma riski |
| **3** | 🔴 **Bildirim kanalı tümden sessiz.** `usePushNotification.ts` yazılmış ama **çağıranı 0** → cihaz kaydı hiç yapılmıyor; ayrıca `NavigationContainer`'a `linking` prop'u yok, manifest'te intent-filter yok | `grep -rn "usePushNotification" src index.js App.tsx` → yalnız kendi dosyası; `grep -rn "linking" src/navigations/*.tsx` → 0 (→ 03 §D.17+§B42, 09 §D.9) | Sunucu bildirim şablonları `deepLink` alanı **taşıyor** → **`deepLink` taşıyan HER kampanya Android'de ölü**: bildirim hiç ulaşmıyor, ulaşsa da hiçbir yere götürmüyor |
| **4** | 🔴 **Test altyapısı sıfır VE kırık.** Tek test dosyası RN şablonu; `yarn test` → *"SyntaxError: Cannot use import statement outside a module"* → **1 suite failed, 0 test koştu** | → 02 §E4 | 719 kaynak dosya / **0 çalışan test**; K1-K6 sınıfı regresyonları yakalayacak hiçbir ağ yok. ESLint sinyali üretiliyor ama **CI kapısı yok** (320 problem / 71 error / 249 warning) |
| **5** | **Tema sistemi yarıya bölünmüş: 429 tema dışı hex / 117 dosya.** 261 dosya `COLORS`'ı doğrudan import ederken yalnız 204 dosya `useTheme()` kullanıyor; PnL yeşili uygulamada **5 farklı ton**; 64 ayrık `borderRadius` değeri | → 02 §4, §B2 | Palet değişse kopyalar değişmez → ekranlar arası ton kayması garantili. `lightTheme` tanımlı ama `toggleTheme`'i çağıran **tek bir UI yok** → yarım bırakılmış riskli altyapı |

**Ek ağır kalemler:** prod'da `console.error` → `/logs/error` **sonsuz istek döngüsü** riski (rekürsyon koruması yok → 02 §K1) · auth dinleyicisi **ilk olaydan sonra kendini kapatıyor** (`unsubscribe()` callback'in İÇİNDE → 02 §K2) · backend erişilemezse **geçerli oturumlu kullanıcı Auth ekranına düşürülüyor** (→ 02 §K3) · grafik WebView'ları JS'ini **halka açık CDN'den SRI'siz** çekiyor + hata/timeout/fallback dalı yok → offline'da **sonsuz spinner** (→ 02 §K8) · abonelik ekranında **sonsuz restore döngüsü** (→ 02 §K5) · envanter ekranında **JSX içinde koşullu hook** → veri gelince çökme riski (→ 02 §K6) · `refetchIntervalInBackground:false` **fiilen çalışmıyor** (`focusManager` tek yönlü kurulmuş) → tüm polling'ler arka planda da atıyor (→ 02 §O15) · varsayılan avatar üçüncü taraf `i.pravatar.cc`'den geliyor (→ 02 §B8) · `google-services.json` git'te izleniyor (→ 02 §Ö6) · **9 ölü ekran / ~1.893 satır** + 19 boş dizin (→ 02 §Ö1, 01 §3.8).

**Android'in gerçek üstünlükleri (üçü de değerli):** tüm ekosistemin **tek Admin istemcisi** (11 modül / 46 dosya / 14.689 satır) · **tek Unity köprüsü** · **tek gerçek reklam SDK'sı** (iOS'ta derleme-zamanı stub) (→ 03 §C1/C2/C22).

**Play mağaza durumu — bugün canlı ve UYUMSUZ:** "10+ indirme", son güncelleme 1 Nisan 2026; açıklamada **"Experience leveraged trading"** (kaldıraç vaadi = doktrinin tam tersi ve Bölüm 11.6 ihlali) · kısa açıklama **"Learn crypto trading with a real-time, risk-free simulator"** (öğret/beceri vaadi = 11.2 ihlali) · **Content rating "Everyone"** iken ürün **17+** (IARC anket hatası — konsolda yeniden doldurulmadan düzelmez) (→ 10 §1.4/2).

---

# 4. ÜÇ PLATFORM ARASI FARK — ÖZET

## 4.1 Ortak tanımlar (üç raporda ortaklaştırıldı — daha önce üç farklı sayı vardı)

| Terim | Tanım | Değer |
|---|---|---|
| **Kırık çağrı** | RN kaynağında yazılı, bugünkü sunucuda 404 dönen tekil *(metod, path)* imzası | **31** |
| **Kırık path ailesi** | Bu çağrıların toplandığı, sunucuda o adla hiç karşılığı olmayan path kökü | **10** |
| **Şema-alanı uyuşmazlığı** | Path değil, gövde alanı (Solana alanları) | aile sayılmaz, ayrı tutulur |
| **Benzersiz uç (kanonik)** | Normalize edilmiş, tekilleştirilmiş path | iOS **123** · RN **56** |
| **Çağrı yeri** | Aynı uç birden çok dosyada | iOS 134 · RN **176** (64'ü admin) |

**Aile dökümü (10 aile / 31 çağrı):** `/signals/*` 13 · `/positions/*` 6 · `/orders` 4 · `/marketplace/orders` 2 · `/wallets/strategy-mode` 1 · `/users/:id/wallet` 1 · `/lfa/stats` 1 · `POST /caravan/ad-reward` 1 · `/click` 1 · `/roles` 1 (route var, mount yok) (→ 03 §E.3, 09 §B).

**Kategori sayıları:** Android'de **eksik 43** kalem (→ 03 §B) · iOS'ta **fazla 39** kalem (→ 06 §C) · iOS'ta eksik 21 (→ 06 §B) · Android'de fazla 22 (→ 03 §C) · davranış farkı 25/27 (→ 03 §D, 06 §D) · backend'de **istemcisiz ~75 uç** = ~61 mount'lu tüketicisiz (C.1) + ~20 bilinçli istemcisiz (C.2) + **14 hiç mount edilmemiş** (C.3) (→ 09 §C).

## 4.2 En ağır 10 fark

| # | Fark | iOS | Android RN | Backend / hakem | Ağırlık |
|---|---|---|---|---|---|
| **1** | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **Yaş kapısı (17+)** | `AgeGateField.swift`; gövdeye `birthDate` koyuyor (`AuthViewModel.swift:450,480,496,508`) | **YOK** — depoda 0 eşleşme | **Zorunlu:** `assertAdult()`, yoksa 400, 17 altı 403; misafirde de aynı kapı + `guestBirthLimiter` | **Android kaydı ölü + regülasyon.** IARC "Everyone" ↔ 17+ uyumsuzluğunun kod dayanağı (→ 03 §7.3 · 06 §C39 · 09 §D.11 · 10 §1.4) |
| **2** | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **Hesap silme** | Yalnız Firebase auth kaydını siler → sunucuda **yetim veri** | `DELETE /users/${id}` çağırır → satır **silinir** | **Kullanıcı-kendi-hesabını-silme akışı AYRICA YOK**; tek yol izin kapılı `DELETE /users/:id` | **Aynı düğme, iki farklı veri sonucu.** KVKK m.17 / GDPR m.17 / Apple 5.1.1(v) (→ 06 §D25 · 09 §D.10 · 03 §D.23) |
| **3** | 🔴 **Uç sözlüğü nesli** | Yeni adlar (`/intel`, `/active-intel`, `/processing-queue`, `/memory-cores`) — 123/123 çalışıyor | **Eski adlar** → 31 kırık çağrı | Sunucu iOS ile birlikte evrildi (`/pnl` bile *"iOS compatibility alias"*) | RN'in ticaret çekirdeği **fiilen ölü** (→ 09 §B, §D girişi) |
| **4** | 🔴 **Deeplink + push zinciri** | `cryptohighway://` 7 rota + `PushDeepLinkRouter` + AASA servisi; uçtan uca çalışır | `linking` prop'u YOK, intent-filter YOK, cihaz kaydı **hiç çağrılmıyor** | Bildirim şablonları `deepLink` alanı **taşıyor** (`template.schema.ts:11,23,34,46`) | Android bildirim kanalı **tümden sessiz** (→ 06 §C37 · 09 §D.9 · 03 §B42/§D.17) |
| **5** | 🔴 **i18n uçurumu + `Accept-Language`** | **2.656 anahtar**, en↔tr birebir; her isteğe `Accept-Language` koyuyor (`APIClient.swift:168`) | **685 yaprak anahtar** (≈**1.971 açık**); `Accept-Language` **hiç göndermiyor** (grep → 0) | `resolveLocale` başlık yoksa **`'en'`e düşer** | Türk Android kullanıcısı item adlarını, mağaza metnini ve disclaimer'ı **daima İngilizce** görür: kabuk Türkçe, içerik İngilizce (→ 06 §5.4/§D24 · 03 §B44/§D.18) |
| **6** | 🔴 **UTC gün sınırı ↔ yerel takvim** | Yerel hatırlatıcılar `Calendar.current` kullanıyor (`DailyReturnReminderScheduler.swift:32`) | Günlük sistem tüketen yüzey **0** → bugün etkisiz, **göçte doğrudan hataya döner** | Gün anahtarı **YALNIZ UTC**; istemciden tarih/tz ALMAZ (*"tz-shopping imkânsız"*), DB unique `[userId, dayKeyUtc]` | TR (UTC+3) kullanıcısında sunucu günü **03:00'te** döner → *"dün claim ettim ama seri kırıldı"* penceresi; **streak/daily/quest/season'ın TAMAMINI** etkiler (→ 09 §D.7 · 06 §D22 · 03 §D.20) |
| **7** | 🟠 **IAP SKU eşleşmesi** | SKU'lar **derleme-zamanı gömülü** → sunucu kataloğu değişince iOS sessizce eskir | **Gömülü SKU YOK**, sunucudan `googleProductId` okur → **doğru mimari** | 🔴 `StoreProduct` ↔ `PackDefinition` **aynı ürün için farklı `googleProductId`**: `pack.starter` ↔ `pack.starter.google`; aynı kusur `s1`'de. Şema tablolar-arası tutarlılığı **zorlamıyor** | Bugün **tek canlı paketi** (`starter_499`) etkiliyor. ⚠ Bu bulgunun **ilk hâli büyük ölçüde geri çekildi** — bkz. §6 (→ 03 §7.1 · 09 §D.6) |
| **8** | 🟠 **Hata kodu sözlüğü / dayanıklılık** | `code`'u `backendCode` olarak taşır **ve** `details.errors[].message` alternatifini ayrıştırır; 5xx'te retry eder | Yalnız `code` okunur, **tek özel dal `'UNKNOWN_ERROR'`**; `details.errors[]` hiç ayrıştırılmaz; 5xx'te retry **YOK**; 429 dalı yok | `{status:'error', message, code}` + 401/403→`INVALID_CREDENTIAL`, 404→`ENTITY_NOT_FOUND`; **10 adlandırılmış limiter** | **Aynı 403 iki platformda farklı UX:** iOS "aboneliğin yetmiyor" der, RN "bir hata oluştu". Yaş kapısı kırığını **teşhis edilemez** yapan da budur (→ 09 §D.4 · 06 §D23 · 03 §D.19) |
| **9** | 🟠 **Abonelik iptal/yönetim yolu — TERS YÖN** | `showManageSubscriptions` **hiç yok**; uyarı var, yol yok | Play abonelik yönetimine **deep-link** atıyor | Sunucu bu akışın **hiçbir ucunda değil** → iptal edemeyen kullanıcı metriklerde "aktif abone" kalır | **Android burada iOS'tan ileride.** Apple inceleme yüzeyi (→ 06 §B21/§D27 · 09 §D.12 · 03 §7.4) |
| **10** | 🟠 **Analytics taksonomisi** | **27 adlandırılmış snake_case olay**, batch'li | Analitik istemcisi **0** | Şema `platform: z.enum(['ios','rn','server'])` — **`'rn'` BEKLENİYOR ama hiç veri gelmiyor**; sunucuda olay **allow-list'i YOK** | Taksonomi **tek-taraflı istemci kanonu**; `/admin/kpi` panosu sistematik olarak **Android'siz** doğar; A/B kararları iOS popülasyonuyla alınır (→ 09 §D.9 · 03 §B43) |

## 4.3 Üç ortak boşluk (asimetri değil — üç platformda birden yok)

1. **Veri dışa aktarma / taşınabilirlik (GDPR m.20):** sunucuda hiçbir uç yok (`export`/`data-portability`/`download-my-data` → **0 eşleşme**). Silme (m.17) denetlenirken bu da sorulur; **aynı iş kaleminde planlanmalı** (→ 03 §7.5, 06/09 D.10 notu).
2. **`clash` özelliği:** 8 uçluk route + 3 Prisma modeli var, **iki istemcide de sıfır referans**; `CLASH_ENABLED` kapalı doğuyor (→ 09 §C.1).
3. **`role`/`permission` yönetim yüzeyi:** 14 uç yazılmış, derleniyor, **hiç mount edilmemiş** — RBAC yalnız seed ya da doğrudan DB ile değişir (→ 07 §8.5, 08 §K-14, 09 §C.3).

---

# 5. KANITA DAYALI ÖNCELİK SIRASI

**Eksenler:** 💸 para kaybı · ⚖️ regülasyon/mağaza riski · 👤 oyuncu kaybı · 🔧 teknik borç.
**Efor ölçeği:** XS ≤ yarım gün · S ≈ 1-2 gün · M ≈ 3-5 gün · L ≈ 1-3 hafta.
**Kural:** sıralama KATMAN 0.5 fonksiyonuna uyar — *sessiz kayıp > iddianın doğruluğu > paraya yakınlık > bağ > alet > cila* (→ 07 §6.8-A1).

## KUŞAK 0 — Bu hafta (sessiz kayıp + hukuk)

| # | İş | Eksen | Efor | Gerekçe ve kaynak |
|---|---|---|---|---|
| **0.1** | **Abonelik iadesi clawback'i** — abonelik satın almasına `Purchase` satırı yazdır; `SubscriptionGrantLog`'u tersine çeviren yolu kur; nöbet testi ekle | 💸 | **M** | Kataloğun **en pahalı ürününde ($44.99 → ~225.000 Gold) sınırsız tekrarlanabilir** kayıp. Bugün canlı, gate arkasında değil (→ 08 §K-3). Bu iş yapılmadan hiçbir gelir metriği güvenilir değil |
| **0.2** | **Fail-open mock ödeme kapısını fail-closed yap** — `NODE_ENV` yerine açık bir allowlist; prod-dışı ortamda da geçersiz receipt reddedilsin | 💸 | **XS** | `MockStoreAdapter` "fail"/"invalid" içermeyen **her** receipt'e `isValid:true` dönüyor; **canlı testte boot log'uyla doğrulandı** (→ 08 §K-8). Tek env değişkeni bütün ödeme hattını açıyor |
| **0.3** | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** **Hesap silme sözleşmesini yaz ve iki istemciyi ona bağla** — amaca özel `DELETE /users/me` (reauth şartlı, tanımlı kaskad/anonimleştirme politikası, denetim izi); iOS'u sunucu satırını silecek şekilde bağla; **aynı iş kaleminde GDPR m.20 dışa aktarma** ucunu planla | ⚖️ | **M** | Aynı düğme iOS'ta auth kaydı siliyor, RN'de DB satırı siliyor; iOS tarafında **yetim veri**. KVKK m.7 / GDPR m.17 / **Apple 5.1.1(v)** — kod maddeyi referans ediyor, nöbeti bile var, ama kapatılmamış (→ 06 §D25, 09 §D.10). Ayrıca `deleteUser` 22 FK'sız tabloyu temizlemiyor (→ 08 §K-12) |
| **0.4** | **Chat gizlilik açığını kapat** — `chat:subscribe` kanal allowlist'i (DM anahtarını yalnız sunucu kursun); `GET /chat/history?channel=party:*` üyelik denetimi; WS `handleChatHistory` aynı denetim | ⚖️👤 | **S** | **Canlı testte doğrulandı:** üye olmayan `party:ghostroom` geçmişini 200 ile aldı (→ 08 §K-11, test #21). UGC yüzeyi App Store 1.2'nin var olma koşulu; ürünün **en yeni** yüzeyi (build 264) |
| **0.5** | **Play listelemesi uyum paketi** — uzun+kısa açıklamayı `app-store-metadata.md` gövdesiyle değiştir · **IARC anketini 17+ olarak yeniden doldur** · kaldıraç/TP-SL içeren görselleri kaldır · ardından geliştirici sitesi alanına founders/TestFlight linki | ⚖️ | **XS + inceleme (1-3 gün)** | **Bugün canlı ve uyumsuz**: "Experience leveraged trading" (ürünün tezinin tam tersi) + "Learn crypto trading" + "Everyone" ↔ 17+. Bu bir metin rötuşu değil **listeleme seviyesinde uyum arızası** (→ 10 §1.4/2). Düzeltilmezse tek meşru seçenek unpublish |
| **0.6** | **`requiresNoPurchase` sandbox ayrımı** — satın alma kayıtlarına `environment` alanı; bayrak **yalnız Production**'a baksın; TF hesaplarında tek seferlik temizlik; canlıda rayın göründüğünü teyit et | 💸 | **S** | TestFlight satın almaları **sandbox**'tadır; sunucu ayırmıyorsa `starter_099` 168 saat penceresi **en sıcak kohortta ölü doğar** — ürünü en çok kullanmış grup teklifi hiç görmez (→ 10 §1.6.1/b). Teyit edilemezse o kohorta lansman maili **gönderilmez** |

## KUŞAK 1 — Lansman kapısı (10-14 gün)

| # | İş | Eksen | Efor | Gerekçe ve kaynak |
|---|---|---|---|---|
| **1.1** | **TestFlight halka açık link** — External Testing "FOUNDERS" grubu, public link, tavan kademeli (1.000'den başla), "What to Test" Bölüm 11 denetiminden geçsin, founder ödülü TF hesabına da işlensin | 👤 | **XS ($0)** | Dış test limiti **10.000** — sitenin "İlk 10.000 kullanıcı" vaadiyle birebir aynı sayı. Faz 0'ı "adres biriktirme"den çıkarıp **gerçek D1, gerçek CHAIN COMPLETE oranı, gerçek onboarding düşüş noktası** üreten bir kalibrasyona çevirir (→ 10 §1.6) |
| **1.2** | **Karar kuralını yaz ve uygula: TF'te 100 kurulumda D1 < %25 ise Faz 1 reklam bütçesi AÇILMAZ** | 💸👤 | **XS** | Planın **en değerli tek kuralı**. Ürünü tutamayan bir huniye trafik satın almak, "DAL B kırıkken erişim satın alma" hatasıdır. **Sınır:** eşik tutundurmaya bakar, **satın almaya değil** (sandbox) (→ 10 §5.3, §1.6.1/a) |
| **1.3** | **Ön-sipariş penceresi kararı ve hazırlığı** (metin + tarih; düğme onay günü basılır) — **21-30 gün** | 💸👤 | **XS ($0)** | Onaydan sonra çıkış tarihi 2-180 gün ileri konabilir; ön-sipariş verene uygulama **çıkış günü otomatik iner**. Planın TÜM TEZİ olan **L0 kurulum yığılması / sıralama ivmesi bedavaya** üretilir; TF'in tek gerçek eksisini (sıralamaya saymaz) kapatır (→ 10 §1.7) |
| **1.4** | **iOS'a `showManageSubscriptions` ekle** | ⚖️ | **XS** | `AccountInfo.swift:504` eksikliği **kabul eden metni** taşıyor ama yol vermiyor; Apple inceleme yüzeyi. Android'de zaten var (→ 06 §B21) |
| **1.5** | **PPO + CPP sırasını kur** — önce **PPO** (kontrol + 3 varyant, ≥14 gün, ≥1.000 görüntüleme/varyant, %90 güven bandı sıfırı kesiyorsa **hiçbir şey değişmez**) → kazanan sırayı ana sayfaya işle → sonra **3 CPP** | 👤 | **S ($0)** | v2'de CPP eklenmiş, PPO hiç anılmamıştı; kontrol grubu olmadan screenshot sırası değiştirmek **körlemesine** karardır (→ 10 §3.4/4-5) |
| **1.6** | **Site delikleri:** ana sayfaya hero karesi + inline e-posta formu · typo-domain `cryptohighwa.app` + 301 · meta/OG · founders sayacının **gerçek** sayıyla gösterimi (A/B) | 👤 | **S** | Bugün site indirmeye götüremez; tek meşru dönüşüm e-posta/TestFlight. Ana sayfada **oyun görseli/video YOK** (→ 10 §1.3) |
| **1.7** | **KVKK/İYS/GDPR kapısı:** founders formunun kaynağını AÇ ve hangi kapıda olduğumuzu belirle; **liste rızasız toplandıysa re-opt-in ile kurtarılamaz** (izin isteme maili de ticari iletidir) | ⚖️ | **XS (karar) + S (kurulum)** | Cevap gelmeden lansman maili planlanamaz. Rızasız liste bir **varlık değil, yükümlülüktür**; İYS cezaları 2.859-14.309 TL, 10 katına kadar (→ 10 §1.3/D3, §4.6) |

## KUŞAK 2 — Gate açılmadan / borç kapatma (2-4 hafta)

| # | İş | Eksen | Efor | Gerekçe ve kaynak |
|---|---|---|---|---|
| **2.1** | **RBAC'ı canlandır** — `ADMIN` rolünü ve eksik izin satırlarını seed'e ekle · `role.route.ts` + `permission.route.ts`'i mount et **VEYA** ikisini gerekçesiyle mühürle | 🔧⚖️ | **S** | 87 admin kapısı bugün **kalıcı erişilemez**; `permission.service.ts:31` koşulsuz SUPER_ADMIN baypası "ya tanrı modu ya hiç" üretiyor ve **geçilen kapı loglanmıyor** (→ 08 §K-14/K-14b). ⚠ **ÖN KOŞUL:** K-14 çözülür çözülmez `deleteStoreProduct` de açılır ve tek `DELETE` çağrısı **satın alma+iade geçmişini cascade ile yok eder** (→ 08 §K-10) — **2.2 aynı turda yapılmalı** |
| **2.2** | **`StoreProduct` cascade zincirini kes** — `TopUp`/`CaravanItem` kolunu `SetNull`'a çevir (SubscriptionPlan tarafı zaten çevrilmiş) | 💸 | **XS** | `PurchaseArchive`'ın varlık gerekçesiyle doğrudan çelişiyor (→ 08 §K-10). 2.1'in ön koşuludur |
| **2.3** | **5 canlı para mutasyonunu `applyMutation` zincirine al** (`activeMission.service.ts:101,233,397,877` + `mission.service.ts:173`), pozisyon id + eylem türünden `idempotencyKey` türet | 💸🔧 | **S** | `activeMission`'da **davranış değiştirmez, yalnız iz bırakır** (kapanlar zaten doğru); `mission.service.ts:173`'te aynı anahtar **çift `/intel/execute` yarışını da kapatır** (→ 08 §K-16, §9b). Defter olmadan bakiye anormalliğinin **kaynağı bulunamaz** |
| **2.4** | **Refund hattını atomikleştir** — item düşümlerini `decrement`'e çevir (K-5) · `reverseRefund` idempotency'sini transaction'a al (K-6) · Google webhook'unun **her hatayı yutup 200 dönmesini** durdur (K-7) · `Refund.purchaseId @unique` ↔ `reversedAt` çelişkisini çöz (K-4) | 💸 | **M** | Dördü aynı dosyada ve aynı sınıfta; K-7 nedeniyle bir iade **kalıcı olarak kaybolabilir** (Pub/Sub 200'ü ACK sayar) (→ 08 §K-4/5/6/7) |
| **2.5** | **Aggregate ↔ pool desync'i kapat** — `reserveFromPool`/`releaseToPool`'a dual-write ekle **VEYA** aggregate kolonları bırakıp tüm okumaları pool toplamına al | 💸👤 | **S** | Her rezervasyonda aggregate şişiyor, uzlaşmada `p1xReserved` **negatife düşüyor**; oyuncuya **yanlış bakiye** gösteren dört okuma noktası var (→ 08 §K-2) |
| **2.6** | **Progression yarışlarını kapat** — `refinement.burnItem` check-then-write (negatif adet/bedava scroll) · `refineItem`'a idempotency · leaderboard reward **çift dağıtımı** · daily-challenge claim'inin **yalnız Redis SET NX** oluşu | 💸 | **M** | Dördü de doğrulanmış yarış; daily-challenge'ın kardeşi DailyReturn DB-unique taşıyor, bu hat **istisna** (→ 08 §9b) |
| **2.7** | **`photon` re-enable ön koşulunu YAZIYA GEÇİR** — sunucu-otoriter skorlama + `updateMany` guard'ı + `applyMutation` zinciri tamamlanmadan gate açılamaz | 💸 | **XS (karar) + M (iş)** | Bugün latent; ama gate **tek env değişkenidir** ve açıldığı gün `mergefall` + `room` + `fightarena` üçü birden canlıya çıkar: çift P1X mint + istemci-güvenli skor + defter dışı ödül (→ 08 §K-15) |
| **2.8** | **Migration drift'ini onar** — temiz DB'de `prisma migrate deploy` P3018 ile duruyor | 🔧 | **S** | Yeni ortam/CI yalnız `db push` ile ayağa kalkabiliyor; migration'lar ile şema **ayrışmış** (→ 08 §M-1) |
| **2.9** | **`v3-exchange` çakışmasını çöz** — ya kalıcı mount + `EXCHANGE_ENABLED` DB bayrağı, ya iOS'ta istemci bayrağı | 🔧 | **XS** | iOS iki ucu çağırıyor, varsayılan üretimde mount **edilmiyor** → 404. Emsali var: `/processing-queue` aynı hatayı yaşadı ve kalıcı mount'a alındı (→ 09 §D.5) |
| **2.10** | **iOS'a XCTest hedefi aç** — önce IAPManager, SessionManager, DayClock UTC sınırı, IAP 409 ayrımı | 🔧 | **M** | 125K satır / 0 test; ~130 Python nöbeti statik sözleşmeyi tutar, **davranışı tutmaz**. Geçmişte canlı bug çıkarmış mantıkların hepsi test edilebilir (→ 05 §E-1) |
| **2.11** | **Haptik guard'ını ekle + cihazda his doğrulaması yap** | 👤 | **XS + doğrulama** | 220 çağrı yeri ayarı yok sayıyor; doktrin bunu **"davranış değişikliği, tek satır değil"** diye sınıflandırıyor → guard + karne (→ 05 §K-1) |

## KUŞAK 3 — Android kararı ve teknik borç

| # | İş | Eksen | Efor | Gerekçe ve kaynak |
|---|---|---|---|---|
| **3.1** | **KARAR: Android canlandırılacak mı?** Pazarlama masasında alınmalı, mühendislik sırasında değil | — | karar | TR pazarının **%85'i Android**; kurucu TR, creator ağı TR, hikâye TR. Ama bugünkü istemci ürünü taşımıyor. 10 numaralı plan kararı vermiyor, **çelişkiyi masaya koyuyor** (→ 10 §2.4.2) |
| **3.2** | *(Canlandırma "evet" ise)* **Göç paketi — sırayla:** ① yaş kapısı (`birthDate`) ② uç sözlüğü göçü (03 §3.2 tablosu birebir eşleme veriyor) ③ P1X cüzdan modeli ④ push kaydı + `linking` ⑤ retention yüzeyleri — **gün sınırını UTC'ye sabitleyerek** ⑥ WS topic göçü | 👤 | **L** | Sıra kanıta dayalı: ①'siz hiçbir kullanıcı kayıt olamıyor, dolayısıyla ②-⑥ hiç denenmiyor (→ 03 §E.4, 09 §E.4b) |
| **3.3** | *(Canlandırma "hayır" ise)* **Play listelemesini Seçenek C'ye çevir** — uyumlu metin + IARC 17+ + geliştirici sitesi alanına founders linki; APK **güncellenmez** | ⚖️👤 | **XS** | Bayat istemciye para harcamadan, canlı ve indekslenen bir mağaza sayfasını **bedava bekleme-listesi trafiğine** çevirir. **Sınır:** yalnız uyum kalemleri kapandıktan sonra geçerli (→ 10 §1.4/3) |
| **3.4** | **RN kritik bugları** (canlandırma kararından bağımsız, ölçüm değeri var): `console.error` rekürsyon zinciri (K1) · auth dinleyicisi kapanması (K2) · backend hatasında oturum düşürme (K3) · envanter koşullu hook (K6) · SignIn→RegUsername huni atlaması (K7) · `focusManager` tek yönlü (O15) | 👤🔧 | **M** | Altısı da kod kanıtlı; K7 canlı emülatörde doğrulandı (→ 02 §K1-K8, §O15) |
| **3.5** | **Renk/tema birleşme yönünü tanımla** — iOS'ta asset catalog ↔ `Color.swift` ikiliğinin hangisine yakınsayacağı; RN'de 429 hex'in cırcır tabanına bağlanması | 🔧 | **S (karar) + L (uygulama)** | Guard'lar tavanı tutuyor ama **birleşme yönü tanımsız** (→ 05 §Y-1, 02 §4) |
| **3.6** | **i18n çağrı yeri refactor'ü (iOS)** — `String` parametresi alan ortak bileşenlerin imzasını `LocalizedStringKey`e çevir ya da çağrı yerlerini `AppLocale.t`ye bağla | 👤 | **S** | Kök neden **çeviri eksiği DEĞİL**: anahtar paritesi 2.656 = 2.656, fark 0 — **çağrı yeri tabloyu atlıyor** (→ 05 §O-9a). Ayrı ve daha küçük bir kalem: değeri çevrilmemiş anahtarlar (`"Leaderboards" = "Leaderboards"`) için **`değer == anahtar` taraması** ekle (→ 05 §O-9b) |

## 5.x Bilinçli olarak ERTELENEN / YAPILMAYACAK

- **Screenshot sırasını körlemesine değiştirmek** — PPO'suz yapılırsa sonuç okunamaz (→ 10 §5.3).
- **Küçük bütçe kademesinde ACi (App Campaign iOS) açmak** — ACi %0; bütçe Search %60 + ASA %40'a gider; beklenti **60-110 kurulum/ay** (→ 10 §3.5.1).
- **"Paper trading" kelimesini reklamda ana bütçeye almak** — ASO'da bedava, reklamda pahalı ve **yanlış beklenti** getirir; borsaların LTV'siyle aynı ihaleye girilmez (→ 10 §2.6).
- **Android'e bugün reklam vermek** — DAL B (ürün/teklif) kırıkken erişim satın almak zararı büyütür (→ 10 §1.4).
- **TF kohortunun satın alma verisinden eşik türetmek** — sandbox; sıfır da yüksek de **eşit derecede anlamsız** (→ 10 §1.6.1/a).

---

# 6. DOĞRULAMA GÜNLÜĞÜ

> **Bu bölüm külliyatın kendi güvenilirliğinin kanıtıdır.** 10 rapor yazıldıktan sonra **üç bağımsız eleştirmen turundan** geçti: **1. turda 118, 2. turda 32, 3. turda 14 kalem** bulundu (bir raporda dördüncü tur da koştu). Aşağıda ne çürüdü, ne geri çekildi, hangi kapsam iddiası dürüstleştirildi ve neden ölçüm damgası konuldu — hepsi tek tek.
>
> Bunun bir yöntemi vardır ve külliyatın kendi kuralıdır: ***bir eleştirmen iddiası da, orijinal bulgu gibi, kaynak dosyada açılıp doğrulanmadan rapora giremez*** (→ 08 §O-17 metodoloji notu; aynı ders farklı depoda → 02 §Ö8).

## 6.1 Tur tur muhasebe

| Rapor | 1. tur | 2. tur | 3./4. tur |
|---|---|---|---|
| **01** Android envanteri | 6 sayı düzeltmesi; **6 içerik eksiği kapatıldı** (TradePairDetailScreen 850 satır, TerminalProScreen ölü ailesi, RewardCampaigns, Admin derinleştirmesi, 3 servis, 19 boş dizin) | — | — |
| **02** Android bug/UX | **7 bulgu eklendi · 9 yanlış alarm/abartı düzeltildi · 5 sayı düzeltildi**; metodoloji hatası §Ö8'de açıkça belgelendi | **2 bulgu eklendi** (K9 üçüncü WebView, O15 `focusManager`) · **1 delil düzeltildi** (D6'nın geri çekme gerekçesi uydurmaydı) · **1 iddia çürütüldü** (kalıcı kilitlenme) · **1 şiddet yükseltildi** (O14) | — |
| **03** Android fark | **9 kalem düzeltildi · 8 yeni eksen eklendi** | §7.1'in **5 kaymasından 3'ü geri çekildi** (kök neden tek grep hatası); `app.ts` atıfları **ikinci kez** kaydı; "kırık" için ortak tanım; yeni eksen D.23 hesap silme | 🔴 **Yaş kapısı (§7.3, B2 🔴'ye yükseltildi, D.24)** · 🟠 abonelik iptali (§7.4, D.25) · GDPR m.20 notu · atıf düzeltmesi. **119 → 121 kalem** |
| **04** iOS envanteri | — | **"598 hesaba bağlı" iddiası ÖLÇÜLDÜ ve ÇÜRÜDÜ**: 169 dosyanın adı raporda hiç yoktu; eksik aileler kaynak koddan yazıldı, aynı komut bugün **0** döndürüyor | 12 sayı/alıntı düzeltmesi (build 263→264, rota 44→49, Components 200→199, plans 26→30, piksel 24→23, memory 115→113, colorset 26↔27 çelişkisi…) |
| **05** iOS bug/UX | — | O-9'un **kök nedeni TERS teşhis edilmişti** → yeniden yazıldı ve ikiye ayrıldı; **2 yanlış alarm** kaldırıldı; D-15 "tek `!`" iddiası çürütüldü; 5 sayı düzeltildi | **`Doctrine/` 25 dosya / 13.750 satır tarandı**: 1 mühürlü karar çıktı (geri çekildi), **3 bulgu DOĞRULANDI/GÜÇLENDİ**; B-1 sayıları yorum filtresiyle yeniden ölçüldü |
| **06** iOS fark | **6 kalem düzeltildi · 7 yeni eksen** | D21'in çoğu geri çekildi; D4 (WS) yeniden yazıldı; **D25 hesap silme** eklendi | 🔴 C39/D26 yaş kapısı · 🟠 B21/D27 abonelik iptali · m.20 notu · atıf düzeltmeleri. **115 → 119 kalem** |
| **07** Backend envanteri | — | **Model kapsamı iddiası ÇÜRÜDÜ**: "138/138" deniyordu, fiilen **133/138** idi — 5 model adıyla hiç geçmiyordu; eklendi. §8.3'te **"TEK DOĞRU" tablosu** kuruldu (15 sayı) | Ölü yüzey **4 sınıfa** ayrıldı (mühürlü / yetim / bağlanmamış / **0 bayt**) |
| **08** Backend bug | — | **2 yeni KRİTİK** (K-14 yetki modeli, K-15 photon); K-10 ve O-8 şiddeti **düşürüldü**; **kapsam iddiası hatalıydı** — 11 modül (~6.300 satır) tabloda hiç yoktu | **3. tur:** K-16 + O-17 eklendi, O-17'nin önerilen formülasyonu **doğrulanmadı ve düzeltildi**. **4. tur:** K-16 kapsamı genişletildi (5. canlı üye), ZAYIF/K-16 ayrımı kayda geçti, 138 model çelişkisi kapatıldı |
| **09** Backend fark | **5 kalem düzeltildi · 7 yeni eksen** | D.6'nın 5 kaymasından 3'ü geri çekildi; **B toplamı aritmetik düzeltmesi 28 → 31**; D.10 hesap silme | 🔴 D.11 yaş kapısı (**E.4b'nin yeni 1. sırası**) · 🟠 D.12 · m.20 notu · atıf düzeltmeleri. **D kümesi 10 → 12** |
| **10** Pazarlama | **v2:** 10 yanlış/ölü veri düzeltildi · 12 yapısal boşluk kapatıldı · 8 kanal/taktik eklendi | **v3:** 6 aritmetik hatası · 4 iç çelişki · 3 uygulanabilirlik hatası · 6 yeni taktik · TR kanal listesi **2 → 10 isim** | **v4:** 5 kalem (dış olgu + iç çelişki + konum): ön-sipariş tavanı 90→180, CPP 35→70, "~50-90" ↔ "60-110" teke indirildi, referral G20→**G1**, askıda atıf |

## 6.2 ÇÜRÜTÜLEN İDDİALAR — hangi iddia, kim çürüttü, hangi kanıtla

| # | Çürütülen iddia | Çürüten | Kanıt | Sonuç |
|---|---|---|---|---|
| 1 | **"RN'de WS canlı akışı ÖLÜ — pnl/positions hiç gelmez"** (03 öz.5+D.3, 06 D4) | **09 §D.1** (tek doğru okuyan rapor) | Sunucu bağlantı anında `ws.subscriptions = new Set(['pcs','activeMissions','presence'])` atıyor (`wssOnline.ts:294`) ve `positionsReady/positionsDirty/pnlUpdate/equityUpdate` **bellek-içi** bu sete bakıyor, Redis'e değil | **ÇÜRÜTÜLDÜ.** 03 ve 06 yeniden yazıldı. Gerçek kayıp dar ve teknik: Redis `ws:subs:pcs` kaydı yok · `watchPositions` daraltması kurulmuyor (fazla fanout) · yaşam döngüsü yönetilemiyor. **Bu, üç rapor arasındaki en kritik çelişkiydi ve yanlış öncelik üretiyordu** (WS göçü 1. sıra sanılıyordu) |
| 2 | **"`test.*` (7 kimlik) + `yok.boyle.*` tuzakları ÜRETİM kataloğunda; `@unique` slot işgal eder"** (03 §7.1, 09 §D.6) | 2. tur çapraz denetim | Kimlik evrenini üreten grep'in son argümanı `src` idi ve **`src/logs/` dizinini de tarıyordu**: `application-2026-08-14.log` içindeki **negatif test koşusu çıktısı** kataloğa karıştı. Daraltılmış grep (`prisma scripts src/seed`) → **0** | **TAMAMEN YANLIŞ — KALDIRILDI.** Bu tek hata **5 kaymanın 3'ünü** üretmişti |
| 3 | **"`sub.pro` ve `sub_pro` katalogda yan yana; ölü abonelik planı üretir"** | 2. tur | Alt çizgili biçimler **hiçbir seed'de yok**; tek geçtikleri yer `fix-storeproduct-alignment.ts:29-31`, orada `OLD` sabitleri olarak **silinmek üzere** duruyorlar | **YANLIŞ.** Depoda görünen tam tersi: lehçe temizliği için yazılmış bir migrasyon script'i |
| 4 | **"Android'de Starter Pack / Highway Pass premium satın ALINAMAZ → doğrudan gelir kaybı"** | 2. tur | `pack.starter.google` placeholder değil **geçerli formatta bir Play SKU'su**; "Play Console'da karşılığı yok" iddiasının depoda **hiçbir kanıtı yok**. Ayrıca hpremium'un **üçü de `active:false`** → ürün **iOS'ta da satılmıyor** | **DESTEKSİZ.** Öncelik "2. sıra"dan **4-5 bandına** indirildi. Ayakta kalan gerçek kusur daha dar: `StoreProduct` ↔ `PackDefinition` `googleProductId` uyuşmazlığı |
| 5 | **"6 canlı modülde şema doğrulaması YOK; ör. `daily-challenge.controller.ts:55` P1X harcayan korumasız yol"** (08 §O-17 önerisi) | 3. tur, altı controller tek tek açılarak | `gift` üçlü `typeof` + `Number.isInteger` · **`daily-challenge` 5 alanın 5'ini doğruluyor ve `X-Admin-Secret` kapılı** · `chat` `dize()` yardımcısı · `barter` `unknown` daraltması · `consent` servis katmanında type guard | **"6 korumasız modül" DÜŞTÜ: 5'i savunuyor, 1'i (`v3-apple`) savunmuyor** — ve o da JWS imza doğrulamasıyla fail-closed. Bulgu "korumasız girdi" yerine **"savunma dağınık ve eşitsiz"** olarak yeniden yazıldı. *Bu madde önerilen hâliyle girseydi 5 yanlış alarm eklemiş olurdu* |
| 6 | **"WebView paneli AsyncStorage kalıcılığı nedeniyle kullanıcıyı KALICI kilitler"** (02 §K9 ağırlaştırıcısı) | 2. tur | `terminalStore.ts:240-245` `partialize` listesi yalnız `selectedPair/tradeMode/orderMode/activeFilter` yazıyor — **`appViewMode` bu listede YOK** → yeniden başlatmada varsayılana döner | **ÇÜRÜTÜLDÜ.** Kalıcı kilitlenme yoktur; sorun oturum içiyle sınırlı → sınıf Kritik'ten **Orta**'ya indi |
| 7 | **"RN'de abonelik kullanıcı yüzü YOK"** (03 §B17) | Çapraz denetim | `subscription.service.ts:19,42,90,117` + `SubscriptionBody`, `useSubscriptionCheck`, `useSubscriptionController` **mevcut** | **SAHTE EKSİK.** B'den çıkarıldı, A10 oldu |
| 8 | **"`GET /marketplace/pairs/for-item/:id` sunucuda yok"** (03 §3.2#8) | Çapraz denetim | `trade.pair.route.ts:148`'de **VAR** | **SAHTE BULGU — İPTAL.** RN çağrısı geçerli; bir RN **üstünlüğü** olarak C22b'ye taşındı |
| 9 | **"AdMob iki tarafta da var"** (03 §A10) | 06 §B2 | iOS'ta **derleme-zamanı stub**: `RewardedAdLoader.swift:27,50` `StubRewardedAdLoader` her zaman `.unavailable`; `grep -c GoogleMobileAds project.pbxproj` → **0** | **YANLIŞ** ve raporun kendi özetiyle çelişiyordu → C22 (Android fazlası) oldu |
| 10 | **"Push kaydı iki tarafta da AYNI"** (03 §A22) | Çapraz denetim | Hook yazılmış ama **çağıranı 0** | **"Kod var" ≠ "kod çalışır".** A'dan çıkarıldı, D.17 oldu |
| 11 | **"`GET /roles` çalışıyor"** (09 §A.5) | Çapraz denetim | `grep -rn "role.route\|roleRouter" src` → **0** — route dosyası var, `app.use` yok | **SAHTE EŞLEŞME.** A'dan çıkarıldı, yeni **C.3 "erişilemez yüzey"** sınıfına ve kırık çağrılara taşındı |
| 12 | **7 ESLint bulgusu** (02 D6, D7×2, D8×3 + Ö7'deki bir cümle) | 02 §Ö8 (öz-denetim) | Bunlar "güncel `npx eslint` ERROR'u" diye sunulmuştu; gerçekte raporun **kendi Ö6 maddesinde** "başka makinenin bayat çıktısı" diye mahkûm ettiği commit'li `eslint_output.txt`'ten alınmıştı. Yedisi de kodda doğrulanamadı; aynı anda **gerçekten var olan 10 `exhaustive-deps` ERROR'unun hiçbiri** rapora girmemişti | **KÖK NEDEN BELGELENDİ:** *"Depoda commit edilmiş araç çıktıları kanıt değildir, ipucudur."* Rapor, aynı dosyayı bir bölümde güvenilmez ilan edip diğer bölümde ondan alıntı yapmıştı |
| 13 | **"`usePresence` cleanup'ında bayat ref"** — ve **geri çekme gerekçesinin kendisi de uydurmaydı** | 2. tur | İlk geri çekme *"dosyada `loggerRef` diye bir tanım artık yok"* demişti; gerçekte `usePresence.ts:9`'da **VAR** ve effect başında yerel değişkene yakalanıyor (`:12`) — yani kod, kuralın **önerdiği düzeltmeyi zaten uygulamış** | **İKİNCİ DERECEDEN DERS:** *"Bir iddiayı çürütürken üretilen delil, iddiayı kurarken üretilen delille aynı standarda tabidir."* Sonuç doğru çıktığı için gerekçe denetlenmemişti — **denetimin kör noktası** |
| 14 | **"Depo genelindeki tek `!` kullanımı"** (05 §D-15) | 2. tur | String literalleri boşaltıp yeniden tarandığında **8 dosyada 17 kullanım**; en gerçek çökme adayı `CandleStickGraph.swift:306` | **YANLIŞ.** İlk ölçüm `Text("Laser Focus!")` gibi ünlemli metinleri eleyememişti |
| 15 | **"TR/EN karışımının kök nedeni çeviri eksiği"** (05 §O-9) | 2. tur | `tr.lproj` 2.656 = `en.lproj` 2.656, **fark 0**. Sorun çeviri değil **çağrı yeri**: `Text(verbatim:)`, interpolasyon ve **`String` parametresi** (`title:`) hiçbir zaman `LocalizedStringKey`e düşmez | **TEŞHİS TERSTİ.** Reçete "40 metin çevir"den **"N çağrı yerini `AppLocale.t`ye bağla"**ya döndü — sözlük işi değil **refactor** |
| 16 | **"6 modülün tamamı + 60+ feature modülü tarandı"** (08 kapsam) | 2. tur | Kapsam tablosunda **adı hiç geçmeyen 11 modül** vardı (~6.300 satır); ayrıca `photon` (2.953 satır) "◐ ~%70" kutusundaydı ve altına *"kritik bir açık işaretlenmedi"* yazılmıştı | **İKİ KAT YANLIŞ:** modül açıldı ve **ilk okumada K-15 çıktı** (çift P1X mint + istemci-güvenli skor). Ders yönteme yazıldı: ***"kısmi taradım, kritik görmedim" cümlesi kurulamaz. Taranmamış alan hakkında söylenebilecek tek dürüst şey "bilmiyorum"dur.*** |
| 17 | **"envanter sayacı 2.748 = doğrulandı"** | `piksel/BULGU-envanter-govdesiz.md` (külliyatın kendi öz-denetimi) | Diskte **919 gövde** var; `autenticity-bekleyen-dogrulama.json` "2.748/2.748 doğrulandı, bekleyen 0" diyordu | **"Tamlık iddia eden sayı, kanıtsız."** İbret kaydı olarak duruyor; `envanter_govde_guard` nöbetini doğurdu |
| 18 | **10 numaralı raporun 10 kanal verisi** (abone sayıları) | v2 canlı doğrulama | Devrim Danyal ~100K → **2,49K** · Videoyun ~600K → **41,2K** · Mendebur Lemur ~800K → **3,29M** · Webtekno `@webtekno` **44 abone (taklit hesap)** → `@webteknotv` 3,21M · Benjamin Cowen `@intothecryptoverse` **404** → `@benjaminjcowen` | **Aracı istatistik siteleri kaynak sayılmaz** kuralı doğdu; tüm sayılar doğrudan kanal sayfalarından çekildi |
| 19 | **"TR iOS CPI $0.5-1.5"** (10 §3.5) | v2 | Bu rakam 2026 gerçeğinin **1/3 ile 1/5'i**; kaynağı da zayıftı (tüm-dünya + tüm-platform karışımı, hyper-casual ağırlıklı) | **$2.50-5.00**'e çekildi. Sonuç: Küçük kademe beklentisi 200-500 değil **60-110 kurulum/ay** |
| 20 | **"TR'de sponsorluk bandında sadece 2 isim kaldı"** (10 v2) | v3 | *"Bu bir veri bulgusu değil, bir araştırma eksiğiydi — bant ince değil, liste taranmamıştı."* | **8 doğrulanmış kanal** eklendi, bant **2 → 10 isim** |
| 21 | **Sayı çürümeleri (envanter raporları)** | 07 §8.3 / 04 §8.0 / 08 4. tur | memory **115 → 113** · plans "26+23" → **29+22** · Prisma **129 → 138 model** · şema **3.681 → 3.689 satır** · endpoint 337 → **333/336** · cron **17 → 18** · worker **13 → 17** · feature **66 → 61** · ikon "104+14" → **106+12** · services 24 → **28** | Hepsi **komutla** yeniden ölçüldü; "TEK DOĞRU" tabloları kuruldu |

## 6.3 GERİ ÇEKİLEN YANLIŞ ALARMLAR — mühürlü kararlar

> Üçü de aynı sınıftandır: **kod/belge içinde gerekçesi yazılı bir kararı kusur sanmak.** Üçünün de kaynağı aynı: *karar yazısını okumadan desen eşleştirmek.*

| # | "Kusur" sanılan | Gerçek karar | Kanıt | Nasıl yakalandı |
|---|---|---|---|---|
| 1 | **"RANK · USERNAME · SCORE" kolon başlıkları İngilizce kalmış** | `Text(verbatim:)` ile **bilinçli**: `USERNAME`'in TR karşılığı yok (özel isim kolonu), otomatik yerelleştirme üçün ikisini çevirip birini bırakıyordu — **daha kötü** bir karışım. Ekip üçünü birden EN'e mühürledi | `LeaderBoardListView.swift:104-107`, gerekçe **kodun içine yazılmış** | 05 2. tur |
| 2 | **"NOT YET" çevrilmemiş** | **ZeroLaw doktrin glifi** — "MÜHÜR SÖZLÜĞÜ — ÜÇ KOVA, YAZIYA GEÇTİ (2026-08-21)" başlıklı belgeli sözlüğün üyesi; kardeşi `DAY ONE` | `ZeroLaw.swift:70`, `Inventory.swift:91` (*"ZeroLaw glifi korunan EN"*) | 05 2. tur. **Raporun kendi çelişkisi:** aynı bölüm `DAY ONE`'ı muaf yazmış, kardeş sabitini kusur saymıştı |
| 3 | **Pro barındaki A/R harfleri "eski sözlük artığı"** | `LONG_SHORT_INVERSION.md` bu şikâyeti **aynen öngörüp cevaplamış** ve mühürlemiş: *"A/R glif kimliği, sesleri, patlaması, haptikleri **aynen korunur**"*; ikincil kimlik satırı **opsiyonel** | `:635` + `:514` (*"kod değişmez"*) | 05 3. tur — `Doctrine/` okunduktan sonra. **Bu üçüncü yanlış alarm, klasörün okunmamasının bedeliydi** |
| 4 | **SET COMPLETE töreni sahiplikten tetikleniyor** | **REJECTED-BY-DESIGN mührü + nöbet** — doğru davranış budur | `SetCompletionHost.swift:90-108` | 04 §6.2, kare çekimi sırasında: *"ben tam o denetim oldum, kod kazanır"* |
| 5 | **`InstantComboView` remount toplam-pop'u bug** | **KULLANICI KARARIYLA KALICI**; iki yönde kalibrasyon denenmiş, 209 hâli mühürlü | `feedback_protected_lfacard_pop` | 07 §6.2-48. Kayıt açıkça yazıyor: *"denetim 'bug' derse REJECTED-by-design"* |
| 6 | **`SocialButtonV2` yüksekliği yanlış eksenle hesaplanmış** (02 §D1) | 52×52 **DAİRESEL ikon butonu** — bir daireyi dairesel tutmanın tek yolu iki ekseni de aynı fonksiyonla hesaplamaktır | `SocialButtonV2.tsx:45-47` (komşu satırdaki `width` görülmemişti) | 02 1. tur. Aynı hata B1'de tekrarlanmıştı (kategori hatası: daireyle dikdörtgen CTA karşılaştırılmıştı) |
| 7 | **"40 yükseklikli butonlar 48dp erişilebilirlik sınırının altında"** (02 §B3) | Sayım filtresizdi: 15 eşleşmenin çoğu **buton değil** (`paddingBottom`, `Spacer`, boşluk `View`). Gerçek 40'lık dokunulabilir eleman: **2**, ikisi de ölü kodda | Temizlenmiş sayım | 02 1. tur. Erişilebilirlik iddiası **çekildi**; yerine gerçek bulgu kondu: tek buton yüksekliği token'ı yok (52 ↔ 60) |

**Bu üç mühürün ortak dersi (yönteme yazıldı):** *Bu depoda kod içi karar dokümantasyonu istisnai derecede iyidir — bu, bir "kusur" bulunduğunda **önce çevresindeki 10 satır yorumun okunmasını zorunlu kılar**. Statik desen taraması tek başına bu depoda yanlış alarm üretir.* (→ 05 §10)

## 6.4 DÜRÜSTLEŞTİRİLEN KAPSAM İDDİALARI

| Rapor | Önceki iddia | Ölçülen gerçek | Yöntem |
|---|---|---|---|
| **01** | `src/` **"719/719 %100 okundu"** | **500 / 719 = %69,5** dosya-düzeyi döküm; kalan 219 "okundu ve **küme düzeyinde** raporlandı, dosya adıyla kanıtlanmadı" | Her `.ts/.tsx` için anahtar üretilir (`index.tsx` → üst dizin adı), rapor metninde `grep -F` ile aranır. Düzeltme turu öncesi oran **%60,2** idi; eklenen §2.7.a/§2.9/§3.1/§3.8 **67 dosyayı** belgeli hâle getirdi. İsabetsiz 219'un dağılımı da sınıflandırıldı (86 yaprak bileşen, 47 ölü ağaç yaprağı, 39 ekran-içi hook/store/service, 24 tip, 16 navigasyon, 7 admin) |
| **04** | Swift **"598 hesaba bağlı"** | **169 dosyanın adı raporda hiç geçmiyordu** (598'in 429'u anılmıştı) | Sınama komutu raporun içine yazıldı ve tekrarlanabilir: `find … \| sed … > /tmp/all.txt; while read n; do grep -qF "$n" <RAPOR> \|\| echo "$n"; done`. Eksik aileler **kaynak koddan** yazıldı; aynı komut bugün **0** döndürüyor. İddia artık "hesaba bağlı" gibi ölçülemez bir ifade değil, **sınanabilir bir eşitlik** |
| **04** | — | Kapsam **iki kademeye** ayrıldı: **(A) 448 dosya `dosya:satır` kanıtlı** · **(B) 150 dosya ad + işlev düzeyinde** — ve B'nin "okunmadı" değil **"satır kanıtı basılmadı"** demek olduğu yazıldı | `find` sayımları + kademe dağılımı |
| **07** | Endpoint **"333"** (tek sayı) | **Katmanlı sayım:** 333 dar grep → **336 kapsayıcı** (`publicRouter`/`protectedRouter` adlandırmasını kaçırıyordu) → **−14 hiç mount edilmemiş** = **322 mount edilmiş** → −33 gate'li = **≈289 bugün çağrılabilir** | `grep -rnE "[A-Za-z]*[Rr]outer\.(get\|post\|…)\("` + `app.ts` mount tablosu + `LFA_ONLY_LAUNCH` kapısı |
| **07** | Model kapsamı **"138/138"** | Fiilen **133/138** — 5 model şemada vardı ama **raporda adıyla hiç geçmiyordu** (`RefinementLevelConfig`, `TemplateVariant`, `MemoryCoreDistribution`, `MemoryCoreLedger`, `ExperimentVariant`) | Ad taraması. **Yöntem notu da kayda geçti:** aynı taramada "eksik" görünen ~10 model daha vardı ama onlar **kısaltma yazımının artefaktıydı** (`Model(+Alt,+Alt)`) — *bir kapsam iddiasını "ad geçiyor mu" diye taramak GEREKLİDİR ama YETMEZ; her isabet elle doğrulanmalıdır, aksi hâlde 15 sahte eksik bildirilirdi* |
| **08** | **"60+ feature modülünün tamamı tarandı"** | **11 modül (~6.300 satır) kapsam tablosunda hiç yoktu** + `photon` (2.953 satır) "◐ kısmi" kutusundaydı ve altına yanlışlıkla "temiz" yazılmıştı | Modül adı taraması. Kural değişti: **◐ ve ✖ kutularının altına bulgu iddiası yazılmaz.** İkinci ders: **"%100 okundu" ≠ "%100 rapor edildi"** — `permission.service.ts` "elle tam okuma ✔ %100" işaretliydi ama K-14b rapora hiç yazılmamıştı |
| **05** | `Doctrine/` klasörü açılmamıştı ("bir sonraki tur için en yüksek öncelikli kalem") | **25 dosya / 13.750 satır tarandı**; bedeli ölçüldü: **klasörün okunmaması toplamda 3 yanlış alarma mal oldu** ve üçü de ancak klasör açıldıktan sonra kapandı | Tam tarama. Beklenmedik sonuç: **Doctrine 3 bulguyu çürütmedi, DOĞRULADI** (O-5 doktrinin kendi açık kalemi çıktı; K-1 belgeyle teyitli; D-14 bağlam kazandı) |
| **10** | — | Her sayısal iddia **[KANIT] / [HİPOTEZ + TEST] / [ARAŞTIRILMADI]** etiketi taşır; "ARAŞTIRILMADI" için strateji kurulmaz, **görev yazılır** | Motorun kendi kuralı; v3'te **beşinci kapanış sorusu** eklendi: *"her sayısal iddia kendi kaynağıyla VE planın diğer sayılarıyla çelişiyor mu?"* — bu soru v2'de sorulmamıştı ve **raporun 6 ayrı yerinde hata bırakmıştı** |

## 6.5 ÖLÇÜM DAMGALARI — neden konuldu

Üç raporun başına aynı damga kondu: **hangi commit'te ölçüldüğü + çalışma ağacının durumu.**

- `CryptoHighwayIOS` → **`5b48929e`** (`chore(ios): build 264`), çalışma ağacı **temiz**.
- `CryptoHighwayRN` → **`7314db0`**, ölçüm anında **39 yolda commit edilmemiş değişiklik** vardı (ağırlıkla `src/components/LFA/*`, `MerchantContent/*`, `src/services/lfa|inventory/*`) → o yollarda ölçüm **çalışma ağacı** üzerinden yapıldı ve bu **açıkça yazıldı**.
- `CryptoHighwayServer` → **`bc540cc`**, depo o tarihten **sonra ilerledi** (`7422024`, `91b0d74`).

**Neden gerekliydi — üç somut sebep:**
1. **Satır referansı çürür.** `src/app.ts` mount satırları **aynı gün içinde iki kez kaydı** (ilk turda ~11, ikinci turda +15 satır). Bu yüzden 03 §3.3'e kalıcı bir uyarı yazıldı: *"kalıcı kanıt olarak mount satırı değil mount ifadesi (`app.use('/favorites', …)`) alıntılanmalıdır."*
2. **Depo canlıydı ve üzerinde çalışılıyordu.** 07 §8.4 anlık-görüntü uyarısı: ölçüm anında `prisma/schema.prisma` + `photon/room/` 4 dosya değişikti ve bir migration untracked'ti — bu, canlı rapor imlecindeki "M5: MineRift oda ödülü sunucu-otoriter" işinin **ta kendisiydi**. Rapor o anın fotoğrafıdır ve bunu söyler.
3. **Bayat sürüm okuma riski gerçekti.** 07 ilk taslağı `schema.prisma`'yı **bayat bir sürümden** okumuş (3.681 satır / 129 model), 08 aynı sayıyı devralmıştı; damga olmadan bu iki rapor birbirini "doğrulamış" görünecekti.

**Damganın kendisi de dürüst:** 10 numaralı raporun damgası dış olgular için farklı bir uyarı taşır — *"Apple'ın ve Google'ın kuralları ile bu sayılar zamanla değişebilir; uygulamadan önce teyit edin. Kural değişikliği bir KARARI değil, kararın DAYANAĞINI etkiler."* Nitekim v4'te ön-sipariş tavanı 90 → 180 güne, CPP tavanı 35 → 70'e güncellendi ve **her iki kararın kendisi ayakta kaldı**.

## 6.6 Bu bölümün kendi dersi

Üç turun ürettiği tek cümlelik miras:

> **Bir iddiayı çürütürken üretilen delil, iddiayı kurarken üretilen delille aynı standarda tabidir.** Sonuç doğru çıktığında gerekçenin denetlenmemesi, denetimin kör noktasıdır. (→ 02 §D6, 2. tur)

Ve ikizi:

> **Taranmamış bir alan hakkında söylenebilecek tek dürüst şey "bilmiyorum"dur.** "Kısmi taradım, kritik görmedim" cümlesi kurulamaz — kurulduğu yerde (`photon`) tam olarak orada yanlış çıktı. (→ 08 §10)

---

# 7. RAPOR HARİTASI + AÇIK BORÇLAR

## 7.1 Hangi detay hangi belgede

| # | Belge | Satır | Ne için açılır |
|---|---|---:|---|
| **01** | `01-android-icerik-envanteri.md` | 485 | RN ekran-ekran envanter (rota haritası, Terminal 4 modülü, LFA ailesi, Admin 11 modülü), servis/store/hook katmanı, asset dökümü, **19 boş dizin** (terk edilmiş MineRift istemcisi), `~/.claude/plans/` 29 kaydın tek tek dökümü, memory 113 kaydın Android taraması, kapsam muhasebesi + düzeltme defteri |
| **02** | `02-android-bug-ux-analizi.md` | 440 | RN bug/UX: 8 Kritik (K1-K8), 16 Orta, 12 Düşük, 6 renk, 7 buton, 12 UX, 7 eksik, 8 ölü yapı; **canlı emülatör turu** (24 kare, Auth yığını), ESLint gerçeği (320/71/249), **§Ö8 metodoloji hatası kaydı** |
| **03** | `03-android-fark-analizi.md` | 731 | Android perspektifinden üç-taraflı fark: ekran matrisi, API tabloları (3.1/3.2/3.3), veri modeli karşılaştırması, **§7.1 IAP SKU matrisi**, §7.2 yetki/rate-limit, **§7.3 yaş kapısı**, §7.4 abonelik iptali; A(31)/B(43)/C(22)/D(25) = **121 kalem**; **§E.3 "kırık" ortak tanımı** |
| **04** | `04-ios-icerik-envanteri.md` | 928 | **Oyunun kanonik tanımı.** iOS ekran-ekran (auth zinciri, MainTabView overlay zinciri, LFAPlayView, Terminal/Pro, Purchase), **§2.5 bileşen/tören motoru tam dökümü**, §3 teknik envanter (59 VM, 44 model, 48 servis), **§4 oyun mekanikleri (LFA/drop/forge/streak/para)**, §5 asset + ContentPacks, **§6 doktrin/plan/memory tam dökümü (25 belge + 51 plan + 116 memory)**, §7 beyin sentezi |
| **05** | `05-ios-bug-ux-analizi.md` | 455 | iOS bug/UX: 1 Kritik + 11 Orta + 17 Düşük, 8 renk başlığı, 5 buton, 5 UX, 4 eksik, 5 ölü yapı; **canlı sim turu (38 kare / 27 yüzey)**; **§10 `Doctrine/` taraması ve 3 yanlış alarmın anatomisi** |
| **06** | `06-ios-fark-analizi.md` | 533 | iOS perspektifinden fark: side-menu kapsamı, LFA/forge/retention karşılaştırması, §3 API (123 ↔ 56 benzersiz uç), §4 veri modeli sözlük çevirisi, §5 içerik/i18n, §6 platform yetenekleri; A(32)/B(21)/C(39)/D(27) = **119 kalem**; **§7 yetki+rate-limit matrisi** |
| **07** | `07-backend-icerik-envanteri.md` | 696 | **Sunucunun tam envanteri:** §2 endpoint tabloları (auth sınıflarıyla), §3 modül/worker/cron/script katmanı, **§4 veri modeli (138 model, ekonominin omurgası)**, §5 altyapı/deploy/flag, **§6 memory 113 + plan 51 kaydın TEK TEK dökümü**, §7 beyin sentezi (üç doktrin + epistemoloji + yürütme anayasası), **§8.5 ölü yüzeyin 4 sınıfı** |
| **08** | `08-backend-bug-analizi.md` | 525 | Backend bug: ~25 Kritik (K-1…K-16 + alt-modül), ~31 Orta, ~20 Düşük; §4 güvenlik, §5 ekonomi/tutarlılık, §7 ölü kod, **§8 lokal canlı test (22 uç/senaryo, 2 yeni canlı bulgu)**, §9 alt-modül derin taraması (p2p/barter/progression), §10 kapsam muhasebesi |
| **09** | `09-backend-fark-analizi.md` | 591 | **Endpoint–tüketim eşleşmesi:** A (118 eşleşme satırı), **B (31 kırık çağrı / 10 aile)**, C (~61 tüketicisiz + ~20 bilinçli + 14 erişilemez), **D (12 sözleşme uyuşmazlığı: WS, model, oyun kuralı otoritesi, taşıma katmanı, koşullu mount, SKU, TZ, yetki, analytics, hesap silme, yaş kapısı, abonelik iptali)**; §E.4b **en kritik 5 kırık sözleşme** |
| **10** | `10-pazarlama-oyuncu-bulma-plani.md` | 1178 | **Oyuncu edinme:** §1 site+mağaza teşhisi (+**§1.6 TestFlight**, **§1.7 ön-sipariş**), §2 avatar + TR↔EN kararı + "paper trading" tuzağı, §3 Google planı (politika kapısı, faz mimarisi, kelime katmanları, ASO/CPP/PPO/In-App Events, bütçe kademeleri, ASA), §4 YouTube + creator listesi + **§4.6 KVKK/İYS/GDPR**, §4B organik yüzeyler (X/TikTok/Reddit), §5 huni + **karar eşikleri**, §6 30 günlük takvim + **Plan B (ret senaryosu)** |
| **00** | *(bu belge)* | — | Çatı: oyunun tam resmi · akıtılan beynin bütünü · üç platformun durumu · fark özeti · **öncelik sırası** · doğrulama günlüğü · harita |

**Ek:** `_kurtarilan/` klasörü — kesinti sırasında kurtarılan alt-envanterler (ör. `04-ALT-bilesen-envanteri.md`, LongShortSheet maddesinde kesik; kesilen kuyruk 04 §2.5.1-2.5.5'te **kaynak koddan yeniden** yazıldı).

## 7.2 BİLİNÇLİ OLARAK YAPILMAYANLAR

| Yapılmayan | Gerekçe |
|---|---|
| **Hiçbir kod değiştirilmedi** | Üç deponun tamamı **salt-okunur** incelendi. Tek yazılan dosyalar bu 11 rapordur. `cryptohighway-kulliyat-isi.md`'nin kuralı: *"kod değiştirilmez, git işlemi yapılmaz, teslim tek seferde"* |
| **Prod'a hiçbir şey yazılmadı** | Android canlı testinde `.env` → `API_URL=https://api.cryptohighway.app` (**PROD**) tespit edildikten sonra hesap açma / form gönderme / OTP / işlem **yapılmadı**; yapılan tek ağ etkileşimleri okuma sınıfıydı (→ 02 §9). iOS turunda hiçbir form gönderilmedi, satın alma/claim/mesaj yapılmadı (→ 05 §9). Backend testi **izole lokal container'larda** koştu (5433/6380), `.env`'e dokunulmadı, uzak DB'ye hiç bağlanılmadı (→ 08 §8) |
| **Hiçbir sır rapora girmedi** | `.env` / `.env.test` / `secrets/` **değerleri** okunmadı ve yazılmadı; yalnız alan adları ve dosya varlığı. `.sim-token` içeriği hiçbir çıktıya yazılmadı |
| **Yasaklı scriptler çalıştırılmadı** | `device-deploy.sh`, `testflight.sh`, `push-verify.sh`, `asc-upload-appstore-screens.py`, mint script — **içerikleri bile çalıştırılmadı**, yalnız isim/amaç düzeyinde bakıldı |
| **Hiçbir flag açılmadı** | *"Hiçbir flag Claude tarafından açılmadı — açılış Reader'ın el-kararıdır"* (`LAUNCH_FLAGS_RUNBOOK.md:34-36`) |
| **`karne/` PNG'leri açılmadı** | 113 dosyanın **107'si `.png`**; metinsel karar yükü düşük sayıldı. ⚠ **Bu bir borçtur:** `karne/dil-basarim` klasörünün adı, O-9'un konusunda **daha önce bir tur yapıldığını** işaret ediyor ve o karne okunmadı → 05 §10'un "bir sonraki tur için en yüksek öncelikli kalan kalem"i |
| **Üç dev tasarım transkripti taranmadı** | `continue-nifty-pnueli-tasarim-{anlatim,chrome,sinyal}.md` (750+887+745 KB JSONL) — yalnız görev başlıkları + hedefli grep. Gerekçe: iOS tasarım ham kaydı; kararların kendisi ana plana soğurulmuş |
| **`docs/CryptoHighway.pdf` okunmadı** | 172 KB, ikili biçim — adı ve boyutu ölçüldü, gövdesi okunmadı ve bu **açıkça yazıldı** (`feedback_yokluk_iddiasi`: "ölçülemedi" ile "yok" ayrı yazılır) |
| **Prod DB / Redis'e erişilmedi** | Canlı durum iddialarının tamamı **kod ve kayıtlardan aktarımdır**; DB'nin gerçek hâli (ör. `fix-storeproduct-alignment.ts` prod'da koştu mu) bu raporlardan **görünmez** |
| **Hiçbir mesaj gönderilmedi / hiçbir şey yayınlanmadı** | 10 numaralı belge **yalnız plandır**; dışarı çıkacak her aksiyon (reklam, e-posta, outreach) kullanıcının onayı ve "gönder" tuşuyla olur |

## 7.3 RAPORLARIN KENDİ KAPSAM SINIRLARI (dürüst liste)

| Sınır | Nerede yazılı |
|---|---|
| **Android Main yığını canlıda gezilemedi** — test hesabı yok ve prod'a yazmak gerekirdi; Terminal/LFA/Profil/Wallet/Admin **yalnız statik** kapsandı. Güven düzeyi: Auth yığını **yüksek**, Main yığını **orta**, Admin ve `src/services/` **düşük** | 02 §10 |
| **iOS'ta dokunma otomasyonu yok** (`simctl` tap desteklemiyor, idb kurulu değil) → form doldurma, sheet içleri, coachmark ilerletme, chat moderasyon sheet'i, pull-to-refresh **canlıda doğrulanamadı**; tören kareleri (founder/packreveal/drop) yakalanamadı | 05 §9 |
| **iOS'ta ~520 view/component dosyasının gövdesi satır-satır okunmadı** — desen taramaları (598 dosyanın tamamına dokundu) + 38 ekran karesiyle kapsandı. Bileşen-içi mantık hataları ancak desen/ekran izine düştüyse yakalandı | 05 §10 |
| **Backend'de `notification` worker'ları, `clash` ve `minerift` servisleri satır-satır denetlenmedi** — yalnız desen düzeyinde. **Bu alanlar için raporda olumlu ya da olumsuz bulgu iddiası YOKTUR**; öncelikli sonraki tur adayı `clash` (photon'un kardeşi, aynı `depositFunds` kalıbını taşıma ihtimali yüksek) | 08 §10 |
| **Ödeme/abonelik uçları canlı denenmedi** (gerçek StoreKit imzası gerekir); marketplace order akışı canlı denenmedi (seed gerekir) — ikisi de statik okundu | 08 §10 |
| **Statik analizin sıfır garantisi yoktur** — çalışma zamanında string birleştirmeyle üretilen path kalmadığı iki depoda çapraz kontrol edildi, ama garanti verilemez | 09 §E.5 |
| **10 numaralı planın dış olguları zamanla değişir** (Apple/Google kuralları, kanal abone sayıları, CPI benchmark'ları) — uygulamadan önce teyit şarttır | 10 ölçüm damgası |
| **Founders listesinin büyüklüğü ve rıza durumu `[ARAŞTIRILMADI]`** — cevap gelene kadar liste bir **varlık değil, yükümlülüktür** ve bu haftanın 1 numaralı görevidir | 10 §1.3/D3 |
| **`~/.claude/plans/` dev gövdeleri örnekleme derinliğinde okundu** — ana plan (436 KB) ve canlı rapor (906 KB) tam gövde değil, imleç + BÖLÜM A + başlık ağacı düzeyinde | 07 §8.4, 04 §8.1 |

## 7.4 Kapanış

Bu külliyat üç şeyi aynı anda yapıyor: **oyunu tarif ediyor**, **beyni damıtıyor**, **kendi hatalarını kaydediyor**. Üçüncüsü olmadan ilk ikisi bir iddia olurdu.

Bugünkü tek cümlelik hüküm:

> **Ürün doktrinini kurmuş, ekonomisini yasalaştırmış ve kendi ölçüm rejimini kurumsallaştırmış durumda; kırılgan olan yer ürün değil, ürünün ÇEVRESİ — iadenin geri alınmayan ödülü, silinmeyen hesap, uyumsuz mağaza listelemesi ve bir istemcinin bir önceki API neslinde donmuş olması.**

Ve külliyatın kendi ölçüsüyle söylenirse: sayılar sınıflandırıldı (ham ≠ canlı), yokluk iddiaları yöntemiyle kanıtlandı, bir gövdenin VARLIĞI ile ÇALIŞIRLIĞI ayrı sütunlara alındı, ve **her geri çekilen iddia silinmek yerine gerekçesiyle bırakıldı** — çünkü hangi iddianın neden düştüğü, hangi iddianın ayakta kaldığı kadar bilgidir.

*— Çatı belgesi sonu. Hiçbir kaynak dosya değiştirilmedi; yazılan tek dosya budur.*
</content>
</invoke>
