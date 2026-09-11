# THE WAY IN — kilit/anahtar ağı içerik paketi

> **tür:** yeni-sistem · **hat:** 21.6 · **tarih:** 2026-09-11
> **satılır mı:** HAYIR · **hareket:** PARK-OLCUM (taban kırmızı)
> **tek kaynak:** `ContentPacks/kilit-anahtar-agi/kilit-anahtar-agi-icerik.json`

---

## İLKE

Bir sistemdeki ilerleme, başka bir sistemin **AÇIK YAZILI** anahtarıdır. Kilit
gizlenmez: kapının üstünde hem anahtarın **ADI** hem o anahtarın **İLERLEMESİ**
(X/Y) durur. Oyuncu bir yerde ilerlerken başka bir kapının açıldığını **GÖRÜR**.

**Mantra (EN, iki dilde AYNEN):** *"Every door says what opens it. — The Reader"*
**Kural (EN):** *"No lock here is shortened by time. Nothing here counts down."*

---

## ⓪ ÖNCE İKİ DÜZELTME — BRİFİNGİN İKİ CÜMLESİ ÖLÇÜMDE ÇÜRÜDÜ

Görev metni kapı 1'i şöyle tarif ediyordu: *"LFA_CORE_SET = FIRE_MASTER +
APS_MASTER + OMEGATSU_MASTER"*. **Ölçüm bunu çürüttü ve içerik ölçüme uydu.**

### (a) 🔴 KAPI 1'İN CANLI KURALI ADLANDIRILMIŞ ÜÇLÜ DEĞİL, **SAYIM**

```
CANLI   src/features/v3-badge/badge.service.ts:23   REQUIRED_ITEMS = 3
        …:91  setComplete = equippedItems.length >= REQUIRED_ITEMS
              (equipped = o modüle ait TÜM takılı eşyalar, gameSlug='lfa')

ÖLÜ     src/features/lfa/badge/badge.blueprint.ts:32  BADGE_SETS
        requiredItemCodes: ['FIRE_MASTER','APS_MASTER','OMEGATSU_MASTER']
```

`BADGE_SETS` çalışma zamanında **HİÇBİR YERDEN OKUNMUYOR**: `src/` · `tests/` ·
`scripts/` ağacında tek isabet kendi dosyası; ikinci anma
`early-user-reward.service.ts:81`'deki **yorumdur** ve o yorum durumu zaten
itiraf ediyor — *"badge.blueprint.ts eski üçlüyü istemeye devam eder; bilinçli
ürün kararı"*.

⇒ Ağ üçlüyü koşul diye yazsaydı, oyuncuya **yalan** söylerdi: FIRE_MASTER +
REFINE_MASTER + MOMENTUM_LENS takan biri rozeti alır ama ekranda "1/3" görürdü.
Nöbet bunu iki yönden çiviler (**YASA-4**): içerikte üçlü koşul olarak
yazılamaz **ve** sunucuda biri `BADGE_SETS`'i bağlarsa nöbet kırmızıya döner —
o gün canlı kural değişmiştir ve bu içerik yeniden ölçülmelidir.

### (b) 🔴 VE KİLİT BUGÜN EKRANDA HİÇ YOK — ÖLÇÜLEN SESSİZ KAYIP

```
sunucu  /lfa/badge → { setComplete, setItems, activeBadge }        ← equippedCount YOK
iOS     LFABadge.swift:14  let equippedCount: Int                  ← opsiyonel DEĞİL
        LFAViewModel.swift:276  if case .failure = completion { /* silent */ }
        LFABadgeSection.swift:17  if let badge = lfaVM.badgeStatus  ← nil ⇒ HİÇBİR ŞEY
```

Swift `JSONDecoder` eksik anahtarda `keyNotFound` atar ve hatayı **tek alana
değil TÜM yanıta** yayar. Yani `LFABadgeSection`'daki X/Y çubuğu (`:100`
`"\(badge.equippedCount)/3"`, `:106` `progressBar`) **kodda VARDI, ekranda
YOKTU** — ve hata `/* silent */` dalında yutulduğu için kimse görmedi.

