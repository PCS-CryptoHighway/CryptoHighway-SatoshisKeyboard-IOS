# THE FOOTING — içerik paketi (`durus-hafizasi`)

> **21.6 · yeni-sistem · 2026-09-11**
> LFA'nın **ETRAFINA** kurulur, İÇİNE değil. LFA mekaniğine (combo · drop ·
> tier · sıralama · quantum · pasif) sıfır temas; tap zone'a jest yok.

**İlke:** Aynı nesnelerden İKİNCİ MERTEBE bir nesne doğar — kombinasyonun
kendisi adlandırılabilir, saklanabilir, taşınabilir bir varlık olur. Katalog,
tek yeni parça üretilmeden büyür.

**Tez:** Oyuncu bugün altı kuşanma konumunu her seansta elleriyle yeniden
kuruyor ve o emeğin hiçbir izi kalmıyor. Bu paket o emeği bir NESNEYE
çevirir: oyuncunun **kendi yazdığı**, **kendi adlandırdığı** bir dizilim.
Dizilim hiçbir çarpan vermez — yalnız **hatırlar**.

---

## ① İÇERİK

### Ad — ölçümle seçildi, icat edilmedi

| katman | EN | TR | dayanak |
|---|---|---|---|
| sistem | **THE FOOTING** | **DİZİLİM** | `footing` en.lproj DEĞER satırlarında **0** isabet |
| birim | a footing | bir dizilim | otoban: tekerleğin basışı · dōjō: ayağın basışı |
| yuva | FOOTING I · FOOTING II | I. DİZİLİM · II. DİZİLİM | üçüncü bir isim AÇILMADI |

**İki ad REDDEDİLDİ ve niye:**

- **STANCE alınmadı.** Ölçüldü: `fight.gate.stanceChamber`="STANCE CHAMBER",
  `fight.stance.take`="TAKE THIS STANCE", `page.stanceChamber`="Stance
  Chamber". Üçü de **FightArena** yüzeyi ve `FIGHTARENA_ENABLED` prod'da
  **karanlık**. Karanlık bir yüzeyin sözcüğünü canlı bir sisteme takmak, o
  yüzeyi zımnen reklam etmektir.
- **LOADOUT alınmadı.** Ölçüldü: oyuncuya görünür **sekiz** yerde canlı
  (`activity.hero.loadout`="YOUR LOADOUT" vb.). **LOADOUT = ŞU AN
  üzerindeki. FOOTING = yazdığın, geri dönebildiğin.** Aynı sözcük ikisini
  birden taşısaydı oyuncu neyi sildiğini bilemezdi.
- **TR "duruş" alınmadı** (aynı FightArena hattı + `subs.longestStand`).
  `dizilim` TR dosyasında yalnız bir **yorum** satırında geçiyordu,
  değerlerde 0 — boş ve bizim.

### Mantralar ([K] — çevrilmez, EN kanonik)

```
YOU WROTE THIS.
A FOOTING REMEMBERS. IT DOES NOT LIFT.
THE GAME NEVER STANDS FOR YOU.
THE MISSING PIECE IS EARNED.
```

Birincisi anti-AutoDeploy tezi, ikincisi çarpan-yok yasası, üçüncüsü
referansın "Auto Deploy"una verilen cevap, dördüncüsü boş yuvanın yönü.

### Lore (TME tonu — zorluk bir BEDEL değil bir MÜLKİYET KANITI)

> The road does not remember you. You remember the road.
>
> Twenty-five chains is not a wall. It is the first place the game stops
> guessing who you are.
>
> A footing carries nothing. No multiplier hides in it. What it carries is
> the fact that you stood here before, and you know how.

### Veri tablosu — iki dizilim, üçüncüsü ÜRETİLMEDİ

| yuva | kanal | eşik | eşiğin dayanağı | süre |
|---|---|---|---|---|
| **FOOTING I** | `omegatsu-zinciri` | **25** tamamlanmış zincir | sunucu `GILD_THRESHOLD = 25` — deponun KENDİ kalibre ettiği veteran eşiği | **1-3 gün** (25 × 6,1 sn ≈ 2,5 dk saf zincir; combo kurma dahil 1-3 odaklı seans) |
| **FOOTING II** | `siralama-dilimi` | haftalık tahtada **ilk 100** | worker `REWARD_TABLE` `rankStart: 26, rankEnd: 100` — tablonun **en geniş** kazanım şeridi | en erken **1 hafta** (cron `'0 0 * * 1'`) |
| ~~FOOTING III~~ | — | — | **ÜRETİLMEDİ** | — |

