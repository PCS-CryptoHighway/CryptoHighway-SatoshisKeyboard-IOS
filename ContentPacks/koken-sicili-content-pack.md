# KÖKEN SİCİLİ — THE ORIGIN GATE · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem)

> **İlke:** her nesne KENDİ KÖKENİNİ üstünde taşır ve o köken bir metin değil bir
> KAPIDIR — envanter, oyuncunun hiç oynamadığı sistemlerin ilan panosuna dönüşür.
> İlan panosu, reklam panosu değil: ilanı oyuncunun KENDİ kazandığı parça verir.
>
> **Kanal:** üç KAZANIM kanalı, üçü canlı, üçü bayraksız, üçü aynı kafese yazıyor —
> `EARNED_DROP` (Omegatsu düşüşü) · `EARNED_RANK` (tahta ilk 100, 00:00 UTC) ·
> `EARNED_EVENT` (İlk 10.000 oyuncu, kayıt anı). **Satılmaz — yapısal olarak
> satışın tersi:** rozeti basan tek koşul `kazanilmisMi(a) = a.startsWith('EARNED_')`.
>
> **Mantra [K]:** EARNED LEAVES A RECORD. BOUGHT LEAVES NONE. · THE PIECE KNOWS THE WAY BACK.

---

## 0 · NEREDEN BAŞLADIM — görev metni bayattı, ölçüm başlangıcı değiştirdi

Görev metni iOS'u BOŞ sayıyordu (*"acquisition/sourceLabel HENÜZ DECODE EDİLMİYOR …
işin TAM KAPSAMI: iki alan decode + altıncı hücre + etiket→rota haritası"*). Üçü de
**aynı gün 11:58'de `37205a26 feat(F21)`** ile inmişti ve **build 362**'nin içinde
(Release, TestFlight). Ana plan (`selam-vast-kay.md` §Hat 3) kalemi *"ÜRETİLDİ …
çürütme 0/60 … kanıt SIFIR"* diye yazıyor. Bu tur kodu yeniden yazmaz; **kanıtı
üretir** ve ölçümün bulduğu tek yapısal boşluğu kapatır.

| katman | dosya | bu tur ölçüldü |
|---|---|---|
| decode | `CryptoHighway/Model/UserItem.swift` — `var acquisition/sourceLabel: String? = nil` | var; `let … = nil` tuzağı yorumda kayıtlı |
| kafes aynası | `CryptoHighway/Model/KazanimIzi.swift` — `KazanimIzi.rozetBasar` = `hasPrefix("EARNED_")` | var; **eşzamanlı oturum bu dosyayı düzenliyor** (`SicilHatti` .zincir/.esik/.acilis → .dusus/.rutbe/.olay) — dokunulmadı, hücrenin okuduğu iki sembol (`coz` · `rozetBasar`) değişmiyor |
| altıncı hücre + kapı | `CryptoHighway/Components/Inventory/KokenKapisi.swift` — `KokenKapisi` · `KokenKanali` · `KokenSozlugu` · `KokenHucresi` | var, 434 satır |
| montaj | `View/Main/Profile/ProfileSubViews/ItemStageView.swift` — sembol `if KokenHucresi.gorunur(item.acquisition) { KokenHucresi(…) { kapi in dismiss(); asyncAfter(0.3) { kapi.yurut(router) } } }` (satır bu tur 384; **kardeş oturum dosyayı düzenliyor** — `KunyeUcBlok(item: item)` montajı, ORIGIN montajına dokunmuyor, nöbet M0 o düzenlemeye karşı yeşil) | var |
| VoiceOver ipuçları | `Localization/{en,tr}.lproj/Localizable.strings` — `koken.gate.hint.{drop,rank,none}` | var, iki dil |
| nöbet (iOS) | `tools/numbers/koken_kapisi_guard.py` — 8 yasa + 4 vakum kapısı | **M0 canlı ağaçta YEŞİL** (kardeş oturumun yarım düzenlemesine rağmen) |
| mutasyon (iOS) | `reports/koken_kapisi_mutasyon.py` → `reports/koken-kapisi-mutasyon-2026-09-10.txt` | vardı; **bu tur yeniden koşuldu** → `reports/koken-kapisi-mutasyon-2026-09-10-yeniden.txt`: 9 deneme, 0 beklenmeyen, 9/9 `swiftc -parse rc=0` |
| nöbet (sunucu) | **YOKTU** → `tests/user/koken-sicili-sozlesmesi.test.ts` (bu tur) | 5/5 yeşil |
| mutasyon (sunucu) | **YOKTU** → `tools/nobet/koken-sicili-mutasyon.sh` → `koken-sicili-mutasyon-karnesi.txt` (bu tur) | 6 mutasyon + 2 kontrol |
| içerik paketi | **YOKTU** → bu dosya | — |

