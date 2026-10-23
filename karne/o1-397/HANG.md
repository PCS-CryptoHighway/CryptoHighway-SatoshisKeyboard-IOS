# Blok 397 · O1'in ms kazancı (KARAR 119) — Pro › ACTIVITY ilk dokunuş, önce ↔ sonra (2026-10-22/23 gece)

**Hüküm: 20 ms kapısı ÖLÇÜLEMEDİ.** O1 bu ölçümde Activity ilk dokunuş hang'ini tutarlı bir yönde
değiştirmedi. Kapılı koşularda EN −131 ms, TR +127 ms; iki dilde işaret ters. Aynı build ve aynı dil
içindeki oynama (24–217 ms) aranan 20 ms'lik farktan çok büyük. Sayım farkı ise kesin ve tekrarlı:
önce `fetchEquippedItems` 4, sonra 2 (8/8).

**Orkestra KARARI (10-23):** 20 ms ayrımı için ek koşu yapılmayacak. O1 doğruluk gerekçesiyle (KARAR 119) yerinde kalır; hüküm **"ölçülemedi"**.

## Ortam

- **Önce:** iOS `e3e80acc` (381 öncesi `sk`; `SKUstCamYuvasi` if/else). **Sonra:** `origin/sk` 5272bb72 +
  bu dalın ölçüm betiği (O1 içinde). İkisi de imzalı Release + `SK_K4_ABLATION`,
  `SK_API_BASE=http://127.0.0.1:3000`. UITest (`CryptoHighwayUITests`) ve iz okuyucusu iki uçta birebir aynı.
- Kendi klon sim: **SK-ustcam-381** `8F838122…`.
- Koşu: `scripts/kaydirma-olc.sh` **`SK_IZ_MODU=hafif`** (yalnız Time Profiler + Hangs; tetik
  `dunya-fun-dokun-son` → dur `pro-activity-dokun-son`). İz dil başına 24–27 MB (sistem kipinde 1,3 GB'tı);
  8 izin 8'i okundu, xctrace çıkış 0.
- `TEST_RUNNER_SK_K4=kimlik,sayac` · `TEST_RUNNER_SK_K4_KISA=1` · `SK_PAY_ESIK=100`.
- **Kapı, her dilden önce:** `SK_YUK_ESIK=30 SK_YUK_PENCERE=5` (5 dk load < 30) · xcodebuild < 3 ·
  `SK_SAGLIK_URL` (`/health` < 0,5 sn + db ok + redis true). Sürücü her koşu başında 5433 · 6380 `nc`
  ölçtü; dördünde de açıktı.
- Sıra dönüşümlü: önce-1 → sonra-1 → önce-2 → sonra-2. 23:52–01:59.
- **Tetik yükü:** kapı dilin başında açıktı, ama test tetiğe varana dek (~3 dk) yük sıçrayabildi. önce-1 EN
  60,6 · önce-1 TR 30,4: bu iki satır "kapı dışı" sayıldı. Öteki 6 satır 11,6–25,4.

## Sonuç (ms)

"Activity hang" = `pro-activity-dokun` penceresindeki **ilk kurulum** hang'i (koşan ≥ %95, metadata +
conformance payı). Aynı pencerede küçük "uygulama" hang'leri ve CPU'suz "YÜK" bloğu ayrı yazıldı.

| Koşu | Dil | Tetik 5 dk load | Pro hang | **Activity hang** | Activity'de öteki hang | Activity en uzun blok | Activity ms/s | `fetchEquippedItems` |
|---|---|---|---|---|---|---|---|---|
| önce-1 | EN | 60,6 ✗ | 433 | 775 | 136 (uygulama) | 1419 | 387,7 | 4 |
| önce-1 | TR | 30,4 ✗ | 300 | 477 | — | 1724 | 263,5 | 4 |
| sonra-1 | EN | 11,6 | 313 | **439** | — | 925 | 290,0 | 2 |
| sonra-1 | TR | 25,4 | 439 | **656** | 117 (uygulama) · 158 (YÜK, %47 koşan) | 1077 | 381,7 | 2 |
| önce-2 | EN | 20,6 | 320 | **558** | — | 927 | 297,2 | 4 |
| önce-2 | TR | 21,2 | 319 | **492** | — | 1684 | 266,7 | 4 |
| sonra-2 | EN | 14,4 | 298 | **415** | 101 (uygulama) | 852 | 248,7 | 2 |
| sonra-2 | TR | 22,7 | 320 | **582** | — | 1709 | 314,3 | 2 |

**Kapılı karşılaştırma** (tetik 5 dk load < 30):

| | Önce | Sonra | Fark |
|---|---|---|---|
| EN Activity hang | 558 (n = 1) | 427 (439 · 415) | −131 |
| TR Activity hang | 492 (n = 1) | 619 (656 · 582) | +127 |
| 8 satırın hepsi | 575,5 | 523,0 | −52,5 |
| Activity en uzun blok (8 satır) | 1438,5 | 1140,8 | −297,8 |
| Activity ms/s (8 satır) | 303,8 | 308,7 | +4,9 |

## Okuma

- **Sayım kesin:** önce 4, sonra 2, 8/8 (`kosu/*-sk-k4.txt`). O1 build'leri doğru: 381'deki R1 sonucu
  aynen tekrarlandı.
- **Hang belirsiz:** EN'de sonra düşük (439 · 415 ↔ 558 · 775), TR'de sonra yüksek (656 · 582 ↔
  492 · 477). İki dil aynı build'de birlikte koşuyor; dile bağlı bir O1 etkisi beklenmez. Bu ters yön
  gürültüdür. "En uzun blok" ortalaması −298 ms gösteriyor, ama önce-1'in iki değeri kapı dışı ve
  sonra-2 TR (1709) öncenin değerleri kadar büyük.
- **Neden küçük olabilir (gözlem, ölçülmedi):** Activity dokunuşundaki baskın hang her iki build'de de
  "ilk kurulum" türü (metadata / conformance, ~400–650 ms). ActivityView'in ikinci örneği aynı tipleri
  ikinci kez kurar; tip metadata'sı ilkinde ısınmış olur. Bu yüzden ikinci kuruluşun ms payı, ilk
  kuruluşun hang'ine göre küçük kalabilir. 100–136 ms'lik ikinci "uygulama" hang'i iki build'de de
  görüldü (önce-1 EN · sonra-1 TR · sonra-2 EN); O1'e özgü değil.
- **KARAR 119 değişmez:** O1 doğruluk gerekçesiyle (çift ağ çağrısı, iptal edilen görevin de çağrı
  yapması) kazançtan bağımsız uygulandı. Bu karne bunu doğruluyor: çağrı 4 → 2.

## Ölçülemeyenler

- 20 ms çözünürlükte O1 farkı: gürültü (aynı build/dil içi 24–217 ms) farktan büyük. Ayırmak için ≥ 5
  koşu × dil ve tetik anında da kapı gerekir (bu gece ~2 saat sürdü).
- `pro-activity-dokun` dokunuş → Selected: "çip izi yok" (okuyucu).
- Cihaz (Ö0, Reader).

## Dosyalar

- `kosu/<koşu>.log`: betik günlüğü (kapı satırları, tetik yükü, iz okuması, hang sınıfı).
- `kosu/<koşu>-<DİL>-sk-k4.txt`: K4 sayım satırları (yeni `scripts/k4-sayac.sh` farkıyla alındı).
- `kosu/surucu.log`: koşu başı/sonu satırları (5433 · 6380 · `/health`).
- İzler (`.trace`) okunduktan sonra silindi; diske yazılmadı.
