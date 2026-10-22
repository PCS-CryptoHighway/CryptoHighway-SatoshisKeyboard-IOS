# Blok 219 · kaydırma + dokunma probu (XCUITest + Time Profiler/Hangs) — 2026-10-15

Soru: TF 2010'un "ÖLÇÜLEMEDİ" kalan iki maddesi (tf-203): kaydırma ve elle dokunma.

Yöntem: dal `sk-ios-kaydirma-219` ← `origin/sk` 2fc7dabd. İmzalı **Release** build-for-testing
(`SK_API_BASE=http://127.0.0.1:3000`, tek dd scratchpad'de). Klon sim **SK-kaydirma-219**
`58CC7574…` ← SK-tf-203 (oturumlu). `CryptoHighwayUITests/Kaydirma219Olcum` oyuncunun yolunu
gerçek dokunuş ve parmak sürüklemesiyle yürür (Release'te `-sk_yol` derlenmez; argümanla yalnız
kabuk seçilir: `-sk_kabuk sk` = Ayarlar › Mode'un yazdığı değer): Fun › TERMINAL kökü (dikey 5+5) ·
Fun rayı · EVENTS · beş dünya alt navigatörden (her birinde ray 2+2 yatay, içerik 4+4 dikey) ·
Pro › ACTIVITY · ITEM TERMINAL · LIVE EVENTS (5+5 dikey). EN ve TR ayrı test.
`scripts/kaydirma-olc.sh` her dilde uygulamanın PID'ine `xctrace record --attach` (Time Profiler +
Hangs, microhang ≥ 250 ms) bağlar; `scripts/kaydirma-trace-oku.py` izi testin damgalarıyla adımlara
böler ve her hang'i sınıflar (ana thread o anda **koşuyor** muydu: < %50 = Mac yükü).
Yük kapısı: 1 dk load < 40 ve xcodebuild < 3 → koşu başı.

## Sonuç (iki koşu × EN/TR; dört iz)

| Koşu | Yük (baş → son) | Kaydırma pencerelerinde hang | Dokunuşta hang (uygulamanın kendi işi) |
|---|---|---|---|
| 1 EN | 21 → 18 | **0** (15 pencere) | Pro dünyası ilk açılış **559 ms** · Activity ilk açılış **425 ms** |
| 1 TR | 17 → **115** | 1 (251 ms, Activity — XCUITest a11y sorgusu) | Activity **865 ms** · Item Terminal **374 ms** + 14 hang "Mac yükü" (koşan %6–29) |
| 2 EN | 23 → 71 | **0** | Pro **533 ms** · Activity **422 ms** |
| 2 TR | 109 → 23 | **0** | Pro **595 ms** · Activity **431 ms** |

Açılış hang'i (ölçüm konusu değil, 207) dört izde 558–609 ms — 207 ile aynı sınıf.

**Kaydırma:** dört izin üçünde 45 kaydırma/ray penceresinin hepsi **hang 0**. Tek istisna koşu 1 TR
Activity'de 251 ms; ana thread o anda erişilebilirlik metni çözüyordu (`AccessibilityCore` 144/225 ms)
= testin kendi öğe sorgusu, oyuncunun parmağında yok. Koşu 1 TR'nin geri kalan 14 hang'inde ana
thread pencerenin yalnız %6–29'unda koştu (load 115'e çıktı) → Mac yükü; aynı adımlar koşu 2 TR'de 0.
Kaydırma sırasında ana thread 125–400 ms/s (sakin dokunuş penceresinde 28–90 ms/s; taban ≈ 38).

**Dokunma:** tekrarlanan iki takılma, ikisi de ekranın **ilk kuruluşu** (aynı oturumda ikinci
girişte yok; dünya bir kez kurulunca kalır):
1. Alt navigatörde **Pro**'ya ilk dokunuş: 533–595 ms. Ana thread pencerenin ~%55'inde koşuyor;
   yaprak `swift_conformsToProtocol…` (93 ms) + Swift tür metadata çözümü (37–48 ms), `FocusChamberEnvironment.body`.
2. Pro rayında **ACTIVITY**'ye ilk dokunuş: 422–431 ms (koşu 1 TR 865 ms, yüklü). %96 koşuyor;
   yaprak `swift_conformsToProtocol…` (117 ms) + metadata (79–88 ms); gövdede
   `LFAEquipmentSection.body` → `LFAViewModel.fetchAllBadgeSlots()` → `isBadgeSlotsLoading.setter`
   **71 ms** (body içinden eşzamanlı yükleme çağrısı — iz, düzeltme bu blokta yok).
Öteki dünyalara (Train · Keyboard · Signal · Fun) ve Item Terminal'e (koşu 2) dokunuşta hang **0**.
Dokunuş → `Selected` duvar süresi alt navigatörde 2,2–2,9 s; bu XCUITest'in yoklama + sükûnet
beklemesidir, kare süresi DEĞİL — hüküm hang tablosundan. Ray çipleri `Selected` izini
erişilebilirliğe vermiyor → çipte duvar süresi **ölçülemedi**.

## Ölçülemeyenler
- **Hitch (kare kaçırma): ÖLÇÜLEMEDİ.** Hitches instrument'ı simülatörde yok; 120 Hz kapısı (min fps ≥ 110,
  hitch ≤ 5 ms/s) cihaz kapısıdır, cihaz yarısı Reader'ın.
- **Events listeleri:** Fun › EVENTS "OFFLINE · NOT CONNECTED" (`/sk/events` 404, bayrak kapalı; 208'in
  "kapalı" düzeltmesi `sk`de değil) ve Pro › LIVE EVENTS "Closed on the server right now" (çip açılmıyor,
  ekran Item Terminal'de kalıyor) → kaydırılacak satır yok; liste kaydırması **ölçülemedi**.
  `pro-liveevents-dikey` penceresi fiilen Item Terminal'i kaydırdı.
- **Item Terminal:** TR karede "Çiftler yüklenemedi · Ağ hatası", fiyat "Henüz fiyat yok" — dolu
  liste kaydırması **ölçülemedi** (kaydırılan: boş/iskelet hâl).
- Ses/haptik: ölçülemedi (sim).

## Hüküm
Kaydırma: uygulama kaynaklı hang **0** (EN + TR, iki koşu). Dokunma: iki ilk-açılış takılması
(Pro dünyası ~0,55 s · Activity ~0,43 s), her oturumda bir kez; sınıfı 207'nin açılış takılmasıyla
aynı (Swift conformance/metadata ilk kurulum). TF kapısı için "elle dokunma/kaydırma ölçülemedi"
maddesi simülatör yarısında kapandı; hitch ve dolu Events/Item Terminal listesi hâlâ ölçülemedi.

Ham: `kosu{1,2}.log` · `kosu*-{EN,TR}-damga.txt` · `kosu*-test.log` · kareler `kare/{en,tr}-*.png`
(gitignore'lu). İzler scratchpad'de (silindi).