**Bulunan yapısal boşluk — sözleşmenin yalnız bir ucu nöbetliydi.** ORIGIN hücresi
sunucunun `sourceLabel` cümlesini KAPALI ön ek sözlüğüyle okur (`etiketOnEki`
"LFA düşüşü" · "Sıralama" · "İlk 10.000 oyuncu", ayraç `" · "`, kuyruk `jeton`
süzgeci). iOS nöbeti YASA-1 yazar dosyasında `acquisition` HAM DEĞERİNİ arıyordu,
etiket ön ekini değil; sunucudaki `kazanim-muhru-icerigi.test.ts` Y1 ise kendi
defterinin (`bugunkuEtiket`) yazarda geçtiğini sınıyordu — iOS'un okuduğu sözlük o
değil. Yani sunucu `Sıralama ·` → `Rütbe ·` yazsa **hiçbir kapı yanmaz**, oyuncunun
hücresi "LEADERBOARD · PRIMAL"dan "LEADERBOARD"a sessizce fakirleşir. Tek yerde
kapatılan kusur ikizinde yaşar; sunucu ucu bu tur yazıldı (§5).

---

## 1 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` analizi (görsellere bakılmadı).

| # | referansta ne var | almadık, çünkü |
|---|---|---|
| ① | **"How to Obtain" listesi** — Challenge (oynayarak) ile Shop (satın alarak) aynı satır tipinde, aynı görsel dilde yan yana | O liste aynı zamanda bir SATIŞ HUNİSİDİR. Bizde kaynak etiketi YALNIZ `EARNED_*` satırda basılır; `PURCHASED_CASH` · `PURCHASED_GOLD` · `GRANT_SUB` hücreyi HİÇ doğurmaz, hiçbir mağaza rotası açmaz (`koken_kapisi_guard` YASA-3: `pushPurchase`/`pushStore`/`PurchaseTab` dosyada 0). KAZANILAN ile SATIN ALINAN aynı görsel dili paylaşmaz. |
| ② | Kaynak satırındaki **"şu paketten çıkar"** yönlendirmesi | Alınmadı. Kapı yalnız oyuncunun OYNAYARAK girdiği sisteme açılır (LFA · sıralama tahtası). |
| ③ | **`UNKNOWN`a kaynak uydurma** — referans her karoya bir kaynak yazar | Göçten gelen satıra kanıt uydurmak "sahte olamaz" yasasının ihlalidir. `UNKNOWN` hiçbir şey basmaz (`kokenEtiketiGosterilir` etiketi de zorunlu kılar). |
| ④ | Özel isim · ikonografi · hamle adı | Hiç taşınmadı. Alınan tek şey MEKANİZMA: "nesne kendi kökenini taşır ve köken gezilebilir." Sözlük bizim: odak · sabır · zincir · döngünün ortası. |
| ⑤ | **Kendi görev metnimizden:** "Sezon 3 · Kademe 12" ve "Sıralama · Diamond" örnekleri | İkisinin de CANLI YAZARI YOK. "Sezon 3 · Rütbe 12" yalnız iki YORUM satırında yaşıyor (`schema.prisma` `sourceLabel` doc + `user.item.service.ts` başlığı); tahta tier adları Primal · Ancient · Paragon · Normal · Basic'tir, "Diamond" yok. Sezon/quest/Highway Pass/VIP hiçbir yerde `EARNED_*` yazmıyor; abonelik `GRANT_SUB` yazıyor (rozet basmaz — doğru). Sezon kapısı yazmak sunucunun asla göndermeyeceği bir söz olurdu (`feedback_yorum_kodu_taklit_eder`). Kuyruk bu yüzden SABİT LİSTE değil, sunucudan gelen ve süzülen jetondur. |
| ⑥ | **Kapalı etkinliğe rota** — referans her kaynağa "git" düğmesi koyar | `EARNED_EVENT` kapısı `.yok`: "İlk 10.000 oyuncu" oyuncunun ARKASINDA kalmış bir kapıdır; oraya rota açmak tekrar girilebilirmiş gibi konuşmaktır (sahte vaat). Hücre doğar, rozet basar, chevron çizmez, düğme olmaz. |

