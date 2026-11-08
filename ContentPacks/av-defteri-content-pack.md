# THE HUNT (AV DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-10/11

> **Tek gerçek kaynak:** `ContentPacks/av-defteri/av-defteri-icerik.json`.
> Bu belge onun okunur hâlidir; ikisi ayrışırsa JSON kazanır (nöbet JSON'u okur).
> **Durum:** `URETILDI-ICERIK+UX · PARK-OLCUM (hareket: tek-atış geçişler) · PARK-UC (sunucu hedef modeli + kablo)`

## İlke

Rastgeleliğin üstüne oyuncunun kendi iradesi konur ve **NİYET KAYDEDİLİR**: hedef
işaretlenir, ödül rayı oyuncunun kendisi tarafından dizilir, ve elde edilemeyen şey
bile ödül değil **PUSULA** olur. Aynı anda **TEK hedef** — odağın kendisi oyunun tezi.

Bugünkü hâl (ölçüm): ray döşenmiş, kapı yok. Coin favorileri sunucuda tam
(`FavoriteCoin` + `/favorites`) ama iki gösteren yüzey de mühürlü ölü (`Market.swift`,
`SearchAndFavoritesSheet.swift`); kilitli relic yalnız yol tarifi veriyor
(`Inventory.codexRow` Menu: `pushLFA` / `pushTerminalCaravan`) ve hiçbir kalıcı kayıt
yazmıyor. Şemada hedef modeli yok (`StoreItemBid` = P1X rezerve eden teklif, niyet değil).

## ① İÇERİK (EN kanonik)

| parça | EN | TR | kanal |
|---|---|---|---|
| sistem | **HUNT LEDGER** | AV DEFTERİ | — |
| hareket | **MARK IT** | HEDEFİM | (hak: gunun-ilk-zinciri) |
| kart | MY MARK | HEDEFİM | — |
| mesafe | TO THE MARK · `2.4M P1X` / `12 places to the item ranks` / IN RANGE | HEDEFE KALAN | kervan-ilani · siralama-dilimi |
| pusula | COMPASS · "Drops from Omegatsu chains. Chains today: 3." | PUSULA | omegatsu-zinciri |
| eğim | BOARD LEAN · "…it leans to your mark's family: BUSHIDO. Rank, tier and odds do not move." | TAHTA EĞİMİ | tahta-teslimi |
| antrenman | TODAY'S DRILL (OMEGATSU_COMPLETE görevleri, hedefe göre OKUNUR) | GÜNÜN ANTRENMANI | gunluk-gorev |
| hak | MARK RIGHT · Ready / Used today / Not opened | HEDEF HAKKI | gunun-ilk-zinciri |
| slotlar | MARK · STREAK MARK (opens at a %d-day streak) · BOARD MARK (finish a month inside the top %d) | HEDEF · SERİ HEDEFİ · TAHTA HEDEFİ | acik-herkese · gunun-ilk-zinciri · siralama-dilimi |
| bildirim | IN RANGE · "%@ is within reach — your P1X covers the cheapest listing." | MENZİLDE | tahta-teslimi / kervan-ilani |

**Mantralar ([K], imzasız — Reader'a atfedilmez):**
- *A mark is not a wish. A wish waits. A mark trains.*
- *What you cannot reach is not a prize. It is a direction.*

**Ad ölçümü:** "HUNT" 0/0 · "COMPASS" 0/0 · "MARK IT" 0/0 · "MY MARK" 0/0 (EN/TR canlı
Localizable.strings). "LEDGER" 22 canlı dizede kervan/defter anlamında → reddedildi.

**Hedef türleri:** kilitli relic (set ailesi) · kervan ilanı (P1X) · klavye (`keys`
ailesi) · **paket** (gerçek para: hedef seçilebilir, **sayaç/çubuk/bildirim YOK** — madde e).

**Veri tablosu (eşikler aynadan, uydurulmadı):**

| eşik | değer | kaynak |
|---|---|---|
| STREAK MARK | 316 gün | `mission.progress.service.ts` `STREAK_LEVEL_2` |
| BOARD MARK / "places" tavanı | sıra 25 | `lfa-leaderboard-reward.worker.ts` `REWARD_TABLE` Normal `rankEnd` (eşya ödeyen son sıra; 26-100 consumable) |
| hak | günde 1 | `recordActivity` → `isFirstChainOfDay` |
| mesafe birimleri | P1X · places · chains | kanal başına kapalı küme (Y11) |

**Mesafenin dili — dürüstlük sınırı:** kervan → `fiyat − bakiye` (iki sunucu sayısının
farkı); tahta → `sıra − 25`; zincir → **bugün yapılan zincir SAYISI**, kalan değil.
Rastgele düşüş için "N seans kaldı" cümlesi **YOK** — uydurma sinyal (T10: zorluk sahte
olamaz). Bu yüzden adayın örneğindeki "3 seans" alınmadı, "chains today: 3" yazıldı.

**Uyarlama notu (aday cümlesinden sapma, gerekçeli):**
- *"günün görevi hedefe göre KURULUR"* → **OKUNUR.** Katalog global ve ULAŞILABİLİRLİK
  YASASI'na bağlı; kişiye özel görev üretmek yasayı kırar. Kart, OMEGATSU_COMPLETE
  görevlerini hedefin altında dizer — istek listesi bekleme odası değil antrenman programı.
- *"vuruş attıkça kapanır"* → **zincir sonunda, sayfaya dönünce** kapanmış görünür.
  Oyun-içi HUD'a satır eklenmez: LFAStore gözlemi × 30 APS yeniden çizim, 5-sekme
  çöküşünün kök sınıfı (Reader geri aldı).

## ② HAREKET / EFEKT

Dayanak: `karne/perf-taban-2026-08-22/OLCUM.md` — build 360 · min 107 fps · hitch ORT
14,5 ms/s: **taban alındı ve KIRMIZI** (kapı 110/5). Bu hattın **sürekli maliyeti 0 ms**
(per-frame iş yok, Timer yok, tap başına yeniden çizim yok, rolling-number yok).

| an | token | travel | Reduce Motion hâli | yaşam döngüsü | kare bütçesi | durum |
|---|---|---|---|---|---|---|
| hedef-koyma | `RDLMotion.state` | hayır | aynen (renk/opaklık; `honest(travel:false)` dokunmaz); **varsayılan STATİK** | 140 ms tek-atış, tekrar yok | 0 sürekli · ≤140 ms tek-atış — bu sayfada ÖLÇÜLMEDİ | **PARK-OLCUM** |
| mesafe-güncelleme | yok | — | aynı | metin yerine yazılır: sayfa açılışı / foreground / zincir sonu | 0 · 0 | URETILDI |
| menzile-giriş | `RDLMotion.reveal` | evet | `honest(.reveal)` → 120 ms çapraz geçiş; satır yol almaz, metin görünür; **varsayılan STATİK** | 220 ms tek-atış | 0 sürekli · ≤220 ms — ÖLÇÜLMEDİ | **PARK-OLCUM** |
| teslim | mevcut host (`leaderboard_reward` + AchievementCelebrationHost) | — | host'un kapısı | host | 0 — bu hat yeni kutlama üretmez | URETILDI |

`repeatForever` yok · `withAnimation(` yok · ekran girişi ceremony 0 · izole ses yok.
Ölçülmemiş iki geçiş **AÇILMAZ**; statik hâl gönderilir (Y10 bunu çiviler: ölçülmemiş
an yalnız "0 sürekli · 0" bütçeyle URETILDI olabilir).

## ③ UX

- **Okuma yüzeyi:** `LFAGame.swift` EQUIPMENT kartının altı (Anteroom ile aynı sayfa) —
  **0 dokunuş**, sayfa açılınca kart görünür.
- **HEDEFİM hareketi (≥44pt, VoiceOver: düğme):** Inventory → CODEX → kilitli tile → Menu →
  MARK IT (**3 dokunuş**) · Kervan yetersiz-bakiye sheet'i (teklif + kazanmaya git yanında
  üçüncü yol, **P1X rezerve etmez**) · Terminal klavye kapısı.
- **Kart yapısı:** MY MARK + silüet (LockedRelicTile çizimi, yeni görsel yok) → TO THE
  MARK → COMPASS → BOARD LEAN → TODAY'S DRILL (her satır GO → `pushLFAPlay`) → MARK RIGHT
  (CTA "Go chain") → slot şeridi (kilitli slot ŞARTINI yazar, "LOCKED" değil) → Drop the mark.
- **Boş durum:** "No mark yet. Open the collection, find what you cannot have, and mark it.
  The hunt keeps one mark at a time." → CTA `pushInventory()`. Satın alma yok, sakinleştirme yok.
- **Hak yok:** "Not opened. The first Omegatsu chain of the day opens it." → `pushLFAPlay()`.
- **Slot dolu:** "One mark at a time. Drop the current mark to set another."
- **VoiceOver:** "Mark it. Sets %@ as your mark." · "To the mark: %@" · "Drop the mark. Frees
  the slot; the next mark needs the day's first chain."
- **Kazanılan ≠ satın alınan (somut token):** hedef kartı **`colorTextDark`** (nötr) ·
  IN RANGE okuması **`brandCyan`** · **`brandGold`** yalnız kazanılmış şeye (açılmış
  STREAK/BOARD slotu rozeti, hak rozeti, teslim edilen parçanın PROVEN mührü) · paket
  hedefi nötr ve sayaçsız.
- **Sahte aciliyet yok:** "The daily board closes at 00:00 UTC." rotasyon beyanıdır
  (anteroom emsali `quest.strip.empty.body`); geri sayım yok.

## KAZANIM KANALI ve KANITI

| kanal | rol (sunucu, nöbet Y2 bunu ROLÜYLE arar) |
|---|---|
| omegatsu-zinciri | `lfa.socket.ts` → `tickQuest(userId, 'OMEGATSU_COMPLETE')` (~:347) — canlı, bayraksız |
| gunun-ilk-zinciri | `mission.progress.service.ts` → `isFirstChainOfDay: boolean` (:81) — hak günde 1 |
| siralama-dilimi | `lfa.socket.ts` → `LFALeaderboardService.updateRank(userId, …)` (~:195) — tek kapı `isFlagged` |
| tahta-teslimi | `lfa-leaderboard-reward.worker.ts` → `items[Math.floor(Math.random() * items.length)]` (:115) — daraltmanın tek yeri; PM2 `cryptohighway-worker` |
| kervan-ilani | `store.item.service.ts` → `export const createStoreItem` (:27) |
| gunluk-gorev | `app.ts` → `app.use('/quests', questRouter)` (:262) |
| klavye-ilk-odul | `early-user-reward.service.ts` → `EARLY_USER_REWARD_ITEMS` içinde `'KEYBOARD'` (:84) |

**Kazanım eğrisi:** GÜN 1 · İLK SEANS · İLK OMEGATSU ZİNCİRİ → hak → HEDEFİM.
Dayanak `daily_omegatsu_1` target=1 + ULAŞILABİLİRLİK YASASI; Omegatsu bedelsiz
(1M P1X bedeli `Onegetsu`'ya ait, `lfa.service.ts:23`). İlk teslim en geç ertesi 00:00 UTC.

**Satış:** satılmaz — slot, hak, daraltma, ikinci hedef. Bildirim satış cümlesi taşımaz.

## KOPYALANMAYACAKLAR (referanstan neyi ALMADIK, niye)

1. **Çekilişin kendisi** — pity 14/20→14/30, 4 havuz, banner rotasyonu, Special Summon,
   1x/10x: İ1 `cekilis` / `hedefli-cekilis` YAPILMAYACAK (anayasa: loot box/gacha yok).
   Yalnız "niyeti KAYDET + havuzu KAZANILMIŞ teslim noktasında daralt" yarısı alındı.
2. **Pity sayacı** — rastgeleliğin sattığı teselli; ocağımız %100 garantili (Quantum Reforge).
3. **Hakkın Gold/nakitle alınması** — loot box'ın kılık değiştirmiş hâli.
4. **Bildirimde satış cümlesi** — sahte kıtlık + whale-avı.
5. **Paket için sayaç/hatırlatma** — hedef taşı teklif rayına dönerdi.
6. **LFA drop tablosuna dokunmak** — `resolveTieredDrop` donuk (sunucu testi ⑦ çiviler).
7. **IP** — EX-Move / Divination / Wish List / fraksiyon adları / tarot / "Draw" sekmesi.
8. **Saniyede tıklayan sayaçlar ve 20+ "!" rozeti** (IMG_3227 / IMG_3249) — geri sayım
   yasak; per-frame maliyet ölçülmemiş; rozet fırtınası sahte aciliyet.
9. **"N seans kaldı" kalan-tahmini** — rastgele düşüşe vaat; zincir SAYISI yazılır.
10. **Kişiye özel günlük görev** — katalog global; görev hedefe göre okunur, kurulmaz.
11. **Oyun-içi HUD'da tap başına kapanan mesafe** — 5-sekme çöküşünün kök sınıfı.

## ④ NÖBET — `tools/numbers/av_defteri_icerik_guard.py` (on sekiz yasa + VAKUM)

Y1 kanalsız içerik yok · Y2 kanal kanıtı ROL sorgusu (sunucu deposu yoksa KIRMIZI) ·
Y3 kazanılan ⟺ brandGold, gercek-para nötr+çubuksuz+bildirimsiz · Y4 satılmaz, fiyat
anahtarı doğmaz · Y5 LFA donuk (daraltma yalnız `grantRewardItem`; kademe/oran/sıra
değişmez) · Y6 sahte aciliyet · Y7 bildirimde satış cümlesi yok · Y8 sakinleştirme yok ·
Y9 EN/TR parite + [K] + çekirdeğin döndürdüğü her anahtar dizede tanımlı · Y10 hareket
kapısı (ölçülmemiş maliyet eklenmez; RDLMotion sözlüğü; ceremony ≤1) · Y11 uydurma
mesafe yok (birim kanal başına kapalı; `MesafeBirimi` tam küme) · Y12 eşik aynası
(JSON = sunucu = çekirdek; dize `%d`) · Y13 tek hedef (3 slot, tam 1 temel, açılış
kazanımla) · Y14 tap zone sıfır temas (Foundation-only) · Y15 IP alınmaz · Y16 ölü
varış yok (PARK ⇒ yüzey null; mühürlü ölü yüzeyler adlandırılamaz; PARK-UC iken dış
çağrı 0) · Y17 çekirdek sınavı derlenir+çalışır (`xcrun swiftc`) · Y18 UX (≥44pt,
VoiceOver düğme, boş durum CTA satın almaya götürmez) · VAKUM sayım 0 ⇒ KIRMIZI.

M0: `✅ av-defteri: on sekiz yasa tutuyor (kalem 17 · dize 100 · swift 1)`.
İlk M0 **7 kırmızı** verdi (6 kalemde `satis` eksikti, 1 anın bütçe cümlesi kuralın
şeklinde değildi) — içerik düzeltildi, yasa değişmedi.

Sunucu yarısı: `tests/leaderboard/av-defteri-daraltma.test.ts` — 25/25 (⑦ LFA DONUK:
`lfa.drop.ts` modülü içe almaz · ⑧ VAKUM: worker'ın rastgele seçim satırı yerinde, kablo
YOK — kablo gelince güncellenir, sessizce yeşil kalmaz).

## ⑤ MUTASYON KARNESİ

**iOS** — `karne/av-defteri/mutasyon-2026-09-10.txt` (yedek `karne/av-defteri/yedek/`,
diske mutasyondan ÖNCE; rapor artımlı): **21/21** — MA1 Y1 · MA2 Y3 · MA3 Y3(madde e) ·
MA4 Y4 · MA5 Y5 · MA6 Y6 · MA7 Y7 · MA8 Y9 · MA9 Y10 · MA10 Y11 · MA11 Y12 · MA12 Y13 ·
MA13 Y14 · MA14 Y15 · MA15 Y16 · MA16 Y17 (DAVRANIŞ: fiyat 0 geçerli sayılır → çalışan
sınav düşer) · MA17 VAKUM (dedektör körleştirilir → kırmızı) · MA18 Y18; kontrol MK1
(meşru metin) · MK2 (Swift yorumuna yasak jeton) · MK3 (`kopyalanmayanlar`a IP adı)
yeşil kaldı; geri yükleme sonrası taban 🟢.

**Sunucu** — `tools/plan/kanit/av-defteri-daraltma-mutasyon-2026-09-11.txt`: **8/8** —
MT1 aile yoksa boş döner (3 düşer) · MT2 süzgeç ters (6) · MT3 paket aile alır (1) ·
MT4 önek `_`siz (1) · MT5 consumable daraltılır (1) · MT6 `lfa.drop.ts` içe alır (1) ·
MT7 sahip olunan elenmez (2); MK1 kontrol yeşil. ⚠ İlk koşu (`…-2026-09-10.txt`, tarihli
ham çıktı silinmedi) 7/8'di: **kontrol örneği benim hatamla yanlış kurulmuştu** (yerel ad
değişimi `'aile-sahipsiz'` literalini de değiştirip davranışı bozdu) ve jest'in renk
kodları sayımı gizliyordu; runner düzeltildi, yeniden koşuldu.

## KALAN (üretilmeyen ne ve NİYE)

1. **Sunucu hedef modeli** — `UserHunt {userId, slot, hedefTuru, hedefKodu, aile,
   ilanTarihi, hakGunu}` + `POST/GET/DELETE /hunt` + hak kapısı (`isFirstChainOfDay`).
   Migration prod'a deploy ile iner → **PARK-UC**, ana oturum kararı.
2. **Worker kablosu** — `grantRewardItem` :115'e tek satır `havuzuDaralt(items, aile,
   sahipOlunan)`; saf modül + 25 test hazır. Model yokken worker ilanı OKUYAMAZ; sahte
   kablo çekilmedi (kod canlıda ≠ çalıştı).
3. **Bildirim şablonu `hunt_in_range`** — `NotificationTemplate` seed'i canlı yazım ister
   → **PARK-PROD** (T20). Metin EN/TR hazır.
4. **iOS yüzey kablosu** — HuntCard + Menu üçüncü seçeneği + kervan sheet'i + klavye
   kapısı: uç yokken ölü varış (Y16 dış çağrı 0'ı çiviler). Paket kartı yüzeyi başka
   hattın elinde (çakışma listesi) → **PARK-YUZEY-CAKISMA**.
5. **Hareket ölçümü** — `.state` / `.reveal` tek-atış geçişleri bu sayfada ÖNCE/SONRA HUD
   örneğiyle ölçülmeden açılmaz → **PARK-OLCUM**; statik hâl gönderilir.
6. **Dizeler `.pending`** — `Localizable.strings` EN/TR başka hatlarca değiştirilmiş
   (git ` M`); blok dosyanın sahibi turda olduğu gibi eklenir.

## DOSYALAR

iOS (`~/Documents/CryptoHighwayIOS`):
- `ContentPacks/av-defteri/av-defteri-icerik.json` — tek kaynak
- `ContentPacks/av-defteri/TheHunt.en.strings.pending` · `TheHunt.tr.strings.pending` — 50+50 anahtar, 3 [K]
- `CryptoHighway/Components/LFAGame/AvDefteri/AvDefteriCekirdegi.swift` — Foundation-only çekirdek
- `tools/av-defteri/av_defteri_cekirdek_sinav.swift` — çalışan sınav (99 iddia)
- `tools/numbers/av_defteri_icerik_guard.py` — nöbet (18 yasa + vakum)
- `tools/numbers/av_defteri_mutasyon.py` — mutasyon sınavı (koşucu deseni DIŞI)
- `karne/av-defteri/mutasyon-2026-09-10.txt` + `yedek/`
- `ContentPacks/av-defteri-content-pack.md` — bu belge

Sunucu (`kusak-0` worktree):
- `src/features/leaderboard/reward/av-defteri-daraltma.ts` — saf daraltma modülü
- `tests/leaderboard/av-defteri-daraltma.test.ts` — 25 test
- `tools/plan/av_defteri_daraltma_mutasyon.py` — mutasyon koşucusu
- `tools/plan/kanit/av-defteri-daraltma-mutasyon-2026-09-10.txt` (ilk, hatalı kontrol) ·
  `…-2026-09-11.txt` (düzeltilmiş) · `av-defteri-yedek/`

Dokunulmayan: `lfa.drop.ts` (mutasyonda geçici, byte-byte geri) · worker · Inventory.swift ·
LockedRelicTile.swift · LFAGame.swift · Localizable.strings · çakışma listesindeki her yüzey.
