# THE OUTBOUND (SEFER) — İÇERİK PAKETİ (2026-09-10 · indeks 21.6 · tür: yeni-sistem)

> **İlke:** oynanmayan varlık ekonomiye katkı üretir — ama ancak sahadan
> **ÇEKİLEREK**: her yerleştirme aktif güçten gerçek bir feragat, karşılığı saat
> başına akan ve KADEME KADEME yükselen bir orandır.
>
> **Mantra (EN kanonik, [K]):** *It only pays while it is gone.*
> **Bedel mantrası [K]:** *A thing you can spare was never a cost.*
> **Kalibrasyon mantrası [K]:** *The counter does not answer to gold. It answers to chains.*

**Tek gerçek kaynak (metin + sayı):** sunucu `src/features/sefer/sefer.icerik.ts` · kural `sefer.hesap.ts`
(ikisi de `48b44e5` ile inmiş; nöbet `tests/sefer/sefer-hatti.test.ts` 39/39 — 2026-09-10 bu makinede yeniden koşuldu)
**iOS aynası:** `ContentPacks/sefer/sefer-icerik.json` (ayna + hareket + UX sözleşmesi)
**Bekleyen dizeler:** `ContentPacks/sefer/Sefer.{en,tr}.strings.pending`
**Saf çekirdek:** `CryptoHighway/Components/LFAGame/Sefer/SeferCekirdegi.swift` (yalnız Foundation) · sınav `tools/sefer/sefer_cekirdek_sinav.swift`
**Nöbet:** `tools/numbers/sefer_icerik_guard.py` (13 yasa + vakum; her koşumda çekirdeği DERLER ve KOŞTURUR, 2 sn)
**Mutasyon:** `tools/numbers/sefer_mutasyon.py` → `karne/sefer/mutasyon-2026-09-11.txt` + kalıcı `ContentPacks/sefer/mutasyon-karnesi-2026-09-11.txt` (19 mutasyon kırmızı · 3 kontrol yeşil · 22/22 — komşu-nöbet yaması SONRASI kanonik koşum; `…-2026-09-10.txt` yama öncesi koşum, tarihli kanıt olarak duruyor)

**DURUM: `PARK-UC`** — içerik · hareket · UX · nöbet · mutasyon ÜRETİLDİ; yüzey `null`.
Sebep aşağıda (§7): sunucu **ucu** yok (rota · tablo · equip kilidi). Uç yokken ekrana
bağlamak ölü varıştır; nöbet Y5 bunu ölçer ve mühürler.

---

## 0 · NEREDEN BAŞLADIM — ölçüm, varsayım değil

İ1 çaprazının `konuslandirma` fiili **KISMEN**: *"dönüşünde hasadını al"* yarısı canlı
(LFALaserView CLAIM · `tycoon.service.ts` 12 saat tavan · saatte 1.500.000), *"gönder"*
yarısı **yok**. Daha ağır yara: hasat **kazanımdan kopuk** — `tycoon.service.ts` tek girdi
kullanıyor (geçen süre), kuşanılan hiçbir şey çıktıya girmiyor. *"Oynanmayan varlık
ekonomiye katkı üretir"* faydasının bizdeki karşılığı **%0**.

| ne | nerede | ölçüm |
|---|---|---|
| pasif hasat (DONUK) | `tycoon.service.ts` | `MAX_OFFLINE_HOURS = 12` · `P1X_PER_HOUR = 1_500_000` · `hesaplaBirikim` tek kaynak · başlığı *"buraya yeni bir kural eklenmez"* diyor |
| pasif yüzey | `LFALaserView.swift` (297 satır) | hero + tek harvest kartı + `equipFooter` (MANAGE EQUIPMENT köprüsü) |
| süreli sefer hattı | `src/features/{lfa,quest,season,mission}` | `expedition\|sortie\|\bsefer\b` → 1 isabet, o da deyim (`rift.config.ts` "bu sefer") — **YOK** |
| bedelin gerçekliği | `lfa.service.ts#getEquippedItemEffects` | kuşanılan parça `comboDamageBonus · mugetsuMultiplier · phaseMultiplierBonus · p1xBonusPercent` verir ⇒ çekmek ölçülebilir güç kaybıdır |
| kazanıldı/satın alındı kafesi | `kazanim.ts#kazanilmisMi` (`EARNED_*`) + `kazanim.db.ts` tek SQL cümlesi | ZATEN mühürlü — yeni kafes icat edilmedi, çağrıldı |

⚠ Adayın *"kuşanılan hiçbir şey çıktıya girmiyor"* cümlesi yalnız **pasif hasat** için
doğru; LFA'nın kendisi için YANLIŞ (yukarıdaki dört stat). Feragat gerçek olduğu için
mekanik ayakta.

---

## 1 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` — Dojo tesis sahnesi (IMG_3411-3416),
Team Bounty (IMG_3460), Speed-Up Items sekmesi (IMG_3241), Mastery/VIP tavan ekleri
(IMG_3280-3283), Idle Gains (IMG_3249/3250). Görsellere bakılmadı, analiz okundu.