---

## 2 · İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### 2.1 Adlar

| ne | EN kanonik | TR paritesi | nerede |
|---|---|---|---|
| sistem | **THE ORIGIN GATE** (köken kapısı) | KÖKEN SİCİLİ | bu paket · `KokenKapisi.swift` başlığı |
| hücre etiketi | **ORIGIN** | KÖKEN | `KokenSozlugu.HUCRE_ETIKETI` (band mono şeridi) |
| kanal gövdeleri | **LFA DROP** · **LEADERBOARD** · **EVENT** | LFA DÜŞÜŞÜ · SIRALAMA · ETKİNLİK | `KokenKanali.ad` — TR sözcükleri hazır, band bütünüyle anahtarlandığı gün birlikte girer (yarısı anahtarlı yarısı ham şerit karışık-dilli tek panel üretir; PK-gorsel-30) |
| tanınmayan kazanım | **EARNED** | — | `KokenSozlugu.BILINMEYEN_AD` — kanal adı UYDURULMAZ, kafese güvenilir, kapı açılmaz |
| sabit ayrıntı (yalnız EVENT) | **FIRST 10,000** | — | `KokenKanali.sabitAyrinti` |

### 2.2 Sicil satırları ve damgalar [K]

| satır | nerede | not |
|---|---|---|
| IT FELL WHEN THE CHAIN CLOSED. | `KokenKanali.sicilSatiri(.dusus)` | mekanizmayı söyler, teselli etmez |
| YOU HELD THE BOARD WHEN THE DAY CLOSED. | `.rutbe` | 00:00 UTC kapanışı |
| YOU WERE INSIDE THE FIRST TEN THOUSAND. | `.olay` | kapı geride |
| THE RECORD SAYS EARNED. THE ROAD IS NOT NAMED YET. | `KokenSozlugu.BILINMEYEN_SATIR` | sunucu `EARNED_*` dedi ama kanal bilinmiyor |
| EARNED LEAVES A RECORD. BOUGHT LEAVES NONE. | `KokenSozlugu.MANTRA` | doktrin damgası |
| THE PIECE KNOWS THE WAY BACK. | `KokenSozlugu.MANTRA_KAPI` | kapının cümlesi |

Ton TME: zorluk bir bedel değil bir MÜLKİYET KANITI. "Sakinleştirme" dili yok.

### 2.3 Oyuncuya görünen normal metin — EN / TR

| anahtar | EN | TR |
|---|---|---|
| `koken.gate.hint.drop` (VoiceOver ipucu) | Opens LFA | LFA'yı açar |
| `koken.gate.hint.rank` | Opens the leaderboard | Liderlik tablosunu açar |
| `koken.gate.hint.none` | No destination — this gate is behind you | Gidilecek yer yok — bu kapı artık arkanda |

### 2.4 VERİ TABLOSU — üç kanal, üç canlı yazar, üç ön ek (sözleşme iki uçta nöbetli)