6,1 sn iki bağımsız kaynaktan: iOS `DropMultiplierLockedOverlayHost.swift`
("canOmegatsu 1.9s + phase 3.7s + result delivery ~0.5s ≈ 6.1s") ve sunucu
`lfa.config.ts` (`DECAY_WINDOW_MS: 1900` · `OMEGATSU_PHASE_MS: 3700`).

### Kanal kanıtı — ikisi de CANLI ve BAYRAKSIZ

`omegatsu-zinciri` — `lfa.socket.ts` → `void registerIdentityMasteryTick(userId)`.
**Bayraksızlık ölçüldü:** aynı blokta hemen altındaki `tickQuest(userId,
'OMEGATSU_COMPLETE')` ve `tickSeasonXp(...)` bayrak arkasında no-op'tur —
yani aynı çağrı yerinde bayraklı ve bayraksız üye **yan yana** duruyor;
zincir yolunun kendisinde FeatureFlag yok.

`siralama-dilimi` — `lfa-leaderboard-reward.worker.ts` `REWARD_TABLE` +
`startLFALeaderboardRewardWorker` (üç cron, UTC), kayıt `run-worker.ts`'te
**koşulsuz**. Ödül `origin:'EARNED', acquisition:'EARNED_RANK'` +
`kazanimIziniYukselt` ile iz bırakıyor; dosyanın kendi başlığında prod log
kanıtı var (2026-08-31) — **"kurulu" değil "çalıştı".**

### 🔴 DÖRT KANAL REDDEDİLDİ (defterde kalır ki geri sızmasın)

| red | sebep |
|---|---|
| **streak-zinciri** | `daily-return.service.ts` başlığı birebir *"Streak Taş 1'de tamamen kozmetiktir"*; `cycleDay = (prev.cycleDay % CYCLE_LENGTH) + 1` — sayaç takvim gününe değil **CLAIM**'e göre ilerler, yani "7 günlük zincir" aslında "7. claim"dir; ayrıca tüm yüzey `DAILY_ENABLED` arkasında |
| **sezon-ucretsiz-ray** | **Ölçemedim ve ölçemediğimi ölçtüm.** `SEASON_ENABLED` prod durumu okunamadı (.env lokal test DB'sine bakıyor; prod'a SSH engellendi). Prod `/health` `"season":{"status":"ok"}` yalnız zincirin sağlamlığını söyler, bayrağın oyuncuya açık olduğunu **değil** |
| **usta-yaldizi** (`masteryCount`/`gildedAt`) | **Tuzak:** sayaç yalnız `BUSHIDO_`/`TEMPEST_`/`TETSU_` **takılıyken** artar ve doktrin kostümleri satılabilir ⇒ "kostümü al, eşiği hızlı geç" diye paraya komşu bir kapı doğardı. Eşiğin **sayısı** ödünç alındı (25), **kapısı** alınmadı |
| **kullanici-rekor-defteri** (`lfa.peakCombo`) | 🔴 **MÜHÜRLÜ.** `user-record.service.ts` (20.46) defterinin 3. kuralı: *"EKONOMİYE DOKUNMAZ … rekorla ödül verilmez"*. Oradan okumak mührü deler |

**Doğru yol (sözleşme):** sayaç `footingChainCount` **kendi satırında**
doğar — `masteryCount` emsali: kendi kolonu, kendi yazıcısı, **hiçbir
kuşanma koşulu yok**. `UserRecord` okunmaz.

### 🔴 KLAVYE DÜZELTMESİ — görev tanımı üç substrat sanıyordu

Görev "LFA slotları + CryptoMarket slotları + **klavye kuşanması**" diyor.
**Üçüncü substrat yok.** Klavye bir ITEM'dır ve `crypto` gameSlug'ının
**slot 3'ünde** yaşar (sunucu `KEYBOARD_ITEM_CODE = 'KEYBOARD'`; iOS
`keyboardLeverage` → *"the keyboard level equipped in Crypto slot (slot 3)"*).

⇒ Dizilim **altı** konum saklar: `2 gameSlug × 3 slot`. Klavye o altının
biridir. Üç substrat yazmak sayıyı şişirir ve nöbeti yalana çevirirdi.

---

## ② HAREKET — `durum: PARK-OLCUM`

