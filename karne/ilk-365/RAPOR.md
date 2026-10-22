# Blok 365 · K4 Ö3 + Ö7-K8 — ablation ölçümü (2026-10-16) · YARIM: ölçüm 3/8 anahtar, 1/2 koşu

İş (orkestra; mimari notlar `IOS-O3-TIP-AZALTMA-MIMARI-NOTU.md` §6 K4 ve
`IOS-O7-LFA-GOZLEM-MIMARI-NOTU.md` §7 K8): Pro ve Pro › ACTIVITY ilk dokunuş
takılmasını alt ağaç alt ağaç ayırmak. Ürün davranışı değişmedi: bütün
anahtarlar `DEBUG || SK_K4_ABLATION` ya da K4 derleme bayrağı altında, Release'te
yok (bayraksız ikilide `K4 anahtarlar` dizesi 0; nöbet `k4_ablation_guard` 11 yasa).

Ortam: dal `sk-ios-ilk-365` (← 356 de0682fa), klon sim **SK-ilk-365**
`B534FE1F…`, yerel sunucu 127.0.0.1:3000, imzalı Release build-for-testing
(`SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) SK_K4_ABLATION'` + varyant
bayrağı, yalnız xcodebuild satırında), `SK_IZ_MODU=sistem scripts/kaydirma-olc.sh`
+ `kaydirma-trace-oku.py` (`SK_PAY_ESIK=100`) + `sistem-izi-oku.py`; her koşu
`-sk_k4 sayac` ile (LFA yayın sayacı). Cihaz: **ölçülemedi** (Reader, Ö0).

## 1. Ne ölçüldü (koşu 1, EN + TR) — ms

| Anahtar | Dil | Pro hang | Pro conformance | Activity hang | Activity conformance | Activity metadata | LFA yayını (6 s) | `fetchEquippedItems` |
|---|---|---|---|---|---|---|---|---|
| taban (yalnız sayaç) | EN | 283 | 54 | **507** | 155 | 40 | 10 (hepsi 411 ms'de) | 4 |
| taban | TR | 336 | 85 | — ¹ | — | — | 10 (hepsi 326 ms'de) | 4 |
| (v) `task_gecik` | EN | 322 | 83 | **473** | 125 | 34 | 5 + 5 (340 / 3212 ms) | 2 + 2 |
| (v) `task_gecik` | TR | — ¹ | — | **426** | 128 | 25 | 5 + 5 (343 / 3216 ms) | 2 + 2 |
| (iv) `kart_hepsi` | EN | 354 ² | — ² | **297** | — ² | — ² | 2 | 2 |
| (iv) `kart_hepsi` | TR | 284 | 74 | **296** | 111 | 18 | 2 | 2 |

Bütün hang'lerde koşan %82–95, Runnable ≤ 10 ms, Preempted 0–1 → Mac yükü değil.
¹ Hangs aracı o pencerede hang kaydetmedi (en uzun blok 357 ms; 356'daki ¹ ile
aynı) — sayılmaz. ² Time Profiler o hang'e örnek düşürmedi (pay "öteki 304",
metadata 0) — hang süresi Hangs aracından, pay ölçülemedi.

**Ölçülemedi (bu blokta):** (i) `SK_K4_FC_DUZ` · (ii) `SK_K4_DUNYA_STRUCT` ·
(iii) `SK_K4_SEKME_STRUCT` · Ö7-a `SK_K4_O7_YAYINSIZ` · Ö7-e `esya_tek` · kart
kart (iv) · bütün anahtarların 2. koşusu. Sebep §3.

## 2. Okuma (tek koşu — kazanç sayılmaz, yön gösterir)

- **(iv) Activity kartları birlikte ≈ 210 ms:** Activity 507 → 297/296. Kapı
  ≥ 20 ms'nin çok üstünde → **K7 adayı**; hangi kartın ne kadar taşıdığı kart
  kart ölçümle çıkar (7 anahtar hazır: `hero` · `truemind` · `equip` · `badge` ·
  `combo` · `quest` · `signal`). Kartlar kapalıyken Activity conformance 111,
  metadata 18 (taban 155/40) — kalan pay kök + şerit + kabuk.
- **(v) `.task` turunun payı ≈ 34 ms (EN):** 507 → 473; TR tabanı yok. Tip payı
  (conformance 125–128) yerinde kalıyor → Activity'nin ağırlığı **ilk kuruluş**
  (tip + gövde), `.task` turu değil.
- **Sunucu yanıtı ölçülemedi:** her koşuda 6 s penceresinde LFA yanıt yayını
  **0** — yerel API 3000 kimlikli isteklere bu saatlerde yanıt vermiyor
  (`/market/tickers` 10 s; IOS 363 de aynı şeyi ölçtü). 355/356'da yanıtlar
  hang penceresine düşüyordu; bu blokta düşmüyor → "yanıt yayını" payı
  (not Ö7 §1, ~100 ms) bu ortamda **ölçülemedi**, taban da 356'dan düşük
  (Activity 507 ↔ 552–566).
- **Ö7 yayın sayacı (ölçüldü):** ilk dokunuşta LFA eşzamanlı yayını **10**
  (statik beklenti 6). Fazlalığın kaynağı: `ActivityView.task` ve
  `LFAButton.task` **ikişer kez** başlıyor (`fetchEquippedItems` 4 çağrı,
  beklenti 2). `task_gecik` koşusu bunu ayırdı: çağrıların yarısı 340 ms'de
  (ilk `.task` iptal edildi → `Task.sleep` erken döndü), yarısı 3212 ms'de
  (yeniden başlayan `.task`). Yani bu iki görünümün `.task`ı ilk turda iptal
  edilip yeniden kuruluyor; rozet bölümleri bir kez. **Sebep ölçülemedi**
  (kimlik sıfırlanması mı, ikinci örnek mi — sim kapanmadan teşhis edilmedi).
  10 yayının **9'u okuyucusu 0 bayraklara** (`isEquipmentLoading` ×4 ·
  `getLfaIsLoading` ×2 · `getLfaItemsError` ×2 · `isBadgeSlotsLoading` ×1);
  okunan tek yayın `isBadgeLoading`. Ö7-a statik beklentisi buna göre
  **10 → 1** (not "17 → 7" yanıtlı sayımdı); ms karşılığı ölçülemedi.