| kanal | acquisition | sunucu etiketi (verbatim) | hücre gövdesi | kapı | canlı yazar :: sembol | kim ALAMAZ |
|---|---|---|---|---|---|---|
| LFA DROP | `EARNED_DROP` | `'LFA düşüşü'` (Basic) · `` `LFA düşüşü · ${dropTier}` `` (Primal/Ancient/Paragon/Normal) | LFA DROP · `<TIER>` | `.lfa` → `router.pushLFA()` | `src/features/lfa/lfa.drop.ts` :: `resolveBasicDrop` / `resolveTieredDrop` → `kazanimIziniYukselt(…,'EARNED_DROP',…)`; tetik `lfa.socket.ts` `resolveDrop(userId, dropTier)` Omegatsu tamamlanınca, koşulsuz | kimse |
| LEADERBOARD | `EARNED_RANK` | `` `Sıralama · ${tier.tierName}` `` (Primal · Ancient · Paragon · Normal · Basic) | LEADERBOARD · `<TIER>` | `.siralamaTahtasi` → `pushLeaderBoard(context: .lfa)` | `src/workers/lfa-leaderboard-reward.worker.ts` :: `REWARD_TABLE` rank 1 / 2-3 / 4-10 / 11-25 / 26-100 · `Math.min(rankedUserIds.length, 100)` · PM2 `cryptohighway-worker` (`run-worker.ts` → `startLFALeaderboardRewardWorker`) · cron 00:00 UTC | 101. ve sonrası; bot ∪ misafir |
| EVENT | `EARNED_EVENT` | `'İlk 10.000 oyuncu'` (kuyruksuz, SABİT) | EVENT · FIRST 10,000 | `.yok` | `src/features/reward/early-user-reward.service.ts` :: `EARLY_USER_REWARD_ITEMS = ['FIRE_MASTER','KEYBOARD','REFINE_MASTER']` → `addUserItemByCode(…,'EARNED','EARNED_EVENT','İlk 10.000 oyuncu')` · `EARLY_USER_TOTAL_SLOTS = 10_000` · dosyada `process.env`/flag 0 | 10.001. kalıcı hesap; misafir (bağlanana kadar) |
| (ödeme — karşı örnek) | `GRANT_SUB` | `'Abonelik'` | **hücre doğmaz** | — | `subscription-grant.service.ts` | — |
| (ödeme) | `PURCHASED_GOLD` · `PURCHASED_CASH` | etiket yok | **hücre doğmaz** | — | `matching.engine.ts` · `purchase.service.ts` | — |
| (göç) | `UNKNOWN` | etiket yok | **hücre doğmaz** | — | — | — |

Reforge izi taşır: `refinement.service.ts` hedef satırı `acquisition: targetItem.acquisition` +
`sourceLabel` ile doğurur — Quantum Reforge kanıtı SİLMEZ. Çökme kuralı `kazanim.ts`
`yukselirMi` fail-closed: iz yalnız YUKARI hareket eder; satın alınan ikinci kopya kanıtı silemez.

### 2.5 KAZANIM EĞRİSİ — canlı sabitlerden hesaplandı (görev metnindeki bir toplam düzeltildi)

`lfa.config.ts` `BASE_DROP_RATES` = Primal 0,00009 · Ancient 0,0009 · Paragon 0,0099 ·
Normal 0,0999 · Basic 1,00 — **yüzde** birimindedir (`lfa.waterfall.ts`: `roll = random × 100`,
`Math.min(base × combo × 0,0001 + base, 100)`; `Basic: 1.00 // 100%` yorumu yanlış, gövde %1
kullanır — LFA DONUK, dosyaya dokunulmadı, DURUM.md kalemi). Şelale kümülatif olduğu için
**P(herhangi düşüş, %) = Σbase × (1 + combo × 0,0001)**.

**Σbase = 0,00009 + 0,0009 + 0,0099 + 0,0999 + 1,00 = 1,11079** — görev metni ve
`KokenKapisi.swift` başlığı **1,11069** yazıyor (0,0001 eksik; türetilen yüzdeler pratikte
değişmiyor, garanti eşiği ~80 combo kayıyor). Kanonik sayılar:

| harcanan combo | P(düşüş) / Omegatsu | yazı-tura eşiği (P≥½ için Omegatsu) |
|---|---|---|
| 0 | %1,11 | 62 |
| 10.000 | %2,22 | 31 |
| 100.000 | %12,2 | 6 |
| 500.000 | %56,7 | 1 |
| **≈ 890.260** | **%100 — her Omegatsu düşürür** | 1 |
| 990.000 | Basic tek başına tavana çarpar (sonucu değiştirmez) | — |