| kod | referansta ne var | almadık, çünkü |
|---|---|---|
| `SURE_SATISI` | Süre kısaltan jetonlar AYRI bir mağaza sekmesi (IMG_3241); tesis yükseltmesi `04:00:00` bekletir | *Erteleme kolaylığı satılamaz* (streak-freeze / telafi jetonu yasağıyla AYNI madde). Bizde mekanikte **ZAMAN yok**: kalibrasyon bir SAYAÇTIR, sayacı yalnız zincir doldurur |
| `HEMEN_BITIR` | "Hemen bitir" paketi bekleyişi parayla kapatır | Bedeli kaldırmak kararı da kaldırır; bedelsiz konuşlandırma sahte kıtlıktır |
| `EK_SLOT_SATISI` | Ek görev/işçi slotu satın alınır (Bounties 8/20) | Paralel kapasite satmak kazanılmamış hızı satmaktır; üç slot seri / sıralama / zincir ile açılır |
| `TAVAN_SATISI` | "Idle reward hours: +72" (IMG_3280-3283) — yokluk ürünleştirilir | `MAX_OFFLINE_HOURS = 12` sabit kalır. Tavanı satmak yokluğu satmaktır — ORAN kazanımla yükselir, tavan yükselmez |
| `KAYBEDIYORSUN_DILI` | Dolan tavan geri sayan kırmızı uyarıyla "kaybediyorsun" der | `tycoon.service.ts`'in kendi kararı: *"capped bir ACİLİYET KALDIRACI DEĞİLDİR"*. Tavan dürüstçe yazılır, baskı üretilmez |
| `IP_ADLARI` | Tesis adları, izometrik üs sahnesi, Resident/Mercenary/Target sekmeleri | Özel ad · ikonografi · sahne ASLA taşınmaz. Dilimiz: odak · sabır · zincir · eşik · döngünün ortası |
| `KIRMIZI_ROZET` | Kum saatinde daima yanan kırmızı ünlem = "biriken ödül hazır" (IMG_3243/3247/3248) | Daima yanan kırmızı nokta üretilmiş kıtlıktır. Dönüş bir OLAYDIR (kart), bir rozet değil |
| `CANLI_SAYAC` | Modal açıkken bile saniyede tıklayan "Idle Time 43:01:17" (IMG_3249→3250 4 sn ilerler) | Saniyede yeniden çizen sayaç hem geri sayım (aciliyet) hem ölçülmemiş kare maliyeti. Bizde MUTLAK dönüş saati bir kez yazılır: **BACK AT 21:40** |

Alınan tek şey **mekanizma**: *sahadan çekilen birim orana dönüşür.* Nöbet Y7 referans IP
sözlüğünü (punching bag · rowing machine · wine barrel · resident · mercenary · …) görünen
metinde 0 isabet olarak sınar; Y12 sekiz kalemin gerekçe taşıdığını sınar.

---

## 2 · ① İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### 2.1 Adlar

| ne | EN kanonik | TR | kanal | nerede yaşar |
|---|---|---|---|---|
| sistem | **THE OUTBOUND** | SEFER | — | `SEFER_KIMLIK` · `sefer.title` |
| eylem | **SEND IT OUT** | SEFERE YOLLA | LFA_DROP | `sefer.send` |
| bedel başlığı | **WHAT YOU GIVE UP** | GÖZDEN ÇIKARDIĞIN | LFA_DROP | `sefer.cost.header` |
| dönüş olayı | **RETURNED** | SEFERDEN DÖNDÜ | LFA_DROP | `sefer.returned.title` (achievement host başlığı) |
| tahsil | **TAKE WHAT IT PAID** | ÖDEDİĞİNİ AL | LFA_DROP | `sefer.claim` |
| mutlak saat | **BACK AT** | DÖNÜŞ | STREAK | `sefer.backAt` — geri sayım DEĞİL |
| yokluk çipi | **OUT** | SEFERDE | LFA_DROP | `sefer.slot.away` — bedel gözle sabit |
| kalibrasyon | **CALIBRATION** | KALİBRASYON | ZINCIR | `sefer.calibration.title` |

Neden "Deployment / Dispatch / Mission / Order" değil: dördü de bu depoda BAŞKA bir şeyin
adı (kaldıraçlı emir · sinyal · tarikat) — tek mekaniğe iki ad, iki mekanik gibi okunur.

### 2.2 Üç yol — süre bir ürün değil bir KAZANIMDIR (kanal: STREAK)

| kod | EN | TR | saat | açan seri günü | lore (EN) |
|---|---|---|---|---|---|
| `YAKIN_YOL` | NEAR ROAD | YAKIN YOL | 4 | 1 | *Four hours without it. Long enough to feel the hand go light.* |
| `UZUN_YOL` | LONG ROAD | UZUN YOL | 8 | 3 | *Eight hours. You will finish a session missing it, and still finish.* |
| `UZAK_YOL` | FAR ROAD | UZAK YOL | 12 | 7 | *Twelve hours — the whole ceiling. Nothing you own covers the gap.* |

12 saat = `MAX_OFFLINE_HOURS` (bilerek eşit; hat tavanı BÜYÜTMEZ). Kilitli yol "LOCKED"
demez, mesafesini söyler: `sefer.road.opens` *"Opens on day %d of the chain."*
Üç lore da kaybın gerçek olduğunu söyler — sakinleştirme dili yok (nöbet Y7).

### 2.3 Kalibrasyon — bir SAYAÇ, bir zamanlayıcı DEĞİL (kanal: ZINCIR)

