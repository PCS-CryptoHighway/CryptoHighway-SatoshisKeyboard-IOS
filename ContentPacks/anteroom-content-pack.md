# THE ANTEROOM — İÇERİK PAKETİ (2026-09-10)

# SENTEZ: "karar dövüşten önce verilir" mekanizması → CryptoHighway / LFA'nın ETRAFI

> **Mantra (EN kanonik, [K]):** *"The loss is built here, not in there. — The Reader"*
> **Tahta mantrası (EN kanonik, [K]):** *"Same operation for everyone. Read it or don't. — The Reader"*

**Tek gerçek kaynak:** `ContentPacks/anteroom/anteroom-icerik.json`
**Nöbet:** `tools/numbers/anteroom_icerik_guard.py` (13 yasa — v2 Y11/Y12/Y13 ekledi; §VIII)
**Mutasyon (v1):** `tools/numbers/anteroom_mutasyon.py` → `karne/anteroom/mutasyon-2026-09-10.txt` — ⚠ MA8'i v2 nöbetine karşı BAYAT (§VIII)
**Mutasyon (v2, kum havuzu):** `tools/numbers/anteroom_v2_mutasyon.py` → `karne/anteroom/mutasyon-v2-2026-09-10.txt`
**Kısa liste fikstürü (swiftc):** `tools/numbers/anteroom_kisa_liste_guard.py` + `anteroom_kisa_liste_mutasyon.py` → `karne/anteroom/kisa-liste-mutasyon-2026-09-10.txt`
**v3 delta (bekleyen):** `ContentPacks/anteroom/anteroom-icerik.v3-delta.pending.json`
**Saf çekirdek:** `CryptoHighway/Components/LFAGame/Anteroom/AnteroomGate.swift`
**Bekleyen dizeler:** `ContentPacks/anteroom/Anteroom.{en,tr}.strings.pending`

---

## 0. NİYE BU ODA VAR

İlke tek cümle: **sonucun sahibi oyuncudur, çünkü karar çekirdeğe GİRMEDEN
ÖNCE verilir.** Kayıp o zaman *"zayıfım"* diye değil *"yanlış kurdum"* diye
okunur — ve yalnız ikincisi öğretir.

Oda LFA'nın **ETRAFINA** kurulur, **İÇİNE** değil. LFA mekaniği (combo · drop ·
tier · sıralama · quantum · pasif) bu paketin hiçbir yerinde değişmez; tap
zone'a tek bir jest eklenmez.

---

## I. MEKANİZMA KANUNLARI

1. **Oda ad İCAT ETMEZ, ad OKUR.** Günün kaleminin adı zaten var:
   `daily.op.title` = `"DAILY OPERATION"`. Oda ona ikinci bir ad takmaz;
   **TODAY'S OPERATION** diye okur. Bir mekaniğe iki ad, iki mekanik gibi
   okunur (Quantum Reforge dersi, T18).

2. **Bilgi herkese aynı ve bedava düşer.** `getModifierForDate` =
   `dayKey % DAILY_CHALLENGE_MODIFIERS.length`; kullanıcı girdisi YOK. Bilgiyi
   paraya bağlamak sahte kıtlıktır — bu oda o kapıyı yapısal olarak
   açamıyor, çünkü okuduğu sayı zaten herkesin sayısı.

3. **Zorluk satılamaz, o yüzden zorluğun karşılığı da satılamaz.** Kesiğin
   skora/combo/drop/sıralamaya etkisi YOKTUR — `AnteroomCut` enum'unda çarpan
   alanı **hiç yoktur**, olmayan alan yanlışlıkla doldurulamaz. Zorluğa çarpan
   vermek hem donuk mekaniği açardı hem *"zorluk = ödül satın alma"* kapısını.

