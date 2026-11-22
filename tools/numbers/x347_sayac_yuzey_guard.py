#!/usr/bin/env python3
"""X347 GERİ SAYIM YÜZEYLERİ — X341'in açık kalan yüzeyleri + ekleri (TF 2017, bağımsız denetim tur 7 madde 6 · 2026-11-16)

X341 çekirdeği düzeltti (metin kadansın çözünürlüğünü basar; `x341_sayac_kadans_guard`). Denetim aynı kusurun açık
kaldığı yüzeyleri saydı: deneme çipi (her yeni oyuncunun üst çubuğunda 25 dakika boyunca onar saniye atlıyordu) ·
sinyal şeridi · Train P14 / P08 göstergesi · Arena kurul satırı (takvimsiz) · Arena «waited» (geçen süre geri sayım
kadansında) · iki satıra kırılabilen sayaç satırları · VoiceOver etiketi. Bu nöbet o yüzeyleri çiviler.

YASA: geri sayım metni kadans adımından ince çözünürlük basmaz — HER yüzeyde; basan her satır takvimlidir, tek
satırdır, VoiceOver'a kısaltmasız okunur.

  S · Saf sınav (swiftc; gerçek `CountdownCadence.swift` + `TimeWindow` + `SureBirimi` + `SKM3Bicim.sure` / `geriSayim` +
      `SKDenemeGorunumu.swift` + `SKDenemeKurali.sayacMetni` + `SKP09Sunum.kalan`): kalan 0 … 90.000 sn (üç kesirle) —
      adım > 1 sn iken ÜÇ yüzey metni de `TimeWindow.uzak` (saniyesiz), kalan ≤ 5 dk iken yüzeyin saniyeli biçimi.
      Deneme çipi 6 dk 9 sn'den aşağı: «6 dk» → «5 dk» → «5:00» → «4:59». Sesli metin görünenle AYNI
      çözünürlükte: uzakken saniye söylenmez, dakika içinde değişmez; TR + EN örnekleri.
      BİÇİM (Onay 291, `DENETIM-TR-ONAY-291.md` «Kesin baytlar»; S7 – S9 sınır dizileri TR + EN birebir): ≥ 1 gün
      «6 gün 23 sa» · 1 sa – 1 gün «7 sa 3 dk» · 5 dk – 1 sa «14 dk» («0 sa» öneki yok) · ≤ 5 dk yüzeyin saniyeli
      ailesi (D:SS «4:59» · saat «00:04:59» · P09 «04:59» · `.hms` «4 dk 59 sn», 1 dakikanın altında «59 sn») ·
      durağan satırın son 59 saniyesi «0 dk».
  D · Deneme: üst çubuk çipi ve açılım sineması `SKDenemeKurali.sayacMetni` (tek kapı); `saatMetni(` yalnız onun
      yakın dalında; sinema satırı takvimli (`SKSayacTakvimi(.countdown(deadline: bitisAni))`).
  R · Sinyal şeridi: biçim çağrısı saf bloğun DIŞINDA — görünüm `bicim: SKM3Bicim.geriSayim` verir.
  P · Train P14 × 2 · P08 · P06 × 2: `SKM3Bicim.geriSayim` (`SKIkiPlanSunum.sure` çağrısı uygulamada 0; P06'nın bayt
      çivisi `sk_p14_gosterge_guard` G3'te adlı X347 istisnasıyla, orkestra KARAR'ı — plan § 0.3 rol kuralı).
  A · Arena: kurul kesimi takvimli (gövdede `Date()` ile bir kez okunan durağan satır yok); «waited» kendi saniyelik
      yaprağında (`CountdownSchedule(deadline: nil, saniyelik: true)`).
  C · Sayaç YAPRAKTA (Arcade · Events; denetim tur 9): ekranın kökünde takvim YOK — bütün içerik tek takvimin
      kapanışındayken bir sayaç son 5 dakikasına girince (1 dk'lık havuzla hep) tur masası + ızgara + listeler saniyede
      bir yeniden kuruluyordu; boş listede bile saniyede bir uyanıyordu. Her sayaç kendi `SKSayacTakvimi(.countdown(
      deadline:))` yaprağında; kök ve kartlar saat parametresi (`simdi`) taşımaz; tur masasının son 5 saniye vurgusu iki
      anlık `.explicit` takviminde. Çok bitişli takvim (`otekiler` · `.countdown(deadlines:)`) yok.
      Aynı kalıp, aynı yol (4. tur): Arena Royale lobi kartı ve Train P08 pozisyon kartı — sayaç metni yaprakta; P08'in
      zamana bağlı öteki çizimi (funding anı geçti → «bekleniyor») iki anlık `.explicit` takviminde; o takvim geçmiş anı
      da doğru okur (`max(an.date, Date())`, tur masası emsali).
      X347b (denetim tur 9 delta 7): Train P16 itki · P03 çağrı · P18 akış kartları ve Arena kuyruk kartı — sayaç ve süre
      çubuğu yaprakta; donmuş / sayaçsız kartta takvim yok (bitişsiz takvim = koşulsuz 1 Hz). YAPRAK BOYU: bu dosyalardaki
      her geri sayım takviminin kapanışı ≤ 12 satır, ≤ 1 `Text`, kap yok (VStack · HStack · ZStack · ForEach · ızgara ·
      kart · tuş) — kart yeniden yaprağın içine alınırsa kırmızı.
  N · Yuvarlanan sayaç rakamı kendi katmanında (X256 emsali): `.contentTransition(.numericText())` taşıyan sayaç satırı
      `.skKendiKatmani()` de taşır (yoksa satırın tamamı her animasyon karesinde yeniden boyanır).
  G · Sayacın KENDİ takvimi: sayaç metni basan her satır bir GERİ SAYIM takviminin (`SKSayacTakvimi(.countdown(…))` /
      `SKSayacTakvimi(CountdownSchedule(…))`) kapanış bloğunun içindedir — ya da satırın işlevi o blokta çağrılır (tek
      sekme: `sayacIcerigi` · `denemeCipi` · `serit` …). Dosyada herhangi bir `TimelineView(` yetmez. Bilerek durağan
      satırlar `DURAGAN`da, gerekçeli; onların biçimi (`TimeWindow.uzak`) ve sesli etiketi `DURAGAN_SATIR`da çivili.
  L · Tek satır: sayaç metni basan her `Text` zincirinde `.skTekSatir()` / `.lineLimit(1)` / küçülmeyen
      `.skSatirSarar(dogalEn: true)` (#469) (muafiyet `L_MUAF`, gerekçeli).
  E · VoiceOver: sayaç metni basan her `Text` zincirinde `[Ss]esli` okuyan `accessibilityLabel` / `Value`
      (borç `E_BORC` boş: 42 / 42).
  M · Sayaç rakamı SABİT GENİŞLİK (X347b · plan § 0.3 rol kuralı): sayaç metni basan her `Text` zinciri `.monospacedDigit()`
      ya da `design: .monospaced` taşır — Inter temasında orantılı rakam saniyeden saniyeye genişlik oynatır.
  K · KASA: İngilizce kalan kademe / klavye adı (KARAR 57) büyük harf rolünde (`.rozet` · `.etiket` · `.dugme` · `.tus` ·
      `.istem` · `.bolum` · `.satir` · `.eylem`) yerelsiz büyür (`.buyukHarf(.kod)`) — rolün TR kasası «ANCİENT» yapmaz.
  B · BİLİNMEYEN bitiş: `CountdownSchedule` bitiş `nil` iken tek kare çizer (uyanmaz); bilerek saniyelik bitişsiz takvim
      yalnız `saniyelik: true` ile ve `SANIYELIK` tablosundaki gerekçeli yerlerde (geçen süre · sunucu ekseni).
  V · Vakum: Swift ≥ 400, sayaç metni basan satır ≥ 38, swiftc koştu.

`SK_X347_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
Çıkış: 0 yeşil · 1 ihlal. Mutasyon: `x347_sayac_yuzey_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X347_KOK", str(KOK))) / "CryptoHighway"
KADANS = "Utils/CountdownCadence.swift"
ETIKET = "Components/Common/TimeWindowLabel.swift"
BIRIM = "Extensions&Enums/SureBirimi.swift"
ISTEMCI = "SK/Servis/SKM3Istemci.swift"
DENEME_SAF = "SK/Rehber/SKDenemeGorunumu.swift"
TOREN = "SK/Rehber/SKDenemeToreni.swift"
USTBAR = "SK/Kabuk/SKUstBar.swift"
SERIT = "SK/Kabuk/SKSinyalSeridi.swift"
P09 = "SK/Train/SKP09Parcalari.swift"
P14 = "SK/Train/SKP14Kosu.swift"
P08 = "SK/Train/SKP08Parcalari.swift"
YAYMA = "SK/Train/Kalip/SKKalipZamanaYayma.swift"
ARENA_ORTAK = "SK/Arena/SKArenaOrtak.swift"
ARENA_DUEL = "SK/Arena/SKArenaDuelEkrani.swift"

# Sayaç metni basan çağrı (görünüm dosyalarında).
CAGRI = re.compile(r"SKM3Bicim\.(?:kalan|geriSayim)\(|DayClock\.countdownText\(|FounderOfferViewModel\.countdownText\(|vm\.countdownText\(|"
                   r"vm\.resetCountdown\b(?!Sesli)|SKP09Sunum\.kalan\(|SKDenemeKurali\.sayacMetni\(|TimeWindow\.sayac\(|SKIkiPlanSunum\.sure\(|"
                   r"TimeWindow\.(?:ledger|uzak)\(|Text\(verbatim: m\.kalan\)|Text\(verbatim: m\.deger\)\.rdlYazi\(\.buyukDeger\)")
# Biçimin TANIMLANDIĞI dosyalar (görünüm değil): taranmaz.
TANIM = {ISTEMCI, "Utils/DayClock.swift", P09, DENEME_SAF}
# G · bilerek durağan (takvimsiz) uzak pencere satırı → gerekçe. Hep dakika çözünürlüklü `TimeWindow.uzak`, saniye basmaz.
DURAGAN = {
    "View/Main/HighwayPassView.swift": "sezon bitişi başlık satırı; canlı kapanış aynı sayfada `TimeWindowLabel`da (takvimli)",
}
# Durağan uzak pencere satırları (dosya → bulunması gereken ifadeler): biçim tek yerden (`TimeWindow.uzak`), sesli etiket yerinde.
_D = "{ TimeWindow.sesli($0, duragan: true) }"
DURAGAN_SATIR = {
    "View/Main/HighwayPassView.swift": (
        'Text(String(format: AppLocale.t("pass.seasonEndsIn"), TimeWindow.uzak(secs)))',
        '.accessibilityLabel(String(format: AppLocale.t("pass.seasonEndsIn"), TimeWindow.sesli(secs, duragan: true)))',
        "private func remainingText(_ iso: String, bicim: (Int) -> String = TimeWindow.uzak) -> String {",
        f".accessibilityLabel(remainingText(season.endsAt, bicim: {_D}))"),
    "View/Main/LiveEventCalendarView.swift": (
        "private func countdownText(_ event: EventSummaryDTO, bicim: (Int) -> String = TimeWindow.uzak) -> String {",
        'AppLocale.t("events.cal.endsIn", bicim(kalan))', 'AppLocale.t("events.cal.startsIn", bicim(kalan))',
        f".accessibilityLabel(countdownText(event, bicim: {_D}))"),
    "View/Main/LiveEventDetailView.swift": (
        "private func headerTiming(_ detail: EventDetailData, bicim: (Int) -> String = TimeWindow.uzak) -> String {",
        "return prefix + bicim(secs)", f".accessibilityLabel(headerTiming(detail, bicim: {_D}))"),
    "View/Main/OrderHubView.swift": (
        "private func convergenceCloseText(weekKey: String?, bicim: (Int) -> String = TimeWindow.uzak) -> String? {",
        'AppLocale.t("orders.hub.closesIn", bicim(secs))',
        f".accessibilityLabel(convergenceCloseText(weekKey: weekKey, bicim: {_D}) ?? closes)"),
}
# C · kökünde takvim olmayan ekranlar ve saat parametresi taşımayan bileşenleri.
YAPRAK_KOK = ("SK/Ekranlar/Arcade/SKArcadeKoku.swift", "SK/Ekranlar/Events/SKEventsKoku.swift")
YAPRAK_BILESEN = ("SK/Ekranlar/Arcade/SKTurMasasi.swift", "SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift", "SK/Ekranlar/Events/SKEventKarti.swift")
# C · yaprak boyu: bu dosyalardaki HER geri sayım takvimi yalnız sayaç metnini / süre çubuğunu sarar.
ITKI, CAGRI_K, AKIS = "SK/Train/Kalip/SKKalipItki.swift", "SK/Train/Kalip/SKKalipCagri.swift", "SK/Train/Kalip/SKKalipAkis.swift"
YAPRAK_BOYU = YAPRAK_BILESEN + ("SK/Arena/SKArenaRoyaleEkrani.swift", P08, ITKI, CAGRI_K, AKIS, ARENA_DUEL)
# B2 · doğrudan `TimelineView(CountdownSchedule…)` izni: bayt çivili P06 dalı (G3), bitişi hep bilinen `Date(…)`.
DOGRUDAN_TAKVIM = {YAYMA: 1}
YAPRAK_CAGRI = {"Text", "SKOlcekCubugu", "SKRozet", "String", "Int", "Double", "TimeInterval", "Date", "max", "min",
                "skParaYonRengi", "sayiSabiti"}
YAPRAK_DEGER_YONTEMI = {"timeIntervalSince", "map", "baslangicaKalan", "saniye", "beklenen", "simdi", "addingTimeInterval", "rounded"}
YAPRAK_CAGRI_IZIN = {("SK/Arena/SKArenaDuelEkrani.swift", "sutun"): "«waited» sütunu: etiket + değer, iki `Text` (kart değil)"}
YAPRAK_KAP = re.compile(r"\b(?:VStack|HStack|ZStack|LazyVStack|LazyHStack|LazyVGrid|ForEach|ScrollView|SKYuzeyKarti|SKAksiyonTusu|Button)\b")
# L · tek satır sözleşmesi dışı (dosya, satır parçası) → gerekçe.
L_MUAF = {
    ("SK/Ekranlar/SKStreakKoku.swift", "DayClock.countdownText("): "tam cümle; kart saran metin (`fixedSize(vertical:)`)",
    (TOREN, "SKDenemeKurali.sayacMetni("): "sinema cümlesi («Yalnız Fun modülleri · … kaldı»), ortalı saran metin",
    ("SK/Train/SKP05Parcalari.swift", "SKM3Bicim.kalan("): "düğme etiketi; tek satır `SKAksiyonTusu`nun kendi sözleşmesi",
    ("View/Main/HighwayPassView.swift", "TimeWindow.uzak("): "durağan başlık satırı; biçimi X341 / X347 ile değişmedi",
    (ETIKET, "TimeWindow.sayac("): "paylaşılan satır: `Text` `row(text:)`te — aşağıda ayrıca çivili",
}
# B · bilerek saniyelik bitişsiz takvim (dosya → adet, gerekçe). Başka her bitişsiz takvim tek kare çizer.
SANIYELIK = {
    "SK/Arena/SKArenaDuelEkrani.swift": (1, "«waited» GEÇEN süre"),
    "SK/Train/SKP01Parcalari.swift": (1, "açık tuşun geçen süresi"),
    "SK/Train/SKP03Parcalari.swift": (1, "bekleme rozeti, geçen süre"),
    "SK/Train/SKP07Parcalari.swift": (1, "sunucu ekseninde sayan sayaç (bitiş cihaz saatine çevrilmez, d1 D1)"),
    "SK/Train/SKP11Karnesi.swift": (1, "süren turun süresi"),
    "SK/Train/SKP12Parcalari.swift": (1, "tutma süresi"),
    "SK/Train/SKP12Karnesi.swift": (1, "açık defterin süresi"),
}
KASA_ROL = re.compile(r"\.rdlYazi\(\.(?:rozet|etiket|dugme|tus|istem|bolum|satir|eylem)\)|\.textCase\(\.uppercase\)|\.appBuyukHarf\(")
AD = re.compile(r"(?:SKOrsMetin|SKKlavyeMerdiveni|SKMergeFallBicim)\.(?:kademeAdi|klavyeAdi|gorunenAd)\(")
# E · VoiceOver borcu (dosya → sayaç satırı adedi). Sayı yalnız azalır.
E_BORC: dict[str, int] = {}  # P06 da etiketli (X347 · G3'ün adlı istisnası)

SINAV = r'''
import Foundation

enum SKParaDili { case en, tr }
enum AppLocale { static var paraDili: SKParaDili = .tr }

let t0 = Date(timeIntervalSince1970: 1_000_000)
var ihlal = 0, ilk = ""
func dus(_ m: String) { ihlal += 1; if ilk.isEmpty { ilk = m } }
// S1 — üç yüzey metni: adım > 1 sn iken `uzak`, kalan ≤ 5 dk iken saniyeli.
for sn in 0...90_000 {
    for kesir in [0.0, 0.37, 0.99] {
        let r = TimeInterval(sn) + kesir
        guard r > 0 else { continue }
        let tam = Int(r.rounded(.up))
        let adim = CountdownCadence.step(remaining: r)
        let uzak = TimeWindow.uzak(tam)
        let metinler = [("geriSayim", SKM3Bicim.geriSayim(r)),
                        ("p09", SKP09Sunum.kalan((1_000_000 + r) * 1_000, simdi: t0)),
                        ("deneme", SKDenemeKurali.sayacMetni(Int64((r * 1_000).rounded())))]
        for (ad, m) in metinler {
            if adim > 1, m != uzak { dus("\(ad): adım \(adim) iken saniyeli @ \(r): \(m)") }
            if tam <= 300, m == uzak { dus("\(ad): son 5 dk'da saniyesiz @ \(r): \(m)") }
        }
    }
}
print("S1", ihlal, ilk)
// S2 — deneme çipi takvimin tiklerinde (6 dk 9 sn'den aşağı): eşikte saniye gelir, öncesinde donmuş saniye yok.
func cip(kalan: TimeInterval, n: Int) -> [String] {
    let bitis = t0.addingTimeInterval(kalan)
    let it = CountdownSchedule(deadline: bitis).entries(from: t0, mode: .normal)
    return (0..<n).map { _ in SKDenemeKurali.sayacMetni(Int64((bitis.timeIntervalSince(it.next()!) * 1_000).rounded())) }
}
print("S2", cip(kalan: 369, n: 10).joined(separator: " | "))
print("S3", cip(kalan: 25 * 60, n: 4).joined(separator: " | "))
print("S4", [SKM3Bicim.geriSayim(3_599), SKM3Bicim.geriSayim(301), SKM3Bicim.geriSayim(300), SKM3Bicim.geriSayim(0.4)].joined(separator: "|"))
// S5 — sesli metin görünenle aynı çözünürlükte.
ihlal = 0; ilk = ""
for dil in [SKParaDili.tr, .en] {
    AppLocale.paraDili = dil
    for sn in stride(from: 1, through: 200_000, by: 7) {
        let s = TimeWindow.sesli(sn)
        let saniyeli = s.contains("saniye") || s.contains("second")
        if sn > 300 {
            if saniyeli { dus("uzakken saniye söylüyor @ \(sn): \(s)") }
            if s != TimeWindow.sesli(sn / 60 * 60) { dus("dakika içinde değişiyor @ \(sn): \(s)") }
        } else if sn % 60 != 0, !saniyeli { dus("son 5 dk'da saniye söylemiyor @ \(sn): \(s)") }
        if s.contains(" sa ") || s.contains(" dk") || s.isEmpty { dus("kısaltma / boş @ \(sn): \(s)") }
    }
}
print("S5", ihlal, ilk)
AppLocale.paraDili = .tr
print("S6tr", [TimeWindow.sesli(7 * 3600 + 3 * 60 + 20), TimeWindow.sesli(840), TimeWindow.sesli(299), TimeWindow.sesli(93_600),
               TimeWindow.sesli(200, duragan: true), SKM3Bicim.geriSayimSesli(299.2), SKDenemeKurali.sayacSesli(1_440_500)].joined(separator: " | "))
AppLocale.paraDili = .en
print("S6en", [TimeWindow.sesli(7 * 3600 + 3 * 60 + 20), TimeWindow.sesli(840), TimeWindow.sesli(299), TimeWindow.sesli(93_600),
               TimeWindow.sesli(200, duragan: true), SKM3Bicim.geriSayimSesli(299.2), SKDenemeKurali.sayacSesli(1_440_500)].joined(separator: " | "))
// S7 – S9 · Onay 291 sınır dizileri (`DENETIM-TR-ONAY-291.md` «Sınır dizileri», birebir), TR + EN.
func dizi(_ a: [String]) -> String { a.joined(separator: " → ") }
for (dil, ek) in [(SKParaDili.tr, "tr"), (.en, "en")] {
    AppLocale.paraDili = dil
    // S7g 1 gün · S7s 1 saat (uzak biçim; 3 539 sn = 58 dk)
    print("S7g" + ek, dizi([86_400, 86_399].map { TimeWindow.uzak($0) }))
    print("S7s" + ek, dizi([3_660, 3_600, 3_599, 3_539].map { TimeWindow.uzak($0) }))
    // S7d 5 dk · D:SS ailesi (`SKM3Bicim.geriSayim`) ve deneme çipi (aynı dizi) · S7c saat ailesi · S7p P09
    print("S7d" + ek, dizi([360, 359, 301, 300, 299, 1].map { SKM3Bicim.geriSayim(TimeInterval($0)) }))
    print("S7t" + ek, dizi([360, 359, 301, 300, 299, 1].map { SKDenemeKurali.sayacMetni(Int64($0) * 1_000) }))
    print("S7c" + ek, dizi([360, 301, 300, 299, 298].map { TimeWindow.sayac($0, yakin: .clock) }))
    print("S7p" + ek, dizi([301, 300, 299].map { SKP09Sunum.kalan((1_000_000 + Double($0)) * 1_000, simdi: t0) }))
    // S8 `.hms` ailesi: 5 dk eşiği → 1 dk sınırı → son saniye; ≥ 1 sa hâli değişmez («1 sa 05 dk 09 sn»).
    print("S8" + ek, dizi([360, 301, 300, 299, 245, 60, 59, 9, 1].map { TimeWindow.sayac($0, yakin: .hms) }))
    print("S8b" + ek, TimeWindow.text(3_909, format: .hms))
    // S9 durağan satırlar (takvimsiz, `uzak`): 5 dk altı dakikayla, son 59 saniye «0 dk» · S9y yüzeyler: 14 dk · 24 dk
    print("S9" + ek, dizi([299, 60, 59, 0].map { TimeWindow.uzak($0) }))
    print("S9y" + ek, dizi([TimeWindow.uzak(14 * 60 + 59), SKDenemeKurali.sayacMetni(1_499_000)]))
}
AppLocale.paraDili = .tr
'''
BEKLENEN = {
    "S1": "0 ",
    "S2": "6 dk | 5 dk | 5 dk | 5 dk | 5 dk | 5 dk | 5 dk | 5:00 | 4:59 | 4:58",
    "S3": "25 dk | 24 dk | 24 dk | 24 dk",
    "S4": "59 dk|5 dk|5:00|0:01",
    "S5": "0 ",
    "S6tr": "7 saat 3 dakika | 14 dakika | 4 dakika 59 saniye | 1 gün 2 saat | 3 dakika | 5 dakika | 24 dakika",
    "S6en": "7 hours, 3 minutes | 14 minutes | 4 minutes, 59 seconds | 1 day, 2 hours | 3 minutes | 5 minutes | 24 minutes",
    # Onay 291 — kesin baytlar (TR · EN).
    "S7gtr": "1 gün 0 sa → 23 sa 59 dk", "S7gen": "1d 0h → 23h 59m",
    "S7str": "1 sa 1 dk → 1 sa 0 dk → 59 dk → 58 dk", "S7sen": "1h 1m → 1h 0m → 59m → 58m",
    "S7dtr": "6 dk → 5 dk → 5 dk → 5:00 → 4:59 → 0:01", "S7den": "6m → 5m → 5m → 5:00 → 4:59 → 0:01",
    "S7ttr": "6 dk → 5 dk → 5 dk → 5:00 → 4:59 → 0:01", "S7ten": "6m → 5m → 5m → 5:00 → 4:59 → 0:01",
    "S7ctr": "6 dk → 5 dk → 00:05:00 → 00:04:59 → 00:04:58", "S7cen": "6m → 5m → 00:05:00 → 00:04:59 → 00:04:58",
    "S7ptr": "5 dk → 05:00 → 04:59", "S7pen": "5m → 05:00 → 04:59",
    "S8tr": "6 dk → 5 dk → 5 dk 00 sn → 4 dk 59 sn → 4 dk 05 sn → 1 dk 00 sn → 59 sn → 9 sn → 1 sn",
    "S8en": "6m → 5m → 5m 00s → 4m 59s → 4m 05s → 1m 00s → 59s → 9s → 1s",
    "S8btr": "1 sa 05 dk 09 sn", "S8ben": "1h 05m 09s",
    "S9tr": "4 dk → 1 dk → 0 dk → 0 dk", "S9en": "4m → 1m → 0m → 0m",
    "S9ytr": "14 dk → 24 dk", "S9yen": "14m → 24m",
}


def kod(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    return "\n".join(s if s.find("//") < 0 else s[: s.find("//")] for s in src.split("\n"))


def blok(src: str, imza: str) -> str:
    """`imza` ile başlayan süslü parantez bloğu (dengeli)."""
    i = src.find(imza)
    if i < 0:
        return ""
    j = src.find("{", i)
    d = 0
    for k in range(j, len(src)):
        if src[k] == "{":
            d += 1
        elif src[k] == "}":
            d -= 1
            if d == 0:
                return src[i:k + 1]
    return ""


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", "", s)


def swiftc_sinav(yasa, kodlar: dict[str, str]) -> bool:
    env = dict(os.environ, DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer")
    et, ist, p9, tor = (kodlar.get(x, "") for x in (ETIKET, ISTEMCI, P09, TOREN))
    parcalar = {
        "TimeWindow": blok(et, "enum TimeWindow {") + "\n" + blok(et, "extension TimeWindow {"),
        "SKM3Bicim": "enum SKM3Bicim {\n" + blok(ist, "static func sure(") + "\n}\n" + blok(ist, "extension SKM3Bicim {"),
        "SKP09Sunum": "enum SKP09Sunum {\n" + "\n".join(blok(p9, i) for i in ("static func kalan(", "static func kalanSesli(", "private static func kalanSaniye(")) + "\n}",
        "SKDenemeKurali": blok(tor, "extension SKDenemeKurali {"),
    }
    eksik = [ad for ad, p in parcalar.items() if "{" not in p or p.count("{") < 2]
    if eksik or not all((CH / x).exists() for x in (KADANS, BIRIM, DENEME_SAF)):
        yasa("V", False, f"sınav parçası kesilemedi ({', '.join(eksik) or 'dosya yok'}) — ÖLÇÜLEMEDİ")
        return False
    with tempfile.TemporaryDirectory(prefix="sk-x347-") as d:
        main = Path(d) / "main.swift"
        main.write_text(SINAV, encoding="utf-8")
        kesim = Path(d) / "kesim.swift"
        kesim.write_text("import Foundation\n" + "\n\n".join(parcalar.values()) + "\n", encoding="utf-8")
        exe = Path(d) / "sinav"
        try:
            p = subprocess.run(["xcrun", "--sdk", "macosx", "swiftc", "-O", "-o", str(exe), str(CH / KADANS), str(CH / BIRIM),
                                str(CH / DENEME_SAF), str(kesim), str(main)], capture_output=True, text=True, env=env, timeout=300)
        except subprocess.TimeoutExpired:
            yasa("V", False, "swiftc 300 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        if p.returncode != 0:
            hatalar = [l for l in p.stderr.strip().splitlines() if "error:" in l] or p.stderr.strip().splitlines() or ["?"]
            yasa("S", False, "swiftc derlemedi: " + hatalar[0][-200:])
            return False
        try:
            q = subprocess.run([str(exe)], capture_output=True, text=True, timeout=180)
        except subprocess.TimeoutExpired:
            yasa("V", False, "sınav 180 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        # Sistem biçimleyicisi sayı ile birim arasına dar bölünmez boşluk koyabilir (CLDR): karşılaştırmada düz boşluk.
        gelen = dict(l.replace("\u202f", " ").replace("\u00a0", " ").split(" ", 1) for l in q.stdout.strip().splitlines() if " " in l)
        for k, v in BEKLENEN.items():
            g = gelen.get(k)
            yasa("S", g is not None and (g.startswith(v) if k in ("S1", "S5") else g == v), f"{k} «{g}» ≠ «{v}» ({ascii(g)})")
        return True


def takvim_bloklari(t: str) -> list[tuple[int, int]]:
    """Dosyadaki GERİ SAYIM takvimlerinin kapanış blokları: (başlangıç, bitiş) karakter aralığı."""
    cikti = []
    for m in re.finditer(r"(?:SKSayacTakvimi|TimelineView)\((?=\.countdown\(|CountdownSchedule\()", t):
        d, k = 0, m.end() - 1
        while k < len(t):
            if t[k] == "(":
                d += 1
            elif t[k] == ")":
                d -= 1
                if d == 0:
                    break
            k += 1
        j = k + 1
        while j < len(t) and t[j] in " \n":
            j += 1
        if j >= len(t) or t[j] != "{":
            continue
        d = 0
        for e in range(j, len(t)):
            if t[e] == "{":
                d += 1
            elif t[e] == "}":
                d -= 1
                if d == 0:
                    cikti.append((j, e))
                    break
    return cikti


def takvimde(t: str, satirlar: list[str], i: int) -> bool:
    """Satır bir geri sayım takviminin kapanışında mı — doğrudan ya da saran işlevi o kapanışta çağrılıyorsa (tek sekme)."""
    bloklar = takvim_bloklari(t)
    konum = sum(len(x) + 1 for x in satirlar[:i])
    if any(a <= konum <= b for a, b in bloklar):
        return True
    girinti = len(satirlar[i]) - len(satirlar[i].lstrip())
    for j in range(i - 1, -1, -1):
        s = satirlar[j]
        m = re.match(r"\s*(?:@\w+\s+)*(?:private |fileprivate |static )*(?:func (\w+)\(|var (\w+): some View)", s)
        if m and len(s) - len(s.lstrip()) < girinti:
            ad = m.group(1) or m.group(2)
            desen = re.compile(r"\b" + re.escape(ad) + (r"\(" if m.group(1) else r"\b"))
            return any(desen.search(t[a:b]) for a, b in bloklar)
    return False


def zincir_dar(satirlar: list[str], i: int) -> str:
    """Satır + onu izleyen değiştirici satırları (`.` ile başlayan) — o `Text`in kendi zinciri."""
    pen = [satirlar[i]]
    for t in satirlar[i + 1:i + 12]:
        if not t.strip().startswith("."):
            break
        pen.append(t)
    return "\n".join(pen)


def zincir(satirlar: list[str], i: int) -> str:
    """Sayaç çağrısının `Text` zinciri: çağrı satırından ilk `}` ile başlayan satıra dek (en çok 18 satır)."""
    pen = []
    for t in satirlar[i:i + 18]:
        if t.strip().startswith("}"):
            break
        pen.append(t)
    return "\n".join(pen)


def main() -> int:
    hata_l: list[str] = []

    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata_l.append(f"{harf} {ileti}")

    dosyalar = sorted(CH.rglob("*.swift"))
    yasa("V", len(dosyalar) >= 400, f"Swift dosyası {len(dosyalar)} < 400")
    kodlar = {p.relative_to(CH).as_posix(): kod(p.read_text(encoding="utf-8", errors="ignore")) for p in dosyalar}
    for gerek in (KADANS, ETIKET, ISTEMCI, DENEME_SAF, TOREN, USTBAR, SERIT, P09, P14, P08, ARENA_ORTAK, ARENA_DUEL):
        yasa("V", bool(kodlar.get(gerek)), f"{gerek} yok")

    # D · deneme çipi + sinema.
    ub, tor = kodlar.get(USTBAR, ""), kodlar.get(TOREN, "")
    yasa("D", 'Text(verbatim: " " + SKDenemeKurali.sayacMetni(d.kalanMs) + " · ")' in ub, "üst çubuk çipi `SKDenemeKurali.sayacMetni` basmıyor")
    yasa("D", "saatMetni(" not in ub, "üst çubuk çipi `saatMetni`yi doğrudan basıyor (10 sn'lik tikte saniye)")
    yasa("D", "SKSayacTakvimi(.countdown(deadline: denemeBitisi(trial)))" in ub, "üst çubuk çipi geri sayım takviminde değil")
    yasa("D", "TimeWindow.sayac(sayacSaniyesi(kalanMs)){_insaatMetni(kalanMs)}" in bosluksuz(blok(tor, "static func sayacMetni(")),
         "`SKDenemeKurali.sayacMetni` tek kapıdan (`TimeWindow.sayac`) geçmiyor")
    yasa("D", "Int(max(0,(kalanMs+999)/1000))" in bosluksuz(blok(tor, "private static func sayacSaniyesi(")), "deneme saniyesi `saatMetni` gibi yukarı yuvarlanmıyor")
    yasa("D", tor.count("saatMetni(") == 2 and "saatMetni(kalanMs)" in blok(tor, "static func sayacYuvasi("),
         f"sinema `saatMetni`yi doğrudan basıyor ({tor.count('saatMetni(')} çağrı; yalnız `sayacMetni`nin yakın dalı + çipin yuva ölçüsü)")
    # Çip YUVASI: genişlik `m:ss` hâlinden (gizli ölçü), görünen metin yuvanın üstünde basamaklarla sığar — iki biçimde de eski genişlik.
    # Onay 291 NOT-4: yuva İKİ biçimin geniş olanı (`m:ss` + uzak biçim; Inter'de uzak biçim 0,9 pt geniş) · B1: rolün büyük
    # harfi korunur (çipte `.textCase(nil)` yok).
    _yz = r'\(baslik \+ Text\(verbatim: " " \+ SKDenemeKurali\.{}\(d\.kalanMs\) \+ " · "\) \+ kademe\)\s*\.rdlYazi\(\.rozet\)\s*\.monospacedDigit\(\)[^\n]*\s*\.(?:skTekSatir\(\)|skSatirSarar\(dogalEn: true\))'
    yuva = re.search(r'SKYuvaMetni \{\s*ZStack \{\s*' + _yz.format("sayacYuvasi") + r'\s*' + _yz.format("sayacUzakYuvasi") + r'\s*\}\s*\} icerik: \{\s*'
                     + _yz.format("sayacMetni"), ub)
    yasa("D", bool(yuva), "deneme çipi yuvası iki biçimin geniş olanı değil (`sayacYuvasi` m:ss + `sayacUzakYuvasi` uzak biçim, gizli ölçü + `SKYuvaMetni`)")
    yasa("D", "TimeWindow.uzak(sayacSaniyesi(kalanMs))" in bosluksuz(blok(tor, "static func sayacUzakYuvasi(")),
         "`sayacUzakYuvasi` uzak biçimi (`TimeWindow.uzak`) ölçmüyor")
    yasa("K", "let kademe = Text(verbatim: SKOrsMetin.kademeAdi(d.tier).buyukHarf(.kod))" in ub,
         "deneme çipinin kademe adı rolün TR kasasıyla büyüyor («ANCİENT»; `.buyukHarf(.kod)` yok)")
    yasa("D", ".textCase(nil)" not in blok(ub, "private func denemeCipi("), "deneme çipi rozet rolünün büyük harfini kapatıyor (Onay 291 B1: «DENEME 24 DK · PARAGON»)")
    ym = blok(ub, "private struct SKYuvaMetni")
    yasa("D", ym.count("icerik().environment(\\.skYaziOlcegi, olcek * b[") == 5 and "ViewThatFits(in: .horizontal)" in ym
         and bool(re.search(r"yuva\(\)\s*\.hidden\(\)\s*\.overlay \{", ym)),
         "`SKYuvaMetni` şerit basamaklarını atadan gelen ölçeğe göre denemiyor (punto + aralık birlikte)")
    m = re.search(r"SKSayacTakvimi\(\.countdown\(deadline: bitisAni\)\) \{ _ in\s*let kalan = kalanMs\s*Text\(String\(format: AppLocale\.t\(\"sk\.deneme\.acilim\.kalan\"\), SKDenemeKurali\.sayacMetni\(kalan\)\)\)", tor)
    yasa("D", bool(m), "sinemanın kalan süre satırı takvimli değil (durağan okuma donar)")

    # R · sinyal şeridi: biçim saf bloğun dışında.
    se = kodlar.get(SERIT, "")
    saf = blok(se, "enum SKSinyalSeridiSunum {")
    yasa("R", "saniye > 0 ? bicim(saniye) : nil" in saf and "guard let k = kalan(saniye, bicim: bicim) else { return nil }" in saf,
         "saf blok biçimi çağırandan almıyor (`bicim`)")
    yasa("R", "SKSinyalSeridiSunum.metin(t,kalan:kalan,bicim:SKM3Bicim.geriSayim," in bosluksuz(se), "şerit `SKM3Bicim.geriSayim` vermiyor (saniyeli `sure` kalır)")
    yasa("R", "TimeWindow." not in saf and "CountdownCadence." not in saf, "saf blok kadans takvimini okuyor (Foundation'la kesilemez)")

    # P · Train P14 × 2 · P08.
    p14, p08 = kodlar.get(P14, ""), kodlar.get(P08, "")
    yasa("P", p14.count("SKM3Bicim.geriSayim(ms / 1_000))") == 2, f"P14 sayacı `SKM3Bicim.geriSayim(ms / 1_000)` × 2 değil ({p14.count('SKM3Bicim.geriSayim(ms / 1_000))')})")
    yasa("P", "SKM3Bicim.geriSayim((g.funding.sonrakiMs - simdiMs) / 1_000)))" in p08, "P08 funding sayacı `SKM3Bicim.geriSayim` basmıyor")
    yasa("P", "SKIkiPlanSunum.sure(" not in p14 and "SKIkiPlanSunum.sure(" not in p08, "P14 / P08 bayt çivili P06 biçimini (`SKIkiPlanSunum.sure`) çağırıyor")
    yay = kodlar.get(YAYMA, "")
    yasa("P", yay.count("SKM3Bicim.geriSayim(kalanMs / 1_000)") == 2, f"P06 sayacı `SKM3Bicim.geriSayim(kalanMs / 1_000)` × 2 değil ({yay.count('SKM3Bicim.geriSayim(kalanMs / 1_000)')})")
    for rel, t in kodlar.items():
        if rel != "SK/Train/SKP06Parcalari.swift" and "SKIkiPlanSunum.sure(" in t:
            yasa("P", False, f"{rel}: `SKIkiPlanSunum.sure(` — 5 dk – 1 sa bandında saniye basan P06 biçimi (canlı sayaç `SKM3Bicim.geriSayim`)")

    # A · Arena.
    ao, ad = kodlar.get(ARENA_ORTAK, ""), kodlar.get(ARENA_DUEL, "")
    yasa("A", bool(re.search(r"SKSayacTakvimi\(\.countdown\(deadline: Date\(\)\.addingTimeInterval\(Self\.kesimeKalan\(Date\(\)\)\)\)\) \{ an in\s*let kalan = Self\.kesimeKalan\(an\.date\)", ao)),
         "kurul kesimi satırı takvimli değil")
    yasa("A", "geriSayim(Self.kesimeKalan(Date()))" not in ao, "kurul kesimi gövdede bir kez okunuyor (durağan; son 5 dakikada donar)")
    yasa("A", bool(re.search(r"SKSayacTakvimi\(CountdownSchedule\(deadline: nil, saniyelik: true\)\) \{ an in\s*sutun\(SKArenaMetin\.t\(\"arena\.queue\.waited\"\), SKM3Bicim\.sure\(TimeInterval\(vm\.beklenen\(an\.date\)\)\)\)", ad)),
         "«waited» kendi saniyelik yaprağında değil (geri sayım kadansında onar onar atlar)")
    yasa("A", "vm.beklenen(ctx.date)" not in ad, "«waited» kartın geri sayım takviminden okunuyor")

    # C · sayaç yaprakta: kökte takvim yok, bileşen saat parametresi taşımaz, çok bitişli takvim yok.
    kd = kodlar.get(KADANS, "")
    yasa("C", "otekiler" not in kd and "deadlines:" not in kd, "çekirdekte çok bitişli takvim (`otekiler` / `.countdown(deadlines:)`) — tek takvim bütün sayfayı kurdurur")
    for rel in YAPRAK_KOK:
        t = kodlar.get(rel, "")
        yasa("C", "TimelineView(" not in t and "SKSayacTakvimi(" not in t, f"{rel}: ekranın kökünde takvim — bütün içerik her tikte yeniden kurulur (sayaç kart başına yaprak olmalı)")
        yasa("C", "private var icerik: some View {" in t and "simdi" not in t, f"{rel}: içerik saat parametresi taşıyor (`simdi`)")
    for rel in YAPRAK_BILESEN:
        t = kodlar.get(rel, "")
        yasa("C", "let simdi: Date" not in t and "simdi: simdi" not in t, f"{rel}: bileşen saatini dışarıdan alıyor (`simdi`) — sayaç kendi yaprağında değil")
        yasa("C", "SKSayacTakvimi(.countdown(deadline:" in t, f"{rel}: sayaç yaprağı (`SKSayacTakvimi(.countdown(deadline:))`) yok")
    tm = kodlar.get("SK/Ekranlar/Arcade/SKTurMasasi.swift", "")
    yasa("C", "TimelineView(.explicit(Self.vurguAnlari(kilit))) { vurgu in" in tm and "kilit.map { [$0.addingTimeInterval(-5), $0] } ?? [.distantFuture]" in tm,
         "tur masasının son 5 saniye vurgusu iki anlık takvimde değil (kart saniyede bir kurulur ya da vurgu hiç dönmez)")
    ry = kodlar.get("SK/Arena/SKArenaRoyaleEkrani.swift", "")
    yasa("C", bool(re.search(r"SKSayacTakvimi\(\.countdown\(deadline: vm\.baslangicAni\)\) \{ ctx in\s*let kalan = vm\.baslangicaKalan\(ctx\.date\)\s*Text\(verbatim: kalan\.map", ry))
         and ry.count("SKSayacTakvimi(.countdown(deadline: vm.baslangicAni))") == 1,
         "Arena Royale lobi kartı: sayaç yaprakta değil (bütün kart takvim kapanışında, son 5 dakikada saniyede bir kurulur)")
    yasa("C", "TimelineView(.explicit(Self.fundingAnlari(g.funding.sonrakiMs))) { an in" in p08
         and "return [an, an.addingTimeInterval(1)]" in blok(p08, "private static func fundingAnlari("),
         "P08 pozisyon kartı sayaç takviminin kapanışında (ara hâl için iki anlık `.explicit` takvim yeter)")
    yasa("C", bool(re.search(r"SKSayacTakvimi\(CountdownSchedule\(deadline: Date\(timeIntervalSince1970: g\.funding\.sonrakiMs / 1_000\)\)\) \{ an in\s*"
                             r"let simdiMs: Double = SKTrainZaman\.simdi\(an\.date\)\.timeIntervalSince1970 \* 1_000\s*Text\(verbatim: String\(format: AppLocale\.t\(\"sk\.train\.p08\.fundingSonraki\"", p08)),
         "P08 funding sayacı yaprakta değil (`fundingSatiri` içinde, yalnız sayaç metnini saran geri sayım takvimi)")
    for rel, t in kodlar.items():
        yasa("C", "enYakinKilit" not in t and "sayacAnlari" not in t, f"{rel}: ekran başına tek takvim kaynağı geri geldi (`enYakinKilit` / `sayacAnlari`)")
    # C · yaprak BOYU (denetim tur 9 delta 4: «yaprak var» yetmez — kart yeniden yaprağın içine alınırsa da kırmızı).
    yaprak_sayisi = 0
    for rel in YAPRAK_BOYU:
        t = kodlar.get(rel, "")
        yasa("V", bool(t), f"{rel} yok")
        bl = takvim_bloklari(t)
        yasa("C", bool(bl), f"{rel}: geri sayım yaprağı yok")
        for a, b in bl:
            ic = t[a:b + 1]
            yaprak_sayisi += 1
            yer = f"{rel}:{t.count(chr(10), 0, a) + 1}"
            yasa("C", ic.count("\n") <= 12, f"{yer}: geri sayım takviminin kapanışı {ic.count(chr(10))} satır > 12 (yaprak değil, kart)")
            yasa("C", ic.count("Text(") <= 1, f"{yer}: geri sayım takviminde {ic.count('Text(')} `Text` (yaprak tek sayaç metni sarar)")
            kap = sorted(set(YAPRAK_KAP.findall(ic)))
            yasa("C", not kap, f"{yer}: geri sayım takviminde kap / kart / tuş ({', '.join(kap)}) — bütün kart her tikte kurulur")
            # Denetim tur 14: kart gövdesi bir işleve taşınıp yaprakta çağrılırsa (`{ an in govde(an) }`) boy yasası görmez.
            # Yaprakta serbest çağrı yalnız `Text` / çubuk / rozet ve değer kurucuları; gerekçeli istisna `YAPRAK_CAGRI_IZIN`.
            # Noktalı çağrı da (denetim tur 14 delta): `self.govde(an)` / `Self.kart(…)` serbest çağrı sayılır; küçük harfli alıcıda
            # yalnız değer okuyan yöntemler.
            for alici, yontem in set(re.findall(r"\b([a-z]\w*)\.([A-Za-z_]\w*)\(", ic)):
                if alici not in ("self",) and yontem not in YAPRAK_DEGER_YONTEMI:
                    yasa("C", False, f"{yer}: geri sayım yaprağında `{alici}.{yontem}(` — yaprak yalnız `Text` / çubuk / rozet çizer")
            for cagri in sorted(set(re.findall(r"(?:(?<![.\w])|\b(?:self|Self)\.)([A-Za-z_]\w*)\(", ic))):
                if cagri not in YAPRAK_CAGRI and (rel, cagri) not in YAPRAK_CAGRI_IZIN:
                    yasa("C", False, f"{yer}: geri sayım yaprağında `{cagri}(` — yaprak yalnız `Text` / `SKOlcekCubugu` / `SKRozet` çizer (gövde işlevi kart kurar)")
    yasa("V", yaprak_sayisi >= 14, f"yaprak boyu taranan takvim {yaprak_sayisi} < 14 (tarama kör)")
    # B · bilinmeyen bitişte takvim uyanmaz (çekirdek) · bilerek saniyelik bitişsiz takvim yalnız tablodaki yerlerde.
    sch = blok(kd, "struct CountdownSchedule: TimelineSchedule {")
    yasa("B", "let durur = deadline == nil && !saniyelik" in sch and "if durur { return nil }" in sch and "var saniyelik: Bool = false" in sch,
         "`CountdownSchedule` bitişi bilinmeyen geri sayımda uyanıyor (bitişsiz = koşulsuz 1 Hz; tek kare çizmeli)")
    # B2 · bilinmeyen → bilinen geçişinde takvim yeniden kurulur (denetim tur 14): kimlik bitişin bilinip bilinmemesine bağlı,
    # tek yerde (`SKSayacTakvimi`); geri sayım takvimi doğrudan `TimelineView`le kurulmaz (izin: bayt çivili P06, bitişi hep bilinen).
    sk = bosluksuz(blok(kd, "struct SKSayacTakvimi<Icerik: View>: View {"))
    yasa("B", "TimelineView(takvim){icerik($0)}.id(takvim.kimlik)" in sk,
         "`SKSayacTakvimi` kimliği bitişin DEĞERİNE bağlı değil (`.id(takvim.kimlik)`) — bitiş değişince eski yineleyici 60 sn'lik adımda kalır")
    yasa("B", "varkimlik:Double?{deadline.map{$0.timeIntervalSince1970.rounded(.up)}}" in bosluksuz(sch),
         "`CountdownSchedule.kimlik` bitişin tam saniyesi (yukarı) değil")
    for rel, t in kodlar.items():
        # Geri sayım takvimi değişkenle de kurulamaz (`TimelineView(takvim)` yalnız kapının içinde): izinli argümanlar dışında 0.
        for m in re.finditer(r"TimelineView\(\s*([^\s{]{0,40})", t):
            arg = m.group(1)
            if arg.startswith((".periodic(", ".animation", ".explicit(", "PnlYasTakvimi(", ".everyMinute")):
                continue
            yer = f"{rel}:{t.count(chr(10), 0, m.start()) + 1}"
            izin = (rel == KADANS and arg.startswith("takvim)")) or (rel == YAYMA and arg.startswith("CountdownSchedule("))
            yasa("B", izin, f"{yer}: geri sayım takvimi doğrudan `TimelineView({arg[:30]}…)` — `SKSayacTakvimi` kimlik geçişini taşır")
        # İzinli doğrudan geri sayım takvimi (bayt çivili P06) de kimliğini taşır: kapanışın ardında `.id(`.
        for m in re.finditer(r"TimelineView\((?:\.countdown\(|CountdownSchedule\()", t):
            j = t.find("{", m.end())
            d, k = 0, j
            while k < len(t):
                d += t[k] == "{"
                d -= t[k] == "}"
                if d == 0:
                    break
                k += 1
            yasa("B", t[k + 1:].lstrip().startswith(".id("), f"{rel}:{t.count(chr(10), 0, m.start()) + 1}: doğrudan geri sayım takvimi kimliksiz (bitiş değişince eski yineleyici)")
        n = len(re.findall(r"TimelineView\((?:\.countdown\(|CountdownSchedule\()", t))
        yasa("B", n == DOGRUDAN_TAKVIM.get(rel, 0), f"{rel}: geri sayım takvimi doğrudan `TimelineView` ile ({n}; izin {DOGRUDAN_TAKVIM.get(rel, 0)}) — `SKSayacTakvimi` kimlik geçişini taşır")
        # Anlık (`.explicit`) takvim anlarını kurulumda sabitler: kimliği o anlara bağlı (`.id(…)`) olmalı.
        for m in re.finditer(r"TimelineView\(\.explicit\(", t):
            j = t.find("{", m.end())
            d, k = 0, j
            while k < len(t):
                d += t[k] == "{"
                d -= t[k] == "}"
                if d == 0:
                    break
                k += 1
            yasa("B", t[k + 1:].lstrip().startswith(".id("), f"{rel}:{t.count(chr(10), 0, m.start()) + 1}: anlık takvim kimliksiz — bitiş değişince eski anlarda kalır (`.id(…)`)")
    yasa("V", sum(t.count("SKSayacTakvimi(") for t in kodlar.values()) >= 45, "`SKSayacTakvimi` çağrısı < 45 (tarama kör)")
    for rel, t in kodlar.items():
        n = len(re.findall(r"CountdownSchedule\(deadline: nil\b", t))
        ns = t.count("CountdownSchedule(deadline: nil, saniyelik: true)")
        izin = SANIYELIK.get(rel, (0, ""))[0]
        yasa("B", n == ns, f"{rel}: `CountdownSchedule(deadline: nil)` {n - ns} kez `saniyelik` söylenmeden (niyet belirsiz)")
        yasa("B", ns == izin, f"{rel}: bilerek saniyelik bitişsiz takvim {ns} ≠ tablo {izin} (`SANIYELIK`, gerekçe yaz)")
        yasa("B", "saniyelik: true" not in t.replace("CountdownSchedule(deadline: nil, saniyelik: true)", ""),
             f"{rel}: `saniyelik: true` bitişi olan takvimde (anlamsız) ya da başka biçimde")
    # K · İngilizce kalan kademe / klavye adı büyük harf rolünde yerelsiz büyür. Ad aynı satırda `Text(`e girmese de izlenir
    # (denetim tur 14): `let ad = …` değişkeni ve adı kuran `var ad: String { … }` / `func ad(…) -> String` — basıldığı her
    # `Text` zincirinin rolüne bakılır.
    ad_sayisi = 0
    for rel, t in sorted(kodlar.items()):
        L = t.split("\n")
        for i, s_ in enumerate(L):
            if not AD.search(s_) or re.search(r"\bfunc (?:kademeAdi|klavyeAdi|gorunenAd)\(", s_):
                continue
            ad_sayisi += 1
            yerler = [i]                                   # adın basıldığı satırlar
            m = re.match(r"\s*(?:let|var) (\w+)\s*=", s_)
            if not m:                                      # adı kuran özellik / işlev (en çok 8 satır yukarıda)
                for j in range(i - 1, max(-1, i - 9), -1):
                    m = re.match(r"\s*(?:private |fileprivate |static )*(?:var (\w+): String\??\s*\{|func (\w+)\([^)]*\)\s*->\s*String\??\s*\{)", L[j])
                    if m:
                        break
            adlar = [next(x for x in m.groups() if x)] if m else []
            for _ in range(3):                             # ad başka bir `let`e akarsa (`let kademe = Text(verbatim: ad)`) onu da izle
                yeni = []
                for adi in adlar:
                    for k in range(len(L)):
                        if k != i and k not in yerler and re.search(r"\b" + re.escape(adi) + r"\b", L[k]):
                            if "Text(" in L[k]:
                                yerler.append(k)
                            if (mm := re.match(r"\s*let (\w+)\s*=", L[k])) and mm.group(1) not in adlar:
                                yeni.append(mm.group(1))
                adlar += yeni
            for k in yerler:
                if ("Text(" in L[k] or k == i) and KASA_ROL.search(zincir_dar(L, k)):
                    yasa("K", ".buyukHarf(" in s_, f"{rel}:{i + 1}: İngilizce kademe adı büyük harf rolünde yerelli büyüyor ({rel}:{k + 1}; TR «ANCİENT»; `.buyukHarf(.kod)`)")
    yasa("V", ad_sayisi >= 15, f"kademe adı geçen satır {ad_sayisi} < 15 (tarama kör)")
    # Donmuş / sayaçsız kartta takvim yok: bitişsiz takvim koşulsuz 1 Hz'dir.
    it, cg, ak = (kodlar.get(x, "") for x in (ITKI, CAGRI_K, AKIS))
    yasa("C", "canli ? bitis : nil" not in it and "CountdownSchedule(deadline: nil)" not in it
         and len(re.findall(r"if canli \{\s*SKSayacTakvimi\(CountdownSchedule\(deadline: bitis\)\) \{ an in", it)) == 2,
         "P16 itki kartı: takvim donmuş kartta da kuruluyor (`canli ? bitis : nil` → bitişsiz = koşulsuz 1 Hz) ya da iki yaprak `if canli` altında değil")
    yasa("C", len(re.findall(r"if let bitis \{\s*SKSayacTakvimi\(CountdownSchedule\(deadline: bitis\)\) \{ an in", ak)) == 2
         and ak.count("SKSayacTakvimi(CountdownSchedule(") == 2,
         "P18 akış kartı: sayaçsız hâlde (KAYIT) takvim kuruluyor ya da iki yaprak `if let bitis` altında değil")
    yasa("C", cg.count("SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in") == 2, "P03 çağrı kartı: sayaç + çubuk iki yaprakta değil")
    yasa("C", bool(re.search(r"if let son = SKM3Istemci\.an\(q\?\.expiresAt\) \{\s*SKSayacTakvimi\(\.countdown\(deadline: son\)\) \{ ctx in", ad))
         and "SKSayacTakvimi(.countdown(deadline: SKM3Istemci.an(vm.kuyruk?.expiresAt)))" not in ad,
         "Arena kuyruk kartı: «expires» sayacı yaprakta değil (bütün kart takvim kapanışında)")
    # Anlık takvim yalnız BOŞ TETİK yaprağıdır (denetim tur 14 delta, orkestra): kimliğin (`.id`) kapsamında kart / sürgü /
    # tuş durumu kalmaz — yaprak an gelince bir sayacı artırır, kart gövdesi o anda `Date()` ile yeniden koşar.
    tetik_sayisi = 0
    for rel, t in kodlar.items():
        for m in re.finditer(r"TimelineView\(\.explicit\(", t):
            tetik_sayisi += 1
            yer = f"{rel}:{t.count(chr(10), 0, m.start()) + 1}"
            mm = re.match(r"\.explicit\([^\n]*\)\) \{ (\w+) in\s*Color\.clear\.onChange\(of: \1\.date\) \{ _, _ in (\w+) &\+= 1 \}\s*\}", t[m.end() - 10:])
            yasa("C", bool(mm), f"{yer}: anlık takvim boş tetik yaprağı değil — kimliğin kapsamında kart / durum kalır (`Color.clear.onChange(of:) {{ tik &+= 1 }}`)")
            if mm:
                yasa("C", f"let _ = {mm.group(2)}" in t and f"@State private var {mm.group(2)} = 0" in t,
                     f"{yer}: tetik sayacı `{mm.group(2)}` gövdede okunmuyor (`let _ = …`) — an gelince kart yeniden çizilmez")
    yasa("V", tetik_sayisi >= 2, f"anlık takvim {tetik_sayisi} < 2 (tarama kör)")
    yasa("C", "let simdiMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000" in p08 and "max(an.date" not in p08,
         "P08 kartının ara hâli gövdenin anından okunmuyor")

    # G · L · E — sayaç metni basan her satır.
    satir_sayisi, e_borc = 0, {}
    for rel, t in sorted(kodlar.items()):
        if rel in TANIM or rel.startswith("ViewModel/"):
            continue
        L = t.split("\n")
        for i, s in enumerate(L):
            if not CAGRI.search(s) or re.search(r"\bfunc \w+\(", s) or re.match(r"\s*case \.", s):
                continue
            if i > 0 and re.search(r"\bfunc \w+\(", L[i - 1]):
                continue  # tanım gövdesi (ör. `SKDenemeKurali.sayacMetni`)
            satir_sayisi += 1
            yer = f"{rel}:{i + 1}"
            # G · satır bir geri sayım takviminin kapanışında (ya da işlevi orada çağrılıyor).
            if not takvimde(t, L, i):
                yasa("G", rel in DURAGAN, f"{yer}: sayaç metni kendi geri sayım takviminin içinde değil (`SKSayacTakvimi(.countdown…)` kapanışı)")
            z = zincir(L, i)
            # N
            if ".contentTransition(.numericText())" in z:
                yasa("N", ".skKendiKatmani()" in z, f"{yer}: yuvarlanan sayaç rakamı kendi katmanında değil (`.skKendiKatmani()`; X256)")
            # M · sayaç rakamı sabit genişlik
            if rel == ETIKET:
                yasa("M", "design: .monospaced" in blok(t, "private func row("), f"{yer}: paylaşılan satır mono değil")
            else:
                yasa("M", ".monospacedDigit()" in z or "design: .monospaced" in z,
                     f"{yer}: sayaç rakamı orantılı (Inter'de saniyeden saniyeye genişlik oynar; `.monospacedDigit()`)")
            # L
            muaf = next((g for (d, parca), g in L_MUAF.items() if d == rel and parca in s), None)
            if muaf is None:
                # #469: `skSatirSarar(dogalEn: true)` = küçülmeyen tek satır (doğal en, kırılmaz, «…» yok).
                yasa("L", ".skTekSatir()" in z or ".lineLimit(1)" in z or ".skSatirSarar(dogalEn: true)" in z, f"{yer}: sayaç metni tek satır sözleşmesi taşımıyor (iki satıra kırılabilir)")
            # E
            sesli = bool(re.search(r"\.accessibility(?:Label|Value)\([^\n]*(?:\n[^\n]*){0,3}?[Ss]esli", z))
            if rel == USTBAR and "SKDenemeKurali.sayacMetni(" in s:
                sesli = True  # çipin metni yuva kaplamasında; etiket + değer çipin dışında, aşağıda ayrıca çivili
            if not sesli:
                e_borc[rel] = e_borc.get(rel, 0) + 1
    for rel, n in sorted(e_borc.items()):
        yasa("E", n <= E_BORC.get(rel, 0), f"{rel}: {n} sayaç satırı VoiceOver'a kısaltmayı okutuyor (`sesli` etiketi yok)")
    for rel, izin in E_BORC.items():
        yasa("E", e_borc.get(rel, 0) == izin, f"borç bayat: {rel} izin {izin}, bulunan {e_borc.get(rel, 0)} (tabloyu düşür)")
    for rel, gerekler in DURAGAN_SATIR.items():
        for g in gerekler:
            yasa("E" if "accessibilityLabel" in g else "G", g in kodlar.get(rel, ""), f"{rel}: durağan uzak pencere satırı çivisinden çıktı — `{g[:70]}`")
    for (rel, parca) in L_MUAF:
        yasa("L", parca in kodlar.get(rel, ""), f"muafiyet bayat: {rel} `{parca}` yok")
    # Paylaşılan satır (`TimeWindowLabel.row`): tek satır + sesli etiket.
    et = kodlar.get(ETIKET, "")
    yasa("L", ".skTekSatir()" in blok(et, "private func row("), "`TimeWindowLabel` satırı tek satır sözleşmesi taşımıyor")
    yasa("E", ".accessibilityLabel(composed(TimeWindow.sesli(secs)))" in et, "`TimeWindowLabel` VoiceOver'a kısaltmayı okutuyor")
    yasa("E", ".accessibilityValue(SKDenemeKurali.sayacSesli(d.kalanMs))" in ub, "deneme çipi VoiceOver'a kalan süreyi söylemiyor")
    yasa("V", satir_sayisi >= 38, f"sayaç metni basan satır {satir_sayisi} < 38 (tarama kör)")

    sinav = swiftc_sinav(yasa, kodlar)

    if hata_l:
        print("\n".join(hata_l))
        print(f"🔴 x347_sayac_yuzey: {len(hata_l)} ihlal")
        return 1
    print(f"✅ x347_sayac_yuzey: S swiftc {len(BEKLENEN)} sınav{'' if sinav else ' (koşmadı)'} (üç yüzey metni 270.003 örnek · deneme çipi eşiği · sesli TR + EN) · "
          f"D deneme çipi + sinema · R şerit · P P14 × 2 + P08 + P06 · A arena · C sayaç yaprakta (Arcade · Events · Royale · P08) · N yuvarlanan rakam kendi katmanında · G kendi takvimi (durağan {len(DURAGAN_SATIR)} dosya çivili) · L tek satır · E sesli (borç {sum(E_BORC.values())}) · "
          f"{satir_sayisi} sayaç satırı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
