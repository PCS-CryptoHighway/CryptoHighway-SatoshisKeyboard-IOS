# Blok 371 · Ö7-e — R1–R4 sayım koşusu (2026-10-22) · 2 koşu × EN/TR TAMAM

Okuma kuralı `OKUMA.md`. Bu dosya **sayımlardır**: kimlik doğum/ölüm, çağrı, görev başlangıç/iptal.
Sayım yükten ve API yanıtından bağımsızdır. Hang/ms, yayın sayısı ve rozet bu dosyada **karar girdisi
değildir** (aşağıda "Ortam").

Ortam: klon sim **SK-ilk-365** `B534FE1F…`, imzalı (adhoc) Release build-for-testing,
`SK_API_BASE=http://127.0.0.1:3000`, b0 = `SK_K4_ABLATION`, R4 = `+ SK_K4_USTCAM_DUZ` (derleyici
satırında `-D` görüldü). Koşu: `scripts/kaydirma-olc.sh` `SK_IZ_MODU=sistem SK_PAY_ESIK=100
TEST_RUNNER_SK_K4_KISA=1`. **16 testin 16'sı geçti.**

**Sayacın çağrı anında arttığı:** `LFAViewModel.fetchEquippedItems` ilk satırı
`SKK4Ablation.esyaCagrisi()` (uid ve ağdan önce) · çalışma anında çağrı ms'leri yanıt yayınlarından önce
(R1 EN: çağrı 456–458, `equippedItems` 528–529).

## Sayımlar

| Koşu | koşu · dil | `activity` doğum / ölüm (ms) | `fetchEquippedItems` |
|---|---|---|---|
| **R1** Pro › ACTIVITY (`kimlik,sayac,yayin_ad`) | 1 EN | [-1 216] / [467] | **4** |
| | 1 TR | [-2 292] / [662] | **4** |
| | 2 EN | [-1 162] / [408] | **4** |
| | 2 TR | [-2 303] / [823] | **4** |
| **R2** Pro › ACTIVITY (`kimlik,sayac,task_gecik`) | 1 EN | [-1 139] / [397] | **4** (356 357 · 3237 3238) |
| | 1 TR | [-1 162] / [441] | **4** (392 393 · 3269 3269) |
| | 2 EN | [-2 215] / [1283] | **4** (437 437 · 3285 3285) |
| | 2 TR | [-2 243] / [696] | **4** (624 625 · 3453 3454) |
| **R3** Train › TRUE MIND (`kimlik,sayac` + senaryo) | 1 EN / 1 TR / 2 EN / 2 TR | [0] / [] ×4 | **2** ×4 |
| **R4** Pro › ACTIVITY `USTCAM_DUZ` (`kimlik,sayac`) | 1 EN / 1 TR / 2 EN / 2 TR | [-2] · [-1] · [-2] · [-1] / [] | **2** ×4 |

Öteki kimlik alanları (ham satırlar `sayim/*-sk-k4.txt`):
- **R1:** `lfabutton` ve `lfaequip` de 2 doğum, 1 ölüm. `activity:bas` ×2 (ör. 206 · 288).
  ustcam pro `t → f` **tek geçiş**, Activity'nin ilk gövdesinden sonra (138–262 ms). Kök onAppear 1¹.
- **R4:** her kimlik 1 doğum, `activity:bas` ×1. ustcam pro `t → f` geçişi Activity'nin ilk gövdesinden
  **önce** (-5 … -101 ms).
- **R3:** her kimlik 1 doğum. Pro'ya gidilmediği için ustcam pro yok.
- **R2:** ilk görev iptal ediliyor (`activity:iptal` / `uyan/c`). İptal anı: koşu 1 EN 246 ms ·
  TR 270 ms; koşu 2 EN 320 ms · TR 484 ms. İkinci `activity:bas`: 205 · 228 · 281 · 377 ms. İkinci
  örneğin görevi yaşıyor (`uyan/-`, 3237–3453 ms).

¹ Sayaç süreç başından sayar, pencereye bakmaz. Açılıştaki görünme kesin olduğundan pencere içinde
kök VC değişimi **0**.

## Hüküm (2 koşu × EN/TR, 16/16 aynı yönde)

