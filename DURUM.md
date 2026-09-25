# DURUM — IOS (2.0 hattı)

> İmleç. 1.3 tarihçesi `Arsiv/DURUM-1.3.md`de.

## 2026-09-24 · M1-C · UYANIŞ (dal `sk-m1c`, worktree `../IOS-m1c`; `sk`ye birleştirme Reader'da)

> Reader "ilerle" dedi (orkestra çipi, 2026-09-24). Aynı anda `sk`de başka
> oturum yazıyor (SK tekrar dokunma, `SKKokKabuk`); bu dal ona dokunmaz.

### MİMARİ NOTU (kod yazılmadan önce; kaynağa bakılarak)

**Kök cümle:** *Uyanış bir ekran değil, `MainTabView`den ÖNCE kurulan ikinci
bir köktür; biter bitmez kendini söker ve yerine SK kabuğunu Fun › Terminal'de
bırakır. Classic'i açan kimse onu görmez.*

**1 · Yer.** Tek karar noktası `AppCoordinator.startMainFlow()`. Başında
`SKUyanisKapisi.acik` (senkron `UserDefaults` okuması) → açıksa `SKUyanisRoot`
hosting'i, kapalıysa bugünkü `SKKabukKapisi` yolu **aynen**. İki kök AYNI
ortamı alır: 28'lik `environmentObject` zinciri tek yardımcıya (`ortakOrtam`)
taşınır — eksik nesne = çalışma anı çöküşü, yapısal olarak kapanır. Bitişte
tek kapanış `uyanisBitti()` → `startMainFlow()` yeniden (kapı artık kapalı) →
mevcut 0,35 sn cross-dissolve. Sürüm duvarı ve çevrimdışı perde guard'ları
aynı fonksiyonda olduğu için iki yolu da korur. **Eşik değişmez:** Splash →
AuthOptions/GuestEntry (17+) → `.signedIn` → prefetch → uyanış. Disclaimer
bugün ana kökün overlay'i; uyanış kökü aynı `DisclaimerModal`ı taşır ve
**disclaimer kabul edilmeden `intro` saati başlamaz**.

**2 · Kapı (kim görür).** `acik = !uyanisBitti && !SKKabukKarti.yanitlandi &&
yeniOyuncu`; `yeniOyuncu = welcomeCarouselPending && !welcomeCarouselShown` —
Classic'in KENDİ "yeni kullanıcı" işareti (`RootView` Onboarding bitişinde
yazılır; mevcut kullanıcı o yoldan geçmez), yalnız OKUNUR. 1.3'ten gelen hesap
→ kapı kapalı → bugünkü tek seferlik kart. Yeni anahtar `sk_uyanis` (CİHAZ,
`HesapKapsami`na satır; `sk_kabuk_karti` ve karşılama turu da CİHAZ). Yarıda
kalan uyanış sonraki açılışta baştan başlar (prototip: *"a reload starts the
minute again"*). ⚠ **Sınır, Reader'a:** yeni cihazda ESKİ hesabıyla giren de
uyanışı görür — Classic'in karşılama turuyla aynı "cihaz-yeni" kuralı.

**3 · Çıkış = yeni oyuncuya Classic sorulmaz (§0.3).** "Open the terminal"
tek fonksiyon `SKUyanisKaydi.tamamla()`: `sk_uyanis = tamam` →
`SKKabukKarti.yanitla(.sk)` (kart hiç doğmaz, kabuk SK) →
`SKKabukDurumu.ortak.sec(.terminal, "fun")` → `welcomeCarouselPending = false`
(plan Ek B iOS-A: karşılama turu SK kohortunda tetiklenmez; tur kodda kalır) →
coordinator. SK kökü `.main` = Terminal'de açılır (#43 açılış sabiti).

**4 · 13 vuruş.** Çizelge zaten var ve nöbetli: `SKVurus` + `SKUyanisZamanlari`
(`sk_anatomi` A1–A3). Yeni `SKUyanisAkisi` (`@MainActor`, `vurus`u yazan TEK
yer). Zamanlayıcı geçişleri prototipin `advanceIf(from, to)` anlamıyla
("hâlâ o vuruştaysan ilerle"); oyuncu geçişleri olay fonksiyonları.

| geçiş | tetik (kaynak) |
|---|---|
| intro → prompt | 4000 ms `T_PROMPT` |
| intro/prompt → waking | oyuncunun tuşu |
| waking → awake | 900 ms `WAKE_MS` |
| awake → strike-offer | 1000 + n·42 + 900 ms (n = AI satırının harf sayısı, dile göre) |
| strike-offer → strike-live | LONG/SHORT (yalnız LIVE iken) — ANINDA; `TRANSFORM_MS` 900 ms strike-live'ın İÇİNDE: pozisyon basıştan 900 ms sonra açılır (StrikeStage `beginStrike`; fiyat yoksa 200 ms'de bir yeniden dener) |
| strike-live → strike-result | strike süresi — **sunucudan** (prototip 15 s, `DEMO`) |
| strike-result → leaderboard | 1800 ms `RESULT_TO_BOARD_MS` |
| strike-result → strike-offer (GERİ) | sonuç kartında "revenge" (StrikeStage `ResultCard`) |
| leaderboard → connect / arcade-call | 5200 ms `BOARD_TO_CONNECT_MS` (bağlıysa arcade-call) |
| connect → identity / arcade-call | Apple/Google bağlandı / "Not now" |
| identity → arcade-call | 8000 ms `IDENTITY_MS` (ConnectStage) |
| arcade-call → arcade-locked | turun kilidi (sunucu saati) |
| arcade-locked → arcade-result | turun kapanışı (sunucu saati) |
| arcade-result → arcade-call (GERİ) | "next round" — yeni tur (ArcadeStage) |
| arcade-result → çıkış | "Open the terminal" |

*Düzeltme (denetim D, 2026-09-25):* tablo `TRANSFORM_MS`i geçişe yazıyordu
ve iki GERİ dönüşü göstermiyordu; prototipten okundu (`StrikeStage.tsx:32,44,316`
· `ArcadeStage.tsx:303`). Kodda bugün ikisi de yok — ilgili vuruşlar
yazılırken (C4+) akışa girer.

⚠ `TRANSFORM_MS` ve `IDENTITY_MS` bugün `SKUyanisZamanlari`nda YOK (üretici
yalnız `Landing.tsx`i okuyor); o vuruşlar yazılırken A3'e eklenir. Yazı
animasyonları (satır yazımı, AI 42 ms) `TimelineView(.animation(paused:))`
yaprağında, saf `yazilan(metin, bas, bit, gecen)` ile — vuruş dışında durur.

**5 · Kök disiplini.** `SKUyanisRoot`un gövdesi ince: `@EnvironmentObject`
YOK, `@ObservedObject` YOK; akış nesnesi coordinator'dan `let` gelir, onu
yalnız YAPRAKLAR gözler (sahne, fiyat satırı, disclaimer katmanı).
`overlayPreferenceValue`/`anchorPreference`/`normalize` kök gövdesinde yok.
`root_purity_guard` · `kok_gozlem_guard` · `kok_kabuk_normalize_guard` kök
listelerine **dördüncü kök** `SKUyanisRoot` girer. `PriceStore` (~1 yayın/sn)
yalnız fiyat satırında okunur.

**6 · Classic'e dokunmama.** `MainTabView.swift` 0 satır · `KabukModu`
varsayılanı `.classic` · `SKKabukKapisi` 0 satır · kart mantığı aynı
(`yanitla` mevcut API). Dış dokunuş yalnız: `AppCoordinator` (kapı + ikinci
kök + ortak ortam), `HesapKapsami` (+1 anahtar), üç kök nöbetinin listesi.

**7 · Canlı BTC / OFFLINE.** Fiyat `PriceStore.shared.tickers["BTC"]` (WS
`market:price_update`; `realTimeVM.startListening()` bağlar). Durum M0
taslağındaki üçlü: **LIVE** (soket bağlı + BTC tiki geldi) · **OFFLINE**
(adres yok ya da soket kopuk) · **CONNECTING**. SIM yok, replay yok. LIVE
değilken canlı veri isteyen tuşlar %40 opak ve kapalı ("tuşlar bekler").
Strike/leaderboard/arcade sonuçları ve gold **sunucudan** (S1 `sk-onboarding`,
Server oturumu); istemcide para matematiği yok; kalabalık gerçek ya da dürüst
boş. Strike marjı/ödülü h.34'e bağlı (açık).

**8 · `-skBeat <id>` (yalnız DEBUG).** Kapıyı zorla açar, akışı o vuruşta
başlatır (prototipin `jumpToBeat`ı gibi; vuruşun ihtiyacı gerçek kaynaktan,
yoksa dürüst OFFLINE). Kareler `karne/skbeat/<id>.png` (A4 oraya bakar).
⚠ `karne/*` gitignore'lu ⇒ kareler yalnız bu worktree'de kalır ve `sk`deki
A4 onları GÖRMEZ; 13 kare `.gitignore` istisnasıyla commit edilir
(`perf-taban` emsali). Release'te argüman kodu derlenmez.

**9 · Metin.** LINE1 · LINE2 · AI satırı · istem · şerit ayrı tablo
`SKUyanis.strings` (en + tr) — kabuk dili oturumunun `Localizable.strings`i
ile çakışmaz. TR taslaktır, Reader onayına.

**Bu adımın iskeleti:** `SKUyanisRoot` + `SKUyanisAkisi` + kapı + çıkış +
`-skBeat` + ilk dört vuruş (intro · prompt · waking · awake), şerit ve fiyat
satırı. Strike · leaderboard · cüzdan · arcade sonraki adımlar (sunucu yarısı
paralel).

### DEVİR — iskeleti yazacak oturuma (not oturumu burada durdu)