**Sevk edilen hareket: YOK.** Mühürlü çekirdekte tek bir animasyon satırı
bulunmaz; nöbet bunu çiviler (Y13: `withAnimation(` = 0).

**Park sebebi ölçülü.** `karne/perf-taban-2026-08-22/OLCUM.md` · **BUILD:
360** · iPhone Air · Release · 69 örnek:

| ölçü | değer | kapı |
|---|---|---|
| min fps | **107** | ≥110 ✗ |
| hitch 30 sn ORT | **medyan 14,5 ms/s** | ≤5 ms/s ✗ |

**İki yarısıyla kırmızı** bir tabanın üstüne ölçülmemiş görsel maliyet
eklenmez. Tahmin de yazılmadı: *"muhtemelen ucuz"* bu deponun yasak
listesindedir.

### Tasarlanan üç hareket (kapı yeşile dönünce iner)

| hareket | token | Reduce Motion hâli | yaşam döngüsü |
|---|---|---|---|
| **yuva-varisi** — liste satırları belirir | `RDLMotion.akici(RDLMotion.reveal)` + `staggerDelay(index)` | `honest` travel=true ⇒ 0,12 sn çapraz geçiş. **Boşluk değil:** satırlar aynı sırada, aynı içerikle, aynı anda tam opaklıkta; kademe gecikmesi 0'a iner | tek atış · `repeat_forever: false` · görünüm kaybolunca index sıfırlanır |
| **kuruldu-hali** — satır "kurulu"ya geçer | `RDLMotion.honest(RDLMotion.state, travel: false)` — yalnız renk/opaklık, geometri değişmez | **aynen kalır** (yol almayan animasyon HIG'e göre kısılmaz); rozet rengi 140 ms'te oturur | tek atış · `repeat_forever: false` |
| **yuva-acildi-toreni** — FOOTING II açılır | PnLCelebrationOverlay grameri · **host: achievement** · **izole ses: yok** | tören düşer, yerine **statik kazanım kartı**; kart içeriği aynı (ne açıldı, hangi kanal, hangi eşik). Kutlamanın kaybı bilginin kaybı değildir | tek atış, host kuyruğunda · `repeat_forever: false` |

Her üçünde de **kare bütçesi BORCU** yazılı: neyin ölçüleceği, hangi
koşuda, hangi farkın hareketi düşüreceği. Ölçüm reçetesi JSON'da.

⚠ Ham `withAnimation(.easeInOut(duration: N))` **yazılmadı** — Reduce Motion
kapısını atlar. Mutasyon MU17 tam bunu deniyor ve nöbet yakalıyor.

---

## ③ UX

**Yüzey:** LFA Core Settings (`router.pushLFACoreSettings()`) ve Crypto
Equipment (`router.pushCryptoEquipment()`) sayfalarının **tepesinde** tek
satırlık şerit. Girişe **2 dokunuş** (Activity → slot → sayfa).
**Durum: MÜHÜRLÜ** — şerit henüz bağlanmadı.

### Dokunuşlar

| eylem | dokunuş | kural |
|---|---|---|
| **WRITE** (yaz) | 2 | ad alanı **dürüst varsayılanla** açılır ("FOOTING I"); yazmak isteyen yazar, yazmayan onaylar. Boş alan "bir şey yapman lazım" der ve oyuncu ne yapacağını bilmez |
| **SET** (kur) | **1** · yazılmamışın üstüneyse **2** | 🔴 **SESSİZ KAYIP KAPISI** (aşağıda) |
| **CARRY OVER** (taşı) | 2 | dizilim öbür alana taşınır; taşınamayan parça o alanda BOŞ yuva olur |

### 🔴 Sessiz kayıp kapısı — bu sistemin en önemli tek kuralı

SET tek dokunuştur — **ancak** üzerindeki mevcut dizilim **yazılı değilse**
araya bir onay girer ve **ne kaybedileceği adıyla listelenir**. Yazılmamış
bir emeği tek dokunuşla silmek ağırlık merdiveni **#1**'dir (hak
söylenmeden kaybediliyor). Bu bir sürtünme **eklemesi değil**, bir kaybın
**söylenmesidir** — yazılı dizilimin üstüne kurmak her zaman tek dokunuştur.

Çekirdek bunu hesaplar (`replacesUnwritten` → `needsConfirm` → `tapCount`)
ve probe dört senaryoda sınar: yazılmamış üstüne · yazılı üstüne · aynısının
üstüne · boşun üstüne.

