---
name: session-2026-08-03-doctrine-and-truth
description: "3 Ağustos 2026 — doktrin kazısı, TME ölçü katmanı, ZERO LAW, para dürüstlüğü, LONG/SHORT tersliği ve likidasyon tek karar noktası"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-04T14:09:59.503Z
---

**Doktrin (repo'da versiyonlu):** `CryptoHighwayIOS/Doctrine/TRUE_MIND_EDUCATION.md`
— The Reader'ın zihninin yedi turluk kazısı. 6 kural (1: it is going to hurt
more / track the pain · 2: SIFIR YOK, en fazla borç yazılır · 3: memnun olmak
zorundalar, memnuniyet hareketle beyan edilir · 4 aday: iyi hissetme, gurur duy
· 5 aday: "nasıl vazgeçmem?" + ölümün bilinçli çağrısı · 6: SAYMA YOK, görsel
ölçeklendirme). Protokol (2×/gün + cuma 3×, seans başına +1, 9 seans × 12,5 dk,
duruş = pozisyon), acının rotası, LFA(ItemTerminal(CryptoMarket)) iç içe geçmesi.
Yan belgeler: TME_STREAK_DESIGN_V1..V5 + 6 tur denetim kararı,
TRUE_POWER_CHAIN_NESTING.md, LONG_SHORT_INVERSION.md, EXTRACTION_LOG.md.
Pazarlama: repo kökünde `STRATEGIC_BRIEF.md` (837 satır, prod'a karşı doğrulandı).

**Backend LANDED (karanlık, prod'a DEPLOY EDİLMEDİ):** *(2026-09-04: artık `main`'de ve canlı sunucuda — `642bcc2`/`308c3ba` ⊂ deploy `6ef444f`; 'karanlık/deploy edilmedi' notu tarihçe. Canlıda TP/SL hiç kullanılmadı: 0/673 — kanıt `fazlar/kanit/20-1-tpsl-longshort-bayat-2026-09-04.txt`.)*
- TME ölçü katmanı: 3 model + servis + kablo (Omegatsu / Terminal al-sat /
  pozisyon kapanışı; likidasyon ve sinyal kapanışı SAYILMAZ; toplu kapanış tek
  karar) + roll cron + Mind League leaderboard. `TME_ENABLED` kapalı doğar.
  244 test. DURUŞ bilerek YOK — 6 turda ölçümü kapatılamadı (çiftlik maliyeti
  günde 5 dokunuşa kadar indi; "yalan ölçüm hiç ölçmemekten kötüdür").
- Side semantiği: teldeki `side` DONDURULDU, doğru anlam additive `direction`
  alanında; emrin sözlüğü `Deployment.sideSemantics` ile kalıcı işaretli;
  LIMIT dolum kuralı ona bağlı. Dört istemci/sunucu kombinasyonu da çalışır.
- Likidasyon TEK karar noktası: eşik 1.0'da birleşti (kimse bugünkünden erken
  likide olmaz), üç yol da `isPastLiquidationThreshold`'dan geçer, watcher
  boot'unda gözlem penceresi (`LIQUIDATION_OBSERVE_ONLY_MS=120000`).

**iOS LANDED (build 224 telefonda):** ZERO LAW (36 dosya — hiçbir efor sayacı 0
basmaz; `ZeroLaw.swift` tek geçit; para yüzeyleri HARİÇ), para yüzeyi sayı
hijyeni (zarar artık olduğundan küçük görünmüyor; `TrueScale.swift`), side
semantiğinin istemci yarısı, 4 vitrin + İşlev Kapanışı.

**DEPLOY ÖNCESİ ZORUNLU ADIM:** `npx tsx scripts/audit-underwater-positions.ts`
— decimalize düzeltmesi açılınca bugüne dek hiç kontrol görmemiş sualtı
pozisyonları topluca likide olur. Script salt-okunur, canlı likidasyonun
okuduğu kanalı dinler, fiyatsız pozisyonu ASLA "sağlıklı" saymaz, kapsama
düşükse hata koduyla çıkar. Deploy sırası: `build → migrate deploy →
prisma generate → pm2 restart` (generate atlanırsa client yeni kolonu bilmez).

**4 Ağustos eklemeleri (aynı oturumun devamı):**
- **TP/SL gerçekten çalışıyor** (backend motoru + iOS bandı; geçerli aralık
  ekranda, dolum fiyatının tetikleyen tick olduğu yazılı; emir tarafındaki ikiz
  yalan sheet kapatıldı). **Harvest çift-ödeme deliği** kapandı (`settledP1x`).