Bu ağın varoluş sebebi tam burasıydı; bu yüzden **üç satırlık sunucu
düzeltmesi bu turda yapıldı** (aşağıda §⑥) ve **YASA-16** aynı kusurun
sınıfını bir daha yakalar: *opsiyonel olmayan her alanın sunucuda bir YAZARI
olmalı.* Mevcut `decode_sozlesme_guard.py` bu sınıfı görmez — o, bölmeyle
üretilen alanın `Int` okunmasını arar. İki nöbet **farklı iki kusuru** tutar.

---

## ① İÇERİK

### İki kapı (bugün CANLI olan iki kapı — yeni kilit İCAT EDİLMEDİ)

| kapı | anahtar (ekranda) | kural | eşiğin kaynağı | açılan | sınıf |
|---|---|---|---|---|---|
| **THE THIRD SLOT** | `Equip %d LFA items. Any LFA item counts.` | sayım | `REQUIRED_ITEMS` | set rozeti + pasifi | kapasite |
| **THE TERMINAL DOOR** | `A Keyboard equipped in the Crypto slot.` | takılı mı | `KEYBOARD_ITEM_CODE` | Terminal'de pozisyon | tezgâh kalitesi |

**Kapı 2'nin ölçülen inceliği:** sahip olmak **yetmez**.
`resolveKeyboardMultiplier` `userItemEquipment`'ta `gameSlug='crypto'` arar;
yoksa `403 KEYBOARD_REQUIRED`. Bugün oyuncu bunu ancak **duvara çarpınca**
öğreniyor (`Market.swift:584 case .keyboardRequired`) — ağ o koşulu **önden**
yazar. Zorluk gizlenemez.

### Ağın kenarları — altı kenar, hepsi kod-kanıtlı (ve bir DÖNGÜ)

```
LFA Omegatsu ──resolveDrop──────────▶ eşya (olası anahtar)
      │                                    │
      ├─tickQuest OMEGATSU_COMPLETE─▶ Gold ─┤
LFA düşüşü ─tickQuest LFA_DROP─────▶ Gold ─┼──▶ Kervan (GOLD_PRICES) ──▶ anahtar
      │                                    │                                │
Terminal işlemi ─tickQuest TRADE_COMPLETE▶ Gold                             │
      ▲                                                                     │
      └──────────────── Terminal kapısı açılır ◀────── anahtar TAKILIR ◀────┘
```

Bu bir süs şeması değil: her ok bir dosya+sembol taşır ve nöbet (YASA-3) altı
rolü de sunucu ağacında arar; biri silinirse ağ **kırmızıya döner**.

### Kural satırları (oyuncuya görünen üç cümle)

| anahtar | EN | dayanak |
|---|---|---|
| `wayin.rule.time` | *No lock here is shortened by time. Nothing here counts down.* | iki kapının hiçbir yerinde süre/hızlandırıcı yok |
| `wayin.rule.copy` | *Earned or delivered, a key opens the same door. Only the earned one is gold.* | KEYBOARD abonelikle de geliyor — ifşa edilir, gizlenmez |
| `wayin.rule.read` | *A key you cannot hold yet is still written down.* | koşul kazanılmadan ÖNCE yazılıdır |

⚠ **`wayin.rule.copy` bir taviz değil bir ÖLÇÜM SONUCUDUR.**
`tier-grant.config.ts:91 ALL_FUNCTION_EQUIPMENT_CODES` içinde `'KEYBOARD'` var
ve üç kademede `bundle(…, 10, 1)` ile teslim ediliyor. Dolayısıyla metin
*"yalnız oynayarak kazanılır"* **DİYEMEZ**. Ayrımı **görsel dil** taşır:
brandGold yalnız `origin:'EARNED'` izli kopyaya (`lfa.drop.ts`
`kazanimIziniYukselt`), abonelikle geleni **kervanAltini** (nötr).

### Lore (TME tonu — sakinleştirme dili YOK)

> A door you cannot read is not difficulty; it is noise. Difficulty is a door
> whose key is written on it in plain letters and still takes you days. Read
> the key. Count the steps. Then decide whether you want what is behind it —
> **that decision is the training.**

### 🔴 ÇUBUK NEYİ GÖSTERİR — VE NİYE DÜŞÜŞ ŞANSINI GÖSTEREMEZ