Combo tavanı `cappedCombo` 10¹²'dir; bu eşiklere dokunmaz.

- **GÜN 0** — kalıcı hesapla kayıt anı: ÜÇ dolu ORIGIN hücresi (FIRE_MASTER · KEYBOARD ·
  REFINE_MASTER), RNG yok. Sistem boş envanterde görünmeyen bir özellik olarak DOĞMUYOR.
  ⚠ Misafirde gün-0 yok (bağlanma anında açılır); kontenjan dolunca kapı kapanır.
- **GÜN 1+** — düşüş hücresi combo ile dolar; hattın kendisi "daha derin oyna" sinyalidir.
- **1. GÜN SONU (00:00 UTC)** — rütbe hücresi, YALNIZ ilk 100. En pahalı bant; öyle kalmalı.

### 2.6 SATIŞ — yok, ve yapısal olarak tersi

Rozeti basan tek koşul `kazanilmisMi` = `startsWith('EARNED_')`. `PURCHASED_CASH` ·
`PURCHASED_GOLD` · `GRANT_SUB` sözlükte VAR ama testi geçmez — para geçmiş her satır sicil
bandında SESSİZDİR (hücre doğmaz; delik de kalmaz, band `gorunur` sorusunu satırı çizmeden
sorar). `UNKNOWN` da basmaz. Kanıt ne satılabilir ne satın alınarak silinebilir. P1X'e temas yok.
brandGold YALNIZ kanıtlı satırda; nötr hücreler beyaz %40/%6.

---

## 3 · HAREKET — 🅿 karar: YENİ EFEKT YOK; aday parıltı **PARK-OLCUM**

| kalem | hâl |
|---|---|
| **RDLMotion yolu** | Hücre YENİ animasyon kurmaz: bandın kendi tek-atışlık varışının içinde gelir (`ItemStageView.bandIn`, opaklık + 10pt kayma) ve dokunuş hissi `LFAPressStyle` (deponun kanıtlı basılı-bırak eğrisi; `RDLMotion.tapIn` 0.08 / `tapOut` spring 0.22-0.7 ile aynı sayılar). Parkı açılırsa aday: **tek atışlık 220 ms opaklık**, `RDLMotion.honest(RDLMotion.reveal, travel: false)` (yol almayan sınıf). Doğrudan `withAnimation(.easeInOut(duration: N))` yazılmadı. |
| **Kare bütçesi (ms)** | **Verilemedi ve bugün verilemez:** taban ALINDI ve **KIRMIZI** — `karne/perf-taban-2026-08-22/OLCUM.md` build 360 Release, prod `perf_sample` 69 örnek → min fps **107** (kapı ≥110 ✗) · hitch 30 sn ORT **14,5 ms/s** (kapı ≤5 ✗). 8,33 ms bütçesi zaten aşılıyor; kırmızı tabana maliyet EKLENMEZ. Parıltı çipi kare-başına iş sınıfıdır → PARK. |
| **Reduce Motion hâli** | Boşluk DEĞİL: aynı hücre, aynı yerde, hareketsiz — metin + altın rozet + chevron durur. Hücre travel kurmadığı için ayrı kapı gerekmez; kapı bir sonraki ekranın kendi geçişidir. |
| **Yaşam döngüsü** | `repeatForever` YOK · `TimelineView` YOK · `Canvas` YOK · gölge yığını YOK ⇒ `onDisappear` / `disablesAnimations` borcu yok (nöbet: kardeş `koken_muhru_guard` YASA-8 aynı sınıfı ölçer). |
| **Kapı geçişi** | `dismiss()` + `asyncAfter(0.3)` + `kapi.yurut(router)` — mevcut perde-sonra-push emsali (IdentityClaimSheet · LongShortSheet). Yeni gesture YOK; tap zone'a temas YOK; LFA içine temas YOK. |
| **Ses / kutlama** | Yok — hücre bir DURUM işaretidir, olay değil. Kutlama grameri kanonda (PnLCelebrationOverlay, achievement host); izole ses = gürültü. |
| **Park açma reçetesi** | Taban yeşile döndükten sonra Instruments → Animation Hitches, sahne açılışında parıltılı/parıltısız commit süresi; fark ≤0,2 ms ise `honest(reveal, travel:false)` ile girer, değilse KALICI PARK. |

