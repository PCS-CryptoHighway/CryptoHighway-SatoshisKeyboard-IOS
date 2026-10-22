# Blok 355 · K1 Ö2-a — Living Glass Metal pipeline ön-ısıtma + stitchable bağlama kusuru (2026-10-16)

İş (orkestra, mimari not §6 K1): `LivingGlassRenderer.init()` içindeki senkron
`makeRenderPipelineState` Pro ilk açılışta ana thread'i 191–224 ms bloke ediyordu
(Blok 301). Paylaşılan pipeline tekili + açılış sonrası arka iş parçacığında bir
kez derleme; görünüm hazırı alır; hazır değilse eski davranış. Kabul: Pro hang
içinde `MTLCompilerScheduler::buildRequest` beklemesi 0 ms · Pro hang ≤ 360 ms.

Ortam: dal `sk-ios-ilk-355` (← 301 ucu 5d9997cd), imzalı Release build-for-testing
(`SK_API_BASE=http://127.0.0.1:3000`, dd scratchpad), klon sim **SK-ilk-355**
`A1156F07…` ← SK-tf-203 (oturumlu), 263/301 UITest'i `Kaydirma219Olcum` aynen,
`SK_IZ_MODU=sistem scripts/kaydirma-olc.sh` + `sistem-izi-oku.py` (301 ile aynı
araç). Yük kapısı her dil öncesi (1 dk < 40, xcodebuild < 3). Cihaz: **ölçülemedi**
(Reader, Ö0).

## 1. Ölçüm A — ısıtma (bağlama düzeltmesinden önce), önce/sonra dönüşümlü 2 koşu × EN/TR

| Koşu | Dil | Yük tetikte (1/5 dk) | Pro hang | Running | Blocked | `buildRequest` hang içi | Activity hang | Running | Blocked |
|---|---|---|---|---|---|---|---|---|---|
| önce-1 (5d9997cd) | EN | 159/162 ¹ | **462** | 245 | 216 | **195,0** | 662 | 616 | 43 |
| önce-1 | TR | 13/23 | **615** | 323 | 291 | **241,9** | 668 | 537 | 127 |
| sonra-1 (4444e9f2) | EN | 13/15 | **377** | 316 | 59 | 1,0 ² | 548 | 480 | 65 |
| sonra-1 | TR | 13/16 | **412** | 367 | 42 | 1,2 ² | 673 | 634 | 36 |
| önce-2 | EN | 13/14 | **516** | 280 | 235 | **191,6** | 439 | 423 | 14 |
| önce-2 | TR | 13/14 | **517** | 290 | 226 | **193,2** | 510 | 460 | 48 |
| sonra-2 | EN | 12/14 | **328** | 291 | 36 | 1,0 ² | 407 | 391 | 14 |
| sonra-2 | TR | 14/15 | **346** | 305 | 40 | 1,1 ² | 531 | 497 | 31 |