`lfa.config.ts BASE_DROP_RATES` değerleri **yüzdedir** (`lfa.waterfall.ts:52
roll = Math.random() * 100`). Combo 0'da bir Omegatsu'nun takılabilir eşya
verme şansı toplam **%0,1108**; havuz ≈53 kalem üzerinde düzgün dağılımlı
(`lfa.drop.ts:143-157`) ⇒ **belirli** bir eşyanın düşme şansı ≈ **%0,002**.

Böyle bir sayıyı "ilerleme çubuğu" diye çizmek **sahte ilerlemedir**. Ağın
çubuğu bu yüzden yalnız **sayılabilir** şeyi çizer: takılı eşya sayısı ·
sahiplik · Gold. Rozet setinin gerçek eğrisi düşüş değil **GOLD**'dur
(35+55+90 = 180 Gold; günlük üç görev 150/200/150 bandında). **YASA-5** bunu
hem birim listesinde hem metinde denetler.

---

## ② HAREKET — `PARK-OLCUM`

**Taban ölçümü KIRMIZI** (`karne/perf-taban-2026-08-22/OLCUM.md`, build 360,
iPhone Air, 69 örnek): min fps **107** (kapı ≥110 ✗) · hitch **14,5 ms/s**
(kapı ≤5 ✗). Ölçülmemiş maliyet eklenmez ⇒ **efekt park, içerik ve UX sevk.**

| an | RDL yolu | travel | özellik | Reduce Motion hâli | yaşam döngüsü |
|---|---|---|---|---|---|
| kapı satırlarının varışı | `RDLMotion.akici(.reveal)` + `staggerDelay` | ✅ | opacity · offset 6pt | 120 ms çapraz-geçiş, **offset sıfırlanır**; görünen şey boşluk değil — aynı satırlar, tam opaklık, TAM METİN | tek-atış |
| kilitli → açık | `RDLMotion.honest(.state, travel: false)` | ❌ | opacity · saturation · token | honest kapısı **dokunmaz**; satır anında ve tam renkli | tek-atış, yalnız yenilemede |
| kapı açılma ANI | — | — | — | — | **BAĞLANMAZ** |

- **kare bütçesi:** `null` — bu oturumda cihazda ölçüm yapılmadı, bir ms
  **uydurulmaz**. **Sürekli maliyet 0 ms:** Timer yok · TimelineView yok ·
  Canvas yok · repeatForever yok · canlı abonelik yok.
- **kademe tavanı:** `0.035 × min(i, 6) = 210 ms` — RDLMotion'ın kendi
  `staggerCap`ı; bu hat yeni sayı icat etmedi.
- **repeatForever YOK ⇒ `onDisappear` İDDİA EDİLMEZ.** Olmayan bir döngüyü
  durdurma taklidi de bir yalandır (**YASA-10** bunu kırmızıya çeker).
- **Kutlama BAĞLANMAZ** — kapının açıldığı AN başka hatların tetiğinde (LFA
  drop · Omegatsu kartı · paket teslimi; çakışma listesi). Ağ bir **haritadır**,
  tören değil: sonradan bakılan yerde kutlama patlatmak izole ses = gürültüdür.
- **tören sayısı 0** · **tap zone teması 0** — LFA donuk, ağ onun ETRAFINDA.

---

## ③ UX

| kapı | yüzey | dokunuş | yeni ekran |
|---|---|---|---|
| THE THIRD SLOT | `ActivityView → LFABadgeSection`'ın hemen altı | 1 | yok |
| THE TERMINAL DOOR | Market / Terminal girişi — **403 duvarından ÖNCE** | 1 | yok |

- **Hedef alanı ≥ 44pt** — çekirdek `hedefAlaniPt` sabitiyle taşır, nöbet iki
  yerde ayrışmayı yakalar (YASA-11).
- **VoiceOver:** satır bir **DÜĞME** (`isButton`). Etiket ad + durum +
  **anahtar** + **ilerlemeyi** birden söyler:
  `"%1$@. Locked. Key: %2$@. Progress %3$@."` — ipucu dokunuşun nereye
  gittiğini yazar.
- **Boş durum:** sayaç 0 iken **rakam basılmaz**; `ZeroLaw.toTarget` /
  `ZeroLaw.notYet` kelimesi gelir (doktrin 2. kural — SIFIR YOK). Sözlük
  çekirdekte **kopyalanmaz**, parametreyle gelir (YASA-12).
