#!/usr/bin/env python3
"""X341 SAYAÇ METNİ KADANSIN ÇÖZÜNÜRLÜĞÜNÜ BASAR — TF 2017 söz doğrulaması Y3 (2026-11-16, ikinci onarım)

Kanıt: `TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-SOZ.md` Y3 · kareler `soz/tr/s26` · `s27`:
Pro › GÜNLÜK OPERASYON › SAYAÇ «SONRAKİ ROTASYON 09:22:10» 14 sn arayla iki karede aynı.
Kök: metin kadanstan İNCE çözünürlük basıyordu — `CountdownCadence` (PK-teknik-21) kalan > 1 sa iken
60 sn, 5 dk – 1 sa arası 10 sn adım verir; metin (`TimeWindow.clock` · `SKM3Bicim.sure` …) saniye basıyordu.
İlk onarım (ac47e230) kadansı her yerde 1 sn'ye çekmişti: tablo `.ledger` dışında ölüyordu; anayasanın
«reset uzaktayken koşulsuz 1 Hz tik çalıştırılamaz» kuralıyla (kapsam DailyChallenge sayaçları; kimliği
`CountdownCadence.swift` başlığında, defter kaydına dokunulmaz) çelişir → geri alındı.

YASA: metnin çözünürlüğü ≥ kadans adımı; tablo düzleştirilemez.

  S · Saf sınav (swiftc; gerçek `Utils/CountdownCadence.swift` + `TimeWindowLabel.swift`'ten kesilen `enum TimeWindow`
      ve `extension TimeWindow` + gerçek `SureBirimi.swift`): kalan 0 … 90.000 sn'nin her saniyesinde (üç kesirle) metnin birimi
      (`saniyeBasilir` → 1 sn, değilse 60 sn) ≥ `step`; adım > 1 sn iken `TimeWindow.sayac` = `.ledger`
      (saniye hanesi yok), kalan ≤ 5 dk iken yüzeyin saniyeli biçimi. Tablo DÜZ DEĞİL: takvim 9 sa 22 dk 10 sn
      kala 11 · 60 · 60 · 60, 45 dk kala 1 · 10 · 10, 3 dk kala 1 · 1 · 1; eşik kırpması 3.630 → 30;
      bilinmeyen bitiş TEK KARE (X347b: «—» için 1 Hz yok) · bilerek saniyelik bitişsiz takvim (`saniyelik: true`,
      geçen süre) 1 · 1 · 1 · bitiş varken `saniyelik` etkisiz; dolmuş 60; düşük frekans 60. HİZA: kaba kadansta her tik dakika metnini DEĞİŞTİRİR
      («9 sa 22 dk» → «9 sa 21 dk» → «9 sa 20 dk»; EN «9h 22m» …) — basılan hiçbir hane iki tikte aynı kalmaz.
  T · Metin yolu: saniye basan biçimler canlı geri sayımda yalnız çekirdekten geçer —
      `TimeWindow.clock(` / `.hms(` / `.text(` `TimeWindowLabel.swift` dışında 0 · `TimeWindowLabel` satırı
      `TimeWindow.sayac(secs, yakin: format)` · `DayClock.countdownText` `TimeWindow.sayac(` ·
      `SKM3Bicim.kalan` → `geriSayim` (`saniyeBasilir` + `TimeWindow.ledger`) · `SKP09Sunum.kalan` aynı kapı.
      Takvimli dosyada doğrudan `SKM3Bicim.sure(` yalnız izin tablosunda (`SURE_IZIN`, izin yalnız azalır).
  K · KALAN borç 0 (X347, 2026-11-16): sinyal şeridi · deneme çipi · P14 × 2 · P08 ve — orkestra KARAR'ı ile (plan § 0.3
      rol kuralı; `sk_p14_gosterge_guard` G3'ün adlı X347 istisnası) — P06 zamana-yayma koşusu kapandı. Kapanan borç geri
      gelmez (`KAPANAN`: o dosyalarda saniye basan çağrı 0). Yeni borç eklenirse tablo `KALAN`; sayı artarsa 🔴.
  U · UZAK BİÇİM TEK YERDE (X347 · Onay 291 B): `TimeWindow.uzak` tek satır (1 saatin altında `SureBirimi.dakika`
      «14 dk», üstünde `ledger(secs)`); kapı (`saniyeBasilir ? yakın : uzak`)
      yalnız `TimeWindow.sayac`ta — `saniyeBasilir(` çekirdek dışında 0, `TimeWindow.ledger` çekirdek dışında 0 (durağan
      uzak pencere satırları da `uzak` okur). Biçim kararı değişirse tek satır değişir.
  P · Donmuş kadans: `.periodic(… by: CountdownCadence.interval(…))` kurulumda BİR KEZ okunur → hiçbir yerde yok.
  V · Vakum: Swift ≥ 400, `.countdown(` / `CountdownSchedule(` kullanan yüzey ≥ 40, swiftc koştu.

`SK_X341_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
Çıkış: 0 yeşil · 1 ihlal. Mutasyon: `x341_sayac_kadans_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X341_KOK", str(KOK))) / "CryptoHighway"
KADANS = "Utils/CountdownCadence.swift"
ETIKET = "Components/Common/TimeWindowLabel.swift"
BIRIM = "Extensions&Enums/SureBirimi.swift"
GUNSAATI = "Utils/DayClock.swift"
ISTEMCI = "SK/Servis/SKM3Istemci.swift"
P09 = "SK/Train/SKP09Parcalari.swift"

# Takvimli dosyada doğrudan `SKM3Bicim.sure(`: (dosya → adet). İzin yalnız azalır.
SURE_IZIN = {
    "SK/Arena/SKArenaDuelEkrani.swift": 1,  # GEÇEN süre («waited»), geri sayım değil — kendi saniyelik yaprağında (X347)
}
# KALAN borç: (dosya, çağrı) → adet. Sayı yalnız azalır.
KALAN: dict[tuple[str, str], int] = {}
# X347: kapanan borç geri gelmez — (dosya, çağrı) bu dosyalarda 0 kalır.
KAPANAN = (
    ("SK/Kabuk/SKSinyalSeridi.swift", "SKM3Bicim.sure("),
    ("SK/Kabuk/SKUstBar.swift", "SKDenemeKurali.saatMetni("),
    ("SK/Train/SKP14Kosu.swift", "SKIkiPlanSunum.sure("),
    ("SK/Train/SKP08Parcalari.swift", "SKIkiPlanSunum.sure("),
    ("SK/Train/Kalip/SKKalipZamanaYayma.swift", "SKIkiPlanSunum.sure("),
)
# U · `TimeWindow.ledger` çekirdek (`TimeWindowLabel.swift`) dışında HİÇ yok (çağrı ya da varsayılan argüman; denetim tur 9):
# durağan uzak pencere satırları da `TimeWindow.uzak` okur — biçim kararı tek satırda. (dosya → adet; boş)
LEDGER_IZIN: dict[str, int] = {}

SINAV = r'''
import SwiftUI

enum SKParaDili { case en, tr }
enum AppLocale { static var paraDili: SKParaDili = .tr }

func adimlar(kalan: TimeInterval?, mod: TimelineScheduleMode = .normal, n: Int = 3, saniyelik: Bool = false) -> [Int] {
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    let it = CountdownSchedule(deadline: kalan.map { t0.addingTimeInterval($0) }, saniyelik: saniyelik).entries(from: t0, mode: mod)
    var once = it.next()!, cikti: [Int] = []
    for _ in 0..<n { guard let x = it.next() else { break }; cikti.append(Int(x.timeIntervalSince(once).rounded())); once = x }
    return cikti
}

/// Takvimin tiklerinde ekrana düşen metinler (kalan, tam saniyeye KIRPILIR — `TimeWindowLabel` gibi).
func metinler(kalan: TimeInterval, n: Int) -> [String] {
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    let bitis = t0.addingTimeInterval(kalan)
    let it = CountdownSchedule(deadline: bitis).entries(from: t0, mode: .normal)
    return (0..<n).map { _ in TimeWindow.sayac(Int(bitis.timeIntervalSince(it.next()!))) }
}

// S1 — metnin birimi ≥ adım; adım > 1 sn iken metin saniyesiz (`.ledger`).
var ihlal = 0, ilk = ""
for sn in 0...90_000 {
    for kesir in [0.0, 0.37, 0.99] {
        let r = TimeInterval(sn) + kesir
        guard r > 0 else { continue }
        let adim = CountdownCadence.step(remaining: r)
        let birim: TimeInterval = CountdownCadence.saniyeBasilir(kalan: r) ? 1 : 60
        if birim < adim { ihlal += 1; if ilk.isEmpty { ilk = "birim \(birim) < adim \(adim) @ \(r)" } }
        if adim > CountdownCadence.coarse { ihlal += 1; if ilk.isEmpty { ilk = "adim \(adim) > 60 @ \(r)" } }
    }
    for b in [TimeWindow.Format.clock, .hms] {
        let m = TimeWindow.sayac(sn, yakin: b)
        let saniyeli = TimeWindow.text(sn, format: b)
        if CountdownCadence.step(remaining: TimeInterval(sn)) > 1, sn > 0 {
            if m != TimeWindow.uzak(sn) || m == saniyeli { ihlal += 1; if ilk.isEmpty { ilk = "uzak metin saniyeli @ \(sn): \(m)" } }
        }
        if sn <= 300, m != saniyeli { ihlal += 1; if ilk.isEmpty { ilk = "yakın metin saniyesiz @ \(sn): \(m)" } }
    }
}
print("S1", ihlal, ilk)
// S2 — tablo düz değil + eşik + hiza.
print("S2a", adimlar(kalan: 9 * 3600 + 22 * 60 + 10, n: 4))
print("S2b", adimlar(kalan: 45 * 60))
print("S2c", adimlar(kalan: 180))
print("S2d", adimlar(kalan: 3630))
print("S2e", adimlar(kalan: nil))
print("S2i", adimlar(kalan: nil, saniyelik: true))
print("S2j", adimlar(kalan: 9 * 3600, n: 2, saniyelik: true))
// S2k · S2l (X347b, denetim tur 14 delta): bitiş DEĞERDEN değere geçince kimlik değişir; aynı bitişin (kalan saniye tam
// sayıya kırpılarak kurulan) hâlleri aynı kimlik. Eski turun takvimi geçmiş bitişte 60 sn adım verir (donma), yeni bitişle
// kurulan takvim saniyelik başlar — kapı kimlik değiştirince saniye donmaz.
do {
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    let eski = CountdownSchedule(deadline: t0.addingTimeInterval(-5)), yeni = CountdownSchedule(deadline: t0.addingTimeInterval(60))
    let kirpik = CountdownSchedule(deadline: t0.addingTimeInterval(0.4).addingTimeInterval(TimeInterval(Int(59.6))))
    print("S2k", eski.kimlik != yeni.kimlik, kirpik.kimlik == yeni.kimlik, CountdownSchedule(deadline: nil).kimlik == nil, yeni.kimlik != nil)
    print("S2l", adimlar(kalan: -5), adimlar(kalan: 60))
}
print("S2f", adimlar(kalan: -5))
print("S2g", adimlar(kalan: 9 * 3600, mod: .lowFrequency))
print("S2h", adimlar(kalan: 369, n: 4))
// S3 — kaba kadansta her tik metni değiştirir (donmuş hane yok); eşikte saniye gelir.
AppLocale.paraDili = .tr
print("S3tr", metinler(kalan: 9 * 3600 + 22 * 60 + 10, n: 4).joined(separator: " | "))
print("S3es", metinler(kalan: 369, n: 10).joined(separator: " | "))
AppLocale.paraDili = .en
print("S3en", metinler(kalan: 9 * 3600 + 22 * 60 + 10, n: 4).joined(separator: " | "))
print("S4", CountdownCadence.saniyeBasilir(kalan: 300), CountdownCadence.saniyeBasilir(kalan: 301),
      CountdownCadence.saniyeBasilir(kalan: 3601), CountdownCadence.saniyeBasilir(kalan: 0))
'''
BEKLENEN = {
    "S1": "0 ",
    "S2a": "[11, 60, 60, 60]", "S2b": "[1, 10, 10]", "S2c": "[1, 1, 1]", "S2d": "[30, 1, 10]",
    "S2e": "[]", "S2i": "[1, 1, 1]", "S2j": "[1, 60]", "S2k": "true true true true", "S2l": "[60, 60, 60] [1, 1, 1]", "S2f": "[60, 60, 60]", "S2g": "[60, 60, 60]", "S2h": "[10, 10, 10, 10]",
    "S3tr": "9 sa 22 dk | 9 sa 21 dk | 9 sa 20 dk | 9 sa 19 dk",
    "S3es": "6 dk | 5 dk | 5 dk | 5 dk | 5 dk | 5 dk | 5 dk | 00:05:00 | 00:04:59 | 00:04:58",
    "S3en": "9h 22m | 9h 21m | 9h 20m | 9h 19m",
    "S4": "true false false true",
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


def swiftc_sinav(yasa) -> bool:
    env = dict(os.environ, DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer")
    et = kod((CH / ETIKET).read_text(encoding="utf-8")) if (CH / ETIKET).exists() else ""
    govde, ek = blok(et, "enum TimeWindow {"), blok(et, "extension TimeWindow {")
    zaman = govde + "\n" + ek
    if not govde or not ek or not (CH / BIRIM).exists():
        yasa("V", False, "`enum TimeWindow` ya da SureBirimi.swift kesilemedi — ÖLÇÜLEMEDİ")
        return False
    with tempfile.TemporaryDirectory(prefix="sk-x341-") as d:
        main = Path(d) / "main.swift"
        main.write_text(SINAV, encoding="utf-8")
        tw = Path(d) / "TimeWindow.swift"
        tw.write_text("import Foundation\n" + zaman + "\n", encoding="utf-8")
        exe = Path(d) / "sinav"
        try:
            p = subprocess.run(["xcrun", "--sdk", "macosx", "swiftc", "-O", "-o", str(exe), str(CH / KADANS), str(CH / BIRIM), str(tw), str(main)],
                               capture_output=True, text=True, env=env, timeout=300)
        except subprocess.TimeoutExpired:
            yasa("V", False, "swiftc 300 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        if p.returncode != 0:
            hatalar = [l for l in p.stderr.strip().splitlines() if "error:" in l] or p.stderr.strip().splitlines() or ["?"]
            yasa("S", False, "swiftc derlemedi: " + hatalar[0][-200:])
            return False
        try:
            q = subprocess.run([str(exe)], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired:
            yasa("V", False, "sınav 120 sn'de bitmedi — ÖLÇÜLEMEDİ")
            return False
        gelen = dict(l.split(" ", 1) for l in q.stdout.strip().splitlines() if " " in l)
        for k, v in BEKLENEN.items():
            g = gelen.get(k)
            yasa("S", g is not None and (g.startswith(v) if k == "S1" else g == v), f"{k} «{g}» ≠ «{v}»")
        return True


def main() -> int:
    hata_l: list[str] = []

    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata_l.append(f"{harf} {ileti}")

    dosyalar = sorted(CH.rglob("*.swift"))
    yasa("V", len(dosyalar) >= 400, f"Swift dosyası {len(dosyalar)} < 400")
    kodlar = {p.relative_to(CH).as_posix(): kod(p.read_text(encoding="utf-8", errors="ignore")) for p in dosyalar}

    def bosluksuz(s: str) -> str:
        return re.sub(r"\s+", "", s)

    kd = kodlar.get(KADANS, "")
    yasa("V", bool(kd), f"{KADANS} yok")
    yasa("T", "static func saniyeBasilir(kalan: TimeInterval) -> Bool" in kd, "çekirdek `CountdownCadence.saniyeBasilir` yok")

    # T · saniye basan biçimler yalnız çekirdekten.
    for rel, t in kodlar.items():
        if rel == ETIKET:
            continue
        for m in re.finditer(r"TimeWindow\.(clock|hms|text)\(", t):
            yasa("T", False, f"{rel}:{t.count(chr(10), 0, m.start()) + 1} saniyeli biçim doğrudan (`{m.group(0)}`) — `TimeWindow.sayac` değil")
    et = kodlar.get(ETIKET, "")
    yasa("T", "row(text: composed(TimeWindow.sayac(secs, yakin: format)))" in et, "TimeWindowLabel satırı `TimeWindow.sayac(secs, yakin: format)` basmıyor")
    yasa("T", "CountdownCadence.saniyeBasilir(kalan:TimeInterval(max(0,secs)))?yakin(secs):uzak(secs)" in bosluksuz(blok(et, "static func sayac(")),
         "`TimeWindow.sayac` kadansın çözünürlüğünü okumuyor (saniyeBasilir ? yakın : uzak)")
    yasa("T", "staticfuncsayac(_secs:Int,yakin:Format=.clock)->String{sayac(secs){text($0,format:yakin)}}" in bosluksuz(et),
         "`TimeWindow.sayac(_:yakin: Format)` tek kapıdan geçmiyor")
    # U · uzak biçim tek satır; kapı ve `.ledger` çekirdek dışına sızmaz.
    yasa("U", bosluksuz(et).count("staticfuncuzak(_secs:Int)->String{secs<3_600?SureBirimi.dakika(max(0,secs)/60):ledger(secs)}") == 1, "`TimeWindow.uzak` tek satır değil (1 sa altı dakika, üstü `ledger`)")
    for rel, t in kodlar.items():
        if rel not in (KADANS, ETIKET) and (n := t.count("saniyeBasilir(")):
            yasa("U", False, f"{rel}: `saniyeBasilir(` {n} kez — kapı yalnız `TimeWindow.sayac`ta")
        if rel != ETIKET:
            n = len(re.findall(r"TimeWindow\.ledger\b", t))
            yasa("U", n == LEDGER_IZIN.get(rel, 0), f"{rel}: `TimeWindow.ledger` {n} ≠ izin {LEDGER_IZIN.get(rel, 0)} (sayaç ve durağan satır `TimeWindow.sayac` / `uzak` okur)")
    gs = blok(kodlar.get(GUNSAATI, ""), "static func countdownText(")
    yasa("T", "TimeWindow.sayac(" in gs and "%02d" not in gs, "`DayClock.countdownText` çekirdekten geçmiyor")
    ist = kodlar.get(ISTEMCI, "")
    geri = bosluksuz(blok(ist, "static func geriSayim("))
    yasa("T", "returnTimeWindow.sayac(tam){_insure(saniye)}" in geri,
         "`SKM3Bicim.geriSayim` tek kapıdan (`TimeWindow.sayac`) geçmiyor")
    yasa("T", "returngeriSayim(bitis.timeIntervalSince(simdi))" in bosluksuz(blok(ist, "static func kalan(")), "`SKM3Bicim.kalan` `geriSayim`dan geçmiyor")
    p9 = bosluksuz(blok(kodlar.get(P09, ""), "static func kalan("))
    yasa("T", 'TimeWindow.sayac(kalanSaniye(hedefMs,simdi:simdi)){String(format:"%02d:%02d",$0/60,$0%60)}' in p9, "`SKP09Sunum.kalan` tek kapıdan (`TimeWindow.sayac`) geçmiyor")

    yuzey, periodic, sure_var = 0, [], {}
    for rel, t in kodlar.items():
        if rel == KADANS:
            continue
        takvimli = len(re.findall(r"SKSayacTakvimi\((\.countdown\(|CountdownSchedule\()", t))
        yuzey += takvimli
        for m in re.finditer(r"\.periodic\([^\n]*by:\s*CountdownCadence\.interval\(", t):
            periodic.append(f"{rel}:{t.count(chr(10), 0, m.start()) + 1}")
        if takvimli and (n := t.count("SKM3Bicim.sure(")):
            sure_var[rel] = n
    for rel, n in sorted(sure_var.items()):
        yasa("T", n <= SURE_IZIN.get(rel, 0), f"{rel}: takvimli dosyada doğrudan `SKM3Bicim.sure(` {n} > izin {SURE_IZIN.get(rel, 0)} (`SKM3Bicim.geriSayim` / `kalan`)")
    for rel, izin in SURE_IZIN.items():
        yasa("T", sure_var.get(rel, 0) == izin, f"izin bayat: {rel} izin {izin}, bulunan {sure_var.get(rel, 0)}")
    for (rel, cagri), izin in KALAN.items():
        n = kodlar.get(rel, "").count(cagri)
        yasa("K", n <= izin, f"{rel}: saniye basan `{cagri}` {n} > kalan {izin}")
        yasa("K", n >= izin, f"kalan bayat: {rel} `{cagri}` izin {izin}, bulunan {n} (tabloyu düşür)")
    for rel, cagri in KAPANAN:
        n = kodlar.get(rel, "").count(cagri)
        yasa("K", n == 0, f"{rel}: kapanan borç geri geldi — saniye basan `{cagri}` {n} (X347)")
    yasa("P", not periodic, "kurulumda donan kadans: " + ", ".join(periodic))
    yasa("V", yuzey >= 40, f"geri sayım yüzeyi {yuzey} < 40 (tarama kör)")

    sinav = swiftc_sinav(yasa) if kd else False

    if hata_l:
        print("\n".join(hata_l))
        print(f"🔴 x341_sayac_kadans: {len(hata_l)} ihlal")
        return 1
    print(f"✅ x341_sayac_kadans: S swiftc {len(BEKLENEN)} sınav{'' if sinav else ' (koşmadı)'} (birim ≥ adım 270.003 örnek · tablo 60/10/1 · hiza) · "
          f"T metin yolu · U uzak biçim tek yerde · K kalan {sum(KALAN.values())} · kapanan {len(KAPANAN)} geri gelmez · P donmuş 0 · {yuzey} geri sayım yüzeyi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
