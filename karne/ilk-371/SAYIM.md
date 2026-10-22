# Blok 371 · Ö7-e — R1–R4 sayım koşusu (2026-10-22)

Okuma kuralı `OKUMA.md`. Bu dosya **sayımlardır** (kimlik doğum/ölüm, çağrı, yayın adı); sayım yükten
etkilenmez. Hang/ms bu dosyada **karar girdisi değildir** (tetikte 1 dk load 22–209; kapı 5 dk < 40 değil).

Ortam: klon sim **SK-ilk-365** `B534FE1F…`, imzalı (adhoc) Release build-for-testing,
`SK_API_BASE=http://127.0.0.1:3000`, b0 = `SK_K4_ABLATION`, R4 = `+ SK_K4_USTCAM_DUZ` (derleyici
satırında `-D` görüldü). Yerel API 3000 **açık** (12:45'ten beri; `/api/market/tickers` 401, 1,7 ms) →
yanıt yayınları pencereye düştü (`items`, `equippedItems`). Koşu: `scripts/kaydirma-olc.sh`
`SK_IZ_MODU=sistem SK_PAY_ESIK=100 TEST_RUNNER_SK_K4_KISA=1`. Bütün testler geçti.

**Sayacın çağrı anında arttığı:** `LFAViewModel.fetchEquippedItems` ilk satırı
`SKK4Ablation.esyaCagrisi()` (uid ve ağdan önce) · çalışma anında çağrı ms'leri yanıt yayınlarından önce
(R1 EN: çağrı 456–458, `equippedItems` 528–529).

## Sayımlar (koşu 1)

| Koşu | Dil | `activity` doğum / ölüm | `lfabutton` doğum | `lfaequip` doğum | `activity:bas` | ustcam pro | kök onAppear¹ | `fetchEquippedItems` | LFA yayın |
|---|---|---|---|---|---|---|---|---|---|
| R1 Pro › ACTIVITY (`kimlik,sayac,yayin_ad`) | EN | **[-1 216] / [467]** | 187 265 | 111 231 | 206 · 288 | `-18019:t 190:f` | 1 | **4** | 17 |
| R1 | TR | **[-2 292] / [662]** | 250 368 | 148 317 | 277 · 397 | `-21499:t 254:f` | 1 | **4** | 17 |
| R3 Train › TRUE MIND (`kimlik,sayac` + senaryo) | EN | **[0] / []** | 196 | 128 | 212 | — (Pro'ya gidilmez) | 1 | **2** | 14 |
| R3 | TR | **[0] / []** | 157 | 114 | 173 | — | 1 | **2** | 14 |
| R4 Pro › ACTIVITY, `USTCAM_DUZ` (`kimlik,sayac`) | EN | **[-2] / []** | 263 | 145 | 301 | `-20444:t -5:f` | 1 | **2** | 12 |
| R4 | TR | **[-1] / []** | 143 | 89 | 165 | (satır `r4-kosu1-sk-k4.txt`) | 1 | **2** | 14 |

¹ Sayaç süreç başından sayar (pencereye bakmaz); açılıştaki görünme kesin olduğundan pencere içi kök VC değişimi **0**.

## Okuma

- **R1 = baş adayın tablosu birebir:** activity doğum **2**, ölüm 1 · ustcam `t → f` tek geçiş · kök
  onAppear pencerede 0. İkinci Activity **yeni kimlik**; aynı kimliğin yeniden başlaması değil. İki örnek
  de görevini başlatıyor (`activity:bas` ×2, `lfabutton:bas` ×2) → 4 çağrı = 2 örnek × (Activity + LFAButton).
- **R3 = 2, doğum 1:** aynı `ActivityView` aynı TabView/NavigationStack/`AnyView` yolundan açılıyor ama
  `cubukIcerikte` hep false → çift yok. Sebep **ortak yolda değil**.
- **R4 = 2, doğum 1:** `SKUstCamYuvasi` dalsız ikizinde çift kalkıyor.
- **Hüküm (koşu 1, EN + TR aynı yönde):** kök sebep **`SKUstCamYuvasi`**'nin `if icerikte { … content … }
  else { … content … }` dalıdır: ustcam `t → f` geçişi `content`i öteki dala taşıyıp yeni kimlik doğuruyor.
  Mimari not §7'ye göre öneri **O1** (karar orkestranın, ders yoluyla). 2. koşular aşağıda.
- **Yayın:** R1 17 → R4 12–14. API açık olduğu için yanıt yayınları da sayılıyor; not §6'daki "10 → 5"
  yanıtsız sayımdı, bu ortamda karşılaştırılamaz.
- **Rozet (R1, EN + TR):** `yayin_ad`'da `isBadgeLoading` **×0**, `isBadgeSlotsLoading` ×2. API açıkken 6 s
  penceresinde rozet yükleme bayrağı hiç yayınlanmadı → rozet isteğinin bu pencerede atılmadığı şüphesi
  güçlendi; sebep ölçülmedi.

## Araç kusuru (iş olarak; bu blokta düzeltilmedi)

`scripts/kaydirma-olc.sh` › `k4_al`: Xcode 27.1'de `test-without-building` bitince sim kapanabiliyor →
`simctl get_app_container` 405 ("Unable to lookup in current state: Shutdown") → betik
"K4 sayaç dosyası yok — ÖLÇÜLEMEDİ" yazıyor (R1 ve R3'te 2'şer kez), satırlar ise diskte duruyor; veri
kapsayıcısının UUID'si de koşular arasında değişti. Bu koşuda satırlar sürücüyle toplandı: cihaz
`data/Containers/Data/Application/*/tmp/sk-k4-sayac.txt` koşu öncesi/sonrası farkı. Düzeltme önerisi:
`k4_dosyasi` `get_app_container` yerine bu `find` + fark yöntemini kullansın.

## Dosyalar

`sayim/<koşu>-sk-k4.txt` (ham K4 satırları) · `sayim/<koşu>.log` (betik günlüğü, iz okumaları dahil).
