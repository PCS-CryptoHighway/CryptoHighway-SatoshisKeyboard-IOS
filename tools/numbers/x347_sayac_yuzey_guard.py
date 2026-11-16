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
      Deneme çipi 6 dk 9 sn'den aşağı: «0 sa 6 dk» → «0 sa 5 dk» → «5:00» → «4:59». Sesli metin görünenle AYNI
      çözünürlükte: uzakken saniye söylenmez, dakika içinde değişmez; TR + EN örnekleri.
  D · Deneme: üst çubuk çipi ve açılım sineması `SKDenemeKurali.sayacMetni` (tek kapı); `saatMetni(` yalnız onun
      yakın dalında; sinema satırı takvimli (`TimelineView(.countdown(deadline: bitisAni))`).
  R · Sinyal şeridi: biçim çağrısı saf bloğun DIŞINDA — görünüm `bicim: SKM3Bicim.geriSayim` verir.
  P · Train P14 × 2 · P08 · P06 × 2: `SKM3Bicim.geriSayim` (`SKIkiPlanSunum.sure` çağrısı uygulamada 0; P06'nın bayt
      çivisi `sk_p14_gosterge_guard` G3'te adlı X347 istisnasıyla, orkestra KARAR'ı — plan § 0.3 rol kuralı).
  A · Arena: kurul kesimi takvimli (gövdede `Date()` ile bir kez okunan durağan satır yok); «waited» kendi saniyelik
      yaprağında (`CountdownSchedule(deadline: nil)`).
  C · Tek takvim, çok sayaç (Arcade · Events): ekranın tek takvimi BÜTÜN bitişleri alır (`.countdown(deadlines:
      servis.sayacAnlari)`); adım en yakın GELECEK bitişten — en yakın kilit geçince takvim dakikalık adıma düşmez
      (swiftc S7: bitişler 0,5 sn + 200 sn → adımlar 1 · 1 · 1; tek bitişle 1 · 60 · 60). Arcade listesi kilitli
      girişin kapanışını («closes in») da taşır.
  G · Takvimsiz sayaç yok: sayaç metni basan her dosyada `TimelineView(` var — ya da saati ebeveyn takviminden alır
      (`EBEVEYN`, ebeveyni denetlenir) ya da bilerek durağandır (`DURAGAN`).
  L · Tek satır: sayaç metni basan her `Text` zincirinde `.skTekSatir()` / `.lineLimit(1)` (muafiyet `L_MUAF`, gerekçeli).
  E · VoiceOver: sayaç metni basan her `Text` zincirinde `[Ss]esli` okuyan `accessibilityLabel` / `Value`
      (borç `E_BORC` boş: 42 / 42).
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
                   r"TimeWindow\.ledger\(|Text\(verbatim: m\.kalan\)|Text\(verbatim: m\.deger\)\.rdlYazi\(\.buyukDeger\)")
# Biçimin TANIMLANDIĞI dosyalar (görünüm değil): taranmaz.
TANIM = {ISTEMCI, "Utils/DayClock.swift", P09, DENEME_SAF}
# G · saati ebeveyn takviminden alan bileşen → ebeveyn dosya (orada `TimelineView(.countdown(` aranır).
EBEVEYN = {
    "SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift": "SK/Ekranlar/Arcade/SKArcadeKoku.swift",
    "SK/Ekranlar/Arcade/SKTurMasasi.swift": "SK/Ekranlar/Arcade/SKArcadeKoku.swift",
    "SK/Ekranlar/Events/SKEventKarti.swift": "SK/Ekranlar/Events/SKEventsKoku.swift",
}
# G · bilerek durağan (takvimsiz) uzak pencere satırı: hep dakika çözünürlüklü `.ledger`, saniye basmaz.
DURAGAN = {"View/Main/HighwayPassView.swift"}
# L · tek satır sözleşmesi dışı (dosya, satır parçası) → gerekçe.
L_MUAF = {
    ("SK/Ekranlar/SKStreakKoku.swift", "DayClock.countdownText("): "tam cümle; kart saran metin (`fixedSize(vertical:)`)",
    (TOREN, "SKDenemeKurali.sayacMetni("): "sinema cümlesi («Yalnız Fun modülleri · … kaldı»), ortalı saran metin",
    ("SK/Train/SKP05Parcalari.swift", "SKM3Bicim.kalan("): "düğme etiketi; tek satır `SKAksiyonTusu`nun kendi sözleşmesi",
    ("View/Main/HighwayPassView.swift", "TimeWindow.ledger("): "durağan başlık satırı; biçimi X341 / X347 ile değişmedi",
    (ETIKET, "TimeWindow.sayac("): "paylaşılan satır: `Text` `row(text:)`te — aşağıda ayrıca çivili",
}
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
// S7 — tek takvim, çok sayaç: en yakın bitiş geçince adım sıradaki GELECEK bitişten.
func adimlar(_ takvim: CountdownSchedule, n: Int = 3) -> [Int] {
    let it = takvim.entries(from: t0, mode: .normal)
    var once = it.next()!, cikti: [Int] = []
    for _ in 0..<n { let x = it.next()!; cikti.append(Int(x.timeIntervalSince(once).rounded())); once = x }
    return cikti
}
print("S7", adimlar(.countdown(deadlines: [t0.addingTimeInterval(0.5), t0.addingTimeInterval(200)])),
      adimlar(CountdownSchedule(deadline: t0.addingTimeInterval(0.5))),
      adimlar(.countdown(deadlines: [])), adimlar(.countdown(deadlines: [t0.addingTimeInterval(-5), t0.addingTimeInterval(-1)])),
      adimlar(.countdown(deadlines: [t0.addingTimeInterval(9 * 3600 + 22 * 60 + 10)]), n: 2))
