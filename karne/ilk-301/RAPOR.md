# Blok 301 · Pro ilk dokunuşta ana thread NEYİ bekliyor — System Trace (2026-10-16)

Soru (263'ten devir): Pro dünyasına ilk dokunuşta hang'in ~%45'i ana thread'in
**beklediği** süre (Time Profiler örneklemiyor). Ne bekliyor: kilit, dispatch_sync,
XPC, dosya, font, WebKit…? Ürün kodu değişmedi.

Yöntem: dal `sk-ios-ilk-301` ← 263 ucu 534014f6. 263'ün UITest'i aynen
(`Kaydirma219Olcum`), imzalı **Release** build-for-testing (`SK_API_BASE=http://127.0.0.1:3000`,
dd scratchpad), klon sim **SK-ilk-301** `02CC932F…` ← SK-tf-203 (oturumlu). Ölçüm betiği
`scripts/kaydirma-olc.sh` yeni kip **`SK_IZ_MODU=sistem`**: `xctrace record --instrument
'Thread Activity' --instrument 'System Call Trace' --instrument 'Virtual Memory Trace'
--instrument 'Time Profiler' --instrument 'Hangs' --attach <pid>`; kayıt testin
`dunya-fun-dokun-son` damgasında başlar, `pro-activity-dokun-son` damgasında SIGINT ile
biter (pencere 41–43 s, iz 1,4–1,6 GB; yazımı ~140 s). Damga artık test tarafından
`SK_KARE_DIZIN/<dil>-damga.txt`e de yazılır (xcodebuild günlüğü tamponlu). Okuyucu
`scripts/sistem-izi-oku.py` (thread-state · syscall + backtrace · virtual-memory;
263 okuyucusu aynı izde Hangs + semboller). 2 koşu × EN/TR, **dört test geçti**, kapı
açık (tetikte load 11–16).

Ölçülüp öğrenilen araç tuzakları: sim'de **'System Trace' şablonu `--attach` kabul etmiyor**
("Cannot find process for provided pid"; Time Profiler ediyor); `--all-processes` 4 s = 833 MB
→ pencere + tekil instrument'lar. SIGINT'ten sonra kayıt yazımı 120 s'yi aşıyor; 120 s'de
KILL izi **bozuyor** ("instrument run data is missing", koşu 0 EN) → bekleme 900 s.

## Sonuç — hang başına ana thread durumu (ms)

| Koşu | Hang | Süre | Running | Blocked | Runnable/Preempted | Blocked'ın sembolü (ilk üç) |
|---|---|---|---|---|---|---|
| 1 EN | Pro dünyası | **563** | 303 (54 %) | **259 (46 %)** | 0 | **203 `LivingGlassRenderer.init()` → `MTLCompilerScheduler::buildRequest` → `kevent_id`** · 10 `UIImage.init(data:)` (dyld mach_msg + `read`) · 9 `AmbienceManager.transition` (`CAGuard::WaitFor`) |
| 1 TR | Pro dünyası | **521** | 293 (56 %) | **226 (44 %)** | 0 | **191 aynı Metal derlemesi** · 9 `AmbienceManager` · 9 `UIImage.init(data:)` |
| 2 EN | Pro dünyası | **519** | 289 (56 %) | **229 (44 %)** | 0 | **191 aynı Metal derlemesi** · 10 `AmbienceManager` · 10 `UIImage.init(data:)` |
| 2 TR | Pro dünyası | **623** | 358 (57 %) | **263 (42 %)** | 0 | **224 aynı Metal derlemesi** · 14 `UIImage.init(data:)` · 7 `AmbienceManager` · 9 eşleşmeyen |
| 1 EN | Pro › ACTIVITY | 481 | **436 (91 %)** | 43 | 0 | 25 eşleşmeyen · 3 CoreUI `_ReadPage` · 2 XPC sync (`LightweightCharts` ivar destroyer) |
| 1 TR | Pro › ACTIVITY | 479 | **443 (92 %)** | 34 | 0 | 23 eşleşmeyen · 4 `_ReadPage` · 2 XPC |
| 2 EN | Pro › ACTIVITY | 442 | **417 (94 %)** | 23 | 1 | 4 XPC · 3 eşleşmeyen |
| 2 TR | Pro › ACTIVITY | 443 | **428 (97 %)** | 13 | 0 | 3 eşleşmeyen |

Running/Blocked = `thread-state` (sistem okuyucusu); 263 okuyucusunun Time Profiler "koşan %"si aynı izde 54–58 / 91–97 ile tutarlı.

**Cevap:** Pro'da bekleyen sürenin **~%80'i tek yer**: `CryptoView` → `FocusChamberEnvironment`
› `neutralChamber` → `LivingGlassLayer` → `LivingGlassMetalBridge` → `LivingGlassMetalView.init`
→ **`LivingGlassRenderer.init()`** (`NewComponents/Pulse/LivingGlassMetalView.swift:117–135`):
`makeDefaultLibrary` + `makeFunction` ×2 + **`makeRenderPipelineState(descriptor:)` senkron**;
Metal derleyici servisi (`MTLCompilerScheduler::buildRequest`) `kevent_id`'de **191–203 ms**
bekletiyor. Aynı kurulumun 2., 3. açılışında da aynı (sim'de açılışlar arası pipeline
önbelleği yok). Kilit/dispatch_sync/WebKit/font değil; XPC sync yalnız 2–3 ms
(`SKKokKabuk.perfEkranYaz`), dosya `read` 2 ms, CoreText `madvise` 2–3 ms, sayfa hataları
toplam 23 ms (×1.800, en büyüğü CoreUI asset 2,8 ms). Runnable/Preempted 0 → Mac yükü değil.

**Activity:** %91–97 koşuyor; bekleme 23–43 ms. Bekleyen payı yok → kazanç yalnız CPU
tarafından (conformance 125 ms + `@Published` setter'ları LFA 69+18 · Signal 12 · TrueMind 6,
263'teki gibi).

Pro'nun koşan ~290–300 ms'si (263 okuyucusu, aynı iz): conformance 101 (çağıran SwiftUI
`makeBody` 23 · `fields(of:)` 20 · `TupleTypeDescription` 14 · Combine `Published.access` 13)
· `FocusChamberEnvironment.body` kapanışı 29 · `UIImage.init(data:)` 13 · metadata 26.

Pencere geneli (dokunuş + 2,5 s, hang dışı): `-[_MTLCommandBuffer waitUntilScheduled]` 186 ms
×221 ve XPC sync 121 ms ×559 (EN koşu 1) ana thread'de — CoreAnimation/RenderBox çizim turu
işi, hang'in dışında; kare kaçırma konusu, cihaz Hitches (Ö0).

## Ölçülemeyenler
- Cihaz (Metal pipeline önbelleği cihazda ilk açılıştan sonra beklemeyi düşürür mü) — Reader (Ö0).
- "Eşleşmeyen" 3–25 ms Blocked aralıkları: syscall tablosunda örten çağrı yok (muhtemelen
  sayfa hatası / çekirdek içi bekleme) — sembol **ölçülemedi**.
- `made-runnable-by` (uyandıran thread) sim izinde boş geldi → "kim uyandırdı" **ölçülemedi**;
  sembol syscall backtrace'inden okundu.
- Hitch (sim'de yok) · ses/haptik (sim) · Pro kökü karesi (219 testi almıyor).

Mimari not: proje kökü `IOS-ILK-DOKUNUS-MIMARI-NOTU.md` (Ö2 seçenekleri, DEBUG sayaç şartı,
dersler dayanağı, dilim planı). Ham: `kosu1/kosu1.log` · `kosu2/kosu2.log` · damgalar;
izler scratchpad'de (silindi).