4. **Kesik bir SÖZ değil bir OKUMA'dır.** Sunucuya bir "yemin" yazılmaz, bu
   yüzden "yemini bozmak" diye bir hâl de yoktur ⇒ CEZA da yoktur. Oda yalnız
   şunu söyler: kurulumun bu kesiğe uyuyor mu, uymuyor mu.

5. **Kaydedilmeyen kesik bir kusur değil, bir KARARDIR.** Oda bunu oyuncuya
   yüzüne söyler: *"Nothing records this. That is the point."* Ölçünün
   kendisinden vazgeçmek Sınav Çekme Doktrini'nin 6. kuralıdır — **SAYMA YOK**.

6. **Kilitli kapı "LOCKED" demez, kalan mesafeyi söyler.** `remaining()` geri
   sayım değil uzaklık verir. Geri sayım / "son şans" dili yasak (D-5).

7. **Depolama yoksa kapı ekrana konmaz.** Üç duruş slotunun üçü de
   `yuzey: null` ile doğdu. Sebebi ölçüldü ve §III'te yazılı; yasası
   `esik_adlandirmasi_guard.py` Y4 — **ÖLÜ VARIŞ YOK**.

---

## II. ÜÇ OKUMA — PLAY'e basmadan önce

### ① TODAY'S OPERATION — *ne isteniyor*
Kanal: **gunluk-gorev** (`src/app.ts` → `app.use('/daily-challenge', …)`,
kodun kendi yorumu: *"Always-on (LFA-only launch'ta da aktif)"*; servis/rota/
controller'da `*_ENABLED` okuması **sıfır**).

Oda iki sayı okur ve üçüncüsünü İCAT ETMEZ: `targetScore` (kaç zincir) ve
`bonusMultiplier` (kese). Yedi kalem, yedi oda satırı — her biri hedefi ve
keseyi **kurulum kararına** bağlar:

| id | sunucu başlığı | hedef | kese | oda satırı (EN kanonik) |
|---|---|---|---|---|
| `FIRE_ONLY` | Short Watch | 50 | ×0.5 | *Fifty chains, the lightest purse on the board. Short enough that gear will not save you — this one is decided by your hands.* |
| `NO_DASH` | Steady Hand | 60 | ×0.75 | *Sixty chains, a modest purse. Long enough to expose a loadout you have not tested.* |
| `BOSS_RUSH` | Even Ground | 80 | ×1.0 | *Eighty chains, plain pay. No edge either way. What you carry is what you get.* |
| `DOUBLE_SPEED` | Above the Line | 70 | ×1.25 | *Seventy chains, and it pays above them. The middle target with the better purse — bring what you actually own.* |
| `TIMED_FRENZY` | Deep Water | 90 | ×1.5 | *Ninety chains, the richest purse. Nothing here forgives a slot you left half-built.* |
| `PRECISION` | The Long Road | 100 | ×1.0 | *One hundred chains, plain pay. The longest target on the board and it pays no more for it. Endurance, not gear.* |
| `STREAK_DAY` | Keep the Chain | 50 | ×0.75 | *Fifty chains. The purse is not the point — the day is. Come in with whatever holds.* |

⚠ **Bilinmeyen id sessizce jeneriğe DÜŞMEZ.** `localizationKey(forModifierId:)`
kapalı kümenin dışında `nil` döner ve yüzey boş-durum yolunu kullanır. (Bilinmeyen
kodun sessizce jenerik kutuya düşmesi bu depoda ölçülmüş bir **bağ** kaybıdır.)

### ② THE SHORTLIST — *neyle girilecek*
Kanal: **omegatsu-zinciri**. Kısa liste envanterden gelir ve envanterdeki her
eşya LFA drop'uyla **kazanılmıştır** ⇒ görsel dili **brandGold** (`#FFD700`).

Seçiciye eklenen üç okuma: **tier çipi** · **`MEETS TODAY'S TARGET` işareti** ·
**etkiye göre sıralama**. Üçü de var olan alanlardan türer; yeni bir stat
hesabı YOKTUR (`computeStat` DONUK).

> 🅿 **Bu bölüm bu turda KODA GİRMEDİ ve sebebi çakışmadır:**
> `CryptoHighway/Components/LFAGame/LFAItemEquipSection.swift` şu an başka bir
> hat tarafından değiştirilmiş durumda (`git status` ` M`, dosya 210 → **256**
> satır, içinde 2026-09-09 tarihli "ÜÇ İKİZ BİRLİKTE" kıyas bloğu). Beklemediğim
> hâlde değişmiş bir dosyaya DOKUNULMAZ. İçerik ve UX burada tam yazılı; dosyanın
> sahibi olan tur bunu uygular.

### ③ THE CUT — *neyden vazgeçilecek*
Kanal: **acik-herkese** (kapı yok, karşılığı yok, satılmaz).

| kesik | doğrulama alanı | bugün doğrulanabilir |
|---|---|---|
| **ONE SLOT EMPTY** | dolu slot sayısı ≤ 2 · sunucu gerçeği `UserItemEquipment(userId, gameSlug='lfa')` satır sayısı | ✅ |
| **ALL SLOTS EMPTY** | dolu slot sayısı == 0 | ✅ |
| **NO PASSIVE** | `BadgeSlot.selectedPassive == nil` (`Model/BadgeSlot.swift:28`) | ✅ |

Üçünün de karşılığı: **hiçbir şey.** Skor yok, combo yok, drop yok, sıralama
yok, rozet yok, kayıt yok. Oda bunu gizlemez — `anteroom.cut.notice` satırı
tam da bunu söyler.

⚠ **Sınır açıkça yazılı:** `AnteroomCutJudge.isMet` **odaya giriş anının**
hâlini okur. Koşu SONUNDA aynı hâlin sürdüğünü kanıtlamak sunucuda yeni bir
kayıt ister ve o kalem park edildi (§III).

---

## III. ELENENLER ve PARK EDİLENLER (gerekçeli)

| Elenen / Park | Kaynak | Gerekçe (ölçüm) |
|---|---|---|
| **"ONE FINGER" kesiği** | aday brifingi | **REDDEDİLDİ — ölçülmüyor.** `lfa.redis.ts initLFAState` koşu durumu yalnız `combo · score · peak_aps · peak_combo · dash_streak · aps_history · consumed_combo · flatline_streak · last_aps · fire_stacks` tutar; parmak SAYISI yok. Ölçmek `LFAMultiTouchSurface`a dokunmak demektir — tap zone DONUK (iki revert). Doğrulanamayan kısıt tiyatrodur; *"zorluk gizlenemez / sahte olamaz"* ihlali. |
| **"NO ULTIMATE" kesiği** | aday brifingi | **REDDEDİLDİ — sessiz kayıp üretir.** `lfa.service.ts:502` `isOmegatsuTriggered = (action === "Omegatsu")`; `lfa.socket.ts:87` koşu-sonu bloğunun TAMAMI o dalın içinde — leaderboard yazımı, `UserRecord`'a giden `peakCombo` kuyruğu ve **`recordActivity` (219. satır, streak)** dahil. Ultimate atılmayan koşu Omegatsu'ya hiç ulaşmaz ⇒ oyuncu o günün streak'ini **söylenmeden** kaybeder. Ağırlık merdiveninin 1. basamağı. |
| **"VOW / OATH / YEMİN" adı** | aday brifingi | **REDDEDİLDİ — ad çakışması.** `SWORN`/`UNSWORN` bu oyunda ZATEN doktrin hattı kuşanmak demek (`CharacterHeroCard.swift:99`, `SideMenuView.swift:88`, `dojo.home.unsworn.*`). Tek mekaniğe iki ad, iki mekanik gibi okunur. Yerine **THE CUT** (iki `.strings` dosyasında 0 isabet). |
| **"THE THRESHOLD" / "EŞİK" adı** | ad adayı | **REDDEDİLDİ.** `eşik` bu depoda L2 EKONOMİK KAPI demek (`Doctrine/TRUE_POWER_CHAIN_NESTING.md` §3.3(a) + `esik_adlandirmasi_guard.py`). |
| **"THE OPEN HAND" adı** | ad adayı | **REDDEDİLDİ.** L2 eşik başlığı ZATEN *"THE HAND IS EMPTY"* — aynı imge, TERS anlam (dayatılan yokluk ↔ seçilen kesik). Yerine düz ve tartışmasız: `ALL SLOTS EMPTY`. |
| **Kadro / roster'ın kendisi** | referans | **ALINMADI.** Referansta 255 slotluk birim koleksiyonu + oyun parasıyla slot açma var; biz yeni bir karakter ekonomisi açmıyoruz. Bizim "kadromuz" oyuncunun KAZANDIĞI kimlik hatlarıdır (3 hat × 5 relic, `SetCompletionHost.swift:20`). Kadro icat etmek Draw/gacha komşusunu doğururdu. |
| **Slot açmanın paraya bağlanması** | referans | **ALINMADI.** Duruş slotu yalnız seri / zincir sayısıyla açılır; GOLD'la asla, VIP kademesine asla. Açılsaydı "düzen hafızası" ödeyene ayrıcalık olurdu. |
| **Zorluk kademesinin ödüle çarpan olması** | referans (Master Trial) | **ALINMADI.** Kesik skora/combo'ya/drop'a/sıralamaya dokunmaz; sıralama çiğ APS kalır. |
| **IP: Fighter / Promotion / EX-Move / Limit Break / Master Trial adları, karakter adları, element ikonografisi** | referans | **ALINMADI.** Alınan tek şey *"karar dövüşten önce verilir"* mekanizmasıdır. |
| 🅿 **Adlandırılmış DURUŞ slotları (3)** | aday brifingi | **PARK-DEPOLAMA.** `prisma/schema.prisma:430-444` `UserItemEquipment @@unique([userId, gameSlug, slot])` ⇒ slot başına TEK satır; ikinci düzen yazılamaz. Yeni tablo gerekir. Depolama yokken kapı ekrana konsaydı 7. günde kilidi açılan oyuncu HİÇBİR ŞEYE varırdı (Y4). Eşikler ve tüm metin hazır, `yuzey: null`. |
| 🅿 **Kesik "mühür" seremonisi** | tasarım | **PARK-OLCUM.** Taban kare ölçümü (iPhone Air, ana iş parçacığı 8.33 ms) bu kutuda alınamıyor. Ölçülmemiş maliyet EKLENMEZ. |
| 🅿 **TME duruş defteri (`TmeStandAttempt` / `TmeSealGrant`)** | aday brifingi | **REDDEDİLDİ (üst hat kararı — çift karanlık).** Bu paket o deftere hiçbir yerde yazmaz. |
| 🅿 **Slot-3'ün "sezon ücretsiz rayı" dayanağı** | aday brifingi | **REDDEDİLDİ (kanıtlanamadı).** Yerine iki bağımsız yerde yazılı olan **GÜN 30 STREAK** eşiği kondu. |

---

## IV. DURUŞ SLOTLARI — eşikler uydurma DEĞİL (park, ama yazılı)

| slot | kapı (EN) | eşik | alan | dayanak (a) | dayanak (b) |
|---|---|---|---|---|---|
| I | **SEVEN DAYS** | 7 gün | `SignalProgress.currentStreak` | `AchievementsViewModel.swift` → `id:"streak-7"` · `currentStreak >= 7` | `StreakBadge.swift` → `milestones [7,30,…]` · `case 7..<30 = .t6` |
| II | **ONE HUNDRED CHAINS** | 100 zincir | `SignalProgress.longestChainCount` | `AchievementsViewModel.swift` → `id:"combat-chains-100"` · `chains >= 100` | `prisma/schema.prisma` → `UserMissionProgress.longestChainCount` |
| III | **THIRTY DAYS** | 30 gün | `SignalProgress.currentStreak` | `AchievementsViewModel.swift` → `id:"streak-30"` | `StreakBadge.swift` → `case 30..<90 = .t5` |

**Slot I bir GRIND kapısı değil TAKVİM kapısıdır:** streak +1 için o UTC gününde
en az bir Omegatsu zinciri yeter (`lfa.socket.ts:212-219`). Yedi ayrı gün gelmek.
"Pencere Bir Kez Açılır" ile hizalı — telafi jetonu yok, atlanan gün 1'e döner.

⚠ **ÖLÇEK UYARISI:** `mission.progress.service.ts:11-12` `STREAK_LEVEL_2 = 316` /
`STREAK_LEVEL_3 = 640`. Sunucunun KENDİ seviye merdiveni 316/640 gündür. 7/30
eşikleri o merdivenin değil **rozet + başarım** merdiveninin rungları — doğru
aile bu, ama iki merdiven karıştırılmamalıdır.

---

## V. HAREKET SÖZLEŞMESİ

**Toplam yeni sürekli animasyon: SIFIR.** Odada `repeatForever` yoktur, Canvas
yoktur, per-frame iş yoktur. Kullanılan iki hareket de repoda ZATEN yaşayan
token'lardır — yeni bir maliyet SINIFI doğmaz:

| an | token | süre | travel | Reduce Motion hâli |
|---|---|---|---|---|
| kesik çipi seçilir / bırakılır | `RDLMotion.state` | 140 ms | **hayır** (yalnız renk + opaklık) | **AYNEN KALIR** — HIG ayrımı: travel olmayan hareket kısaltılmaz |
| günün operasyonu satırı gelir | `RDLMotion.reveal` | 220 ms | evet | `RDLMotion.honest(...)` kısa çapraz geçişe indirir |
| kısa liste satırları kademeli | `RDLMotion.staggerDelay(i)` | 35 ms × ≤6 = ≤210 ms | evet | aynı kapı |

**Kare bütçesi (dürüst hâl):** ölçülen bir sayı **yok**. iPhone Air taban
ölçümü bu kutuda alınamıyor, o yüzden **hiçbir yeni maliyet eklenmedi** —
maliyet eklemek yerine var olan token'lar yeniden kullanıldı. Yeni maliyet
isteyen tek kalem (kesik alındığında çalacak "mühür" seremonisi) **PARK-OLCUM**
ile park edildi. *"Muhtemelen ucuz"* diye eklemek bu deponun yasak listesindedir.

**Kutlama:** üretilmedi. Kesiğin karşılığı yoktur; karşılığı olmayan şey
kutlanmaz. Kutlama gerekirse `PnLCelebrationOverlay` grameri kanondur ve
achievement host'a bağlanır — izole ses gürültüdür.

**Yaşam döngüsü:** `repeatForever` olmadığı için durdurulacak bir şey de yok.
Nöbetin Y10 yasası bunu çiviler: `Anteroom/*.swift` içinde doğrudan
`withAnimation(` YASAK; `repeatForever` görülürse aynı dosyada `onDisappear`
ZORUNLU.

---

## VI. UX

**Yüzey:** `LFAGame.swift` — LFA EQUIPMENT sayfası, **PLAY butonunun ÜSTÜ**.
Sıra: hero → STATS → **① TODAY'S OPERATION** → EQUIPMENT (② kısa listenin
seçicisi buradan açılır) → **③ THE CUT** → BADGE PASSIVE → PLAY.

