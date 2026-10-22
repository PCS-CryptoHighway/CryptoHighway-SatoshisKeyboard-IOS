# Blok 371 · Ö7-e ölçüm anahtarları — nasıl okunur (2026-10-16)

Konu: Pro › ACTIVITY ilk dokunuşta `ActivityView` iki kez kuruluyor
(`fetchEquippedItems` 4, beklenti 2; Blok 365 ölçtü). Teşhis tarifi mimari not
`IOS-O7E-TASK-CIFT-MIMARI-NOTU.md` §8. Bu blok yalnız **ölçüm anahtarlarını**
kurdu; **ölçüm koşusu yok** (simülatör kapalı: Xcode 27.1 bileşen kurulumu
bekliyor). Ürün davranışı değişmedi: her şey `DEBUG || SK_K4_ABLATION` ya da
`SK_K4_USTCAM_DUZ` altında, çalışma zamanı anahtarları varsayılan kapalı,
bayraksız Release ikilisinde iz 0 (DURUM › Blok 371 dize taraması).

## Anahtarlar

| Anahtar | Tür | Ne yazar |
|---|---|---|
| `kimlik` | `-sk_k4` | `K4 kimlik` satırı: `activity` · `lfabutton` · `lfaequip` · `cryptoview` için doğum/ölüm ms (`@StateObject SKK4Ornek`: kapanış kimlik başına bir kez) · `gorev [ad:bas ms · ad:iptal ms · ad:uyan/c|- ms]` · `ustcam pro[ms:t|f xN …]` (`SKUstCamYuvasi` her değerlendirmede) · `icerik pro[ms:cip|kok xN …]` (`SKRayKoku.icerik` dalı) · `kok onAppear n` |
| `yayin_ad` | `-sk_k4` | `K4 yayin_ad` satırı: LFAViewModel'in 16 `@Published`ı için `ad xN [ms…]` (Blok 365 RAPOR'undaki çıkarımı ölçüme çevirir) |
| `SK_K4_USTCAM_DUZ` | derleme | `SKUstCamYuvasi`in dalsız ikizi: `content` tek kez, dal yalnız bindirme/inset kapanışında (O1 biçimi) |
| `SK_K4_SENARYO=train-truemind` | UITest ortamı | Train › LESSONS › TRUE MIND kontrol yolu (`cubukIcerikte` hep false) |

ms, Activity'nin ilk gövdesine (t0) göredir; t0'dan önceki olay eksi ms ile
yazılır. Pencere 6 s (+0,5 s döküm). Satırlar `<app data>/tmp/sk-k4-sayac.txt`
dosyasına eklenir; `scripts/kaydirma-olc.sh` bu koşuya düşenleri
`<çıkış>/<etiket>-<DİL>-sk-k4.txt` olarak alır.

## Okuma tablosu (R1–R4; 2 koşu × EN/TR)

| Koşu | Build | Anahtar | Baş aday (`SKUstCamYuvasi`) doğruysa | Aksi hâlde |
|---|---|---|---|---|
| **R1** Pro › ACTIVITY | `SK_K4_ABLATION` | `kimlik,sayac,yayin_ad` | `activity dogum` **2** ms, `olum` 1 · `ustcam pro[…:t … :f]` tek geçiş · `kok onAppear 0` · `yayin_ad`'da `isBadgeLoading` yok | `dogum` 1 + `activity:bas` 2 → aynı kimlik yeniden başlıyor (not §2.2 çıkarımı yanlış) · `kok onAppear` ≥ 1 → kök VC değişimi |
| **R2** Pro › ACTIVITY | `SK_K4_ABLATION` | `kimlik,sayac,task_gecik` | `activity:iptal` ≤ 340 ms · ilk görev `uyan/c` · ikinci `activity:bas` ≈ 212 ms | `iptal` yok → çift, iptal değil iki canlı örnek |
| **R3** Train › TRUE MIND | `SK_K4_ABLATION` | `kimlik,sayac` + `TEST_RUNNER_SK_K4_SENARYO=train-truemind` | `fetchEquippedItems cagri` **2** · `activity dogum` 1 | **4** → sebep ortak yolda (NavigationStack / TabView / `AnyView`); sıradaki ablation `AnyView`siz `icerik` |
| **R4** Pro › ACTIVITY | `SK_K4_ABLATION SK_K4_USTCAM_DUZ` | `kimlik,sayac` (+ sistem kipi hang) | `cagri` **2** · `LFA yayin` **5** · `activity dogum` 1; Activity hang farkı (R1 ↔ R4) = ikinci ağacın payı | `cagri` 4 kalırsa O1 elenir |

**Kural:** kayıt yoksa (`activity dogum []`, satır hiç yok) → **ölçülemedi**,
"0" değil. Tek koşu yön gösterir, karar vermez. R3 = 2 ve R4 = 2 ise mimari not
§7 önerisi O1'dir (karar orkestranın, ders yoluyla).

## Komut (sim açılınca; her `xcodebuild`/`xcrun` `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`)

- Build (imzalı Release build-for-testing):
  `SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) SK_K4_ABLATION'` (R4: `… SK_K4_ABLATION SK_K4_USTCAM_DUZ`)
- Koşu: `TEST_RUNNER_SK_K4=kimlik,sayac[,yayin_ad|,task_gecik] TEST_RUNNER_SK_K4_KISA=1 [TEST_RUNNER_SK_K4_SENARYO=train-truemind] SK_IZ_MODU=sistem SK_PAY_ESIK=100 CHW_SIM=<udid> bash scripts/kaydirma-olc.sh <xctestrun> <çıkış> <etiket>`
- R3'te iz penceresi kendiliğinden `train-lessons-dokun-son` → `train-truemind-dokun-son`.

## Ölçülemeyenler (bu blokta)

R1–R4'ün hiçbiri koşmadı (simülatör kapalı). `@StateObject` kapanışının bu
SDK'da gövde okunmadan da koştuğu çalışma anında doğrulanmadı (R1'de
`activity dogum []` çıkarsa kayıt çalışmamıştır → ölçülemedi). `deinit` anı
SwiftUI'nin depoyu bırakma anıdır, sökülme anından biraz sonra olabilir.
`Self._logChanges()` eklenmedi (bu SDK'da derlendiği doğrulanmadı; not §8'de
"istenirse").
