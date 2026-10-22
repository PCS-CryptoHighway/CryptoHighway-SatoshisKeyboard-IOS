# Blok 263 · Pro + Activity ilk-dokunuş takılması — önce/sonra (2026-10-15)

Soru: 219'un bulduğu iki ilk-kuruluş takılması (Pro dünyası 533–595 ms · Pro › ACTIVITY
422–431 ms) < 250 ms'ye iner mi? Davranış değişmeden.

Yöntem: dal `sk-ios-ilk-263` ← `sk-ios-kaydirma-219` 0d511d45. 219'un aracı aynen
(`CryptoHighwayUITests/Kaydirma219Olcum` + `scripts/kaydirma-olc.sh` + `kaydirma-trace-oku.py`),
imzalı **Release** build-for-testing (`SK_API_BASE=http://127.0.0.1:3000`, dd scratchpad), klon sim
**SK-ilk-263** `311A65C2…` ← SK-tf-203 (oturumlu). Her ölçüm 2 koşu × EN/TR, dört test geçti.
Taban build 0d511d45'in saf ağacından (`git archive`), sonra build dalın ucundan; aynı sim, aynı Mac.
Okuyucuya bu blokta **sembol dökümü** eklendi (hang başına yaprak self · uygulama çerçevesi ·
conformance çağıranı · pay).