---

## 4 · UX

| kalem | hâl |
|---|---|
| **Yüzey** | ItemStageView (parça sahnesi) → alt panel → mono sicil bandı: OWNED · LEVEL · MASTERY · FORGED · GILDED · (ETKİ) · **ORIGIN**. Beşi "ne kadar / ne zaman", biri "ne yapar", **bu "NEREDEN GELDİ"**. |
| **Dokunuş sayısı** | Profil sekmesi → Envanter satırı (1) → sahne açılır (fullScreenCover) → ORIGIN hücresi (2) → LFA / tahta. Kazanılmış bir taşın üstünden hiç girilmemiş sisteme **iki dokunuş**. |
| **Boş durum** | Satın alınan / `GRANT_SUB` / `UNKNOWN`: hücre DOĞMAZ ve DELİK kalmaz (band `KokenHucresi.gorunur` sorusunu satırı çizmeden sorar — nöbet YASA-5). Sahip OLMADIĞI parçada bugün canlı iki kanal ("LFA'da kazan" / "pazarda bul") aynen durur. EVENT: hücre var, chevron yok, düğme yok. |
| **Hedef alanı** | `.frame(minHeight: 44)` — **normalize edilmez** (HIG mutlak eşiği; `normalize(44)` küçük cihazda deler — nöbet YASA-8). |
| **VoiceOver** | `.accessibilityElement(children: .combine)` · label "ORIGIN, LFA DROP · ANCIENT" · hint `koken.gate.hint.*` (iki dil) · **`.isButton`** yalnız açık kapıda; EVENT hücresi düğme DEĞİL, "bu kapı artık arkanda" der. |
| **İki görsel dil — token düzeyinde** | Kanıt: `Color.brandGold` (etiket 0.8 · gövde 1.0 · chevron 0.55 · çerçeve 0.22). Nötr band hücreleri: `.white.opacity(0.35–0.45)` metin · `.white.opacity(0.06)` çerçeve. Satın alınan bu hücreye hiç girmediği için altın YALNIZ kanıtta doğar. |
| **Serbest metin süzgeci** | `KokenSozlugu.ayrinti` fail-closed: ön ek eşleşmezse `nil`; kuyruk `jeton` (A–Z 0–9 + boşluk, ≤16). Ham sunucu metni ekrana ÇIKMAZ. |
| **Sahte aciliyet** | Yok: geri sayım / "son şans" dili yok; kıtlık yalnız "on bin koltuk" ve kuralı yazılı. |
| **Kapalı sözlük** | Kanal `acquisition`tan (kapalı enum), ayrıntı `sourceLabel`den (süzülmüş). "Sıralama · Diamond" gibi hayalet kuyruk sabit listeye yazılmaz. |

---

## 5 · NÖBET — iki uç, iki nöbet

**iOS — `tools/numbers/koken_kapisi_guard.py` (sekiz yasa + vakum, mevcut):**
YASA-1 KANALSIZ İÇERİK YOK · YASA-2 KAFES TEK YERDE · YASA-3 SATIN ALINAN SESSİZDİR ·
YASA-4 KAPALI KAPIYA ROTA YOK · YASA-5 ÖLÜ HÜCRE YOK · YASA-6 SERBEST METİN KAPI AÇMAZ ·
YASA-7 DECODE OLMADAN İÇERİK YOK · YASA-8 44 NORMALIZE EDİLMEZ. Vakum: çapa yoksa kırmızı ·
sunucu deposu yoksa kırmızı · 0 kanal kırmızı · dedektör bilinen-kötüyü yakalamazsa kırmızı.
**M0 canlı ağaçta YEŞİL** (2026-09-10, kardeş oturumun yarım `KazanimIzi.swift` düzenlemesi
sırasında). Bilgi satırı "EARNED_ONLY" gürültüdür: `keep.katalogu.ts` `KazanimKapisi` tipi,
bir acquisition değeri değil (kapı değil).