**Dokunuş sayısı:**
- Günün operasyonunu okumak: **0 dokunuş** (sayfa açılır açılmaz görünür).
- Kesik seçmek: **1 dokunuş** (çip). Geri almak: **1 dokunuş** (aynı çip).
- Kısa listeyi süzmek: **1 dokunuş** slot → **1 dokunuş** sıralama çipi.

**Boş durumlar (çıplak "yok" yasak — sebep + yönlendiren buton):**
- Operasyon gelmediyse: *"Today's operation has not arrived / The board is
  fetched when you open this room. The connection did not answer."* + **Read the
  board again**.
- Kısa liste boşsa: *"Nothing on the shortlist / Gear comes from finished
  chains. Complete an Omegatsu and the first drop lands in your inventory."* +
  **Open Laser Focus Again** (kanonik tek ses: drop'un kaynağı Omegatsu'dur).
- Kesik seçilmemişse boş DEĞİL: **NO CUT** çipi *"Enter with everything you own.
  This is the honest default."* — varsayılan bir eksiklik değil bir seçimdir.

**Erişilebilirlik:**
- Her kesik çipi ≥ **44pt** hedef alanı; `.accessibilityAddTraits(.isButton)` —
  tap jesti VoiceOver'a **DÜĞME** der.
- Operasyon kartı `accessibilityElement(children: .combine)` + tek cümle:
  *"Today's operation. Target 50 chains. Purse ×0.5."*
