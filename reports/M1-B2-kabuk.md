# M1-B2 · SK kabuğu — ne yapıldı, kanıt, ölçülemeyen

> Dal `sk-b2` · `sk`ye birleştirme YOK. Tasarım notu: `reports/M1-B2-tasarim-notu.md`.
> Kareler: `karne/kabuk/` (uygulama) · `karne/kabuk/taslak/` (M0) ·
> `karne/kabuk/karsilastirma.png` (yan yana) · `karne/kabuk/perf/` (HUD).

## 1 · Kabul ölçütleri — satır satır

| ölçüt | durum | kanıt |
|---|---|---|
| BUILD SUCCEEDED | ✅ | Xcode 27, `DEVELOPER_DIR` ile, Debug, simülatör |
| Nöbetler yeşil | ✅ | `337 NÖBET, KIRMIZI YOK` (keşfedilen 337 = koşan 337) |
| Beş dünya × pil tarafı kareleri | ✅ | 9 kare + Classic karesi, `karne/kabuk/` |
| Her karenin yanında M0 taslağının aynı ekranı | ✅ | `karne/kabuk/karsilastirma.png` (9 çift) |
| Pro temasında Classic kabuk değişmemiş | ✅ | `MainTabView.swift` + `SideMenuView.swift` **diff 0 satır**; ayrıca `karne/kabuk/classic.png` |
| perf_sample önce/sonra | ⚠ **yarım** | simülatör farkı ölçüldü (aşağıda); **cihaz yarısı Reader'da** |

## 2 · Yapılan

**Dosyalar (hepsi yeni, `CryptoHighway/SK/Kabuk/`, 1.956 satır):** `SKDunya`
(beş dünya · dokuz ray · 61 çip · beş pil) · `SKYol` (59 CH varış noktası) ·
`SKKabukDurumu` + `KabukModu` · `SKUstBar` (+ dar yayıncı + köprü) ·
`SKRaySatiri` · `SKKabuk` (modifier) · `SKDunyaKoku` + `SKBekleyenDunya` ·
`SKCekmece` + `SKCekmeceIcerigi` · `SKKokKabuk` · `SKKabukKapisi`.

**Dokunulan üç eski dosya ve sebepleri:**
- `AppCoordinator.swift` — `MainTabView()` → `SKKabukKapisi()` (tek satır) +
  DEBUG `-kabukProbe` dalı.
- `MainFlowRouter.swift` — iki **ek** metot: `activePathFor(_:)` (salt okur) ve
  `skPushActivity()`. Classic ikisini de çağırmıyor.