**Sunucu — `tests/user/koken-sicili-sozlesmesi.test.ts` (dört yasa + vakum, BU TUR):**
- **Y1 ÖN EK BİREBİR** — sunucunun yazdığı her kazanım etiketi iOS'un o kanal için beklediği
  ön ekle başlar (dinamik etiketin sabit kısmı = ön ek + ayraç); her iOS ön ekinin CANLI yazarı var.
- **Y2 KUYRUK ALFABESİ** — sunucunun ayraçtan sonra koyabileceği her jeton (`DropTier` literalleri ·
  `REWARD_TABLE.tierName`) iOS `jeton` süzgecinden geçer; sözlüğü bilinmeyen kuyruk fail-closed.
- **Y3 ÖDEME TANINMAZ** — ödeme yazarının etiketi ("Abonelik") hiçbir iOS ön ekini taşımaz;
  kazanım ∩ ödeme etiket kümeleri = ∅; her iOS kanalı `kazanilmisMi` (ithal kafes) EVET.
- **Y4 KAPALI KAPI SABİT** — sabit-ayrıntılı kanalın (`.olay`) sunucu etiketi kuyruksuz ve birebir.
- **Y0 VAKUM** — dize-farkında yorum sökücü kendi sınavını geçer; dedektör "Rütbe · " ön ekini
  reddeder; iOS sözlüğü ≥3 kanal · ayraç · alfabe · tavan okunur; her beyan edilen yazar diskte;
  iOS deposu yoksa süit atlanır ama SESSİZ değil.
- **Kural iki yerde durmaz:** ön ekler · ayraç · alfabe · tavan · yazar listesi Swift'ten OKUNUR
  (`KokenKanali.etiketOnEki` · `sunucuYazari` · `KokenSozlugu.AYIRAC/IZINLI/KUYRUK_TAVANI`),
  kafes `kazanim.ts`ten ithal. Elle yazılı tek şey ödeme yazarının yolu (karşı-örnek) ve çağrı adları.
- Sınır: metni ölçer, cihazı değil.

---

## 6 · MUTASYON — ikisi de diskte

**iOS** — `reports/koken-kapisi-mutasyon-2026-09-10-yeniden.txt` (kopya üstünde, canlı ağaca dokunmadan):

| # | mutasyon | kırdığı yasa | sonuç | parse |
|---|---|---|---|---|
| MB1 | `case sezon = "EARNED_SEASON"` eklenir | YASA-1 | 🔴 rc=1 ✅ | swiftc -parse rc=0 |
| MB2 | `.olay` kapısı `.lfa` | YASA-4 | 🔴 ✅ | rc=0 |
| MB3 | `UserItem.acquisition` `let … = nil` | YASA-7 | 🔴 ✅ | rc=0 |
| MB4 | hücre gövdesi `EmptyView()` | YASA-5 | 🔴 ✅ | rc=0 |
| MB5 | `jeton` süzgeci sökülür | YASA-6 | 🔴 ✅ | rc=0 |
| MB6 | `minHeight: normalize(44)` | YASA-8 | 🔴 ✅ | rc=0 |
| MB7 | hücre kendi `hasPrefix("EARNED_")` testini kurar | YASA-2 | 🔴 ✅ | rc=0 |
| MB8 | band ortak kapıyı atlar | YASA-5/2 | 🔴 ✅ | rc=0 |
| KONTROL | sicil satırı metni değişir | — | ✅ yeşil | rc=0 |

**HÜKÜM: 9 deneme, 0 beklenmeyen.**

**Sunucu** — `tools/nobet/koken-sicili-mutasyon-karnesi.txt` (sahne kopyası
`tools/nobet/yedek/koken-sicili-sahne/`, `KOKEN_SOZLESME_KOK/IOS` ile okunur; canlı ağaç ve
kardeş oturumların dosyaları DOKUNULMAZ):