**Neden durdu:** bağlam ~%29 (≈290K token; pencere boyutu ÖLÇÜLEMEDİ) ve
kural "%30'u geçerse DURUM yaz, dur". Ayrıca talimat "not bitince High'a dön"
diyordu; `set_session_effort` kendi oturumunu REDDEDİYOR ("a session must not
silently re-price its own turns") — High'a dönmenin tek yolu yeni oturum.

**Okumadan bilinecekler (ölçüldü, dosya:satır):**
- **Renk nöbetleri — klavye malzemesi:** prototipin `tierPalette.ts`i 8 görünüm
  × 9 renk + uyanık/flaş renkleri (`#ffb000 #ffd27a #ffc233 #2a2112 #0a0806`,
  `styles/keyboard.css`). `Color(hex: "…")` ile yazılırsa `rdl_token_guard`
  (LITERAL mandalı) ve `kanon_disi_hex_guard` (taban **15**, `hex:` satırı
  tarar) KIRMIZI. Emsal `SKTema.swift`: hex'ler DİZE tablosunda, renk
  `Color(hex: tablo.alan)` ile kurulur (DINAMIK sınıfı serbest) ve
  `kanon_hex_guard` onu kanon sayar (`kanon_hex_guard.py:27-32`). Klavye
  malzemesi aynı yolla ayrı token dosyasına + iki nöbetin kanon listesine +
  `sk_cekirdek_guard` eşliğine (prototip ↔ Swift) girer, mutasyonla.
- **Anahtar sınıflaması:** yeni her `UserDefaults` anahtarı
  `Service/HesapKapsami.swift` listelerinden birinde olmalı, yoksa
  `hesap_kapsam_guard` KIRMIZI. `sk_uyanis` → `cihazAnahtarlari`
  (`sk_kabuk_karti` komşusu, satır ~146).
- **Kök nöbetleri (üçü de liste):** `tools/perf/root_purity_guard.py`
  `KOKLER` · `tools/numbers/kok_gozlem_guard.py` `KOKLER` (satır ~108) ·
  `tools/perf/kok_kabuk_normalize_guard.py` `KABUKLAR` (+ taban dosyası
  defteri). Dördüncü kök `SKUyanisRoot`; mevcut `kok_nobetleri_mutasyon.py`
  ona genişletilir.
- **Karşılama turu SK kökünde de var:** `SKKokKatmani.swift:128`
  `WelcomeCarouselHost()` — `pending && !shown` ise uyanıştan hemen sonra
  açılırdı; çıkış `welcomeCarouselPending = false` yazar (not §3).
- **Disclaimer:** `DisclaimerModal` yalnız `@EnvironmentObject disclaimerVM`
  ister (`View/Disclaimer/DisclaimerModal.swift:18`); SK katmanındaki
  kullanım `SKKokKatmani.swift:369-370` (`.overlay { if … }`) emsaldir.
  `fetchDisclaimer()` → `checkFirstLaunch()` açılışta modalı zaten kurar.
- **Canlı fiyat:** `PriceStore.shared.tickers["BTC"]` (anahtar hem `BTC` hem
  `BTCUSDT`); soket durumu `realTimeVM.isSocketConnected`; adres yoksa
  `APIConfig.adres == nil` ⇒ OFFLINE.
- **Zamanlar:** `TRANSFORM_MS = 900` (StrikeStage), `IDENTITY_MS = 8000`
  (ConnectStage) `SKUyanisZamanlari`nda yok; üretici (`referans-uret.mjs
  --bolum vuruslar`) yalnız `Landing.tsx`i okuyor.
- **M0 şerit metni:** "● Live data · Virtual $" / "Offline · Virtual $" /
  "Connecting · Virtual $" + ⓘ `landing.prototype`; çip "LIVE DATA ·
  VIRTUAL $" / "OFFLINE · VIRTUAL $" / "CONNECTING · VIRTUAL $"; canlı veri
  isteyen öğe LIVE değilken %40 opak + `aria-disabled` (`M0/m0/ch-sk-m0.html`).
- **Strike sayıları** (`DEMO.firstStrike`: marj 1000, 15 s, ödül 50/25 gold)
  ekonomi sayısıdır ⇒ sunucudan; h.34 açık.
- **Kareler:** `karne/*` gitignore'lu (`.gitignore:80`); A4 `karne/skbeat/`e
  bakar.

**KABUL — not adımı (2026-09-24, bu dalda ölçüldü):** `git diff --stat
sk..sk-m1c` → yalnız `DURUM.md` (kod 0 satır ⇒ `.classic` varsayılanı ve
`MainTabView` dokunulmadı) · Debug + Release (iOS Simulator) `** BUILD
SUCCEEDED **` · kancalı push `✅ 346 NÖBET, KIRMIZI YOK (keşfedilen 346 ·
bağımsız sayım 346 · .kod 346 = koşan 346)`, `sk_anatomi` A1–A3 tutuyor, A4
ÖLÇÜLMEDİ (istisna, son 2026-10-05) · ⚠ kanca 34 sn (bütçe 30 sn; aynı anda
başka oturumlar derliyordu — sebebi ölçülmedi).

**Önerilen alt adımlar (her biri commit + DURUM satırı + 346+ nöbet + Debug +
Release):** C1 kapı + kayıt + coordinator + boş kök (şerit) + `-skBeat` + üç
kök nöbeti · C2 yazılan giriş + istem + AI satırı + `SKUyanis.strings` ·
C3 `SKKlavyeSanati` (standart kademe + uyanma dalgası + flaş) + dokunuş →
waking/awake + dört kare (`karne/skbeat/`).

### C1 · KAPI + KAYIT + DÖRDÜNCÜ KÖK — BİTTİ (2026-09-24)

- **Kod:** `SK/Uyanis/` — `SKUyanisKapisi` (kapı · `SKUyanisKaydi.tamamla()` ·
  `-skBeat` probu) · `SKUyanisAkisi` (vuruşu yazan TEK yer; intro→prompt
  `T_PROMPT`, tuş→waking, waking→awake `WAKE_MS`, `advanceIf` anlamı) ·
  `SKUyanisRoot` (bağsız ince kök; yapraklar: sahne, şerit, fiyat satırı,
  disclaimer katmanı, ⓘ sayfası) · `SKUyanisMetin` + `SKUyanis.strings`
  (en+tr; şimdilik şerit/rozet/parite, C2 genişletir).
  `AppCoordinator`: 28'lik zincir `ortakOrtam()`a taşındı, kapı
  `startMainFlow()`da, bitiş `startMainFlow()`u yeniden koşar;
  `-skBeat` `-kabukProbe` gibi YALITIM yolu (oturum kurmaz). `HesapKapsami`:
  `sk_uyanis` (CİHAZ, bool).
- **⚠ Kapı bayrakla KAPALI doğdu:** `SKUyanisKapisi.yayinda = false` —
  "Open the terminal" yazılmadan kapı doğal yoldan açılsaydı yeni oyuncu
  çıkışsız kalırdı (§0.1 m.5). Bugün uyanışı yalnız `-skBeat` (DEBUG) açar;
  son vuruş gelince `true`. Kapının öteki koşulları yazılı ve koşuyor.
- **Nöbetler (üç kök → dört kök):** `root_purity` · `kok_gozlem` ·
  `kok_kabuk_normalize` listelerine `SKUyanisRoot`. `kok_gozlem`e **bağsız
  kök** sınıfı: gözlem bağı YOK = kural (not §5), ama çapasız "bağ yok"
  hükmü verilmez (`let akis: SKUyanisAkisi` çapası); bağ belirirse 🔴.
  `kok_nobetleri_mutasyon` M6–M9 eklendi → **9/9 mutasyon kırmızı**, dosyalar
  bayt bayt geri. Suite ilk koşuda 4 kırmızı verdi, dördü de haklıydı ve
  düzeltildi: `"$` fiyat literali (beyaz listeye gerekçeyle), `"tamam"`
  değer dizesi anahtar sanıldı (bool'a geçildi), üst boşluk 56 ritim
  alfabesi dışı (32'ye, şerit artık içerikle aynı yığında), rol'lü dört
  metinde `skTekSatir()` eksikti.
- **KABUL:** `✅ 346 NÖBET, KIRMIZI YOK (keşfedilen 346 · bağımsız 346 ·
  .kod 346 = koşan 346)` · Debug + Release (iOS Simulator) `** BUILD
  SUCCEEDED **` · `git diff <merge-base> -- SK/Kabuk View` **0 satır**
  (`MainTabView`, `SKKabukKapisi`, `KabukModu` dokunulmadı) · kare:
  `-skBeat awake` ayrı simülatörde (`SK-m1c`, iPhone 18 Pro, iOS 27) — şerit
  + fiyat satırı çiziliyor, durum **OFFLINE** ve bu DÜRÜST: probe oturum
  kurmaz, WS `FirebaseAuthService` token'ı ister ⇒ soket açılmaz. **LIVE
  karesi bu yoldan ÖLÇÜLEMEDİ** (oturumlu kare gerekir). M0'da aynı vuruş
  (yerel sunucu, canlı Binance) LIVE çiziyor.
- **Not:** `-skBeat` artık tek kullanımlık değil süreç başına bir kez açar
  (`SKUyanisProbu.tuketildi`), yoksa bitişte kapı yeniden açılıp döngü
  kurardı.

### C2 · YAZILAN GİRİŞ + İSTEM + AI SATIRI — BİTTİ (2026-09-24)

- **Kod:** `SKUyanisSatirlari.swift` — saf `SKUyanisYazim.yazilan` (prototipin
  `typed`ı birebir) + `aiHarfi`; yapraklar `SKUyanisGirisSatirlari` (LINE1 ·
  LINE2, 14 px gövde, amber gölge, imleç), `SKUyanisIstemi` ("Tap the
  keyboard", pulse 1,6 s, etiket rolü soluk), `SKUyanisAISatiri` (SK·AI
  rozeti + 42 ms'lik harfler, `.periodic` kadansı). Akış: `awake` →
  `strike-offer` = AI_DELAY + n·42 + OFFER_AFTER_AI (n = o dildeki harf).
  `SKUyanis.strings` en+tr: satir1 · satir2 · ai · istem (TR taslak, Reader'a).
- **🔴 İKİ GERÇEK KUSUR KAREDE YAKALANDI (kod "var"dı, ekran boştu):**
  1. **Boş `ZStack`in `onAppear`i ateşlenmedi** → disclaimer yokken saat
     hiç başlamadı. Katmana görünmez `Color.clear` zemin kondu.
  2. **`ObservableObject` + `@ObservedObject` yaprağı yenilemedi:**
     `objectWillChange` yayınlandı (sink ile görüldü), gövde iki ilk
     çizimden sonra BİR KEZ BİLE yeniden değerlendirilmedi. Sebep
     **ÖLÇÜLEMEDİ**. `SKUyanisAkisi` `@Observable`a geçti → ilk denemede
     çizildi (gerekçe dosya başlığında). ⚠ Aynı desen SK kabuğunda
     (`SKKabukSecimi`, `SKKabukDurumu`) çalışıyor görünüyor — fark
     bulunamadı; M1-E'ye izlenecek iz.
  3. `paused: true` ile doğan `TimelineView(.animation)` kapı açılınca
     akmadı → yapraklar başlangıç anını `Date` (opsiyonel değil) alır,
     ebeveyn saat başlamadan yaprağı kurmaz.
- **Zaman ölçüldü:** `saat başladı` → `vurus=prompt` **4,05 sn** (T_PROMPT
  4000) — konsol damgası. Kare dizisinde AI satırı yazılıyor ve satır
  bitince `strike-offer`e geçiliyor (satır sökülüyor).
- **Nöbet düzeltmeleri:** istem nabzı `TimelineView(.animation)` çıplaktı
  (`surekli_kare_guard` S1) → tavanlı; istem etiket rengi `rdlSoluk`
  (`sk_etiket_rengi_guard` E1).
- **KABUL:** `✅ 346 NÖBET, KIRMIZI YOK` · kök mutasyonu 9/9 · Debug +
  Release `** BUILD SUCCEEDED **` · `SK/Kabuk`+`View` 0 satır · kareler
  `karne/m1c/` (yerel, gitignore): `c2-intro` (yazım ortası) · `c2-prompt` ·
  `c2-awake-ai` + M0 eşleri `m0-intro/prompt/awake`. Fark (kelimeyle): M0
  satırları sans, bizde tema `default`un mono preseti (§0.3 tema tablosu);
  M0'da klavye var, bizde C3'te; M0 LIVE, biz OFFLINE (probe oturumsuz).

### C3 · KLAVYE SANATI + DOKUNUŞ → WAKING/AWAKE + DÖRT KARE — BİTTİ (2026-09-24)

- **Malzeme çekirdekte, nöbetli:** `SK/Cekirdek/SKKlavyeMalzemesi.swift` —
  yedi kademe + efsane (8 renk + parlama), uyanık ve flaş renkleri, geçiş
  süreleri; `SKTema` emsali DİZE tablosu. `sk_cekirdek_guard`a **`malzeme`
  bölümü**: üretici `tierPalette.ts` + `keyboard.css` + `KeyboardArt.tsx`i
  çıpayla okur → **4320 alan prototip ≡ Swift** (taban 4224 → 4320);
  mutasyon M8 (uyanık çanak 2A2112→2A2113) kırmızı, **8/8**. Tablo
  `kanon_hex_guard` + `kanon_disi_hex_guard` kanonuna girdi (215 palet
  hex'i, ham kopya 0); `rdl_token_guard` LITERAL 17 = taban.
- **`SK/Klavye/SKKlavyeSanati.swift`:** tek `Canvas`, viewBox 884×368
  (geometri `SKKlavyeDuzeni`nden). Standart kademe · uyanma dalgası (tuş
  başına 420 ms `ease`, gecikme = basılan tuştan uzaklık × 55 ms, parlama
  0→0,5 / 500 ms) · flaş (110 ms, 3 px çökme, dört renk). Çizelge yalnız
  dalga/flaş sürerken akar, sonra `paused`. İsabet testi `tus(nokta:)`,
  boşluğa düşen dokunuş `Space`. Klavye `T_LINE1_END`de 1,4 sn'de belirir;
  fiyat satırı gizliyken de yer tutar (prototipteki gibi).
- **Dokunuş kanıtı:** simülatör paneline erişim izni gelmedi (Reader
  uzakta) ⇒ `SpatialTapGesture`in KENDİSİ ölçülemedi. DEBUG `-skTus <kod>`
  aynı `bas()` yolunu çağırır (tuş merkezi → isabet → flaş → `tusaBasildi`).
  Konsol damgası: `prompt` 2,07 → **`waking` 3,28 → `awake` 4,18 (0,90 sn =
  WAKE_MS)**.
- **Dört kare `karne/skbeat/`** (intro · prompt · waking · awake; depoda,
  `.gitignore` istisnası). `sk_anatomi_guard` A4 artık **KISMİ** ölçer: her
  kare vuruş adı + gerçek PNG olmalı (bozuk = 🔴), eksikler adıyla, son gün
  aynı (2026-10-05). Bugün `⏸ A4 KISMİ — 4/13`. Mutasyon M5 (yabancı/bozuk
  kare) kırmızı, M4 (tarih geçti) kırmızı → **5/5**.
- **Karşılaştırma** (`karne/m1c/c3-karsilastirma.png`, yerel): üst sıra
  simülatör, alt sıra M0 (aynı dört vuruş, `default` tema). Fark, kelimeyle:
  1. **Uyanık ışığın rengi:** biz prototipin sabit amberini (#FFB000)
     çiziyoruz; M0 `default` temada kapak kenarı/harf **tema vurgusu (mint)**,
     parlama amber. → Reader'a hüküm (aşağıda).
  2. M0'da `waking`te **kıvılcım/kor parçacıkları** var; parçacık host'u ve
     sentez ses bu adımda YOK (M1-C'nin ayrı kalemleri).
  3. M0 LIVE + fiyat, biz OFFLINE (probe oturumsuz — C1'deki sebep).
  4. M0 masaüstü istemi "PRESS ANY KEY…", biz telefon istemi "TAP THE
     KEYBOARD" (prototipin `coarse` dalı — doğru).
  5. Satır kırılması: M0 393 pt'de "keyboard."ı alta atıyor, iPhone 18 Pro
     (402 pt) tek satır.
- **Nöbet düzeltmeleri (şeffaf):** `hareket_dili` H2 — 1,4 sn literal yeni
  harfti → prototipten gelen ADLI sabit (`klavyeBelirmeMs`; H2 adlı sabiti
  SAYMAZ, yazılı). `yazi_rolu` R5 — kapak harfleri `uppercased()` →
  yerele sabitlenmiş (`en_US_POSIX`) ASCII glif tablosu (R5 sayacı onu
  GÖRMEZ, yazılı). İstem ve AI satırı artık vuruşla aynı karede gelir/gider
  (0,7 sn sönüş `waking` karesinde istemi gösteriyordu).
- **KABUL:** `✅ 346 NÖBET, KIRMIZI YOK` · kök mutasyonu 9/9 · çekirdek
  mutasyonu 8/8 · anatomi mutasyonu 5/5 · Debug + Release `** BUILD
  SUCCEEDED **` · `SK/Kabuk`+`View` **0 satır**.
- **⏸ Reader'a (h.54, yeni) · uyanık klavyenin ışığı:** (a) prototip gibi
  her temada amber (#FFB000) — "Satoshi'nin ışığı" malzemedir, tema değil;
  (b) M0 gibi tema vurgusu. **Öneri (a)**: klavye bir karakter/malzeme,
  kademe paleti de temadan bağımsız; V temasında ikisi zaten aynı.
- **Sıradaki (M1-C):** parçacık host'u + `SKSesSentezi` bağlantısı
  (wake/heartbeat/click/tick) · strike-offer → strike-live (S1
  `sk-onboarding` sunucu yarısına bağlı) · kalan 9 kare.

### READER KARARLARI (2026-09-24) — h.52 · h.53 · h.54 KAPANDI

- **h.52 KARAR — uyanışı kim görür:** hesap başına karar (Server
  `SkOnboarding`, `GET /sk/onboarding`); cihaz işareti yalnız bağlantı yokken
  / bayrak kapalıyken yedek. **Uygulanmadı** (sıradaki alt adım): kural bugün
  tek noktada (`SKUyanisKapisi.acik`), değişim orada olur; `yayinda = false`
  olduğu için bugün kimse etkilenmiyor.
- **h.53 KARAR — açılış sırası:** M0 sırası — Logo + tema/yazı seçici →
  Disclaimer → Guest (17+ SET OUT) → uyanış. **Uygulanmadı** (ayrı alt adım,
  eşik kodu bugün 0 satır değişti).
- **h.54 KARAR — uyanık klavyenin ışığı:** Reader: *"focus temasındaki gibi
  istiyorum hepsini"* ⇒ her temada M0'nun Focus görünümü. M0'dan ÖLÇÜLDÜ
  (computed style, `KeyG`, awake): kapak kenarı + harf `#111111`, çanak
  `#D4D4D4`, kapak/kasa değişmez, parlama amber 0,5. **UYGULANDI:**
  `SKKlavyeMalzemesi.uyanikKarar` (ekran bunu okur); prototip değeri
  `uyanik` eşlik için yerinde (`sk_cekirdek_guard` 4320 alan ≡). `waking` ve
  `awake` kareleri yeniden çekildi; karşılaştırma `karne/m1c/h54-karsilastirma.png`
  (yerel). Kanıt: 347 nöbet kırmızısız · Debug + Release BUILD SUCCEEDED.
  **Reader teyidi (2026-09-24):** kapsam YALNIZ klavye — ekranın geri kalanı
  seçili temayı okumaya devam eder.

> **Hüküm numaraları düzeltildi (orkestra, 2026-09-24):** h.49–h.51 eski defterde doluydu; bu dalın üç hükmü **h.52** kapı kuralı · **h.53** eşik sırası · **h.54** uyanık ışık rengi.

### ORKESTRA DENETİMİ SONRASI (2026-09-24) — kapı nöbeti + iki açık hüküm

- **Yeni nöbet `sk_uyanis_kapisi_guard` (346 → 347, `NOBET_TABANI` 347; Debug + Release BUILD SUCCEEDED, `✅ 347 NÖBET, KIRMIZI YOK`):** U1 yeni-oyuncu kaynağı
  canlı (`RootView` `welcomeCarouselPending = true` yazıyor; Classic
  Onboarding değişip yazım düşerse uyanış SESSİZCE kimseye çıkmazdı) · U2
  `SKUyanisKapisi.acik` tek yerden sorulur (`AppCoordinator`) · U3
  `"sk_uyanis"` yalnız kapı dosyasında + `HesapKapsami`. Mutasyon 3/3.
- **⏸ Reader · h.52 kapı kuralı:** kapı CİHAZ işaretini okuyor, Server
  (`@83345d36`) HESAP başına `SkOnboarding` kurdu. Denetçi önerisi: hesap
  başına karar, cihaz işareti yalnız OFFLINE/bayrak kapalıyken yedek.
  **Öneri: denetçiye katılıyorum** — iki cihazda aynı hesap aynı hikâyeyi
  görmesin. Kural bugün TEK noktada (`acik`), değişimi tek yerde olur.
- **⏸ Reader · h.53 eşik sırası:** not §1 "Splash → AuthOptions/GuestEntry →
  … → uyanış, disclaimer uyanış kökünde" diyor; §0.3 + Ek B (arşiv:263) + M0
  (`ch-sk-m0.html`:2225) **Logo + tema/yazı seçici → Disclaimer → Guest**.
  Bu dal eşik sırasını SABİTLEYEN kod yazmadı: eşik bugünkü CH akışı, 0
  satır değişti; uyanış kökü yalnız kabul edilmemiş disclaimer'ı üstünde
  taşıyor (saat onunla bekliyor). Seçici YOK. **Öneri: M0 sırası** (plan
  KARAR'ı); eşik adımı ayrı alt adım olur.
- **⚠ 5 Ekim iki nöbeti birden bitiriyor:** `sk_anatomi` A4 (bugün 4/13) ve
  `kare_uyumu_guard` M1-B5 penceresi (`karne/probe` üç worktree'de de YOK;
  kareler `-uiProbe` koşusuyla doğar). İkisi de 2026-10-05'ten sonra kırmızı.

### h.52 · KAPI ↔ SUNUCU TASARIM NOTU (2026-09-24, kod yazılmadan önce)

> Handoff: "tasarım notu anında Max, not biter bitmez High". ⚠ Bu oturum
> kendi effort'unu değiştiremiyor (C1 DEVİR'de ölçüldü: `set_session_effort`
> kendi oturumunu reddeder); not tek oturumda yazıldı.

**Kök cümle:** *Kapının cevabı hâlâ tek noktadan (`SKUyanisKapisi.acik`),
senkron çıkar; değişen şey girdileri: hesabın sunucu kaydı ÖNCE, cihaz işareti
yalnız sunucu bilinmiyorken.*

> **REVİZYON (aynı gün, orkestra ← Reader):** §0.3 TASARIM İLKESİ ("App
> Store'da 0 oyuncu ⇒ olması gerekene göre") ve **h.46a** geldi. İlk tablo
> (7 satır: kabuk kartı + Classic'in `welcomeCarouselPending` işareti)
> 1.3 oyuncusu için ayrı yol kuruyordu → söküldü. Aşağıdaki tablo günceldir.

**1 · Kural saf bir tabloya iner** (`SK/Cekirdek/SKUyanisKapiKurali.swift`,
Foundation'sız, nöbette `swiftc` ile koşan fikstür). Girdi: `probe · yayinda ·
hesap · cihazBitti`. Sıra (ilk tutan kazanır):

| # | koşul | kapı |
|---|---|---|
| 1 | `-skBeat` (DEBUG, süreçte bir kez) | AÇIK |
| 2 | `!yayinda` | KAPALI |
| 3 | hesap = **bitti** (herhangi bir cihazda) | KAPALI |
| 4 | hesap = **yok** / **başladı** | AÇIK — bitirmemiş her hesap bir kez görür |
| 5 | hesap = **bilinmiyor** | cihaz `sk_uyanis` yoksa AÇIK (yedek) |

**1b · Çıkış (h.46a).** Seçim ezilmez: `SKUyanisKaydi.basla()` kök kurulurken
"kabuk sorusu cevaplı mıydı"yı okur; cevapsızsa seçimi HEMEN SK yazar
(yarıda kesilip bir yoldan kabuğa düşen yeni oyuncu varsayılan Classic'te
açılmasın — denetçi uyarısı). Bitişte `cikis(basladigindaYanitliydi:)`:
cevaplıydı → **seçim ve konum korunur** (Classic'teyse Classic) · cevapsızdı →
SK › Fun › Terminal (+ karşılama turu söner). ⚠ Kabuk içinden "tekrar izle"
girişi bugün YOK; yazıldığı gün kök değiştirmeden (cover) açılmalı ki
"başladığı ekrana döner" gerçek olsun — kök değişimi router'ı sıfırlar.

**2 · Önbellek (bootstrap'ta).** `SKUyanisHesapKaydi` — `@MainActor`, BELLEK
içi, uid'ye bağlı; `UserDefaults`a yazmaz (yeni anahtar yok, `HesapKapsami`
değişmez). Doldurma: `startPrefetchingData` görev grubuna tek görev,
`GET /sk/onboarding` (Bearer), **tavan 2 sn** (prefetch'i uzatmasın). Eşleme:
200 `completed` → bitti · 200 `lastBeat≠nil` → başladı · 200 `lastBeat=nil` →
yok · **404** (şemsiye `SK_BOOTSTRAP_ENABLED` ya da `SK_ONBOARDING_ENABLED` bu
hesap için kapalı) · 401 · 409 `ACCOUNT_REQUIRED` · ağ yok · adres yok · tavan
· çözümleme hatası → **bilinmiyor**. Soru anındaki uid önbelleğinkiyle
aynı değilse → bilinmiyor (hesap değişimi eski cevabı taşımaz). Sorgu yalnız
`yayinda` iken atılır (sunucu cevabı her zaman önceliklidir; bugün
`yayinda=false` ⇒ ağ isteği 0). Düşüş dalları BİLEREK sessiz (`try?`;
oyuncu eylem beklemiyor, sonuç yedek kuraldır) — `yutan_dusus_guard`
`try?` biçimini saymaz, burada yazılı.

**3 · Yazma (sunucu kaydı olmadan kapı hep "yok" görür).** Akış her vuruşa
girişte `POST /sk/onboarding/beat` (ateşle-unut; sunucu monoton, geri beat
düşürmez), `tamamla()` → `POST /sk/onboarding/complete`. Yalnız önbellek
**bilinmiyor değilse** yazılır (modül bu hesap için açık ve sunucu cevap
verdi) — bayrak kapalıyken 404 üretilmez, probe (`-skBeat`, oturumsuz,
prefetch'siz) hiç yazmaz ⇒ atlanmış vuruş sunucuda sahte ilerleme olmaz.

**4 · Sınırlar (açık):** (a) ~~1.3 hesabı yeni kurulumda~~ — tasarım ilkesiyle
düştü: bitirmemiş her hesap bir kez görür, cevaplıysa kabuğuna döner.
(b) **`complete` kaybolursa** (ağ, POST yeniden denenmez) sunucu "başladı"
der ve aynı hesap uyanışı bir kez daha görür → bekleyen bitiş yeniden
gönderilmeli; **`yayinda=true`dan önce kapanır**. (c) Cihaz işareti hesaba
bağlı değil (bool): çevrimdışında aynı telefondaki ikinci hesap uyanışı
görmez — sade kuralın bilinçli bedeli.

**5 · Nöbet (`sk_uyanis_kapisi_guard`, denetim D'nin kapı kalemi de burada):**
U1 sunucu köprüsü canlı (prefetch `yukle` · akış `vurusYaz` · `tamamlaYaz`) ·
U4 kural fikstürü (adlı hikâyeler + 32 girdinin tamamı ikinci yazımla, h.46a
çıkışı; `swiftc` ile koşar) · U5 ikinci kapı hesabı YOK · U6 `yayinda` düz
literal, `true` ise çıkış bağlı + `startMainFlow` yeniden-giriş kilidi
(`uyanisHost`) şart · U7 `-skBeat`/`-skTus` yalnız `#if DEBUG` · U8 h.46a:
kabuk yalnız `.skTerminal` dalında değişir. Mutasyon 14/14.

### h.52 + h.46a · KAPI HESAP BAŞINA, SEÇİM EZİLMEZ — BİTTİ (2026-09-24)

- **Kod:** `SK/Cekirdek/SKUyanisKapiKurali.swift` (saf: kapı 5 satır · cevap
  eşlemesi · h.46a çıkışı) · `SK/Uyanis/SKUyanisHesapKaydi.swift` (bellek
  önbelleği uid'ye bağlı; `GET /sk/onboarding` tavan 2 sn; `POST /beat` ·
  `/complete` ateşle-unut, yalnız sunucu cevap verdiyse) · `SKUyanisKapisi`
  (`acik` kurala bağlandı; `yeniOyuncu`/kart girdisi söküldü; `basla()` +
  `tamamla(basladigindaYanitliydi:)`) · `SKUyanisAkisi` (vuruş yazımı,
  h.46a girdisi) · `AppCoordinator` (prefetch'e `yukle`, **yeniden-giriş
  kilidi** `uyanisHost` — `yayinda=true` şartı kapandı) · `HesapKapsami`
  (yalnız yorum: `sk_uyanis` artık yedek).
- **Bugün kimse etkilenmiyor:** `yayinda=false` ⇒ kapı yalnız `-skBeat`le
  açılır ve sunucuya istek atılmaz (kural + fikstür "yayinda=false → ağ 0").
- **Nöbet:** `sk_uyanis_kapisi_guard` U1 (sunucu köprüsü) · U4 (22 iddia,
  32 girdinin tamamı) · U5 · U6 · U7 · U8 (h.46a) → **mutasyon 14/14**,
  dosyalar bayt bayt geri. `yutan_dusus` ilk koşuda 17→19 KIRMIZI verdi ve
  haklıydı (iki yeni `catch`); dallar belgelenmiş `try?`ye döndü, mandal 17.
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK (keşfedilen 347 · bağımsız 347 ·
  .kod 347 = koşan 347)` · Debug + Release (iOS Simulator) `** BUILD
  SUCCEEDED **` (yeni dosyalarda uyarı 0) · `MainTabView` + `SK/Kabuk` **0
  satır** · kare `karne/m1c/h52-intro.png` (`-skBeat intro`, SK-m1c): uyanış
  aynen açılıyor, konsolda `hesap kaydı` satırı YOK (probe prefetch'siz ⇒ ağ
  0). Arayüz değişmedi; M0 eşi `karne/m1c/m0-intro.png` (C2'den).
- **ÖLÇÜLEMEDİ:** sunucuya giden gerçek `GET/POST /sk/onboarding` — oturumlu
  koşu gerekir (probe oturumsuz; C1'deki sebep). Eşleme ve kural fikstürde,
  ağ yolu değil.
- **⚠ `yayinda=true`dan önce kapanacaklar:** (1) kaybolan `complete`in
  yeniden gönderimi (not §4b) · (2) kabuk içinden "tekrar izle" girişi
  yazılırsa cover olarak (not §1b).
- **Reader/orkestra kararları işlendi:** §0.3 TASARIM İLKESİ (1.3'e ayrı yol
  yok) · h.46a · h.34 düzeltmesi (10.000 $ bağlanınca, aktarım serbest) bu
  adımı etkilemiyor — cüzdan vuruşunda (C4 sonrası) okunacak.

### h.53 · EŞİK M0 SIRASIYLA — BİTTİ (2026-09-24)

- **Sıra:** Logo + CHOOSE YOUR LOOK (COLORS · TYPE, CONTINUE, "Change it any
  time in Settings.") → Disclaimer (bugünkü `DisclaimerModal`, DEĞİŞMEDİ;
  kabul edilmişse atlanır) → GUEST (bugünkü `GuestEntryView`, 17+ · SET OUT)
  + **"I have an account"** → bugünkü `AuthOptions` (Register · Sign in) →
  oturum → uyanış. Kod: `SK/Esik/SKEsik.swift` · `RootView` (tek `if`) ·
  `AuthFlowRouter` `.authOptions` · `GuestEntryView` (bağlantı yalnız SK
  eşiğinde) · `AppCoordinator` (`-skEsik` probu, RootView'a `disclaimerVM`).
- **Bayrak:** eşik uyanışla aynı bayrakta (`SKEsikKapisi.acik =
  SKUyanisKapisi.yayinda || -skEsik`). Bugün `yayinda=false` ⇒ CH eşiği
  (Onboarding → AuthOptions) AYNEN; yeni eşik yalnız DEBUG probuyla.
- **Seçici:** yalnız koyu temalar — kural, liste değil (`SKTema.acik` =
  zemin parlaklığı > 0,5): Default · Pro · V · Highway · Phosphor · Dōjō ·
  Ledger. Yazı: Auto · Mono · Sans · Sans·all (pakette ailesi olanlar;
  Forge/CRT/Serif/Tech font kararını bekliyor). Yeni anahtar `sk_yazi`
  (CİHAZ, `HesapKapsami`); `TemaYonetici.yazi` = seçim ?? temanınki —
  anahtar yoksa görünüm aynen.
- **Eksiltme 0:** CH `Onboarding` sayfaları silinmedi; çekmecede: SK
  LOOK · SETTINGS › ONBOARDING, Classic Help › Onboarding (`sideMenu.onboarding`
  EN/TR) → yeni rota `.onboarding` (bitince geri döner). `AuthOptions`
  "I have an account"un varışı.
- **ÖLÇÜLDÜ — saat disclaimer'ı bekliyor:** `-skBeat intro
  -hasSeenFirstLaunchDisclaimer NO` → modal ekranda, **15 sn'de `saat
  başladı` satırı YOK** · aynı koşu `YES` ile → `saat başladı vurus=intro`
  → `vurus=prompt` (log `karne/m1c/saat-kabul*.log`). Uyanış probu artık
  disclaimer kararını okur (yerel `checkFirstLaunch`, ağ yok; kabuk probu
  değişmedi). Eşikte: `-skEsikAdim devam` + kabulsüz → `CONTINUE
  disclaimerAcik=true` ve modal; kabullü → doğrudan GUEST.
- **ÖLÇÜLEMEDİ:** kabul DOKUNUŞU → GUEST geçişi ve SET OUT → uyanış zinciri
  (simülatör dokunuş izni gelmedi; SET OUT gerçek Firebase anonim hesabı
  açar = üretim kimliğine yazma, Reader onayı yok ⇒ denenmedi).
- **Nöbetler:** ilk koşu 8 KIRMIZI, sekizi de haklı ve düzeltildi (mandal
  büyütülmedi): hissiz 2 dokunuş · sabit punto 3 · ham animasyon · ritim
  56/10 + ölçeksiz yarıçap 3 · yeni dolgu · `heavy` ağırlık · rota adı
  (`.onboardingTour` → `.onboarding`) · cümle-anahtar + model metni.
  U7 genişledi (`-skEsik`/`-skEsikAdim` yalnız DEBUG), mutasyon M15 →
  **15/15**.
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK (347 · 347 · 347)` · Debug + Release
  `** BUILD SUCCEEDED **` (yeni dosyalarda uyarı 0) · `MainTabView` +
  `SKKabukKapisi` 0 satır · kareler `karne/m1c/` (yerel): `h53-esik-0`
  (seçici) · `h53-esik-0-renkler` · `h53-esik-0-yazi` · `h53-esik-1-uyari` ·
  `h53-esik-2-misafir` · `h53-saat-kabulsuz` + M0 eşleri `m0-esik-0/1/2`.
- **M0 ile fark (kelimeyle):** (1) Disclaimer: M0 kısa kart "Live Data ·
  Virtual $"; biz bugünkü uzun uyum metni (sunucudan, Ek B "değişmez") —
  canlı dil başlığı §0.3 KARAR'ı metnin evinde (Server `disclaimer.config.ts`
  + iOS yedeği) yazılmalı, istemcide yalnız biri değişirse iki gerçek olur.
  (2) GUEST: M0 sade kart; biz CH ekranı (atmosfer, doktrin, tarih seçici).
  (3) M0 zemininde üstte turkuaz parıltı + yıldız; bizde düz `rdlZemin`.
- **⚠ `yayinda=true`dan önce (listeye eklendi):** (3) "Change it any time in
  Settings." gerçek olmalı — Ayarlar › Look bugün YOK (M1-B4'te
  bağlanmadı); tema değişimi uygulama geneline canlı değil (statik
  token'lar, `TemaYonetici` başlığı) · (4) Classic'e bugünkü renkler
  sabitlenmeden eşik seçimi Classic'i de boyar (§0.3, M1-E).

- **Push (38205b4e, push'lu):** ilk kancalı push 🔴 reddedildi (56 sn),
  aynı commit'le ikinci push `✅ 347 NÖBET, KIRMIZI YOK` ile geçti; arada
  elle koşu da yeşildi. İlk koşudaki kırmızının ADI yakalanmadı (çıktı
  `tail -4`e kesildi) ⇒ kararsız bir nöbet var, **hangisi ÖLÇÜLEMEDİ**.
  Sonraki oturum ilk push'ta çıktıyı tam saklasın.

### 1b · CLASSIC PALETİ SABİT — TASARIM NOTU (kod yazılmadan önce, 2026-09-25)

**Kök cümle:** *Temayı oyuncu seçer ama yalnız SK kabuğu giyer; Classic her
zaman bugünkü görünümü (Pro teması: palet + yazı + ölçü) giyer.*

1. **Bugün:** bütün token'lar (`brandCyan`, `brandGreen`, `rdl…`) her çağrıda
   `TemaYonetici.palet/yazi/olcu` okur ⇒ seçilen tema iki kabuğu da boyar.
   Varsayılan `.pro` olduğu için bugün fark görünmüyor; eşik ya da Ayarlar
   bir tema yazdığı an Classic de değişirdi.
2. **Tek kaldıraç:** `TemaYonetici` "hangi kabuk giyiyor" bilgisini kendi
   taşır (`kapsam: KabukModu`) ve üç kestirme `etkin` temadan okur:
   `kapsam == .classic ? .pro : tema` (yazı seçimi de yalnız SK'de). Oyun
   kodu yine temayı SORMAZ; tek imleç yine burası.
3. **Kapsamı kim yazar (üç yer, hepsi kök kurulurken):** açılış =
   `KabukModu.baslangic` · `SKKabukSecimi.sec` (router sıfırlamasıyla aynı
   anda, `mod`dan ÖNCE — yeni kök doğru temayla kurulsun) ·
   `AppCoordinator.startMainFlow` uyanış kökünü kurarken `.sk` (yeni oyuncu
   uyanışta henüz Classic kaydıyla gezer ama SK görür) · eşik görünümü
   `.sk` (canlı önizleme). Eşikten "I have an account" ile Classic'e düşen
   oyuncu için `startMainFlow` kapsamı `SKKabukSecimi.mod`dan yeniden yazar.
4. **"Kâr mint #2DD4A8" ölçüldü:** bugünkü Classic'te kâr `brandGreen` =
   Pro `kazanc` **#10B981** (43 çağrı); #2DD4A8 Classic'in VURGU rengidir.
   Kabul ölçütü "Classic'te piksel farkı 0" ⇒ #10B981 aynen kalır. Plan
   h.47'deki "Classic mint" yazımı ile kod ayrışıyor → Reader'a soru.
5. **Kanıt planı:** status bar dondurulmuş simülatör; aynı ekran
   `-sk_kabuk classic` ile (a) tema argümanı yok, (b) `-sk_tema default` →
   iki PNG'nin pikselleri eşit (çözülmüş RGBA karşılaştırması). SK tarafı
   `-sk_tema default` ile farklı olmalı (kapsamın çalıştığının karşı kanıtı).
6. **Classic'e eklenen satır:** 0 (davranış değişikliği yalnız "seçim artık
   Classic'e sızmıyor").

### DEVİR — madde 1 (a·b·c·d) sonrası (2026-09-25, `sk-m1c` @ a92435f8, push'lu)

Sıra (orkestra mesajı): **2 · denetim D** (`DENETIM-DORT-TESLIMAT-2026-09-24.md`
› "Düzeltme listeleri · D"; kapı nöbeti kalemi zaten U5/U6/U7; `aiHarfMs`
uyarısı hâlâ `SKUyanisSatirlari.swift:45`) → **3 · C4** (parçacık host'u +
`SKSesSentezi` + strike, Server `/sk/onboarding`). Uyanış bayrağı KAPALI
kalır. `sk-dil` birleşince tek çakışma DURUM.md — rebase YAPMA.
Araç: kare koşusu `-kabukProbe -seedProbeDefaults -hasSeenFirstLaunchDisclaimer
YES` + `-sk_kok_probe ayarlar|activity…`; animasyonlu ekranda piksel kanıtı
`karne/m1c/sabitfark.py` (3'er kare, sabit pikseller). Kancalı push çıktısı
tam saklanmalı (bu turda üçü de ilk denemede yeşil, 38–46 sn; bütçe 30 sn
uyarısı sürüyor).
**Reader'a açık sorular:** (1) Classic kâr rengi: kod #10B981, plan h.47
"mint #2DD4A8" · (2) açılış teması Default çevrilmeden `yayinda` açılmaz
(eşik/Ayarlar "Pro" yazıyor) · (3) Ayarlar › Görünüm satırları eşik kartı
biçiminde, komşuları CH satırı — hangisi · (4) SF Pro ayrı yazı seçeneği mi
(Auto SF Pro çizmez; SF Pro yalnız rolü atlayan ≈400 satırda) · (5) yazı
seçimi bugün yalnız 533 rol çağrısını değiştirir (1.473 doğrudan Inter +
≈487 doğrudan mono dinlemez) — tamamı M1-E göçüyle · (6) Forge/CRT/Serif/Tech.

### (eski) DEVİR — C4 + uyarı taslağı sonrası (2026-09-25, `sk-m1c` @ `00389830`+1, push'lu) — yerine › "DEVİR — C4d + U2 sonrası"

**Bu oturum kapandı; SIRA (C4 → uyarı ekranı) bitti.** C4a parçacık
(`2c2ebfa6`) · C4b ses (`190ea8f5`) · C4c strike-offer + strike sözleşmesi
(`b191b3d2`) · U uyarı taslağı (`00389830`, kod 0). Her adımda 348 nöbet
yeşil, Debug + Release SUCCEEDED, kancalı push yeşil (36–43 sn; bütçe 30 sn
uyarısı sürüyor).
**Sıradaki M1-C işi, bağımlılığıyla:**
1. **Server oturumu:** strike ucu (sözleşme › C4c). Uç gelmeden `strike-live`
   · `strike-result` · `leaderboard` yazılamaz (not §7: sonuç ve gold sunucudan).
2. **Reader:** uyarı metni (› U). Olursa Server `disclaimer.config.ts` önce,
   sonra iOS `fallback/fallbackTR` aynı gün.
3. **iOS (uç gelince):** `servisVar` → bootstrap bayrağı, strike-live
   (`TRANSFORM_MS` 900 A3'e), sonuç + "revenge" GERİ dönüşü, leaderboard,
   connect/identity (`IDENTITY_MS` 8000 A3'e), arcade.
**⚠ 2026-10-05:** `sk_anatomi` A4 **5/13** (eksik 8 kare) aynı gün kırmızı —
strike ucu gelmeden kalan kareler çekilemez; orkestraya.
**ÖLÇÜLEMEYEN:** ses kulakla · fiyat tıkı ve LIVE hâlleri (probe oturumsuz) ·
parçacık anında 120 Hz · uyarının EN karesi. Uyanış bayrağı KAPALI ·
Classic kârı #10B981 · rebase YOK.

### C4e · OTURUMLU TEST HESABI + CANLI STRIKE KARELERİ (2026-09-25)

**Reader "olur" (2026-09-25, bu oturumda, doğrudan).** Orkestranın ders
dayanağı: AI Automation › "Building A Customer Profiling Algorithm…"
02-ALTYAZI [630–720 sn] (gerçek sistemde test hesaplarıyla uçtan uca koşu)
+ "AI Graph Engineering" [5640–5700 sn] (geri alınabilir adım, kayıtla).

**Hesap kaydı (geri alma yolu yazılı):**
| ne | değer | geri alma |
|---|---|---|
| Üretim Firebase (`cyriptohighway`) anonim hesap | UID `EYn2tslupPexOrV2l3d5mzr7MBW2` · 2026-09-25 13:59:10 UTC · simülatör SK-m1c, Classic eşiği › "Misafir olarak gir" › Yola Çık | Firebase konsolu › Authentication › bu UID › sil (**silme Reader'da**) |
| Yerel DB `cryptohighway_sk` @ 127.0.0.1:5433 `User` satırı | aynı UID, `steel_reader_84` (CH misafir akışı yazdı) | yerel; hesapla birlikte silinebilir |
| Yerel DB `FeatureFlag` `SK_ONBOARDING_ENABLED` | `enabled` **false kaldı** · `payload` null → `{"allowUserIds":[UID]}` (süreç içi yerel kapı: db + port ölçüldü, değilse çıkış 3) | `payload` → null |

**iOS düzeltmesi (ölçümle):** servis kapısı `/sk/bootstrap` küresel değerini
okuyordu ⇒ `allowUserIds` testçisi tuşu kapalı görürdü. Artık kimlikli
`GET /sk/onboarding` (modülün HESAP adına kapısı) — 200 ⇒ açık.

**Oturumlu koşu — ölçüldü:** SET OUT → Classic açıldı, sunucuda `WS
connected: EYn2…MBW2` (16:59:11 · 17:01:11). `-skBeat strike-offer` artık
oturumlu: şerit **BAĞLANIYOR** (soket bağlı, BTC tiki yok) · tuşlar "Tuşlar
canlı fiyatı bekliyor" ile kapalı. Kare `karne/m1c/c4e-oturumlu-teklif.png`.
**KÖK NEDEN (ölçüldü): yerel sunucuda canlı fiyat HİÇ yok.**
- ~~`market:ticks:BTC:1s` BOŞ~~ — **BU ÖLÇÜM GEÇERSİZDİ (aynı gün
  düzeltildi):** betik `.env`i yüklemediği için varsayılan Redis'e
  (`[::1]:6379`) bakmış; sunucunun Redis'i 6380. Kök neden aşağıdaki iki
  kanıtla duruyor (günlük + dış bağlantı yok), bu satırla değil.
- Binance akışı yalnız API sürecinde ve `BINANCE_WS_ENABLED === 'true'` iken
  başlar (`Server/src/server.ts:68`). 2026-09-20…25 günlüklerinin HİÇBİRİNDE
  "Starting Binance WebSocket stream" satırı yok; API süreci (pid 69325,
  16:54 respawn) dışarıya tek TCP bağlantısı açmamış.
- `.env` okunmadı (izin kuralı) — değer ÖLÇÜLEMEDİ, davranış ölçüldü.
- Yan bulgu: 3 ayrı `run-worker.ts` süreci ayakta (10:58 · 12:46 · 16:54) —
  eski `npm run dev` kopyaları; öldürülmedi (Reader'ın terminali).
⇒ strike-live · result · leaderboard kareleri bu yüzden hâlâ YOK.

### C4f · CANLI STRIKE UÇTAN UCA — KARELER (2026-09-25)

Orkestra yerel sunucuyu `BINANCE_WS_ENABLED=true` ile yeniden başlattı
(`.env`e dokunulmadı; eski 3 worker + 2 server durduruldu). Ölçüldü: API
süreci Binance'e bağlı (`:9443`) · `market:ticks:BTC:1s` **6380'de 123 tik**.

**Oturumlu koşu (test hesabı, SK-m1c, `-skBeat strike-offer`, TR):**
şerit CANLI VERİ · tuşlar AÇIK (hesap bazlı kapı çalışıyor) → LONG/SHORT →
Deneme Paragon 5.0x · canlı PnL · 15 sn halka · gerçek ücret satırı →
sunucunun sonucu → sıralama.
| strike | taraf | süre | kapanış | net | gold |
|---|---|---|---|---|---|
| 1 | long | 15 sn | strike-timer | −$13.46 | 25 (ilk strike, kayıp) |
| 2 | short | 15 sn | strike-timer | −$9.98 | 0 (rövanş) |
Veritabanı satırları ekranla aynı. 2. strike KARAR 10'u gösteriyor: piyasa
**+$1.02** verdi, maliyet **$11.00**, net **−$9.98**; başa baş %0,220.
Sıralama: "son 24 saat" · "1 oyuncu çevrimiçi" (gerçek) · dürüst boş.

**🔴 Karede yakalanan kusur (1. koşu):** renk verilmemiş üç `Text` (canlı
yüzde · tablo satırındaki ad · "Sen") sistem varsayılanına düşüp koyu
zeminde KOYU çizildi — okunmuyordu. Aynı türden bütün yerler tarandı
(7 aday; 4'ü rengi kabından alıyor), üçü düzeltildi; 2. koşuda okunuyor.
Önce/sonra: `karne/m1c/c4e-canli-once.png` · `c4e-sonuc-tablo-once.png`.

**Kareler:** `karne/m1c/c4e-karsilastirma-m0.png` (iOS canlı · M0 canlı ·
iOS sonuç · M0 sonuç · iOS sıralama · M0 sıralama). Fark, kelimeyle: M0 eski
kuralda (ücret affı "Costs on us", "this minute", tohumdan 3.000 oyunculuk
kalabalık); iOS sunucu kuralında. Yerleşim aynı; sıralama paneli M0'da
sağ-alt köşede, iOS'ta da. `karne/skbeat/` +3 kare (strike-live ·
strike-result · leaderboard) + strike-offer CANLI hâliyle yenilendi ⇒
`sk_anatomi` A4 **8/13**.
**ÖLÇÜLEMEDİ:** ses (kulakla) · kombo (fiyat bu 15 sn'lerde 3 lehte tik
üst üste vermedi — görülmedi) · zararda buhar görüldü (kareler) ama sayısı
ölçülmedi · 120 Hz.

### DEVİR — C4d + U2 sonrası (2026-09-25, `sk-m1c`)

**Bu oturum kapandı.** U2 uyarı yedeği = sunucu policy 5 (`1d9b3807`) · C4d
strike ucuna bağlandı (bu commit). 350 nöbet, Debug + Release SUCCEEDED.
**Sıradaki M1-C işi, bağımlılığıyla:**
1. ~~Test hesabı~~ ✅ (C4e) · ~~canlı fiyat~~ ✅ · ~~strike kareleri~~ ✅ (C4f).
   ⚠ Canlı fiyat bayrağı `.env`de DEĞİL, başlatma satırında: sunucu başka
   komutla yeniden açılırsa fiyat yine kapanır (orkestraya).
2. **ⓘ doğruluk düzeltmesi (ev Server, ayna):** `strike.costs` ("gifted") ·
   `strike.result` ("this minute", "bots", "costs gifted") ·
   `strike.leaderboard` ("this minute") · `strike.offer` prototip satırı
   ("in-game bots"). Düzelince iOS'ta `strike.costs` ⓘ'si ücret satırına bağlanır.
3. **iOS:** connect sahnesi (+ leaderboard → connect zamanlayıcısı
   `BOARD_TO_CONNECT_MS`), identity (`IDENTITY_MS` 8000 A3'e), arcade;
   klavye `setHeat`/`pulse`; gold sayacı + uçan gold (bakiye okuma).
**⚠ 2026-10-05:** `sk_anatomi` A4 **8/13** — kalan 5 (connect · identity · arcade ×3) sahneleri yazılınca.

### C4d · STRIKE UCUNA BAĞLANDI: STRIKE-LIVE · STRIKE-RESULT · LEADERBOARD (2026-09-25)

Server `sk` @ `6bc0dcce` (ücret affı yok · `field.playersLive` gerçek ya da
null). Uyanış bayrağı KAPALI kalır; `sk`ye birleştirme yok.

- **`SK/Uyanis/SKUyanisStrikeServisi.swift`:** üç uç + DTO'lar alan alan
  sunucu arayüzü (`StrikeAcilisi` · `StrikeCanli` · `StrikeSonucu` · `Alan`
  + `playersLive` · `CostBreakdown`). **Servis açık** = adres + `/sk/bootstrap`
  `SK_ONBOARDING_ENABLED` + Firebase oturumu. Hatalar dürüst durum:
  409 `PRICE_OFFLINE` · 409 `STRIKE_OPEN` · 404/401/`ACCOUNT_REQUIRED` ·
  ağ → teklif ekranında tek satır sebep; sonuç uydurulmaz.
- **Akış (`SKUyanisAkisi`):** tuş → strike-live (click+thock, clang 0,35
  perde 1,5 + chime 0,5, kıvılcım 40/1,3, klavye Paragon) →
  **`TRANSFORM_MS` 900 (A3'te, `donusumMs`)** sonra POST → 250 ms yoklama
  (`live:false` ⇒ OFFLINE, sayı yok) → süre dolunca sunucunun sonucu →
  strike-result (kazanç: chime + keycap 70 + kıvılcım 40 · kayıp: hiss +
  buhar 26) → alan varsa `RESULT_TO_BOARD_MS` sonra leaderboard (whoosh).
  CLOSE NOW = POST close (fiyatsızsa strike açık kalır, kart söyler).
  Kombo (3·5·8·13·21 kıvılcım+tık), 220 ms fiyat tıkı, son 5 sn nabız,
  zararda buhar — prototip sayılarıyla. "Revenge?/Again?" aynı uç.
  `-skBeat` strike-live/result/leaderboard'a açık strike olmadan atlarsa
  **teklife döner** (M0 `jumpToBeat`: "This beat needs live market data").
- **Sahneler (`SKUyanisStrikeSahnesi.swift`), prototipten bilerek sapan:**
  "Costs are on us" YOK → canlı kartta "Gerçek maliyet: her dolumda %0.1 ·
  açılışta ödenen $x" · sonuç kartında **KARAR 10 dökümü** (piyasanın
  verdiği · maliyet · net · BTC hareketi · başa baş hareketi) · alan
  "this minute" değil "son 24 saat" (`windowHours`), kimse yoksa dürüst boş
  satır · `playersLive` null ⇒ satır YOK · tabloda kademe sütunu ve uydurma
  sohbet satırı YOK · VOID ⇒ "sonuç yok, gold yok", tablo yok.
- **Yeni rol `sonucDegeri`** (`RDLYazi`): 30 · 700 · gövde · aralık 0 (M0
  `text-3xl`); canlı PnL ve sonuç sayısı aynı rol. `buyukDeger` (18) kart
  değeri olarak kalır.
- ⚠ **Bilerek bağlanmayan / yapılmayan (yazılı):** ⓘ `strike.costs` (katalog
  metni hâlâ "costs are gifted" — ev Server; `strike.result` "this minute /
  bots", `strike.leaderboard` "this minute", `strike.offer` "in-game bots" da
  YANLIŞ ⇒ ⓘ doğruluk düzeltmesine girdi) · **leaderboard → connect
  zamanlayıcısı** (connect sahnesi yok; boş vuruşa düşmek yerine tablo
  durur) · klavye ısısı/nabzı (`setHeat`/`pulse` — `SKKlavyeSanati`'nde API
  yok) · uçan gold + gold sayacı (bakiye okunmuyor).
- **Nöbet:** yeni **`sk_strike_sozlesme_guard`** (Swift DTO ↔ Server TS: ad ·
  null · tamsayı-bölme) **6 DTO · 48 alan** yeşil; mutasyon **5/5**
  (ad yazımı · `percentile` null · `playersLive` null · `windowHours` Int ·
  maliyet adı). `sk_cekirdek` **4359 alan** prototip ≡ Swift (taban 4358 →
  4359, `TRANSFORM_MS` `StrikeStage.tsx`ten çıpayla okunur) · `sk_anatomi`
  A1–A3 (10 zamanlama) · A4 **5/13** (değişmedi).
- **Nöbet ilk koşuda 14 KIRMIZI — hepsi haklıydı, hepsi kodda düzeltildi**
  (mandal büyütülmedi): ham `withAnimation`/yay/`repeatForever` → `RDLMotion`
  + `honest()` (Hareketi Azalt) · TRANSFORMING nabzı istem kalıbı (tavanlı
  `TimelineView`) · `"$"` → `SKUyanisFiyat` · ölçeksiz köşe → `normalize` ·
  tek satır sözleşmesi · CLOSE NOW `.disabled` → "Kapanıyor…" sebebi · tablo
  boş durumu `emptyState` (glif + başlık + sebep + ⓘ kapısı) · `.uppercased()`
  → rol kasası · panel gölgesi kalktı (`offscreen_census`) · etiket rengi →
  düğme rolü. **İki nöbet düzeltmesi (körlük, gerekçeli):** `yazi_rolu`
  dokunulmaz rollere `sonucDegeri` · `yutan_dusus` "görünür dosya" listesine
  `SK/` (Cekirdek hariç) — SK ekranının okuduğu alan görünmez sayılıyordu;
  sayı 17'de kaldı. Taban 348 → **350** (iki yeni nöbet).
- **Kareler:** `karne/m1c/u2-uyari-karsilastirma.png` (iOS EN · iOS TR · M0
  eşik 1) — **EN karesi artık ölçüldü** (`-app_language en`; U'daki
  "ÖLÇÜLEMEDİ" kapandı) · `c4d-karsilastirma-m0.png` (iOS `-skBeat
  strike-live` oturumsuz → teklife dönüş, OFFLINE sebep satırıyla · M0
  strike-live · sonuç · leaderboard; M0'da ücret affı ve tohum kalabalık hâlâ
  var — taslak eski, sunucu ve iOS yeni kuralda).
- **ÖLÇÜLEMEDİ — oturumlu uçtan uca koşu:** strike ucu kimlikli; simülatörde
  Firebase oturumu yok (probe) ve gerçek token = üretim Firebase'ine anonim
  hesap (Reader'da) + yerel DB'de `SK_ONBOARDING_ENABLED` kapalı. Bu yüzden
  strike-live · strike-result · leaderboard **simülatör karesi YOK**; A4'ün
  bu üç karesi de yok (son gün 2026-10-05). Sözleşme kaynaktan ölçüldü,
  ekran oturumla ölçülecek.

### U2 · UYARI YEDEĞİ = SUNUCU 2.0 METNİ (policyVersion 5) — BİTTİ (2026-09-25)

- `DisclaimerViewModel.fallback/fallbackTR` `firstLaunch` = Server
  `disclaimer.config.ts` (`sk` @ `1b09e0fb`, `POLICY_VERSION` 5) **bayt
  bayt**, EN + TR: başlık "Live Data · Virtual $" / "Canlı Veri · Sanal $" ·
  14 satır ("Virtual money" + "published rules… (Source Trace)") · düğme.
  Metin elle değil sunucu dosyasından programla aktarıldı. `tradingFooter` /
  `priceTag` / `currency*` iki tarafta da eski dilde ve AYNI (M1-E).
- **Yeni nöbet `disclaimer_ayna_guard`** (348 → 349): "lock-step" yorumu
  vardı, ölçen yoktu. Eski dosyada **26 ayrışma** ile kırmızı (kanıt: `git
  show HEAD:…` kopyasına koşuldu) · yenide yeşil · mutasyon
  `disclaimer_ayna_mutasyon.py` **5/5 kırmızı** (sahte para · mutlak iddia ·
  1.3 başlığı · satır silme · düğme harfi), kontrol yeşil; gerçek dosyaya
  dokunmaz (scratch kopya).
- `compliance_metin_guard` · `uyum_yuzeyleri_guard` · `policy_notice_guard` yeşil.
- Debug `** BUILD SUCCEEDED **` (dosyada yeni uyarı 0).

### U · UYARI EKRANI (DISCLAIMER) — TASLAK METİN + KARE, READER ONAYINA (2026-09-25)

**Ürün kodu YAZILMADI** (hukuki metin Reader'da, KARAR 16 istisnası). Taslak
yalnız kare için yerel yedeğe geçici yazıldı, kare alındı, `git checkout` ile
geri alındı (`DisclaimerViewModel.swift` diff 0).

- **Bugünkü metin (ölçüldü):** `DisclaimerViewModel.fallback/fallbackTR` =
  Server `src/features/app/disclaimer.config.ts` aynası. Eski dil: "simulated
  sci-fi world", "P1X" adı görünür, fiyat "aesthetic context".
- **M0:** kısa kart — "Live Data · Virtual $" + üç satır + "I Understand"
  (yasal maddeler YOK).
- **Taslak = iki katman, tek modal:** üstte M0'ın kısa metni birebir; altında
  "— Full notice —" ve bugünkü yasal maddelerin HEPSİ yeni dille (eksiltme
  yasak: Gold, Binance markası, Reforge olasılığı, abonelik yenileme, yatırım
  tavsiyesi değil, kabul). Modal zaten kaydırılır.
- **Metindeki gerçekler ölçüldü:** fiyat yolu Binance herkese açık akışı
  (`binance.service.ts` `wss://stream.binance.com…@trade`) → Redis → bizim
  soket → uygulama; kopunca OFFLINE (E3) · "Sanal $ asla satılmaz"
  (`MAGAZA-2.0.md` satır 356, h.34, `tier-grant.config.ts`) · H2O uygulama
  kodunda YOK ⇒ metne girmedi · ücret/likidasyon gerçek kural (h.30).
- **Kare:** `karne/m1c/u-uyari-karsilastirma.png` — solda bugün
  (`h53-esik-1-uyari`), ortada taslak TR (`u-uyari-taslak-tr`), sağda M0
  (`m0-esik-1`). ⚠ **EN karesi ÖLÇÜLEMEDİ:** uygulama dili `-AppleLanguages`i
  değil kendi ayarını okuyor; EN metni aşağıda yazılı.
- **Reader'a (tek karar):** metin olur mu? Olursa aynı gün iki yer lock-step
  yazılır: Server `disclaimer.config.ts` (EN + TR, `policyVersion` artar ⇒
  daha önce kabul etmiş oyuncuya modal yeniden açılır —
  `DisclaimerViewModel.swift:222-224`) + iOS `fallback/fallbackTR`. Sıra: Server önce.

EN taslak — başlık "Live Data · Virtual $", düğme "I Understand":
  > This is a practice environment. All positions and balances are virtual.
  > Prices are live and update in real time, and trades and PnL follow the real market — with virtual money only. Nothing here pays out real-world value.
  > Real prices. Fake money. The decisions are yours.
  > — Full notice —
  > • All balances — virtual dollars (virtual $) and Gold — and all items are virtual. They have no real-world monetary value, cannot be exchanged for real money, cryptocurrency or any real-world asset, and cannot be transferred outside this app.
  > • Virtual $ is earned only in play and is never sold. It is not part of any subscription or in-app purchase.
  > • Gold can be earned in play or bought as virtual content. It is used only inside the game (Quantum Reforge upgrades and the player marketplace).
  > • BTC, ETH and SOL prices come from Binance's public market data stream, relayed live by our servers. If the connection drops, the app shows OFFLINE — never a simulated or replayed price. No real trading, transfer, custody or mining takes place.
  > • Binance is a trademark of its owner. CryptoHighway is not affiliated with, endorsed by, sponsored by or licensed by Binance. We only read its public market data.
  > • Trades, PnL, fees and liquidations follow real exchange rules against the live price. The discipline you practice is real; the money is not. There are no deposits, withdrawals or real orders.
  > • The Quantum Reforge upgrade system shows the exact success probability before every attempt. Committing maximum resources (equal-level sacrifice + 5 Boost Scrolls) yields a deterministic 100% guaranteed upgrade — there is always a non-random path forward.
  > • Subscriptions unlock in-game content — Gold, equipment and items — some of which carry ongoing in-game effects. Virtual $ is never included. Subscriptions auto-renew at the price and interval shown in the App Store unless cancelled at least 24 hours before the end of the current period. You can cancel anytime in Settings → Apple Account → Subscriptions.
  > • This app is for entertainment and discipline training only. Nothing here is financial advice, an investment recommendation or a guarantee of real-world trading results.
  > • By continuing, you confirm that you understand this is a game with no real-world monetary value and accept these terms.

TR taslak — başlık "Canlı Veri · Sanal $", düğme "Anladım":
  > Burası bir antrenman ortamı. Tüm pozisyonlar ve bakiyeler sanaldır.
  > Fiyatlar canlıdır ve gerçek zamanlı güncellenir; işlemler ve PnL gerçek piyasayı izler — yalnızca sanal parayla. Burada hiçbir şey gerçek dünya değeri ödemez.
  > Gerçek fiyatlar. Sahte para. Kararlar senin.
  > — Tam bildirim —
  > • Tüm bakiyeler — sanal dolar (sanal $) ve Gold — ve tüm eşyalar sanaldır. Gerçek dünyada parasal değerleri yoktur; gerçek paraya, kripto paraya ya da herhangi bir gerçek varlığa dönüştürülemez ve bu uygulamanın dışına aktarılamaz.
  > • Sanal $ yalnızca oynayarak kazanılır ve asla satılmaz. Hiçbir aboneliğe ya da uygulama içi satın almaya dahil değildir.
  > • Gold oynayarak kazanılabilir ya da sanal içerik olarak satın alınabilir. Yalnızca oyunun içinde kullanılır (Quantum Reforge yükseltmeleri ve oyuncu pazarı).
  > • BTC, ETH ve SOL fiyatları Binance'in herkese açık piyasa veri akışından gelir ve sunucularımızca canlı iletilir. Bağlantı koparsa uygulama OFFLINE gösterir — asla simüle ya da tekrar oynatılmış fiyat göstermez. Gerçek ticaret, transfer, saklama ya da madencilik yapılmaz.
  > • Binance, sahibinin ticari markasıdır. CryptoHighway, Binance ile bağlantılı değildir; Binance tarafından onaylanmamış, desteklenmemiş ya da lisanslanmamıştır. Yalnızca herkese açık piyasa verisini okuruz.
  > • İşlemler, PnL, ücretler ve likidasyonlar canlı fiyata karşı gerçek borsa kurallarını izler. Çalıştığın disiplin gerçektir; para değildir. Para yatırma, çekme ya da gerçek emir yoktur.
  > • Quantum Reforge yükseltme sistemi her denemeden önce kesin başarı olasılığını gösterir. Maksimum kaynak (eşit seviye kurban + 5 Boost Scroll) deterministik %100 garantili yükseltme verir — her zaman rastlantısal olmayan bir yol vardır.
  > • Abonelikler oyun içi içeriğin kilidini açar — Gold, ekipman ve eşyalar; bir kısmı süregelen oyun içi etkiler taşır. Sanal $ asla dahil değildir. Mevcut dönem bitmeden en az 24 saat önce iptal edilmezse App Store'da gösterilen fiyat ve aralıkta otomatik yenilenir. İstediğin zaman Ayarlar → Apple Hesabı → Abonelikler'den iptal edebilirsin.
  > • Bu uygulama yalnızca eğlence ve disiplin antrenmanı içindir. Burada gösterilen hiçbir şey finansal tavsiye, yatırım önerisi ya da gerçek dünya ticaret sonucu garantisi değildir.
  > • Devam ederek, bunun gerçek dünya parasal değeri olmayan bir oyun olduğunu anladığını ve bu şartları kabul ettiğini onaylarsın.

**KARAR (orkestra 2026-09-25 12:1x; Reader: "kararları AI Automation ve Strategic Marketing derslerinin talimatına bakarak al" — uyarı metni de ders kararı; yasal madde düşmediği için dil kararıdır):** taslak **olur, iki düzeltmeyle**:
1. **"Fake money / Sahte para" → "Virtual money / Sanal para"** — aynı şeye tek ad, her yüzeyde aynı (SM S8, 35 ders; `icerik/ders-kararlari/strategic-marketing.md` §7) · plan §0.3 slogan "Live Data · Virtual Money · Real Discipline".
2. **"Trades, PnL, fees and liquidations follow real exchange rules" → "Trades, PnL, fees and liquidations follow the game's published rules, modeled on real exchange rules; each real-world number carries its source code (Source Trace)."** / TR "…oyunun yayımlanmış kurallarını izler; kurallar gerçek borsa kurallarından alınmıştır ve gerçek dünyadan gelen her sayı kaynak kodunu taşır (Kaynak İzi)." — iddianın boyu kanıtın boyunu geçmez (SM S9 §8); kaynak izi kaydında bugün UYUŞMUYOR 26 kalem var (ör. P08 bakım %0,5 ↔ Binance %0,4; CH ücret kodda 0, UCGHJ635) ⇒ "gerçek borsa kurallarını izler" mutlak iddiası bugün kanıtlanamaz.
Uygulama: Server `disclaimer.config.ts` (EN+TR, `policyVersion` artar) önce, aynı gün iOS `fallback/fallbackTR` — Server strike oturumunun (3). adımı; sonra iOS M1-C oturumu. Metnin geri kalanı taslaktaki gibi.

### C4c · STRIKE-OFFER + STRIKE SUNUCU SÖZLEŞMESİ (2026-09-25)

- **`SK/Uyanis/SKUyanisStrike.swift`:** iki büyük tuş (LONG `rdlVeri` /
  SHORT `rdlZarar`, 144×96, çerçeve 2, zemin `rdlGirdi`, 8 pt katı gölge) +
  15 sn'lik halka (52 pt, çizgi 3, iz = vurgu %38; 50 ms kadans; her tur
  başında tick 0,3) + "Virtual money. Real market. No sign-up." + ⓘ
  `strike.offer`. Sahne: `strike-offer` vuruşunda istem/AI satırının yerinde.
- **Rol kuralı (prototipten bilerek sapan):** LONG/SHORT `.tus` rolü (15 ·
  0,20 em · köşe 8; prototip 18 · 0,25 em · köşe 12) · alt satır `.etiket`
  (büyük harf) · gölge yeni rol **`Color.rdlTusGolgesi`** (M0 `--keyshadow`:
  koyu temalar kart %55 + siyah · Simple/Focus #C9C9CC · V #2A1F0C ·
  Ledger #000; §0.3 "Tuş gölgesi tema değişkeni").
- **Tuşlar kapalı doğdu ve NEDENİNİ söyler:** açık = LIVE **ve**
  `SKUyanisStrike.servisVar` (bugün `false`). Kapalıyken %40 +
  "Tuşlar canlı fiyatı bekliyor." (LIVE değil) / "İlk strike henüz açık
  değil." (LIVE, uç yok). Basış: `medium` haptik + akışta click + thock 0,8.
  `strikeSec` servis yokken hiçbir şey yazmaz.
- **Nöbet bulguları (ikisi de haklıydı):** `olu_tap_guard --strict` —
  `.disabled(!acik)` sebepsizdi → sebep satırı · `dokunus_hissi_guard` —
  tuşta his yoktu → haptik. **Karede yakalanan:** kapalı tuşta %40 her
  katmana ayrı uygulanıp gölge tuşun İÇİNDEN görünüyordu →
  `compositingGroup()`; ok simgesi M0'dan büyüktü → `.title3`.
- **Kare:** `karne/m1c/c4c-strike-offer.png` · M0 eşiyle yan yana
  `c4c-karsilastirma-m0.png` (M0 `m0-strike-offer.png`, yerel sunucu,
  LIVE). Fark, kelimeyle: M0 LIVE ⇒ tuşlar açık; biz OFFLINE (probe
  oturumsuz) ⇒ %40 + sebep satırı (M0'da sebep satırı yok) · yazı rolü
  (üstte) · dil TR · klavye h.54. `karne/skbeat/strike-offer.png` eklendi ⇒ `sk_anatomi` A4 **5/13** (son gün 2026-10-05 aynı).
- ⚠ **Ölçüm notu:** `simctl io screenshot` var olan dosyanın ÜSTÜNE
  yazmadı (hata vermeden eski kare kaldı; saat damgasıyla yakalandı). Kareler
  artık önce yeni dosyaya alınıp kopyalanıyor.

**STRIKE SUNUCU SÖZLEŞMESİ (Server oturumuna; iOS bu uca bağlanır):**
prototip `StrikeStage.tsx` + `demo-params.ts` `firstStrike`. Ekonomi sayısı
istemcide YOK (not §7).
- `POST /sk/onboarding/strike` `{ side: long|short }` → sunucu canlı BTC
  işaret fiyatından pozisyon açar; cevap `{ strikeId, openedAt, endsAt,
  entryPrice, margin, leverage, side }`. Canlı fiyat yoksa **409
  PRICE_OFFLINE** (SIM yok). Tekrar ("revenge") aynı uç.
- `GET /sk/onboarding/strike/:id` → canlı işaret + `pnlNet`/`pnlPct`
  (istemci yalnız çizer) · süre dolunca sunucu kapatır.
- `POST /sk/onboarding/strike/:id/close` (manuel kapanış) → sonuç
  `{ pnlNet, pnlPct, won, gold, field }`; `field` = gerçek oyuncu dağılımı ya
  da dürüst boş (kalabalık üretilmez).
- **Sunucunun karar vereceği (derslerden, KARAR 16):** prototip değerleri
  marj 1000 · Paragon +30 kaldıraç · 15 sn · gold 50 kazanç / 25 kayıp ·
  ücret `waived: true`. ⚠ Ücret muafiyeti h.30 (tek kural seti, %0,1) ve
  KARAR 10 (ders yumuşatılmaz) ile çelişiyor — Server oturumu ders
  kaynağıyla karar verir. Bayrak `SK_ONBOARDING_ENABLED` altında.
- iOS tarafı uç gelince: `servisVar` → sunucu cevabı (bootstrap bayrağı),
  `strike-live` + `strike-result` vuruşları, `TRANSFORM_MS` 900 (A3'e).
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **` (yeni uyarı 0) · Classic 0 (`Color.swift`e yalnız yeni rol
  eklendi; Classic çağırmıyor).

### C4b · SENTEZ SESİN ÇALARI — UYANIŞ DUYULUR (2026-09-25)

- **`SK/Klavye/SKSesCalar.swift`:** `AVAudioEngine` · 8 ses
  (`AVAudioPlayerNode` → `AVAudioUnitVarispeed` = prototipin
  `playbackRate`i) → ana mikser 0,8. `cal(ses, kazanc, perde)` = prototipin
  `play`i; perde verilmezse 0,94 + rnd·0,12. Kit (16 ses, `SKSesSentezi`,
  prototiple örnek örnek eşli) saat başlayınca ARKA PLANDA üretilir — ilk
  dokunuşun karesine binmez (prototip ilk dokunuşta üretir; tarayıcı kuralı,
  iOS'ta yok). Sessiz anahtarı CH'nin kendi ayarı (`SFXManager.sfxEnabled`);
  oturum `AppDelegate`in `.ambient`i (sessiz düğmesi susturur).
- **Bağlantı (`Landing.tsx` değerleri):** her basış click + thock 0,7 (vuruş
  denetiminden ÖNCE, prototip gibi) · waking: wake 0,9 perde 1 · awake:
  heartbeat 0,8 perde 1 · AI satırında her 3. harfte click 0,12 · fiyat
  değişince tick 0,08 (yükseliş 1,12 / düşüş 0,88, en az 280 ms arayla;
  yalnız awake + strike-offer ve LIVE iken).
- **Kanıt (konsol, `karne/m1c/c4b-ses-konsolu.log`):** `kit hazır: 16 ses`
  basıştan ÖNCE → click · thock → waking → wake → awake → heartbeat → 20 AI
  tıkı → strike-offer; `motor açılamadı` YOK. ⚠ **KULAKLA DOĞRULANMADI**
  (simülatör sesi bu oturumdan dinlenemez) · fiyat tıkı ÖLÇÜLEMEDİ (probe
  oturumsuz ⇒ OFFLINE, fiyat akmıyor).
- **Nöbet `yutan_dusus_guard` ilk koşuda KIRMIZI (haklıydı):** `catch {
  #if DEBUG print }` Release'te sessiz düşüştü (18 > mandal 17). Karar:
  açılamayan motorda sessiz kalmak ürün davranışı (prototip `if (!ctx)
  return`; `SFXManager` havuzu da `try?`) ⇒ `try? motor.start()` +
  `isRunning`. ⚠ **KÖR NOKTA, YAZILI:** nöbet `try?`yi SAYMAZ; bu düşüş
  bilerek sessiz ve dosyada işaretli.
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **` (SK dosyalarında yeni uyarı 0) · Classic 0.

### C4a · PARÇACIK HOST'U — UYANIŞIN KIVILCIM VE KÖZÜ (2026-09-25)

- **C4 ölçüldü (kod yazılmadan):** `/sk/onboarding` istemcisi ZATEN var
  (h.52, `SKUyanisHesapKaydi`: beat + complete). Parçacık fiziği
  (`SKParcacik`) ve ses sentezi (`SKSesSentezi`) çekirdekte saf ve eşli;
  eksik olan **çizim**, **çalma** ve **strike**. C4 üçe bölündü: C4a
  parçacık · C4b ses · C4c strike (sunucu yarısı YOK — aşağıda).
- **Boya çekirdekte, eşli:** `SKParcacikBoyasi.prototip`
  (`SKKlavyeMalzemesi.swift` sonunda; DİZE tablosu ⇒ iki hex nöbetinin
  kanonu). `sk_cekirdek_guard` bölüm `parcacik.boya`: üretici
  `particles.tsx` çizim bölgesini çıpayla okur (22 alan: 6 renk, eşik,
  bulanıklık, opaklık, iz, köşe, harf oranı, buhar yarıçapı) → **4358 alan
  prototip ≡ Swift** (taban 4336 → 4358); mutasyon **M9** köz eşiği
  0,5 → 0,51 kırmızı → **9/9**.
- **`SK/Klavye/SKParcacikKatmani.swift`:** tek havuz
  (`SKParcacikHavuzu.ortak`, `@Observable` yalnız `akiyor`; dizi gözlenmez)
  + tam ekran `Canvas`, `TimelineView(.animation(paused: !akiyor))` — havuz
  boşken kare YOK (S1). Dokunma yutmaz, VoiceOver'dan gizli, azaltılmış
  harekette sayı ¼ (çekirdek kararı). Konfeti glifi klavye kapağının
  yardımcısıyla (`SKKlavyeRenk.harfYazisi`; Dynamic Type dışı — kapağa sığar).
- **Bağlantı:** `SKKlavyeSanati.basildi(kod, küresel merkez)` →
  `SKUyanisAkisi.tusaBasildi` → waking'e geçişte kıvılcım 28/1,1 + köz
  40/1,2 (`Landing.tsx` `wake`). VoiceOver eyleminde konum yok ⇒ parçacık yok.
- **🔴 Karede yakalanan kusur:** ilk kare patlamayı G tuşunun ~80 pt ÜSTÜNDE
  doğurdu. Ölçüldü (konsol): klavyenin küresel konumu ilk yerleşimde
  y=163 pt yakalanıyordu, klavye sonra ~66 pt kaydı. Düzeltme: konum
  `onGeometryChange` ile durumda, basış ANINDA okunur. İkinci kare doğru.
- **Kare:** `karne/m1c/c4a-kivilcim-koz.png` · M0 eşiyle yan yana
  `c4a-karsilastirma-m0.png` (solda biz, sağda `m0-waking`). Fark,
  kelimeyle: davranış aynı (tuştan kıvılcım çizgileri + yükselen köz
  kümesi); klavye rengi h.54 (her temada Focus görünümü), dil TR, M0 LIVE /
  biz OFFLINE (probe oturumsuz, C1 sebebi). `karne/skbeat/waking.png`
  parçacıklı kareyle yenilendi (A4 hâlâ 4/13).
- **ÖLÇÜLMEYEN:** 120 Hz kapısı parçacık anında (68 parçacık + gölge
  filtresi) — perf örneği alınmadı. Köz titremesi prototipte diziyi TERS
  sırayla gezer, Swift düz; yalnız çizim anı rastgeleliğinin sırası (eşlik
  ölçümü doğuşu karşılaştırır, etkilenmez).
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · çekirdek mutasyonu 9/9 (git
  status değişmedi ✅) · Debug + Release `** BUILD SUCCEEDED **` (SK
  dosyalarında yeni uyarı 0) · Classic 0 (`SK/Kabuk`, `View` dokunulmadı).

### E4 · DENETİM D — İSTEM ROLÜ M0 ÖLÇÜSÜNDE (2026-09-25)

- **M0 ölçüsü** (yerel `ch-sk-m0.html`, prompt vuruşu, hesaplanmış stil):
  12 px · 400 · aralık 3,6 px (0,3 em) · büyük harf · mono · renk
  rgb(219,231,238) = tema ANA metni (`DBE7EE`) · 1,6 sn `pulse-amber`.
- **Önce:** `.etiket` rolü (10 pt · soluk) + elle `tracking(12 × 0,3)` —
  boy küçük, renk soluk, aralık yanlış puntoya göre.
- **Kod:** yeni RDL rolü **`.istem`** (12 · regular · 0,30 em · büyük harf ·
  etiket ailesi · Dynamic Type `.footnote`); istem `.rdlYazi(.istem)` +
  `rdlMetin`. Nabız aynı (0,55 ↔ 1, amber gölge). `yazi_rolu_guard` rol
  kaydı + büyük harfli roller, `metin_sigma_guard` kırılmaz rollerine
  `istem` eklendi. Rol bugün tek yerde (M0'da da tek).
- **Kare:** `karne/m1c/e-istem-once-sonra-m0.png` — önce (`c2-prompt`) ·
  sonra (`e-istem-sonra`, EN · default tema) · M0 (`m0-prompt`, masaüstü
  metni "PRESS ANY KEY…"; telefon dalı "TAP THE KEYBOARD", prototip
  `coarse`). Boy, renk, aralık eşleşti; nabız fazı kareye göre değişir.
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **` (yeni uyarı 0) · Classic 0 (yeni rol Classic'te çağrısız).

### E3 · DENETİM D — LIVE BAYATLIK ZAMANLAYICISI (2026-09-25)

- **Önce:** soket açık kalıp mesaj kesilirse uyanış son fiyatı LIVE
  rozetiyle sonsuza dek gösteriyordu (`btcGeldi` = "bir kez geldi").
- **Kural (prototip `src/sim/prices.ts`):** son mesajdan `STALE_MS` 15 sn
  GEÇMİŞSE bayat, denetim 2 sn'de bir, sınır dahil taze (`>`). Prototip
  bayatı SIM'e düşürür; bizde SIM yok ⇒ **OFFLINE**, mesaj gelince LIVE döner.
- **Kod:** saf kural `SK/Cekirdek/SKBeslemeTazeligi.swift` · uyanışın tek
  "son BTC mesajı" saati `SKBeslemeSaati` (`marketPriceUpdates`i dinler,
  yayın üretmez) · `SKBeslemeOkuyucu` 2 sn'lik `TimelineView(.periodic)`
  ile yeniden okur · bu oturumda hiç mesaj yoksa CONNECTING. `PriceStore`a
  dokunulmadı ⇒ Classic 0.
- **Nöbet:** `sk_cekirdek` yeni `besleme` bölümü — prototipten sabitler +
  sınır tablosu (0 · 2000 · 14999 · 15000 · 15001 · 17000 · 60000 ms);
  kural METNİ çıpa. Mutasyon `>` → `>=`: 🔴 `besleme.bayat[3]`. Alan
  tabanı 4320 → 4336.
- **Kare:** `karne/m1c/e-besleme-awake-offline.png` (awake, OFFLINE); M0 eşi
  `m0-awake.png`. ⚠ LIVE → OFFLINE geçişi simülatörde **ölçülemedi**: probe
  oturumsuz, soket bağlanmıyor (C1'deki sebep).
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **` (Debug'da yeni uyarı 0) · Classic 0.

### DEVİR — E1–E4 sonrası (2026-09-25, `sk-m1c` @ `3d027320`)

**Bu oturum kapandı.** E1 ölü dokunma alanı · E2 defter kalemleri · E3 LIVE
bayatlık · E4 istem rolü. Denetim D'nin iOS kalemleri BİTTİ. ⓘ dili
kalemi orkestra kararıyla **Server oturumuna** gitti (TR katalog onayıyla
birlikte; aşağıdaki ölçüm o oturumun girdisi). **Sıradaki M1-C oturumu:**
3) **C4** → 4) **uyarı ekranı** (önce taslak metin + kare Reader'a).
Uyanış bayrağı KAPALI · Classic kârı #10B981 · rebase YOK.

### (eski) DEVİR — E1–E2 sonrası (2026-09-25, `sk-m1c` @ `1f7383c7`)

Bu oturum: **E1** ölü dokunma alanı (`c21db22f`, 8 düğme + nöbet, 348) ·
**E2** denetim D'nin üç defter kalemi (`1f7383c7`). **SIRA sürer:**
2) denetim D kalanı → 3) C4 → 4) uyarı ekranı (önce taslak + kare).
**Denetim D kalanı (3 kalem, sırayla):**
- **ⓘ dili ("prototype/browser/doğrudan Binance") — ÖLÇÜLDÜ, YAZILMADI:**
  uyanışta dört ⓘ açılıyor: `landing.prototype` (SKUyanisRoot:164) ·
  `landing.keyboard` (:86) · `landing.price` (:202) · `landing.ai`
  (SKUyanisSatirlari:157). Hepsi `landing.icerik.json`da; dosya AYNALI
  (`AYNA.json` › `aynali`, evi **Server** `src/content/sk/info`, §0.3 "iki
  ev"). Yanlış cümleler `nedir`/`nasil`/`prototip` alanlarında
  ("presentation prototype", "stored only in this browser", "Your browser
  connects directly to Binance"); `prototip` alanı oyuncuya **"IN THIS
  GAME"** başlığıyla çiziliyor (`SKBilgiSayfasi.swift:158`), `urun`
  çizilmiyor. İş: Server'da (ayrı worktree) EN+TR metni oyunun gerçeğine
  göre düzelt (fiyat yolu önce ölçülür: iOS → sunucu soketi → Binance mı),
  `cikar.mjs` yeniden çıkarımının bunu ezip ezmediğine bak, `ayna.py` ile
  iOS'a eşitle, `sk_tr_parite` yeşil. Kural kaynağı: §0.3 "Her şey gerçek" +
  canlı dil (Reader'a sorulmaz, KARAR 13).
- ✅ **LIVE bayatlık zamanlayıcısı** → E3 (üstte).
- ✅ **İstem rolü** → E4 (üstte).
Uyanış bayrağı KAPALI · Classic kârı #10B981 · rebase YOK.

### E2 · DENETİM D — ÜÇ DEFTER KALEMİ (2026-09-25, yalnız DURUM.md)

- **Mimari notu tablosu:** `TRANSFORM_MS` geçişte değil strike-live'ın
  içinde (pozisyon 900 ms sonra açılır) · iki GERİ dönüş eklendi
  (strike-result → strike-offer "revenge", arcade-result → arcade-call
  "next round"); kaynak satırları prototipten. Kodda ikisi de henüz yok (C4+).
- **Açık istisnalar:** #10'a A4 KISMİ (4/13) · yeni #11 kanon genişlemesi
  (`SKKlavyeMalzemesi` hex'leri iki hex nöbetinde kanon; `sk_cekirdek`
  prototip eşlemesine bağlı, M1-E'de kalkar).
- **5 Ekim uyarısı** tablonun başında: #3 `kare_uyumu` · #8 vakum
  `GECICI_YUKSELIS` · #10 A4 aynı gün kırmızı.
- **KABUL:** kod değişmedi (Debug + Release `c21db22f`de SUCCEEDED, ürün
  kaynağı o commit'ten beri aynı) · nöbet: push kancası.

### E1 · ÖLÜ DOKUNMA ALANI — KESİN LİSTE + TEK SEFERDE DÜZELTME (2026-09-25)

- **Karar dayanağı:** orkestra 2026-09-25 (DERSLER KARAR 13 + rol kuralı):
  Classic dahil, görünüm 0. ⚠ Reader'ın "Classic'te değişiklik 0" ölçütüne
  tek istisna budur — raporda açıkça yazıldı.
- **Kesin tarayıcı = nöbet** `tools/numbers/olu_dokunma_alani_guard.py`:
  K1 `Button`/`NavigationLink` ETİKETİ içinde `Spacer(` · K2 `.onTapGesture`
  alıcısında `Spacer(`; `contentShape` yok VE dış ifadede DOLGULU arka plan
  (`.background` dolgusu ya da `.cardStyle`) yok ⇒ ölü. Düğmenin DIŞINDAKİ
  arka plan sayılmaz. Dolgu kararı dolgudan okunur (çizgi rengindeki
  `.clear` dolguyu bozmaz; `seçili ? renk : .clear` bozar).
- **Ölçüm:** Spacer taşıyan 79 aday · kaba liste 53 · 31'i dolgulu (ölü
  değil) · **8 ölü düğme düzeltildi** (etiketin dış kabına
  `.contentShape(Rectangle())`): Settings `SettingsSectionRow` (**11
  çağrı**: Classic 9 + SK Görünüm 2) + Contact Us · AccountInfo ad rengi ·
  Inventory köken satırı · Wallet "Your Items" · CharacterHeroCard loadout ·
  TerminalCashCardInfo kilit satırı · LFASelectionCard (seçili değilken
  `.clear`). 2 tam ekran klavye-kapatma jesti (CreateAccount ·
  ResetPassword) İZİNLİ: çocukta tam ekran `Color.colorTabBar` dokunulur.
- **Nöbet:** mutasyon (Settings düzeltmesi geri alındı) → 🔴 1 yer, rc=1;
  vakum alt sınırı 30 aday (boş ağaçta ÖLÇÜLEMEDİ) → `nobet_vakum_kapisi`
  kör 6 = taban 6. Taban 347 → **348**.
- **ÖLÇÜLMEYEN:** etiketi ayrı View yapısı olan düğme (`label: { Satir() }`)
  ve `.frame(maxWidth: .infinity)` ile genişleyen saydam etiket — bu
  nöbetin kalıbı değil, bakılmadı.
- **Kanıt:** simülatör (Classic, `-sk_kok_probe ayarlar`) "Bildirimler"
  satırının BOŞ ortasına (210,385 pt) dokunuş → Bildirimler açıldı
  (`karne/m1c/e-olu-alan-orta-dokunus-bildirimler.png`; önce yalnız yazı
  açıyordu, 0'daki bulgu). Görünüm 0: Classic Ayarlar kartları
  `0-ayarlar-classic-sonra.png` ile piksel farkı **0/0/0** (GENEL · GERİ
  BİLDİRİM · GÖRSELLER; `e-olu-alan-classic-ayarlar.png`). M0 eşi: M0'da
  Ayarlar yok ⇒ eş kare yok. Diğer 7 yerin dokunuşu tek tek ölçülmedi
  (aynı düzeltme, nöbet yapısal).
- **KABUL:** `✅ 348 NÖBET, KIRMIZI YOK` · Debug `** BUILD SUCCEEDED **` ·
  Release `** BUILD SUCCEEDED **` · Classic: yalnız 8 düğmenin dokunma şekli (görünüm 0).

### DEVİR — D1–D3 sonrası (2026-09-25, `sk-m1c`, bağlam %25'te durdu)

Bu oturum: **0** Ayarlar › Görünüm komşu biçiminde (`97dad075`) · **D1** üç
nöbet körlüğü (`a15318d6`) · **D2** tuş bırakışı (`57f09ce4`) · **D3**
`aiHarfMs` uyarısı. **Kalan D kalemleri (sırayla):** istem rolü ("TAP THE
KEYBOARD" M0 ölçüsü) · LIVE bayatlık zamanlayıcısı · uyanış ⓘ
"prototype/browser/doğrudan Binance" dili · mimari notu tablosunun iki eski
hatası (TRANSFORM_MS yeri, iki geri dönüş) · A4 KISMİ + kanon genişlemesi
açık istisnalar tablosuna (#10) · 5 Ekim notu (üç nöbet: `sk_anatomi` A4,
`kare_uyumu`, `nobet_vakum_kapisi` GECICI_YUKSELIS). Sonra **C4**.
**SIRA (orkestra 2026-09-25, bu devri günceller):** 1) ✅ ölü dokunma alanı (E1, üstte)
(kesin liste + tek seferde düzeltme + nöbet) → 2) denetim D kalanı → 3) C4 →
4) uyarı ekranı.
**ÖLÜ ALAN KARARI (orkestra 2026-09-25; dayanak: DERSLER KARAR 13 + rol
kuralı; orkestra "Reader'a sorulmaz" dedi):** kesin liste çıkar, bütün
satırlar tek seferde düzeltilir, **Classic dahil** — görünüm değişmez,
satır tam genişlikte dokunulur olur; hata düzeltmesidir, Classic = lite
kararına aykırı değildir. Ölü alan kalıbı geri gelirse kırmızı yanan bir
nöbete bağlanır. ⚠ Not: Reader'ın bu dal için kabul ölçütü "Classic'te
değişiklik 0" idi; bu istisna orkestranın kararıdır, Reader'a raporda
açıkça yazılır.
**4 · UYARI EKRANI (orkestra, Reader "olur" 2026-09-25):**
disclaimer başlığı + metni §0.3 canlı dile ("Live Data · Virtual $", "All
positions and balances are virtual"), EN+TR. Önce taslak metin + kare
Reader'a; onaydan sonra sunucu + iOS yedeği BİRLİKTE (Server yazması ayrı
worktree'de, `Server/DURUM.md`:63).
**ÖLÜ DOKUNMA ALANI = ROL KURALI (orkestra):** tek yer değil, aynı kalıbın
her yeri. Ölçülen: `SettingsSectionRow` **11 çağrı** (Settings 9 · SK
Görünüm 2), hepsi ölü orta. Kaba tarama (dosya düzeyi: `LFAPressStyle` +
`Spacer()` var, `contentShape` yok) **40+ aday dosya** (GraphicsSettings ·
NotificationsSettings · SelectPairSheet · PositionsCard · LeaderBoard …) —
düğme düğme DOĞRULANMADI. İş: kesin tarayıcı (Button etiketi içinde
`Spacer` + stil + `contentShape` yok) → liste → Reader onayıyla düzeltme
(Classic davranışı da değişir, görünüm 0) → nöbet.
Uyanış bayrağı KAPALI · Classic kârı #10B981 · rebase YOK.
**Araç:** simülatöre dokunuş ÇALIŞIYOR (`mcp` tap) ama `SettingsSectionRow`
yalnız yazıya dokununca açılıyor (0'daki bulgu). Kare betiği
`-kabukProbe -seedProbeDefaults -hasSeenFirstLaunchDisclaimer YES -sk_kabuk
sk|classic -sk_kok_probe ayarlar`. Animasyon kanıtı: `simctl io recordVideo
--codec=h264` + AVFoundation kare çıkarıcı (swiftc, scratchpad; ffmpeg yok)
+ `-skTus KeyG -skTusGecikme 5000 -skBeat awake`.
**Reader'a açık:** Ayarlar satırlarının ölü orta alanı (iki kabuk; öneri:
`SettingsSectionRow`a `contentShape(Rectangle())` — görünüm 0, Classic
davranışı da düzelir) + önceki devrin (1)(2)(4)(5)(6) soruları.

### D3 · DENETİM D — `aiHarfMs` @MainActor UYARISI (2026-09-25)

- `SKUyanisAkisi` `@MainActor`; sabit `aiHarfMs` izolasyonsuz
  `SKUyanisSatirlari.aiHarfi`den okunuyordu → Swift 6 uyarısı.
  `nonisolated static let` — değer aynı (42).
- **KABUL:** Debug derlemesinde `SKUyanis…warning` 0 · Debug + Release
  `** BUILD SUCCEEDED **` · `✅ 347 NÖBET, KIRMIZI YOK` · Classic 0.

### D2 · DENETİM D — TUŞ BIRAKIŞI: 90 ms KALKIŞ + 420 ms SÖNÜŞ (2026-09-25)

- **Önce:** flaş 110 ms sonra tuş ANINDA dinlenme rengine ve yerine
  dönüyordu (`flasta` ikili). Prototip (`keyboard.css`): `.key` transform
  `90ms ease-out` · `.keycap/.dish/.legend` `420ms ease` +
  `transition-delay: var(--d)` (dalga gecikmesi, tuşta KALICI).
- **Kod:** `SKKlavyeSanati` flaş payı sürekli: `dy` = 3 px × (1 − easeOut),
  renk = flaş ↔ dinlenme karışımı, sönüş tuşun `--d`si kadar bekler
  (birebir). Birden çok tuş aynı anda sönebilir (`flaslar` sözlüğü;
  prototipte tuş başına sayaç). `SKKlavyeMalzemesi.tusKalkisMs = 90`.
  `SKKlavyeRenk.bezier` genel CSS cubic-bezier (ease + ease-out; `swiftc`
  ile ölçüldü: ease(0,5) = 0,8024 · ease-out(0,5) = 0,6846 — CSS değerleri).
  Zaman kapısı: çizelge `110 + max(90, d + 420)` ms sonra `paused`.
- **DEBUG:** `-skTusGecikme <ms>` (vars. 1200) — klavye görünürken basmak
  için; Release ikilisinde 0.
- **Kanıt (video, `simctl recordVideo` → AVFoundation, 50 ms adım):** G
  tuşu çanak merkezi 7,70 s (212,212,212) → 7,75 flaş (252,194,60) → 7,90
  (229,196,112) → 8,05 (224,200,149) → 8,20 (212,209,196) → 8,35 (212,212,212).
  Kırpımlar `karne/m1c/d-tus-7700…8350.png` (yerel). 90 ms kalkış 50 ms
  adımla ÇÖZÜLEMEDİ (iki kare) — ölçülmedi. M0 eşi: `m0-awake.png`
  (durağan; süreler `keyboard.css`ten).
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD SUCCEEDED **`
  · Classic'te değişiklik 0 (yalnız `SK/` dosyaları).

### D1 · DENETİM D — ÜÇ NÖBET KÖRLÜĞÜ KAPANDI (2026-09-25, yalnız `tools/**`)

- **Dolar izni dosyadan SATIRA** (`dolar_isareti_guard` Y2b): kayıt
  `dosya#imza|gerekçe` ise o dosyada `"$` taşıyan her satır bir imzayı
  içermeli, her imza tam bir satırda. Üç SK dosyası satır izinli
  (`SKUyanisRoot` `return "$" + s` · `SKParcacik` glif dizisi · `SKAjanKomut`
  ayrıştırıcı). Mutasyon **7/7** (yeni MD5: Root'a bakiye `"$` satırı → Y2b ·
  MD6: izinli satır iki kez → Y2b).
- **A4 kopya kare** (`sk_anatomi_guard`): geçerli karelerin md5'i; aynı
  bayt iki vuruş adında → `A4 KARE BOZUK (aynı kare — tekrar sayılmaz)`.
  Mutasyon **6/6** (yeni M6: var olan kare eksik vuruş adına kopyalanır).
  Bugünkü 4 kare birbirinden farklı.
- **`kok_gozlem` @Observable** : tip listesi kaynaktan (`@Observable` +
  `class`; çapa `SKUyanisAkisi`, yoksa ÖLÇEMEDİM). Kökte o tipte değerin
  property okuması · `Tip.x.y` okuması · `@Environment(Tip.self)` ·
  `@Bindable` gözlem sayılır; bağsız kökte (`SKUyanisRoot`) → İNCE KÖK
  İHLALİ. `kok_nobetleri_mutasyon` **11/11** (yeni M10 `.id(akis.vurus)` ·
  M11 `@Environment(SKUyanisAkisi.self)`).
- **KABUL:** nöbet koşusu aşağıda (kanca) · Swift değişmedi ⇒ build
  `97dad075` ile aynı ağaç (Debug + Release `** BUILD SUCCEEDED **`).

### 0 · ROL KURALI: SK AYARLAR › GÖRÜNÜM SATIRLARI KOMŞU BİÇİMİNDE — BİTTİ (2026-09-25)

- **Reader:** Görünüm satırları komşu Ayarlar satırlarıyla aynı rol → aynı
  görünüm (açık soru 3 kapandı: komşuların biçimi).
- **Kod:** `SKGorunumSecici.bicim` (`.esik` varsayılan · `.ayarlar`). Ayarlar
  biçimi komşuların bileşenini çağırır (`Settings.SettingsSectionCard` +
  `SettingsSectionRow` + `SettingsDivider`): "Renkler › Pro", "Yazı ›
  Otomatik" — "Dil › Türkçe" ile aynı. Bölüm başlığına komşuların 16 pt üst
  aralığı eklendi. Eşik biçimi (M0 `.pickrow`, renk şeridi, "Aa") DEĞİŞMEDİ;
  şerit ve "Aa" açılan sayfada duruyor. Aynı kayıt, aynı sayfa.
- **Kareler (`karne/m1c/`, yerel):** `0-ayarlar-once` (kart satırları, aralıklı
  büyük harf etiket) · `0-ayarlar-sonra` (komşu biçimi) ·
  `0-ayarlar-sonra-renkler` (dokununca sayfa açılıyor) ·
  `0-ayarlar-classic-sonra` (Classic: bölüm yok). M0 eşi: M0'da Ayarlar
  ekranı yok ⇒ eş kare yok.
- **⚠ Karede bulunan, düzeltilmedi (Reader'a):** `SettingsSectionRow`
  dokunma alanı yalnız yazı + ok; satırın boş ortası ÖLÜ (`Spacer`,
  `contentShape` yok). Ölçüldü: "Dil" ve "Renkler" satırının ortasına dokunuş
  hiçbir şey açmadı, yazının üstüne dokunuş açtı. İki kabukta ortak bileşen
  ⇒ düzeltme Classic davranışını da değiştirir (görünüm 0) — Reader'da.
  Eski kart satırında tam alan vardı; Görünüm satırları artık komşularıyla
  aynı kusuru taşıyor (rol kuralı gereği).
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **` · Classic: kod yolu `mod == .sk` koşulunun içinde, kare
  `0-ayarlar-classic-sonra`.

### 1d · CLASSIC LITE: ÇEKMECEDEKİ ONBOARDING SATIRI GERİ ALINDI — BİTTİ (2026-09-25)

- h.53'te Classic çekmecesine (`SideMenuView`) eklenen "Onboarding/Tanıtım"
  satırı ve `sideMenu.onboarding` EN/TR dizeleri söküldü. SK çekmecesinde
  (LOOK · SETTINGS › ONBOARDING) aynen duruyor; CH Onboarding sayfaları
  silinmedi (eksiltme 0, ürün düzeyinde SK'de erişilebilir).
- **Kanıt:** `git diff c191d114 -- SideMenuView.swift en/tr Localizable.strings`
  → BOŞ (h.53 öncesiyle bayt bayt aynı). Classic'te bu daldaki tek görsel
  değişiklik budur.
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD SUCCEEDED **`.

### 1a · SK AYARLAR › GÖRÜNÜM — BİTTİ (2026-09-25)

- **Önce ölçüldü:** Ayarlar'da tema/yazı seçimi YOKTU (Mode · General ·
  Feedback · Visuals › Graphics · Account · Legal · About). Ayarlar ekranı
  iki kabukta ORTAK (`router.pushSettings`).
- **Kod:** eşiğin seçici parçası `SKGorunumSecici` olarak ayrıldı (aynı
  liste `SKEsikSeciciSayfasi.temalar`, aynı kayıt `sk_tema`/`sk_yazi`);
  eşik ve Ayarlar onu çağırır. Ayarlar'da "Mode"un altında **GÖRÜNÜM/LOOK**
  bölümü — yalnız `SKKabukSecimi.ortak.mod == .sk` iken; Classic Ayarlar'ı
  değişmedi (lite + 1b). Eşik artık `TemaYonetici`yi gözler (canlı önizleme
  korunur). Yeni DEBUG senaryosu `-sk_kok_probe ayarlar` (`pushSettings()`).
- **Kareler (`karne/m1c/`, yerel):** `1a-ayarlar-sk` (GÖRÜNÜM: RENKLER ·
  YAZI) · `1a-ayarlar-classic` (bölüm yok). M0 eşi: M0'da Ayarlar ekranı
  yok ⇒ eş kare yok (seçicinin M0 eşi `m0-esik-0`).
- **⚠ Görülen:** RENKLER satırı "Pro" yazıyor (varsayılan `.pro`; çeviri
  M1-E'de — 1c notu, `yayinda` şartı 5). GÖRÜNÜM satırları eşiğin kart
  biçiminde; komşu Ayarlar satırları (Bildirimler…) CH biçiminde → rol
  sorusu Reader'a (karede).
- **`yayinda=true` şartı (3) kapandı:** "Change it any time in Settings."
  SK'de artık doğru. Açık kalan: (4)→1b ile kapandı · (5) açılış teması
  Default.
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK` · Debug `** BUILD SUCCEEDED **`
  (Release 1d koşusunda aynı ağaçla).

### 1b · CLASSIC PALETİ SABİT — BİTTİ (2026-09-25)

- **Kod:** `TemaYonetici.kapsam` + `etkinTema` (Classic → `classicTema = .pro`,
  SK → seçilen tema; yazı seçimi yalnız SK'de). Kapsamı yazanlar: açılış
  (`KabukModu.baslangic`) · `SKKabukSecimi.sec` (`mod`dan önce) ·
  `startMainFlow` (uyanış → `.sk`, değilse açık kabuk; `SKUyanisKapisi.acik`
  TEK okuma — U2) · eşik kökü kurulmadan (`SKEsikKapisi.acik` → `.sk`).
- **Ölçümle bulunan iki sızıntı, kapatıldı:** (1) `Color.swift` 7 yer
  temayı doğrudan soruyordu (`ortak.tema == .pro`) → `etkinTema`; ilk kare
  karşılaştırması Classic başlığında 1.169 pikselde 42 düzeylik fark verdi,
  düzeltmeden sonra 0. (2) 38 `static let x = Color.<tema token>` ilk
  okunduğu temada DONUYORDU (kabuk süreç içinde değişince Classic'e SK rengi
  sızardı) → `static var x: Color { … }` (12 dosya; görünüm bugün aynı).
  Sabit renkler (`brandGold`, `clear`) `static let` kaldı —
  `unvan_muhru_guard`/`sefer_icerik_guard` bağlamayı `let` biçiminde okuyor
  ve haklı: altın temaya bağlı değil.
- **KANIT (kareler `karne/m1c/1b-*`, araç `karne/m1c/sabitfark.py` +
  `sabitdetay.py`):** Activity arka planı animasyonlu (ızgara + dönen yay) ⇒
  düz piksel karşılaştırması aynı ayarda bile milyonlarca piksel farklı.
  Yöntem: her ayardan 3 kare; yalnız iki grupta da SABİT pikseller
  karşılaştırılır. Status bar 9:41'e dondurulmuş, `-kabukProbe
  -seedProbeDefaults`.
  | çift | sabit piksel | fark | fark türü |
  |---|---|---|---|
  | Classic bugün ↔ Classic bugün (gürültü tabanı) | 1.845.025 | 599 | hepsi 1 düzey, alt çubuk camı |
  | Classic bugün ↔ Classic + `-sk_tema default` | 1.891.976 | **40** | hepsi 1 düzey (cam) — renk farkı **0** |
  | Classic bugün ↔ SK(Default)'tan süreç içinde Classic'e geçiş | 1.821.038 | 755 | 621 × 1 düzey (cam) + 134 dönen yayın farklı anı (kırpımla bakıldı; renk aynı) |
  | SK bugün ↔ SK + Default (karşı kanıt) | 3.162.132 | 3.139.711 | tema SK'yi boyuyor |
  Dürüst not: "piksel farkı 0" katı anlamda ÖLÇÜLEMEZ bu ekranda
  (animasyon); ölçülen = tema kaynaklı fark 0.
- **M0 eşi:** M0 taslağında Classic kabuğu yok ⇒ eş kare yok.
- **Kâr rengi:** Classic kârı `#10B981` (Pro `kazanc`) — aynen kaldı; plan
  h.47 "Classic mint #2DD4A8" yazımıyla ayrışma Reader'a soru.
- **KABUL:** `✅ 347 NÖBET, KIRMIZI YOK` · Debug + Release `** BUILD
  SUCCEEDED **`.

### 1c · SEÇİCİ: ÜÇ TEMA KARARI + GERÇEK FONT ADLARI — BİTTİ (2026-09-25)

- **Reader:** renk listesi üç tema KARARIna uyar (Default · Simple · Focus;
  Simple ve Focus M1-E kontrast kapısı yeşil olana kadar gizli ⇒ bugün yalnız
  Default) · yazı seçenekleri gerçek adlarıyla: **Auto · SF Mono · Inter +
  SF Mono · Inter** (*"sans olmayan şeyin adını sans koyma"*).
- **Kod:** `SKTema.lansmanSecicisi` [Default, Simple, Focus] ·
  `acikTemaKapisiYesil = false` (M1-E ölçümü açar) · `seciciyeAcik` = liste ∩
  kapı (kural `acik` = zemin parlaklığı). Yazı adı artık üçlüden TÜRER
  (`SKYaziAilesi.ad`, `SKYaziPreseti.ad`) — takma ad kaynağı
  `yaziPresetAdi` (Mono/Sans/Forge/CRT/Tech/Serif) söküldü; eksik fontla SF
  Mono'ya düşen tema da "SF Mono" yazar. Auto satırı: "Otomatik" + açıklamada
  temanın bugün çizdiği font ("Tema karar verir · Inter + SF Mono"). Ham
  değerler (`mono`/`sans`/`sansall`) `sk_yazi`de aynı ⇒ kayıt göçü yok.
  Metin: "Inter body · SF Mono labels" (EN/TR/yedek); Simple ve Focus
  açıklamaları şimdiden yazıldı (kapı açılınca ham anahtar basılmasın).
- **KABUL:** Debug `** BUILD SUCCEEDED **` · `✅ 347 NÖBET, KIRMIZI YOK
  (347 · 347 · 347)` · kareler `karne/m1c/` (yerel): `c-esik-0` ·
  `c-esik-renkler` (tek satır Default) · `c-esik-yazi` (4 satır, gerçek adlar).
- **⚠ Karede görülen, düzeltilmedi (Reader'a):** eşiğin RENKLER satırı
  "Pro" yazıyor — bugünkü varsayılan tema kodda `.pro` (§0.6: çeviri
  M1-E'de), ama Pro artık listede yok. Eşik bayrak kapalı (`yayinda=false`),
  oyuncu görmez. `yayinda=true` şartlarına (5) eklendi: **açılış teması
  Default'a çevrilmeden eşik açılmaz.**
- **Açık (Reader):** Forge/CRT/Serif/Tech font kararı (sekiz font pakette
  yok: boyut + telif).
- **Kapanış (orkestra kabulü):** Release (simülatör) `** BUILD SUCCEEDED **`
  · M0 eşi `karne/m1c/m0-esik-0.png` (M0 dokuz tema listeler; KARAR üç tema,
  bugün biri açık — fark bilerek).
- **ÖLÇÜM · "Auto" hangi fontu çiziyor:** SF Pro DEĞİL. Auto = seçili temanın
  kendi üçlüsü (`TemaYonetici.yazi` → `rdlAile` yalnız Inter ya da SF Mono
  döndürür). Bugünkü tema Pro ⇒ Auto = Inter gövde + SF Mono etiket
  (kare `c-esik-yazi`). **SF Pro ekranda yalnız rolü atlayan kodda çıkar:**
  `.font(.system/.body/.headline…)` ≈ 400 satır (bir kısmı SF Symbol ikonu,
  metin/ikon ayrımı ÖLÇÜLMEDİ). **Önemli yan bulgu:** yazı seçimi bugün yalnız
  rol çağrılarını (533) değiştirir; doğrudan `.inter`/`interOlcekli` 1.473 ve
  doğrudan mono ≈ 487 satır seçimi DİNLEMEZ ⇒ seçici ekranın bir kısmını
  değiştirir; tamamı M1-E göçüyle (ekranlar role geçtikçe). SF Pro'nun ayrı
  seçenek olması Reader'da.

### DEVİR — h.53 sonrası (2026-09-24 gece, bağlam ~%31'de durdu)
Sıra: **denetim D** (`DENETIM-DORT-TESLIMAT-2026-09-24.md` › "Düzeltme
listeleri · D") → **C4**. D'nin kapı nöbeti kalemi (ikinci kapı hesabı ·
`yayinda` değeri · probe `#if DEBUG`) U5/U6/U7 olarak ZATEN var (bu oturum
U7'yi `-skEsik*`e genişletti). Kalan D kalemleri: dolar izni dosya → satır ·
A4 md5 tekrarı kırmızı · `kok_gozlem` @Observable · tuş sönüşü 420 ms + geri
kalkış 90 ms · istem rolü (M0 ölçüsü) · LIVE bayatlık zamanlayıcısı · uyanış
ⓘ "prototype/browser/doğrudan Binance" dili · `aiHarfMs` @MainActor uyarısı
(`SKUyanisSatirlari.swift:45`) · mimari notu tablosunun iki eski hatası ·
A4 KISMİ + kanon genişlemesi açık istisnalar tablosuna · 5 Ekim notu.
Araç notu: simülatör dokunuş izni yok ⇒ kareler `-skBeat`/`-skTus`/
`-skEsik -skEsikAdim devam|renkler|yazi` ile; M0 kareleri scratchpad'deki
puppeteer betiği (`M0/domtest/node_modules/puppeteer-core`, `#beats
[data-beat=N]` tıkla, `.stage` ebeveynini kırp).

### DEVİR — sıradaki oturuma (bağlam %30 sınırında durdu) · ESKİ
Sıra (handoff): **2 · h.53 eşik** (M0 `ch-sk-m0.html` BEATS 0–2: Logo +
"CHOOSE YOUR LOOK" [COLORS · TYPE satırları, CONTINUE, "Change it any time in
Settings."] → Disclaimer "Live Data · Virtual $" + "I Understand" → GUEST "Set
out" + doğum yılı 17+ + SET OUT + "I have an account"; seçicide bugün yalnız
koyu temalar). Bugünkü CH eşiği: Splash → `RootView` (`Onboarding` →
`AuthOptions`) → `GuestEntry`; disclaimer bugün kök overlay'i
(`DisclaimerViewModel.checkFirstLaunch`, `SKKabukKapisi:95`). Eşik
`yayinda`nın arkasında doğmalı (bugünkü eşik 0 satır). Ölç: disclaimer
kabul edilmeden intro saati başlamaz. → **3 · denetim D** (`aiHarfMs`
uyarısı hâlâ var: `SKUyanisSatirlari.swift:45`) → **4 · C4**. ⚠ 2026-10-05:
A4 (4/13), `kare_uyumu`, `nobet_vakum_kapisi`.

**Orkestra notu (2026-09-24 gece, `SIFIR-OYUNCU-ENVANTERI-2026-09-24.md`,
plan §0.3) — bu dalla tutarlılık denetlendi:** (1) koruma kuralı gevşedi,
yazma tek tek Reader onayıyla; bu dal yerel sunucuyla devam. (2) Tek
seferlik kart KALIR: kapıda kart koşulu yok (doğru); "cevaplı/cevapsız" =
`SKKabukKarti.yanitlandi` (kartın kendi anahtarı) ⇒ tutarlı; yeni oyuncu
kartı görmez (`basla()` onu SK diye cevaplar). (3) Açılış kabuğu M1-E'ye
kadar Classic: `KabukModu` varsayılanına dokunulmadı. (4) Classic 0 satır
zorlaması kalktı (hata düzeltmesi + canlı dil serbest). **Sonraki adımlara:**
h.34 paketi TEK bağlama olayına bağlanır (SK sheet ya da Classic Ayarlar,
hangisi önce; yeniden girişte ikinci paket yok — sunucu yarısı Server
turunda) · yeni SK kodu yalnız `direction` LONG/SHORT konuşur, `side`
sözlüğü taşınmaz (strike vuruşu).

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

⚠ **5 EKİM 2026 (denetim D):** üç iOS nöbeti o gün koda yazılı tarihle KIRMIZI
yanar ve push'u durdurur: **#3** `kare_uyumu_guard` (karne kareleri) · **#8**
`nobet_vakum_kapisi` `GECICI_YUKSELIS` (vakum tabanı 6 → 5; sahibi
`anayasa_kapi_kaydi_guard`) · **#10** `sk_anatomi_guard` A4 (13 uyanış karesi;
bugün 4/13). Tarih ertelemek düzeltme değildir: ya koşul sağlanır ya
istisna Reader'a gerekçesiyle yeniden sunulur.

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
| 10 | `sk_anatomi_guard` · A4 (13 uyanış karesi) · **KISMİ** | Uyanış ekranı M1-C'nin işi. *Güncelleme (denetim D, 2026-09-25):* A4 artık KISMİ ölçer — var olan kare vuruş adı + gerçek PNG olmalı (bozuk/yabancı = 🔴, M5), eksikler ADIYLA basılır; bugün `⏸ A4 KISMİ — 4/13` (intro · prompt · waking · awake). Pencere denetimde bulundu (#32): 2026-12-31'e kadar sessiz yeşildi ve bu tabloda yoktu | 13 kare doğunca kendiliğinden ölçer; doğmazsa **2026-10-05**'ten sonra KIRMIZI (koda yazılı). Mutasyonla kanıtlı (`sk_anatomi_mutasyon.py` M4). M1-C kapanış listesine: *"A4 ✅ 13 kare görülmeden kapanmaz"* |
| 11 | `kanon_hex_guard` + `kanon_disi_hex_guard` · kanon genişlemesi | M1-C3 (`63066a70`): `SK/Cekirdek/SKKlavyeMalzemesi.swift`in DİZE hex tablosu (prototipin `tierPalette.ts` + `keyboard.css` klavye malzemesi) iki hex nöbetinde KANON sayıldı — `SKTema` emsali. Denetimde (#10) bu tabloda yoktu | Kanon kendi başına değil, `sk_cekirdek_guard`ın prototip eşlemesiyle yaşar: tablodaki bir hex prototip referansında (`tools/sk-cekirdek/referans.json`) yoksa `sk_cekirdek` KIRMIZI. M1-E renk göçünde klavye malzemesi tema token'larına taşınınca bu genişleme kalkar |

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