- **R3 = 2 ve R4 = 2:** kök sebep **`SKUstCamYuvasi`** dalıdır. Gövdesi
  `if icerikte { … content … } else { … content … }` biçiminde.
  - Ustcam `t → f` geçişi Activity kurulduktan sonra geliyor. Bu geçiş `content`i öteki dala taşıyor.
    SwiftUI yeni bir kimlik doğuruyor: Activity, LFAButton ve LFAEquipmentSection ikinci kez kuruluyor.
  - İlk örneğin görevleri 246–484 ms'de iptal ediliyor. Ama iptal edilen görev `fetchEquippedItems`'ı
    yine de çağırıyor; çağrı sayısı 4 buradan geliyor.
  - Ortak yol (NavigationStack / TabView / `AnyView`) **temiz**: R3'te çift yok.
  - Dalsız ikizde (R4) geçiş Activity'den önce bitiyor ve tek kimlik kalıyor.
- Mimari not §7'ye göre öneri **O1**. Karar orkestranın, ders yoluyla.
- R2 ms değerleri tablodaki beklentiye yön olarak uyuyor: iptal var, ikinci başlangıç ≈ 200–380 ms.
  Ama koşu 2 TR'de iptal 484 ms ve > 340. Mutlak ms yükle oynuyor; tetikte 1 dk load 12–72.

## Ortam: yanıta bağlı değerler (karar girdisi DEĞİL)

- Yerel API'nin Redis'i (6380) **14:4x'e kadar kapalıydı** (orkestra 14:4x). Bu yüzden rozet ve
  `/v3/badges` istekleri bitmiyordu.
  - R1 koşu 1 · R3 koşu 1 · R4 koşu 1 · R2 koşu 1 · R1 koşu 2 (EN 14:26, TR 14:40) bu dönemde alındı:
    **ortam: Redis 6380 kapalı**.
- API ~15:4x'te yeniden başlatıldı. 15:46'da `/health` yanıt vermiyordu, 15:5x'te sağlıklı açıldı.
  - R2 koşu 2 (15:46–16:29) bu geçişe denk geldi.
- **LFA yayın sayısı:** R1 17 · 17 · 17 · 28, R2 15–28, R3 14, R4 11–14. Yanıt yayınlarını da sayıyor ve
  ortam koşu arasında değişti. Not §6'daki "10 → 5" yanıtsız sayımdı; burada karşılaştırılamaz.
- **Rozet (R1, 4/4):** `yayin_ad` satırında `isBadgeLoading` **×0**, `isBadgeSlotsLoading` ×2 · ×2 · ×2 ·
  ×4. Bütün R1 koşuları Redis kapalıyken alındı.
  - Bu ortamda rozet yükleme bayrağı 6 sn'lik pencerede hiç yayınlanmadı.
  - Sağlıklı API ile yeniden ölçülecek (`HANG.md` › `h-r1rozet-1`).
- **Hang/ms:** R koşularının izleri okundu, ama tetikte 1 dk load 11–209 aralığındaydı ve ortam bozuktu.
  20 ms kapısı (R1 ↔ R4) sağlıklı API ve düşük yükle ayrı koşulur (`HANG.md`).

## Araç kusuru (iş olarak; bu blokta düzeltilmedi)

`scripts/kaydirma-olc.sh` › `k4_al`:
- Xcode 27.1'de `test-without-building` bitince sim kapanabiliyor. O zaman
  `simctl get_app_container` 405 veriyor ("Unable to lookup in current state: Shutdown").
- Betik bu durumda "K4 sayaç dosyası yok — ÖLÇÜLEMEDİ" yazıyor (R1 koşu 1 ve R3 koşu 1'de 2'şer kez).
  Oysa satırlar diskte duruyor.
- Uygulamanın veri kapsayıcı UUID'si de koşular arasında değişti.

Bu koşuda satırlar sürücüyle toplandı: cihazın `data/Containers/Data/Application/*/tmp/sk-k4-sayac.txt`
dosyalarında koşu öncesi/sonrası fark alındı.

Düzeltme önerisi: `k4_dosyasi`, `get_app_container` yerine bu `find` + fark yöntemini kullansın.

## Dosyalar

- `sayim/<koşu>-sk-k4.txt`: ham K4 satırları.
- `sayim/<koşu>.log`: betik günlüğü. Tetik anındaki load satırını ve iz okumalarını içerir.