## 3. Neden yarım kaldı

- **10:35–10:46 Xcode.app güncellendi** (App Store; `Contents/` damgası). Yeni
  Xcode CoreSimulator **1174.9.2** istiyor, Mac'te **1171.7**. 10:54'ten beri
  `xcrun simctl` her çağrıda `xcodebuild -runFirstLaunch` koşturuyor ve o
  kurulum **yönetici parolası** bekliyor (SecurityAgent penceresi açık; parola
  girilmedi — kural). 11:52'den beri `xcodebuild test` de reddediyor:
  "CoreSimulator is out of date … Simulator device support disabled". Bu Mac'te
  simülatör testi Reader bileşen kurulumunu bitirene kadar **imkânsız**.
- Ara olay: koşu 1'in `fc` turu `simctl terminate` 24 dk asılı kaldı; tur
  atıldı (ölçüm sayılmadı). Ölçüm aracına iki düzeltme (davranış aynen,
  ortamla seçilir): `SK_SIMCTL` (sarmalayıcıyı atlayan doğrudan ikili) ve yük
  kapısında asılı `-runFirstLaunch` süreçleri derleme sayılmaz (%0 CPU).

## 4. Kapı sonuçları

| Yol | Ölçüm | Kapı (≥ 20 ms → ürün dilimi adayı; toplam < 40 → yol kapanır) |
|---|---|---|
| (iv) Activity kartları (K7) | ≈ 210 ms (tek koşu) | **aday** — kart kart + 2. koşu şart |
| (v) `.task` turu | ≈ 34 ms (EN, tek koşu) | belirsiz (TR tabanı yok) |
| (i)+(ii) FocusChamber (K5) | ölçülemedi | karar yok |
| (iii) CryptoView sekme (K6) | ölçülemedi | karar yok |
| Ö7-a okunmayan bayraklar (K9) | yayın 10 → 1 beklenir (statik); ms ölçülemedi | karar yok |
| Ö7-e çift `fetchEquippedItems` | 4 çağrı ölçüldü (2 değil); ms ölçülemedi | karar yok |
| Ö3 toplam < 40 → kapanış | — | **karar verilemez** (Pro tarafı hiç ölçülemedi) |

## 5. Devam (sim düzelince, kod hazır, build'ler scratchpad'de silindi)

Reader: Xcode bileşen kurulumu (parola penceresinde onay ya da kendi
terminalinde `sudo xcodebuild -runFirstLaunch`). Sonra aynı araçla:
koşu 1'in kalanı (`fc` · `dunya` · `sekme` · `o7` · `esya`) + 8 anahtarın
koşu 2'si + kart kart 7 anahtar (önce tek koşu tarama, ≥ 20 ms çıkanlara 2.
koşu) + `.task` çift başlama teşhisi. Tarif DURUM › Blok 365.
