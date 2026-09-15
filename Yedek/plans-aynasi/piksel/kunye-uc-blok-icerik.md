# KÜNYE — ÜÇ BLOK · ÜRETİLEN İÇERİK + HAREKET + UX

**Tarih:** 2026-09-10 · **Hat:** 21.6 (LFA'nın ETRAFINA, içine değil)
**Kod:** `src/features/items/kunye/` (3 yeni dosya) ·
**Nöbet:** `tests/kunye/kunye-uc-blok.test.ts` (28 test, DB'siz, M0 🟢)
**Mutasyon karnesi:** `kunye-uc-blok-mutasyon-yedegi.md` (5 mutasyon 🔴 + kontrol 🟢)

> **Tez:** Künye bir REKLAM değil bir SÖZLEŞMEDİR. Vaat edilen her satırın
> arkasında işleyen bir dal vardır; olmayanın yerinde dürüst sessizlik durur.

---

## ① İÇERİK

### 1.1 Mantra ve başlıklar — [K] çevrilmez

| Alan | Metin |
|---|---|
| Mantra | **"No line here is a promise. Every line is a branch that runs."** |
| Blok ① | `WHAT IT DOES` |
| Blok ② | `THE RUNG` |
| Blok ③ | `WORTH` |

Dil sınıfı gerekçesi: emsal `RelicLore.swift:57-84` + `MantraVault.swift:42-48` —
bu satırlar bir şey ANLATMAZ, İMZALAR; ustanın sesi tek dilde konuşur.
Blok cümleleri ise ANLATIR ⇒ [Ç] çevrilir (F3.1).

### 1.2 Blok ① — NE YAPAR · cümle ELLE YAZILMAZ, DALDAN TÜRETİLİR

Şablon `{n}` motorun **okuduğu** sayıyla dolar (vitrinin bastığı sayıyla değil).
Örnek basamaklar: **+0** · **Paragon +0** (iç 10) · **Ancient +0** (iç 1010).

| Eşya | Motor alanı (kanıt) | +0 | P+0 | A+0 | EN | TR |
|---|---|---|---|---|---|---|
| ATACK_MASTER | `comboDamageBonus` · lfa.service | 0 | 10 | 1010 | Every strike carries +{n} combo. | Her vuruş +{n} combo taşır. |
| APS_MASTER | `cpsMasterLimit` · lfa.service | 0 | 10 | 1010 | Bonus damage equal to your APS, ceiling {n}. | APS'in kadar bonus hasar — tavan {n}. |
| OMEGATSU_MASTER | `omegatsuItemMulBN` · lfa.redis | ×1 | ×10 | ×1010 | Inside Omegatsu the chain multiplies ×{n}. | Omegatsu içinde zincir ×{n} katlanır. |
| FIRE_MASTER | `fireStackLimit` · lfa.redis | 0 | 10 | 1010 | Holds up to {n} embers. Ten APS feeds one. | En çok {n} köz taşır. On APS bir köz besler. |
| PRISM_REFRACTOR | `phaseBaseMul` · lfa.redis | ×10 | ×20 | ×1020 | Omegatsu phase base rises from ×10 to ×{n}. | Omegatsu faz tabanı ×10'dan ×{n}'e çıkar. |
| ULTIMATE_MASTER | `p1xBonusPercent` · lfa.service | %20 | %70 | %1070 | Ultimate pays +{n}% P1X. | Ultimate +%{n} P1X öder. |
| KEYBOARD | `resolveKeyboardMultiplier` · deployment | ×1 | ×11 | ×1011 | Opens positions at ×{n}. Without it, no position opens at all. | Pozisyonları ×{n} ile açar. O olmadan hiçbir pozisyon açılmaz. |
| REFINE_MASTER | `effectiveRefineMasterLevel` · refinement | +0 | +10 | +1010 | Reforges anything standing at +{n} or below. It is exempt from its own gate. | +{n} ve altındaki her parçayı dövebilir. Kendi kapısından muaftır. |

### 1.3 Blok ① — UYUYAN hâl (dal VAR, bu basamakta çıktı YOK)

🔴 **Bu hâl bir süs değil, ölçülmüş bir gerçek:** 0. gün hediyesi
`addUserItemByCode(..., level 0 ...)` ile gelir ⇒ **FIRE_MASTER ilk gün köz
tutmaz** (`while (… && fireStacks < fireStackLimit)` hiç dönmez). Söylenmezse
sessiz kayıptır. Zero Law: sayaç kımıldamadıysa rakam değil **KELİME** durur
(`NOT YET`).

| Eşya | EN | TR |
|---|---|---|
| ATACK_MASTER | At this rung it adds nothing to a strike. The next rung does. | Bu basamakta vuruşa hiçbir şey eklemiyor. Sonraki basamak ekliyor. |
| APS_MASTER | Its ceiling is closed at this rung. Speed earns nothing extra yet. | Tavanı bu basamakta kapalı. Hız henüz fazladan bir şey kazandırmıyor. |
| OMEGATSU_MASTER | Inside Omegatsu it multiplies ×1 — the chain is unchanged at this rung. | Omegatsu içinde ×1 katlar — bu basamakta zincir değişmiyor. |
| FIRE_MASTER | It holds no ember at this rung — the fire is lit one rung up. | Bu basamakta köz tutmuyor — ateş bir basamak yukarıda yanıyor. |
| PRISM_REFRACTOR | Phase base stays at ×10 here. Every rung adds exactly one. | Faz tabanı burada ×10 kalıyor. Her basamak tam olarak bir ekliyor. |
| REFINE_MASTER | It reforges only what stands at +0 — and itself, which is exempt. | Yalnız +0'da duranı döver — bir de kendini, o kapıdan muaf. |

*(ULTIMATE_MASTER ve KEYBOARD'ın UYUYAN hâli YOKTUR: ikisi de +0'da canlı —
%20 P1X ve ×1 kaldıraç kapısı.)*

### 1.4 Blok ① — DÜRÜST SESSİZLİK (dal YOK)

**Ölçüm:** kademeli drop havuzu 23 non-consumable eşya; **8'i** canlı dal
taşır (%35), **15'i** taşımaz (%65) — yani düşen her 3 eşyadan 2'si künyede
stat cümlesi **BASAMAZ**. Deponun kendi deyimi: *"non-master, non-function
equipment"* (`tier-grant.config.ts:71`).

| Sebep | EN | TR |
|---|---|---|
| KOZMETIK_SET | Identity, not power. It changes what the board sees, never what you hit for. | Güç değil kimlik. Tablonun gördüğünü değiştirir, vurduğun sayıyı asla. |
| ISLEVSIZ_DONANIM | No working stat stands behind this one. Metal and history — nothing is hidden. | Bunun arkasında işleyen bir stat yok. Demir ve tarih — gizlenen bir şey yok. |

⚠ Hiçbiri özür dilemez, hiçbiri "yakında/soon" demez. `SideMenuView`in kendi
dersi: *"'SOON' zımni vaatti."* Nöbet C bu kelimeyi kırar (M3 kanıtı).

### 1.5 Blok ② — KADEME MERDİVENİ

Kilitli satır **SİLİNMEZ**, şartıyla durur ve şart **deterministiktir**.

| Alan | EN | TR |
|---|---|---|
| Şart | Next rung {tier} +{lvl} · {p1x} P1X + {gold} GOLD · Reforge Fire +{fire} or higher | Sonraki basamak {tier} +{lvl} · {p1x} P1X + {gold} GOLD · Reforge Fire +{fire} ve üzeri |
| Garanti yolu | Guaranteed path: an equal-rung sacrifice + {boost} Boost Scroll → 100%. | Garantili yol: eşit basamakta bir kurban + {boost} Boost Scroll → %100. |
| Garanti yok | No 100% path exists at this rung with the legal maximum. | Yasal azamiyle bu basamakta %100 yolu yok. |
| Merdiven dışı | This one does not climb. The mark it fell with is the mark it keeps. | Bu parça tırmanmaz. Düştüğü damgayla kalır. |

Bedel formülü (okunur, üretilmez): `p1x = nextLevel × 2.000.000.000` ·
`gold = nextLevel` ⇒ +0→+1: **2.000.000.000 P1X + 1 GOLD** · +10→+11:
**22.000.000.000 P1X + 11 GOLD** · +1010→+1011: **2.022.000.000.000 P1X +
1011 GOLD**.

🔴 **"Merdiven dışı" bir kusur değil bir gerçektir:** `buildPreview`
`ITEM_BLUEPRINTS` anahtarı ister, yoksa **400 `NOT_REFINEABLE`** döner. Yani
Ancient damgasıyla düşen bir `ITM_007` o damgayı taşır ama **tırmanmaz** —
oyuncu bunu harcamadan ÖNCE bilmeli.

### 1.6 Blok ③ — DEĞER

| Alan | EN | TR |
|---|---|---|
| İkinci kopya (merdivenli) | A second copy is not clutter. It is the next rung of this same relic. | İkinci kopya fazlalık değildir. Aynı parçanın bir sonraki basamağıdır. |
| İkinci kopya (merdivensiz) | A second copy stacks. It feeds no rung, because this one has no ladder. | İkinci kopya istiflenir. Hiçbir basamağı beslemez, çünkü bunun merdiveni yok. |

Kurban kuralı kaynaktan: `sacrificeItem.itemId !== targetItem.itemId` reddedilir
⇒ kurban **kendi türünün** merdivenine gider. Takılı parça kurban edilemez;
tek kopyalı yığın kendini yakamaz.

### 1.7 KAZANIM KANALLARI (kanalsız içerik ÜRETİLMEZ)

Liste **elle yazılmaz, havuzdan türetilir** — havuzlar `consumable: false`
ile kurulduğu için her non-consumable eşya iki kanal taşır:

| Kanal | Kanıt | Garantili? |
|---|---|---|
| SIRALAMA_DILIMI | `lfa-leaderboard-reward.worker.ts#startLFALeaderboardRewardWorker` (cron `0 0 * * *`) | ✅ ilk 25 |
| LFA_DROP | `lfa.drop.ts#resolveTieredDrop` | ❌ RNG, oran basılır |
| LFA_BASIC_DROP | `lfa.drop.ts#resolveBasicDrop` | ❌ RNG (%1,00 taban) |
| ERKEN_KULLANICI | `early-user-reward.service.ts#EARLY_USER_REWARD_ITEMS` (3 kod) | ✅ 0. gün |

⚠ **Misafir istisnası:** `if (!user?.email) return` ⇒ misafir 0. gün ödülü
ALMAZ; künyesi boştur ve boş hâl `LockedRelicTile` silüetine düşer.

### 1.8 LORE — YENİ LORE ÜRETİLMEDİ

`RelicLore.swift` 41 satırı ZATEN kazınmış kimlik-lore taşıyor ve [K] mühürlü.
Künye o katmanın **devamıdır, ikizi değil**: lore İMZALAR, künye SÖZLEŞİR.
İkinci bir lore sözlüğü yazmak, ilk yeni eşyada sessizce ayrışırdı.

---

## ② HAREKET / EFEKT

### 2.1 Karar: YENİ MALİYET SINIFI EKLENMEDİ

Bu turda üç kalemde verilen kararın aynısı: **taban ölçümü yokken görsel
maliyet eklenmez.** Künye, deponun ZATEN sevk ettiği hareket token'larını
kullanır; yeni bir efekt sınıfı doğurmaz.

| Aşama | Token | Kaynak süre |
|---|---|---|
| Sayfa girişi | `RDLMotion.akici(.panel)` | spring 0.34 / damping 0.86 |
| Üç bloğun varışı | `RDLMotion.reveal` | easeOut 0.22 |
| Kademe | `RDLMotion.staggerDelay(i)`, i∈{0,1,2} | 0 / 35 / 70 ms |

Kademe toplamı **70 ms** ve panelin kendi 340 ms'inin İÇİNDE biter ⇒ iki
animasyon değil **tek jest** (RDLMotion yasası 1). Ekran girişi başına
`.ceremony` sınıfı animasyon **sıfırdır** (yasa 2 zaten bir tane izin
veriyordu; künye onu harcamıyor).

### 2.2 Kare bütçesi — neye dayanarak

Animasyonlanan özellik **yalnız `opacity` + 6pt `offset`**, üç adet
ZATEN-YERLEŞTİRİLMİŞ alt ağaçta. Yeni metin ölçümü yok · görsel çözme yok ·
`blur` yok · `shadow` yok · animasyonlu gradient yok · `TimelineView`/`Canvas`
yok · `repeatForever` yok. Bu, deponun akordiyon varışının (`RDLMotion.reveal`,
sevk edilmiş) **birebir aynı şeklidir** ⇒ **yeni maliyet sınıfı yok**; per-kare
ek iş 3 interpolasyondan ibaret.

🔴 **ms rakamı İDDİA EDİLMİYOR.** Cihaz izi (iPhone Air, 120 Hz, 8,33 ms ana
iş parçacığı) olmadan bir ms yazmak "muhtemelen ucuz" demektir ve bu deponun
yasak listesindedir. Bu yüzden **ölçüm isteyen her efekt PARK edildi:**

| Park edilen | Niye |
|---|---|
| Tier ışığı süpürmesi (locked satırda shimmer) | süregiden animasyon = ölçüm ister |
| Rozet parlaması (brandGold pulse) | `repeatForever` sınıfı; taban ölçümü yok |
| Kilitli satırda nefes (breathPeriod 4.0 s) | idle maliyeti ölçülmedi |

### 2.3 Reduce Motion — dürüst hâl

Kapı ZATEN tek: `RDLMotion.honest(...)` travel animasyonunu 0.12 çapraz-geçişe
indirir. Künyede:

- Kademe **iptal** (üç blok aynı anda gelir), geçiş 0.12 s çapraz-geçiş.
- **İçerik BİREBİR AYNI.** Hareketin içinde HİÇBİR bilgi yok: sıra, şart,
  sayı, rozet — hepsi durağan hâlde de okunur. Reduce Motion açıkken künye
  eksilmez, **hızlanır**.
- Boşluk gösterilmez; `disablesAnimations` ile snap eder.

### 2.4 Yaşam döngüsü

`repeatForever` YOK ⇒ durdurulacak bir şey yok. Sayfa kapanınca durum sıfırlanır
(`onDisappear`), yeniden açılışta kademe baştan koşar. **Kutlama YOK ve bu bir
karar:** künye bir ödül değil bir SİCİL. İzole bir ses/kutlama eklemek
"clutter" yasasını çiğnerdi; ödül anları zaten achievement host'ta.

### 2.5 LFA'ya dokunulmadı

Tap zone'a gesture **eklenmedi**. LFA'nın hiçbir mekaniği okunmadı-yazılmadı;
künye yalnız motorun ZATEN ürettiği sayıyı **okuyup cümleye çeviriyor**.

---

## ③ UX

### 3.1 Yüzey ve dokunuş

| Yol | Dokunuş |
|---|---|
| Envanter satırı → künye | **1** |
| Profil → Envanter → künye | **2** |
| Sahip olunmayan eşya (`LockedRelicTile`) → menü | **1** (menü zaten KANAL söyler: "Win in LFA" / "Find in Market") |

Künye, `InventoryPageItem` satırının **detay yaprağıdır**; satırın kendisi
değişmez (kanıtlanmış kod aynen kalır — `LockedRelicTile`in `codexRow`a
dokunmama kararının aynısı).

### 3.2 Üç blok, ekranda sıra

```
┌────────────────────────────────────────────┐
│ [ikon]  ITEM NAME            ×3   ▲        │  ← mevcut satır dili
│ ANCIENT +0                        ★brandGold│  ← ★ YALNIZ kazanılmışta
├────────────────────────────────────────────┤
│ WHAT IT DOES                               │  ① dal cümlesi / UYUYAN / SESSİZ
│ Holds up to 1,010 embers. Ten APS feeds one│
├────────────────────────────────────────────┤
│ THE RUNG                                   │  ② merdiven + KİLİTLİ satır
│ Ancient +0  →  Ancient +1                  │
│ 2,022,000,000,000 P1X + 1011 GOLD          │
│ Reforge Fire +1010 or higher               │
│ Guaranteed path: equal-rung sacrifice      │
│ + 5 Boost Scroll → 100%                    │
├────────────────────────────────────────────┤
│ WORTH                                      │  ③ kopya · kurban · set
│ 3 copies · 1 reserved                      │
│ A second copy is not clutter. It is the    │
│ next rung of this same relic.              │
│ EARNED · Leaderboard · Ancient             │  ← etiket YALNIZ kazanılmışta
└────────────────────────────────────────────┘
```

### 3.3 Kazanılan ≠ satın alınan — somut token

| Durum | Rozet | Token | Etiket satırı |
|---|---|---|---|
| `EARNED_RANK` / `EARNED_DROP` / `EARNED_EVENT` | ★ basılır | **`Color.brandGold`** (kanon) | `sourceLabel` basılır |
| `PURCHASED_CASH` / `PURCHASED_GOLD` / `GRANT_SUB` | **rozet YOK** | — (nötr: `colorTextDark`) | **satır YOK** |
| `UNKNOWN` (göç) | **rozet YOK** | — | **satır YOK** — kanıt uydurulmaz |

⚠ Satın alınana **gri bir rozet** verilmez: gri rozet de bir rozettir ve kanıtı
taklit eder. Yokluk, nötrlüğün tek dürüst biçimidir.

### 3.4 Boş durum

- **Misafir / 0. gün / hiç eşya yok:** envanter beyaz ekran DEĞİL,
  `LockedRelicTile` silüetleri gösterir; her silüetin menüsü **kanalı**
  söyler. Künye açılmaz çünkü okunacak sicil yoktur — ve bu dürüst.
- **Kart var, dal yok:** blok ① sessizlik cümlesi (1.4), blok ② "tırmanmaz",
  blok ③ kopya sayısı. Üç blok da DOLU görünür; hiçbiri boş bırakılmaz.

### 3.5 Erişilebilirlik

- Satırın açılış jesti VoiceOver'a **DÜĞME** der
  (`.accessibilityAddTraits(.isButton)`), etiket: *"<isim>, Ancient +0,
  earned"*.
- Kapatma düğmesi ve "Reforge önizlemesi" bağlantısı **≥44pt**.
- Rozet salt-görsel değil: `accessibilityLabel` "Earned · Leaderboard".
- Sayılar monospaced (RDL HUD dili), yüzde ve çarpan işaretleri sesli okunur
  biçimde yazılır (`×1,010` → "times one thousand ten").

### 3.6 Sahte aciliyet YOK

Geri sayım yok · "son şans" yok · "sadece bugün" yok · stok/kıtlık sayacı yok.
Nöbet C bu sözlüğü tarar ve M3 mutasyonuyla kırıldığı kanıtlandı.

---

## ④ ALMADIKLARIMIZ (kopyalama değil ilke-çıkarma)

1. **Stat enflasyonu ALINMADI** (ref. HP 346199 · ATK 33223 · güç 6183K):
   büyük sayı derinlik değil gürültüdür; LFA'nın çiğ APS sıralaması bu dile
   yapısal olarak kapalı.
2. **Künyeye "satın al" kapısı KONMADI** (ref. 12/64/65 paket künyeleri):
   künye vitrin değil sicildir. Nöbet F çıktıda satış alanı arar ve boş bulur.
3. **"Öncesi/sonrası" tablosu Reforge bedel ekranına TAŞINMADI** — o yüzey
   başka bir hattın elinde (çakışma listesi); bu aday yalnız envanter künyesi.
4. **Kilitli satır "şansla açılır" diye YAZILMADI:** her şart deterministik ve
   oynanarak karşılanabilir; garanti yolu SAYIYLA basılır.
5. **Özel isim / ikonografi / hamle adı ALINMADI.** Dil kendi evrenimizin:
   odak · sabır · zincir · eşik · döngünün ortası.

---

## ⑤ iOS KOPYA ANAHTARLARI — PARK (sebep ÖLÇÜLDÜ)

Aşağıdaki anahtarlar `Localizable.strings`e girecek. **Bu turda YAZILMADI:**
`en.lproj` 00:03'te, `tr.lproj` 00:06'da değişti (ölçüm anı 00:07) ⇒ dosya
şu anda **başka bir ajanın elinde**; yazmak onun işini sessizce ezerdi.
Metinlerin tamamı yukarıdaki tablolarda hazır.

```
kunye.header.does      = "WHAT IT DOES"        [K]
kunye.header.rung      = "THE RUNG"            [K]
kunye.header.worth     = "WORTH"               [K]
kunye.mantra           = "No line here is a promise. …"  [K]
kunye.silent.cosmetic  = 1.4 KOZMETIK_SET      [Ç]
kunye.silent.nofunction= 1.4 ISLEVSIZ_DONANIM  [Ç]
kunye.rung.condition   = 1.5 Şart              [Ç]
kunye.rung.guaranteed  = 1.5 Garanti yolu      [Ç]
kunye.rung.noPath      = 1.5 Garanti yok       [Ç]
kunye.rung.noLadder    = 1.5 Merdiven dışı     [Ç]
kunye.worth.secondCopy = 1.6 (iki varyant)     [Ç]
kunye.does.<ITEM>      = 1.2 / 1.3 (8 + 6)     [Ç]
```
