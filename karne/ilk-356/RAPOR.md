# Blok 356 · K2 Ö2-b — görünmez host'ta tip kümesi ısıtma: ÖLÇÜM prototipi (2026-10-16)

İş (orkestra, mimari not `IOS-ILK-DOKUNUS-MIMARI-NOTU.md` §3 Ö2-b · §6 K2):
Pro'nun ilk dokunuşta kalan ~280–320 ms koşan dilimi (conformance + metadata +
`FocusChamberEnvironment.body`, 355 sonrası) için Pro + ACTIVITY tip kümesini
açılıştan sonra, boşta, **görünmez bir `UIHostingController`da** bir kez kurup
ısıtmak. ŞART: DEBUG sayaçla görünmez host'ta `onAppear` / `.task` / ağ isteği /
`kokGorundu` / push izni / telemetry **0** — biri bile > 0 ise ürüne girmez.
Ürün davranışı değişmedi; prototip yalnız `DEBUG || SK_ISITMA_OLCUM` altında
(Release'te derlenmez; DEBUG'da varsayılan kapalı).

Ortam: dal `sk-ios-ilk-356` (← 355 ucu 52efe006), klon sim **SK-ilk-356**
`6F3FD14A…` ← SK-tf-203 (oturumlu), yerel sunucu 127.0.0.1:3000 (canlı, `node`).
Debug kanıtı: imzalı Debug build + `simctl launch` argümanları. Release ölçümü:
imzalı Release build-for-testing ×2 — **önce** = bayraksız (prototip derlenmez)
· **sonra** = `SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) SK_ISITMA_OLCUM'`
(`sk.isitma` dizesi ikilide 4 / önce 0) — 263/301/355 UITest'i `Kaydirma219Olcum`
aynen, `SK_IZ_MODU=sistem scripts/kaydirma-olc.sh` + `sistem-izi-oku.py` +
`kaydirma-trace-oku.py`. Yük kapısı her dil öncesi (betik). Cihaz: **ölçülemedi**
(Reader, Ö0).

## 1. Prototip (ne kuruldu)

`CryptoHighway/SK/Kabuk/SKIsitmaPrototipi.swift` (+ `AppCoordinator.startMainFlow`
sonunda tek çağrı, + 4 sayaç yuvası: `APIClient.send` · `SKKokYanEtkileri.kokGorundu`
· `FunnelTelemetry.emit` · `NotificationsDevicesViewModel.askForPermission`; hepsi
`#if DEBUG || SK_ISITMA_OLCUM`):

- Gerçek kök kurulduktan 2,5 s sonra (`startMainFlow` → cross-dissolve → boşta),
  **aynı `router` + aynı `ortakOrtam` zinciri** (28 VM, sahte nesne yok) ile iki
  dilim, iki ayrı main-queue turu: **Pro** = `SKDunyaKoku(dunya: .pro, …)` (SK
  kökündeki yolun aynısı → `CryptoView` + A8 bayrağı) · **ACTIVITY** =
  `router.destinationView(for: .activity).modifier(SKItilenKabuk(dunya: .pro))`
  (itilen ekranın yolunun aynısı).
- Host hiçbir pencereye eklenmez (`pencerede=false` her satırda); 5 s sonra
  bırakılır. Sayaç penceresi 5 s + 1 s.
- Üç kuruluş yöntemi (`-sk_isitma_yontem`): `yukle` (yalnız `loadView`) ·
  `olcu` (`sizeThatFits`) · `yerlesim` (`sizeThatFits` + `layoutIfNeeded`).
  `-sk_isitma_kontrol`: pencere açılır, host kurulmaz (aynı penceredeki gerçek
  uygulama trafiğinin tabanı).