Yük: Mac bütün gün 40–300 load. Betik yük kapısını artık **her dil öncesi** sorar (ilk taban
koşusu load 181'de çöktü: XCUITest ilk sürüklemede 308 s'de düştü, xctrace 34 dk asılı kaldı —
ikisi kendi PID'iyle kapatıldı, betik düzeltildi). Aşağıdaki koşular kapı açıkken başladı; koşu
içindeki yük her satırda.

## Sonuç — hang (Hangs instrument, ≥ 250 ms), ms

| Build | Koşu | Pro dünyası (koşan %) | Activity (koşan %) | Item Terminal | Yük (dil başı→son) |
|---|---|---|---|---|---|
| **önce** 0d511d45 | 1 EN | **512** (52) | **514** (97) | 270 (ilk kurulum) | 32 → 35 |
| önce | 1 TR | **665** (58) | **547** (97) | 317 (YÜK %33) | 35 → 15 |
| önce | 2 EN | **542** (56) | **443** (96) | 0 | 14 → 72 |
| önce | 2 TR | **710** (55) | **640** (95) | 456 YÜK + 303 (ilk kurulum) | 72 → 58 |
| **sonra-1** 57a98a79 + 6962b4f1 (adım 1+2) | 1 EN | **528** (57) | **407** (97) | 0 | 17 → 13 |
| sonra-1 | 1 TR | **610** (62) | **465** (95) | 0 | 13 → 21 |
| sonra-1 | 2 EN | **525** (54) | **456** (96) | 0 | 21 → 23 |
| sonra-1 | 2 TR | **663** (56) | **473** (96) | 0 | 23 → **208** |
| **sonra-2** 81a4c579 (adım 1+2+3) | 1 EN | **616** (59) | **508** (93) | 0 | 16 → 76 |
| sonra-2 | 1 TR | **684** (55) | **546** (97) | 0 | 76 → 16 |
| sonra-2 | 2 EN | **574** (60) | **458** (97) | 0 | 16 → **183** |
| sonra-2 | 2 TR | **642** (63) | **543** (96) | 266 (ilk kurulum) | 183 → **153** (5 dk 304) |

Ortalama: Pro **607 → 582 → 629 ms** · Activity **536 → 450 → 514 ms** (sonra-2 koşu 2 yük 150–300'de).
**Hedef (< 250 ms) iki ekranda da TUTMADI; ölçülebilir kazanç YOK** — sonra-1'in −16 %'sı sonra-2'de geri geldi, yani yük/gürültü payıydı. Sonra-2 izinde de `@Published` setter'ları (LFA 69+21 · Signal 13 · TrueMind 6 ms) hang penceresinde: `.task` taşıması Hangs ölçüsünde bir şey değiştirmiyor. Açılış takılması (207 konusu) 477–627 ms, değişmedi.

## Ne yapıldı ve izde ne görüldü

1. **`.onAppear` → `.task`** (LFAViewModel ağ çağrıları 12 dosya/17 yer; sonra Activity ağacı +
   Pro kökü öteki VM'ler 15 yer + `marketVM.start`). Beklenti: `@Published` setter'ları ilk
   kuruluş turundan çıksın. **Ölçüldü (sonra-1 izi): çıkmadı.** `isBadgeSlotsLoading.setter` 63 ·
   `getLfaIsLoading.setter` 21 · `SignalViewModel.isProgressLoading.setter` 13 · `TrueMind…isLoading`
   6 ms hâlâ hang penceresinde. Sebep: `.task` kapanışı bir sonraki main-queue turunda koşar ve o
   tur ilk commit'in hemen ardına yapışır; ana thread arada boşa düşmediği için Hangs instrument'ı
   aynı hang'i sayar (10-03 Ö1 dersiyle aynı: "takılma tek tur değil, ardışık dolu turlar").
   Oyuncu için fark: ilk kare bir tur önce commit olur; takılma süresi değişmez.
2. **Pro grafiği sonraki tura** (Ö1 emsali: `TradingChart`/WKWebView ilk turda kurulmaz). Beklenti:
   Pro hang'inin %45 **beklemede** geçen payı (ana thread CPU'da değil) WKWebView IPC'siydi.
   **Ölçüldü: değilmiş** — koşan payı %54–62 aynı kaldı, `WebView.init` izde zaten yalnız 5 ms'ydi.
   Bekleyen ~250 ms'nin ne beklediği Time Profiler'dan **ölçülemedi** (yalnız koşan thread'i
   örnekler; "Record Waiting Threads"/System Trace gerekir — sonraki dilim).
3. **Conformance kimden:** Activity hang'inde `swift_conformsToProtocol…` 131–140 ms; isteyen
   SwiftUI'nin kendisi — `BodyAccessor.makeBody` 70 · `DynamicPropertyCache.fields(of:)` 22–24 ·
   `TupleTypeDescription.init` 15 · Combine `Published.access` 7–10 ms. Yığında uygulama çerçevesi
   `UIApplicationDelegate.main()`e kadar yok → **tip adı izden çıkmaz** (SwiftUI jenerik çerçeveleri
   tipi silik taşır); bedel ilk ağaçtaki tip kümesinin tamamı. Pro hang'inde koşan kısım:
   conformance 88–101 · `FocusChamberEnvironment.body` kapanışı 25 · `UIImage.init(data:)` 14–16 ms.
   Blok 207'de uygulanmış bir çare yok (207 yalnız yük ayrımı ölçtü); 10-03 planının Ö2 (görünmez
   host'ta ön-ısıtma) hiç inşa edilmedi.

## Davranış / anatomi (kareler `kare/{once,sonra1}/*.png`, gitignore'lu; M0 `kare/m0/`)

Aynı test, aynı sim: `en-pro-activity.png` önce↔sonra **%2,0** piksel farkı — y 0–199 (saat, üst
şerit canlı değerleri) + y 600–699 (Activity giriş perdesi "The Reader on The Keyboard"
animasyonun o anki karesi); `tr-pro-activity` %1,7 aynı bantlar; `en-pro-itemterminal` %0,09 ve
`en-fun-terminal` %0,10 (yalnız saat). Bölüm sırası, kart sayısı, metin: aynı. Pro kökü karesi:
**ölçülemedi** (219 testi Pro köküne dokunuşta kare almıyor; grafik yer tutucusu saydam → fark
beklenmez, ölçülmedi). M0 yan yana: `kare/m0/m0-pro.png`, `m0-activity.png` (başsız Chrome,
`#scr`); bu dilim yerleşime dokunmadı, M0 ile iOS arasındaki bölüm sırası farkı 207'den beri
kayıtlı, bu dilimin konusu değil.

## Ölçülemeyenler
- Hitch (sim'de instrument yok) · ses/haptik (sim) · Pro kökü karesi · ana thread'in Pro'da
  neyi beklediği (Time Profiler koşmayan thread'i örneklemez) · tip başına conformance payı
  (yalnız ablation'la) · cihaz sayıları (Reader; dyld iOS 16+ cihazda uygunluk tablolarını
  önceden kurar, sim'de bu yok → cihaz sayısı sim'den küçük olabilir, ölçülmeden söylenemez).

Ham: `once/kosu{1,2}.log` · `once/kosu2-EN-cagiran.txt` (sembol dökümü) · `sonra1/kosu{1,2}.log` ·
damgalar; izler scratchpad'de (silindi).