| kod | EN | TR | saatlik taban P1X | bedel P1X | zincir hedefi | ≈ kesintisiz odak |
|---|---|---|---|---|---|---|
| `KALIBRASYON_0` | UNCALIBRATED | KALİBRASYONSUZ | 250.000 | 0 | 0 | — |
| `KALIBRASYON_1` | THE FIRST THRESHOLD | İLK EŞİK | 320.000 | 25.000.000 | 50 | ~3 dk |
| `KALIBRASYON_2` | THE MIDDLE OF THE LOOP | DÖNGÜNÜN ORTASI | 400.000 | 120.000.000 | 150 | ~9 dk |
| `KALIBRASYON_3` | THE LONG PATIENCE | UZUN SABIR | 500.000 | 500.000.000 | 400 | ~24 dk |

Lore (EN): K1 *"Fifty chains and the money you already earned. Gold buys none of it."* ·
K2 *"The middle is where the counter stops moving on its own."* · K3 *"Four hundred chains.
The rate stops here; the proof does not."* Zincir ölçüsü deponun kendisinden
(`daily-challenge.config.ts`: 50 zincir ≈ 3 dk). Bedel P1X'tir (emek parası — *P1X
satılmaz*), GOLD değil; sayacı GOLD, nakit ve beklemek KISALTMAZ
(`sefer.hesap.ts#sayaciIlerletirMi` tek `true` dalı ZINCIR — sunucu S3).
Taban pasifin altıda birinden başlar (250k vs 1,5M) ve kazanımla ikiye katlanır: sefer
pasifin YERİNE geçmez, ÜSTÜNE gelir.

### 2.4 Üç slot — hiçbiri satılmaz

| kod | EN | TR | açılış | kanal |
|---|---|---|---|---|
| `SLOT_1` | FIRST SLOT | BİRİNCİ SLOT | *Open on your first day of the chain.* | STREAK |
| `SLOT_2` | SECOND SLOT | İKİNCİ SLOT | *Open once the daily board has paid you — rank 25 or better.* | EARNED_RANK |
| `SLOT_3` | THIRD SLOT | ÜÇÜNCÜ SLOT | *Open at the middle of the loop.* (KALIBRASYON_2) | ZINCIR |

### 2.5 Getiri formülü — üç KAZANILMIŞ girdi, üçü de ekranda RAKAMLA

```
toplam = floor( taban(kalibrasyon) × saat × kademeYuz × seriYuz × siralamaYuz / 10⁶ )
```
Çarpanlar yüz tabanlı tam sayı (tek yuvarlama yasası — sunucu S6): kademe STANDARD 100 ·
PARAGON 200 · ANCIENT 300 · PRIMAL 500 (eşikler 10/1010/11010 = `refinement.service.ts`,
S4b değerle bağlı) · seri gün×10+100, tavan 300 (20. gün) · sıralama 1→300 · 2-3→250 ·
4-10→200 · 11-25→150 · 26-100→110 · sırasız 100 (dilimler `REWARD_TABLE` ile aynı kesikler;
sırasızlık ceza değil taban).

Örnekler (`tools/sefer/ornek.ts` koşumundan, elle değil — nöbet Y13 yeniden hesaplar):

| durum | taban | kademe | seri | sıra | TOPLAM |
|---|---|---|---|---|---|
| 1. gün · Standard · sırasız · K0 · 4h | 250.000 | ×1,00 | ×1,10 | ×1,00 | **1.100.000** |
| 7. gün · Paragon · 25. sıra · K0 · 12h | 250.000 | ×2,00 | ×1,70 | ×1,50 | **15.300.000** |
| 20. gün · Ancient · 4. sıra · K1 · 12h | 320.000 | ×3,00 | ×3,00 | ×2,00 | **69.120.000** |
| TAVAN · Primal · 1. sıra · K3 · 12h | 500.000 | ×5,00 | ×3,00 | ×3,00 | **270.000.000** |

12 saat pasif hasat = 18.000.000 (DEĞİŞMEDİ). Sefer tavanı pasifin 15 katı — yalnız üç
kanıtı birden taşıyana. Sunucu S9: *"en yüksek getiri bile 12 saatlik pasifin 15 katını aşmaz."*

### 2.6 Yüzey metinleri (iOS ekleri — sunucuda karşılığı yok, `yuzey_metinleri_ios`)

`sefer.reject.bought` *Bought gear does not go out. Only what you won.* ·
`sefer.reject.unknown` *Its origin is not on record. The road takes only what you won.* (UNKNOWN/nil FAIL-CLOSED — kanıt uydurulmaz, sebep gizlenmez) ·
`sefer.empty` *Nothing to send out yet. The road takes only what you won — a relic dropped in LFA, or one the daily board paid you.* ·
`sefer.returned.body` *%d hours without it. This is what the absence paid.* ·
`sefer.calibration.goldReject` *Gold does not move this counter. Chains do.* ·
`sefer.calibration.rungUp` *The rate stands at %@ P1X per hour now.* ·
VoiceOver: `sefer.a11y.send` *Send it out. It leaves your loadout until it returns.* · `sefer.a11y.slot.away` *On the road. Back at %@.* · `sefer.a11y.returned` *Returned. %@ P1X from tier, streak and rank.*

Toplam **48 anahtar × 2 dil = 96 dize**; üç [K] damgası TR'de de EN kalır (nöbet Y9).

---

## 3 · KAZANIM KANALI — beşi de bugün CANLI ve BAYRAKSIZ (nöbet Y2 rolle sınar)