¹ Öteki oturumların `node` yükü; hang'de Runnable/Preempted 0 → hang'in kendisi yük
gürültüsü değil (sayılar 301'in 519–623 bandında). ² Çağıran **ana thread'de
`LivingGlassPipeline.derle()`** — yani `state` hiç dolmuyordu; bkz. §2.

Okuma: bekleyen dilim gitti (Blocked 216–291 → 36–59), hang −85…−203 ms; koşu 2
eşiğin altında (328/346), koşu 1 üstünde (377/412; koşan dilim 316/367, 301'in
289–358 bandının üst ucu). Ama kabulün "`buildRequest` 0 ms" yarısı tutmadı ve
sebebi kodun kendisinde değildi.

## 2. Kök neden (Debug `os_log`, `subsystem sk.lg`, sim)

Isıtma koştu, arka thread'de, bir kez — ve **derleme hata verdi**:

```
makeRenderPipelineState HATA: Error Domain=CompilerError Code=2
  "error: unresolved visible function reference: livingGlass
   Reason: visible function not loaded"
pipeline DERLENDİ · main=false · sonuç nil · derleme 1
```

`lg_fragment` `[[stitchable]] livingGlass`i çağırıyor; stitchable bir **visible
function**'dır ve pipeline'a `MTLLinkedFunctions` ile bağlanmadan derlenmez. Bu
descriptor 10-02'nin (`fa99c8f6`) `LivingGlassRenderer.init()`indekiyle bayt bayt
aynıydı → **10-02'den beri her çizicinin pipeline'ı nil**, `draw()` ilk satırında
dönüyor, **Living Glass zemini hiç çizilmiyordu.** 301'de ölçülen 191–242 ms
"derleme" başarısız bir derlemeydi; Activity'deki 2–3 ms ×2 (301 ve önce-1/2) aynı
hatanın önbellekli yinelenmesi; bu yüzden önce/sonra kareleri "aynı" görünüyordu.
Isıtma kodunda `state` nil kalınca her çizici ana thread'de 1 ms'lik önbellekli
hatayı yineledi — §1'deki ² budur.

Düzeltme (`69d04b74`, aynı dosya, shader değişmedi): `derle()`
`lib.makeFunction(name: "livingGlass")` → `MTLLinkedFunctions` →
`d.fragmentLinkedFunctions`. Debug kanıt: `pipeline DERLENDİ · main=false · sonuç
ok · derleme 1`. "Aynı rol" taraması: uygulamada başka `make*PipelineState` sitesi
0, başka stitchable shader 0. Günlükler: `debug-isitma-hata.log` · `debug-isitma-ok.log`.

## 3. Ölçüm B — ısıtma + bağlama düzeltmesi (69d04b74), 2 koşu × EN/TR

| Koşu | Dil | Yük tetikte (1/5 dk) | Pro hang | Running | Blocked | `buildRequest` hang içi | ana thread `derle()` | Activity hang | Running | Blocked |
|---|---|---|---|---|---|---|---|---|---|---|
| sonrab-1 | EN | 14/19 | **365** | 318 | 46 | **0,0** | 0 | 463 | 440 | 21 |
| sonrab-1 | TR | 28/17 | **370** | 319 | 50 | **0,0** | 0 | 524 | 466 | 56 |
| sonrab-2 | EN | 12/16 | **335** | 295 | 39 | **0,0** | 0 | 104 ³ | 71 | 31 |
| sonrab-2 | TR | 13/12 | **345** | 282 | 62 | **0,0** | 0 | 482 | 421 | 59 |

³ Bu koşuda Activity penceresinde büyük hang oluşmadı (en uzun 104 ms); tek
koşu, kazanç sayılmaz.

Kabul: `buildRequest` hang içinde **0 ms ✓ 4/4** (A'da 1 ms'lik önbellekli hata
vardı; B'de 0, ana thread'de `derle()` 0). Pro hang ≤ 360: **2/4** (335 · 345 ✓ ·
365 · 370 ✕, 5–10 ms üstünde) — bkz. §5. Dört test geçti; hang'lerde Runnable 0.

## 4. Kare (görsel kabul) — `kare/`

`en-pro-activity.png` (Pro › ACTIVITY, testin aldığı kare; Pro kökü karesi 219
testi almıyor): **önce** ve **sonra** (ısıtma, bağlama yok) karelerinde kartların
arkası düz koyu zemin; **sonrab** karesinde Living Glass zemini — retrowave
perspektif ızgara + ufuk — kartların arkasında görünür (EN + TR). `piksel-diff.py`:
aynı build iki kare (önce-1 ↔ önce-2) **%2,6** (matrix yağmuru + saat); önce-1 ↔
sonrab-1 **%13,1** — zemin. Kare = 10-02'nin "görsel eksiltme yok" sözünün geri
gelmesi; yeni tasarım değil, Reader görür ve "olur" der.

## 5. Dürüst okuma

- Bekleyen dilim (Metal derlemesi) ana thread'den indi: Blocked 216–291 → 36–59
  (A) / 46–50 (B1); `buildRequest` 192–242 → 0.
- Pro hang 462–615 → B 365/370/335/345 (ort. 354): koşu 2 eşiğin altında, koşu 1
  5–10 ms üstünde; kalan 282–319 ms **koşan** dilim (conformance + metadata + body, 301 §1.2) — Ö2-b/Ö3 işi
  (mimari not §2: "Ö2-a tek başına hedefi tutmaz").
- Zemin artık gerçekten çizildiği için çizim thread'i çalışıyor (30 fps tavan);
  ana thread hang'ine girmiyor (Blocked'da LivingGlass satırı yalnız `init()`in
  0,6–0,8 ms ×2 XPC'si = `makeCommandQueue`).
- Activity 407–673: tamamen CPU, bu dilimin dışı (301 ile aynı).

## Ölçülemeyenler
- Cihaz (Ö0, Reader): sim sayısı cihaz sayısı değildir; cihazda derleme süresi ve
  zeminin kare maliyeti ayrıca ölçülür.
- Dokunuş anında DEBUG `HAZIR · main=true` satırı: sim panel izni gelmedi
  (Reader uzakta); yerine Release izi (ana thread'de `derle()` 0) okundu.
- Hitch (sim'de yok) · ses/haptik (sim).