| # | mutasyon | kırdığı yasa | parse kanıtı |
|---|---|---|---|
| M1 | tahta yazarı `Sıralama ·` → `Rütbe ·` | Y1 | transpileModule diag=0 |
| M2 | iOS `AYIRAC` `" · "` → `" - "` | Y1 | swiftc -parse rc=0 |
| M3 | `tierName: "Primal ★"` | Y2 | diag=0 |
| M4 | `GRANT_SUB` etiketi `'LFA düşüşü'` (ödeme kazanım dilini giyer) | Y3 | diag=0 |
| M5 | EVENT etiketine kuyruk `` `İlk 10.000 oyuncu · ${itemCode}` `` | Y4 (+Y2 sözlüksüz kuyruk) | diag=0 |
| M6 | iki drop etiketi de `LFA drop` (iOS ön eki ölü vaat kalır) | Y1 (ters yön) | diag=0 |
| KONTROL-1 | logger metni | — (yeşil) | diag=0 |
| KONTROL-2 | iOS sicil satırı metni | — (yeşil) | rc=0 |

**HÜKÜM (karne, 2026-09-10 23:58):** M0 yeşil (5/5) · M1–M6 KIRMIZI, her biri kendi
yasasıyla (M5: Y4 + Y2) · KONTROL-1/2 yeşil (5/5) — **9/9 TUTTU, 9/9 parse temiz**
(`Tests:` satırı her koşumda var; DERLENMEDI yok).

---

## 7 · KALAN — ne yapılmadı ve NİYE

| kalem | niye |
|---|---|
| `KokenKapisi.swift` başlığındaki Σbase **1,11069** → doğrusu **1,11079** (eşik 890.300 → 890.260) | YORUM satırı, oyuncuya görünmez; dosya `37205a26` ile inmiş kardeş üretim, bu tur yeni dosya kuralı. Tek satırlık düzeltme; ana oturum toplu commit'te alabilir. |
| `lfa.config.ts` `Basic: 1.00 // 100%` yorumu | LFA DONUK; DURUM.md kalemi zaten var. |
| Band gövdelerinin TR paritesi (LFA DÜŞÜŞÜ · SIRALAMA · ETKİNLİK · KÖKEN) | Band mono EN doktrin şerididir; yarısı anahtarlı yarısı ham şerit karışık-dilli panel üretir. Band bütünüyle anahtarlandığı gün birlikte girer (bilinçli erteleme, kardeş paket §7 ile aynı). |
| Parıltı efekti | PARK-OLCUM: taban kırmızı (107 fps / 14,5 ms/s). |
| Sunucu `kazanim-muhru.ts` lore kümesi (THE LOOP ANSWERED …) iOS'ta tüketilmiyor | Kardeş kalemin sadeleştirme notu (kazanim-muhru paketi §2.7); kanonik = iOS. Dokunulmadı. |
| Cihazda "kapı doğru ekrana iniyor mu" | Nöbetler metni ölçer. Rota mevcut `pushLFA` / `pushLeaderBoard(context: .lfa)` çağrılarıdır; build 362'de gemide. Otomatik UI sınavı bu depoda yok. |

---

## 8 · DOSYALAR

- iOS (mevcut, doğrulandı): `CryptoHighway/Components/Inventory/KokenKapisi.swift` · `CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift` · `CryptoHighway/Model/UserItem.swift` · `CryptoHighway/Model/KazanimIzi.swift` (kardeş oturum düzenliyor — dokunulmadı) · `tools/numbers/koken_kapisi_guard.py` · `reports/koken_kapisi_mutasyon.py`
- iOS (bu tur): `ContentPacks/koken-sicili-content-pack.md` · `reports/koken-kapisi-mutasyon-2026-09-10-yeniden.txt`
- Sunucu (bu tur): `tests/user/koken-sicili-sozlesmesi.test.ts` · `tools/nobet/koken-sicili-mutasyon.sh` · `tools/nobet/koken-sicili-mutasyon-karnesi.txt`
- Sunucu (okundu, dokunulmadı): `src/features/user/item/kazanim.ts` · `src/features/lfa/lfa.drop.ts` · `src/features/lfa/lfa.waterfall.ts` · `src/features/lfa/lfa.config.ts` · `src/workers/lfa-leaderboard-reward.worker.ts` · `src/features/reward/early-user-reward.service.ts` · `src/features/subscription/grant/subscription-grant.service.ts` · `src/features/refinement/refinement.service.ts` · `src/features/user/item/user.item.service.ts` · `prisma/schema.prisma`