- `Color.swift` — bir rol: `rdlBilgi` (ⓘ'nin α'sı §0.3'ten, ADLANDIRILMIŞ).
- `HesapKapsami.swift` — altı yeni `UserDefaults` anahtarı CİHAZ kapsamına.

**Sayılar:** 61 çipin **31'i bugün gerçek bir CH ekranına gidiyor**, 9'u
dünyanın kökü, **21'i henüz yazılmadı** ve sönük + kapalı çiziliyor.
Çekmece: dokuz rayın tamamı + **41 satır** (6 bölüm + MORE·SK) — rayda
olmayan her CH yüzeyi adıyla.

## 3 · Tasarım notunun iki riski — ölçüldü

**Tip denetleyicisi.** `-warn-long-expression-type-checking=300` ile **önce ve
sonra**: 2 ifade sınırın üstünde (362 ms · 377 ms → 330 ms · 345 ms), **ikisi
de `Utils/AppleSignInDelegate.swift`**, `SK/Kabuk` altında **sıfır**.
1000 ms üstü gövde yok. Her dünyayı ayrı `struct`a almak (notun §4 kuralı)
tuttu; kök gövdesinde `ForEach` tek satır.

**120 Hz.** Simülatörde, aynı sahnede, 45 sn açık HUD ile:

| | min fps | hitch | not |
|---|---|---|---|
| önce · Classic (`-sk_kabuk classic`) | 60 | 0,0 ms | `karne/kabuk/perf/once-classic.png` |
| sonra · SK kabuğu (`-sk_kabuk sk`) | 60 | 0,0 ms | `karne/kabuk/perf/sonra-sk.png` |

🔴 **BU SAYI KAPIYI AÇMAZ VE KAPAMAZ.** KAPI-1 (min fps ≥ 110 · hitch ≤ 5 ms/s)
bir **cihaz** kapısıdır; `karne/perf-taban-2026-08-22/OLCUM.md`nin kendi hükmü
*"Debug/simülatör örnekleri hükümden DÜŞÜLDÜ"* diyor. Simülatör **60 Hz'e
kilitli** (HUD'un kendi okuması: `min 60`), yani 120 Hz bütçesi burada
ÖLÇÜLEMEZ. Elde edilen tek şey **fark**: kabuk simülatörde ölçülebilir bir
gerileme üretmedi. Cihaz yarısı Reader'ın telefonunda alınır; reçete
`OLCUM.md`de, değişmedi. Betik: `scripts/kabuk-perf.sh`.

**Önlemler, uygulanmış hâlde:** üst çubuk üç ViewModel'i **beş kez**
gözlemiyor — `SKUstBarKoprusu` tek yerde okuyor, `SKUstBarDeposu` yalnız
`Equatable` özet DEĞİŞİNCE yayıyor (yayın sayacı kodda, ölçülebilir); streak
alevi kendi `frame`i ve fontu olmayan, metinle birlikte ölçeklenen bir glif;
çekmece sürüklemesi `SideMenuView`in kanıtlanmış `.animation(nil, value:)`
korkuluğunu kullanıyor.

## 4 · Ölçülemeyen ve bilerek yapılmayan (yeşil yazılmadı)

1. **Gövdeler verisiz.** `-kabukProbe` oturum kurmuyor (sahte oturum, sahte
   veri, ağa yazma YOK). Bakiyeler `-`, seri `DAY ONE`, Pro "SİNYAL KOPTU"
   diyor. Ölçülen şey **kabuk**; gövdelerin karnesi M1-B5'te.
2. **Beş pil tarafının kökü henüz yok** (Fun/Ranked terminal · Train/Lessons ·
   Keyboard/Workshop · Keyboard/Legend · Signal/SK·AI). Yerlerine yakın bir CH
   ekranı KONMADI — kareyi doldururdu ve karneyi yalanlardı. Hangi kilometre
   taşında doğacaklarını yazıyorlar.
3. **Ray derinlik ekranında görünmüyor.** Kabuk dünyanın KÖKÜNE takılı
   (`safeAreaInset`); bir çip bir CH ekranını ittiğinde o ekran kendi başlığıyla
   geliyor. Taslakta ray her zaman duruyor. Fark tasarım notunda yazılıydı,
   karede görünüyor, M1-E'de (ekranlar SK gramerine göçünce) yeniden bakılacak.
4. **Çift chrome.** Aynı sebeple Train/Dōjō ve Pro karelerinde SK üst çubuğunun
   ALTINDA CH'nin kendi satırı duruyor (`GOLD · P1X · …`). M1-E'nin işi.
5. **Sekme çubuğu açık gri.** Üç ayrı reçete denendi (çağrı `onAppear`'da,
   `init`te, ve Classic'in birebir aynısı) — üçü de AYNI kareyi verdi. iOS 26+
   yüzen cam çubuğu `UITabBarAppearance.backgroundColor`u **yok sayıyor**;
   Classic'in karesinde koyu görünmesi arkasındaki İÇERİKTEN geliyor. SK
   kareleri boş gövdelerle alındığı için camın kıracağı bir şey yok.
   Taban iOS 17.6'daki (yüzen olmayan) çubuk için ayar doğru şeydir ama
   **17.x runtime elimizde olmadığı için doğrulanmadı**.
6. **`SIMULATED` çipi Pro karesinde duruyor.** §0.3 canlı dil kararı
   (`VIRTUAL $`) 1.3 ekranlarına M1-E'de uygulanacak; B2 kabuk adımıdır.
7. **Törenler/overlay host'ları SK kökünde yok** — M1-E'nin ayrı kararı.
8. **Pro'nun pili döngüyü GÖSTERİR ve bir adım ilerletir**, doğrudan seçmez:
   `CryptoView` dışarıdan coin OKUMUYOR (yalnız yazıyor) ve ona girdi eklemek
   Classic ekranını değiştirmek olurdu. h.43 kararıyla M1-E'de.

## 5 · Nöbetlerin söyledikleri (dokuz kırmızı, dokuzu da düzeltildi)

`yazi_rolu_guard` R2 eklediğim yeni yazı rolünü reddetti ve **haklıydı**: §0.3
tablosunda zaten bir rol vardı, rol geri alındı. `dinamik_tip_guard` sabit
puntolu ikonları yakaladı → açık `frame`. `hedef_alani_guard` 16pt ikonları
yakaladı → glif 16 kaldı, **hedef 44** oldu. `kap_dili_guard` alfabeye iki yeni
harf (3 ve 10) soktuğumu gösterdi → alfabeden değerler. `kap_zemini_guard` rol
adıyla yazılmış bir dolgunun **sinonim** ürettiğini gösterdi → dolgular kanon
adıyla. `tus_grameri_guard` üslupsuz metin butonlarını yakaladı →
`.buttonStyle(.plain)`. `hesap_kapsam_guard` enterpolasyonla üretildiği için
**göremediği** pil anahtarlarını yakaladı → altısı da düz yazıldı ve
sınıflandırıldı. `strings_doctor` C14 üç çevrilmemiş model metni gösterdi →
biçimlenmiş sayılar `Text(verbatim:)`, `ZeroLaw` mührü `i18n:[K]`.

**İki mandal gerekçeyle hareket etti:** `tap_jesti` 85 → 86 ve `muafiyet`
66 → 67, ikisi de çekmecenin arka planı için — nöbetin kendi sınıflaması
*"tam-ekran zemin bir `Button` OLAMAZ"* diyor ve `SideMenuView` aynı yüzeyi
aynı biçimde kapatıyor. Gerekçeler taban dosyalarında yazılı.

## 6 · Reader'a açık hükümler

- **h.43** (açık): Train · Keyboard · Signal · Pro pilleri — taslaktaki
  öneriyle inşa edildi, karar gelince `SKDunya.pil` + nöbet tablosu BİRLİKTE
  değişir.
- **h.44** (açık): ⓘ görünür (bugünkü hâl) mü, uzun basış mı.
- **h.49 · h.50 · h.51** (2026-09-21): KARAR geldi, uygulandı.
- **YENİ:** rayın derinlik ekranlarında da durması isteniyor mu (madde 3)?
  Bugünkü cevap "hayır"; M1-E'de ekranlar göçünce ucuzlar.