| kanal | ne verir | kanıt (sembol) |
|---|---|---|
| **LFA_DROP** | GİRİŞ BİLETİ: kuşanılabilir relic (`EARNED_DROP`) | `lfa.socket.ts` → `resolveDrop(userId, …)` her Omegatsu'da · `lfa.drop.ts#resolveDrop` · `app.use('/lfa')` bayraksız |
| **EARNED_RANK** | GİRİŞ BİLETİ + SLOT_2 + sıralama çarpanı | `run-worker.ts` → `startLFALeaderboardRewardWorker()` · worker `acquisition: 'EARNED_RANK'` (1-25 kuşanılabilir; 26-100 yalnız tüketilen) |
| **STREAK** | yol açılışı (1→4h · 3→8h · 7→12h) + seri çarpanı + SLOT_1 | `lfa.socket.ts` → `recordActivity(` · `mission.progress.service.ts#currentStreak` |
| **QUANTUM_REFORGE** | kademe çarpanı (%100 garantili yükseltme) | `refinement.service.ts#refineItem` · `app.use('/refinement')` |
| **ZINCIR** | kalibrasyon sayacı + SLOT_3 | `schema.prisma` `longestChainCount Int` · `daily-challenge.config.ts` ölçüsü |

Karanlık sistemlerin (SEASON · VIP · EVENTS · FIGHTARENA · CLASH · QUESTS — hepsi
`PHASE_FLAG_SEED`'de kapalı doğuyor) HİÇBİRİNE yaslanmıyor; nöbet Y1 bu adları kanal olarak
yasaklar, Y2 faz tohumunda kanalı kapatan anahtar olmadığını TAM adla sınar
(`REFORGE_TRIAL_ENABLED` ve `STREAK_MILESTONES_ENABLED` başka şeylerdir — alt-dize eşleşmesi
yanlış alarm olurdu).

**Satın alınan parça sefere GİREMEZ:** `sefer.hesap.ts#seferEUygunMu` → `kazanilmisMi`
(sunucu S2) · iOS ön-eleme `SeferGonderimKapisi.uygunMu` `hasPrefix("EARNED_")` (Y4 aynı
harf, Y8 çalışan sınav: `return true` mutasyonu regex'i geçer, sınavı geçemez — MA8 kanıtı).

### Kazanım eğrisi — sabitlerden, oyuncu davranışından DEĞİL

- **RAY A · sıralama — 1. GÜN.** Günlük tabloda 1-25 kuşanılabilir parça + `EARNED_RANK`.
  Eşik **25**, 100 değil.
- **RAY B · drop — MEDYAN ~6-11 GÜN.** Kuşanılabilir tier toplamı %0,11079
  (`BASE_DROP_RATES`) × combo 1.000'de ×1,1 ⇒ %0,1219/zincir; 100 zincir/gün → medyan ≈ 5,7
  gün; 50 zincir/gün → ≈ 11,4 gün; combo 100.000'de ~1 gün.
- Dürüstlük: gerçek kohort yok (`daily-challenge.config.ts`: *"Gerçek kalibrasyon verisi
  ilk kohortla gelir"*). Emin olduğum mekanizma ve aritmetik; emin olmadığım günlük zincir
  hacmi — 50-100 aralığıyla yönetiliyor çünkü oyunun kendi günlük hedefi o.
- **Tasarım sonucu:** hat 1. günde açılmaz, ~6. günde açılır (ilk 25'e girilirse 1. gün).
  Kusur değil kapı: kazanılmamış oyuncunun gözden çıkaracak parçası yoktur.

---

## 4 · ② HAREKET / EFEKT — sekiz an, hepsi sözleşmeli (nöbet Y10)

Kare bütçesi dayanağı: `karne/perf-taban-2026-08-22/OLCUM.md` — build 360 · iPhone Air ·
tab.main min 107-113 fps · hitch ORT 13-16 ms/s: **TABAN KIRMIZI.** Deponun hükmü: efektler
yalnız cihazda ÖNCE/SONRA ile iner. Bu hattın **sürekli maliyeti analitik olarak 0 ms** —
per-frame iş yok (Timer yok · TimelineView yok · repeatForever yok · saniyede tıklayan sayaç
bilerek ALINMADI). Ölçülmemiş maliyet EKLENMEZ ⇒ üç tek-atış geçiş **PARK-OLCUM**.

| an | token | travel | Reduce Motion hâli | yaşam döngüsü | kare bütçesi | durum |
|---|---|---|---|---|---|---|
| ekran girişi | yok | — | aynı (sistem push) | yok | 0 | URETILDI |
| yol seçimi (4/8/12h) | `RDLMotion.state` | hayır | aynen — yalnız renk/opaklık | 140 ms tek-atış; dokunuşla başlar | 0 sürekli · ≤140 ms tek-atış | **PARK-OLCUM** |
| gönderim (SEND IT OUT) | `RDLMotion.panel` | evet | `honest(.panel)` → 120 ms çapraz; çip yol almaz, durum satırı görünür (boşluk değil) | 340 ms tek-atış; sunucu "gönderildi" cevabıyla başlar, spring oturunca biter | 0 sürekli · ≤340 ms | **PARK-OLCUM** |
| seferde slot | yok | — | aynı | STATİK metin: `OUT` + `BACK AT 21:40`; yeniden çizim yalnız sunucu okumasıyla (açılış/foreground) | 0 | URETILDI |
| dönüş kartı (RETURNED) | `host:AchievementCelebrationHost` | evet | host'un kendi davranışı (DOKUNULMAZ tören mührü) | host: `isMilestone=false` · dwell 3.5 s · tek bekleyen payload · `quietForAutoPresent` | yeni maliyet sınıfı yok | URETILDI |
| P1X kredisi | `host:BalanceDeltaWatcher→RealizePop` | evet | RealizePop DNA'sı | ZATEN VAR: cüzdan artışında kanonik pop; sefer KENDİ pop'unu POST ETMEZ (çift-pop kusur sınıfı) | yeni maliyet yok | URETILDI |
| kalibrasyon sayacı | `RDLMotion.reveal` | hayır | aynen — yalnız opaklık | 220 ms tek-atış, sunucu okumasıyla bir kez; dolum çubuğu YOK | 0 sürekli · ≤220 ms | **PARK-OLCUM** |
| kalibrasyon basamağı | `host:AchievementCelebrationHost` | evet | host'un kendi davranışı | host · tek payload | yeni maliyet sınıfı yok | URETILDI |

Kutlama grameri: PnLCelebrationOverlay DNA'sının achievement kolu. Payload:
`AchievementUnlockPayload(id: "sefer-<id>", title: RETURNED, description: "TIER ×2.00 ·
STREAK ×1.70 · RANK ×1.50", categoryColor: Color.brandCyanHex (çekirdek yalnız TOKEN taşır:
`mekanikAksanToken = "brandCyan"` — mekanik aksan, ALTIN DEĞİL, kart bir kanıt rozeti
değildir; hex Color.swift kanonundan, kanon_hex_guard), icon: arrow.uturn.backward.circle.fill,
headerLabel: THE OUTBOUND, isMilestone: false)`. İzole ses YOK (host'un kendi sesi). Ekran
girişi başına ceremony 0.
Tap zone: **SIFIR TEMAS** — `LFAMultiTouchSurface`'a jest eklenmez (iki revert emsali; Y6
klasörde `.gesture( · onTapGesture · DragGesture` yasağı).

`SeferCekirdegi.swift` bilerek tek animasyon satırı taşımaz: hareket sözleşmesi JSON'da,
uygulaması bağlama turunda `RDLMotion.akici(...)`/`honest(...)` ile — doğrudan
`withAnimation(.easeInOut(duration: N))` Y6/Y10'da yasak (MA10 kanıtı).

---

## 5 · ③ UX — yüzey, dokunuş, boş durum, erişilebilirlik

**Yüzey (bağlama turunda):** `LFALaserView` → `equipFooter`'ın ALTINA ikinci bir köprü
satırı `THE OUTBOUND →` → `router.pushSefer()` (yeni rota) → `SeferView` (üç slot · yol
seçici · kalibrasyon sayacı · sonuç bloğu). Pasif yüzey (hero · harvest kartı · CLAIM)
DOKUNULMAZ; sefer ayrı bir itilen ekrandır — aynı kartın içine ikinci oran koymak iki oranı
tek mekanik gibi okutur.

**Dokunuş:** kökten 6 (Side Navigator → LFA Laser → THE OUTBOUND → boş slot → parça → yol +
SEND IT OUT) · yüzeyden 4.

**Seçim akışı:** ① boş slota dokun (≥44pt, VoiceOver DÜĞME: slot adı + açılış şartı) → ②
parça listesi: `EARNED_*` parçalar önce, **PROVEN** mührü (`UnvanMuhruKapsulu` aynen);
satın alınmış / kökeni bilinmeyen parçalar listede KALIR ama devre dışıdır ve satırında ret
cümlesi yazar — gizlenmez → ③ yol seçici 4h/8h/12h; kilitli yol ŞARTINI yazar ("LOCKED"
yok) → ④ **WHAT YOU GIVE UP** bloğu: parçanın kuşanılı stat satırları
(`LFAItemEquipSection`'ın gösterdiği aynı sayılar — okunur, hesaplanmaz) → ⑤ **SEND IT
OUT** (≥44pt, VoiceOver ipucu bedeli SESLE söyler) → sunucu; cevap gelene kadar devre dışı.

**Seferde:** slot = parça silüeti + `OUT` çipi + `BACK AT 21:40` (mutlak saat, cihaz saat
dilimi; başka gün ise kısa tarih + saat — `SeferDonusSaati.etiket`). LFA kurulum slotu boş
görünür — bedel gözle sabit. **İptal YOK**: erken geri çağırmak erteleme kolaylığının
ikizidir (nöbet Y11).

**Dönüş:** açılış/foreground'da sunucu "döndü" derse RETURNED kartı (achievement host) →
sonuç bloğu (`LFALaserView.resultBlock` grameri): `BASE RATE 320,000 P1X / HOUR · 12h ·
TIER ×2.00 · STREAK ×1.70 · RANK ×1.50 → +69,120,000 P1X`. Kırılım toplamı yeniden
üretmiyorsa yalnız TOPLAM basılır, kırılım basılmaz — uydurma sayı ekrana çıkmaz
(`SeferKirilimDogrulama.sunum`, sınavda 1 P1X şişik toplam TUTARSIZ). **TAKE WHAT IT PAID**
→ tahsil → cüzdan yeniler → BalanceDeltaWatcher `+N P1X · EARNED` pop'u (yeni pop kodu YOK).

**Kalibrasyon:** basamak listesi; ulaşılan basamak mekanik aksan (brandCyan), tepe K3
**brandGold** (set merdiveni emsali: altın YALNIZ tepede); sonraki basamak şartıyla görünür
(bedel P1X + hedef zincir). **PUT IN %@ P1X** → sayaç `0 / 50 chains`. GOLD ile hızlandırma
YÜZEYİ YOK — düğme yok, sheet yok, SKU yok; `goldReject` cümlesi bir engelin cevabı değil
bilgi satırıdır.

**Boş durum:** *"Nothing to send out yet. The road takes only what you won — a relic dropped
in LFA, or one the daily board paid you."* + **ENTER LFA** → `router.pushLFAPlay()`
(ilerleten aksiyon). "Kilitli" değil, "satın al" değil — elin boş, yol açık.

**Kazanılan ≠ satın alınan (somut token):** kanıt rozeti `brandGold` (FFD700) +
`checkmark.seal.fill` + **PROVEN** (`UnvanMuhruDili.kazanilmisDolgu/kazanilmisGlif/damga`) ·
nötr `brandMuted` (94A3B8) çizgi, dolgu YOK, glif YOK · mekanik aksan `brandCyan` (2DD4A8)
açık yol / aktif slot / sayılar · kademe renkleri `TierDisplayInfo` (ikinci merdiven
ÇİZİLMEZ). Bu sistemde `satin-alinan` edinimi YOKTUR — satılan kalem olmadığı için satın
alınan görsel dil de yoktur; brandGold yalnız `edinim=kazanilan`de (Y4, MA4/MA4b).

**Erişilebilirlik:** yedi dokunuş hedefinin yedisi ≥44pt ve VoiceOver'a DÜĞME der; kart
arka planı `.accessibilityAction(.escape)`; sayılar `.monospacedDigit()`; kazanılmış = renk
+ şekil + kelime (renk körü oyuncu şekli ve kelimeyi görür); mühürsüz hâl VoiceOver'a
"mühürsüz" DEMEZ (UnvanMuhru sessizlik paritesi). **Sahte aciliyet YOK:** geri sayım yok,
"son şans" yok, kırmızı nokta yok, tavan dolunca "kaybediyorsun" yok.

---

## 6 · ④ NÖBET — `tools/numbers/sefer_icerik_guard.py` (13 yasa + vakum)

| yasa | adı | ne çiviler |
|---|---|---|
| **Y1** | KANALSIZ İÇERİK YOK | 23 kalemin her biri kapalı kümeden BİR kanal; küme sunucu `CANLI_KANALLAR` ile birebir; karanlık ad kanal olamaz |
| **Y2** | KANAL CANLI | beş kanal sunucuda ROLÜYLE (çağrı · montaj · tanım), yorumlar ayıklanmış; faz tohumunda kanalı kapatan TAM ad yok; sunucu yoksa KIRMIZI |
| **Y3** | AYNA ≡ SUNUCU (+Y3b İDDİA ≡ KANIT) | yollar/kalibrasyon/slotlar/mantralar/96 dize sunucu `sefer.icerik.ts`ten yeniden türetilenle birebir (`{saat}`→`%d`); sahipsiz anahtar yok; sunucuda eşlenmemiş metin yok; "39 test · 10 yasa · 6 mutasyon" sunucu dosyalarından SAYILARAK doğrulanır |
| **Y4** | YALNIZ KAZANILMIŞ · KAZANILAN ≠ SATIN ALINAN | `hasPrefix("EARNED_")` ≡ `startsWith('EARNED_')`; `edinim=kazanilan` ⟺ `brandGold`; kilitli hâl altın taşımaz; kart aksanı mekanik; `UnvanMuhruDili` altını tek yerde taşır |
| **Y5** | PARK ≡ MÜHÜR ≡ ÇAĞRI | PARK ise `yuzey` null · dış çağrı 0 · canlı tabloda `sefer.` 0 · Swift'te `"sefer.` literal'i 0 · çekirdek PARK işaretli; canlıya dönerse dördü tersine döner |
| **Y6** | LFA DONUK | `lfa_etkisi` hepsi yok; her kalem `satilmaz`; en uzun yol = tycoon `MAX_OFFLINE_HOURS` = hesap `SEFER_TAVAN_SAAT`; alan adlarında fiyat/altın/hızlandırma yok; Sefer klasörü tap zone'a · pasife · SwiftUI'ya · Timer'a dokunmaz; hesap tycoon'u import etmez |
| **Y7** | YASAK SÖZLÜK | 159 görünen metinde sahte aciliyet · sakinleştirme · süre/slot satışı · referans IP: 0 |
| **Y8** | SAF ÇEKİRDEK ÇALIŞIR | çekirdek + sınav `xcrun swiftc` ile derlenir ve koşar (çıkış 0); ≥30 iddia; Y4/Y8 bölümleri |
| **Y9** | DİL PARİTESİ + [K] | EN/TR küme birebir; [K] TR'de EN kalır |
| **Y10** | HAREKET SÖZLEŞMESİ | token `yok` / `RDLMotion.<static let>` / mevcut host; RM hâli · yaşam döngüsü · bütçe dolu; repeatForever yok; ceremony ≤1; ölçülmemiş geçiş URETILDI olamaz; dayanak dosyası diskte; host anı izole ses taşımaz; tap zone SIFIR |
| **Y11** | UX | ≥44pt · VoiceOver DÜĞME · boş durum ilerleten aksiyon · sahte aciliyet YOK · İptal YOK |
| **Y12** | KOPYALANMAYANLAR | ≥6 kalem gerekçeli; sunucu listesini kapsar |
| **Y13** | KAZANIM EĞRİSİ SAYILARI | dört örnek formülü yeniden üretir; taban sunucu basamağından; tavan ≤ 15 × pasif; pasif tycoon sabitinden |
| VAKUM | — | 0 kalem / 0 dize / 0 an → yeşil yalan |

M0 (2026-09-10): `✅ TEMİZ — on üç yasa tutuyor · 96 dize · ayna ≡ sunucu · çekirdek koştu`
(kalem 23 · dize 96 · an 8 · görünen 159 · dış çağrı 0 · swiftc 2,1 sn).
Örtüler yalnız mutasyon için; her örtü çıktıda basılır. `nobetler.sh` deseniyle keşfedilir;
boş ağaçta (`nobet_vakum_kapisi`) Y0 ile KIRMIZI yanar.

M0 iki içerik boşluğu buldu ve kapattı: hareketsiz "ekran girişi" anının yaşam döngüsü
yazılmamıştı; P1X pop anının ses sözleşmesi yoktu. Bir de nöbetin kendi yanlış alarmı:
`"repeatForever YOK"` inkârını kullanım sayıyordu — inkâr ayıklandı (yanlış alarm veren
nöbet bir hafta içinde kapatılır). JSON'un iki iddiası da düzeltildi: `lfa_etkisi` "nöbet
Y10" diyordu (Y6), `sunucu_mutasyon` "7 mutasyon" diyordu (defter 6 + 1 kontrol).

**Komşu nöbetler (tam süit, 2026-09-11) çekirdekte üç kusur buldu — üçü de kapatıldı:**

| nöbet | bulgu | düzeltme |
|---|---|---|
| `kanon_hex_guard` | `SeferCekirdegi.swift` `"2DD4A8"` ham hex — palet hex'i Color.swift dışında yaşamaz | çekirdek HEX değil **TOKEN** taşır: `mekanikAksanToken = "brandCyan"`, payload alanı `categoryColorToken`; bağlama turu `Color.brandCyanHex` ile eşler (RDL: renk token'dan gelir). Y4 artık çekirdekte ham hex literal'ini yasaklar ve JSON'daki üç hex'i Color.swift kanonuna (`brandCyanHex/brandGoldHex/brandMutedHex`) bağlar |
| `decode_sozlesme_guard` | `let saat: Int` — sunucuda `saat` ADLI bir alan bölmeyle üretiliyor (season-chain); nöbet adı depo geneli eşler | tel anahtarı `saat` DEĞİŞMEDİ; Swift özelliği `saatSayisi: Int` + `CodingKeys` (`case saatSayisi = "saat"`). Seferin saati tam sayıdır (`Number.isInteger`, 4/8/12) |
| `gun_siniri_guard` | sunucu-puanlı sembol taşıyan dosyada yerel gün API'si `isDate(_:inSameDayAs:)` gerekçesiz | nöbetin kendi yolu: `gun_siniri_allow.txt`e gerekçeli istisna — "BACK AT" etiketi oyuncunun yaşadığı SÜRE cümlesidir (bugünse saat, değilse tarih+saat); sunucu dönüşü mutlak anla puanlar, gün sınırıyla değil |

---

## 7 · ⑤ MUTASYON — `karne/sefer/mutasyon-2026-09-11.txt` · 22/22 (yama öncesi 09-10 koşumu da 22/22)

| # | mutasyon | yasa | sonuç |
|---|---|---|---|
| MA1 | yollar[0] kanalsız | Y1 | 🔴 tek yasa |
| MA1b | yollar[0] → SEASON (karanlık) | Y1 | 🔴 tek yasa |
| MA2 | sunucu kökü yok | Y2 | 🔴 tek yasa |
| MA3 | yalnız ayna: EN lore yeniden yazıldı | Y3 | 🔴 tek yasa |
| MA3b | iddia "39 test" → "41 test" | Y3 | 🔴 tek yasa |
| MA4 | K3 (kazanılan) brandCyan | Y4 | 🔴 tek yasa |
| MA4b | mekanik_hex → FFD700 | Y4 | 🔴 tek yasa |
| MA5 | PARK'ken yüzey atandı | Y5 | 🔴 tek yasa |
| MA5b | klasör dışı sonda çekirdeği çağırdı | Y5 | 🔴 tek yasa |
| MA6 | lfa_etkisi.combo = "+%5" | Y6 | 🔴 tek yasa |
| MA7 | JSON+ayna: CTA "HURRY" | Y7 | 🔴 tek yasa |
| MA8 | çekirdek: kapı `return true` | Y8 (+Y4) | 🔴 Y4,Y8 — regex'i geçerdi, ÇALIŞAN sınav yakaladı |
| MA9 | TR'den anahtar silindi | Y9 | 🔴 tek yasa |
| MA10 | an token `withAnimation(.easeInOut(duration: 0.3))` | Y10 | 🔴 tek yasa |
| MA10b | ölçülmemiş RDLMotion geçişi URETILDI | Y10 | 🔴 tek yasa |
| MA11 | hedef 32pt | Y11 | 🔴 tek yasa |
| MA12 | gerekçe silindi | Y12 | 🔴 tek yasa |
| MA13 | tavan toplamı +1 P1X | Y13 | 🔴 tek yasa |
| MA14 | dize deseni kör (VAKUM) | — | 🔴 (yeşil dönmedi) |
| MK1 | EN'e yorum + sıra | — | 🟢 kaldı |
| MK2 | sondada YORUMDA withAnimation( | — | 🟢 kaldı |
| MK3 | JSON `_not` + alfabetik sıra | — | 🟢 kaldı |

Yedek ÖNCE diske (`karne/sefer/yedek/`, nöbet yedeği `.orijinal` sonekli); girdiler
`mut-*/` kopyaları ve ÖRTÜ değişkenleriyle — sunucu deposuna ve ağaca YAZILMADI (yalnız
VAKUM adımı nöbeti yerinde körleştirip geri yükler). Geri yükleme sonrası taban 🟢, ağaç
yedekle birebir. Kalıcı kopya: `ContentPacks/sefer/mutasyon-karnesi-2026-09-10.txt`.

Sunucu tarafı (ayrı, `48b44e5`): `tools/sefer/sefer_mutasyon.py` → 6 mutasyon kırmızı + 1
kontrol yeşil; süit 39/39 bu makinede bugün yeniden koşuldu.

---

## 8 · PARK GEREKÇELERİ — Reader onayı gerekmiyor, ÖLÇÜM/UÇ gerekiyor

**PARK-UC (yüzey `null`):** sunucu hattı SAF kural + içerik + nöbet indirdi, ama **uç yok**:
rota (`POST /sefer/gonder` · `GET /sefer/durum` · `POST /sefer/topla`), kalıcılık (Sefer
tablosu: userId · userItemId · saat · baslangic · donus · kalibrasyonBasamagi · kırılım
anlık görüntüsü · claimedAt) ve **equip kilidi** (seferdeki parça `UserItemEquipment`'a
yazılamaz — bedelin sunucu tarafı). Uç yokken yüzeyi ekrana koymak ölü varıştır
(`esik_adlandirmasi_guard` Y4 emsali) ⇒ `yuzey: null`, çekirdek klasör dışından
çağrılmaz, bekleyen dizeler canlı tabloya inmez — dördünü de Y5 mühürler. Uç gelince
tek satır eşleme: `SeferDonusKarti.metin(...)` → `AchievementUnlockPayload`; `durum`/`yuzey`
birlikte değişir ve nöbet tersine döner.

**PARK-OLCUM (üç geçiş):** `.state` · `.panel` · `.reveal` mevcut token sınıfı, sürekli
maliyet 0; yine de taban KIRMIZI ve deponun hükmü açık: efektler yalnız cihazda önce/sonra
ile iner. Bağlama turu `perf_sample` ile okur; okunmadan geçiş kodu yazılmaz (Y10 MA10b:
ölçülmemiş geçiş URETILDI yapılamaz).

**Reader'a giden bir şey YOK:** LFA pasif formülüne dokunulmadı (Reader'ın veto kapısı
açılmadı), satış yok, flag yok. Bu hat SKILL/ÖLÇÜM yetkisinde kaldı.

---

## 9 · DOSYALAR

| dosya | ne |
|---|---|
| `ContentPacks/sefer/sefer-icerik.json` | iOS tek kaynak: ayna + hareket + UX + kopyalanmayanlar + kazanım eğrisi (bu turda 2 içerik boşluğu + 2 iddia düzeltildi) |
| `ContentPacks/sefer/Sefer.en.strings.pending` · `Sefer.tr.strings.pending` | 48 anahtar × 2 dil; bağlama turunda Localizable'a olduğu gibi append |
| `CryptoHighway/Components/LFAGame/Sefer/SeferCekirdegi.swift` | saf çekirdek (kapı · kırılım doğrulama · çarpan metni · dönüş kartı metni · mutlak saat) |
| `tools/sefer/sefer_cekirdek_sinav.swift` | çekirdeğin çalışan sınavı (40 iddia) |
| `tools/numbers/sefer_icerik_guard.py` | nöbet (13 yasa + vakum) — YENİ |
| `tools/numbers/sefer_mutasyon.py` | mutasyon sınavı (19 + 3) — YENİ |
| `karne/sefer/mutasyon-2026-09-10.txt` + `ContentPacks/sefer/mutasyon-karnesi-2026-09-10.txt` | karne (artımlı yazıldı) — YENİ |
| `ContentPacks/sefer-content-pack.md` | bu belge — YENİ |
| `tools/numbers/gun_siniri_allow.txt` | +1 gerekçeli istisna satırı (SeferCekirdegi · `isDate(donus, inSameDayAs`) — nöbetin tasarlanmış yolu |
| `karne/sefer/suit-yeniden.sh` · `karne/sefer/yama-komsu-nobetler.py` | süit yeniden koşumu (koşucu başka ajanın `unvan_muhru_mutasyon.py` dosyası yüzünden çıkıyor) · komşu nöbet yaması — karne, git'te değil |
| sunucu (`48b44e5`, dokunulmadı) | `src/features/sefer/sefer.icerik.ts` · `sefer.hesap.ts` · `tests/sefer/sefer-hatti.test.ts` · `tools/sefer/*` · `docs/SEFER-HATTI.md` |

Çakışma listesindeki hiçbir dosyaya dokunulmadı (LFALaserView · storefront-guard · teklif
rayı · tests/store|purchase|faz1 · overlay tetikleri · Reforge ekranları). Commit atılmadı.
