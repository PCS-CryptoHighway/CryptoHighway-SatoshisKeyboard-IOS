# DURUM — IOS (2.0 hattı)

> İmleç. 1.3 tarihçesi `Arsiv/DURUM-1.3.md`de.

## DEVİR — 2026-09-27 · IAP oturumu (dal `sk-iap`, Fable 5.1 · High; bağlam %40, oturum KAPANIYOR)
**Bitti:** d1 (6 restore akıbeti) + (c) (öne geliş taraması, tost + defter + ölçü) — tek commit `c1024cdf`, `origin/sk-iap` itildi, ağaç temiz (0 dosya). **Kanıt:** Debug build SUCCEEDED · 349 nöbet kırmızı yok · yeni nöbet mutasyonda 4 kırmızı. **Yarım kalan: YOK.** **Ölçülemedi:** StoreKit akışı simülatörde koşulamadı; yeni cümleler karede görülmedi (TF sandbox). **Sıradaki oturumun ilk adımı:** orkestra `sk-iap → sk` (ff bekleniyor; taban `fc8c47ba`) → TF 2008 (Reader onayı) → Reader'ın iki senaryosu (aşağıda). Yeni alt adım YOK.

## 2026-09-27 · IAP d1 + (c) — restore dürüstlüğü, öne gelişte bitmemiş işlem (dal `sk-iap`, worktree `../IOS-iap`, taban `fc8c47ba` = sk; Fable 5.1 · High; DERSLER KARAR 19a+c; teşhis `wf_6217c4df-57c`)
**Kusur:** `restorePurchases()` `.failed` (sunucu teslimi onaylamadı) ve `.unverified` (Apple imzası geçmedi) akıbetlerini `break`le yutup oyuncuya "Bekleyen bir şey yoktu" diyordu — bozuk hâl başarı gibi. `processUnfinishedTransactions` yalnız init'te koşuyordu; teslim olsa da oyuncu görmüyordu.
**Yapılan (`CryptoHighway/Service/IAPManager.swift`):**
- **d1 (KARAR 19a):** `RestoreOutcome` 4 → **6 dal**: `deliveryFailed(delivered:failed:)` (retry VAR — geçici) ve `unverified(delivered:unverified:)` (retry YOK). Öncelik: sahiplik çakışması › doğrulanamayan › teslimi düşen › teslim › (sync'e göre) yok/tarama düşmüş. Gövde metinleri sayıları söyler (EN+TR 4 yeni anahtar). `.unverified` işlemi `gorulen` kümesiyle çift sayılmaz. **Özet `/logs/error`a:** `FunnelEvent.restoreOutcome` (`outcome · delivered · failed · unverified · owned_elsewhere · sync_ok`), misafirde de gider.
- **(c) (KARAR 19c):** `UIApplication.willEnterForegroundNotification` → `processUnfinishedTransactions(tetik: .oneGelis)` (init'te `.acilis`); eşzamanlı tarama kilidi. Tarama beş akıbeti sayar (`BitmemisOzet`); teslim > 0 ⇒ **tost** (`.showInAppToast`, iki kabukta da dinleniyor: `MainTabView.handleInAppToast` · `SKBildirimTostuHost.tostGeldi`) + **kalıcı yerel defter** `iap.teslimDefteri.v1` (son 30; plist sözlüğü, bilerek `Codable` değil — `ios_sozlesme_guard` tel tipi sayar; HESAP kapsamı, `HesapKapsami.hesapAnahtarlari`) + `FunnelEvent.unfinishedDelivered`; teslim edilemeyen > 0 ⇒ `FunnelEvent.unfinishedNotDelivered` (her seferinde) + süreç başına bir kez "Teslim hâlâ bekliyor" tostu. 
- Nöbet: `restore_dallari_guard` 6 dal · **yeni** `tools/numbers/iap_teslim_bildirimi_guard.py` (akıbet `break`e düşmez · `.restoreOutcome` emit · öne geliş kancası · tost+defter+ölçü · 8 anahtar EN+TR · 3 olay); mutasyon: `.failed/.unverified → break` ⇒ 4 kırmızı (ölçüldü). `NOBET_TABANI` 348 → 349.
**Kanıt:** Debug build (`generic/platform=iOS Simulator`, scratchpad dd) **BUILD SUCCEEDED** ×2 · `SK_SUNUCU_WORKTREE=Server-iap bash tools/nobetler.sh` → **349 nöbet, KIRMIZI YOK**. Ara kırmızılar ve düzeltmeleri: `yesil_kapsami_guard` Y1 (yeşil satır sayı basmıyordu → f-string) · `hesap_kapsam_guard` (yeni anahtar sınıfsızdı → HESAP) · `ios_sozlesme_guard` (`TeslimKaydi: Codable` tel tipi sayıldı → plist sözlüğü).
**ÖLÇÜLEMEDİ:** gerçek StoreKit akışı simülatörde koşulmadı (`.storekit` scheme'e bağlı değil; sandbox yalnız TF). Dört yeni akıbet cümlesi ve tost **karede görülmedi** — TF sandbox'ta Reader denemesi gerekir: (1) sunucu kapalıyken Restore → "Teslim tamamlanmadı" + Retry; (2) sunucu açıkken uygulamayı arka plana al/öne getir → "Satın alma teslim edildi" tostu. Sunucu tarafı (503 yolu) `../Server-iap` dalında.
**Sıradaki:** orkestra `sk`ye birleştirir; Reader TF sandbox denemesi (yukarıdaki iki senaryo).

## 2026-09-26 · TF 2007 YÜKLENDİ (sk @ `ed0b18d5` = sk-gezinme)
- Reader'ın TF 2006 gezinme bildirimi (sekme geçişinde tepe, tekrar basış geometrisi, fazla katman) düzeltildi: dünya başına üst kayma, Pro gerçek tepe işareti, dünya girişi tepeden, çift dokunuş penceresi, her kaydırılabilir dünyada iki aşama (kaydırılmışsa tepe, tepedeyse yenile/coin), SK'de tek başlık (HeaderView yok), tur tekrar düğmesi çekmecede, yatay yayın yutuluyor. Orkestra elle doğruladı (ORKESTRA 19:3x). Orkestra yükledi (izin kuralı): 348 nöbet · ARCHIVE/EXPORT SUCCEEDED · SKAPIBase=http://192.168.1.101:3000 · Upload succeeded. Açık: cihaz FPS/hitch (perf_sample), push/pop tek kapsül karesi, yapışkan şerit (M1-E).

## 2026-09-26 · SK GEZİNME/CHROME ONARIMI — Reader'ın TF 2006 üç şikâyeti (dal `sk-gezinme`, worktree `../IOS-gezinme`, taban `a43186e9`; Fable 5.1 · High; `sk`ye birleşme ve TF orkestrada)

> Kaynak: `DENETIM-GEZINME-2026-09-26.md` (A kusur tablosu · B fazlalık · C kabul). Reader (TF 2006): (1) Pro'da aşağı kaydırıp başka sekmeye geçince (çift dokununca da) sayfa en üstten başlamıyor · (2) aynı sekmeye tekrar basış yanlış içeriği tepeye alıyor · (3) fazladan katman/bileşen var. **Classic'e dokunan üç şey ayrı satırda** (aşağıda), `MainTabView.swift` diff'i **yalnız 7 yorum satırı**.

**Önce (taban `a43186e9`, aynı simülatör):** Pro derin kaydır → Signal'e ikinci geçiş: Signal tepede, **üst çubuk ve ray yok, 48 pt boş koyu bant** (`karne/gezinme/once-3-signal-ikinci-gecis.png`; ilk geçişte görünmüyordu — Signal'in ilk yerleşimi ofseti 0'a yazıyordu, ikinci geçişte Pro'nun ofseti kalıyordu). Classic Pro tekrar basışı `"top"` işaretine gidiyor: başlık ve coin kartı ekran dışı (`classic-once-3-pro-tekrar-basis.png`). SK Pro'da iki üst çubuk (SK barı + `HeaderView`: GOLD/DAY ONE iki kez), Dōjō'da üç (`once-0-pro-durgun.png`).

**Yapılan (A1–A8, A10, B2–B4, B6):**
| # | kusur | çözüm | kanıt |
|---|---|---|---|
| A1 | üst kayma tek ve ortak (`SKUstKayma.skKabuk`), dünya değişince sıfırlanmıyor | **dünya başına örnek** `SKUstKayma.icin(dunya)`; okuyucu ve efekt `dunya` taşır; görünmeyen dört çubuk ötekinin yayınını almaz | `sonra-2-signal-sonra-pro.png` · `sonra-10-fun…` · `sonra-11-train…` · `sonra-13-keyboard…`: Pro derin kaydırma sonrası dört dünya da tepede, çubuk + ray görünür, boş bant yok |
| A2 | Pro `"top"` işareti HeaderView + coin kartının ALTINDA | ScrollView'un ilk çocuğu `sayfaTepesi` (1 pt; **0 pt'lik işarete `scrollTo` oynamadı, ölçüldü**); `proScrollToTopCounter` oraya; `"top"` sekme şeridi için kalır. **Ortak dosya ⇒ Classic Pro da düzeldi** | SK: `sonra-4-pro-basis-1-tepeye.png` (başlık + coin kartı görünür) · Classic: `classic-sonra-3-pro-tekrar-basis.png` ↔ `classic-once-3…` |
| A3 | yanlış tepeden sonra chrome dönmüyor | A2 ile kapandı (gerçek tepe → ofset 0 → kapsül tam boy) | `sonra-4…` |
| A4 | dünya girişi tepeden başlamıyor | `secim` setter'ı yeni dünyaya **`tepeye` kanalı** (Environment `skTepeye`, `tekrarBasis`ten ayrı: yenilemesiz, animasyonsuz); `CryptoView` + `Signal` dinler | `sonra-3-pro-donus.png` (Signal'den Pro: tepeden, tek başlık) |
| A5 | başka sekmeye çift dokunuş "kendi tuşu" sayılıyor | dünya değişiminden **0,4 sn** içinde (Classic'in penceresi) aynı-dünya basışı = yalnız tepeye + kapsül; saf `ciftDokunus`. DEBUG `-sk_cift_probe <dunya>` (+2,0 geçiş · +3,5 dönüş · +5,0 geçiş · +5,2 basış · +7,0 basış) | `konsol-cift-pro.log`: `degisimdenBeri=0.170 sn → kademe=ciftDokunusTepeye`, +7,0 `coinDongusu`; `konsol-cift-signal.log`: `0.208 sn → ciftDokunusTepeye`, +7,0 `tepeYenile` + refresh. **Ölçüldü:** hedef dünyanın İLK kuruluşu ana iş parçacığını 0,49 sn tuttu (Debug sim) → o tek seferde pencere kaçar; kurulu dünyada 0,17–0,21 sn |
| A6 | `kendiTusu` chrome'u geri getirmiyor | her dalda `NavigatorKuculmesi.sifirla()`; üst çubuk dünya başına (A1) | `sonra-9-signal-basis-1.png` |
| A7 | Pro tek basışta tepe + coin birlikte | **iki aşama (yalnız SK):** tepede değilse (`ofset > 24`) yalnız tepeye; tepedeyse BTC→ETH→SOL; saf `proKademe`. Classic `MainTabView` davranışı aynen | konsol: `kademe=tepeye` → `coinDongusu` ×3; kareler `sonra-4…7` (BTC sabit → ETH → SOL → BTC) |
| A8 | SK Pro'da iki, Dōjō'da üç üst çubuk; ölü tam-genişlik düğme | Environment `skKabukIcinde` (yalnız `SKDunyaKoku` yazar, kökün gövdesinde ⇒ itilen ekranlara inmez; `MainTabView` 0); `CryptoView`/`LFAPlayView` kökte `HeaderView` çizmez; **eksiltme yok:** canlılık noktası (bağlı cyan / kopuk amber, sesi üç hâl) + tur tekrar ⓘ `SKUstBar`a taşındı | `sonra-0-pro-durgun.png` (tek çubuk, amber nokta, ⓘ) · `sonra-12-train-dojo.png` (tek çubuk) · `sonra-16-pro-activity-itildi.png` (itilen Activity kendi başlığıyla) |
| A10 | Signal/bekleyen dünyalarda gezinme çubuğu payı | `SKKabuk.body` `.toolbar(.hidden, for: .navigationBar)` | `sonra-10/13` |
| B2 | `UITabBar.appearance` SK'de | söküldü (`init` + `sekmeCubuguGorunumu`); iOS 17.6 dalında da çubuk gizli | nöbet N5 |
| B3 | gizli çubuğun `.tabItem` Label'ları | söküldü; `tag` kaldı. Kök `durum`u artık yalnız `altPil[.train]` için gözler (`kok_gozlem_guard` bunu istedi) | `kok_gozlem_guard` ✅ |
| B6 | `CryptoView` 44 pt `Color.clear` | karede doğrulandı (beyan sayfa sonunda; pay sahipsiz), kaldırıldı — **iki kabukta** | `once-1` ↔ `sonra-1-pro-kaydirilmis.png` |

**Classic'e dokunan (ayrı satır):** (i) A2 gerçek tepe — Classic Pro tekrar basışı artık başlığı da gösterir (`classic-once-3` ↔ `classic-sonra-3`; coin döngüsü Classic'te tek basışta, değişmedi). (ii) B6 44 pt boşluk Classic Pro'da da kalktı. (iii) **A11** Classic Activity kökünde tekrar basış hiçbir şey yapmıyordu (tek dinleyici itilen Terminal'di) → `ActivityView` `terminalToggleTradeModeCounter`ı dinler, gerçek tepeye kayar (`classic-sonra-4-activity-kaydirilmis.png` → `classic-sonra-5-activity-tekrar-basis.png`); `MainTabView.swift`teki yanlış yorum ("scroll to top + refresh") düzeltildi — **diff: 7 yorum satırı, kod 0**. Kusur 12 (küçülmüş Classic çubuğuna ilk dokunuş yalnız çubuğu açar) iOS davranışı, dokunulmadı (karede görüldü: `classic-sonra-2` → ilk dokunuş çubuğu açtı).