- **EKONOMİ AÇIĞI: takas iadesi ITEM BASIYORDU.** Quote-item rezervasyonu her
  yolda SOFT (quantity düşmüyor) ama dolum sonrası iade quantity'yi ARTIRIYORDU
  ⇒ yüksek limitli ITEM-quote BUY döngüsüyle sınırsız arz üretilebiliyordu.
  İki yerde (matching.engine + worker) kaldırıldı; doğruluğun kanıtı iptal
  yolunun zaten item'a dokunmaması.
- **GİRİŞ ZİNCİRİ vitrini** landed — ve içinde kayıt hunisini kıran regresyon
  yakalandı: 'Later' boş avatarUrl gönderiyordu, sunucu `z.string().url()` ⇒
  400 ⇒ her yeni kayıt ölecekti. Ayrıca App Store'a gidecek yalan cümle
  ("Nothing is bought that isn't earned" — oyunda gerçek IAP var) durduruldu.
- **ZİNCİR GÖRÜNÜR**: başlık `LFA(TERMINAL(MARKET))` (ok değil parantez —
  güzergâh değil kapsama); MarketProvenanceLine gücün nereden geldiğini üç
  imzayla okuyor ve yükseltme bedelini EKSİKSİZ sayıyor (GOLD + P1X + KOPYA +
  MASTER kapısı + şansın <%100 olduğu seviyelerde RISKS).
- **P1X'İN KENDİ SEMBOLÜ**: ortasından dikey çizgi geçen X. Kural:
  **dolar işareti gördüğün yerde GERÇEK para vardır, başka hiçbir yerde yoktur.**
  Render varsayılmadı, simülatörde 8→110pt gözle doğrulandı. Kutlama ekranı da
  düzeltildi (birim P1X, kısaltma kalktı; DNA'ya dokunulmadı).
- **REGRESYON AĞI**: 9 paket 114 gündür ölüydü; ölü suite 0, koruyan test oranı
  %71→%83. `npm test` hiç çıkmıyordu (teardown'da iki ölü kuyruk yolu, 5 canlı
  Redis soketi) — artık 42sn'de kendi çıkıyor. Test kodu üç yerde birden tip
  denetimsizdi. Tautolojik test bulundu (kilit tamamen sökülse bile yeşildi).
  İKİ PARA İNVARYANTI pinsizdi (taker tavanı, kayma sınırı) — çivilendi.
- Cihazda **build 226**.

**Why:** Bu oturumda bulunan hataların HEPSİ ÖNCEDEN VARDI ve hiçbiri
görünmüyordu: prod'da iki farklı likidasyon eşiği, pub/sub yolundan gelen
pozisyonların PnL'inin hiç hesaplanmaması, operatör aracının uydurma fiyatla
(BTC=50000 fallback) likide edebilmesi, "LONG"un düşüşten kazanması, zararın
yuvarlamayla küçük gösterilmesi, takas iadesinin item basması, kayıt hunisini
kıracak regresyon. Adversaryal ret turları bunları kod canlıya gitmeden yakaladı.

**PAHALI DERS (tekrarlanamaz):** Paralel ajan çalışırken `git add -A` kullandım;
o an test-onarımı ajanı kasıtlı bir mutasyon yerleştirmişti ve commit aradaki
anı yakaladı ⇒ HEAD'e `if (false as boolean)` girdi ve **likidasyon tamamen
kapandı**. Push'lanmıştı. Prod etkilenmedi çünkü deploy yok. Kural: paralel
ajan varken `git add -A` YASAK; dosya dosya eklenir, staged diff gözle okunur,
ve mutasyon turlarında iş sonunda `git diff -- src/` boş olduğu DOĞRULANIR.

**How to apply:** Denetim raporlarına GÜVENME, iddiayı kendin doğrula — bu
oturumda bir sorgucu iddiası ("Close Long ters kovayı kapatıyor") YANLIŞ çıktı
ve düzeltilseydi gerçek bir bug üretecekti. Deploy kararları kullanıcıya
aittir; kod land edilir, prod'a gönderim onunla. İlgili:
[[sinav-cekme-doktrini]], [[tme-training-protocol]], [[reader-interrogation-discipline]],
[[project-vitrin-waves-2026-07-31]].