AppLocale.paraDili = .tr
print("S6tr", [TimeWindow.sesli(7 * 3600 + 3 * 60 + 20), TimeWindow.sesli(840), TimeWindow.sesli(299), TimeWindow.sesli(93_600),
               TimeWindow.sesli(200, duragan: true), SKM3Bicim.geriSayimSesli(299.2), SKDenemeKurali.sayacSesli(1_440_500)].joined(separator: " | "))
AppLocale.paraDili = .en
print("S6en", [TimeWindow.sesli(7 * 3600 + 3 * 60 + 20), TimeWindow.sesli(840), TimeWindow.sesli(299), TimeWindow.sesli(93_600),
               TimeWindow.sesli(200, duragan: true), SKM3Bicim.geriSayimSesli(299.2), SKDenemeKurali.sayacSesli(1_440_500)].joined(separator: " | "))
'''
BEKLENEN = {
    "S1": "0 ",
    "S2": "0 sa 6 dk | 0 sa 5 dk | 0 sa 5 dk | 0 sa 5 dk | 0 sa 5 dk | 0 sa 5 dk | 0 sa 5 dk | 5:00 | 4:59 | 4:58",
    "S3": "0 sa 25 dk | 0 sa 24 dk | 0 sa 24 dk | 0 sa 24 dk",
    "S4": "0 sa 59 dk|0 sa 5 dk|5:00|0:01",
    "S5": "0 ",
    "S7": "[1, 1, 1] [1, 60, 60] [1, 1, 1] [60, 60, 60] [11, 60]",
    "S6tr": "7 saat 3 dakika | 14 dakika | 4 dakika 59 saniye | 1 gün 2 saat | 3 dakika | 5 dakika | 24 dakika",
    "S6en": "7 hours, 3 minutes | 14 minutes | 4 minutes, 59 seconds | 1 day, 2 hours | 3 minutes | 5 minutes | 24 minutes",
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
    yasa("D", "TimelineView(.countdown(deadline: denemeBitisi(trial)))" in ub, "üst çubuk çipi geri sayım takviminde değil")
    yasa("D", "TimeWindow.sayac(sayacSaniyesi(kalanMs)){_insaatMetni(kalanMs)}" in bosluksuz(blok(tor, "static func sayacMetni(")),
         "`SKDenemeKurali.sayacMetni` tek kapıdan (`TimeWindow.sayac`) geçmiyor")
    yasa("D", "Int(max(0,(kalanMs+999)/1000))" in bosluksuz(blok(tor, "private static func sayacSaniyesi(")), "deneme saniyesi `saatMetni` gibi yukarı yuvarlanmıyor")
    yasa("D", tor.count("saatMetni(") == 1, f"sinema `saatMetni`yi doğrudan basıyor ({tor.count('saatMetni(')} çağrı; yalnız `sayacMetni`nin yakın dalı)")
    m = re.search(r"TimelineView\(\.countdown\(deadline: bitisAni\)\) \{ _ in\s*let kalan = kalanMs\s*Text\(String\(format: AppLocale\.t\(\"sk\.deneme\.acilim\.kalan\"\), SKDenemeKurali\.sayacMetni\(kalan\)\)\)", tor)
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
    yasa("A", bool(re.search(r"TimelineView\(\.countdown\(deadline: Date\(\)\.addingTimeInterval\(Self\.kesimeKalan\(Date\(\)\)\)\)\) \{ an in\s*let kalan = Self\.kesimeKalan\(an\.date\)", ao)),
         "kurul kesimi satırı takvimli değil")
    yasa("A", "geriSayim(Self.kesimeKalan(Date()))" not in ao, "kurul kesimi gövdede bir kez okunuyor (durağan; son 5 dakikada donar)")
    yasa("A", bool(re.search(r"TimelineView\(CountdownSchedule\(deadline: nil\)\) \{ an in\s*sutun\(SKArenaMetin\.t\(\"arena\.queue\.waited\"\), SKM3Bicim\.sure\(TimeInterval\(vm\.beklenen\(an\.date\)\)\)\)", ad)),
         "«waited» kendi saniyelik yaprağında değil (geri sayım kadansında onar onar atlar)")
    yasa("A", "vm.beklenen(ctx.date)" not in ad, "«waited» kartın geri sayım takviminden okunuyor")

    # C · tek takvim, çok sayaç.
    kd = kodlar.get(KADANS, "")
    yasa("C", "let hedef = otekiler.isEmpty ? deadline : (otekiler.filter { $0 > next }.min() ?? deadline)" in kd,
         "takvim adımı en yakın GELECEK bitişten hesaplanmıyor (`CountdownSchedule.otekiler`)")
    yasa("C", "CountdownSchedule(deadline:deadlines.min(),otekiler:deadlines)" in bosluksuz(blok(kd, "static func countdown(deadlines:")),
         "`.countdown(deadlines:)` bütün bitişleri takvime vermiyor")
    for kok, servis, gerek in (("SK/Ekranlar/Arcade/SKArcadeKoku.swift", "SK/Servis/SKArcadeSalonServisi.swift", ("$0.round.lockAt", "$0.closeAt")),
                               ("SK/Ekranlar/Events/SKEventsKoku.swift", "SK/Servis/SKEventServisi.swift", ("$0.lockAt", "$0.resolvesAt"))):
        yasa("C", "TimelineView(.countdown(deadlines: servis.sayacAnlari))" in kodlar.get(kok, ""), f"{kok}: ekran takvimi tek bitişe bağlı (`.countdown(deadlines: servis.sayacAnlari)` değil)")
        sa = blok(kodlar.get(servis, ""), "var sayacAnlari: [Date]")
        yasa("C", bool(sa) and all(g in sa for g in gerek) and ".min()" not in sa, f"{servis}: `sayacAnlari` ekrandaki bütün bitişleri taşımıyor ({' · '.join(gerek)})")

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
            # G
            if "TimelineView(" not in t:
                if rel in EBEVEYN:
                    yasa("G", "TimelineView(.countdown(deadlines:" in kodlar.get(EBEVEYN[rel], ""), f"{yer}: ebeveyn {EBEVEYN[rel]} takvimli değil")
                else:
                    yasa("G", rel in DURAGAN, f"{yer}: sayaç metni takvimsiz (dosyada `TimelineView` yok)")
            z = zincir(L, i)
            # L
            muaf = next((g for (d, parca), g in L_MUAF.items() if d == rel and parca in s), None)
            if muaf is None:
                yasa("L", ".skTekSatir()" in z or ".lineLimit(1)" in z, f"{yer}: sayaç metni tek satır sözleşmesi taşımıyor (iki satıra kırılabilir)")
            # E
            sesli = bool(re.search(r"\.accessibility(?:Label|Value)\([^\n]*(?:\n[^\n]*){0,3}?[Ss]esli", z))
            if not sesli:
                e_borc[rel] = e_borc.get(rel, 0) + 1
    for rel, n in sorted(e_borc.items()):
        yasa("E", n <= E_BORC.get(rel, 0), f"{rel}: {n} sayaç satırı VoiceOver'a kısaltmayı okutuyor (`sesli` etiketi yok)")
    for rel, izin in E_BORC.items():
        yasa("E", e_borc.get(rel, 0) == izin, f"borç bayat: {rel} izin {izin}, bulunan {e_borc.get(rel, 0)} (tabloyu düşür)")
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
    print(f"✅ x347_sayac_yuzey: S swiftc {len(BEKLENEN)} sınav{'' if sinav else ' (koşmadı)'} (üç yüzey metni 270.003 örnek · deneme çipi eşiği · sesli TR + EN · çok bitişli takvim) · "
          f"D deneme çipi + sinema · R şerit · P P14 × 2 + P08 + P06 · A arena · C tek takvim çok sayaç · G takvimsiz 0 · L tek satır · E sesli (borç {sum(E_BORC.values())}) · "
          f"{satir_sayisi} sayaç satırı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