### Boş durumlar

| durum | EN | TR |
|---|---|---|
| hiç yazılmamış | "NOTHING WRITTEN YET." / *Stand the way you stand. Then write it down.* | "HENÜZ HİÇBİR ŞEY YAZILMADI." / *Nasıl duruyorsan öyle dur. Sonra yaz.* |
| yuva kilitli | "FOOTING I opens at %d completed chains." | "I. dizilim %d tamamlanmış zincirde açılır." |
| parça eksik | "EMPTY — this piece is gone." → **EARN IT IN LFA** | "BOŞ — bu parça artık sende değil." → **LFA'DA KAZAN** |
| kısmi kurulum | "4 of 6 set. 2 berths left empty." | "6 parçanın 4'ü kuruldu. 2 yuva boş kaldı." |

**Kilit cümlesi NE GEREKTİĞİNİ söyler, ne zaman biteceğini değil.** Geri
sayım yok, "son şans" yok, "yakında" yok.

**Kısmi kurulum sessiz olamaz.** "Kuruldu" deyip 4/6 kurmak bir yalandır;
çekirdek `setCount` ve `missing`i ayrı taşır ki bu imkânsız olsun.

### Erişilebilirlik

- Her satır ve her eylem düğmesi **≥44pt**; satır yüksekliği Dinamik Tip ile
  **büyür**, küçülmez. Sabit punto yazılmaz.
- Tap jesti VoiceOver'a **DÜĞME** der; etiket **ne olacağını** söyler:
  *"Dizilimi kur, sabah dizilimi, altı parça, ikisi eksik"* — yalnız adı
  okumakla yetinmez.
- Kilitli satır: *"Kilitli. I. dizilim 25 tamamlanmış zincirde açılır. Şu an
  12."* — kilidin **sebebi** ve **mesafesi** okunur.

### Kazanılan ≠ satın alınan