- **Kilitli satır GİZLENMEZ ve soluklaştırılıp okunmaz hâle getirilmez:**
  kilitli satırın punto ve yüksekliği açık satırla AYNIDIR.
- **Görsel dil ayrımı (somut token):**
  `kazanılmış → Color.brandGold (FFD700)` · `teslim edilmiş/satın alınan →
  Color.kervanAltini (FACC15)` — `Color.swift`'in kendi cümlesi: *"brandGold
  ASLA … bu SATIN ALINABİLİR tarafın sarısıdır"* · `kilitli →
  Color.brandMuted (94A3B8)`.
- **Sahte aciliyet YOK:** geri sayım yok, "son şans" yok, "hızlandır" yok.

---

## ④ NÖBET — `tools/numbers/kilit_anahtar_agi_icerik_guard.py`

**17 yasa + vakum kapısı.** M0: `✅ TEMİZ — 2 kapı · 6 kenar · 5 kanal ·
25 dize · 17 ayna · çekirdek 30 iddiayla KOŞTU`.

| yasa | neyi çiviler |
|---|---|
| **YASA-0** | VAKUM — kaynak yoksa/boşsa, sunucu ağacı yoksa **KIRMIZI** (ölçememek başarı değildir) |
| **YASA-1** | KANALSIZ İÇERİK YOK — her kapı ve kenar bir kazanım kanalı adı taşır |
| **YASA-2** | KANAL KANITI — kanalın **ROLÜ** sunucuda bulunur (varlık değil rol) |
| **YASA-3** | AYNA — eşik · fiyat · görev ödülü · altı kenar rolü sunucudan doğrulanır |
| **YASA-4** | ÖLÜ DEFTER EKRANA YAZILAMAZ — üçlü koşul olarak yazılamaz; `BADGE_SETS` bağlanırsa kırmızı |
| **YASA-5** | SAHTE İLERLEME YOK — çubuk olasılık/süre gösteremez |
| **YASA-6** | ACİLİYET/SÜRE YOK — geri sayım · "son şans" · "hızlandır" sözlüğü |
| **YASA-7** | SAKİNLEŞTİRME DİLİ YASAK |
| **YASA-8** | RAKAM DİZEDE YASAK — eşik/fiyat `%d` ile gelir |
| **YASA-9** | KAZANILAN ≠ SATIN ALINAN — brandGold yalnız kazanılmışa; çekirdekte teslim edileni altına boyayan **dal yok** |
| **YASA-10** | HAREKET — RDL yolu · Reduce Motion hâli · yaşam döngüsü · `withAnimation` kaçağı · sahte `onDisappear` |
| **YASA-11** | UX — 44pt · VoiceOver DÜĞME · a11y dizeleri · kilitli okunaklılığı |
| **YASA-12** | ZEROLAW AYNASI — ikinci sözlük yok |
| **YASA-13** | REFERANS IP SÖZLÜĞÜ — "growth gift" · "coming soon" · "gacha" … |
| **YASA-14** | ÇEKİRDEK SAF — Foundation-only, eşik rakamı taşımaz |
| **YASA-15** | DİZE PARİTESİ — EN/TR küme · `[K]` mührü · yer tutucu eşitliği |
| **YASA-16** | **ANAHTAR YAZARI** — opsiyonel olmayan her iOS alanının sunucuda yazarı olmalı |
| **YASA-17** | DERLEME — çekirdek + sınav `swiftc` ile derlenir ve **koşar** (30 iddia) |

🪞 **Nöbet ilk koşumunda KENDİ kusurlarını gösterdi ve düzeltildi:** çekirdeğin
başlık yorumundaki *"Timer yok, DispatchQueue yok"* cümlesini ihlal sandı
(yorum kodu taklit eder), `%1$d/%2$d` sayacını yüzde sandı, `KEYBOARD` kodunu
görünen cümlede aradı ve kendi ölçüm notumu `BADGE_SETS` okuyucusu sandı.
Dördü de ayıklama/alan tabanlı eşleştirmeyle kapatıldı — ve **K03 kontrolü**
tam bu dersi kalıcı tutuyor: çekirdeğin **yorumuna** `Timer · DispatchQueue ·
withAnimation(` yazmak nöbeti **kızdırmaz**.

---

## ⑤ MUTASYON KARNESİ — 20 mutasyon · 4 kontrol · **kaçan 0**

Tam çıktı: `ContentPacks/kilit-anahtar-agi/mutasyon-karnesi-2026-09-11.txt`
(ayrıca `karne/kilit-anahtar-agi/`, yedekler `karne/kilit-anahtar-agi/yedek/`).

| # | yasa | mutasyon | sonuç |
|---|---|---|---|
| M01 | YASA-1 | rozet kapısının kanalı silindi | KIRDI |
| M02 | YASA-2 | LFA düşüş kanalının rolü yanlış desene çevrildi | KIRDI |
| M03 | YASA-3 | rozet eşiği 3 → 4 | KIRDI |
| M04 | YASA-3 | Keyboard fiyatı 30 → 25 | KIRDI |
| M05 | YASA-3 | `daily_omegatsu_1` ödülü 150 → 500 | KIRDI |
| M06 | YASA-4 | ölü defterin üçlüsü koşul diye yazıldı | KIRDI |
| M07 | YASA-5 | çubuk düşüş şansını göstermeye çevrildi | KIRDI |
| M08 | YASA-6 | "Last chance" eklendi | KIRDI |
| M09 | YASA-8 | fiyat rakamı dizeye gömüldü | KIRDI |
| M10 | YASA-9 | teslim edilmiş kopyaya brandGold verildi | KIRDI |
| M11 | YASA-9 | çekirdek teslim edileni altına boyadı | KIRDI |
| M12 | YASA-10 | `withAnimation(.easeInOut(duration: 0.3))` yazıldı | KIRDI |
| M13 | YASA-10 | repeatForever yokken `onDisappear` iddia edildi | KIRDI |
| M14 | YASA-11 | hedef alanı 44 → 30pt | KIRDI |
| M15 | YASA-12 | çekirdeğe ikinci ZeroLaw sözlüğü kopyalandı | KIRDI |
| M16 | YASA-13 | referans IP'si ("Growth Gift") metne girdi | KIRDI |
| M17 | YASA-14 | çekirdeğe `import SwiftUI` | KIRDI |
| M18 | YASA-15 | `[K]` damgası TR'de çevrildi | KIRDI |
| **M19** | **YASA-16** | **sunucudan `equippedCount` söküldü** (sessiz kayıp geri geldi) | **KIRDI** |
| M20 | YASA-17 | çekirdekte oran kırpması söküldü | KIRDI (sınav düştü) |

**KONTROLLER (yeşil kaldı):** K01 defter alanı eklendi · K02 görünen etiket
yeniden yazıldı · K03 **çekirdeğin YORUMUNA yasak jetonlar yazıldı** ·
K04 kenara salt-okur notu eklendi.

⚠ Yedekler mutasyondan **ÖNCE** diske yazıldı (`finally` öldürülen süreçte
koşmaz) ve geri yükleme sonrası nöbet yeniden **YEŞİL** doğrulandı.

---

## ⑥ SUNUCUDA YAPILAN ÜÇ SATIRLIK DÜZELTME (sessiz kayıp)

| dosya | değişiklik | niye |
|---|---|---|
| `src/features/v3-badge/badge.service.ts` | `REQUIRED_ITEMS` **export** + canlı/ölü defter notu | eşiği yazan taraf **kopyalamasın** |
| `src/features/lfa/badge/badge.types.ts` | `equippedCount` + `requiredCount` alanları | iOS'un beklediği alanın **yazarı** doğdu |
| `src/features/lfa/badge/badge.service.ts` | `equippedCount: slot.equippedItems.length` · `requiredCount: REQUIRED_ITEMS` | kilit artık ekranda çizilebilir |

`npx tsc --noEmit` **temiz**. `setItems` **değiştirilmedi**: canlı kural sayım
olduğu için "eksik eşya listesi" diye bir şey yok — uydurulmadı.
⚠ Bu **kod canlıda demek değildir**; kalem 1 (deploy) ile iner.

---

## ⑦ KOPYALANMAYANLAR — ve niye

| referans | almadık | niye |
|---|---|---|
| Growth Gift Pack ile `grade` koşulunu geçmek (IMG_3294) | kapı paketle geçilmez; kısayol rafta durmaz | zorluk satılamaz (T10) |
| Mastery basamaklarını abonelikle almak (IMG_3280-3290) | basamak satılmaz | pay-to-win yapısal imkânsız |
| "Speed-Up Items" · 24h hızlandırıcılar (IMG_3241) | kilidin ZAMAN yarısı yok | bekleme-satın-alma anayasa reddi |
| "Coming Soon" boş slot (IMG_3450) · koşulsuz kilitli düğüm | koşul ve ilerleme ÖNDEN yazılı | zorluk gizlenemez |
| özel adlar · ikonografi · düğüm ağacı estetiği | tek bir isim/glif taşınmadı | kopyalama değil ilke-çıkarma |
| yeni kilit icat etmek (giriş kotası/enerji) | yeni kilit YOK | LFA donuk; ağ etrafında kurulur |

---

## ⑧ KALAN — ne üretilmedi, niye

1. **SwiftUI yüzeyi (`WayInRow` görünümü) ÇİZİLMEDİ.** Üretilen şey sözleşme +
   saf çekirdek + dizeler + nöbet. Sebep: iki yüzeyin de sahibi bu turda başka
   hatlar (`LFABadgeSection` çevresi ve Market/Terminal giriş akışı) ve
   `Localizable.strings` başka hatlarca yeniden yazılıyor — dizeler bu yüzden
   `.pending`. Yüzey, dosyanın sahibi olan turda **tek `ForEach`** ile
   monte edilir; çekirdek satırları hazır verir.
2. **MineRift TIER_2/TIER_3 kapıları çizilmedi** — `PHOTON_ENABLED` prod'da
   kapalı (404). Açıldığı gün tamamlanamayacak bir vaat yazılmadı.
3. **Cihazda kare ölçümü alınmadı** — efekt PARK. Taban kırmızıyken ölçüm
   aleti (17.3 kare atfı) açılmadan hiçbir efekt geçmez.
4. **Reforge/Boost Scroll ve teklif rayı yüzeylerine dokunulmadı** — çakışma
   listesi; "tezgâh kalitesi" ucu yalnız Terminal kapısı olarak yazıldı.

---

## ⑨ KOMŞU NÖBETLER — `tools/nobetler.sh` (283 nöbet)

- **`kilit_anahtar_agi_icerik_guard` ✅ YEŞİL** (suit içinde de).
- **`altin_yasasi_guard`:** çekirdeğin `brandGold` çapası **elle kutsandı**
  (`tools/numbers/altin_yasasi_allow.txt` → `KAZANILDI | Components/KeyNetwork/…`),
  ihlal 7 → 6 düştü. Kalan 6 **başka hatların** (HatDerinligiCekirdegi ·
  LineDepthRail …) — bu hattın işi değil.
- **`nobetler.sh` kapısı:** mutasyon koşucusu ilk hâlinde keşif desenini
  (`sys.exit(main())`) taşıdığı için suit *"MUTASYON KOŞUSU NÖBET SANILDI"*
  diye kırmızı yaktı — **haklıydı**: kaynak yazan betik paralel suite giremez.
  Desen bilerek kırıldı (`raise SystemExit(_kod)`), betik YARDIMCI kovasında
  sayılıyor, elle koşuluyor.
- **Kalan 14 kırmızı BU HATTIN DEĞİL — ölçüldü, iddia edilmedi:** on beş
  kırmızı nöbetin çıktısı tek tek arandı, **hiçbirinde** `KeyNetwork` ·
  `KilitAgi` · `wayin` · `kilit-anahtar` geçmiyor (0 isabet). Örnekler:
  `ios_sozlesme_guard` → `Components/Tally/…` (toplama-hattı) ·
  `dinamik_tip_guard` → sabit punto mandalı 2536 > 2484 (bu hattın çekirdeğinde
  SwiftUI yok, punto da yok) · `nobet_vakum_kapisi` → kör 4 < taban 5, yani
  **mandalın kendi düşüşü** (bilinen açık kalem 26.4; başka bir hattın elinde,
  dokunulmadı).
