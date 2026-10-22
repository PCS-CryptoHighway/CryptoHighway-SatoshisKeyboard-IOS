# Blok 371 · Ö7-e / O1 — taban ↔ R4 hang ölçümü + Blok 365 kalanları (2026-10-22)

Sayımlar `SAYIM.md`'de. Bu dosya **süreleri** (hang/ms) yazar.

**Ortam:**
- Sağlıklı API: 15:5x'ten sonra; `/health` 0,25–0,48 sn · db ok · redis true. Durum "degraded"
  (iki worker eksik).
- Klon sim **SK-ilk-365**.
- Build'ler: b0 = `SK_K4_ABLATION` · R4 = `+ SK_K4_USTCAM_DUZ`. Çalışma anı anahtarı yalnız `sayac`.
- Koşu: `kaydirma-olc.sh` `SK_IZ_MODU=sistem SK_PAY_ESIK=100 TEST_RUNNER_SK_K4_KISA=1`.

**Kapı (her koşudan önce):**
- 5 dk load < 40 · xcodebuild < 3.
- `/health` < 0,5 sn + db ok + redis true.
- Her dilin tetiğindeki load satırı aşağıda.

## Sonuç (ms; "Activity" = Pro › ACTIVITY ilk dokunuş penceresi)

| Koşu | Dil | Tetik 5 dk load | Pro hang | Activity hang (en büyük, koşan %) | Activity en uzun blok | Activity ms/s | çağrı / yayın |
|---|---|---|---|---|---|---|---|
| taban-1 (b0) | EN | 34,1 | 503 | **996** (%95) | 1048 | 490 | 4 / 28 |
| taban-1 | TR | 31,4 | ölçülemedi¹ | ölçülemedi¹ | — | — | 4 / 28 |
| taban-2 (b0) | EN | 30,2 | 558 | 134² (%87) | 1167 | 459 | 4 / 28 |
| taban-2 | TR | 38,9 | 389 | **732** (%97) | 1185 | 346 | 4 / 28 |
| R4-1 (`USTCAM_DUZ`) | EN | 13,9 | ölçülemedi³ | ölçülemedi³ | — | — | 2 / 14 |
| R4-1 | TR | 24,2 | ölçülemedi³ | ölçülemedi³ | — | — | 2 / 14 |
| R4-2 (`USTCAM_DUZ`) | EN | 28,3 | 529 | **762** (%97) | 804 | 363 | 2 / 14 |
| R4-2 | TR | — | ölçülemedi⁴ | ölçülemedi⁴ | — | — | — |

Dipnotlar:
1. TR'de xctrace SIGINT'e 900 sn'de yanıt vermedi. Betik kendi PID'ini KILL etti; iz bozuk (40 KB).
2. Hangs aracı pencerenin büyük bloğunu (en uzun blok 1167 ms) hang olarak yazmadı. Aynı durum
   365 RAPOR dipnot ¹'de de vardı. Hang değeri sayılmaz.
3. xctrace çıkış kodu 2, iz 15 MB: kayıt alınmadı. Okuyucunun "0" yazması **ölçülemedi** demektir,
   sıfır değil.
4. TR testi düştü: `dunya-fun-dokun-son` tetiği 675 sn'de gelmedi.

## Taban ↔ R4 (O1'in ms kazancı, KARAR 119)

Geçerli değerler:
- Activity hang: taban **996** (EN) · **732** (TR). R4 **762** (EN). R4'te tek geçerli değer var.
- Activity en uzun blok: taban 1048 · 1167 · 1185. R4 804.

Çıkarım:
- Hang ile fark: EN–EN 996 → 762 = **−234 ms**. Ama taban'ın kendi iki geçerli değeri arasında 264 ms
  oynama var. TR karşılığı ölçülemedi.
- En uzun blok ile: taban ortalaması 1133 → R4 804 = **−329 ms**. Bu da tek R4 değerine dayanıyor.

**Hüküm: 20 ms kapısı için karar verilemez — ölçülemedi.**
- R4'te 2 koşu × EN/TR'den yalnız 1 geçerli değer çıktı.
- Taban'ın kendi oynaması (264 ms) beklenen farktan büyük.
- Yön (tek R4 değeri, yön gösterir): O1 Activity ilk dokunuşta yüzlerce ms kısaltıyor. 20 ms kapısının
  çok üstünde görünüyor, ama bu sayı karar girdisi değil.
- Kesin ms için O1 uygulandıktan sonra (iOS Blok 381) önce/sonra ölçümü gerekir: aynı test, düşük yük,
  ≥ 2 koşu × EN/TR.

## Blok 365 kalanları

fc · dunya · sekme · o7 · esya · gecik · kartlar · kart kart 7 · bütün 2. koşular · R1 rozet tekrarı:
**ÖLÇÜLEMEDİ (yük)**.
- Kuyruk 21:5x'te durduruldu. O anda 1 dk load 148, 5 dk 65, gece yarısına 2 saat vardı.
- Her koşu ~35–50 dk sürüyor (xctrace kaydı yazarken uzuyor) ve kayıt sık bozuluyor (yukarıda ³ ve ⁴).
- Bu yüzden sınırdan önce geçerli bir çift alınamazdı.
- Build'ler hazırdı: fc · dunya · sekme · o7 **TEST BUILD SUCCEEDED**, `-D` satırları görüldü.
- Rozet bulgusu sağlıklı API ile yeniden ölçülemedi. `SAYIM.md`'deki ×0 sonucu "ortam: Redis 6380
  kapalı" işaretiyle duruyor.

## Ölçüm aracı notları (iş olarak)

- Bu Mac'te `xctrace` sistem kipinde 3 dilin 1'inde bozuldu: exit 2 / 15 MB, ya da SIGINT'e 900 sn'de
  yanıt yok.
- Tek koşu 35–170 dk sürdü: h-r4-2 18:59–21:50.
- Hang ölçümü için daha hafif bir kip (yalnız Hangs + Time Profiler) ya da kısa pencere öneriliyor.
- `k4_al` kusuru `SAYIM.md`'de; iş kuyrukta.

## Dosyalar

- `hang/<koşu>.log`: betik günlüğü, tetik load satırı, iz okumaları.
- `hang/<koşu>-sk-k4.txt`: K4 satırları.
- `hang/kuyruk.log`: kapı satırları.