**Nöbetler:** `sk_chrome_guard` Y2 yeniden yazıldı + **N1** (dünya başına kayma, tek `skKabuk` örneği kırmızı) · **N5** (`UITabBar.appearance` 0) · **N7** (nav bar gizli); `sk_chrome_mutasyon` 22/22 (yeni 6: N1a–d · N5 · N7). `sk_kabuk_sozlesme_guard` Y4b kilitli gövde yeni, Y4d `sayfaTepesi`, **Y4g** (çift dokunuş 0,4 + `ciftDokunus` + `proKademe` + `tepePayi` 24 birebir), **N2** (`sayfaTepesi` ScrollView'un ilk çocuğu), **N3** (setter tepeye kanalı + zaman; yığına iniş; `CryptoView`/`Signal` animasyonsuz ve yenilemesiz dinler), **N4** (`SKDunyaKoku` bayrağı yazar, `MainTabView` 0, kökte `HeaderView` kapılı, üst çubuk canlılık + tur düğmesi taşır); `sk_kabuk_sozlesme_mutasyon` **66/66** (yeni G1–G22; 4 eski çapa yeni gövdeye taşındı; G15/G21 ilk turda nöbeti KÖR yakaladı → nöbet düzeltildi). Tam süit: `bash tools/nobetler.sh` → **✅ 348 NÖBET, KIRMIZI YOK** (`karne/gezinme/nobet-2.log`; ilk koşuda 1 kırmızı `kok_gozlem_guard`: `.tabItem` gidince kökün `durum` gözlemi propertysiz kalmıştı → `onChange(of: durum.altPil[.train])`).

**Build:** Debug (iPhone 18 Pro sim) `** BUILD SUCCEEDED **` (`karne/gezinme/build-debug-6.log`) · Release (generic sim) `** BUILD SUCCEEDED **` (`build-release-2.log`); Release ikilisinde `sk_cift_probe`/`ciftDokunusTepeye`/`degisimdenBeri`/`skTekrarBasis` dizeleri **0**.

**Orkestra turu (2026-09-26 akşam, KARAR 16 ile; commit c1396049):**
| hüküm | yapılan | kanıt |
|---|---|---|
| (1) SK'de kaydırılabilir HER dünya kökü iki aşamalı (Reader: "tekrar tıklayınca yukarı alma, YUKARIDAYKEN refresh atma") | `kendiTusu`: `tusKademesi(ofset:)` (saf, `tepePayi` 24) her dalda önce koşar — kaydırılmışsa yalnız `tepeye` kanalı (yenileme/fren/haptik yok), tepedeyse ikinci kademe (Pro coin döngüsü · ötekiler sayaç → üst çubuk + kök yenilenir, 0,5 sn fren kalır). Classic dokunulmadı | konsol-3: kaydırılmış basış `kademe=tepeye` (yenileme probu YOK, kare `sonra2-5-signal-basis-1-tepeye.png` tepede) → tepede basış `kademe=tepeYenile sayac=1` + `ustBar … tazelendi` + `signal: tepeye + refreshView` (`sonra2-6…`). Nöbet Y4b kilit + Y4g `tusKademesi`; mutasyon G13/G13b/G14 (69/69) |
| (2) Tur ⓘ üst çubuktan ÇEKMECEYE | `SKUstBar`dan `CoachmarkReplayButton` çıktı (canlılık noktası kaldı); `SKCekmece` PRO ve TRAIN · DŌJŌ bölümlerinin sonunda **"REPLAY TOUR / TURU YENİDEN OYNAT"** satırı (`sk.cekmece.replay.tour` EN+TR): çekmece kapanır, dünya görünür kılınır (`selectedBottomTab`, Dōjō pili seçilir), tur `start` ile baştan oynar | `sonra2-0-pro-durgun-guide-tam.png`: REHBER çipi 402 pt'te tam görünür · `sonra2-2-cekmece-dojo-tur-satiri.png`: satır çekmecede · `sonra2-3-tur-basladi.png`: dokunuş → Dōjō'da tur 1/3 "Odak Odası". Nöbet N4 (üst çubukta ⓘ = kırmızı; çekmecede satır + `coachmark.start` yoksa kırmızı); mutasyon G22–G24 |
| (3) Yapışkan şerit | açık, M1-E; ara çözüm yok | — |

Süit: `bash tools/nobetler.sh` → **✅ 348 NÖBET, KIRMIZI YOK** (`nobet-4.log`; ilk koşuda `dinamik_tip_guard` kırmızı: çekmece satırının ⓘ ikonu sabit 14 pt girmişti → `.subheadline`) · mutasyon `sk_kabuk_sozlesme` **69/69** · `sk_chrome` 22/22 · Debug `** BUILD SUCCEEDED **` (`build-debug-8.log`) · Release (generic sim) `** BUILD SUCCEEDED **` (`build-release-4.log`), Release ikilisinde probe dizeleri **0**.

**Orkestra elle deneme dönüşü (2026-09-26 gece; commit 8a7c0f85):** orkestra SK-chrome sim'inde iki kez üretti: Pro derin kaydırılmış, 3 sn sonra Pro'ya tek dokunuş → tepe + **coin de döndü**. Bu oturumda **gerçek dokunuşla üç kez denendi, ÜRETİLEMEDİ:** (a) `-sk_dunya pro` açılış → MCP swipe → 3 sn → (318,815) dokunuş; (b) parmak benzeri `touch_path` (kapsül küçüldü, orkestranın hâli) → (318,815); (c) orkestranın tam sırası: Signal'e geç + kaydır → Pro (tepeden) → parmakla derin → 3 sn → dokunuş. Üçünde de probe `kademe=tepeye`, coin BTC sabit (`sonra3-1…`, `sonra3-3…`, `sonra3-7…`, `konsol-4/5.log`). Koddaki tek öteki coin döngüsü tetiği ray pili (`SKRaySatiri:193`, dokunuş ister). **Kök neden adayı (kanıtlanamadı, ölçüldü 0):** kökteki `onScrollGeometryChange` altındaki HER `ScrollView`dan yayın alır; Pro'da yatay şeritler var (Süre/1D, sekme şeridi); yatay bir yayın `ofset`i 0'a ezerse `tusKademesi` "tepede" der → ikinci kademe (coin). Bu oturumun sim'inde yatay yayın sayısı **0** (DEBUG `[skKaydirma]` probu). **Sertleştirme yapıldı:** okuyucu `SKKaydirmaOlcusu` üretir, yalnız DİKEY kabın (içerik > kap + 0,5) yayınını yazar, yatayı yutar; saf `dikeyMi`; nöbet **N8** + mutasyon N8a–c (25/25). Kademe kararı sırası Y4b kilidinde (kademe kontrolü `switch`ten önce). **Orkestradan istenen:** aynı denemede konsoldaki `[skTekrarBasis] dunya=pro kademe=…` satırı (ve varsa `[skKaydirma] … YATAY yayın yutuldu`) — hangi dal koştuğunu tek satır söyler.

Süit: `bash tools/nobetler.sh` → **✅ 348 NÖBET, KIRMIZI YOK** (`nobet-5.log`) · `sk_chrome_mutasyon` 25/25 · Debug `** BUILD SUCCEEDED **` (`build-debug-9.log`) · Release (generic sim) `** BUILD SUCCEEDED **` (`build-release-5.log`), Release ikilisinde probe dizeleri **0**.

**Ölçülemedi / açık:**
- **A9 yapışkan şerit:** oturumsuz Pro'da şeridin altındaki içerik kısa, şerit tepeye ulaşıp yapışamıyor ⇒ **ölçülemedi**; DURUM'a "açık, M1-E" (çubuk içeriğin içine).
- **C8 View Debugger dökümü:** CLI'dan alınamadı ⇒ ölçülemedi. Koddan sayım (SK Pro kökü): üst cam 1 (`SKUstCam`: bar + ray, tek `ultraThinMaterial`) · kapsül 1 (`SKAltNavigator`) · saat gradyanı (malzemesiz) · `HeaderView` 0. **Push'ta çift kapsül (B4):** pop geçiş karesi yakalanamadı (`sonra-17-pop-gecis.png` geçiş bitmiş) ⇒ ölçülemedi, tek örneğe indirilmedi; itilen ekranda tek kapsül (`sonra-16`).
- **Dinamik ada altındaki leke:** bu koşuda görülmedi; ölçülemedi.
- **M0 taslağı karesi:** galeri sayfası (`ch-sk-m0.html`) başsız Chrome'da uyanış durumundan ekran değiştirmedi (`open()`/`SCREENS` kapsam dışı) ⇒ M0 yan yana karesi **alınamadı**; taslak gezinme davranışı için kaynak değil (tek sayfa, ray hep görünür — `SKKabuk.swift` "BİLİNEN FARK").
- ~~Üst çubuk şeridi: tur ⓘ GUIDE çipini itiyordu~~ → orkestra turu (2) ile çekmeceye taşındı, çip tam görünür.
- Cihaz HUD/120 Hz ölçümü bu dalda yapılmadı (TF 2006 kapısı aynen açık).

## 2026-09-26 · TF 2006 YÜKLENDİ (sk @ `54187fdf` = sk-akici `2271349b` + strike ⓘ aynası)
- Reader'ın TF 2005 dört kusuru düzeltildi (üst: saat şeridi camı kalktı · 5 dünya 5 sekme rengi · kaynak izi ana iş parçacığından indi · kaydırma karesinde gövde yaprağa indi). Orkestra doğruladı: 348 nöbet (sk-akici ve sk), simülatörde elle 4/4. Reader Terminal.app'ten yükledi (auto mode yüklemeyi reddetti): ARCHIVE/EXPORT SUCCEEDED · SKAPIBase=http://192.168.1.101:3000 · Upload succeeded. ASC: 2006 VALID · internal IN_BETA_TESTING.
- **Açık kapı:** cihaz hitch/FPS ÖLÇÜLMEDİ → Reader 2006'da FPS sayacı açık SK Pro 90 sn + Classic Pro 90 sn; `perf_sample` yerel DB'ye düşer, `Server: PROD_OK=1 npx tsx scripts/perf-taban-oku.ts` (yerel DB'yi okur; ad yanıltıcı) ile KAPI-1 (min ≥ 110 fps · hitch ≤ 5 ms/s).

## 2026-09-26 · SK AKICILIK — Reader'ın TF 2005 dört kusuru ölçüldü ve düzeltildi (dal `sk-akici`, worktree `../IOS-akici`, Fable 5.1 · High; `sk`ye birleşme ve TF orkestrada)

> Reader (TF 2005, iPhone): (1) kaydırma "donar gibi" · (2) kaydırınca saatin altında içeriksiz koyu şerit · (3) alt çubukta her sekme aynı renk · (4) kaynak izi yavaş. "Classic'teki gibi olacak." Classic'e dokunulmadı: `MainTabView.swift` diff **0**.

**Ölçüm ortamı (yazıldı):** iPhone 18 Pro simülatörü (iOS 27.0), Debug, Mac işlemcisi. **Instruments "Animation Hitches" ve "Core Animation FPS" simülatörde DESTEKLENMİYOR** (`xctrace`: *"Hitches is not supported on this platform"*), SwiftUI instrument'ı veri vermedi (*"Trace file had no SwiftUI data"*). Ölçülebilen: **Time Profiler** (ana iş parçacığı, kaydırma penceresi 8–45 sn, aynı dört jest: 2 aşağı + 2 yukarı, MCP simülatör sürücüsüyle — simülatörde dokunuş/kaydırma ARTIK VAR, eski "sürücü kapalı" notu geçersiz). Hitch ms/s ve 120 Hz kapısı simülatörde **ÖLÇÜLEMEDİ**; cihaz yarısı aşağıda (Reader adımı). Ham trace'ler `karne/akici/trace/` (gitignore'lu), çözümleyici `karne/akici/bin/tp-analiz.py`.

| ölçü (ana iş parçacığı, kaydırma penceresi ≈33 sn) | 2004 (`1417ed89`) SK Pro | 2005 (`a864b1a7`) SK Pro | Classic Pro (2005 kodu) | **sonra** (`sk-akici`) SK Pro |
|---|---|---|---|---|
| RUNNING ms / pencere → meşguliyet | 2716 ms → **%8** | 2027–2774 ms → **%6–8** | 2459 ms → **%7** (sekme geçişi 9,4 sn'de 92 ms/100 ms hariç) | 1398 ms → **%4** |
| en yoğun 100 ms kovası | 34 ms | 23–33 ms | 22 ms (kaydırma) | 34 ms (tek), sonraki 15 |
| kova > 50 ms | 0 | 0 | 0 (kaydırmada) | 0 |
| `CA::Transaction::commit` (inclusive) | — | 821 ms | — | 516 ms |
| `SKUstCam.body` (inclusive) | yok | 2 ms (her kaydırma karesinde koşuyor) | — | listede yok (yaprağa indi) |
| `SKKaydirmaOkuyucu` kapanışı + `SKUstKayma.yaz` | yok | 7 + 5 ms | — | 2 + 2 ms |

**Hüküm (dürüst):** simülatörde üç kod da ana iş parçacığını %6–8'de tutuyor; Mac işlemcisi telefonun takılmasını ÜRETMİYOR. Reader'ın "donar gibi"si simülatörde yeniden üretilemedi ⇒ sebep büyük olasılıkla cihazın GPU/arka plan bulanıklığı yükü: 2005 SK'de kaydırma sırasında **üç canlı arka plan katmanı** vardı (üst çubuk `ultraThinMaterial` + ikinci bir saat şeridi `ultraThinMaterial` + Liquid Glass kapsül), 2004 SK ve Classic'te **bir** (yalnız sistem çubuğu camı). Bu sayı koddan sayıldı, cihazda ölçülmedi. Yapılan: katman sayısı 3 → 2 (şerit malzemesi kalktı), kaydırma karesinde koşan gövde kökten yaprağa indi (build 214 kuralı), JSON çözme ana iş parçacığından indi.

**Değişiklikler (yalnız SK dosyaları):**
1. **(2) Saat şeridi** `SKKabuk.swift` `SKSaatSeridi`: ikinci `.ultraThinMaterial` + `rdlCam` katmanı → malzemesiz **gradyan** (zemin %55 → 0; Instagram kaydında ölçülen "yarı saydam koyu gradyan"). Ayrıca kayma tavanı çubuğun kendi boyundan **çubuk + üst güvenli alan**a çıktı: çubuk saatin altında PARK ETMİYOR, ekranı terk ediyor; içerik saatin altından geçiyor. Kare `karne/akici/kare/ust-serit-once-sonra.png` (üstten: 2005 durgun · sonra durgun · sonra kaydırılmış — saatin altında "Süre 1m 1D 1W" çipleri görünüyor, boş koyu blok yok). Dokunuş kusuru da kapandı: `visualEffect` yalnız çizimi kaydırdığı için görünmez çubuk 240 pt'e kadar altındaki içeriğin dokunuşunu yutuyordu → çubuk yerinden ayrılınca `allowsHitTesting` kapanır.
2. **(1) Kaydırma karesi** `SKUstKaymaEfekti` (yeni yaprak modifier): ofsetin TEK abonesi; `SKUstCam` gövdesi (çubuk + ray + cam) artık kaydırma karesinde kurulmuyor. Nöbet `sk_chrome_guard` Y5 + mutasyon M9/M9b/M9c yeni yapıyı ölçüyor.
3. **(3) Sekme rengi** `SKKokKabuk.tabRengi`: Classic'in iki VERİ dalı aynen (Pro → coin; Fun/Ranked → BUY `rdlVeri` / SELL `rdlZarar`); Classic'in üçüncü dalı ("öteki tab'lar → doktrin ya da tek marka rengi") SK'de üç dünyayı aynı renge boyuyordu — kusurun kaynağı. Şimdi rol tablosundan: **Train → `rdlAmber`** (altın) · **Keyboard → `rdlMenekse`** (kimlik rolü; kuşanılan doktrin varsa onun aksanı) · **Signal → `rdlVurgu`** (LIVE). Beş seçili kare yan yana: `karne/akici/kare/bes-sekme-secili.png` (cyan · amber · lavanta · mint · BTC turuncu). Kök `.tint` ve kapsül aynı fonksiyonu okur.
4. **(4) Kaynak izi** `SKKaynakIziDeposu`: sınıf `@MainActor` olduğu için 90 KB'lık kayıt (152 kod) ve canlı yanıt **ana iş parçacığında çözülüyordu** → `getir`/`adres` `nonisolated`. Kayıt kabuk açılırken bir kez isteniyor (`SKKokKabuk.onAppear`); önce ilk dokunuşta isteniyordu, balon "CONNECTING…" bekliyordu. Ölçüm (`-sk_iz_sure`, DEBUG-only): **dokunuş → içerikli kart 18 ms, kayıt zaten hazır** (`karne/akici/iz-sure.log`; kare `balon-1.png`). Önce: kart + ağ + ana iş parçacığında çözme (yerel sunucu 3–5 ms, cihaz LAN'ı ölçülmedi). Canlı ölçüm (2. kademe, `canli == true` kodlar) yine sunucunun dış ucuna bağlı (5 sn tavan) — tasarım gereği, değişmedi.

| kanıt | durum |
|---|---|
| Debug build | ✅ (`karne/akici/build-debug-3.log`) |
| Release build | ✅ (`karne/akici/build-release-3.log`, iPhone 18 Pro sim) |
| 348 nöbet | ✅ KIRMIZI YOK (`karne/akici/nobet-2.log`; ilk koşuda 3 kırmızı: 2'si repo içine konan DerivedData'dan — dışarı taşındı — 1'i `sk_chrome_guard` Y5'in eski desene bakması — nöbet ve mutasyonu yeni yapıya güncellendi) |
| Classic `MainTabView.swift` | diff 0 |
| Elle simülatör denemesi | ✅ Pro'da kaydırma: çubuk saatin altından geçip çıkıyor, kapsül küçülüyor, geri geliyor; Signal'de aynı; beş sekme dokunuşla dünya değiştiriyor; koda dokunuş balonu içerikle açıyor (MCP sürücüsüyle, kareler `karne/akici/kare/`) |
| FPS HUD (`CHW_FPS=1`) simülatörde | ❌ bu koşuda HUD çizilmedi — ÖLÇÜLEMEDİ (ayrı pencere; sebebine bakılmadı) |

**Cihaz yarısı — Reader adımı (TF 2005 ile bugün yapılabilir, yeni build gerekmez):** Ayarlar › Grafik › FPS sayacı AÇIK; SK Pro'da 60 sn kaydır, sonra Classic Pro'da 60 sn. HUD açıkken her 30 sn `perf_sample` **yerel sunucuya** (192.168.1.101:3000) düşer (`uiErrorLog`, `message = 'funnel perf_sample'`; bugün 186 örnek var, hepsi `sim=1`, **cihazdan 0**). Orkestra `minFps` · `hitchMsPerSec` · `ekran`ı oradan okur — 2005 tabanı böyle alınır; `sk-akici` TF'ye çıkınca aynı yolla "sonra".

**Açık:** cihazda hitch ölçümü yok (yukarıdaki yol) · HUD simülatörde görünmedi · Liquid Glass kapsülün cihaz maliyeti bilinmiyor (2005'ten beri var; Reader'ın kaydında kapsül var, kaldırılmadı).

## 2026-09-25 · SK CHROME — Reader'ın Instagram kaydı ölçüldü ve uygulandı (dal `sk-chrome`, worktree `../IOS-chrome`; `sk`ye birleşme orkestrada)

> **Tek kaynak:** `ScreenRecording_09-25-2026 18-07-00_1.MP4` (Reader, iPhone Air, 1260×2736 px = 420×912 pt, 59,98 fps, 12,28 sn, 736 kare; tamamı geçerli — Reader). Her kare `AVAssetReader` ile çıkarıldı, ölçüm başsız Chrome'da piksel taramasıyla (`karne/chrome/instagram-olcum/instagram-kare-olcum.csv` + `instagram-egri.png`; SK simülatör kaydı `sk-kare-olcum.csv` + `sk-egri.png`; üst üste `ig-sk-ustuste.png`; süreler `gecis-sureleri.csv`; beş an `bes-an-instagram-sk.png` / `bes-an-sk.png`; `karne/` gitignore'lu). İlk teslim (`39c1b47d`, orkestra `sk`ye almıştı) YANLIŞTI: üst çubuğu soldurup gizliyor, alt çubuğu kaybediyordu. Düzeltme `383c999a` + bu ölçüm turu.
>
> **h.37 ile çelişki (yazıldı):** hüküm 37 (2026-09-18) *"aşağı kaydırınca gizlenir, yukarı kaydırınca geri gelir"* der ve M0 `.chrome.hide` bunu çizer. Reader'ın videosu ve sözü (*"bir şey yok olmuyor; üstte saatin içinden geçiyor içerikler; alt navigatör küçülüyor, kaybolan bir şey yok"*) hükmün önüne geçti: üst başlık gizlenmez, içeriğin başı gibi kayar; alt çubuk küçülür. Plan §0.3 satırı buna göre yazıldı (plan `c8e1b27`); eski h.37 metni arşivde.

**Ölçüm tablosu (Instagram ↔ SK; px = pt):**

| ölçü | Instagram (Reader kaydı) | SK (simülatör kaydı, iPhone 18 Pro 402×874) |
|---|---|---|
| Üst başlık hareket | içerikle **1:1** kayar: ofset 18/31/42/49 pt ↔ başlık −18/−31/−43/−50 pt (kare 66–75) | üst çubuk + ray ofsetle 1:1 kayar (`SKUstCam`, en çok kendi boyu) |
| Üst başlık saydamlık | değişmez (satır beyazlık oranı sabit), solma yok | `.opacity` yok (nöbet Y5) |
| Üst başlık gizlenme/geri gelme | gizlenme animasyonu yok; yukarı kaydırınca geri GELMEZ, yalnız içerik tepeye dönünce görünür (kare 216, ofset 21) | aynı: yalnız ofset ≤ boy iken görünür |
| İçerik ↔ saat şeridi | içerik saatin altından geçer; şerit yarı saydam koyu gradyan (bulanıklık videodan ölçülemedi) | saat şeridi sabit cam (`ultraThinMaterial` + `rdlCam`), içerik altından geçer |
| Alt çubuk tam | **373 × 57 pt** (x 23–396 · y 830–887), alt kenardan 24 pt, merkez y 858,5; ikon 22 pt; ikon aralığı 284 pt; etiket yok (yalnız ikon) | 355 × 55 pt (x 23–378 · y 794–849), merkez 821,5; ikon 16,7; aralık 278; beş etiket (rozet rolü) |
| Alt çubuk küçük | **313 × 49 pt** (x 53–366 · y 834–883), merkez y 858,75 → **merkez sabit**; ikon 18,5; aralık 238,5 | 299 × 47 (x 50–351 · y 798–845), merkez 821,5 → merkez sabit; ikon 13,8; aralık 233 |
| Oran | genişlik **0,84** · yükseklik 0,86 · ikon 0,84 · aralık 0,84 | 0,84 · 0,85 · 0,83 · 0,84 (`kucukOran` 0,84, `scaleEffect(anchor: .center)`) |
| Küçülme tetiği | kaydırmanın **ilk karesinde** (kare 64, ofset 9 pt, t 1,067) — yön, mesafe değil | ilk hareket karelerinde (ofset ≈ 10–20 pt; eşik 8 pt, çapadan birikimli) |
| Küçülme süresi | %50 → 0,167 s · %90 → 0,233 s · hedef → **0,250 s** · en küçük 300 pt (0,804) → 0,367 s, **aşım %22** · oturma ≈ 0,68 s ⇒ **yay**, response ≈ 0,35 s, damping ≈ 0,7 | %50 → 0,153 · %90 → 0,255 · hedef → 0,287 · aşım %4 (`RDLMotion.panel` yay 0,34 / 0,86) |
| Büyüme tetiği | yukarı kaydırmanın **ilk karesinde** (kare 187, t 3,118, tepeden 1262 pt uzakta) — tepeye varmayı beklemez | aynı (yön, `interacting` fazında) |
| Büyüme süresi | %90 → 0,15 s · tam → **0,233 s** · aşım ≈ %1 | %90 → 0,205 · tam → 0,35 · aşım ≤ %2 |
| Kaybolan | **hiçbir şey** (beş ikon her karede) | hiçbir şey (nöbet Y3 · Y5) |
| Sayfa sonu zıplaması | (videoda sayfa sonu yok) | ölçüldü: 266 → 240 pt zıplama çubuğu açıyordu → yön değişimi yalnız parmakla (`ScrollPhase.interacting`) |

**Kabul (orkestra: "şekil ve süre örtüşür"):** küçülme eğrileri ilk 0,25 sn'de üst üste (IG %90 0,233 · SK 0,240; hedef 0,250 · 0,340); büyüme %90 0,15 · 0,19. **Sapma yazıldı:** IG'nin küçülmesinde %21 aşım var (damping ≈ 0,7), kanon `panel` (0,86) %7 — kanon dışına çıkılmadı, yeni süre icat edilmedi (`tapOut` 0,22/0,7 aşımı verir ama süresi ölçülenin yarısı). Eğri `ig-sk-ustuste.png`.

**Orkestra bulguları (2026-09-25, birleştirme öncesi) — ölçüldü, kapandı:**
1. *"SK eğrisi 0,48–0,75 s'de 0,84 → 0,93 sıçrıyor"* → **ölçüm artefaktı, kapsül titremiyor.** Kare 563–585'te pill maskesi (`gen` 297 → 333) büyürken **ikon aralığı 232,8–232,9 sabit, ikon boyu 13,8 sabit**, `ust` 798 → 783 (maske YUKARI büyüdü, `alt` 845 sabit): yavaşlayan içerik (dy 4–6) camın altından geçerken lum 35–115 aralığındaki dipnot/kart kenarı pill koşusuna karışıyor (kareler `sk-bump` kırpımı). Düzeltme ölçüde: SK eğrisi artık **ikon aralığından** (içerikten bağımsız), IG pill geçerliyken pill, değilse ikon; `ustuste.js` başlığında yazılı. Kod değişmedi.
2. *"Etiketler BÜYÜK HARF, TR'de SİGNAL"* → rozet rolü `.textCase(.uppercase)` yerel-duyarlı büyütüyordu (İngilizce ad TR'de noktalı İ aldı). Etiket rolü **`.satirMetni`** (gövde 12 · kasasız — ray çipleriyle aynı seçim grameri ve renk kuralı); dünya adları büyütülmez, önceki biçim: Fun · Train · Keyboard · Signal · Pro. Aynı rolde başka büyütülmüş yer tarandı: yok (`rozet` yalnız LIVE/RANKED gibi gerçek rozetlerde). Kare `v4-sk-pro-0-tepe`, beş an `bes-an-sk.png` yenilendi (kayıt 3).

| ne | kanıt | sıradaki |
|---|---|---|
| **Üst cam** `SKKabuk`: `safeAreaInset` + `.ultraThinMaterial` + rol `rdlCam` (zemin α0,62 = M0 `.chrome`); çubuk kaydırma ofsetiyle 1:1 yukarı kayar (en çok kendi boyu), solma yok, geri gelme yok — içeriğin başı gibi; saat şeridi sabit cam. Ofset `onScrollGeometryChange` (iOS 18; dünya kökündeki ilk `ScrollView`, CH dosyalarına dokunulmadı), yayın yalnız `SKUstCam` yaprağına ve çubuğun boyuna kadar (`SKUstKayma.tavan`) | beş an karesi + eğri | M1-E ekranları göçürünce çubuk gerçekten içeriğe taşınır |
| **Alt kapsül** `SKAltNavigator` (yeni dosya): SK'nin cam kapsülü (iOS 26 `glassEffect`, altında material + `rdlCam`), native ölçüde (61 pt · yan 22 · alt 22), beş tuş, satır metni rolü yazı (cümle düzeni) + `.title3` ikon; kaydırınca `scaleEffect` **0,84 merkezden**, yukarı kaydırınca tam boy; sistem çubuğu her yığında `.toolbar(.hidden, for: .tabBar)` (iOS 26 `.onScrollDown` sola küçülür, sistem çubuğu ölçeklenemez). Dokunuş kökün `secim` setter'ına Environment (`skSekmeSec`) ile iner: dünya değişimi, tekrar basış (`kendiTusu`), fren tek yerde; görünen dünya `skSeciliDunya`. **Classic'e dokunulmadı** (`MainTabView.swift` 0 satır) | kareler: durgun → aşağı (0,84) → SIGNAL dokunuşu (dünya + vurgu + tint) → tekrar (`[skTekrarBasis] signal … sayac=1`) → yukarı (tam boy) · itilen ekranda (`-sk_yol activity`) kapsül duruyor ve dokunuş oradan da dünya değiştiriyor | — |
| **Kural** `NavigatorKuculmesi` (KayanNavigator.swift, 2026-09-15'te bu iş için yazılmıştı, ilk kez bağlandı): yön okunur, eşik **8 pt** (ölçülen ≤ 9), tepe 24, hareket **`RDLMotion.panel`** (yay 0,34 — videoya en yakın kanon; `state` 0,14 ölçülenin yarısıydı); **iki düzeltme ölçüldü:** (a) eşik ardışık iki karenin farkına uygulanıyordu (60 Hz'de en büyük kare farkı 10 pt, hiç tetiklenmezdi) → çapadan biriken kayma; (b) sayfa sonu zıplaması çubuğu geri açıyordu → yön değişimi yalnız `interacting` | konsol izi (70 okuma) · Signal zıplama izi · SK kaydı eğrisi | — |
| **🔴 iOS 27.0 sim ölçümü — 13 build, kayda geçti:** (1) `TabView`ın `safeAreaInset`ine konan kapsül çizildi, dokunuş almadı · (2) ZStack kardeşi ALT hizalı kapsülün gövdesi ilk çizimden sonra hiç koşmadı (`dunya`, `kucul`, router — hiçbiri; aynı kardeş üst hizalıyken canlı; altı kontrol kardeşle ayıklandı) · (3) üst hizalı konunca KÖKÜN gövdesi koşmadı (setter çalıştı, dünya değişmedi). Çözüm: kapsül içeriğin inset'i (`SKAltKapsul`: dünya kökü + `skRotaHedefleri` ile itilen ekranlar) — üst çubukla aynı yol, orada dokunuş + güncelleme kanıtlı. Neden bilinmiyor; `AttributeGraph cycle` uyarısı yok | konsol izleri `con*.log` (gitignore'lu) | cihazda doğrulanmalı (TF 2005) |
| **Sekme rengi** — ölçüldü: simülatör `light`, SK kökü şema bildirmiyordu ⇒ cam kapsül açık gri. `SKTema.renkSemasi` (Simple/Focus `.light`, öteki yedi `.dark`) SK kökünde `.preferredColorScheme`. **Dinamik tint** `SKKokKabuk.tabRengi(...)` saf fonksiyon (kök `.tint` + kapsül aynı kaynak): Pro coin · Fun BUY `rdlVeri` / SELL `rdlZarar` (h.47) · ötekiler doktrin `IdentitySet.accent`, yoksa `rdlVurgu` | `v3-yanyana-3-kok` · ⚠ SELL kırmızısı ve doktrin rengi karede ÖLÇÜLMEDİ (Fun kökü M1-D'de; doktrin kuşanmış hesap yok) | M1-D |
| **Yeni nöbet** `tools/numbers/sk_chrome_guard.py` (Y1 SK'de `.onScrollDown`/`KuculenSekmeCubugu` yok, Classic'te var · Y2 iki çubuk tek durum (`skKabuk` nesneleri, tek `NavigatorKuculmesi()`) · Y3 kapsül `scaleEffect(anchor: .center)` 0,84, `kucul` gizleme modifier'ına bağlanmaz, sistem çubuğu gizli, `SKAltKapsul` kök + itilen ekran · Y4 kök `preferredColorScheme` · Y5 üst çubuk `.opacity` yok, 1:1 kayar · Y6 `RDLMotion.panel`, eşik 8, `parmakta`, `onScrollPhaseChange`) + `sk_chrome_mutasyon.py` | mutasyon **13/13** kırmızı, yorum-mutasyonu yeşil · `NOBET_TABANI` 347 → **348** | — |
| **Perf** — 4 jest HUD: SK ↔ Classic aynı sahnede fark yok | `perf-sk-hud` · `perf-classic-hud` · 🔴 **120 Hz KAPISI ÖLÇÜLEMEDİ:** simülatör 60 Hz'e kilitli (`OLCUM.md` hükmü) | TF 2005 ile cihazda |
| **Build + nöbet** | Debug (sim) + Release (generic sim) `** BUILD SUCCEEDED **` · `bash tools/nobetler.sh` → 348 nöbet (aşağıdaki satır) · mutasyonlar: `sk_kabuk_sozlesme` 44/44 · `sk_kok_katmani` yeşil · `kok_nobetleri` 5/5 · `sk_chrome` 13/13 · muafiyet 69 → 70 gerekçeli (`tools/feel/muafiyet_taban.txt`: tuşun hissi kökün setter'ında) | — |

## 2026-09-25 · ORKESTRA GİRDİLERİ — sonraki taşların iş listesine (kod yok, yalnız defter)
Kaynak: `../DERSLER.md` › "KAYNAK İZİ · karara aykırı kod" (kayıt `icerik/kaynak-izi/kayit.json`). Taş açılınca ilk iş bu satırlar; kapanan satır `[x]` + commit.
- **M1-D** · [ ] `BK6RHSEH` P1X teminatı 1:1 USDT, "P1X / USDT = 1 USDT" görünür → plan h.34 (100 P1X = 1 $, ad görünmez) · `P1XSymbol.swift:142`, `Localizable.strings:682`. · [ ] `FK6JTC1W` feed yokken sabit yer tutucu fiyat → OFFLINE (§0.3 Her şey gerçek) · `wallet.icerik.json:146` (Server yarısı Server/DURUM'da). · [ ] `UCGHJ635` h.30 ücret %0,1 — Server yarısı; iOS yalnız ücret satırını gösterir.
- **M1-E** · [ ] **P1X → virtual $ (Classic dahil, "tek terim her yerde", arşiv Parti 15):** oyuncuya görünen P1X adı kalkar; ölçüm 2026-09-25: `en.lproj/Localizable.strings` 100 satır "P1X" + 17+ Swift dosyası (`P1XSymbol`, `SymbolFormatting`, `TrueScale`, ViewModel'ler, `SKUstBar`); iç tip/kimlik adları kalabilir, görünen metin değişir; nöbet: görünen dizede "P1X" 0. · [ ] `EKAM5E4B` oyuncu metninde simulation/simulated → canlı dil (§0.3) · `Localizable.strings:3166,3284`. · [ ] `EOHH573Y` vendor emir defterine sistem derinliği → h.50 CARAVAN · OFFICIAL (Server yarısıyla).
- **M3** · [ ] `EP9TJWWG` üretilmiş kalabalık/bot (launch/perps/terminal ⓘ) · [ ] `EKT800A0` sKEYS 1,04 çapası + sentetik defter (h.42) — ikisi de Server kurallarıyla birlikte.

## 2026-09-25 · KAYNAK İZİ · iOS YARISI (dal `sk-kaynak`, worktree `../IOS-kaynak`; `sk`ye birleşme Reader'da)

> Dayanak: plan §0.3 KAYNAK İZİ · DERSLER KARAR 13 (orkestra "ilerle") · tasarım `icerik/kaynak-izi/TASARIM-NOTU.md` + `taslak.html` · orkestra kararları 1–4 (UYUŞMUYOR iki sayı · DOĞRULANAMADI rozetle · belge SFSafariViewController · kayıt YALNIZ Server'da, ağ yoksa OFFLINE). Sunucu yarısı paralel: `../Server-kaynak` (`GET /sk/kaynak-izi`, `/:kod/canli`).

| ne | kanıt | sıradaki |
|---|---|---|
| **Model + depo** `SK/KaynakIzi/SKKaynakIziDeposu.swift`: API.md tel tipleri; kayıt bir kez yüklenir (boş · yükleniyor · hazır · OFFLINE; OFFLINE'dan sonraki balonda yeniden dener); `canli == true` kayıtta 2. kademede `/canli` o an okunur, düşerse `OFFLINE · son ölçüm <kayıttaki saat>`. Pakette kopya YOK | `ios_sozlesme_guard` yeşil (Server-kaynak alanlarına karşı) · `yutan_dusus_guard` 17 = mandal (hata `throws` ile çağırana çıkar, OFFLINE'a çevrilir) | Server `sk` birleşince override'sız yeşil |
| **Yüzey** `SKIzKodu.swift`: kod = etiket rolü (soluk, `skTekSatir` + kesilmez), dokunma alanı ≥ 44 pt (görünür boy değişmez); 0→1 kısa balon + "TAP AGAIN: SOURCE TRACE", 1→2 aynı çapada büyür (rozet VERIFIED/GAME RULE/MISMATCH/UNVERIFIED · kaynak · belge host+yol → SFSafariViewController · erişim · kayıtlı ölçüm · canlı · gerçek karşılık · UYUŞMUYOR'da oyunda · gerçekte · kod), 3. dokunuş ya da dışarı dokunuş kapatır, tek balon. Balon SAHNE katmanında: SK kökünde `ZStack`in son kardeşi (ⓘ'nin üstü), TP/SL ve Long/Short sheet'lerinde kendi katmanı. **Classic sahne kurmaz ⇒ Classic'te kod görünmez** (lite kararı). 24 yeni `sk.iz.*` dize EN+TR | Debug + Release (simülatör) `** BUILD SUCCEEDED **` · `metin_sigma` · `sk_etiket_rengi` · `hedef_alani` · `tap_a11y` · `gomulu_kaydirma` · `kap_zemini` (malzeme 139, kanon 70 → 71) yeşil · `strings_doctor --strict` 0 | — |
| **Bağlar** · ⓘ: `SKBilgiSayfasi` sonuna SOURCE TRACE / KAYNAK İZİ bölümü, sayfa → kod tablosu kayıttan ÜRETİLİR (`tools/kaynak-izi/izler.py --yaz` → `SKKaynakIziSayfalari.swift`, 73 sayfa · 124 kod). Swift: Pro fiyat kartı (FKEZ4MKK fiyat satırı · FKY52M35 24h bloğu), grafik aralıkları (MAG4JXT2), kaldıraç satırı (KLMKM9Z6), pozisyon kartı (MJBX6HJ8 · MJEZEG9C PnL · FK24X5TE Liq. Price · LKJJH18R Margin Burn), TP/SL (EKZ5NPQ1 Stop Loss · EKY78QTP tetik notu), Long/Short (KLMKM9Z6 Leverage + yol). Defter `tools/kaynak-izi/baglar.tsv` (16 satır) | kayıttaki görünen iOS kullanımı 184 → bağlı 152 (ⓘ 136 + Swift 16), **bağsız 32 = taban** (liste nöbet çıktısında: çoğu `.strings` hata/uyarı metni, disclaimer yedekleri, numpad, işlem rozeti) | bağsız 32'yi azalt (taban yalnız düşer) |
| **Nöbet** `tools/numbers/kaynak_izi_guard.py` (Y1 kod kayıtta · Y2 tablo baytı baytına kayıttan · Y3 defter ↔ Swift · Y4 ⓘ bölümü + kök sahnesi bağlı · Y5 cırcır TABAN 32). Kayıt yolu köprüden: `sunucu_koprusu.sh --yol` (+ `SK_SUNUCU_WORKTREE`); kayıt yoksa ÖLÇÜLEMEDİ (kırmızı). `ios_sozlesme_guard` aynı override'ı okur. Muafiyet 68 → 69 ve tap jesti 87 → 88 gerekçeli (balon dışı kapanış katmanı, emsal `SKBilgiSayfasi`). `NOBET_TABANI` 346 → 347 | `kaynak_izi_mutasyon.py` **16/16** kırmızı, kapanış yeşil, gerçek ağaç dokunulmadı · `SK_SUNUCU_WORKTREE=Server-kaynak bash tools/nobetler.sh` → **✅ 347 NÖBET, KIRMIZI YOK** · override'sız `kaynak_izi_guard` ve `ios_sozlesme_guard` 🔴 (ana `Server`de kayıt/alan yok — doğru kırmızı) | Server-kaynak `main`e inince override kalkar |

| **Kareler** (kendi simülatörü `SK-kaynak`, iPhone 18 Pro · iOS 27.0; Debug) · açılış `-kabukProbe -seedProbeDefaults -noPushPrompt -proSimNoticeShown YES -sk_kabuk sk -sk_dunya pro` · ⚠ **launch argument ile kurulan durum; gerçek dokunuş karesi simülatör izni bekliyor.** Yeni DEBUG-only `-sk_iz <KOD>:<1\|2>` (emsal `-sk_bilgi`): ekrandaki ilk eşleşen kodun `SKIzBalonu.dokun`unu AYNI yer kimliği ve ölçülmüş çerçeveyle 1 ya da 2 kez çağırır — dokunuşun durum makinesinin kendisi, ayrı çizim yolu yok; Release'te derlenmez. Pro sim uyarısı ("I Understand") kod değişmeden `-proSimNoticeShown YES` (UserDefaults argüman alanı, `@AppStorage("proSimNoticeShown")`) ile geçildi; önceki bir emsal argüman YOKTU, bu satır onu yazar | ✅ `karne/kaynak-izi/0-pro-durgun.png` durgun: FKEZ4MKK · FKY52M35 · MAG4JXT2 tek satırda · ✅ `iz-1-FKEZ4MKK.png` (API `127.0.0.1:3100` = Server-kaynak): kısa balon "Coin prices come from Binance's free public market data…" + TAP AGAIN: SOURCE TRACE, ok kodu gösteriyor · ✅ `iz-2-FKEZ4MKK.png`: VERIFIED rozeti · SOURCE · DOCUMENT `developers.binance.com/docs/…/market_data_only` (camgöbeği, dokunulur) · ACCESSED 2026-09-25 · MEASURED 2026-09-25 02:31:35 UTC · TRACE CODE · ✅ `iz-offline-FKEZ4MKK.png` (API `127.0.0.1:3999`, kapalı port, 2. kademe): yalnız **OFFLINE** + TRACE CODE, uydurma metin yok · Pro'ya bağlı kodların üçü de UYUŞMUYOR/canlı değil (FKEZ4MKK, FKY52M35 DOĞRULANDI; MAG4JXT2 DOĞRULANAMADI) → 2. kademe FKEZ4MKK ile; canlı satır ve UYUŞMUYOR çifti karede ÖLÇÜLMEDİ · Yan bulgu: kaydın `olcum.sonuc` alanı tek dilli (TR "anahtarsız 200"), EN arayüzde Türkçe görünüyor — Server/kayıt işi | Reader simülatör izni verirse aynı üç kare gerçek dokunuşla; `-sk_bilgi terminal.costs` bu koşuda da açılmadı (bilinen) |

| **Bağsız 32 → 17** (nöbet `TABAN = 17`; `14bee2c7`'de 15 yazıldı, aralık satırının iki bağı karede kırıldığı için 15 → 17 düzeltildi — aşağıdaki "Düzeltme" satırı) (orkestra: ölçülerek bağlanabilen her şey) · 17 kullanım yeni bağlandı (ikisi sonra geri alındı, net 15): Pro coin kartı FK24X5TE · aralık satırı + FK24X5TE, MADCXY2M · pozisyon kartı Value BK6RHSEH · kapalı işlem Liquidated rozeti LKJJH18R · Pro sim sayfası FKEZ4MKK + DGP72582 · Barbell OFF sayfası + Cüzdan Barbell bilgi sayfası MJKS4MHN · coin seçici FKFSJ7D8 · işlem dip notu FKEZ4MKK · Item Terminal kilitli satır EKZ5NPQ1 · Gün Defteri 00:00 UTC SZAYXQBK · Long/Short klavyesiz kartı ve TRIAL kaldıracı KLMKM9Z6 (mevcut kodlar). Sheet'lere kendi iz katmanı (`skIzAltSahnesi`) · **Kalan 17, her biri gerekçeli** `tools/kaynak-izi/bagsiz.tsv` (15 aşağıda + aralık satırı FK24X5TE · MADCXY2M): 5 ölü yüzey (CryptoHighwayHome, LeverageWarningSheet, eski Market ×2, Live Feed boş) · 3 SL ipucu (152 pt sütunda ikinci kod sığmıyor) · hata metni (ErrorMapper) · numpad · zorunlu disclaimer modalı (iz sahnesinin üstünde) · Auth ekranı (kabuk öncesi) · Daily Challenge (kaldıraç basılmıyor) · Künye (VoiceOver tek okuma bloğu) · Long/Short Liq. Price yokluğu | nöbete **Y6** (her bağsızın gerekçesi var; bayat gerekçe kırmızı) · `TABAN` 32 → 15 → **17** · `kaynak_izi_mutasyon.py` **19/19** · Debug `** BUILD SUCCEEDED **` · `SK_SUNUCU_WORKTREE=Server-kaynak bash tools/nobetler.sh` → **✅ 347 NÖBET, KIRMIZI YOK** · ⚠ yeni bağların karesi alınmadı (sheet'ler ve oturum isteyen kartlar; `-sk_iz` yalnız Pro kökündeki kodları açar) | kalan 17'nin her biri ancak yüzeyi değişirse bağlanır |

| **Düzeltme: taban 15 → 17** · `14bee2c7`'deki aralık satırı bağları (FK24X5TE · MADCXY2M) karede tek satır sözleşmesini kırdı: EN "All" → "Al", TR "Tümü" → "Tü". Satır yine tek kod taşır (MAG4JXT2); iki kullanım gerekçesiyle `bagsiz.tsv`'ye döndü. Bu bir gerileme değil, yanlış ölçümün düzeltmesi; gerekçe koddaki TABAN satırında | ✅ `karne/kaynak-izi/0-pro-durgun-tr.png`: Süre · 1m · 1D · 1W · **Tümü** tam, MAG4JXT2 yanında | — |
| **Ölçüm metni iki dilli** (Server `11ec016a`, API.md 2026-09-25: `olcum.sonuc` = {en, tr}) · `SKIzOlcum.sonuc: SKIzIkiDil`, balon `.sonuc.yerel` (uygulama dili) basar · nöbete **Y7**: `SKIzOlcum`/`SKIzCanliYaniti.sonuc` `SKIzIkiDil` olmalı, `sonuc: String` yok, `.sonuc` ham basım yok, `yerel` dili `AppLocale`'den seçer · `-sk_iz` artık ekranda GÖRÜNEN ilk eşleşen kodu açar (FKEZ4MKK Pro'da iki yerde: fiyat kartı + sayfa sonu dip notu) | `kaynak_izi_mutasyon.py` **22/22** (yeni M19 tek dil · M20 ham basım · M21 dil seçimi kopuk) · Debug + Release `** BUILD SUCCEEDED **` · **✅ 347 NÖBET, KIRMIZI YOK** · kareler (launch argument ile kurulan durum; gerçek dokunuş karesi simülatör izni bekliyor), API `127.0.0.1:3100`: ✅ `iz-2-FKEZ4MKK-en.png` MEASURED "HTTP 200 without an API key, price 84727.64" · ✅ `iz-2-FKEZ4MKK-tr.png` DURUM DOĞRULANDI · ÖLÇÜLDÜ "anahtarsız HTTP 200, fiyat 84727.64" · İZ KODU | — |
| **Gerçek dokunuş kareleri** (Reader simülatör iznini verdi · `SK-kaynak` iPhone 18 Pro · iOS 27.0 · Debug `SK_API_BASE=http://127.0.0.1:3100` = Server-kaynak) · açılış `-kabukProbe -seedProbeDefaults -noPushPrompt -proSimNoticeShown YES -sk_kabuk sk -sk_dunya pro`, **`-sk_iz` YOK**: balon simülatör paneline gerçek `tap` ile açıldı · dil uygulamanın kendi ayarıyla (çekmece → DİL → English) · ⚠ panelin `inspect`i bu koşuda "not available" döndü → kod merkezi ekran karesinden ölçüldü (FKEZ4MKK ≈ 164,307 pt); dokunuş kodu buldu, yan etki yok · **Taslakla fark** (`dokunus-yanyana-*`, taslak başsız Chrome/puppeteer-core M0/domtest): (1) taslakta balon kartın ALTINDA, iç boşluklu dar kart; SK'de kodun hemen altından tam genişlik açılır ve altındaki 24h bloğu + grafiği örter (sahne katmanı) · (2) taslakta balon metni monospace, SK'de gövde yazısı (SF) — rol kuralına göre SK doğru, taslak zemini mono · (3) taslakta açık kod ve 2. kademedeki İZ KODU veri rengine boyanır; SK'de ikisi de soluk etiket (bilerek, ⚠ satırı) · (4) taslak balonu `--panel` + çizgi; SK balonu koyu gri, çizgi gözle zor seçiliyor (ölçülmedi) · (5) EN etiket taslakta DOC, SK'de DOCUMENT · (6) taslak kare 3 CANLI satırı taşır, SK'de Pro kodları canlı değil → ÖLÇÜLDÜ satırı; UYUŞMUYOR (kare 4) SK'de ÖLÇÜLMEDİ · (7) OFFLINE: taslak kaydı gömülü taşıdığı için kaynak satırları + "son ölçüm" gösterir; SK'de kayıt yalnız Server'da (karar 4) → yalnız OFFLINE + İZ KODU, uydurma yok · **Kusur (yalnız yazıldı, kod değişmedi):** (a) ⓘ KAYNAK İZİ bölümü gerçek dokunuşla AÇILAMIYOR: uygulamada ⓘ açan tek düğme `SKBilgiDugmesi`, onu yalnız pil ⓘ'leri çağırıyor (`craft.mode` · `pill.mid` · `pill.kb` · `pill.sig` · `pro.market`) ve bu beş sayfanın hiçbirinde kod yok; kodlu 73 sayfaya yalnız DEBUG `-sk_bilgi` ulaşıyor · (b) OFFLINE 1. kademede "TAP AGAIN: SOURCE TRACE" yine yazıyor, 2. kademe yalnız OFFLINE + kod — vaat edilen iz yok | ✅ `karne/kaynak-izi/` EN+TR: `dokunus-0-durgun-*` · `dokunus-1-FKEZ4MKK-*` (kısa balon + TAP AGAIN / BİR DAHA DOKUN) · `dokunus-2-FKEZ4MKK-*` (VERIFIED/DOĞRULANDI · kaynak · belge · erişim · ölçüm iki dilli · iz kodu) · `dokunus-3-disari-kapandi-*` (2. kademeden sonra balon dışına dokunuş → kapandı) · 3. dokunuşla kapanış da denendi (TR, kare `dokunus-0-durgun-tr` o hâl) · OFFLINE (Debug `SK_API_BASE=http://127.0.0.1:3999`, kapalı port; 3100'e dokunulmadı): `dokunus-offline-1-FKEZ4MKK-en` · `dokunus-offline-2-FKEZ4MKK-en` · yan yana 10 kare `dokunus-yanyana-{0-durgun,1-ilk,2-ikinci,3-disari-kapandi}-{en,tr}` + `dokunus-yanyana-offline-{1,2}-en` · **ÖLÇÜLEMEDİ:** ⓘ KAYNAK İZİ bölümü gerçek dokunuşla (yukarıdaki (a)) · canlı satır ve UYUŞMUYOR çifti (Pro'da böyle kod yok) · OFFLINE TR (EN ile aynı yol, çekilmedi) · cihazın tüm ağı kapalıyken açılış (simülatörde ağ kesilemedi; OFFLINE = API adresi kapalı port) | (a) için ⓘ tetiği kodlu sayfalara bağlanana dek KAYNAK İZİ bölümü oyuncuya görünmez |
| **İki kusur kapandı** (orkestra "ilerle"; DERSLER KARAR 16 — SM: gizli değer bulunabilir olmalı `/Users/Shared/Masters/strategic-marketing/Live-Captions&Screens/Strategic Marketing/Live Call Recordings /POWER UP CALLS/POWER UP CALL ARCHIVE/POWER UP #602 - Today we kill a fear/02-ALTYAZI.md` 1980–2010 sn · tutulabilir söz `…/5 - Advanced Persuasion/Writing for Influence/Create "Effects" In the Mind Of Your Reader/LIVE BEGINNER CALL #13 - ESTABLISH TRUST AND AUTHORITY/00-ALTYAZI-en-BOLUMLU.txt`) · **(a) ⓘ yolu:** balonun 2. kademesi `HOW IT WORKS / NASIL ÇALIŞIR` satırı taşır: kodu SOURCE TRACE'inde tutan ⓘ sayfaları (ters arama `SKKaynakIziSayfalari.sayfalar(kod:)`, açık sayfa hariç — `skIzSayfasi`), dokununca balon kapanır, sayfa kökte açılır; sayfadaki kodlar yine balon açar ⇒ sayfa → kod → sayfa. Sayfalar pakette ⇒ OFFLINE'da da açılır. Alt sahnede (sheet) satır ÇİZİLMEZ: sayfa kökün kardeşidir, sheet'in arkasında kalırdı. Ölçülen kapsam **27/73** sayfa; kalan 46'nın her biri `tools/kaynak-izi/ulasilmaz.tsv`de gerekçeli (45'i değeri hiçbir Swift ekranında olmayan SK özellikleri: M1-C/M1-D/M2/M3/M4 · 1'i `terminal.markets`: kodu yalnız coin seçici sheet'inde). Yok olan özelliğin sayfasını bilerek açmadık (SM S9, oyuncuya vaat okutulmaz) · **(b) OFFLINE sözü:** 1. kademede "TAP AGAIN: SOURCE TRACE" yalnız kayıt elde ve kod kayıttayken; OFFLINE'da dürüst satır `OFFLINE · SOURCE TRACE WHEN CONNECTED` / `ÇEVRİMDIŞI · KAYNAK İZİ BAĞLANTI GELİNCE` (amber rozet); 2. dokunuş kaydı yeniden ister (`yukle()`), bağlantı geldiyse iz açılır. Yeni dizeler `sk.iz.offlineIpucu` · `sk.iz.a11y.bilgi` EN+TR; etiket `sk.bilgi.nasil` yeniden kullanıldı (aynı rol aynı söz) · **Nöbet** `kaynak_izi_guard` **Y8** (söz: koşul, OFFLINE dalı, yeniden isteme, iki dilde dize, vaat yok) · **Y9** (yol bağlı mı + ulaşılabilirlik HESAPLANIR, defterle birebir, `TABAN_ULASILAN = 27` yalnız yukarı) | `kaynak_izi_mutasyon.py` **35/35** (yeni M22–M34; M10 çapası `SKIzBalonu.kokSahnesi`) · `SK_SUNUCU_WORKTREE=Server-kaynak bash tools/nobetler.sh` → **✅ 347 NÖBET, KIRMIZI YOK** · Debug + Release (simülatör) `** BUILD SUCCEEDED **` · `strings_doctor --strict` çıkış 0 · **gerçek dokunuş kareleri** (`SK-kaynak`, panel `tap`, `-sk_iz` YOK; API 3100 = Server-kaynak, OFFLINE = ayrı Debug `SK_API_BASE=http://127.0.0.1:3999`; TR = `-app_language tr` açılış argümanı): `karne/kaynak-izi/yol-{1,2}-FKEZ4MKK-{en,tr}` · `yol-3-bilgi-terminal-side-en` ("Long or short"a dokunuş → sayfa, sonda SOURCE TRACE) · `yol-4-sayfa-ici-FKEZ4MKK-en` (sayfa içinden balon, açık sayfa listede yok) · `yol-5-sayfadan-sayfaya-terminal-feed-en` · `yol-offline-{1,2}-FKEZ4MKK-{en,tr}` · `yol-offline-3-bilgi-acildi-en` · taslakla yan yana 7 kare `yol-yanyana-*` (taslak yarısı bugünkü `taslak.html` render'ı) · **Taslakla fark:** taslakta ⓘ'ye bağ yok (yeni satır bizde) · taslak OFFLINE'da kaydı gömülü taşır, bizde kayıt Server'da (karar 4) → dürüst satır · 4 başlık akışta 2 satır (alt alta 176 pt uzatıyordu, karede ölçüldü, düzeltildi) | 46 sayfa ekranları Swift'e girip kodu bağlanınca düşer (Y9 bayat gerekçeyi kırmızı yakar) · **ÖLÇÜLMEDİ:** sheet içinden ⓘ (bilerek yok) · VoiceOver ile satır okuması · **Yan bulgu:** TR arayüzde sayfa başlıkları EN (ⓘ TR kataloğu bağlı değil — plan §0.6 ⏸ 1) · `terminal.side` "IN THIS GAME" metni "Opens in this browser" diyor (prototip dili; ⓘ doğruluk düzeltmesine) |

⚠ **Bilerek yapılmayan:** balonun kaydırması yok (en çok ~12 satır; iç içe dikey kap yasağı). Açık kod ayrı renge boyanmaz (rol kuralı: etiket soluk); hangi kodun açık olduğunu balonun oku söyler. Pozisyon/TP-SL/Long-Short yüzeyleri oturum ister — simülatörde oturum yoksa (bkz. tekrar basış ⚠) karede görünmez.

## 2026-09-25 · KABUK DİLİ → `sk` BİRLEŞİMİ (Reader KARARI "sk'ye birleştirme: olur", orkestra iletti)

| adım | ne yapıldı | kanıt |
|---|---|---|
| birleşim | `sk` @ `dbef3fcd` ← `sk-dil` @ `d808472b`, `--no-ff`. Birleştirme commit'i önce yan dal `sk-birlesim` (`sk`nin üstünde) üzerinde kuruldu: doğrudan `sk`ye yazma bu oturumda izin sınıflandırıcısınca reddedildi; `sk` bu commit'e hızlı ileri alınır (Reader adımı). Çakışma 2: `SKDunya.swift` — `sk`nin "Kendi tuşuna basınca ne olur (plan §0.3 · Reader KARARI 2026-09-23)" yorumu KALDI + `dilAnahtari(mod:)` KALDI, eski "2026-09-21 · h.49" yorumu gitti · `DURUM.md` — iki başlık birlikte, yenisi üstte | Tekrar basış kodu yerinde: `tepeYenile`/`coinDongusu` `SKDunya.swift:105,121-122`, `SKKokKabuk.swift:341-360`; `dbef3fcd`e göre `dd567c67`/`6be7da7d` dosyalarındaki fark yalnız dil bağlaması (3 dosya, 19+/2−) · `strings_doctor --strict` 0, EN = TR 3245 · Debug + Release `** BUILD SUCCEEDED **` · kareler `karne/dil/birlesik-*`: TR üst çubuk **REHBER**, ray YOLLAR · USTALIK DERSİ, çekmece **STREAK & GÖREVLER** · **DAVET & HEDİYE**; EN GUIDE · PATHS · Fun…Pro aynı, bekleyen dünya **SEALED** (Reader kararıyla değişen tek İngilizce yazı) · pre-push aşağıdaki push'ta |

## 2026-09-24 · KABUK DİLİ PARTİSİ — TASLAK → BAĞLANDI (dal `sk-dil`, worktree `../IOS-dil`; `sk`ye birleşti 2026-09-25)

> Kaynak: plan §0.6 ⏸ kalem 2 · denetim M1-B #3 #4 #5 #6. Kapsam: yalnız `Localization/{en,tr}.lproj/Localizable.strings` + `SK/Bilgi/icerik/kabuk.icerik.tr.json`. Swift'e dokunulmadı.

| adım | ne yapıldı | kanıt |
|---|---|---|
| 1 · `.strings` EN+TR | **36 `sk.*` satırı** iki tabloya: B2 üst çubuk (menu · me · guide · day · notifications · chat · gold · H2O) · çekmece başlığı · ray `Mode` · **dünya adları** `sk.sekme.{fun,ranked,train,keyboard,signal,pro}` · B3 ⓘ (`sk.bilgi.*` 11) · B4 (`sk.kabuk.*` 4 + `sk.kabuk.kart.*` 5). EN değer = koddaki varsayılanın aynısı. [K] çevrilmez: dünya adları · gold · H2O · SATOSHI'S KEYBOARD · CLASSIC. İyelik: *Classic'te · Mod'dan · 2.0'da*. **29 anahtar koddaki çağrıyla birebir; 7'sinin çağrısı YOK** (`sk.bar.guide` + 6 `sk.sekme.*`, denetim #5 #6 — Swift bağlaması sonraki tur; ad önerisi denetimden) | `strings_doctor --strict` çıkış 0: C1 C2 C6 C7 = 0 · C5 = 0 (EN 3065 = TR 3065) · **C3 36 → 43, fark tam bu 7 anahtar** (bilgilendirici sınıf) · çevirisiz_kopya 28 = taban · kanonik_ad · kısa_yuva · biçim paritesi yeşil · pre-push **✅ 346 NÖBET, KIRMIZI YOK** |
| 1b · D1 vaat dili | İlk push kancada **kırmızı**: `doktrin_sesi_guard` D1 — `sk.pending.title` "NOT OPEN YET" · `sk.rail.pending` "Not open yet" · `sk.cekmece.bekliyor` TR "YAKINDA" tarihsiz açılış vaadi (kanon *Sealed / Mühürlü*). **Üçü partiden çıkarıldı**, tabloda gerekçeli not. ⚠ Aynı metin koddaki varsayılan olarak ekranda; nöbet Swift varsayılanını taramıyor (yan bulgu) | `doktrin_sesi_guard` D1 3 → 0 · push geçti (`sk-dil` origin'de) |
| 2 · ⓘ Türkçesi | `SK/Bilgi/icerik-tr/kabuk.icerik.tr.json`: 4 sayfa (`pill.mid` · `pill.kb` · `pill.sig` · `pro.market`), `durum: pending`, TR kataloğun biçimi (5 alan, `kararRef` yok). **Yer değişti (Reader 2026-09-24, "yan klasör"):** istenen yol `icerik/` idi ama `tools/sk-bilgi/ayna.py` orada manifestte olmayan her `kabuk.*.json`u reddediyor; `icerik-tr/` Server'ın `info` / `info-tr` düzeninin aynası, ayna ve Swift'e dokunmaz. Pakete girer ama **etkisiz**: `SKBilgiKatalog` yalnız `AYNA.json`daki dosyaları okur; okunması bağlama turunun işi | `sk_tr_parite_guard` (Server) yasaları kabuk çiftine uygulandı (scratchpad kopya, yalnız yol değişti): **4/4 sayfa · 29 dize · sığma aşan 0**; mutasyon 2/2 kırmızı (satır düşürüldü → P1 · `BTC` çevrildi → P2) · Server nöbeti kendi kataloğunda 191/191 yeşil · `icerik/` yolunda `ayna.py` **🔴 "yerli dosya manifeste YAZILMAMIŞ"** → `icerik-tr/` yolunda **✅ ayna taze: 34 + 1 · 195 sayfa** · Debug (simülatör) `** BUILD SUCCEEDED **`, `.app` kökünde `kabuk.icerik.tr.json` var |

| 3 · orkestra düzeltmeleri (2026-09-24 akşam) | **Sealed / Mühürlü** (Reader KARARI): `sk.pending.title` · `sk.rail.pending` · `sk.cekmece.bekliyor` geri girdi (EN SEALED/Sealed · TR MÜHÜRLÜ/Mühürlü). **Dinamik anahtarlar** koddaki kuruluşla birebir: `sk.pil.*` 11 · `sk.cip.*` 56 · `sk.cekmece.*` 92 · `sk.bolum.*` 16 (`MORE · SK` → DİĞER · SK dahil) = 175. **Bilerek yok (4):** `sk.cekmece.streak.&.quests` · `sk.cekmece.invite.&.gift` (slug `&`ı bırakıyor, geçersiz anahtar; slug düzeltmesi bağlama turunda, Reader) · `sk.cip.forge` · `sk.cekmece.forge` (`quantum_reforge_adi_guard` "Forge"u eski mekanik adı sayıyor; SK Forge ayrı mı = h.29). **Ayarlar › Mode:** `Settings.swift:127` `title: "sk.kabuk.baslik"` (tek satır, Reader izni; düz "Mode" anahtarı C4 cırcırını kırardı). ⓘ TR'de terim **pil / piyasa pili**. `sk.bar.me` TR önerisi **Profil**. Ad değerleri (dünya, mod, oyun, ekran adı) İngilizce = **ÖNERİ** | `strings_doctor --strict` 0 · **EN = TR 3243** · C3 36 → 110 (7 bağlanmamış + 67 canlı `sk.pil.`/`sk.cip.` — önekleri doktorun 8 karakter alt sınırının altında, yanlış "ölü") · doktrin D1 0 · kabuk parite 4/4 · pre-push **✅ 346 NÖBET** (ilk deneme `quantum_reforge_adi_guard` kırmızı → FORGE çıkarıldı) · Debug `** BUILD SUCCEEDED **` (kendi simülatörü `SK-dil`) |
| 4 · TR kareleri (`karne/dil/`, gitignore'lu) | `-app_language tr` ile | ✅ `tr-ustbar-ray-fun` · `tr-train-lessons`: çipler TR (MANİPÜLASYON, ETKİNLİKLER, YOLLAR, USTALIK DERSİ, REHBERLER, İLERLEME), bekleyen dünya **MÜHÜRLÜ** · ✅ `tr-kart`: 2.0'DA YENİ · "Satoshi's Keyboard geldi" · CLASSIC'TE KAL / DENE tek satırda · ✅ `tr-ayarlar-mode`: başlık **MOD**, yakalar CLASSIC / SATOSHI'S KEYBOARD (açıklama satırı disclaimer perdesi altında kaldı). ⚠ **Ölçülemedi:** çekmece (`-sk_cekmece` iOS 27'de açmıyor, bilinen) ve ⓘ (`-sk_bilgi` sayfayı açmadı) — ikisi dokunuş istiyor, simülatör dokunma izni Reader'dan yanıt almadı. Üst çubukta GUIDE ve alt navigatör adları İngilizce: Swift bağlaması yok (beklenen). Yan bulgu: Ayarlar'daki TR disclaimer hâlâ **"Yalnızca Simülasyon"** diyor (§0.3 canlı dil: "Live Data · Virtual $") — kapsam dışı |
| 5 · Reader kararları + dokunuşlu kareler (2026-09-24) | **KARAR:** `sk.bar.me` TR = **Profil** · dünya, mod ve oyun adları **İngilizce kalır** (öneri değil artık). Tabloda değişiklik gerekmedi (değerler zaten böyleydi). Simülatör dokunma izni Reader'dan geldi | ✅ `tr-bilgi-pill-mid`: ⓘ çerçevesi TR (NEDİR · NASIL ÇALIŞIR · BU OYUNDA · DENGELER · CANLI DEĞERLER · SEÇİLİ · BU RAYDAKİ DURAKLAR · AÇIK OLANLAR · TAMAM), **gövde İngilizce** — TR sayfa (`icerik-tr/`) bağlama turuna kadar okunmuyor, beklenen · ✅ `tr-cekmece-1/2/3`: MOD anahtarı, dünya bölümleri, MÜHÜRLÜ rozetleri, DİĞER · SK, PROFİL · HESAP, GÖRÜNÜM · AYARLAR; en uzun satırlar (KANIT KOZMETİKLERİ, TOKEN LANSMANI, USTALIK DERSİ) tek satırda, MÜHÜRLÜ rozeti ile çakışma yok · `STREAK & QUESTS` / `INVITE & GIFT` İngilizce (bilerek dışarıda, `&` slug) · ölçülmedi: `BASINCA SIRADAKİ` (Pro piyasa pilinde görünür, açılmadı) |
| 6 · BAĞLAMA TURU (Reader 2026-09-25: "tablo olur, bağlama turuna geç") | (a) `SKUstBar` GUIDE → `AppLocale.t("sk.bar.guide")` · (b) `SKDunya.dilAnahtari(mod:)` = `sk.sekme.<ad>`, `SKKokKabuk` sekme adı onu okur (değer iki dilde aynı, KARAR) · (c) `SKDilAnahtari.slug` parça başına yalnız ASCII harf/rakam/`_` bırakır → `streak.quests` · `invite.gift` (TR: STREAK & GÖREVLER · DAVET & HEDİYE); öteki her anahtar AYNI kaldı (Python eşleniği ile tabloya karşı ölçüldü: tabloda olmayan 0) · (d) `SKBilgiKatalog.sayfa` TR'de `icerik-tr/kabuk.icerik.tr.json`u okur (manifest dışı, gerekçe kodda); **aynalı 34 dosyanın TR'si BAĞLANMADI** (§0.6 ⏸ 1, ayrı onay) · TR dosyası `durum: onayli` | `strings_doctor --strict` 0 · EN = TR 3245 · C3 110 → **103** (GUIDE + 6 sekme artık kodda) · ayna taze · Debug `** BUILD SUCCEEDED **` · kareler (`karne/dil/bag-*`): üst çubuk **REHBER** · ⓘ `pill.mid` ve `pro.market` gövdesi Türkçe (piyasa pili, **BASINCA SIRADAKİ** tek satırda) · çekmece STREAK & GÖREVLER / DAVET & HEDİYE MÜHÜRLÜ ile çakışmasız · **EN karesi değişmedi** (GUIDE, Fun…Pro) · pre-push aşağıda. Yan bulgu (kapsam dışı, M1-E): Pro kartında hâlâ **SIMULATED** rozeti (§0.3 canlı dil: IN-GAME / VIRTUAL $) |
⚠ **Kritik ölçüm — "yalnız metin" değil** *(tarihçe; 2026-09-25 bağlama turu Reader onayıyla yapıldı, `sk`ye birleşme hâlâ Reader'da)*: 29 anahtarın Swift çağrısı ZATEN var (`AppLocale.t(key, value:)`), yani bu satırlar tabloya girdiği an **dil bağlanmış olur**: Türkçe cihazda SK kabuğu Türkçe basar. Bu dal `sk`ye birleşince bağlama gerçekleşir; Swift değişikliği gerekmez. Birleşme = Reader'ın dil onayı.
⚠ **Ölçülmedi:** simülatörde TR karesi (bu tur yalnız metin); TR dizelerinin tek satır sözleşmesine sığması (`CLASSIC'TE KAL`, `BU RAYDAKİ DURAKLAR`, `HENÜZ…`) ekranda görülmedi.

## 2026-09-24 · ALT NAVİGATÖR · TEKRAR BASIŞ = TEPEYE + YENİLE (dal `sk`) — KAPANDI

> Reader KARARI 2026-09-23 (telefonda 2.0 (2001) denedikten sonra; plan §0.3 "Alt navigatör"): alt navigatörün **hiçbir tuşu çekmece açmaz**. Bulunduğun dünyanın tuşuna tekrar basış = sayfa tepeye + yenile; Pro'da ek olarak coin döngüsü BTC→ETH→SOL (Pro bugünkü hâliyle). Çekmece üst çubuktan.

| adım | ne yapıldı | kanıt |
|---|---|---|
| 1 · kod | `SKKendiTusu`: `cekmece` vakası **söküldü** → `tepeYenile` · `coinDongusu`. `SKKokKabuk.kendiTusu`: itilmiş ekran → `popToRoot` (değişmedi); kökte Pro = `proScrollToTopCounter` + `proCoinCycleCounter` (değişmedi); öteki dört dünya = o dünyanın `tekrarBasis` sayacı +1 → `.environment(\.skTekrarBasis)` ile yalnız o dünyanın yığınına iner. Dinleyenler: `SKUstBarKoprusu` (cüzdan zorla · zil · seri) ve `Signal` (yalnız gömülü DEĞİLKEN: `ScrollViewReader` → tepe çapası + `refreshView`). Classic değeri hiç yazmaz ⇒ varsayılan 0, `onChange` koşmaz. DEBUG-only ölçüm satırı `[skTekrarBasis]` (Release'te 0) | `MainTabView.swift` · `SKKabukDurumu` · `SKKabukSecimi` diff **0 satır**; varsayılan `.classic` yerinde |
| 2 · nöbet | `sk_kabuk_sozlesme_guard`: Y3 (tablo `tepeYenile`; enum vakaları yalnız `[tepeYenile, coinDongusu]`) · **Y4** yeni (`SKKokKabuk.kendiTusu` gövdesinde `cekmece` YOK · sayaç artışı · `popToRoot` · Pro döngüsü · sayaç yığına iniyor) · **Y5** yeni (kök `skCekmeceAc`i yayınlıyor + `SKUstBar` düğmesi çağırıyor — çekmece üst çubuktan açılır, eksiltme yok). Nöbet sayısı değişmedi (346) | `sk_kabuk_sozlesme_mutasyon.py` **12/12** kırmızı (yeni 7: M4 ötekilerde yine çekmece · M6 enum'a `cekmece` döndü · **M7 tekrar basış çekmece açar** · **M8 sayaçla BİRLİKTE çekmece açar** · M9 sayaç yığına inmiyor · M10 Pro döngüsü düştü · M11 kök açıcıyı yayınlamıyor · M12 üst çubuk düğmesi söküldü); kaynak baytça geri (md5) · `bash tools/nobetler.sh` → **✅ 346 NÖBET, KIRMIZI YOK (346 · 346 · 346 = 346)** · Debug + Release (simülatör) `** BUILD SUCCEEDED **` |
| 3 · simülatör (iPhone 18 Pro · iOS 27.0, gerçek dokunuş) | Beş dünyada tekrar basış; kareler `karne/tekrar-basis/` | **Signal:** aşağı kaydırıldı (`signal-1-once-asagida.png`) → tuş → tepede (`signal-2-sonra-tepede.png`), konsol: `dunya=signal kademe=tepeYenile sayac=1` · `ustBar: … tazelendi` · `signal: tepeye + refreshView` · **Fun** (`fun-sonra-cekmece-yok.png`) · **Keyboard** (`keyboard-…`) · **Train·Dōjō** (`train-dojo-…`): çekmece açılmadı, konsolda sayaç + üst çubuk tazeleme · **birinci kademe:** Train'de LFA Hub itildi (`train-3-itilmis-hub.png`) → tuş → köke döndü, ölçüm satırı basılmadı (`train-4-koke-dondu.png`) · **Pro:** BTC → ETH → SOL, tuş rengi coin'e döndü (`pro-1-once.png` · `pro-2-sonra-eth.png` · `pro-3-sonra-sol.png`) · **çekmece üst çubuktan açıldı** (`cekmece-ust-cubuktan-acik.png`) · **Classic** açıldı, LFA \| Activity \| Pro (`classic-acilis.png`) |
| 4 · nöbet körlüğü (orkestra denetimi 2026-09-24, `DENETIM-DORT-TESLIMAT-2026-09-24.md` A) | İlk Y4/Y5 metin arıyordu: denetçinin 15 bozmasının **14'ü yeşil** geçti (çekmeceyi başka adlı yardımcıyla / setter'dan / üst çubuğun sayaç dinleyicisinden açmak, ☰ `.disabled`, `SKCekmece` sökülmesi, Pro ternary ters, Pro sayaçları yanlış dalda, BTC→SOL→ETH, dinleyici boşaltma, `if false`, sabit 0 sayaç). Yeniden yazıldı, **yapı karşılaştırır**: Y4a setter dalı birebir `kendiTusu(yeni); return` + tek çağrı · Y4b `kendiTusu(_:)` gövdesi kilitli gövdeyle birebir · Y4c tablo birebir · Y4d `CryptoView` döngüsü `["BTC","ETH","SOL"]` + `(idx + 1)` + `"top"` çapası · Y4e sayaç o dünyanın yığınına · Y5a `cekmeceAcik` yalnız izinli beş yerde (fazlası ya da eksiği kırmızı) · Y5b `skCekmeceAc` tüm Swift'te tam üç yerde, ☰ düğmesi `.disabled`/`.allowsHitTesting(false)`/`.hidden()` taşımaz · **Y6** yeni: sayaç → üst çubuk köprüsü (üç tazeleme, köprü takılı) ve → `Signal` (okur, çapa, `scrollTo` + `refreshView`); bu dosyalarda `if false`/`false &&` yok. Yan iş (yalnız yorum): `SKKokKabuk` iki yorumu koda uyduruldu (gold zorlanmaz · ölçüm satırı çekmece durumu basmaz). Rapor düzeltmesi: kareler **12**, 10 değil | `sk_kabuk_sozlesme_mutasyon.py` **35/35** kırmızı (eski 12 + denetçinin 15'i B1–B4 · X1–X11 + 8 yeni: geri yön · `.toggle()` · `.allowsHitTesting(false)` · Signal yenilemez / kaymaz / okumaz · köprü söküldü · hep Signal'in sayacı); beş kaynak md5 geri · denetçinin `bypass.py`'si canlı ağaçta **4/4 KIRMIZI** · **346 nöbet kırmızısız** · Debug + Release `** BUILD SUCCEEDED **`. ⚠ Nöbet kaynak yapısını ölçer; çalışan uygulamayı değil (o, adım 3'ün kareleri) |
| 5 · TESTFLIGHT 2.0 (2002) · 2026-09-24 · **YÜKLENDİ** | Reader sohbette **"yükle"** dedi. Yerel sunucu kapalıydı, Reader'ın Terminal panelinde açıldı (`HOST=0.0.0.0 npm run dev`); `http://192.168.1.104:3000` → 200. Koşu: `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2002 bash scripts/testflight.sh` @ `77ab8226` | ✅ 0/1 API kapısı (özel ağ) · entitlements 2/2 · `aps-environment=production` · ✅ dil kapısı · ✅ **346 nöbet** · `CURRENT_PROJECT_VERSION` 2001 → 2002 (pbxproj'ta yalnız bu iki satır) · ✅ `ARCHIVE SUCCEEDED` · ✅ arşivin `SKAPIBase=http://192.168.1.104:3000` · ✅ `Upload succeeded` / `EXPORT SUCCEEDED` · ASC: "Uploaded package is processing". ⚠ **Ölçülmedi:** "Ready to Test" (ASC API anahtarı yok; Reader App Store Connect'ten bakar). Telefon aynı Wi-Fi'da ve Mac açıkken çalışır; IP değişirse OFFLINE açılır |
| 6 · ÇİFT İSTEK + FREN (Reader "olur", 2026-09-24) | **Çift istek:** Signal'de tek tekrar basış hem üst çubuktan hem `Signal.refreshView`dan `fetchSignalProgress()` çağırıyordu (cüzdan 300 ms debounce ile zaten teke iniyordu). `refreshView(ustBarTazeler:)` doğdu: tekrar basışta cüzdan ve `/intel/progress` YALNIZ üst çubuktan; aşağı çekip yenileme (Classic + SK) `refreshView()` ile birebir aynı. **Fren:** `tepeYenile` dalında aynı dünyaya 0,5 sn içinde gelen ikinci basış yutulur (sayaç, haptik, istek yok); Pro'nun coin döngüsü ve birinci kademe (popToRoot) frenlenmez. Saf karar `SKKokKabuk.frenGecer`. Pro üst çubuğuna dokunulmadı (Reader). DEBUG-only `-sk_tekrar_probe`: sekme bağlamasının gerçek `set`ini +2,0 / +2,15 / +2,3 / +3,5 sn'de çağırır (`-sk_yol` emsali; simülatör aracının iki dokunuşu 0,5 sn'den seyrek — üç gerçek dokunuşun üçü de geçti, ölçüldü). Nöbet: Y4b kilitli gövde freni içerir · **Y4f** yeni (0,5 sn + karar birebir) · Y6 çift istek yasağı + `refreshView` koşulu + aşağı çekme tam kalır | Probe koşusu: `sayac=1` (geçti) → `sayac=1 FRENLENDİ` ×2 → `sayac=2` (geçti); geçen iki basışın her birinde `ustBar … tazelendi` bir kez + `signal: tepeye + refreshView(ustBarTazeler)` · `sk_kabuk_sozlesme_mutasyon.py` **44/44** (yeni 9: fren söküldü · 0 sn · hep geçer · ters · son basış kaydedilmez · Signal tam `refreshView` · seri koşulsuz · Signal seriyi doğrudan ister · aşağı çekme üst çubuk kipine düştü) · kaynaklar md5 geri · denetçi `bypass.py` 4/4 KIRMIZI · **346 nöbet kırmızısız** · Debug + Release `** BUILD SUCCEEDED **` · Release ikilisinde `skTekrarBasis]`/`sk_tekrar_probe` **0**. ⚠ **Ölçülmedi:** ağda gerçekten tek `/intel/progress` gittiği — simülatörde oturum yok, istek ağa çıkmıyor; ölçülen çağrı yolu (nöbet + konsol) |
| 7 · TESTFLIGHT 2.0 (2003) · 2026-09-24 · **HAZIR, YÜKLENMEDİ** | Reader "2003'ü hazırla" dedi; yükleme onayı yok ⇒ `CHW_UPLOAD=0`. Koşu: `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2003 CHW_UPLOAD=0 bash scripts/testflight.sh` @ `6be7da7d` | ✅ API kapısı (özel ağ) · ✅ dil kapısı · ✅ **346 nöbet** · `CURRENT_PROJECT_VERSION` 2002 → 2003 (pbxproj'ta yalnız bu iki satır) · ✅ `ARCHIVE SUCCEEDED` · ✅ `SKAPIBase=http://192.168.1.104:3000` · ✅ `EXPORT SUCCEEDED` · .ipa: `~/Library/Developer/Xcode/DerivedData/chw-tf/out-2003/CryptoHighway.ipa`. Yükleme: Reader "yükle" derse `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2003 bash scripts/testflight.sh` |
| 7a · düzeltme · günlükte ev dizini | 2003'ün `export` günlüğü (`CHW_UPLOAD=0` kipi) `Exported … to: /Users/<ad>/…` satırı taşıyordu ve `78cd546a` ile push'landı: commit öncesi ad taraması 1 eşleşme verdi ama zincir durmadı — **benim hatam**. Düzeltme: günlükte yol `~` oldu; `testflight.sh` artık günlüğü yazdıktan sonra `$HOME`u `~` yapar (yükleme kipindeki günlük bu satırı basmıyordu, 2001/2002 temiz). Geçmiş yeniden yazılmadı (force-push yok): satır `78cd546a`da kalıyor. Ayrıca ilk push denemesi kancada reddedildi, aynı içerikle ikinci deneme geçti; ilk reddin sebebi kaydedilmedi — **ölçülemedi** | yeni günlükte ad taraması 0 · `bash -n scripts/testflight.sh` temiz · `api-kapisi-sinavi.sh` **51/51** |
| 8 · TESTFLIGHT 2.0 (2003) · 2026-09-25 · **YÜKLENDİ** | Reader sohbette **"yükle"** dedi. Koşu: `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2003 bash scripts/testflight.sh` @ `d3f928c4` (içerik: tekrar basış + fren + tek istek) | ✅ API kapısı · ✅ dil kapısı · ✅ **346 nöbet** · ✅ `ARCHIVE SUCCEEDED` · ✅ `SKAPIBase=http://192.168.1.104:3000` · ✅ `Upload succeeded` / `EXPORT SUCCEEDED` · ASC: "Uploaded package is processing" · pbxproj değişmedi (2003 zaten projede) · günlükte ad taraması 0. ⚠ **Ölçülmedi:** "Ready to Test" (ASC API anahtarı yok) |
| 9 · TESTFLIGHT 2.0 (2004) · 2026-09-25 · **YÜKLENDİ** | Reader "iyi tamam" (orkestra önerisi "yükle 2004"). Sebep: Mac'in Wi-Fi adresi 192.168.1.104 → **192.168.1.101** oldu, .104 başka cihazda ⇒ 2001–2003 OFFLINE açılır. Koşu (orkestra): `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2004 bash scripts/testflight.sh` @ `9f124fbb` (içerik: 2003 + TR kabuk dili birleşimi `e3a7f917`). Sunucu macOS Terminal'de (`HOST=0.0.0.0 npm run dev`) | ✅ **346 nöbet** · ✅ `ARCHIVE SUCCEEDED` · ✅ `SKAPIBase=http://192.168.1.101:3000` · ✅ `Upload succeeded` / `EXPORT SUCCEEDED` · `CURRENT_PROJECT_VERSION` 2003 → 2004. ⚠ Kalıcı çare yok: adres yine değişirse OFFLINE (orkestra: uygulama sunucuyu yerel ağda kendisi bulsun, makine adı ikiliye girmeden — M1-C sonrası) |
| 10 · TESTFLIGHT 2.0 (2005) · 2026-09-25 · **YÜKLENDİ** | Reader "sen yapabilirsin, onaylıyorum". İçerik: 2004 + kaynak izi (`0b7b651b`) + SK chrome (Instagram kaydına göre: üst çubuk içerikle kayar, alt kapsül %84 küçülür, koyu kimlikli sekme çubuğu; `c26b9fa6`). Amaç: 120 Hz kapısının cihaz yarısı + chrome ve kaynak izinin telefonda denenmesi. Koşu (orkestra): `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2005 bash scripts/testflight.sh` @ `c26b9fa6`. Sunucu: Claude terminal sekmesi, `BINANCE_WS_ENABLED=true HOST=0.0.0.0 npm run dev` | ✅ **348 nöbet** · ✅ `ARCHIVE SUCCEEDED` · ✅ `SKAPIBase=http://192.168.1.101:3000` · ✅ `Upload succeeded` / `EXPORT SUCCEEDED` · `CURRENT_PROJECT_VERSION` 2004 → 2005. Cihazda ölçülecek: 120 Hz (min fps ≥ 110, hitch ≤ 5 ms/s) |
| 9 · TELEFON DENEMESİ · 2.0 (2003) · 2026-09-25 | Reader telefonda denedi (orkestra iletti), kendi cümlesi: *"evet istenilen gibi yukari cikiyor yukaridaysa sayfayi yeniliyor."* | ✅ tekrar basış = tepeye çıkış + tepedeyken yenileme **Reader onayı** · hızlı basış freni: **Reader ayrıca belirtmedi** (kanıtı yalnız simülatör probu, adım 6) |

⚠ **Ölçülmedi:** yenilemenin AĞ sonucu. Simülatörde oturum açık kullanıcı yok (`NSURLErrorDomain -1013`, "You need to be signed in"); istekler ağa çıkmadan düşüyor. Ölçülen: tazeleme çağrılarının koştuğu (konsol). Sonuç telefonda (TestFlight 2002) görülür.
⚠ **Kapsam, yazılı:** Fun · Keyboard · Train·Lessons · Signal·SK·AI kökleri bugün "NOT OPEN YET" kartı; Train·Dōjō kökü LFA oyun ekranı — ikisi de kaydırılmaz, "tepe" zaten tepedir; o köklerde yenilenen şey üst çubuktur. Kendi kökleri doğunca (M1-D…) aynı `skTekrarBasis` değerini dinlerler.
⚠ **Gözlem (değişmedi, Classic'in aynısı):** Pro'nun "tepe"si `CryptoView`in `"top"` çapası; çapa grafik kartında, yani coin başlık satırı kaydırmanın üstünde kalıyor (`pro-2-sonra-eth.png`). Pro "bugünkü hâliyle kalır" kararı gereği dokunulmadı.
⚠ **Gözlem (M1-E'ye):** Pro fiyat kartında hâlâ **SIMULATED** rozeti var — §0.3 canlı dil ("SIMULATED ailesi bitti" → VIRTUAL $ / IN-GAME) ihlali; bu turun kapsamı dışında.
⚠ **Orkestra ölçümüne düzeltme:** "Classic zaten böyle" tam doğru değil. Classic'te kökteyken tekrar basış: Terminal → BUY/SELL, LFA → Activity itilir, Pro → tepe + coin. Genel bir "tepeye + yenile" sinyali Classic'te yok (yalnız Pro'nun sayaçları). Karar yalnız SK'yi bağladığı için Classic'e dokunulmadı.

## 2026-09-23 · M1-B BİRLEŞİM + TESTFLIGHT KAPISI (dal `sk`) — KAPANDI; ilk 2.0 TestFlight (2001) YÜKLENDİ (adım 5)

> Reader kararı 2026-09-23: `sk-duzelt` → `sk` birleşir. Aşağıdaki iki başlık (NÖBET HİJYENİ · KÖK) birleşimle aynı dosyaya girdi; ikisi de olduğu gibi, satır silinmedi.

| adım | ne yapıldı | kanıt |
|---|---|---|
| 1 · BİRLEŞİM | `sk` @ `3dc8ea5d` ← `sk-duzelt` @ `245e368e`, `--no-ff`. Tek çakışma `DURUM.md`: önce sk "NÖBET HİJYENİ", sonra sk-duzelt "KÖK". Aynı commit'te `NOBET_TABANI` 340 → **345**. `sk-duzelt` dalı ve `../IOS-duzelt` worktree'si **silinmedi** (Reader'da) | satır sayımı: iki tarafın her satırı birleşimde; "eksik" görünen 6 satır base satırı, sk tarafı onları yerinde düzeltmişti (notlu) · `bash tools/nobetler.sh` → **✅ 345 NÖBET, KIRMIZI YOK (keşfedilen 345 · bağımsız sayım 345 · .kod 345 = koşan 345)** · Debug + Release (simülatör) `** BUILD SUCCEEDED **` |
| 2 · #1 KALINTISI · TestFlight kapısı | **Kodda üretim adresi yok:** `APIConfig.baseURL` (Release `#else` → üretim, Debug → localhost yedeği) yerine `APIConfig.adres: URL?` — adres yoksa `nil` ⇒ hiçbir istek ağa çıkmaz, gerçek çevrimdışının hatasıyla düşer (`APIClient.send` · iki telemetri kuyrukta tutar · soket kurulmaz · bağlantı yoklaması `false`). Xcode Organizer arşivi artık üretime bağlanamaz: OFFLINE açılır. **Kapı izin listesi:** yalnız `http://<10/8 · 172.16/12 · 192.168/16>[:port][/]`, ondalık sekizli (baştaki sıfırsız), yol/sorgu/parça/kullanıcı yok, küçük harf şema, `NSLocalNetworkUsageDescription` şart; `SK_YAYIN_HAZIRLIGI=1` (M9) düz https'i geçirir, boşu asla. Yeni nöbet `api_uretim_adresi_guard` (Y1 APIConfig'te adres dizgesi yok · Y2 `adres` `URL?` ve `nil` yolu · Y3 Swift'te `api.cryptohighway.app`/`56.228.79.197`/`*.cryptohighway.app` alt alanı yok — istisna: alt alansız site kökü paylaşım bağlantısı · Y4 pbxproj `SK_API_BASE` ∈ {boş, localhost}, plist `$(SK_API_BASE)`) → `NOBET_TABANI` 345 → **346**. `TESTFLIGHT.md` + `IOS/CLAUDE.md` güncellendi | `bash scripts/api-kapisi-sinavi.sh` → **51/51** (35 REDDEDER mutasyonu: sondaki nokta · büyük harf · `?x=1` · `#x` · ham üretim IP'si · başka alt alan · localhost · loopback · `.local` · `@` · `010.` · tek sayı IP · 172.15/172.32 …; 6 GEÇER; 4 M9; plist; `yerel-api-adresi.sh` çıktısı; testflight.sh uçtan uca 2 kez kırmızı + pbxproj değişmedi) · **aynı sınav eski kara liste kapıyla: 27 hata** (delikler gerçekti) · `api_uretim_adresi_mutasyon.py` **10/10** (9 kırmızı + yorum yeşil) · nöbet `f7a23943`'ün APIClient'ında **4 ihlalle kırmızı** · Release ikilisinde `api.cryptohighway.app`/`56.228.79` dizgesi **0** · Release simülatörde adressiz açıldı, çökmedi (`karne/testflight-kapisi/release-adressiz.png`) · **346 nöbet kırmızısız** · Debug + Release `** BUILD SUCCEEDED **`. ⚠ **Ölçülmedi:** adressiz derlemede her ekranın OFFLINE hâli tek tek (yalnız açılış karesi alındı); gerçek arşiv + imza yolu uçtan uca |
| 3 · #21 KALINTISI · 24. host + coachmark | **Eksik olan bulundu:** Classic'in tören/overlay listesi 22 bağımsız host + `DisclaimerModal` + **`CoachmarkOverlayView`** = 24; SK'de olmayan 24.'sü coachmark overlay'iydi (yazılı istisnaydı). **İstisnanın gerekçesi ölçümle çürüdü:** çapalar "Classic kabuğun öğeleri" değil, iki kabuğun da barındırdığı CH ekranlarında (ActivityView · CryptoView · LFAPlayView · Wallet · Forge…) ve turu o ekranlar `startIfNeeded` ile açıyor. SK'de overlay yokken tur **görünmeden** başlıyor, kapatılamıyor, `CelebrationExclusion.coachmarkActive` oturum boyu `true` ⇒ `quietForAutoPresent` `false` ⇒ ona bakan her tören (IdentityReveal · SetCompletion · DoctrineInvestiture · DailyReturn · FounderPeak · DojoReturn · OrderContribution · StreakGuard · ReviewPrompt …) **SUSUYORDU**. **Takıldı:** `SKKokKatmani`ye `SKCoachmarkKoprusu` (Classic `private CoachmarkBridge`ın ikizi: yalnız asenkron çapa akışı, `onPreferenceChange` → `updateAnchorFrames`) + koşulsuz `.overlay { CoachmarkOverlayView() }`, Classic'teki yerinde (disclaimer'ın üstü, Omegatsu sonucunun altı). Classic'in iki kök tetiği (sekmeye 2. dokunuş `.secondTap`, streak rozeti `.chainBadge`) Classic çubuğunun öğeleri — SK'ye taşınmadı. Nöbet: istisna 4 → **2**, IKIZ `CoachmarkBridge → SKCoachmarkKoprusu`, yeni **K4g** (overlay koşulsuz + çapa akışı). DEBUG probe `-sk_kok_probe coachmark` (Release'te 0) | **Önce** (`-kabukProbe -sk_kabuk sk -sk_kok_probe coachmark`): Activity itildi → +3 sn ve +12 sn `coachmarkActive=true`, **karede tur YOK** (`karne/testflight-kapisi/21-once-sk-tur-gorunmez.png`); Classic'te aynı tur ekranda "1/3" (`21-classic-tur.png`) · **Sonra:** SK'de tur görünür, alt çubuk SK'nin (`21-sonra-sk-tur-gorunur.png`); "Atla" → +30 sn `coachmarkActive=false quietForAutoPresent=true`, karede tur yok (`21-sonra-sk-tur-kapandi.png`) · `sk_kok_katmani_mutasyon.py` **10/10** (yeni M8 overlay düştü · M9 overlay `if false`'a saklandı · M10 çapa akışı kesildi → hepsi kırmızı) · **346 nöbet kırmızısız** · Debug + Release `** BUILD SUCCEEDED **` · Release ikilisinde `skKokProbe` 0. ⚠ **Ölçülmedi:** Pro dünyasının kendi turu (`.pro`) — CryptoView turu yalnız Barbell açıkken başlatır, Barbell sunucudan gelir, sunucu kapalıydı; mekanizma aynı (aynı `startIfNeeded`, aynı overlay) |
| 4 · İLK 2.0 TESTFLIGHT · 2026-09-23 · **ARŞİVDE DURDU** | Orkestra Reader'ın "yükle" kararını iletti; bu oturumda sohbetten onay gelmediği için önce **yüklemesiz** koşuldu: `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2001 CHW_UPLOAD=0 bash scripts/testflight.sh`. Yükleme YAPILMADI, build numarası yanmadı. `sk-duzelt`/`IOS-duzelt` SİLİNMEDİ (Reader'ın sohbette onayı bekleniyor) | ✅ 0/1 API kapısı: özel ağ adresi izin listesinde · entitlements 2/2 · kimlik `com.pcs.cryptohighway`, `aps-environment=production` · ✅ 0/3 dil kapısı (strings_doctor, bloklayıcı 0) · ✅ **346 nöbet** (iki bağımsız sayım eşit) · 🔴 **1/3 arşiv: `ARCHIVE FAILED`** — Xcode: *hesapta bu Mac için bir Apple Development sertifikası var ama özel anahtarı anahtarlıkta yok* + *`com.pcs.cryptohighway` için profil bulunamadı*. `security find-identity -v -p codesigning` → **0 geçerli kimlik**. Kapı ve imza zorlanmadı; pbxproj değişmedi. Çare Reader'da (hesap/anahtarlık işi, ajan yapmaz) |
| 5 · İLK 2.0 TESTFLIGHT · 2026-09-23 · **YÜKLENDİ** | İmza engelini Reader kaldırdı (sertifikalar .p12 ile, Apple WWDR G3 ara sertifikası kuruldu; `find-identity` → 2 geçerli kimlik: Apple Development + Apple Distribution `CB27R6K37R`). Reader sohbette **"yükle"** dedi. Koşu: `SK_API_BASE=$(bash scripts/yerel-api-adresi.sh) CHW_BUILD=2001 bash scripts/testflight.sh`. ⚠ Mac'in LAN IP'si koşudan önce **değişti** (ağ değişimi): derleme `http://192.168.1.104:3000`e bakıyor; sunucu o adreste 200 verdi. Ağ/IP yine değişirse telefon OFFLINE açılır ⇒ yeniden derlenir (kalıcı çare staging) | ✅ 0/1 API kapısı (özel ağ, izin listesi) · entitlements 2/2 · `aps-environment=production` · ✅ dil kapısı · ✅ **346 nöbet** · ✅ `ARCHIVE SUCCEEDED` · ✅ arşivin `SKAPIBase` = kapının onayladığı adres · ✅ Distribution imzası · ✅ `Upload succeeded` / `EXPORT SUCCEEDED` · App Store Connect'in son sözü: **"Uploaded package is processing"** (build **2.0 (2001)**). ⚠ **Ölçülmedi:** işlemenin bitişi ve TestFlight'ta "Ready to Test" — ASC API anahtarı bu oturumda yok, App Store Connect'ten Reader bakar. pbxproj değişmedi (2001 zaten projedeydi) |

## 2026-09-22 · M1-B DÜZELTME · NÖBET HİJYENİ + KAYIT DÜZELTMESİ (tools/ yarısı kapandı; #30 kapandı 2026-09-23)

Kaynak: orkestra denetimi `~/Desktop/CryptoHighway-SatoshisKeyboard/DENETIM-M1B.md`.
Kapsam: yalnız `tools/**` ve bu dosya; Swift ve `scripts/` öbür oturumda (`sk-duzelt`).
Kural: hiçbir muafiyet genişlemez, taban yalnız sıkılır; #30 (KAYIT_ESAS) Reader'da, dokunulmadı.
Başlangıç ölçümü: `bash tools/nobetler.sh` → **340 nöbet, kırmızı yok** (c95300e6).

| adım | bulgu | ne yapıldı | kanıt |
|---|---|---|---|
| 1 | #39 bayat nöbet metni | `sk_kabuk_sozlesme_guard` "66 çip" → 61, "h.43 AÇIK" → KAPANDI (2026-09-21) | nöbet yeşil, `61 çip`; mevcut mutasyon betiği 5/5 kırmızı |
| 2 | #33 vakum mandalı 5→6 vaadi tutulmadı | Yükseliş **adlı ve tarihli** oldu: `nobet_vakum_kapisi.py` `GECICI_YUKSELIS` — taban 6 yalnız `anayasa_kapi_kaydi_guard` KÖR iken ve **2026-10-05**'e kadar geçerli; sahibi körlükten çıkarsa (yerine başka kör nöbet girerse), tarih geçerse ya da taban 6'yı aşarsa KIRMIZI. Taban dosyasına düzeltme notu (eski "(M1-B)" satırı yerinde). Onarımın kendisi yapılmadı: #30 ile aynı nöbette, Reader kararını bekliyor | `tools/nobet_vakum_mutasyon.py` (canlı ağaca yazmaz, `tools/` kopyasında): 4/4 kırmızı — son gün geçmişte · sahip değişti · taban 7 · taban 5. Kapı canlıda yeşil: kör 6 = taban 6 |
| 3 | kayıt #4 #37 #51 #58 #59 #60 #62 #63 #64 | Yanlış/bayat satırlar yerinde düzeltildi, eskisi üstü çizili ya da "düzeltme (denetim M1-B #N)" notuyla bırakıldı; hiçbir satır silinmedi. İstisna tablosuna satır 9 (#37). `activity_kart_envanteri_guard` çıktısı "yüzey" → "çağrı adı (bileşen+tip)" (#63, yalnız metin) | nöbet yeşil, mevcut mutasyon betiği kırmızıyı görüyor; #4'ün sayısı ölçüldü: statik `sk.*` anahtar 25, `.strings`te 0; #62 envanteri `git diff --stat` ile ölçüldü (18 dosya) |
| 4 | #32 sk_anatomi A4 ölçülmeden yeşil · #35 (sk_anatomi) betiksiz iddia | A4 son günü 2026-12-31 → **2026-10-05** (sıkma; `kare_uyumu` ile aynı gün). Muaf geçtiği her koşuda gerekçe + kapanma + kalan gün basılıyor; yeşil satırın kendisi "A4 ÖLÇÜLMEDİ" diyor. `tools/numbers/sk_anatomi_mutasyon.py` yeni: prototipe yazmaz, yalnız Swift iskeletini geçici değiştirir | Mutasyon 4/4, her biri kendi yasasını anarak kırmızı: `waking` silindi → A1 · `WAKE_MS` 900→1000 → A3 · `strikeResult` 27→26 → A2 · son tarih geçti → A4 |
| 5 | #36 PAKET-İÇİ mührü mandalsız · #35 (ios_sozlesme) betiksiz iddia | `paket_ici_muhur_taban.txt` = **3** (ölçüldü: `SKBilgiSayfa`, `Ayna`, `Dosya` — hepsi `SKBilgiKatalog.swift`). Nöbet her koşuda sayıyı ve adları basar; sayı > taban KIRMIZI, taban dosyası yoksa KIRMIZI (kendisi yazmaz), sayı < taban "SIKILABİLİR" uyarısı. `ios_sozlesme_mutasyon.py` yeni | Mutasyon 4/4 kırmızı, sebebi çıktıda görülerek: dördüncü mühür · taban silindi · `SKBilgiSayfa` mührü söküldü · mühür dosya başına taşındı (DURUM'daki iki yön) |
| 6 | #54 SK kökü kök nöbetlerinin dışında | `root_purity_guard` + `kok_gozlem_guard` tek kök yerine **kök listesi**: `MainTabView` · `SKKokKabuk` · `SKKabukKapisi`. Her kök için gövde boyu basılır; dosya yoksa VAKUM, `struct <Kök>: View` dilimlenemezse ÖLÇEMEDİM — ikisi de KIRMIZI. Yasak desenler (`overlayPreferenceValue` · `anchorPreference` · `Anchor<`) her kökte; "okunmayan bağ" kuralı `@ObservedObject`/`@StateObject`i de sayar (SK kökleri gözlemi böyle kuruyor; Classic sonucu değişmedi). **Kapsam sınırı (yazılı):** coachmark ikamesi ve Classic'e özgü taşınma kanıtları yalnız `MainTabView`da aranır — o tesisat SK'de yok, M1-E tören kararıyla açılır | Bugün üç kök yeşil (root_purity: 1739 / 243 / 37 satır; kok_gozlem dilimi: 904 / 133 / 25). `tools/perf/kok_nobetleri_mutasyon.py` 5/5 kırmızı: `overlayPreferenceValue` → SKKokKabuk · `Anchor<CGRect>` → SKKokKabuk · `@EnvironmentObject UserViewModel` → SKKokKabuk · SKKabukKapisi.swift yok · struct adı bozuk |
| 7 | #28 taban mandalı 307'de · #31 "keşfedilen = koşan" kendini doğruluyor | `nobetler.sh`: `NOBET_TABANI` 307 → **340** ve eşitlik kuralı — koşan > taban da KIRMIZI ("TABAN BAYAT: nöbet ekleyen commit tabanı aynı commit'te yükseltir"). `KOSAN` yalnız `.kod` dosyası bulunan nöbette artar; `.kod` sayısı ayrıca sayılır; keşif listesi `testflight.sh` usulü **bağımsız ikinci sayımla** (aynı `kod-suz.awk`) listece karşılaştırılır, fark varsa suit koşmadan durur. Ölü `kos()` silindi. Son satır dört sayıyı basar. `yesil_kapsami` mandalı 157 → **155** (#54'ün iki nöbeti artık ölçüm basıyor; otomatik yazımın sildiği "ilk ölçüm" satırı geri kondu) | `tools/nobetler_mutasyon.py` (kopya üzerinde, gerçek dosya baytça aynı kalır): taban+1 → VAKUM · taban−1 → TABAN BAYAT · `.kod` yazılmaz → "koşmadı" + 339 ≠ 340 · keşif bir nöbet düşürür → KEŞİF ≠ BAĞIMSIZ SAYIM; 4/4 kırmızı |
| 8 | yan bulgu · `reklam_dili_guard` worktree kopyalarını sayıyordu | Tam koşuda 6 kusurla kırmızı yandı, kod değişmeden: `KOK.rglob("*.swift")` ajan worktree'lerini (`.claude/worktrees/`, deponun tam kopyaları) da sayıyor, dış çağrı yeri şişiyordu. `/.claude/` dışlandı | nöbet yeşil (813 Swift dosyası). Aynı desen başka nöbetlerde de olabilir: **ölçülmedi**; son koşu worktree'ler kaldırıldıktan sonra da alınır |
| 9 | #35 "mutasyonla kanıtlı" iddialarının betikleri yok (kalan dört nöbet) | Dört yeni betik: `sk_cekirdek_mutasyon.py` · `metin_sigma_mutasyon.py` · `sk-bilgi/ayna_mutasyon.py` · `sk_bilgi_kapsami_mutasyon.py`. Ayna ve kapsam betikleri depo düzeninin kopyasında koşar (Server'a yazmaz). **Birebir tekrar değil, yasa bazlı yeniden kuruluş** — DURUM şu iddiaların mutasyonunu tam yazmamıştı: B3 kanıtı "iki yeni nöbet mutasyonla kanıtlı" (hangi mutasyon yazılı değil) · ayna "üç mutasyonla kanıtlı" (üçüncüsü adsız; betik dört koşar) · Merge Fall komşu sırası (ALT ile sol takası seçildi) · fire "sıra ters" (önce gürültü, sonra kura). Betik yazılmayan: `scripts/drift.sh` no_push iddiası — **elle bir kez, betiksiz** (`scripts/` bu turun kapsamı dışında). `sk_anatomi` ve `ios_sozlesme` adım 4-5'te | 20/20 beklendiği gibi, ana checkout'ta yeniden koşuldu: sk_cekirdek 7/7 · metin_sigma 4/4 · ayna 4/4 · sk_bilgi_kapsami 5/5 (biri ters yön: yorumdaki satır yeşil kalmalı). Her betik sonunda kaynak baytça geri ve `git status` değişmedi |
| 10 | kapanış koşusu | Ajan worktree'leri kaldırıldı (`.claude/worktrees/` boş), ajan dalları silindi (hiçbirinde tekil commit yoktu). **#30 (KAYIT_ESAS) UYGULANMADI:** Reader kararı (orkestra, 23:00) "tek onaylı kimliğe dön"; ölçüldü: beşi çıkınca nöbet "KAYIT BAYAT: 5" ile kırmızı, filo kırmızı, pre-push kilitlenir ve çaresi repo dışı 1.3 arşivi (`anayasa.json`). Orkestra sayı mandalını (taban 6 · `ONAYLI = {GEREK-0697}` · beşi her koşuda "onay bekliyor" · 7. kimlik kırmızı) Reader'a götürdü; cevap bekleniyor | `bash tools/nobetler.sh` → **✅ 340 NÖBET, KIRMIZI YOK (keşfedilen 340 · bağımsız sayım 340 · .kod 340 = koşan 340)** · filo 40 sn |
| 11 | #30 KAYIT_ESAS · Reader kararı 2026-09-23 | *Önceki satırın (10) #30 notu tarihçedir:* ilk karar ("tek kimliğe dön") bu kararla **yerini kaybetti**. Reader altı kimliğin **altısını da ONAYLADI** — gerekçe: anmalar nesirde, gerçek denetim yok, anayasanın "YOK" demesi doğru; istisnayı kaldırmak anayasaya yalan bir "VAR" yazdırırdı. Eksik süreçteydi (beşi Reader'a sorulmadan eklenmişti), kapanış bir **mandal**: `KAYIT_ESAS_TABAN = 6`, yedinci kimlik KIRMIZI; her kaydın gerekçesi Reader onayını adıyla taşır, taşımayan KIRMIZI. Beş kaydın gerekçesine "Reader onayı 2026-09-23" eklendi | `tools/numbers/anayasa_kapi_kaydi_mutasyon.py` 3/3 kırmızı: onaysız 7. kimlik · bir kaydın onayı silindi · taban 6 → 5. Betik kimlik önekini parçalı yazar (nöbet `tools/` kodunda geçen kimliği kapı sayıyor; ilk yazımda betiğin kendisi "kapı" sayıldı ve nöbet kırmızı yandı) |

## 2026-09-22 · M1-B DÜZELTME · KÖK (dal `sk-duzelt`, `sk`ye birleştirme Reader'da)

> Kaynak: `~/Desktop/CryptoHighway-SatoshisKeyboard/DENETIM-M1B.md` (numaralar
> rapordakidir). Bu başlık yalnız bu dalındır; `sk`de koşan nöbet hijyeni
> oturumu kendi başlığına yazar. Worktree: `../IOS-duzelt` (öbür oturumun
> çalışma ağacına dokunmamak için).

| # | bulgu | önce | sonra | kanıt |
|---|---|---|---|---|
| 1 | TestFlight üretime bağlanıyor | `testflight.sh`de API kapısı **0 satır**; Release `SK_API_BASE=""` ⇒ üretim | KAPI 0/1 arşivden, nöbetten ve bump'tan ÖNCE; boş/üretim ⇒ kırmızı, `SK_YAYIN_HAZIRLIGI=1` açar; arşivden sonra ikilinin `SKAPIBase`i ikinci kez ölçülür | `bash scripts/api-kapisi-sinavi.sh` → **18/18** (13 mutasyon + testflight.sh'in kendisi 2 kez kırmızı + pbxproj değişmedi) |
| 2 | TESTFLIGHT.md üretime deploy öğretiyor | 1.3 yordamı kökte | `Arsiv/TESTFLIGHT-1.3.md` (taşındı, silinmedi); kökte 2.0 yordamı | dosya |
| 20 · 7 | oyuncuya inşaatçı notu | bekleyen dünya kartı "NOT BUILT YET · M1-D"; kapalı çip ipucu "Not built yet · içerik hattı" (EN ipucuna TR iç not) | "NOT OPEN YET" / "Not open yet"; taş yalnız `henuzYok` yükünde, yük hiçbir yerde okunmuyor; bayat "hiçbir oyuncu görmüyor" gerekçesi düzeltildi | yeni `sk_insaatci_notu_guard`: `c95300e6` kaynağında **9 ihlal kırmızı**, bugün yeşil · mutasyon 4/4 · Debug BUILD SUCCEEDED |

⚠ **Ölçülen tuzak:** `xcodebuild -showBuildSettings` değeri BOŞ olan ayarı
HİÇ basmıyor; kapının ilk hâli "boş"u "okunamadı" sandı (sınavın U1 satırı
yakaladı). Çıktının sağlamlığı artık bundle kimliği satırıyla ayrıca ölçülüyor.
⚠ **Ölçülmedi:** kapının GEÇEN yolu uçtan uca (gerçek arşiv + imza) koşulmadı;
`SK_API_BASE` override'ının ikiliye ulaştığı Release build'inde ölçülecek.
⚠ **Kapsam dışı ve yazılı:** Xcode Organizer'dan elle arşiv kapıdan geçmez.

⚠ **Nöbetin ilk hâli yanlış alarm verdi ve sebebi ölçüldü:** `M\d` deseni
`SKKlavyeDuzeni:189-191`deki SVG yol verisini (`"M118 348 L150…"`) taş sandı.
Desen artık dizenin TAMAMINI ya da `· M…` ekini arar.

### TASARIM NOTU · TEK KÖK (#21 · #42 · #43 · #44, yanında #45 · #46 · #22)

> Effort: talimat "Max'e çık" diyordu; `set_session_effort` **kendi oturumunu
> reddediyor** (araç kuralı: "refused for this session"). Not High'da, ama
> kod yazılmadan önce yazıldı ve aşağıdaki her karar kaynağa bakılarak verildi.

**Kök cümle:** *SK kökü, Classic kökünün oyuncu için yaptığı her şeyi yapar;
yalnız kabuğu farklıdır.* Bugün yapmıyor: `SKKokKabuk`ta 24 tören/overlay
host'unun **hiçbiri** yok, `handleRootAppear`in yan etkileri (push kaydı,
RemoteConfig, PulseLedger, huni) yok, disclaimer yok. Kabuk kalıcı
(`UserDefaults`), yani SK'yi seçen oyuncu bir daha `MainTabView` görmeyebilir.

**Sınır — Reader hükmü 1b:** `MainTabView.swift` **0 satır** kalır. Sonuç:
ortak katman iki kökü birden SARAMAZ (Classic'te her tören İKİ KEZ doğardı);
katman **yalnız SK kökünü** sarar. Bedeli ikiz liste ⇒ ikizliği bir nöbet tutar.

| # | karar | yer |
|---|---|---|
| 21 | `SKKokKatmani` (ViewModifier) SK kökünü sarar: Classic'in 22 bağımsız host/watcher'ı **aynı sırada ve hizada**; `private` olan dört parçanın SK ikizi (hesap bağlama köprüsü + StreakGuard + drop→envanter · Omegatsu saydamlığı · bildirim tostu + barbell FIFO · achievementCTA alıcısı); `traumaShake` + `LFAOmegatsuResultHost` en sonda; kök yan etkileri (RemoteConfig/Experiment tazeleme, `reached_game`, `app_open`, bağlamsal push izni, PulseLedger, `perf.ekran`). | yeni `SK/Kabuk/SKKokKatmani.swift` |
| 21 | **Bilerek dışarıda, yazılı:** Coachmark köprüsü + overlay (çapaları Classic'in öğeleri; SK'nin turu M1-C arcade turu) · ilk oturumda LFA'ya iniş (Classic anatomisi; SK uyanışı Fun›Terminal'e iner, §0.3) · erken destekçi tostu (tek seferlik, `private` ağ zinciri; M1-E) · Classic sekme çubuğu görünümü ve sekme kaydırma kilidi (SK'nin kendi çubuğu var). | nöbetin istisna sözlüğü, gerekçeli |
| 21 | Nöbet `sk_kok_katmani_guard`: `MainTabView` gövdesindeki her `*Host` / `*Watcher` / `*Bridge` / `DisclaimerModal` adı ya SK katmanında ya istisna sözlüğünde (gerekçeyle); Classic'e yeni host eklenip SK'ye eklenmezse **kırmızı**. | `tools/numbers/` |
| 42 | SK kökü `router.selectedBottomTab`i dinler: `.main`→Terminal · `.streak`→Train (pil **DŌJŌ**'ya çekilir; Classic'te `.streak` = LFA dojo demektir) · `.pro`→Pro · `.lfa`→Keyboard · `.activity`→Signal; `activeTab` eşitlenir. Döngü yok: kökün kendi yazdığı değer aynı dünyaya döner. | `SKKokKabuk` |
| 42 | Router'ın iki Classic-anlamlı yolu SK'de doğru yere gider (Classic dalı **değişmez**): `pushActivity()` → `skPushActivity()` ("/activity" deep link'i Activity'yi açsın, boş Terminal'i değil) · `navigateToTerminal` → GÖRÜNEN dünyanın yığını (bugün `.main` değilse `streakPath`e, yani görünmeyen Train'e itiyor = **#22**). | `MainFlowRouter` |
| 43 | Kabuk değişimi, `mod` yazılmadan ÖNCE ve senkron, router'ı sıfırlar: beş yığın boş, `activeTab = selectedBottomTab = .main` (iki kabuğun açılış sekmesi de `.main`: Classic Activity, SK Terminal ⇒ onAppear sırası ne olursa olsun tutarlı). Bağ: kapı `onAppear`da router'ı zayıf referansla `SKKabukSecimi`ye verir. | `SKKabukSecimi` + `SKKabukKapisi` |
| 44 | (a) Tek seferlik kart disclaimer açıkken doğmaz — iki kabukta da (kart kapının overlay'i, Classic'in disclaimer'ının da ÜSTÜNDEYDİ). Kapı disclaimer'ı gözlemez; küçük bir yaprak gözler. (b) `DisclaimerModal` SK katmanının en üstünde, aynı `.overlay { if }` yoluyla (kapatılamazlık korunur); kapanınca bağlamsal push izni (Classic'in aynısı). Ayarlar › Disclaimer SK'de de açar. | `SKKabukKapisi` · `SKKokKatmani` |
| 45 | `PriceTickService.setProTabVisible(dunya == .pro)`: açılışta, dünya değişiminde; kök sökülürken `false`. | `SKKokKabuk` |
| 46 | Ambiyans görünen CH ekranını izler: Pro→`.pro`, Train·DŌJŌ (LFAPlayView)→`.lfa`, ötekiler→`.menu`. SK'nin kendi ses politikası M1-C'de (SKSesSentezi); o gün bu eşleme değişir. | `SKKokKabuk` |
| 21 | SK kökünde 24 tören/overlay host'u yok | `sk_kok_katmani_guard` `c95300e6`'da **49 ihlal** (29 host · 5 bildirim · 12 kök yan etkisi · 7 yapı) | `SKKokKatmani`: Classic'in 29 adı SK'de (22'si aynı adla, 4 `private` parça ikiziyle), 5 bildirim, 12 kök yan etkisi; **4 yazılı istisna** | nöbet yeşil · mutasyon **7/7** (M2: Classic'e yeni host eklenince kırmızı) · `MainTabView.swift` **0 satır** |
| 42 | görünen dünya ↔ `router.activeTab` ayrışıyor | CH ekranı `.pro` yazınca SK dünyası değişmiyor, push görünmeyen yığına | kök `selectedBottomTab`i dünyaya çevirir; `pushActivity()` SK'de Activity'yi iter | probe `sekme`: `.pro` yazıldı → `activeTab=pro`, wallet `pro=1/wallet`, **karede Pro sekmesi seçili, Wallet görünür** · probe `activity`: `pro=1/activity` |
| 43 | canlı kabuk değişimi yığınları taşıyor | yığın ve `activeTab` yeni kabuğa geçiyordu (nöbet K4c kırmızı) | `sec()` router'ı `mod`dan ÖNCE sıfırlar | probe `degis` iki yön: SK(pro, wallet itili) → Classic: `activeTab=main`, beş yığın 0, sonraki push `main=1/friends` **ve karede Friends görünür**; Classic → SK aynı |
| 44 | zorunlu disclaimer SK'de yok, kart üstünde | disclaimer guard "**1 yer**"; kart her iki kökün üstündeydi | SK katmanında `.overlay { if … DisclaimerModal() }`; kart disclaimer kapanana dek doğmaz | disclaimer guard "**2 yer**", yeşil · kareler: SK ve Classic'te disclaimer tam ekran, kart YOK; kabul edilmiş hâlde kart geliyor |
| 22 | Pro'daki ITEM TERMINAL görünmeyen Train'e itiyor | `navigateToTerminal` "`.main` değilse `streakPath`" | SK'de görünen dünyanın yığını | probe `terminal`: `pro=1/newTerminal`, `streak=0` · **karede Item Terminal Pro sekmesinde** |
| 45 · 46 | fiyat timer'ı ve ambiyans değişimden sonra yaşıyor | SK kökünde `setProTabVisible`/`AmbienceManager` **0 çağrı** | açılışta + dünya/pil değişiminde sürülür; kök sökülünce Pro sürücüsü `false` | nöbet K4e · Debug build |
| 24 | Signal kökünde ölü kontrol | SK Signal `onOpenMarket: {}`; **aynı türden ikinci yer:** Classic Activity'nin gömülü Signal'i (varsayılan `{}`) | ikisi de `router.navigateToTerminal(.signal)` — router'ın `.signal` rotasıyla aynı varış | yeni `signal_olu_kontrol_guard`: `c95300e6`'da **2 ihlal**, bugün 3/3 kurulum yeşil · mutasyon kırmızı · Debug build ⚠ **Classic davranışı değişti** (Activity'deki pozisyon satırı artık Terminal'e gidiyor; görünüm aynı) |
| 48 | çekmece sürüklemesinde gövde her karede yeniden kuruluyor | gövde (`pane`, ~100 satır) `kaydirma`yı yazan yapının içindeydi | gövde ayrı `SKCekmeceGovdesi: View, Equatable` + `.equatable()`; kareyi yalnız dış sarmalayıcının `offset`i okur | yeni `sk_cekmece_suruklenme_guard`: `c95300e6`'da **2 ihlal**, bugün yeşil · Debug build · ⚠ **kare maliyeti ÖLÇÜLEMEDİ** (aşağıda) |
| 8 · 9 | ⓘ ve etiket rolü §0.3'ten sapıyor | ⓘ `.etiket` rolünde (büyük harf → TR'de **"İ"**, 2,2 pt aralık, mono), çerçeve vurgu; etiket 3 renkte (soluk · vurgu · vurgu α0,4) | yeni `.bilgi` rolü (gövde, 400, 10, aralık 0, kasasız); çerçeve `rdlBilgiCerceve` (soluk %40), glif vurgu %40; iki etiket soluğa döndü (ⓘ sayfası bölüm başlığı · "NEW IN 2.0") | yeni `sk_etiket_rengi_guard`: `c95300e6`'da **10 ihlal**, bugün 6/6 etiket soluk · `yazi_rolu_guard` rol tablosuna `bilgi` eklendi · **kare** `karne/duzelt/c-ray-once.png` ("İ", vurgu çember) ↔ `c-ray-sonra.png` ("i", soluk çember) |
| filo | tam koşu 8 kırmızı yaktı, hepsi bu turun ikiz kodundan | — | 4'ü GERÇEKTEN düzeldi: tost `Button` oldu (tap jesti) · barbell yazısı ölçeklenen yazı (dinamik tip) · router sıfırlaması adlı açılış sabiti (terminal rotası) · çekmece nöbeti sayı basıyor (yeşil kapsamı). 1'i kuralın genişlemesi: huni `guestWallShown` **kök başına** tek (iki kök aynı anda yaşamaz; üçüncü dosya kırmızı — mutasyonla gösterildi). 2'si **mandal +1, gerekçeli**: hareket dili H3 48→49 · offscreen BUYUK 77→78 — ikisi de barbell ikizi, 1b gereği paylaşılamadı. 1'i geçici: vakum kör 5↔6 oynuyor (defterinde kayıtlı), dokunulmadı | **345 NÖBET, KIRMIZI YOK** (345 = 345) |

**Kanıt planı:** nöbet + mutasyon (#21, #44 yapısı) · DEBUG log ile iki yönde
kabuk değişimi + push (#43) · `selectedBottomTab` yazan bir deep-link yolunun
logu (#42) · disclaimer + kart karesi (#44) · Debug + Release BUILD.

**Kök adımı — yan notlar**
- ⚠ **Ölçülen tuzak:** `-kabukProbe` yalıtımı `fetchDisclaimer()`ı atlar, yani
  ilk disclaimer karesi BOŞ geldi (modal hiç açılmamıştı, kusur değil). DEBUG
  kapısı `-sk_disclaimer_goster` üretimin kendi `checkFirstLaunch()`ını koşar.
- DEBUG kapıları: `-sk_kok_probe degis|sekme|terminal|activity` (router hâlini
  basar) · `-sk_disclaimer_goster`. İkisi de `#if DEBUG`.
- Kareler ve loglar: `karne/duzelt/` (gitignore'lu, yerel kanıt).
- ⚠ **Ölçüm notu (yazılı):** canlı kabuk değişimi aynı süreçte `app_open`ı
  ikinci kez sayabilir — Classic'in bayrağı `private static`, 1b gereği okunamaz.
- ⚠ **Ölçülmedi:** törenlerin SK'de TEK TEK tetiklenişi (paket töreni, misafir
  duvarı, deep link) kareyle koşulmadı; kanıt nöbet (ad + yapı) + Debug build.
- Bilinen Classic tuhaflığı (bizim değil): `-uiProbe pro` Classic'te
  `selectedBottomTab`i yazmıyor (probe T0: `activeTab=pro selected=main`).

⚠ **#24 nöbetinin ilk hâli `#Preview` bloğunu ihlal saydı** (Signal.swift:104);
önizlemeler oyuncuya ulaşmadığı için satır sayısı korunarak sökülüyor.

⚠ **#48 ölçülemedi — sebebi ölçüldü:** (1) sürükleme dokunuşu bu oturumda
sürülemedi (simülatör erişim izni Reader'dan onay bekliyor); (2) `-sk_cekmece`
kare kapısı **iOS 27.0 simülatöründe çekmeceyi açmıyor** — `acik=true`
değerlendiriliyor ama dal çizilmiyor. **`c95300e6` ikilisinde de aynı**
(ayrı worktree'de derlenip aynı simülatörde koşuldu), yani bu turun kusuru
değil; B4 karesi başka bir runtime'da alınmıştı. Sebebi ölçülmedi → açık
bulgu. DEBUG sayaç `-sk_cekmece_sayac` (dış/gövde değerlendirme sayısı)
cihaz ölçümü için kodda duruyor.

**KABUL (2026-09-23 gece, bu dalda ölçüldü)**

| ölçüt | sonuç |
|---|---|
| nöbet | **345 nöbet, kırmızı yok** (diskte 345 = koşan 345) — 340'tan +5 yeni nöbet |
| Debug | **BUILD SUCCEEDED** (iOS Simulator) |
| Release | **BUILD SUCCEEDED**; `SK_API_BASE=http://192.168.1.20:3000` override'ı ikilinin `Info.plist`ine ULAŞTI (#1'in açık ölçümü kapandı) |
| probe'lar | Release ikilisinde `-sk_kok_probe` · `-sk_disclaimer_goster` · `-sk_cekmece_sayac` · `-sk_cekmece` · `-sk_kabuk_degis` **0**; Debug'da var |
| varsayılan `.classic` | `KabukModu` dosyası `c95300e6`'ya göre **0 satır**; `MainTabView.swift` **0 satır** |
| Classic davranış farkı | tek: Activity'deki gömülü Signal'in pozisyon satırı artık Terminal'e gidiyor (#24, ölü kontrol kapandı); görünüm aynı |
| 1 · 2 (ek, orkestra 2026-09-23) | Reader kararı: 2.0 TestFlight **bu Mac'teki yerel sunucuya** bakar | kapıda Bonjour adı yoktu; `NSLocalNetworkUsageDescription` **yoktu** (ölçüldü, derlenmiş ikilide de); sunucu `127.0.0.1`e bağlanıyor (`Server/src/server.ts:23`) | kapı `….local`i reddeder (anonimlik) ve özel ağ IP'sinde plist anahtarını arar; anahtar eklendi; `scripts/yerel-api-adresi.sh` LAN IP'sini basar; TESTFLIGHT.md yerel sunucu yordamıyla yeniden yazıldı | sınav **21/21** · ATS ölçümü: Release derlemesi `http://<LAN IP>:3000`e bağlandı (dinleyici `/app-info/IOS` + `/app-disclaimer` aldı, ATS hatası 0); kontrol `http://example.com` **-1022 ile engellendi** |

**Açık kalanlar (yazılı):** #48 kare maliyeti ölçülmedi · törenlerin SK'de tek
tek tetiklenişi kareyle koşulmadı · `-sk_cekmece` kare kapısı iOS 27
simülatöründe çekmeceyi açmıyor (önceden de) · `app_open` canlı değişimde
çift sayılabilir · 4 yazılı istisna (Coachmark ×2, erken destekçi tostu,
Classic sekme çubuğu) · h.46 açık: #65 tek seferlik kart yeni hesaplara da
çıkıyor (M1-C uyanışı kapatır).
**`sk`ye birleştirmede çakışma riski:** `sk`deki nöbet hijyeni oturumu #54'te
`root_purity_guard`ı SK köküne genişletiyor — bu daldaki `SKKokKabuk`
`onChange`leri o genişlemede ölçülecek; `DURUM.md` iki başlık (çakışma yalnız
dosyanın başında olur).

**SUNUCUYU AÇMA YOLU (Reader, yüklemeden önce, Mac'te):**
`cd ~/Desktop/CryptoHighway-SatoshisKeyboard/Server && HOST=0.0.0.0 npm run dev`
- `HOST=0.0.0.0` şart — varsayılan `127.0.0.1` telefonu dışarıda bırakır;
  `dotenv` komut satırı değerini ezmez. Postgres `:5433` + Redis `:6380`
  2026-09-23 gecesi koşuyordu, `:3000` koşmuyordu.
- ⚠ **Koşarak doğrulanmadı:** sunucu bu turda başlatılmadı (Reader açacak);
  yol `package.json` `dev` betiğinden ve `server.ts`ten okundu. `.env`
  okunmadı (izin verilmedi) — içinde `HOST` olsa bile komut satırı kazanır.
- ⚠ **Ölçülemedi:** yerel ağ izninin telefondaki davranışı (simülatör
  uygulamaz). İlk açılışta "yerel ağ" sorusu → İzin Ver.
- IP ağa göre değişir; o gün yeniden derlenir.

---

## 2026-09-22 · M1-B5 · ACTIVITY KARNESİ (koşuyor)

### B5.1 · KARE KAPISI — `-sk_yol`, VE GECİKMESİ ÖLÇÜLDÜ

Activity SK'de bir dünya kökü DEĞİL (§0.3: beş dünya), çekmeceden itilen bir
CH ekranı (`SKYol.activity`). Kare için DEBUG-only kapı: `-sk_yol activity`
→ `SKYol.yurut(_:)`, yani çekmece satırının dokunuşunda koşan kodun **ta
kendisi**. Emsal `-sk_bilgi` (B3) · `-sk_cekmece` (B4) · `-kabukProbe` (h.51).

⚠ **İLK HÂL İŞE YARAMADI VE SEBEBİ ÖLÇÜLDÜ.** `DispatchQueue.main.async` ile
itiş yığına GİRDİ — konsol `itildi tab=main yol=[…Screen.activity]` bastı —
ama ekran dünyanın kökünde kaldı: `NavigationStack` kök kurulumunu bitirmeden
gelen itişi yutuyor. Gecikme **1,5 sn** yapılınca Activity geldi. Sayı iki
koşunun farkıdır, bir tahmin değil.

| koşu | argüman | ekranda ne var |
|---|---|---|
| 1 | `-sk_dunya terminal -sk_yol activity`, async | Terminal'in "NOT BUILT YET" kökü |
| 2 | `-sk_dunya pro -sk_yol activity`, async | Pro kökü ⇒ argüman GEÇİYOR, itiş yutuluyor |
| 3 | aynı, 1,5 sn | **Activity, SK sekme çubuğunun üstünde** |

Betik: `scripts/activity-kare.sh` (dört kare: SK·default · Classic·pro ·
SK·pro · SK·simple).

⚠ **SK KARESİNDE RAY YOK — KARAR, EKSİK DEĞİL.** h.44 (§0.4, KAPANDI):
*"ray derinlik ekranlarında durmaz"*. Activity kendi başlığını (`HeaderView`)
taşır; `SKKabuk` yalnız dünya köklerine takılır (B2 tasarım notu §3.3).

---

### B5.2 · SİTE RENKLERİ — 89 ÇAĞRI, VE CLASSIC BAYTI BAYTINA DURUYOR

Activity yüzeyi ÖLÇÜLDÜ: **21 dosya** (ActivityView + doğrudan çağırdığı 20
kart/bölüm). O yüzeyde tema rolü taşıdığı hâlde temaya SAĞIR **198 renk
çağrısı** vardı. Ölçü elle sayılmadı: her adın kaynağı `Color.swift`ten
türetildi (`TemaYonetici` okuyorsa temalı, okumuyorsa kör).

⚠ **`brandCyan` KÖR SANILIYORDU, DEĞİLDİ.** 57 çağrısı vardı ve hepsi zaten
`TemaYonetici.palet.vurgu`yu okuyor (aynısı `brandAmber` · `brandMuted` ·
`brandRed` için). Ölçmeden süpürseydim 57 satırı boşuna değiştirirdim.

| süpürülen | çağrı | Pro'daki karşılığı |
|---|---|---|
| `colorTextDark` → `Color.rdlMetin` | ~~67~~ **60** *düzeltme (denetim M1-B #59, 2026-09-22)* | `.colorTextDark` (FFFFFF) — **aynı** |
| `colorTextMutedDark2` → `Color.rdlSolukIkincil` | ~~28~~ **25** *(yeni rol)* *düzeltme (denetim M1-B #59, 2026-09-22)* | `.colorTextMutedDark2` (8E8E8E) — **aynı** |
| `colorBackgroundDark` → `Color.rdlZemin` | 2 | `.colorBackgroundDark` (121212) — **aynı** |
| `colorSurfaceDark` → `Color.rdlGirdi` | 1 | `.colorSurfaceDark` (2E2E2E) — **aynı** |
| `textBright` → `Color.rdlMetinYumusak` | 1 *(yeni rol)* | `textBright` (E5E7EB) — **aynı** |
| **toplam** | **89** | 198 → **109** kör kaldı |

> *düzeltme (denetim M1-B #59, 2026-09-22)*: ilk yazımda satırlar 67 ve 28 idi; o hâlde tablo 99'a toplanıyordu ama toplam 89 diyordu. Toplam doğruydu, iki satır yanlıştı: 60 + 25 + 2 + 1 + 1 = 89.

**İki yeni rol doğdu ve ikisi de gerekliydi:** `colorTextMutedDark2` (8E8E8E)
Pro paletinin `soluk`una (94A3B8) EŞİT DEĞİL; `textBright` (E5E7EB) de
`metin`e (FFFFFF) eşit değil. Doğrudan bağlamak Classic'in bugünkü rengini
kaydırırdı — §0.3 Classic kararı *"bugünkü renkler"* diyor, B1'in kuralı da
*"yaklaşık eşleme yapılmaz"*. Beş mevcut rolün deseni uygulandı: Pro dalı
bugünkü kaynağı okur, öteki sekiz tema paletten. **Yeni palet alanı açılmadı.**

#### İDDİA PİKSELLE ÖLÇÜLDÜ (ve ham diff hüküm VEREMEDİ)

Ham piksel-diff Classic için **%5,99** dedi — ama aynı build'in iki koşusu
arasındaki TABAN gürültüsü **%0,29** ölçüldü ve zemin canlı
(`FocusChamberEnvironment` nefes alıyor), yani bu sayı hüküm veremez.
İmza renklerinin piksel sayımı verdi:

| kare | FFFFFF (Pro metin) | 8E8E8E (Pro soluk²) |
|---|---|---|
| Classic · ÖNCE | 2589 | 59 |
| Classic · SONRA | **2589** | **59** |
| SK · Default · ÖNCE | 2589 | 59 |
| SK · Default · SONRA | **2107** | **0** |

⇒ Classic'te **tek piksel bile** yer değiştirmedi; SK'nin Default temasında
soluk metnin tamamı ve beyazın 482 örneği **paletten** okumaya geçti. Aynı
kod, iki görünüm — tam olarak istenen.

#### BİR NÖBET KIRMIZI YANDI VE HAKLIYDI

`uyum_okunurlugu_guard` U0 vakuma düştü: dip uyarının opaklık çapası
`\.colorTextDark\.opacity\(…\)` desenini arıyordu ve ben o satırı
`Color.rdlMetin.opacity(…)` yapmıştım. **Nöbet doğru bir değişimde çapasının
koptuğunu söyledi** — sessizce yeşil kalmadı. Çapa iki biçimi de tanıyacak
şekilde genişletildi; taban (0,46) DEĞİŞMEDİ.

#### DIŞARIDA BIRAKILAN 109 ÇAĞRI — SINIFI VE SEBEBİ YAZILI

| kalan | çağrı | niye durdu |
|---|---|---|
| `brandGold` | 43 | altın bir PARA BİRİMİ kimliği (IAP gold); tema değişince kaybolmamalı — `Color.swift`in kendi "bilerek sabit" kuralı |
| `deepNavy` · `bgDeepEnd` · `zeminBosluk(Orta)` | 21 | **derinlik/vignette renginin palet karşılığı YOK.** `rdlZemin`e bağlamak vignette'i bazı temalarda görünmez kılardı; paletlere yeni `derinlik` alanı açmak dokuz yeni DEĞER uydurmak olurdu ⇒ **Reader'a hüküm** (aşağıda) |
| `tier*` · `combo*` · `doktrin*`/`oda*` · `ensoKagit` · `dropBasicGriHex` | ~20 | eşya kademesi · LFA combo kademesi · kimlik aksanları — `Color.swift`in "tema değil KİMLİK" listesi |
| `colorTabBar` | 5 | 031822 = Default paletinin ZEMİNİ; Pro'da farklı. Rolü belirsiz (çubuk mu kart mı) ⇒ M1-E |
| `LFACorePalette.textBright` | 5 | **ikinci-derece token tablosu** — B1'in `DoctrineAtmosphere`/`ItemTier` için verdiği kararın aynısı: tablo tek yerden değişir, çağrı yerinden değil |
| `brandBlue` · `colorPrimary1/2` · `colorError` · `colorBlack` | ~15 | adı var, rolü yok; M1-E'nin 64 ekran taramasına ait |

---

### B5.3 · "EKSİLTME YASAK" ARTIK BİR NÖBET — 339 → 340

*"1.3'te görünen her kart görünür"* iddiası **bir kareden okunamaz** ve bu
ölçüldü: Activity'nin kartlarının yedisi self-gating (`TrueMindCard` ·
`ActivityPnl` · `DailyReturnActivityCard` · `QuestStripView` ·
`OrderPresenceCard` · `DailyChallengeActivityCard` · `GameModulesCard`),
karne karesi ise verisiz probe'la alınıyor. Karede yok olan bir kartın
"silinmiş" mi "bugün verisi yok" mu olduğu **aynı şekle sahip**. Bir kareyle
ölçülemeyen şey koddan ölçülür.

`activity_kart_envanteri_guard` 1.3'ün **canlı hattındaki**
(`eski/inis/gorsel-1`) `ActivityView.swift`i git'ten okur, aynı süzgeçten
geçirir ve kümeleri karşılaştırır:

```
✅ ACTIVITY ENVANTERİ TAM  (1.3: 50 yüzey · 2.0: 50 · eksilen 0 · eklenen 0)
```

> *düzeltme (denetim M1-B #63, 2026-09-22)*: "50 yüzey" yanlış addı. Sayılan şey **çağrı adıdır (bileşen + tip)**: 50'nin yaklaşık 22'si yüzey değil (`Text`, `VStack`, `Date`, `*ViewModel`…). Gerçek kart sayısı ≈ 26, **ölçülmedi**. Nöbetin çıktısı da düzeltildi: artık "50 çağrı adı (bileşen+tip)" basıyor. Nöbetin hükmü (eksilen 0) bundan etkilenmez: iki taraf aynı süzgeçten geçiyor.

⚠ **NÖBETİN KÖR OLMADIĞI KANITLANDI.** `activity_kart_envanteri_mutasyon.py`
`CharacterHeroCard(` çağrısını geçici olarak siler: nöbet kırmızı yanıyor,
dosya geri yazılıyor. Mutasyon betiği `sys.exit(main())` deseni taşımaz —
koşucu onu nöbet sanıp paralel suite sokardı (kendi kaydı: TestFlight 347).

⚠ **NE ÖLÇMEZ:** kartın İÇİNİN aynı kaldığını. Bu nöbet *"kart hâlâ ekranda
çağrılıyor mu"* der, *"aynı mı görünüyor"* demez — onun hakemi karedir.

**Nöbet sayısı 339 → 340.**

---

### B5.4 · ÜÇÜNCÜ KARE ÜRETİLEMEDİ — VE SEBEBİ ÖLÇÜLDÜ

Reader üç kare istedi; bu Mac **ikisini** üretti (`karne/b5/`, yan yana
sayfa `karne/b5/karsilastirma.html`). Üçüncüsü — App Store 1.3'ün Activity'si
— üretilemedi ve bu bir geçiştirme değil, iki ölçümün sonucu:

1. **App Store karelerinde Activity YOK.** `AppStoreSubmission/screenshots-6.9/`
   altı kare taşıyor (LFA · Terminal · P1X · Forge · Board · Founder) ve
   o karelerde alt navigatör **`LFA | Terminal | Pro`** — Activity ortaya
   2026-09-15'te geldi (Signal merge kararı), kareler 2026-08-12'de çekildi.
2. **1.3'ün ikilisi burada koşturulamaz.** Kare kapıları (`-kabukProbe`,
   `-sk_yol`) 1.3'ün kaynağında YOK ve oturum yolu bu Mac'te kapalı
   (`sim-probe.sh` token yolu, B2 notu).

> *düzeltme (denetim M1-B #58, 2026-09-22)*: aşağıdaki paragrafın "9 satır" ölçümü **B5.2'den ÖNCEKİ ağaca** (`fb2a732c~1`) aittir. c95300e6'daki gerçek fark 1.3'ün canlı hattına göre **21 dosya · 96+/97− satırdır**; bunun 89 çağrısı B5.2'nin rol değişimidir (`colorTextDark` → `rdlMetin` gibi) ve bu değişimlerin Classic'te **aynı kaynağı okuduğu** piksel sayımıyla doğrulandı (B5.2 tablosu: FFFFFF 2589 → 2589, 8E8E8E 59 → 59). "Ölçüm üçüncü kareden daha güçlü" iddiası geri alındı: ölçüm **kodun aynı değeri okuduğunu** söyler, kare ise **ekranın aynı göründüğünü**; biri öbürünün yerine geçmez, üçüncü kare hâlâ bekleniyor. Commit mesajı değiştirilemez: **c95300e6 mesajındaki "9 lines" B5.2 öncesi ölçüdür.** Eski paragraf olduğu gibi aşağıda:

⇒ ~~**Yerine ölçüm kondu ve o ölçüm üçüncü kareden daha güçlü:**~~ Activity'nin
21 dosyalık yüzeyi, 1.3'ün canlı hattından (`eski/inis/gorsel-1`) **9 satır**
farklı ve dokuzu da B1'in renk ADLANDIRMASI (`Color(hex: "0C0800")` →
`Color.doktrinBushidoUst`) — değerler birebir. Yani **2 numaralı kare 1.3'ün
ekranıdır**, ve B5.2'den sonra da öyle kaldığı piksel sayımıyla gösterildi.

⏸ **READER'A:** telefonundaki 1.3'ten bir Activity karesi — sayfadaki boş
üçüncü kutu onu bekliyor.

### ⚠ KARNEDE GÖRÜLEN, HENÜZ DÜZELTİLMEYEN

Default ve Simple temalarında **üst streak şeridinin** zemini açık, metni
soluk kalıyor (Pro'da koyu zemin üstünde duruyordu). Şerit `HeaderView`in
içinde ve kendi zeminini rolden değil sabitten alıyor olabilir — **ölçülmedi**,
bu yüzden "sebebi şu" denmiyor. M1-E'nin 64 ekran taramasına ait, ama karede
göründüğü için adı buraya yazıldı ki kaybolmasın.

---

## 2026-09-22 · M1-B4 · CLASSIC KABUK ANAHTARI — ÜÇ YERDE, CANLI

Anahtar üç yerde duruyor ve **kök canlı yeniden kuruluyor**: Ayarlar › Mode ·
2.0'ın tek seferlik kartı · **iki kabuğun çekmecesinin tepesi**. Varsayılan
`.classic` DEĞİŞMEDİ.

**Reader'ın beş hükmü (2026-09-22, orkestra üzerinden):** 1a `SideMenuView`e
dokunulsun (yalnız anahtar, 6 renk literaline el sürülmez) · 1b `MainTabView`e
dokunulmasın · 1c kök canlı yeniden kurulsun, *"yeniden başlat"* yazısı YOK ·
2 ⓘ kataloğu dile BAĞLANMASIN · 3 iki ev kalsın, kuralı yazılsın.

### ⚠ B2'NİN "SIFIR SATIR DIFF" GARANTİSİ BİTTİ — YERİNE ÜÇ ÖLÇÜM

`SideMenuView.swift` artık **+14 / −0** satır (3'ü kare kapısı, 11'i anahtar).
`MainTabView.swift` **hâlâ 0 satır**. Garantinin yerine konanlar:

**① Altı ham renk literali BAYTI BAYTINA aynı.** `E6EEF0` · `B9C7C7` ·
`B9C7C7` · `000304` · `6D7E82` · `6D7E82` — aynı sıra, aynı değer, aynı ifade;
yalnız satır numaraları kaydı (646/744/745/746/770/830 → 657/755/756/757/781/841).
Satır numarası sökülmüş diff: **fark yok**.

**② Çekmecenin önce/sonra karesi TEK SATIRLA ayrılıyor, ve bu ÖLÇÜLDÜ.**
Ham piksel-diff hüküm veremedi (avatar halkası 20 fps nefes alıyor —
`AmbientBreath`), bu yüzden kare BANT BANT okundu:

| bant | kayma | farklı piksel |
|---|---|---|
| menü satırları | **154 px** | **0** / 704.200 |
| Store/Settings düğmeleri | 0 | **0** / 190.400 |
| boş alan + nişangâh | 0 | **0** / 595.000 |
| avatar + kimlik satırı | 0 | **0** (halka kenarı 698 px = nefes) |
| durum çubuğu | 0 | ada bandı dışında **0** |

Anahtarın altındaki her şey **154 px = 51,3 pt** aşağı iniyor, başka hiçbir
şey değişmiyor. Kaymasız aynı bant **%8,18** farklı — yani kayma bulgunun
kendisi, gevşek karşılaştırmanın artığı değil. Ada bandındaki fark bir sistem
artığıdır (Dynamic Island bir koşuda çiziliyor, ötekinde çizilmiyor).

**③ Diff 14 satır, silinen 0.**

### ⚠ CANLI KÖK YENİDEN KURULUMU ÖLÇÜLDÜ, İDDİA EDİLMEDİ

1c bu adımın en riskli iddiasıydı: çalışan bir `MainTabView` sökülüp yerine
`SKKokKabuk` kuruluyor — `root_purity_guard`ın kapattığı kusur sınıfının
yaşadığı yer (*"derleme geçer, simülatör açılır, CİHAZ DONAR"*).

`-sk_kabuk_degis` (DEBUG-only) **gerçek yolu** çağırır (`SKKabukSecimi.sec`),
taklidini değil. Sonuç: uygulama Classic'te açıldı, 5 sn sonra SK kabuğuna
geçti, **çizmeye devam etti**. AttributeGraph `cycle detected` sayımı üç
koşuda: **yalnız Classic 1 · yalnız SK 1 · canlı değişim 1** ⇒ değişim
**yeni bir döngü EKLEMİYOR**.

⚠ **Sıfıra güvenmeden önce ALET SINANDI.** İlk sayım 9 çıkmıştı ve o sayı
süreç süzgeci olmayan bir `log show` sorgusundan geliyordu — atıldı. İkinci
turda sorgu süreçle daraltıldı ve **0** verdi; ama `print()` `os_log`a
düşmediği için o 0 bir *"bakamadım"* olabilirdi. Üçüncü turda uygulamanın
KENDİ konsolu yakalandı (`simctl launch --console-pty`) ve aynı yakalamada
`ProbeDefaultsSeed` satırı görüldü ⇒ alet uygulamayı GÖRÜYOR, ve sayı 1'dir.

⚠ **ÖLÇÜLEMEYEN:** anahtara **DOKUNARAK** değişim denenmedi. Bu Mac'te
simülatör sürücüsü kapalı (`xcode-select` CommandLineTools, `CLAUDE.md` §9 —
değiştirilmez). Ölçülen şey, dokunuşun çağıracağı kodun kendisidir.

⚠ **DEVRALINAN BULGU (M1-E'ye):** her açılışta **bir** AttributeGraph
`cycle detected` var ve **iki kabukta da bağımsız olarak** görülüyor
(Classic `attribute 157496`, SK `88672`). B4'ten ÖNCE de vardı; B4 onu ne
doğurdu ne büyüttü. Adı buraya yazıldı ki kaybolmasın.

> *düzeltme (denetim M1-B #51, 2026-09-22)*: yukarıdaki iki söz ölçümsüzdü. **"B4'ten önce de vardı"** → *B4 öncesi ölçülemedi*: sayım yalnız B4 build'inde yapıldı. **"Bağımsız"** → *iki kabukta da birer kez görülüyor, canlı değişim de 1 sayıyor*; bu yüzden kaynak iki kabuğun **ortak katmanı** (`SKKabukKapisi` ya da üstü) ya da süreçte bir kez kurulan bir yapı olabilir. **`SKKabukKapisi` şüpheliler listesine eklendi.** Aynı cümle plan §0.6'da da duruyor ("Devralınan bulgu"); plan bu oturumun dosya kapsamı dışında, düzeltme metni rapordadır.

### 🔴 KAREDE BULUNAN GERÇEK KUSUR: KART SAYDAMDI

Tek seferlik kart ilk karede **içinden okunuyordu** — altındaki Activity
ekranının *"Barbell Modu"* yazısı kartın başlığının arkasından geçiyordu.
Sebep ölçüldü: varsayılan kart malzemesi Pro temasında **siyah α0,2**'dir ve
bu bir KART için doğrudur (opak bir ekranın üstünde durur); bu yüzey ise bir
**perde**dir. Çözüm `.cardStyle(fill: .rdlZemin)` — ekranın kendi opak zemini,
emsal `SKBilgiSayfasi:73`. Malzeme alfabesine yeni ad girmedi.
**Kusur incelemede değil KAREDE bulundu** — bu, karenin niye hakem olduğunun
kaydıdır.

### Üç nöbet kırmızı yandı, üçü de gerçekti

| nöbet | ne dedi | ne yapıldı |
|---|---|---|
| `dinamik_tip_guard` | sabit punto sitesi 2092 → **2093** | Ayarlar'daki açıklama satırı komşularını taklit ediyordu (`.inter(normalize(13))`); §0.3 rol tablosuna döndü (`.rdlYazi(.satirMetni)`). Mandal 2092. |
| `metin_sigma_guard` Y3 | `.kartBasligi` tek satır sözleşmesinden geçmiyor | Kart başlığı sarmalı yazılmıştı; `skTekSatir()` eklendi. Bir rol "bu sefer" gevşemez. |
| `kap_zemini_guard` Z1 | kart malzemesi 139 → **140** | Kartın kabuğu elle kurulmuştu; kanonik `.cardStyle()`a döndü — o kabuk dövülmüş kenarı da taşır. Mandal **SIKILDI**: 139/69 → **139/70**. |

### ⓘ KATALOĞUNUN DİLİ — BAĞLANMADI (Reader hükmü 2), VE SEBEBİ SAYIYLA

| ölçüm | değer |
|---|---|
| `Server/src/content/sk/info` (EN) | **35** dosya |
| `Server/src/content/sk/info-tr` | **34** dosya |
| eksik olan | ~~**`kabuk.icerik.json`**~~ — dört kabuk ⓘ sayfasının TÜRKÇESİ HİÇ YAZILMADI |

> *düzeltme (denetim M1-B #60, 2026-09-22)*: "eksik olan" satırının gerekçesi yanlıştı. **Server info 35 = 34 içerik + `index.json`; info-tr 34; ayna eşit.** Eksik TR başka yerde: `kabuk.icerik.json` (4 sayfa) **iOS'a yerli** bir dosyadır, Server'da EN eşi de yoktur; TR'si iOS'ta yazılacak (KABUK DİLİ PARTİSİ → M1-E). Plan §0.6'daki parantez orkestra tarafından aynı gerekçeyle zaten düzeltildi.
| `durum: pending` taşıyan TR dosyası | **34 / 34** |

⚠ **"TR 191/191 çevrili" cümlesi bundan böyle AYNALI katalog için doğrudur.**
Yerli dosyanın TR'si yoktur; bu bir gecikme değil, hiç başlamamış bir
kalemdir ve Reader'ın önüne **ayrı kalem** olarak gider. Dil bugün bağlansaydı
iki şey birden olurdu: onaysız çeviri yayına girer **ve** Türkçe oyuncu dört
kabuk ⓘ'sini İngilizce görürdü. Bağlama, `durum` `pending`ten çıkınca.

### İKİ EV — SAPMA KALDI, KURALI YAZILDI (Reader hükmü 3)

**KARAR (plan §0.3'e yazıldı):** *"oyunu anlatan sayfanın evi Server, kabuğu
anlatan sayfanın evi iOS."* `AYNA.json` manifesti sapmayı zaten GÖRÜNÜR
tutuyor (`aynali` 34 · `yerli` 1).

### ⚠ KİŞİSEL AD TARAMASI YANLIŞ POZİTİF ÜRETİYOR (yöntem notu)

`CLAUDE.md` §6'nın taraması alt dize arıyor ve `SideMenuView.swift:382`de
kırmızı yakıyor: o satır, kökü kullanıcının adının ilk dört harfiyle
çakışan bir **Türkçe fiili** (uza-mak, "-ınca" ekiyle) taşıyor. 1.3'ten
kalma (`da8c527b`), benim satırım değil. **Sözcüğün kendisi buraya
yazılmıyor**, yoksa bu dosya her taramayı kırmızıya düşürürdü — kuralı
anlatan metin kuralı ihlal edemez. `grep -w` de kurtarmıyor: `ı`
ASCII kelime karakteri sayılmadığı için sınır orada da eşleşiyor. Doğru
tarama **Unicode kelime sınırlı**dır (`(?<!\w)…(?!\w)`, `re.U`) ve onunla
isabet **0**. Bu oturumda B4.4a commit'i alt dize taramasının isabetiyle
atıldı; isabet sınıflandırıldı ve zararsızdı.

### Bilerek yapılmayan

· Anahtara DOKUNARAK değişim (yukarıda) · B4'ün metinlerinin TR'si: dizeler
`AppLocale.t(anahtar, value: "…")` biçiminde doğdu, yani `.strings`e HİÇBİR
satır eklenmedi ve çeviri gelene kadar İngilizce görünürler (SK kabuğunun
B2/B3'teki deseni). Anahtarlar: `sk.kabuk.classic` · `sk.kabuk.sk` ·
`sk.kabuk.baslik` · `sk.kabuk.aciklama` · `sk.kabuk.kart.*` (beş)

> *düzeltme (denetim M1-B #4, 2026-09-22)*: yukarıdaki borç yalnız B4'ü adlıyordu. **B3'ün ⓘ sayfası kabuk metinleri de `.strings`e hiç girmedi** (`sk.bilgi.*` 2 + `sk.bilgi.canli.*` 4; `SKBilgiSayfasi.swift`, `SKBilgiDugmesi.swift`). Ölçüm (2026-09-22): SK kabuğunun **statik** `AppLocale.t("sk.…")` anahtarı **25**, en `.strings`te karşılığı **0** — B2 (`sk.bar` 4 · `sk.birim` 2 · `sk.cekmece` 2 · `sk.pending` 2 · `sk.rail` 2) + B3 (6) + B4 (`sk.kabuk` 2 · `sk.kabuk.kart` 5). Dinamik üretilen anahtarlar bu sayıya **girmedi, ölçülmedi**. KABUK DİLİ PARTİSİ (M1-E) bu 25'in hepsini tek turda en+tr'ye alır; kapanış koşulu: en/tr `.strings`teki `sk.*` statik anahtar sayısı çağrı sayısına eşit.

· SK çekmecesindeki `FUN · FUN` gibi tekrarlı bölüm başlıkları (B2'den gelir,
B4 kapsamı değil) · Ayarlar'daki Mode bölümü `SettingsSectionTitle`ı
kullanır, yeni bir başlık rolü doğmadı.


## 2026-09-22 · M1-B1 (ikinci yarı) · HAM RENK SÜPÜRMESİ — LITERAL 98 → 17

Kanon dışı ham hex **98'den 17'ye** indi; kalan 17'nin tamamı **bilerek**
kalandır. Ayrıntı ve Reader soruları: `reports/M1-B1-renk-supurmesi.md`.

```
ÖNCE  210 çağrı · TOKEN 46 · LITERAL 98 · KARMA 0 · DINAMIK 66 · ad-hoc 81
SONRA 184 çağrı · TOKEN 101 · LITERAL 17 · KARMA 0 · DINAMIK 66 · ad-hoc  6
```

| kalan | adet | neden |
|---|---|---|
| `SideMenuView.swift` | 6 | ⛔ kapsam dışı (aşağıda borç) |
| `DoctrineAtmosphere.swift` | 6 | ikinci-derece tablo, hükmü Reader'da |
| `ItemTier.swift` | 5 | aynı |

**Süpürme MEKANİK DEĞİLDİ ve öyle yapılmadı.** 81 literalin 65 ayrı değerinin
hiçbiri kanondaki bir token'ın değerine eşit değildi; yani "hex'i adıyla
değiştir" mümkün değildi. Tek dürüst biçim değeri birebir koruyup **ad koymak**
oldu (emsal: bu dosyanın DALGA-1/3 ve K60/K67 turları). **Yaklaşık eşleme
hiçbir yerde yapılmadı** — `787D8F` → `brandMuted` (94A3B8) rengi değiştirirdi.

**Kanıt:** `** BUILD SUCCEEDED **` · **`339 NÖBET, KIRMIZI YOK`** (filo 29s) ·
`kanon_hex_guard` ham kopya **0 = taban 0** · `kanon_disi_hex_guard` **71 → 15** ·
push kancadan geçti, `--no-verify` YOK.

⚠ **BORÇ — `SideMenuView.swift` (6 literal) + `MainTabView.swift` (0 literal).**
İkisine de **dokunulmadı**; M1-B2'nin tek ölçülebilir garantisi bu iki dosyanın
**sıfır satır diff'i** ve süpürme onu sessizce öldürebilirdi. Ölçüldü ve rahat:
`SideMenuView`in dört değeri (`E6EEF0` `B9C7C7` `000304` `6D7E82`) depoda
**başka hiçbir yerde geçmiyor**, yani kanon yasası onları zorlamıyor da.
**Karar M1-B4'te**, Classic kabuğu konuşulurken.

⚠ **DEĞER KORUNUMU ÖLÇÜLDÜ, İDDİA EDİLMEDİ.**
`reports/renk-supurmesi/deger-korunumu.py` → *"55 dosya · 112 değiştirilen
literal/dize · DEĞER KORUNDU"*. Token değerleri elle yazılmadı, `Color.swift`ten
çözüldü (takma ad zinciri dahil). Ayrıca: değiştirilen hiçbir literal **temaya
bağlı** token'a bağlanmadı ⇒ renk **dokuz temanın hepsinde** aynı.

🔴 **GÖRSEL KANIT — HAM PİKSEL-DİFF BU ROTALARDA HÜKÜM VEREMEDİ.** 20 kare
çekildi, üç koşu (önce · sonra · **aynı ikilinin ikinci koşusu**). Gürültü
sinyalden BÜYÜK çıktı: `classic` sinyal %21,60 ↔ gürültü **%28,53**; `sk-pro`
%7,94 ↔ **%11,84**. Sebep ölçüldü: kabuk ekranlarının yörünge halkaları ve
ızgarası **animasyonlu**, ayrıca `createName`in %38'i iOS'un tek seferlik
QuickType perdesi. Bu bir ÖLÇEMEYİŞtir, temiz sonuç değil.
✅ **Yerine animasyondan etkilenmeyen ölçü alındı: süpürülen rengin ekrandaki
PİKSEL SAYISI.** 32 değer × 20 kare: **hepsi birebir aynı.** En büyük ham farkı
veren kare (`sk-train-dojo` %8,94) tam da süpürülen bir rengi **3883 pikselle**
taşıyan karedir ve **3883 → 3883**. Tek istisna `sk-pro`da `0F1A2E` 3→2 px
(o renk orada bir yüzey değil, kenar yumuşatma isabeti).
⚠ Sınır: bu kareler oyunun İÇİNE bakmaz (`tema-kare.sh` sınırı); süpürülen 55
token'ın çoğunun ekranı henüz karneye girmedi — onların kanıtı değer korunumu.

⚠ **İKİ İŞ İSTEMEDEN KAPSAMA GİRDİ, ikisi de `kanon_hex_guard` Y1'in (taban 0)
zorlaması.** (1) Beş değerin ikizi ikinci-derece tablolardaydı → 6 literal
çevrildi; `DoctrineAtmosphere` ve `ItemTier` artık **karma** dosyalardır
(paylaşılan değer token, ayrışan değer ham) ve bu **bilerek**dir: adlandırma
sürüklenmeyi gizlemiyor, görünür kılıyor. (2) Ad verilen altı değerin
`"color": "FF6467"` biçiminde **31 ham dize kopyası** vardı — renk mandalı
bunları hiç saymıyordu (çağrı değil, veri). Nöbetin kendi reçetesiyle altı
`<token>Hex` sabitine bağlandı.

🔶 **AÇIK BORÇ — altı dosyaya `import SwiftUI` girdi** (`ViewModel/` ve
`Service/`). `Color.swift`in kendi hükmü buna karşı uyarıyor: *"Tek bir dize
uğruna oraya SwiftUI sokmak, kusuru düzeltirken mimariyi bozmak olurdu"*
(`KimlikRenkleri` notu). Emsal var (`SignalViewModel`, 13.2) ama emsal hüküm
değildir. **Doğru çözüm:** altı hex `Foundation`-only bir taşıyıcıya alınır,
import'lar sökülür. Ayrı ve küçük bir parti; Reader'a soruldu.

⚠ **YAPISAL KISIT ÖLÇÜLDÜ:** `rdl_token_guard`ın `KANON`u **tek dosyaya
çivilidir** (`Color.swift`). Başka dosyaya konan bir token nöbetin gözünde hâlâ
"kanon dışı LITERAL"dir. Yani önceki turun önerdiği "ayrı saf-veri paleti"
bugün mandalla ÇELİŞİYOR; palet bölünecekse önce nöbetin `KANON` tanımı
çoğullaşmalıdır.

⚠ **BİR NÖBET KIRMIZI YANDI VE GERÇEKTİ:** `cizim_adi_guard` C1 —
`LFAActivityCard`ın `private let lavender` takma adı gradyan listesinde
**çıplak** duruyordu. Takma ad söküldü. Kusur bendeydi: ajanlara "yerel
bildirimi silme" talimatını ben vermiştim.

⚠ **ÖLÇÜLEN İKİ SÜRÜKLENME (düzeltilmedi, Reader'a):** (1)
`DoctrineAtmosphere` yorumu *"FocusChamberEnvironment ile aynı damar"* diyor
ama **dokuz değerin yedisi farklı** (üst duraklar aynı, ara tonlar ayrışmış,
fark her yerde aynı yönde) — kasıt mı kaza mı **ölçülemedi**. (2) Drop
tablosunun "Ancient"ı `FF4500`, kanon `tierAncient` `F97316` — aynı ad iki
değer; "Basic" ise `StreakHubView`da `808080`, `PurchaseScreen`de `.gray`.
İkisi de süpürmeden ÖNCE de böyleydi.

⚠ **`LFAPlayView` combo merdiveni: 15 token ÖLÜ KODA açıldı.** Dosyanın kendi
ölçümü (`:2224`) `fillGradient` için *"Sıfır okuyucu"* diyor — mühürlü ve
çağrısız. Görsel risk sıfır, ama maliyet gerçek; hükmü Reader'a soruldu.

**Yöntem:** üç turda 20 ajan, dosya grupları **ayrık**. Adlandırma ajanlara
bırakılmadı — sınıflama toplandıktan sonra kanon bloğu tek elden yazıldı, çünkü
ayrık dosya grupları çakışmayı önler ama **ad çakışmasını önlemez** (iki grup
`787D8F` ve `8FA3AD` için aynı adı önermişti).

## 2026-09-22 · M1-B3 · ⓘ SİSTEMİ AYAKTA (`SKBilgiSayfasi`, 195 sayfa)

Ray satırındaki ⓘ artık bir sayfa açıyor. **Beş bölüm:** WHAT IT IS · HOW IT
WORKS · IN THIS GAME · TRADE-OFFS · **LIVE VALUES**. İlk dördü M0 taslağının
sırası; beşinci M1-B3'ün eklediği ve taslakta yok.

**Kanıt:** `** BUILD SUCCEEDED **` · **`339 NÖBET, KIRMIZI YOK`** (keşfedilen
339 = koşan 339; filo 32 sn) · iki yeni nöbet mutasyonla kanıtlı ·
kareler `karne/bilgi/` (versiyonlanmaz), yan yana sayfa
`karne/bilgi/karsilastirma.html`.

**Reader kararları (2026-09-22):** K1=A · K2=tek yön · K3=a.

**İÇERİK — 195 sayfa uygulamanın İÇİNDE, ağsız.** `SK/Bilgi/icerik/`: Server'dan
aynalanan 34 grup (191 sayfa) + **yerli** `kabuk.icerik.json` (4 sayfa: ray
pillerinin ⓘ'leri, M0'da doğdu, prototipte karşılığı yok). Ayna iki yönlü
ölçülür (`tools/sk-bilgi/ayna.py`): kaynak değişip kopya kalırsa da, kopya elle
düzenlenip kaynağa işlenmezse de kırmızı — üç mutasyonla kanıtlı.

🔶 **AÇIK BORÇ — YERLİ SAYFALAR K1=A'DAN SAPMADIR (Reader, 2026-09-22).**
Dört kabuk sayfası (`kabuk.icerik.json`) Server'a DEĞİL, iOS'a yerli kondu.
Gerekçe ölçüldü ve **Reader tarafından kabul edildi**: `cikar.mjs` katalog
klasörünü kendi çıktısıyla yeniden yazıyor (index.json dahil) ve
`sk_tr_parite_guard` her EN dosyasına bir TR eşi arıyor — prototipten gelmeyen
bir dosya o iki aracı kırardı.

⚠ **Ama bu, K1=A'nın *"tek kaynak Server"* kuralından bir SAPMADIR ve öyle
yazılır.** Bugün iki ev var: aynalı 34 dosyanın evi Server, yerli 1 dosyanın
evi iOS. **Karar M1-B4'te verilecek** — dil anahtarı iki kataloğu da elleyecek
ve iki evin hükmü o gün birlikte konuşulacak.

⚠ **AYNA NÖBETİ İKİ EVİ AYRI TUTAR** (`tools/sk-bilgi/ayna.py`): manifest
`aynali` ve `yerli` diye İKİ liste taşır. Aynalı dosya kaynağıyla özet
karşılaştırmasından geçer (iki yön: kaynak kaymışsa da, kopya elle
düzenlenmişse de kırmızı); yerli dosya yalnız kendi özetiyle mandallanır ve
manifeste yazılmamış bir yerli dosya da kırmızı yanar. Yani sapma sessiz
değil: bir yerli dosya eklemek manifestte GÖRÜNÜR.

⚠ **TR KATALOĞU ÇEVRİLİ AMA ONAYSIZ — `pending` BAYAT DEĞİL (Reader
düzeltmesi 2026-09-22).** İlk yazımda "bayat bilgi" dedim ve YANILDIM. Ölçüm:
`info-tr` **191/191 dolu** ve **34 dosyanın 34'ünde `durum: pending`** var;
`Server/DURUM.md:146` bunu tek cümleyle söylüyor — *"kapsam doldu, onay
değil."* Yani `pending` bir bakım borcu değil, **bekleyen bir Reader
onayıdır**. Çeviri hazır olduğu için bağlanabilir DEĞİL; onaylandığı için
bağlanır. **Borç:** dil seçimini kataloğa bağlamak, onay geldiğinde.

⚠ **TERS YÖN ÖLÇÜLMÜYOR — M1-E BORCU.** `sk_bilgi_kapsami_guard` yalnız
*"ekranda duran her ⓘ'nin sayfası var"* der. *"Her sayfanın bir düğmesi var"*
bugün sağlanamaz: 195 sayfanın çoğu henüz doğmamış ekranlara ait. Bu satır o
borcun adıdır; nöbetin yeşili onu kapatmaz.

⚠ **`urun` · `urunKarari` · `kararRef` OKUNMUYOR.** Plan §0.3: *"oyuncu
ekranında inşaatçı notu bulunmaz."* M0 taslağı `kararRef`i basıyordu; taslak
basabilir, ürün basamaz. Model o alanları hiç tanımlamıyor — bir `if`
unutulabilir, olmayan bir `let` unutulamaz. `sk_bilgi_kapsami_guard` Y3 çivili.

⚠ **PANEL YÜKSEKLİĞİ ÖLÇÜLDÜ, TAHMİN EDİLMEDİ.** Çıplak `ScrollView` tavanın
tamamını alıyordu; `ViewThatFits(in: .vertical)` da düzeltmedi (karede panel yine
tam tavan boyundaydı — zemin y=640'tan ekran altına, piksel ölçümü). Sebep: sığma
testi alt görünümlere yatay öneriyi iletmiyor. Çözüm: gövde kendi boyunu bir
preference ile bildirir, panel `min(boy, tavan)` olur; okuma **asenkron**
(`root_purity_guard`ın güvenli şekli). Bugünkü boylar: %44 · %54 · %57.

⚠ **KARE ARGÜMANI DEBUG-ONLY (`-sk_bilgi <kimlik>`).** ⓘ karesi bir DOKUNUŞ
ister; `xcrun simctl`in dokunma yeteneği yok ve bu Mac'in `xcode-select`i
CommandLineTools'u gösterdiği için (proje `CLAUDE.md` §9, değiştirilmez) yerel
simülatör sürücüsü de kapalı. Emsal `-kabukProbe` (h.51). Argüman yalnız
katalogda GERÇEKTEN olan bir kimliği açar; RELEASE'te derlenmez.

**Beş nöbet kırmızı yandı, beşi de GERÇEKTİ ve beşi de kapandı:** sessiz arka
plan dokunuşu (`his:[YOK]`, muafiyet 67→68) · tap jesti mandalı (86→87) ·
`strings_doctor` C14 (üç dize `verbatim:` oldu — o metinler `.strings`in değil
kataloğun) · `ios_sozlesme_guard` (paket içi model, tel tipi değil) · üç ölü
bileşen (ikisi bağlandı, biri mühürlendi).

⚠ **`ios_sozlesme_guard`A DÖRDÜNCÜ KÖR NOKTA EKLENDİ.** Her `Decodable` bir TEL
TİPİ değil: `SKBilgiKatalog`ın çözdüğü JSON pakette duruyor. Muafiyet dar —
mühür tipin KENDİ künyesinde olmalı; dosyaya serpiştirilmiş bir mühür komşu
tipleri kapatmıyor (mutasyonla kanıtlı, iki yön).

⚠ **`a11y:[YOK]` MÜHRÜ YAZILDI SONRA KALDIRILDI.** `voiceover_kumanda_guard` o
muafiyetin mandalını ölçüyor (taban 1) ve sayı gerekçesiz büyüyordu;
`tap_a11y_guard`ın ARKA PLAN muafiyeti aynı yüzeyi zaten bedava tanıyor. Bedava
kapı dururken mandal harcamak, mandalı boşa harcamaktı.

✅ **KUM HAVUZU ARIZASI KAPANDI.** Önceki oturumun açık sorusu ("kum havuzunun
içindeki yeşil bir sonraki oturumun ilk koşusunda görülecek") bu oturumda
cevaplandı: `mktemp -d -p "${TMPDIR:-/tmp}"` düzeltmesiyle **339 nöbetin 339'u
koştu**, tek bir *"ÇIKIŞ KODU YOK"* yok.

**Bilerek yapılmayan:** ⓘ yalnız ray pillerinde (5 kimlik) — kart ve satır
ⓘ'leri kendi ekranlarıyla M1-D/E'de doğar · `SKYuzeyDegeri` mühürlü bekliyor
(büyük değer yüzeyleri M1-D) · TR bağlanmadı (yukarıda) · sayfa başlığı rol
tablosunun `kartBasligi`ni kullanıyor (14pt); taslak 24px basıyor ve **rol
tablosunda bir "ekran başlığı" rolü YOK** — bu bir bulgudur, M1-E'de karara
bağlanmalı.

## 2026-09-22 · Koşucunun körlüğü kapandı (~~`nobetler.sh:177`~~ → `nobetler.sh` `GECICI=` satırı)

> *düzeltme (denetim M1-B #64, 2026-09-22)*: başlıktaki satır çapası bayattı (düzeltilen satır c95300e6'da 194'teydi, düzeltme öncesi 177). Çapa artık sembol: satır numarası her düzenlemede kayar.

`GECICI="$(mktemp -d)"` → `GECICI="$(mktemp -d -p "${TMPDIR:-/tmp}")"`.

**Kusur neydi:** çıplak `mktemp -d` macOS'ta geçici yolu
`confstr(_CS_DARWIN_USER_TEMP_DIR)` ile çözüyor ve **`TMPDIR`ı yok sayıyor**.
Kısıtlı bir kum havuzunda o yol yazılamayınca `GECICI` boş kalıyor, her
nöbetin `.kod` dosyası `/` altına yazılmaya çalışılıyor ve **337 nöbetin
337'si** *"ÇIKIŞ KODU YOK — koşmadı"* diye kırmızı yanıyordu.

**Mekanizma ölçüldü, iddia edilmedi** (aynı `TMPDIR` ile iki biçim):
- eski: `mktemp -d` → `/var/folders/.../T/tmp.XXXX` (TMPDIR izlenmedi)
- yeni: `mktemp -d -p "${TMPDIR:-/tmp}"` → `$TMPDIR/tmp.XXXX` (izlendi)

**Koşu sonucu:** `337 NÖBET, KIRMIZI YOK` — ve sayı iddia değil, satır sayımı:
**337 yeşil satır · 0 kırmızı · 0 "ÇIKIŞ KODU YOK"**.

⚠ **Bu koşu kum havuzunun İÇİNDE alınmadı ve bu yazılıyor:** kum havuzu bir
önceki adımda oturum genelinde kapatılmıştı, yani arızanın doğduğu koşul bu
oturumda yeniden üretilemedi. Kanıtlanan şey **mekanizma** (araç artık ortamın
`TMPDIR`ını izliyor) ve **gerileme yokluğu** (337/337 koştu). Kum havuzunun
içindeki yeşil bir sonraki oturumun ilk koşusunda görülecek.

⚠ **Davranış değişmedi:** `TMPDIR` doluysa oraya, boşsa `/tmp`e açılır — ikisi
de `mktemp`in zaten gideceği yerler. Emsal M1-A'daki yol portatifleştirmesi.

## 2026-09-22 · M1-B2 KAPANDI — `sk-b2` → `sk`, uzakta

Reader hükmü: birleştir. **`sk` @ `813d5215`** (merge `--no-ff`, beş commit).
`h.43` ve `h.44` taslaktaki hâliyle **KARARA döndü** (artık açık hüküm değil);
**ray derinlik ekranlarında DURMAZ** — kabuk dünyanın köküne takılı kalır,
M1-E'de ekranlar SK gramerine göçünce yeniden bakılır.

**Kanıt:** `337 NÖBET, KIRMIZI YOK` (keşfedilen 337 = koşan 337) ·
`** BUILD SUCCEEDED **` · push kancadan geçti (`PRE-PUSH GEÇTİ — 30s`),
**`--no-verify` kullanılmadı** · `MainTabView.swift` ve `SideMenuView.swift`
birleştirme sonrası da **0 satır diff**.

⚠ **BİR ÖLÇÜM ALETİ ARIZASI GÖRÜLDÜ VE SINIFLANDIRILDI (2026-09-22).**
Bu oturumun kum havuzu `mktemp -d`yi engelliyor (`/var/folders/...` yazılamaz;
`TMPDIR` ayarlamak yetmiyor, `mktemp` sistem yolunu `confstr` ile çözüyor).
`tools/nobetler.sh` geçici klasörünü ORADA açıyor; açamayınca **337 nöbetin
337'si "ÇIKIŞ KODU YOK — koşmadı" diye kırmızı** yandı. Bu bir ihlal değil,
tam olarak bu deponun adını koyduğu şey: *"bakamadım" ile "ihlal yok" aynı
şekle sahip olamaz* — ve bu kez koşucu doğru cümleyi bastı. Nöbet ve push
kum havuzu dışında koşuldu; yeşil oradan alındı.
**Kalıcı düzeltme önerisi (yapılmadı, Reader kararı):** `GECICI="$(mktemp -d)"`
→ `mktemp -d -p "${TMPDIR:-/tmp}"`. Emsal M1-A'daki yol portatifleştirmesi.

## 2026-09-21 · M1-B2 KABUK AYAKTA (dal `sk-b2`, `sk`ye birleştirme YOK)

Rapor: `reports/M1-B2-kabuk.md`. Kareler `karne/kabuk/` (versiyonlanmaz).

**`MainTabView.swift` ve `SideMenuView.swift` diff'i SIFIR SATIR.** Kabuk
`MainTabView`in içinde bir dal değil, AYRI bir kök (`SKKokKabuk`); seçici
`AppCoordinator.startMainFlow` içinde tek satır (`SKKabukKapisi`). Varsayılan
`.classic` — bugün uygulamayı açan hiç kimse için hiçbir şey değişmedi.

**Yeni:** `CryptoHighway/SK/Kabuk/` 11 dosya · 1.956 satır. 61 çipin **31'i
gerçek bir CH ekranına gidiyor**, 9'u dünya kökü, **21'i henüz yazılmadı** ve
sönük + KAPALI çiziliyor (çalışmayan düğme satılmaz). Çekmece dokuz rayın
tamamını + 41 satırı (6 bölüm + MORE·SK) taşıyor.

**Ölçülen iki risk:** (1) **Tip denetleyicisi** — `-warn-long-expression-type-
checking=300` önce/sonra: 2 ifade sınırın üstünde, ikisi de
`AppleSignInDelegate`, `SK/Kabuk` altında SIFIR. (2) **120 Hz** — simülatörde
45 sn HUD: Classic 60/0,0 ms ↔ SK 60/0,0 ms. 🔴 **Bu kapıyı AÇMAZ:** simülatör
60 Hz'e kilitli ve `OLCUM.md`nin hükmü "Debug/simülatör örnekleri hükümden
düşüldü". **Cihaz yarısı Reader'da.**

**Dokuz nöbet kırmızıya döndü, dokuzu da DÜZELTİLDİ** (`yazi_rolu` eklediğim
yeni yazı rolünü reddetti ve haklıydı — §0.3'te zaten bir rol vardı;
`hedef_alani` 16pt ikonları yakaladı → glif 16, hedef 44; `hesap_kapsam`
enterpolasyonla üretildiği için GÖREMEDİĞİ pil anahtarlarını yakaladı → altısı
düz yazıldı). **İki mandal gerekçeyle hareket etti:** `tap_jesti` 85→86,
`muafiyet` 66→67 — ikisi de çekmecenin arka planı, gerekçe taban dosyalarında.

**Bilerek yapılmayan ve yeşil yazılmayanlar:** beş pil tarafının kökü henüz
yok ve yerlerine yakın CH ekranı KONMADI · ray derinlik ekranında görünmüyor
(kabuk dünyanın köküne takılı; taslakta her zaman duruyor) · Train/Dōjō ve
Pro'da çift chrome · Pro karesinde `SIMULATED` çipi (canlı dil M1-E) ·
törenler SK kökünde yok · Pro pili döngüyü gösterir, doğrudan seçmez
(`CryptoView` dışarıdan coin okumuyor).

⚠ **Sekme çubuğu açık gri ve sebebi ÖLÇÜLDÜ:** üç reçete denendi (onAppear ·
init · Classic'in birebir aynısı), üçü de aynı kareyi verdi — iOS 26+ yüzen
cam çubuğu `UITabBarAppearance.backgroundColor`u yok sayıyor. Classic'in koyu
görünmesi arkasındaki İÇERİKTEN geliyor. Taban iOS 17.6'nın yüzen olmayan
çubuğu için ayar doğru şeydir ama 17.x runtime olmadığı için DOĞRULANMADI.

**Reader'a:** h.43 (pil seçenekleri) ve h.44 (ⓘ) hâlâ açık; yeni soru: ray
derinlik ekranlarında da dursun mu?

## 2026-09-21 · M1-B2 başladı — tasarım notu (kod yok)

Dal **`sk-b2`** (`sk` @ `1f6c6085`). **`sk`ye birleştirme yok**; hükmü Reader
verir. Not: `reports/M1-B2-tasarim-notu.md` (commit `bd125088`).

**İki karar ve gerekçeleri:**
- **SK kabuğu `MainTabView`in içinde bir dal DEĞİL, ayrı bir kök**
  (`SKKokKabuk`), seçici `AppCoordinator.startMainFlow`. Sebep ölçüldü: o
  gövde Xcode 27 pes ettiği için zaten `let` duraklarına bölünmüş durumda ve
  hata eklenen satırda değil zincirin toplamında çıkıyor. Ayrıca bu seçim
  *"Pro temasında Classic kabuk değişmemiş"* kabulünü bir ümit olmaktan
  çıkarıp `git diff --stat`e çeviriyor: **`MainTabView.swift` 0 satır.**
- **Çekmece `ZStack` kardeşi + tek `@State Bool` + Environment kapanışı** —
  `SideMenuView`in bugünkü bağlanma biçiminin birebir aynısı, kökte sıfır yeni
  reaktif kaynak. `.sheet` reddedildi: `root_purity_guard` başlığındaki cihaz
  donması tam olarak "TabView içindeki gövdeye reaktif modifier" desenidir.

**Ölçülen sınırlar (yeşil yazılmayacak iki şey):**
- **`perf_sample` bir CİHAZ kapısıdır** — `OLCUM.md`nin kendi hükmü
  "Debug/simülatör örnekleri hükümden DÜŞÜLDÜ" diyor. Bu oturumun alabileceği
  şey simülatörde aynı sahnede **önce/sonra farkı**; kapı değil. İki sayı ayrı
  başlıkta yazılacak.
- **Kabuk oturum arkasında:** `startMainFlow` yalnız `.signedIn`de koşuyor,
  `sim-probe.sh`ın token yolu bu oturuma kapalı (`secrets/` yasağı). Kareler
  için DEBUG-only `-kabukProbe` **önerildi, yazılmadı** (h.51). Onay gelmezse
  kareler M1-B5'e kalır ve B2 "kabul yarım" diye kapanır.

**Reader'a dört hüküm:** h.43 (pil seçenekleri, taslaktaki öneriyle inşa
edilecek) · h.44 (ⓘ görünür, taslak gibi) · **h.49** Pro'nun kendi tuşu
doğrudan coin döngüsü mü · **h.50** kendi tuşu ilk basışta tepeye mi gitsin
(M0'ın iki kademesi) · **h.51** `-kabukProbe`.

⚠ **Bilerek ertelendi:** ortak tören/overlay host'ları SK kökünde B2'de YOK.
B2'nin teslimi kabuktur; iki kökün törenleri M1-E'nin ayrı kararı.

## 2026-09-21 · Kalan saf çekirdekler (B) — on modül, arayüzsüz

`CryptoHighway/SK/Cekirdek/` altına on dosya daha: **`SKArcade`** (tur ·
havuz · uzlaşma · seri · ikramiye), **`SKLig`** (ELO · lig basamakları ·
düello/royale puanı), **`SKMergeFall`** (tahta, birleşme zinciri, düşüş
hızı, gold), **`SKKesimTakvimi`** (gün/hafta/ay anahtarları, kapanış
günleri), **`SKSeriGold`**, **`SKZar`** (commit-reveal), **`SKIslemKaydi`**
(kanonik dize + HMAC imza doğrulama), **`SKAjanKomut`** (takas ayrıştırıcı),
**`SKDeneme`** (30 dakikalık yol), **`SKParcacik`** (fizik; çizim yok) ve
**`SKHash`**.

**Kanıt: `sk_cekirdek_guard` 6 bölüm · 4.224 alan · prototip ≡ Swift.**
Node prototipin kendi kaynağını koşturuyor, `swiftc` çekirdeği derliyor,
karşılaştırma alan alan. `xcodebuild` `** BUILD SUCCEEDED **` ·
**336 nöbet kırmızı yok**.

⚠ **Bir mutasyon vektörün KÖR olduğunu gösterdi ve vektör düzeltildi.**
Merge Fall'ın komşu sırası (önce ALT, sonra sol/sağ/üst) kuralın parçası;
sırayı bozan mutasyon ilk senaryoda **hiçbir farka yol açmadı** — yani o
kural ölçülmüyordu. Düşen tuşun hem altında hem solunda aynı kademeden
komşu olan ikinci bir senaryo eklendi; şimdi sıra bozulunca tahta farklı
çıkıyor (mutasyonla kanıtlı). Ölçmeyen bir vektör, olmayan bir vektördür.

⚠ **Üç şey bilerek taşınmadı:** deneme yolunun 15 adımının başlık/gövde
metinleri (oyuncu metni — dil katmanıyla M1-C/E'de), forge engel cümleleri
(karar taşındı, cümle değil), ve bot/sahte oyuncu üreten hiçbir şey
(`arcadeBoard`, `duelOpponent`, `royaleBots` …). `SKArcade` havuzu
DIŞARIDAN alır: 2.0'da havuz gerçek oyuncuların koyduğundan doğar.

## 2026-09-21 · Nöbet koşucusu bütçenin altına indi (D · birinci yarı)

**Filo 27 sn** (bütçe 30). Ölçümler ve ne yapıldığı:
- **`sk_cekirdek_guard` 31 sn → 0,5 sn.** Süresinin tamamı `swiftc`'ti
  (22-25 sn; `-O` ile `-Onone` arasında fark yok — maliyet tip denetimi).
  **Derleme önbelleği** kondu: anahtar bütün girdilerin özeti (çekirdek
  dosyaları + harness + swiftc sürümü). ⚠ **Atlanan şey DERLEME, denetim
  değil:** ikili her koşuda çalışır, prototip her koşuda koşturulur,
  karşılaştırma her koşuda yapılır. **Mutasyonla kanıtlı:** `SKSeriGold`
  tavanı 60 → 61 yapılınca nöbet yeniden derledi ve kırmızı yandı.
- **`olu_ekran_envanteri` 24 sn → 0,33 sn.** Her TİP için her DOSYAYI
  yeniden tarıyordu (~700 × ~750 = yarım milyon regex). Tek geçişte sayıma
  çevrildi; aranan desen aynı (`\b(\w+)\s*\(`). **Hüküm değişmedi:**
  çıktı dosyası önce/sonra `diff` ile **birebir aynı**.
- **Süre raporu eklendi:** filo kendi duvar saatini ve en pahalı üç nöbeti
  basıyor (`⏱ filo 27s · en pahalı: stok_gorsel_guard 20s · …`). Bütçe
  aşıldığında "nereye gitti" sorusunun adresi var artık.
- ⚠ **Kalan taban `stok_gorsel_guard` (20 sn):** saf Python'da PNG piksel
  çözüyor; hızlandırmak görüntü çözümünü yeniden yazmak demek. Bugün
  dokunulmadı — filo zaten bütçenin altında.

**Drift betiği (koruma kuralı 5) — `scripts/drift.sh`, salt okunur.**
Eski remote'u fetch edip `sk`de OLMAYAN commit'leri dal dal listeler.
Üç katman koruma: yalnız `git fetch` (push/cherry-pick/çalışma ağacı yok),
başlamadan **`eski`nin push URL'si `no_push` mu** diye ölçer (değilse
çalışmayı reddeder — mutasyonla kanıtlı), `--no-tags`. Ağ yoksa ya da fetch
düşerse **ÖLÇÜLEMEDİ (çıkış 2)** der; "drift yok" demez. **Cherry-pick
ETMEZ:** hangi commit'in alınacağı hükümdür (emsal M1-A7).
**Bugünkü ölçüm:** IOS 4 dal · 92 commit (`feat/gorsel-deneyim` 72,
`feat/ev-ekrani` 18 — ikisi de M1-A7'de hükme bağlanmıştı; `k1-ultimate-1m`
ve `surum/1.2.1` birer commit). Server 2 dal · 8 commit
(`asc-gonderim-kapisi` 7 — ikisi M1-A7'de alınmıştı, kalanlar 1.3 defteri).
**Tabanımız `inis/gorsel-1`de drift YOK.** Betik Server'a da kondu.

🔴 **FİLO YEŞİLİ YARIŞA BAĞLIYMIŞ — ve bir kırmızıyı gizliyormuş.**
`tools/nobetler.sh` sonuç dosyalarını **basename** ile adlandırıyordu; iki
nöbetin adı aynı olunca (`tools/feel/doktrin_sesi_guard.py` ve
`tools/i18n/doktrin_sesi_guard.py`) `.kod` dosyaları birbirini EZİYORDU: son
biten kazanıyor, ötekinin sonucu sessizce kayboluyordu. Ölçüldü: filo
"336 KIRMIZI YOK" derken `i18n/doktrin_sesi_guard` tek başına **1**
dönüyordu; pre-push aynı ikiliyi bazen "2 KIRMIZI" diye basıyordu. Yani
yeşil rapor, iki sürecin bitiş sırasına bağlıydı.
**Düzeltildi:** sonuç dosyası adı YOLDAN türer (`tools_i18n_…`), ve ad
çakışan nöbet raporda YOLUYLA görünür. Gizlenen kırmızı böyle göründü.

**Gizlenen kırmızı 1.3'ten mirastı ve düzeltildi:**
`purchase.fault.ownedElsewhere` EN/TR değerleri "Apple ID" / "Apple kimliği"
diyordu; nöbet Apple'ın güncel adını ("Apple Account" / "Apple Hesabı") şart
koşuyor. Dizeler 1.3 hattında 28ec37a9 ile değişmiş, kendi kapılarını
kırmış ve filo bunu görmemişti. İki değerde yalnız ADLANDIRMA düzeltildi;
cümlenin gerisine dokunulmadı. **Eski ajana bildirilecekler listesine eklendi.**

⚠ **`dolar_isareti_guard` iki dosyayı yakaladı ve beyaz listeye gerekçeyle
girdiler:** `SKParcacik`ın tuş konfetisi karakterlerinde `"$"` glifi var
(klavye kapağına basılı, fiyat değil — emsal `MatrixRainView`), `SKAjanKomut`
ise oyuncunun YAZDIĞI `$1,250` biçimini okuyan bir desen taşıyor. İkisi de
ekrana para yazmıyor.

## 2026-09-21 · Saf çekirdek portları (arayüzsüz)

**(a) `SKKlavyeDuzeni.swift` — klavyenin saf düzeni.** 5 satır · **61 tuş** ·
birim 56 · boşluk 6 · kenar 22 · sütun 15 · çene 44 → 884×368; dalga
katsayısı 55 ms/birim, parlama 110 ms; genesis kazıması ve çatlak yolları.
Yerleşimde elle yazılmış koordinat YOK: x satır içinde biriken birimden,
y satır sırasından türer.

**Kanıt — iki taraf da KOŞTURULDU:** `tools/numbers/sk_cekirdek_guard.py`
prototipin kendi `.ts`/`.tsx` kaynağını node ile çalıştırıp referans üretir
(`tools/sk-cekirdek/referans-uret.mjs`), çekirdeği `swiftc` ile derleyip
harness'i koşturur ve **alan alan** karşılaştırır: **810 alan · prototip ≡
Swift**. Üç yasa: Y1 tazelik (depodaki referans prototiple aynı mı),
Y2 eşlik, Y3 vakum (karşılaştırılan alan sayısı tabanın altına düşemez).
**Mutasyonla kanıtlı:** dalga katsayısı 55 → 56 yapılınca 165 fark, geri
alınınca yeşil. `xcodebuild` `** BUILD SUCCEEDED **`.

> *düzeltme (denetim M1-B #35, 2026-09-22)*: "165 fark" o günün sayısıdır; alan sayısı büyüdü, bugün aynı mutasyon **181** fark veriyor (`tools/numbers/sk_cekirdek_mutasyon.py` M3). Kırmızı tutuyor, sayı bayattı.

⚠ **Kaynak salt okunur.** Üretici üç yere bakar ve repo içindeki dondurulmuş
klonu tercih eder (`SatoshisKeyboardApp/`, `src` ağacı kilitli klasörle
**bire bir aynı** — `diff -r` ile doğrulandı); kilitli klasör yalnız son
çare. Böylece nöbet başka bir makinede de koşar, eski ajanın mutlak-yol
körlüğü tekrarlanmaz.

⚠ **`KeyboardArt.tsx` bir React bileşeni** ve node onu olduğu gibi
çalıştıramaz (CSS + parçacık ithalleri). Üretici dosyanın **JSX öncesi
bölgesini keser** ve değerlendirir; kesim yeri çıpalarla doğrulanır
(`const ROWS` · `const PLACED` · `const U` · `ENGRAVED` · `CRACKS`), çıpa
kayarsa üretici durur — sessizce yanlış sayı üretmez.

**(b) `SKSesSentezi.swift` — on altı sesin saf üreticileri.** Dosya yok,
sentez var: girdi sample rate + tohum, çıktı `[Float]`. `fx/audio.ts`in
matematiği satır satır taşındı (rezonatör, zarflar, faz biriktiriciler,
`render`ın tepe normalleştirmesi ve **float32 yuvarlaması**).

**Kanıt:** **2.897 alan · prototip ≡ Swift** (16 sesin her birinin uzunluğu,
tepesi, ortalama mutlağı, ilk 32 · son 32 · her 512'nci örneği). Ses
bölümünde tolerans 1e-6 — iki taraf da float32'ye yuvarlıyor ve V8 ile
libm'in `sin`i son ULP'de ayrışabilir; 1e-9 istemek ölçüyü matematiğe değil
kütüphane sürümüne bağlardı. Yedi anlamlı basamak eşlik hâlâ bir port
hatasının sığamayacağı kadar dar.

⚠ **Gürültü determinist olmak zorundaydı:** 16 sesin 10'u `Math.random()`
kullanıyor. Kaynak dışarıdan veriliyor — ölçümde `SKMulberry32` (üreticinin
JS tarafında `Math.random`ın yerine geçen aynı üreteç), üründe sistem
rastgeleliği.

⚠ **Sentez SIRASI sözleşmenin parçası:** prototip 16 sesi TEK akıştan,
sırayla üretir; `click`in tükettiği sayılar `thock`un göreceğini kaydırır.
Bu yüzden eşlik `kitiUret()` ile ölçülür. **İki mutasyonla kanıtlı:**
`fire`ın kura/gürültü sırası ters çevrilince 270 fark; sentez sırasında
`click ↔ thock` yer değiştirince 132 fark.

**(c) `SKUyanisVuruslari.swift` + `SKSaat.swift` — uyanışın çizelgesi.**
**13 vuruş** (`Landing.tsx` `ORDER` sırası), **12 tablo satırı**
(`onboarding-beats.ts`, sunum paneli) ve **9 adlandırılmış zamanlama**
(`T_LINE1` 300 · `T_LINE1_END` 2500 · `T_LINE2_END` 3700 · `T_PROMPT` 4000 ·
`WAKE_MS` 900 · `AI_DELAY_MS` 1000 · `OFFER_AFTER_AI_MS` 900 ·
`RESULT_TO_BOARD_MS` 1800 · `BOARD_TO_CONNECT_MS` 5200).

⚠ **12 mi 13 mü — ikisi de doğru, ayrı şeyler sayılıyor.** Tabloda 12 satır
var; `BeatId` tipinde bir tane daha: **`waking`**. O bir satır değil bir
GEÇİŞ — tuşa basıldığı an başlar, 900 ms sonra `awake`e düşer ve sunum
panelinde atlanacak bir "an"ı yoktur. Bu ayrım uyanışın tek oyuncu-tetikli
anıdır; nöbet farkın TAM OLARAK `waking` olmasını şart koşuyor.

**`SKSaat`** iki zamanı ayrı tutar: **duvar saati** (sunucuyla hizalanır —
`GET /sk/time` bu iş için doğdu; gidiş-dönüşün yarısı eklenir) ve **tek yönlü
süre** (monoton; geri sayım ve vuruş ilerleyişi bunu okur). Saatin kendi
kaynağı YOK: `Date()` çağırmaz, dışarıdan alır — kendi kaynağını okuyan saat
sınanamaz. Hizalanmadıysa `hizalandiMi` false ve bu SAKLANMAZ.

⚠ **Metinler taşınmadı** (`LINE1`, `LINE2`, `AI_LINE`): oyuncunun okuduğu
metin dil katmanı kararıyla M1-C'de doğar. Çizelge metinsiz de ölçülebilir.

⚠ **Etiket metinleri taşınmadı — ve bunu bir nöbet söyledi.** İlk yazımda
sunum tablosunun 12 cümlesi ("9 s · LONG or SHORT") Swift'e girdi;
`strings_doctor` C12 mandalı **5 → 17** oldu. Haklıydı: dil katmanından
geçmemiş bir literal çeviriye de erişime de kapalıdır. Çekirdeğin ihtiyacı
cümle değil AN — cümle sunum paneliyle birlikte M1-C'de doğar. Swift artık
kimlik + saniye taşıyor, mandal 5'e döndü.

**Kanıt:** `sk_cekirdek_guard` **2.945 alan · prototip ≡ Swift**; yeni
`tools/numbers/sk_anatomi_guard.py` (M1-C iskeleti) A1 sıra · A2 tablo ·
A3 zaman yasalarını tutuyor. **A4 kareler bugün ÖLÇÜLMÜYOR ve bunu söylüyor**
— `-skBeat` kareleri M1-C'de doğar, son tarih 2026-12-31 (kendiliğinden
açılır). **Üç mutasyonla kanıtlı:** `waking` silinince A1 kırmızı, `WAKE_MS`
900 → 1000 olunca A3 kırmızı, `strikeResult` saniyesi 27 → 26 olunca A2
kırmızı.

**(d) Kural vektörleri — `SKKlavyeMerdiveni` · `SKForge` ·
`SKPerpsKotasyon` · `SKOdul`.** Prototipin test vektörleriyle aynı
girdi-çıktı: merdiven **2.490 seviye / 2.486 KEYS basamağı**, forge **2.496
basamak** (10 Standard + 2.486) ve basamak bedelleri/ihtimalleri, perps
kotasyonu (ücretler, kayma, teminat, **likidasyon fiyatı**), harmonik ödül
(H₁₀₀ ≈ 5,1874; 100 sıranın toplamı **tam 625 KEYS**).

⚠ **Fun/Ranked — play/craft değil.** Sayılar değişmedi, ad değişti (plan §0.3
KARAR); eşleme kodda yazılı (`SKMod.prototipAdi`) ki "aynı girdi" derken
hangi girdi olduğu görünsün.

⚠ **Cümleler taşınmadı, KARARLAR taşındı.** Prototipin `capProblem`ı oyuncuya
İngilizce cümle döndürüyor; çekirdek `SKForgeEngeli` enum'u döndürür (hangi
engel, hangi sayıyla). Cümle dil katmanıyla M1-D'de doğar — (c)'de ölçülen
aynı gerekçe.

⚠ **Demo parametreleri ADIYLA demo:** `SKForgeParametreleri.prototipDemo`
prototipin `DEMO.forge`udur, ürün eğrisi değil; 2.0'ınki sunucudan gelir (M2).
`keysFirst` uydurulmaz, kalibre edilir (iki tam eğri 317 günde bitsin diye).

**Kanıt:** `sk_cekirdek_guard` **3.336 alan · prototip ≡ Swift** (dört bölüm:
düzen · ses · vuruşlar · kurallar). **Mutasyonla kanıtlı:** bakım oranı
0,002 → 0,0021 yapılınca 6 fark (likidasyon fiyatları dâhil), Primal bandı
1250 → 1249 seviye olunca 11 fark (2490 → 2489, 2486 → 2485).
⚠ **Bir nöbet portu düzeltti:** `asagi_yuvarlama_guard` para/eşik
bağlamında YÖNSÜZ `.rounded()` yasaklıyor — varsayılan bir karar değil bir
kazadır. Yön açıkça yazıldı ama **aşağı değil**: prototipin `Math.round`u
yarımı yukarı atar, bedeller pozitiftir, `toNearestOrAwayFromZero` onunla
bire bir aynı. Aşağı yuvarlamak oyuncunun lehine olurdu ama iki taraf
ayrışırdı; ekonomiyi değiştirmek bir port turunun işi değil.

`xcodebuild` `** BUILD SUCCEEDED **`.

## 2026-09-21 · M1-B1 · tema token katmanı (adım 1/3)

**Dal:** `sk` · **Derleme:** `** BUILD SUCCEEDED **` (Xcode 27 · iPhone 17 ·
iOS 27.0 · Debug) · **Nöbet:** `✅ 334 NÖBET, KIRMIZI YOK` ·
`rdl_token_guard`: LITERAL 98 = taban 98, KARMA 0 = taban 0.
**Rapor (tablolar + piksel farkı):** `reports/M1-B1-token-katmani.md`.

**Ne yapıldı:** `Color.swift` · `Font.swift` · `RDLOlcu` · `RDLYazi`
tema-indeksli oldu. Yeni: `SKTema.swift` (dokuz tema × 14 renk rolü + yazı
üçlüsü + 7 ölçü rolü; `Color(hex:)` ÇAĞIRMAZ — çağırsaydı literal mandalı
~130 artardı) ve `TemaYonetici.swift` (tek imleç; `-sk_tema <ad>` argümanı →
`UserDefaults` → varsayılan `.pro`). Araçlar: `tools/ortak/rdl_tokenlari.py`,
`scripts/tema-kare.sh`.

**Kabul — Pro değişmedi (ölçüldü, iddia edilmedi):** beş auth ekranında
(`start` `signIn` `createAccount` `createUsername` `forgotPassword`) repo
kapısında (Δ>2/255) fark **%0,0000**. Δ>0'da üçü **bit düzeyinde aynı**;
ikisinde 31 piksel Δ=1 — ve **aynı derlemenin iki koşusu da aynı iki ekranda
aynı 31 pikseli** oynatıyor: sinyal = gürültü.

**Default kareleri de çıkarıldı ve Pro'dan ayırt edilemiyor — sebebi
ölçüldü:** auth zincirinde temaya bağlı token'lardan yalnız `brandCyan`
geçiyor (18 çağrı; öteki sekizi 0) ve Default'un vurgusu da `#2DD4A8`.
**Vakum kapısı:** aynı ekran Simple temasında %0,2618 oynuyor, tema DEBUG
izinden de okundu (`[tema] yürürlükte=simple`). Yani araç kör değil.
⚠ Kimlik arkasındaki yüzeyler (Activity/Terminal/Pro) **ölçülemedi**:
kareleri Firebase custom token ister, token `secrets/`ten doğar ve o klasör
bu oturumun kendi izin kapısıyla kapalı. M1-B5 karnesi Reader'ın yoluyla.

**11 nöbet kırmızıya döndü, 11'i de DÜZELTİLDİ — istisna açılmadı.**
Altısı aynı kusurdandı: `static let <ad> = Color(hex: "…")` deseni altı
ayrı nöbetin içine KOPYALANMIŞTI; tek şekil değişikliği altısını birden
kör etti. Şekil bilgisi artık `tools/ortak/rdl_tokenlari.py`de tek yerde.
Ötekiler: `kanon_hex` (kanon artık iki dosya — palet de kanon; saf
beyaz/siyah kapsam dışı), `kap_zemini` (`let|var`), `yazi_rolu` (yedi yeni
rol kaydı), `tipografi_alfabesi` (serif dalı **kaldırıldı** — pakette serif
yok, düz `.system` marka sesine üçüncü alfabe sokuyordu), `hesap_kapsam`
(`sk_tema` → CİHAZ kapsamı), `anayasa_kapi_kaydi` (yeni betiğin başlığındaki
GEREK numarası betiği "kapı" sandırmıştı — numara söküldü).
Kırmızıların **hepsi bizimdi**: değişiklik `git stash`lenip ölçüldü, 11'i de
önce yeşildi.

**Açık hükümler Reader'a:** (1) açılış teması `.pro` mu Default mı (bugün
`.pro`, çünkü katman bugünü bozmamalı); (2) **h.47** Default'ta kazanç
rengi; (3) sekiz tema fontu pakette yok (boyut + telif kararı); (4) canlı
tema değişimi Ayarlar anahtarıyla tamamlanır (M1-B4).

**Ham renk süpürmesi YAPILMADI — sebebi ölçüldü, rapor:
`reports/M1-B1-ham-renk-sinifla.md`.** Planın "149 ham nokta"sı
2026-05-10'un donmuş fotoğrafı; bugünün tablosu **98 literal / 36 dosya**.
Ve süpürme mekanik değil: **98'in 97'sinin kanonda aynı değerde karşılığı
YOK** (tek isabet `LFAPlayView:2214` FFFFFF, o da combo merdiveninin
basamağı). Yani ortada kopya değil **adı olmayan 97 renk** var; token'a
taşımak isim koymaktır — kit sözlüğü, yani M1-B2/B3 ve Perşembe'nin işi.
Zorlanınsa iki kötü sonuçtan biri çıkardı: renkleri mevcut rollere
yaklaştırmak (Pro'da piksel oynar, bu turun kabulü çiğnenir) ya da 97 hex'i
kanona olduğu gibi dökmek (kanon tasarım dili olmaktan çıkar). Mandal
**98 = taban 98**, artmadı. Sınıflama Perşembe'nin girdisi olarak yazıldı
(kademe merdiveni 28 · sahne atmosferi 28 · para/piyasa 12 · tek tük 18 ·
dövüş 6 · **çekmece 6 — dokunulmadı**, Reader'ın "dokunma" listesinde).

**Sıradaki:** Server hazırlığı (`GET /sk/bootstrap`, `GET /sk/time`,
`SK_*` bayrak seed'i, `tests/sk` iskeleti — hepsi kapalı bayrakla).

## 2026-09-21 · M1-A kapanışı

**Dal:** `sk` @ `0a196425` — **uzakta değil** (aşağıya bak).
**Derleme:** `** BUILD SUCCEEDED **` (Xcode 27, generic iOS Simulator, Debug).
**Nöbet:** 334 nöbet · **4 kırmızı** (73 → 22 → 7 → 4).
Sınıflama ve gerekçeler: `reports/M1-A-nobet-siniflamasi.md`.

**Yapılanlar (M1-A4):** sürüm 2.0/2001, bundle ID değişmedi; API tabanı
`SK_API_BASE`ten (üretim adresi Debug ikilisinde yok — ölçüldü); ATS'e
`NSAllowsLocalNetworking`; kancalar kurulu; cherry-pick `c0a88402` gereksiz
çıktı (içerik tabanda, `tek_atis_devam_guard` yeşil).

**Körlük temizliği:** nöbet filosu eski ajanın ev dizinine mutlak yolla
bakıyordu. 27 + 11 dosyada yollar `Path.home()` ile portatif yapıldı,
worktree-tek adaylar depo köküne genelleştirildi, beklenen adlar
`tools/ortak/sunucu_koprusu.sh` ile symlink olarak kuruluyor (Server, IOS ve
RN; RN **kilitli referansa** bağlanır, 2.0 çatalına değil).

**M1-A7 birleştirmesi:** `feat/gorsel-deneyim` çözüldü, derleniyor ve
**`birlesme/gorsel-deneyim`** dalında duruyor — `sk`ye alınmadı, çünkü
merged ağaç bir yasayı çiğniyor ve üç mandalı kırıyor (ayrıntı o commit'in
mesajında ve `reports/M1-A7-birlestirme-provasi.md`de). `feat/ev-ekrani`
alınmadı (Reader hükmü).

> *düzeltme (denetim M1-B #62, 2026-09-22)*: plan §0.5 M1-B satırı bu daldan **"sonraya bırakılan iki parça"** (VitrinView · ReaderNisani) diye söz ediyor; eksik sayıyor. Dalın `sk`de olmayan tam envanteri (ölçüm: `git diff --stat sk...birlesme/gorsel-deneyim`, 18 dosya, +1109/−6):
>
> | kalem | dosyalar | sahibi |
> |---|---|---|
> | VitrinView | `NewComponents/Pulse/VitrinView.swift` | M1-E (dosya bazında) |
> | ReaderNisani Live Activity | appex (`ReaderNisani/*` 3 dosya) · `ReaderNisanAttributes` · `ReaderNisanYonetici` · kancalar `AppDelegate` +7 · `AppCoordinator` +17 · `Info.plist` +2 · kanıt karesi `K47-KANIT-island-nisani.png` | Reader (Apple App ID adımı) |
> | `tipografi_guard` + `tipografi_taban.txt` | sk'ye girerse **19 ihlal** (denetim ölçümü); `tipografi_alfabesi_guard` ile çakışması **ölçülmedi** | M1-E |
> | `pulse_cekirdegi_guard` | sk'deki `pulse_agaci_guard` ile karşılaştırılmadı | M1-E |
> | `TrueMindViewModel` K32 `readerNod` · K36 `gateChanged` post'ları | sk'de dinleyici var, post yok | M1-E |
> | `promotion_guard` iki hedef düzeltmesi · `rdl_token_guard` +6 | `tools/perf/promotion_guard.py` · `tools/numbers/rdl_token_guard.py` | M1-E |
> | `VIZYON-GORSEL.md` · `.claude/plans/selam-bubbly-quiche.md` | belge | Reader |
>
> **Dal bu liste kapanmadan silinmez.** Plan §0.5 satırının aynı düzeltmesi rapordadır (plan bu oturumun dosya kapsamı dışında).

## AÇIK İSTİSNALAR (Reader hükmü 2026-09-21 · kalıcı istisna yok)

Her biri kendi koşuluyla ölür ve gerekçesi HER KOŞUDA ekrana basılır.

| # | Nöbet | Neden | Kendiliğinden kapanma koşulu |
|---|---|---|---|
| 1 | `anayasa_kapi_kaydi_guard` · GEREK-0697 | Anayasa kaydı esastır; anma `kapi_iddiasi_kapisi.py`nin DOCSTRING'inde, 2026-09-08 düzeltmesinin örneği olarak | GEREK-0697 bir kapının **KODUNA** yazıldığı an düşer (`_kodda_mi()`; yorum/docstring sayılmaz). Mutasyonla kanıtlı. *Düzeltme (denetim M1-B #30, 2026-09-23):* satır yalnız GEREK-0697'yi adlıyordu; koddaki muafiyet altı kimlik taşıyordu. Reader altısını da onayladı (0030 · 0123 · 0697 · 1378 · 2932 · 3691). **Mandal:** en çok 6, onaysız yedinci KIRMIZI (mutasyonla kanıtlı) |
| 2 | `build_borcu_guard` | 1.3 treninin kuralı; "398 yap" koruma kuralı 3'ü çiğnetir. 2.0'ın ilk telefon karnesi M1-B5 | Ağaçta `TestFlight N` (N ≥ 2000) commit'i doğduğu an düşer — ilk 2.0 yüklemesi kapıyı geri getirir |
| 3 | `kare_uyumu_guard` | `karne/` versiyonlanmaz; kareler `-uiProbe` koşusuyla doğar, taze klon tanımı gereği kırmızı | Kareler doğarsa dal hiç çalışmaz; doğmazsa **2026-10-05**'te kırmızı yanar (14 gün, koda yazılı) |
| 4 | `lfa_only_launch_kapisi` (Server) · yalnız Y2 | Üretim operasyon kapısı; canlı sunucu okuması koruma kuralı 1'e aykırı. Y1 (kod) her koşuda koşar | `--prod`/`--kanit` ile çağrılınca ya da `SK_YAYIN_HAZIRLIGI=1` ortamında düşer. Mutasyonla kanıtlı. |
| 5 | `kaynak_haritasi_kapisi` (Server) · 2 gönderme | `fazlar/00-INDEKS.md`in andığı `YERLESIM-TABLOSU.md` ve `anatomi-tuvali/SPEC.md` **1.3 arşividir**, 2.0'ın tasarım girdisi değildir (Reader 2026-09-21); eski hesaptan başka hiçbir şey alınmaz | `fazlar/00-INDEKS-2.0.md` doğduğu an (M1-B'de 2.0 kendi kaynak haritasını yazınca) ya da **2026-10-05**. İkisi de mutasyonla kanıtlı. |
| 6 | `sahipsiz_yuzey_kapisi` (Server) · taban 0 → **2** | Taban **bayat kopyada** ölçülmüştü (`~/Documents/CryptoHighwayIOS` = main @ 36f8aff3); köprü 2.0 klonunu gösterince gerçek göründü. `TallySeridi` ve `FootingSerit` **1.3 bileşenleri** (2026-09-14, `inis/gorsel-1`), anayasa o gün sonrası güncellenmedi | 2.0 yüzey haritası bu ikisini **sahiplendiğinde taban 0'a iner** (M1-E iş listesinde). **Mandal çalışıyor:** üçüncü sahipsiz yüzey KIRMIZI (mutasyonla kanıtlı) |
| 7 | `defter_kapisi` K7 (Server) · tek boş anahtar | `defter-hukumleri.jsonl`in 990 kaydından **249'u eski şemada** (`id` yerine `indeks`); K7 `id` okuduğu için hepsi tek boş anahtara çöküyor. 1.3 defteri arşivdir, düzeltilmez | Kimliği **olan** bir yetim ya da boş anahtarlı kayıt **249'u aşarsa** muafiyet düşer (mutasyonla kanıtlı). Eski ajana bildirilecekler listesinde |
| 8 | `nobet_vakum_kapisi` · taban 5 → **6** | `anayasa_kapi_kaydi_guard` boş ağaçta 'temiz' diyor: konusu ağaç dışında (`~/.claude/plans/piksel/anayasa.json`). 2026-09-21'de "tam onarım M1-B'de" diye açıldı, tutulmadı (denetim #33) | Nöbetin hükmü iOS ağacına bağlanınca KÖR 5'e iner, taban aynı commit'te 5'e çekilir. **Koda yazılı:** `GECICI_YUKSELIS` — **2026-10-05**'te ya da sahibi körlükten çıkınca KIRMIZI. Mutasyonla kanıtlı (`tools/nobet_vakum_mutasyon.py`, 4/4). Onarım #30 kararına bağlı |
| 9 | `dizi_nesri_sayimi` · `VERI_HAVUZLARI` (`catlaklar`, `kazima`) | *düzeltme (denetim M1-B #37, 2026-09-22)*: muafiyet yalnız commit mesajındaydı, bu tabloda yoktu. `catlaklar` SVG yol verisi, `kazima` Bitcoin genesis bloğunun alanları (`SKKlavyeDuzeni.swift`); ikisi de çevrilmez | Muafiyet ad + dosya + **içeriğin biçimi** üçünü birden ister ve her koşuda yeniden ölçülür: havuza bir cümle girer ya da havuz dosyası değişirse düşer. Kanıt: `7d6e28f8` mutasyonu (49 → 53 → 49). Reader isterse "istisna değil, düzeltme" satırına taşınabilir |
| 10 | `sk_anatomi_guard` · A4 (13 uyanış karesi) | Uyanış ekranı M1-C'nin işi; `karne/skbeat` henüz boş. Pencere denetimde bulundu (#32): 2026-12-31'e kadar sessiz yeşildi ve bu tabloda yoktu | 13 kare doğunca kendiliğinden ölçer; doğmazsa **2026-10-05**'ten sonra KIRMIZI (koda yazılı). Mutasyonla kanıtlı (`sk_anatomi_mutasyon.py` M4). M1-C kapanış listesine: *"A4 ✅ 13 kare görülmeden kapanmaz"* |

**Çözülen (istisna değil, düzeltme):** `sirada_test` — kök sebep ortam bağımlıydı: `KOKLER`'deki sunucu kökü eski makinenin `.claude/worktrees/kusak-0` yoluna çiviliydi, 2.0 klonunda yok; kök çözülmeyince `tools/plan/...` bir üst basamaktan **iOS ailesine** yazılıyordu. Kök artık deponun kendisi (worktree varsa ayrıca eklenir, eski makinede davranış aynı). **14/14 sınav geçti.**

**Eski ajana bildirilecekler:** (1) `~/.claude/plans/defter-hukumleri.jsonl` — 249 kayıt `id` yerine `indeks` taşıyor, `defter_kapisi` K7 hepsini tek yetim sayıyor. (2) `tools/plan/bayat_avi.py` — sunucu kökü worktree yoluna çiviliydi; depo kökü + worktree biçimine çevrildi (bizim çatalda).

**Mandal hareketleri (gerekçeleri commit'lerde):** vakum tabanı 6 → 5 (`bef8b268`) → 6 (`b91bedf3`); android park `rn_src_dosya` 719 → 716 (`d6d970d9`).

## ⏸ Push'u bekleten tek kırmızı

`kapi_damgasi_kanitli_guard` — GEREK-1295'in kanıtı `.claude/settings.json`;
dosya henüz yok. İçeriği önerildi (yalnız kısıtlayan 20 kural, sıfır yeni
izin: `--no-verify`, force push, `eski`ye push, `secrets/` ve `.env` okuma,
`tools/prod-yaz` çalıştırma, ssh/scp/pm2, üretim adresine curl/psql).
**Reader onayı bekleniyor; onaylanınca dosya kurulur, nöbet yeşile döner ve
push normal yoldan gider.** `--no-verify` kullanılmadı.

## Nöbet: 334 nöbet · 1 kırmızı (73 → 22 → 7 → 4 → 1)