`brandGold` (**#FFD700**) **yalnız yuva-açıldı rozetinde**. Satır gövdesi, ad
metni, eylem düğmeleri **nötr**. Bu sistemde satın alınan hiçbir şey
olmadığı için **nötr karşılığı da yoktur** — ve nöbet iki yönlü sınar:
`edinim=kazanilan ⟺ token=brandGold`, ve `satin-alinan` edinimli kalem
sayısı **0**.

> Altın bir **süs** değil bir **kanıttır**; her yere sürülürse kanıt olmaktan
> çıkar.

---

## ④ NÖBET — `tools/numbers/durus_hafizasi_icerik_guard.py`

**17 yasa · M0 YEŞİL** (`17 yasa YEŞİL · sayaçlar: {'dizilim': 2, 'dize_EN':
25, 'dize_TR': 25, 'capa': 13, 'hareket': 3, 'taranan_swift': 670, 'iddia':
48}`)

| yasa | ne çiviler |
|---|---|
| **Y0** VAKUM | 0 kalem / 0 dize / 0 iddia taranmışsa yeşil **yalandır** |
| **Y1** KANALSIZ İÇERİK YOK | her dizilim kapalı kümeden **bir** kanal taşır |
| **Y2** KANAL KANITI CANLI | 13 çapa sunucu/iOS deposunda **rolüyle** bulunur; depo yoksa yasa KIRMIZI (bakılmayan yer yeşil sayılmaz) |
| **Y3** KANAL BAYRAKSIZ | karışık blok iddiası (bayraklı kardeşler aynı dosyada) + worker kaydı koşulsuz |
| **Y4** REDDEDİLEN KANAL SIZMAZ | dört red gerekçesiyle defterde; bayrak adı **üretilen bölgede** geçemez |
| **Y5** SAYI UYDURULMAZ | 25 ⟺ `GILD_THRESHOLD = 25` · 100 ⟺ `rankStart: 26, rankEnd: 100` |
| **Y6** KAZANILAN ≠ SATIN ALINAN | `kazanilan ⟺ brandGold`; `satin-alinan` = 0; hex FFD700 |
| **Y7** SATILMAZ | metinde satış sözlüğü 0 · çekirdekte `price/sku/StoreKit` 0 |
| **Y8** ÇARPAN YOK | `guc_etkisi/skora_etkisi/stat = yok`; çekirdekte çarpan alanı yok |
| **Y9** BOŞ YUVA MAĞAZAYA ÇIKMAZ | CTA LFA'ya · `MissingRoute` **tek case** · `.store` yasak |
| **Y10** SAHTE ACİLİYET YOK | geri sayım / "last chance" / "son şans" 0 |
| **Y11** SAKİNLEŞTİRME YOK | "don't worry / no pressure / yakında" 0 |
| **Y12** DİL PARİTESİ + [K] | 25 anahtar birebir · 4 mantra aynen · jeton paritesi |
| **Y13** HAREKET KAPISI | PARK-OLCUM ⇒ taban dosyası + `BUILD:` · ham token yasak · `repeat_forever` **alandan** okunur |
| **Y14** MÜHÜR ↔ ÇAĞRI | mühür ⟺ dış çağrı 0 (670 swift tarandı, yorumlar ayıklandı) |
| **Y15** KARANLIK SÖZCÜK ALINMAZ | `stance`/`duruş`/`loadout` 0 · ad dayanağı çakışmayı **adıyla** yazar · canlı strings ile anahtar çakışması 0 |
| **Y16** ÜÇÜNCÜ YUVA VAAT EDİLMEZ | `uretildi=false` · açılma koşulu yazılı · oyuncuya söz edilmez |
| **Y17** ÇEKİRDEK DERLENİR VE GEÇER | swiftc ile probe derlenir + koşar: **48 ✓ · 0 ✕** |

### Nöbet KENDİ yazımında altı kusur buldu (hepsi düzeltildi)

1. **Türkçe küçültme** — `"ÇIKMAZ".lower()` = `"çikmaz"` (I→i). Y9 kendi
   kuralını göremiyordu. `tr_kucult()` eklendi.
2. **`%1$d` içindeki `$`** para işareti sanıldı — altı dize yanlış kırmızı
   yandı. `jetonsuz()` ile biçim jetonları ayıklanıyor.
3. **İnkâr metni kendi jetonunu taşıyor** — `yasam_dongusu` "`repeatForever`
   YOK" yazınca tarama onu ihlal sandı. Bayrak artık **alandan** okunuyor
   (`repeat_forever: false`), proza'dan değil.
4. **SONUC satırı** hem ✓ hem ✕ taşıyor; ham sayım onu bir düşüş sandı.
   Artık yalnız **satır başındaki** işaret sayılıyor.
5. **`sahte_aciliyet` alanı** gerekçe taşıyabilmeli — `== "YOK"` yerine
   `startswith("YOK")`.
6. **Y4 bayrak kuralı** "tüm dosyada yalnız redde geçsin" diyordu ve kendi
   `_kalan` defterini ihlal sandı. Kural **üretilen bölgeye** çevrildi.

---

## ⑤ MUTASYON — `tools/numbers/durus_hafizasi_mutasyon.py`

**22 mutasyon / 22'si KENDİ yasasından yakalandı · 3/3 kontrol yeşil kaldı ·
geri yükleme doğrulandı (exit 0)**

Karne: `karne/durus-hafizasi/mutasyon-2026-09-11.txt` +
kalıcı kopya `ContentPacks/durus-hafizasi/mutasyon-karnesi-2026-09-11.txt`.
Yedek **mutasyondan ÖNCE** diske (`karne/durus-hafizasi/yedek/*.orijinal`) —
`finally` öldürülen süreçte koşmaz.

Öne çıkanlar:

| mutasyon | yasa | yakalandı |
|---|---|---|
| MU05 reddedilen streak kanalı üretime sızar | Y4 | *reddedilen kanal üretimde kullanılmış: ['streak-zinciri']* |
| MU07 eşik 25 → 10 uydurulur | Y5 | *eşik 10 ≠ sunucu literali 25* |
| MU11 dizilime `+%5 drop` eklenir | Y8 | *dizilim HATIRLAR, VERMEZ* |
| MU12 boş yuva "GET IT NOW"a çevrilir | Y9 | *EN_cta LFA'ya çıkmıyor* |
| MU16 hareket CANLI'ya çekilir | Y13 | *taban kırmızıyken PARK-OLCUM olmalı* |
| MU19 "YOUR STANCES" yazılır | Y15 | *alınmış/karanlık sözcük 'stance'* |
| MU21 `max(0, …)` sökülür | Y17 | *✕ eşiği aşanda kalan NEGATİF dönmez* |
| MU22 çekirdeğe `.store` case'i | Y9 | *boş yuva satışa çıkıyor* |

**Kontroller (nöbet aşırı hassas DEĞİL):** çekirdek yorumu değişir · lore
satırı eklenir · dizilimin görünen adı değişir — üçü de **yeşil kaldı**.

---

## 🚫 KOPYALANMAYANLAR

| referanstaki hâl | aldık mı | niye |
|---|---|---|
| **Auto Deploy** (oyun senin yerine en iyi dizilimi kurar) | **HAYIR** | Kendi dizilimini oyunun kurması **ustalığın kanıtını siler**. Bu sistemin tüm tezi oyuncunun yazması üzerine kurulu; oyun yazarsa yazılacak bir şey kalmaz |
| **Satılabilir slot sayısı** (30 ekranın 18'i kısmen kilitli, 1'i ödeme arkası) | **HAYIR** | Yuva satılmaz, kazanılır |
| **Preset = kolaylık ürünü** (ödeyen hızlı hazırlanır) | **HAYIR** | Kolaylık satılırsa **zorluk satılmış olur** — ve zorluk bu oyunda gece bekçisidir |
| **"Önerilen dizilim" rozeti** | **HAYIR** | Oyunun "şunu kur" demesi Auto Deploy'un yumuşak hâlidir |
| **Özel isimler** (karakter · şehir · hamle · ikonografi) | **HAYIR** | Alınan tek şey **mekanizma**: "kombinasyonun kendisi adlandırılabilir bir nesnedir". Ad, eşik, kanal, ton, görsel dil — hepsi bu evrenin kendi ölçümlerinden doğdu |

**Satış hükmü:** ne yuva, ne yuva sayısı, ne dizilimin kendisi — hiçbir para
biriminde (P1X dahil, Gold dahil) satılamaz. Üç anayasa satırı aynı yöne
bakıyor: *erteleme kolaylığı satılamaz* · *kazanılan ve satın alınan aynı
görsel dili paylaşmaz* · *pay-to-win yapısal imkânsız*.

**Dürüst not:** bir dizilimi kurmak, crypto/3'teki klavyeyi yerine takar ve
klavye kaldıraç verir (`leverage = keyboardLevel + 1`). Bu kaldıracı
**dizilim vermez** — **kuşanma** verir; dizilim yalnız oyuncunun kendi
elleriyle zaten yapabileceği altı dokunuşu tekrarlar. Sınır keskindir ve
çekirdek onu yapısal tutar: dizilim kaydında hiçbir çarpan/stat **alanı**
yoktur ⇒ **olmayan alan yanlışlıkla doldurulamaz.**

---

## ⏳ KALAN

| kalem | durum | niye |
|---|---|---|
| **FOOTING III** | ÜRETİLMEDİ | `SEASON_ENABLED` prod durumu ölçülemedi. Bayrak açık ölçüldüğü **gün** eklenir, önce değil — bugün üretilseydi açıldığı gün tamamlanamayan bir vaat olurdu. **Premium raydan ASLA** |
| **Hareket** | PARK-OLCUM | Kapı-1 iki yarısıyla (min fps ≥110 · hitch ≤5 ms/s) yeşile dönene kadar sevk edilmez |
| **Sunucu sayacı** `footingChainCount` | SÖZLEŞME yazıldı, KOD yazılmadı | Yeni kolon migration ister; bu tur commit atmıyor. Sözleşmenin dayandığı **13 çapa** nöbetle çivilendi — kolon açıldığı gün nöbet adıyla kontrol eder |
| **Yüzey bağlama** | MÜHÜRLÜ | Açılış üç adım ve üçü de çekirdeğin **dışında**: sunucu sayacı → iki sayfaya şerit → mührün kaldırılması |

---

## Dosyalar

```
ContentPacks/durus-hafizasi/durus-hafizasi-icerik.json        tek gerçek kaynak
ContentPacks/durus-hafizasi/Footing.en.strings.pending        EN kanonik (25 anahtar)
ContentPacks/durus-hafizasi/Footing.tr.strings.pending        TR pariteli
ContentPacks/durus-hafizasi/mutasyon-karnesi-2026-09-11.txt   kalıcı karne
CryptoHighway/Components/Footing/FootingCore.swift            mühürlü saf çekirdek
tools/numbers/durus_hafizasi_probe.swift                      48 iddia, derlenir+koşar
tools/numbers/durus_hafizasi_icerik_guard.py                  17 yasa, M0 yeşil
tools/numbers/durus_hafizasi_mutasyon.py                      22 mutasyon + 3 kontrol
karne/durus-hafizasi/                                         karne + yedek
```