- Prob: her dilimin köküne sarılı `SKIsitmaProbu` — gövde değerlendirmesi,
  `onAppear`, `.task`, `onDisappear` sayar. Çocukların `onAppear`/`.task`'ı aynı
  mekanizmayla ateşlenir; proba ek olarak ağ yuvası çocukların `.task` gövdelerinin
  (263'te taşınan 30 çağrı) gerçekten koşup koşmadığını yol adıyla gösterir.

## 2. Yan etki sayaçları (Debug, sim SK-ilk-356, EN, 4 koşu) — ŞART BOZULDU

Dosyalar: `debug-sayac/isitma-sayac-{kontrol,yukle,olcu,yerlesim}.txt`.

| Koşu | Dilim süresi (main) | gövde | `onAppear` | `.task` | `onDisappear` | ağ | `kokGorundu` | push izni | telemetry | bellek MB (önce → ağaç → bırakınca) |
|---|---|---|---|---|---|---|---|---|---|---|
| kontrol (host yok) | — | 0 | 0 | 0 | 0 | **0** | 0 | 0 | 0 | 72,1 → 112,6 → 112,7 |
| `yukle` (yalnız loadView) | pro 0,5 · activity 0,2 ms | **0** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 75,0 → 112,2 → 112,1 |
| `olcu` (sizeThatFits) | pro 71,6 · activity 136,2 ms | 2 | **2** | **2** | 2 | **25** | 0 | 0 | 0 | 77,3 → 126,2 → 120,7 |
| `yerlesim` (+ layoutIfNeeded) | pro 90,1 · activity 146,0 ms | 2 | **2** | **2** | 2 | **25** | 0 | 0 | 0 | 72,6 → 126,0 → 120,8 |

Ağın 25'i (kontrolde 0 → hepsi görünmez host'un; yol adları Pro + ACTIVITY
`.task` gövdelerinin ta kendisi): `GET /market/chart` · `/market/tickers`
(`marketVM.start`) · `/active-intel` ×2 · `/processing-queue` · `/v3/badges` ×2
· `/users/…/items` ×6 · `/users/…/items/equipped/lfa` ×2 · `/users/…/items/game/lfa`
· `/daily-challenge/today` · `/tme/home` · `/intel/progress` ×2 · `/intel/positions`
· `/intel/current` · `/intel/can-execute` · `/intel/cards` · `/users/…/memory-core`.
Bellek: ağaç tutulurken +50 MB, bırakınca ~+45 MB kalıyor (VM'ler dolu veriyle;
kontrolün +40'ı gerçek kökün kendi yüklemesi).

**Okuma (yapısal, iki yöntemde de aynı):**
1. SwiftUI'da `onAppear`/`.task` pencereye değil **görünüm grafiğine** bağlı: gövde
   değerlendirilen her görünüm için ateşlenir, host pencerede olmasa da. Isıtma
   (conformance/metadata/`DynamicPropertyCache`) ancak gövde değerlendirilince
   olur → **ısıtma ≡ `onAppear`/`.task`**. Üçünü ayıran yöntem yok: `yukle` gövdeyi
   hiç değerlendirmez (0,5 ms, gövde 0) = ısınma yok.
2. `kokGorundu` · push izni · telemetry 0 (bu ağaçta değiller — SK kök katmanı
   ısıtılmadı); ama ŞART "biri bile > 0" diyor: `onAppear` 2 · `.task` 2 · ağ 25.
3. Mimari notun riski ("onAppear zinciri yanlışlıkla koşarsa davranış değişir")
   gerçekleşti: ısıtma anında Pro'nun `marketVM.start` (mum akışı) + `handleRefresh`,
   ACTIVITY'nin LFA/kullanıcı/intel çağrıları oyuncu görmeden koşar; `@AppStorage`
   `proSimNoticeShown` gibi tek-sefer bayraklar `onAppear`da yazılır (görünmez
   host'ta yazıldıysa oyuncu interstitial'ı hiç görmez — davranış değişimi).

## 3. Release ölçümü — önce/sonra (bayraksız ↔ bayraklı), dönüşümlü 2 koşu × EN/TR

Sekiz test geçti; her dilde tetikte load 11–24 (kapı açık); hang'lerde
Runnable/Preempted 0–1 (yük değil). Günlükler `{once,sonra}-kosu{1,2}/`.
Bayraklı kopyanın kendi sayacı (Release, TR koşusu, `sk-isitma-sayac-release-tr.txt`)
Debug ile aynı: `onAppear` 2 · `.task` 2 · ağ 25 · ötekiler 0; dilim pro 78–94 ·
activity 138–186 ms (ana thread, oyuncu görmeden; her biri < 250 ama 100'ün üstü).

| Koşu | Dil | Pro hang | Running / Blocked | Pro conformance | Activity hang | Running / Blocked | Activity conformance |
|---|---|---|---|---|---|---|---|
| önce-1 | EN | **361** | 325 / 35 | 98 | 0 ¹ | — | — |
| önce-1 | TR | **356** | 309 / 46 | 107 | **552** | 487 / 63 | 146 |
| sonra-1 | EN | **255** ² | 250 / 6 | ² | **249** | 233 / 15 | ³ |
| sonra-1 | TR | **182** | 155 / 25 | ³ | **263** | 237 / 25 | **3** |
| önce-2 | EN | **384** | 315 / 67 | 113 | **566** | 491 / 72 | 149 |
| önce-2 | TR | 0 ¹ | — | — | **562** | 490 / 70 | 147 |
| sonra-2 | EN | **163** | 142 / 20 | ³ | **259** | 232 / 25 | **4** |
| sonra-2 | TR | **167** | 149 / 17 | ³ | **228** | 215 / 11 | ³ |

¹ Hangs aracı o pencerede hang kaydetmedi (en uzun blok 1,9–2,6 s = XCUITest
yoklaması); tek koşu, sayılmaz. ² Pro sonra-1 EN 255 ms: Time Profiler okuyucusu
"koşan 10 ms (%4) → yük" dedi, thread-state okuyucusu Running 250 / Blocked 6 —
iki okuyucu çelişiyor; o hang'in payı **ölçülemedi**. ³ 263 okuyucusu sembol
payını yalnız ≥ 250 ms hang'e basar; 250'nin altındaki hang'lerde conformance
payı **ölçülemedi**.

**Okuma:**
- Pro ilk dokunuş hang: 356–384 → **163–255** (ort. 367 → 192, −175 ms); Activity:
  552–566 → **228–263** (ort. 560 → 250, −310 ms). Dördü de ≤ 250 hedefinin
  çevresinde (Pro 3/4 altında; Activity 2/4 altında, 259/263 sınırda).
- Activity'de ölçülen conformance 146–149 → **3–4 ms**: tip kümesi gerçekten ısındı
  (Ö2-b'nin iddiası doğru). Ama "sonra" sayısı **yalnız ısıtma değil**: görünmez
  host'ta `.task`lar koştuğu için (ağ 25) dokunuş anında VM'ler zaten dolu —
  263'ün `@Published` setter'ları (LFA 69+18 · Signal 12 ms) ve ağ-yanıt
  turları pencereden çıkıyor. Kazancın ısıtma payı ile "veri hazır" payı bu izden
  ayrılamıyor (ayırmak için yan etkisiz bir ısıtma gerekir — o da yok, §2).
- Kazanç ≥ 80 ms kapısı (mimari not §6 K2) sayıca tutuyor; **sayaç 0 kapısı tutmuyor**.

## 4. Hüküm — K3 (Ö2-b ürün) için öneri: RED (bu biçimde)

- ŞART bozuldu ve sebebi tasarımın kendisinde: SwiftUI'da gövde değerlendirmesi
  ile `onAppear`/`.task` aynı mekanizmadır; görünmez host, pencere, `sizeThatFits`
  ya da `loadView` bunu ayırmıyor (dört yöntem, Debug + Release, 6 koşu, hepsi
  aynı). Isıtan her kuruluş Pro'nun `marketVM.start`/`handleRefresh`'ini ve
  ACTIVITY'nin 20+ ağ çağrısını oyuncu görmeden koşturur; tek-sefer `onAppear`
  bayrakları (`proSimNoticeShown`, coachmark) görünmez host'ta yazılabilir =
  davranış değişimi ("eksiltme yasak" + KARAR 52 canlı dil kuralının dışı ama
  oyuncunun görmediği bir yüzeyde ağ/veri değişimi).
- Mimari not §3'ün risk satırı ("onAppear zinciri yanlışlıkla koşarsa davranış
  değişir → DEBUG sayaç kapısı") tam bunu önlemek içindi; kapı kırmızı.
- Prototip ürüne girmez: dosya `DEBUG || SK_ISITMA_OLCUM` altında kalır (ölçüm
  aracı olarak; nöbet + mutasyonla kilitli), ürün yolu değişmedi.

Yolun devamı (öneri, karar orkestra/Reader — dersler KARAR 16):
1. **Ö3 tip azaltma** (10-03 planı): Pro'nun kalan 280–320 ms'si conformance
   98–113 + metadata 14–24 + gövde; Activity'de conformance 146–149. Tip kümesi
   küçülürse ısıtma gerekmez.
2. Ö2-b'yi **yan etkileri kapılayarak** (ürün görünümlerinde `.task`/`.onAppear`
   gövdelerine `@Environment(\.skIsitmaIcinde)` kapısı — 263'ün 30 `.task` yeri +
   tek-sefer bayraklar) yapmak mümkün ama 30+ ürün dosyasına dokunan bir
   davranış/mimari karar; ayrı not ve "ilerle" ister.
3. Cihaz (Ö0, Reader): sim sayıları cihaz sayısı değildir.

## Ölçülemeyenler
- Cihaz · hitch · ses/haptik (sim) · Pro kökü karesi (219 testi almıyor).
- Pro sonra-koşularının conformance payı (hang < 250 → okuyucu pay basmıyor;
  sonra-1 EN'de iki okuyucu çelişti).
- Kazancın ısıtma payı ↔ "veri hazır" payı ayrımı (yan etkisiz ısıtma yok).
- Kare: ürün davranışı ve görünen kare değişmedi (prototip Release'te yok);
  önce/sonra kare farkı ölçülmedi — bayraklı kopya ürün adayı değil.