- Seçili çip yalnız renkle değil `anteroom.a11y.cut.selected` ile de duyurulur —
  renk tek başına durum taşımaz.

**Görsel dil ayrımı (somut token):**
| ne | edinim | token | hex |
|---|---|---|---|
| kısa liste rozeti (envanter = LFA drop'uyla kazanıldı) | **kazanılan** | `Color.brandGold` | `#FFD700` |
| duruş slotu kapısı (streak/zincirle kazanılır) | **kazanılan** | `Color.brandGold` | `#FFD700` |
| günün operasyonu (herkese aynı veri) | açık | `Color.brandCyan` | `#2DD4A8` |
| kesik çipleri (herkese açık, karşılığı yok) | açık | `.colorTextDark` | — |

Bu sistemde **satın alınan hiçbir parça yoktur**; nöbetin Y3 yasası
`edinim = "satin-alinan"` gören ilk kalemde kırmızı yanar.

**Sahte aciliyet yok:** geri sayım yok, "son şans" yok. Tek zaman cümlesi bir
ROTASYON beyanıdır: *"It rotates at 00:00 UTC."* (canlı emsali
`quest.strip.empty.body`).

---

## VII. NÖBET ve MUTASYON KARNESİ

`tools/numbers/anteroom_icerik_guard.py` — **on yasa**: Y1 kanalsız içerik yok ·
Y2 kanal kanıtı canlı (ROL sorgusu, varlık değil) · Y3 kazanılan ≠ satın alınan ·
Y4 ölü varış yok · Y5 LFA donuk · Y6 sahte aciliyet yok · Y7 sakinleştirme dili
yasak · Y8 ad çakışması · Y9 dil paritesi + [K] mührü · Y10 hareket kapısı.

M0 yeşil (18 kalem · 88 dize · 1 swift). **8 mutasyon + 2 kontrol, 10/10:**

```
MA1 kesikten `kanal` silinir            → 🔴 Y1
MA2 kesiğe skora_etkisi='+%10'          → 🔴 Y5
MA3 `acik` kaleme brandGold             → 🔴 Y3
MA4 park edilmiş duruşa yüzey           → 🔴 Y4
MA5 EN dizesine 'Last chance … Hurry'   → 🔴 Y6
MA6 EN'de kesik başlığı 'THE VOW'       → 🔴 Y8
MA7 TR'den bir anahtar silinir          → 🔴 Y9
MA8 dedektör körleştirilir (VAKUM)      → 🔴 vakum kapısı
MK1 meşru metin düzeltmesi              → 🟢 KALDI
MK2 Swift YORUMUNA withAnimation(       → 🟢 KALDI  (yorum kodu taklit eder)
```

Yedekler mutasyondan **önce** `karne/anteroom/yedek/` altına yazıldı; geri
yükleme sonrası taban yeniden 🟢.

### 🔴 Bu turda BULUNAN bir tuzak — aletin kendi kanıtını kirletmesi

`tools/nobetler.sh` nöbetleri **diskten mekanik olarak** keşfediyor: çıkışını
doğrudan `main()` dönüşüne bağlayan tek satırlık deseni taşıyan her
`tools/**/*.py` bir nöbet SAYILIR ve koşulur. `anteroom_mutasyon.py` ilk hâlinde
o deseni taşıyordu ⇒ **her nöbet süpürmesinde otomatik koşup dört kaynak
dosyayı mutasyona uğratacaktı**; üstelik koşucu 8 çekirdekle PARALEL koştuğu
için başka bir nöbet o mutasyonlu ağacı okuyup sebepsiz kırmızı yanacaktı.
Desen kırıldı; dosya artık `YARDIMCI` kovasında — koşulmaz ama **sayılır**.

Ve ilk düzeltmem yetmedi: açıklama yorumu yasak deseni **alıntılıyordu** ve
koşucunun `grep`'i yorumu koddan ayırmıyor. Yorum kodu taklit eder; jeton
yorumdan da silindi (ölçüldü: dosyada 0 isabet).

---

## VIII. ÜÇÜNCÜ DALGA — KANIT DALGASI (2026-09-10, akşam)

**Bulunan hâl:** v2 dalgası (çalışma kopyası, 23:20–23:26) kısa liste süzgecini
CANLIYA indirdi (`Anteroom/AnteroomShortlist.swift` + `LFAItemEquipSection.swift`
seçicisi), nöbeti 13 yasaya çıkardı ve başlığına MA9–MA12'yi yazdı — ama
(a) o dört mutasyonu hiçbir betik uygulamıyordu, (b) v1 betiğinin MA8'i v2
nöbetinde artık olmayan bir satırı arıyordu (sessizce uygulanmaz → yeşil kalır;
yeşil kalan mutasyon kanıt değildir), (c) Swift hiç derlenmemişti — tam build
başka hattın dosyasında öldü (`karne/anteroom/build-2026-09-10.log` →
`KanitRafiView.swift:176`). v2 dosyalarına DOKUNULMADI: beklenmediği hâlde
değişik bulundu ve aynı ağaçta başka ajanlar canlıydı (23:31'de altı dosya daha
değişti). Bu dalga yalnız YENİ dosya açtı.

| ne | dosya | sonuç |
|---|---|---|
| Kısa liste fikstürü — GERÇEK `AnteroomShortlist.swift` + GERÇEK `Model/LFAEquipment.swift` + stub, `swiftc` ile derlenip KOŞTU | `tools/numbers/anteroom_kisa_liste_guard.py` (+ `anteroom_kisa_liste_probe.swift`, `anteroom_kisa_liste_probe_stub.swift`) | **29 iddia, 0 düşen.** 7 yasa: MOTOR AYNASI · MEVCUT TÜR · KİMLİK · TEK BİRİM · BÜYÜKTEN · NİL SEVİYE · YABANCI KOD. Vakum tabanı 26. |
| Fikstür mutasyonu — gölge kopya, canlıya yazmaz | `tools/numbers/anteroom_kisa_liste_mutasyon.py` → `karne/anteroom/kisa-liste-mutasyon-2026-09-10.txt` | **8/8.** MS1 tür icadı → MOTOR AYNASI · MS2 ters sıra → BÜYÜKTEN · MS3 nil süzgeç boşaltır → KİMLİK · MS4 adaysız çip → MEVCUT TÜR · MS5 süzmeden sırala → TEK BİRİM · MS6 nil=10 → NİL SEVİYE · K1/K2 derlendi, YEŞİL kaldı |
| İçerik nöbeti kum havuzu — nöbet + girdiler geçici dizine AYNI düzenle kopyalanır, canlıya yazılmaz | `tools/numbers/anteroom_v2_mutasyon.py` → `karne/anteroom/mutasyon-v2-2026-09-10.txt` | **19/19.** MA1–MA7 (v1 gerileme) · **MA8e BULGU** (v1 MA8 bayat: UYGULANMADI) · MA8 vakum (v2 satırı) · MA9 → Y11 · MA10 → Y12 · MA11/MA12 → Y13 · MK1–MK3 yeşil (MK3 "today's operation" — Y11 sınırı) · MD0 v3 delta birleşimi yeşil · MD1 → Y3 · MD2 → Y4 |
| v3 içerik deltası (bekleyen) | `ContentPacks/anteroom/anteroom-icerik.v3-delta.pending.json` | `tanima_kaydi` ×3 (kanal `tanima-user-record`, kazanılan/brandGold, PARK-SUNUCU, yüzey null) · `park_gerekceleri_ek` · hareket sözleşmesi v3 · UX v3 · depolama reçetesi · EN/TR dizeler (parite MD0 ile kanıtlı) · kopyalanmayacaklar eki |

**Karar çatalı — karar KAPANDI, uygulama PARK.** v2 "tanınma kaydı yazılsın mı"
sorusunu SKILL'e bırakmıştı; brifing zaten karar vermiş: *"tanınma yüzeyi
UserRecord rekor defteri … duruşun kanıtı BURAYA çapalanır"* (TME duruş defteri
REDDEDİLDİ, çift karanlık). v1'in *"Nothing records this. That is the point."*
cümlesi BUGÜN doğrudur (kayıt yok) ve sunucu yazımı indiği gün YALAN olur —
o gün `anteroom.cut.notice.recorded` ile DEĞİŞTİRİLİR, yan yana durmaz. Yazım
noktası `lfa.socket.ts` koşu-sonu dalı + `REKOR_ANAHTARLARI`'na 3 anahtar;
sunucu ağacı (kusak-0) bu turda başka ajanlarca canlıydı (23:31'de `prisma
migrate` koşuyordu) → **PARK-SUNUCU**. İçerik tam; yazım inince Y4 yüzey ister.

**Hareket (v3):** taban artık VAR ve KIRMIZI — `karne/perf-taban-2026-08-22/OLCUM.md`,
build 360 · iPhone Air · Release: **min fps 107** (kapı ≥110 ✗) · **hitch ORT
14,5 ms/s** (kapı ≤5 ✗); LFA sekmesi OLCULEMEDI. PARK-OLCUM'un gerekçesi
"ölçemedik"ten "ölçtük, bütçe zaten aşılmış"a döndü; efekt inme sırası OLCUM.md'de
(önce BLOK A, sonra önce/sonra otomatik örnek). Canlı çipler: **0 animasyon ·
0 zamanlayıcı · 0 kare-başı iş**; tek hareket `LFAPressStyle` (GPU katmanı, sınıf
iddiası — ölçülmüş sayı değil); Reduce Motion AYNI; yaşam döngüsü yok (Y10).

**Kalan (niye):** oda kapısı `AnteroomGate` ULAŞILAMAZ — OMURGA kararı, Y13 üçünü
birlikte ister (spec satırı → çağıran → `yuzeyler.json` halkası); `Localizable.strings`
de bu turda başka hatta değişikti, oda dizeleri `.pending`de · duruş slotları
PARK-DEPOLAMA (yeni tablo `UserLoadoutPreset`; reçete deltada, `schema.prisma`
paylaşımlı) · tanınma kaydı PARK-SUNUCU · v2 dosyaları + bu delta ana oturumun
birleşimini bekliyor (`_birlesim` adımları deltada) · `anteroom_mutasyon.py` (v1)
MA8 satırı v2'ye göre güncellenmeli ya da v2 kum havuzu betiği kanonik sayılmalı.
