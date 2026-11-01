#!/usr/bin/env python3
"""
ROZET NABZI KARE BAŞINA SwiftUI İŞİ TAŞIMAZ — 543-b (2026-11-01, orkestra 938ef051)

═══ KAPATILAN KUSUR (ölçüldü) ══════════════════════════════════════════
548 P02 oynatıcı ve 544-b Terminal ana iş parçacığı yığınları: LIVE rozetinin
nabzı `AmbientBreath { faz in nokta.opacity(0.5 + 0.5 * faz) }` idi; 20 fps
`TimelineView` her karede içeriği yeniden değerlendiriyordu — `TimelineView` /
`AmbientBreath.body` / `SKCanliRozeti.nokta` her biri ~6–7 ms/s, içlerinde her
karede `Normalize.computeUsableSize` ~5–6 ms/s (sahne → pencere taraması).
Nabız artık `AmbientNabiz` katman kipidir (`Utils/AmbientNabiz.swift`): opaklık `CABasicAnimation`da,
render sunucusu sürer; kare başına SwiftUI gövdesi ve `normalize` 0.
`Normalize` anahtar pencereyi zayıf referansla saklar; ölçü her turda taze.

═══ YASALAR ════════════════════════════════════════════════════════════
R1 `SKCanliRozeti`: nabız `AmbientNabiz(screenKey: nabizAnahtari, period:
   periyot, renk: .rdlVeri, cap: normalize(6))`, `periyot` varsayılanı
   `SKCanliRozeti.nabizPeriyodu` = 2,0 (Terminal; Train 1,4 verir — 547-b); dosyada
   `AmbientBreath(` ve `TimelineView` YOK; nabız yalnız `case .canli:` dalında
   (CONNECTING / OFFLINE dallarında `AmbientNabiz` yok → animasyon kurulmaz).
R2 Kapılar `AmbientBreath` ile aynı beşli (`ambientOn` · `!reduceMotion` ·
   Düşük Güç · `onde` · `gorunur`), `willResign`/`didBecomeActive` +
   `onAppear`/`onDisappear` yazımları; DEBUG `AmbientGate.register(screenKey)`
   ve `unregister(screenKey)` (tek sürücü defteri aynı).
R3 Katman: `AmbientNabiz` / `AmbientNabizKatmani` / `AmbientNabizGorunumu`
   gövdelerinde `TimelineView` · `CADisplayLink` · `Timer` YOK; animasyon
   `CABasicAnimation(keyPath: "opacity")` 0.5 → 1.0, `period / 2` +
   `autoreverses` + `repeatCount = .infinity` (tam tur = periyot), sinüs eğrisi,
   `preferredFrameRateRange` en çok 20 (eski 20 fps tabanı), faz duvar saatinden
   (`0.75 * period`), `isRemovedOnCompletion = false`.
R4 Kapı kapalı ya da pencere yokken animasyon kaldırılır (`removeAnimation`)
   ve dinlenme faz 0.5'tir (eski `content(0.5)`): nokta opaklık dip+(tepe−dip)/2
   (LIVE 0.75), halka ölçek 1+olcek/2 · opaklık 0.5.
R1 (ⓘ) Sunum ⓘ nabzı (`SKSunumPaneli`, dolgu + halka) aynı sürücüde: `.nokta(dip:
   0.18, tepe: 0.40)` + `.halka(cizgi: 1, olcek: 0.35)`, `AmbientBreath(` yok.
R5 `Normalize`: `weak var anahtarPencere`; saklanan pencere yalnız
   `isKeyWindow` ve `windowScene != nil` iken kullanılır, değilse tarama aynen
   koşar; `bounds` + `safeAreaInsets` `computeUsableSize` içinde her çağrıda
   okunur (ölçü önbelleklenmez, yalnız pencere nesnesi).
R6 Ölçüm testi yerinde: `Rozet543bPerfOlcum` ölçüm penceresi yalnız
   `sleep(bekle)` (pencere fonksiyonunda erişilebilirlik sorgusu YOK).
Y0 VAKUM: dosyalar ve gövdeler bulunur; bulunamazsa kırmızı.
Yorumlar maskelenir (dizeler korunur: `keyPath: "opacity"` bir dizedir).
Çıkış: 0 yeşil · 1 kırmızı.
"""
from __future__ import annotations
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ROZET = KOK / "CryptoHighway" / "SK" / "Bilesen" / "SKCanliRozeti.swift"
NEFES = KOK / "CryptoHighway" / "Utils" / "AmbientNabiz.swift"
NORM = KOK / "CryptoHighway" / "Utils" / "Normalize.swift"
TEST = KOK / "CryptoHighwayUITests" / "Rozet543bPerfOlcum.swift"
SUNUM = KOK / "CryptoHighway" / "SK" / "Sunum" / "SKSunumPaneli.swift"


KATMAN_PARCALARI = ('CABasicAnimation(keyPath: "opacity")', "case let .nokta(dip, tepe): let o = CABasicAnimation(keyPath: \"opacity\") o.fromValue = dip o.toValue = tepe a = o",
                  "o.fromValue = 1.0 o.toValue = 0.0 let b = CABasicAnimation(keyPath: \"transform.scale\") b.fromValue = 1.0 b.toValue = 1.0 + olcek", "g.animations = [o, b]",
                  "bicim: AmbientNabiz.Bicim = .nokta(dip: 0.5, tepe: 1.0)) -> CAAnimation",
                  "a.duration = period / 2", "a.autoreverses = true", "a.repeatCount = .infinity",
                  "CAMediaTimingFunction(controlPoints: 0.37, 0, 0.63, 1)",
                  "(t - 0.75 * period).truncatingRemainder(dividingBy: period)",
                  "a.beginTime = katman.convertTime(CACurrentMediaTime(), from: nil) - gecen",
                  "let a = Self.nabizAnimasyonu(period: period, katman: layer, bicim: bicim) layer.add(a, forKey: Self.anahtar)",
                  "override class var layerClass: AnyClass { CAShapeLayer.self }",
                  "sekil.path = UIBezierPath(ovalIn: bounds).cgPath",
                  "a.isRemovedOnCompletion = false",
                  "CAFrameRateRange(minimum: 10, maximum: 20, preferred: 20)",
                  "let d = bicim.dinlenme layer.opacity = d.opaklik layer.transform = CATransform3DMakeScale(d.olcek, d.olcek, 1)",
                  "guard acik, window != nil else { layer.removeAnimation(forKey: Self.anahtar) return }",
                  "var acik = false { didSet { if acik != oldValue { tazele() } } }",
                  # 547-b (543-b denetimi Z2): periyot değişince süren animasyon yeniden kurulur.
                  "var period: Double = RDLMotion.breathPeriod { didSet { if period != oldValue { layer.removeAnimation(forKey: Self.anahtar); tazele() } } }",
                  "override func didMoveToWindow() { super.didMoveToWindow() tazele() }")


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), metin, flags=re.S)
    return re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)


def govde(metin: str, bas: str) -> str | None:
    """`bas` desenini izleyen ilk `{`den eşi `}`e kadar."""
    m = re.search(bas, metin)
    if not m:
        return None
    i = metin.find("{", m.end() - 1)
    if i < 0:
        return None
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return metin[i:j + 1]
    return None


def duz(s: str) -> str:
    return re.sub(r"\s+", " ", s)


def main() -> int:
    for p in (ROZET, NEFES, NORM, TEST, SUNUM):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok — bu nöbet ÖLÇMÜYOR.")
            return 1
    rozet = yorumsuz(ROZET.read_text(encoding="utf-8"))
    nefes = yorumsuz(NEFES.read_text(encoding="utf-8"))
    norm = yorumsuz(NORM.read_text(encoding="utf-8"))
    test = yorumsuz(TEST.read_text(encoding="utf-8"))
    ih: list[str] = []

    # R1
    rg = govde(rozet, r"struct SKCanliRozeti: View \{")
    canli = govde(rozet, r"case \.canli:\s*HStack\(spacing: normalize\(6\)\)")
    if rg is None or canli is None:
        print("🔴 VAKUM: `SKCanliRozeti` gövdesi ya da `.canli` dalı bulunamadı.")
        return 1
    cagri = ("AmbientNabiz(screenKey: nabizAnahtari, period: periyot, renk: .rdlVeri, "
             "bicim: .nokta(dip: 0.5, tepe: 1.0), cap: normalize(6))")
    if cagri not in duz(canli):
        ih.append(f"R1 `.canli` dalında nabız çağrısı `{cagri}` değil.")
    for parca in ("var periyot = SKCanliRozeti.nabizPeriyodu", "static let nabizPeriyodu: Double = 2.0"):
        if parca not in duz(rozet):
            ih.append(f"R1 rozet periyodu varsayılanı değişti: `{parca}` yok (Terminal M0 2 sn).")
    if duz(rg).count("AmbientNabiz(") != 1:
        ih.append(f"R1 `AmbientNabiz(` rozet gövdesinde {duz(rg).count('AmbientNabiz(')} kez (tam 1, yalnız `.canli`).")
    for yasak in ("AmbientBreath(", "TimelineView"):
        if yasak in rozet:
            ih.append(f"R1 rozet dosyasında `{yasak}` var — kare başına SwiftUI gövdesi geri döndü.")

    # R2 + R3 + R4
    an = govde(nefes, r"struct AmbientNabiz: View \{")
    kat = govde(nefes, r"private struct AmbientNabizKatmani: UIViewRepresentable \{")
    gor = govde(nefes, r"final class AmbientNabizGorunumu: UIView \{")
    if an is None or kat is None or gor is None:
        print("🔴 VAKUM: `AmbientNabiz` / `AmbientNabizKatmani` / `AmbientNabizGorunumu` bulunamadı.")
        return 1
    a = duz(an)
    kapi = govde(an, r"private var nabizAcik: Bool \{")
    if kapi is None:
        ih.append("R2 `nabizAcik` kapısı yok.")
    else:
        k = duz(kapi)
        for parca in ("EffectsSettings.ambientOn", "&& !reduceMotion", "&& !ProcessInfo.processInfo.isLowPowerModeEnabled",
                      "&& onde", "&& gorunur"):
            if parca not in k:
                ih.append(f"R2 kapı eksildi: `{parca}`.")
    for parca in ("AmbientNabizKatmani(acik: nabizAcik,", "UIApplication.willResignActiveNotification)) { _ in onde = false }",
                  "UIApplication.didBecomeActiveNotification)) { _ in onde = true }",
                  ".onAppear { gorunur = true }", ".onDisappear { gorunur = false }",
                  "#if DEBUG .onAppear { AmbientGate.register(screenKey) } .onDisappear { AmbientGate.unregister(screenKey) } #endif"):
        if parca not in a:
            ih.append(f"R2 `AmbientNabiz` yazımı eksildi: `{parca}`.")
    for ad, g in (("AmbientNabiz", an), ("AmbientNabizKatmani", kat), ("AmbientNabizGorunumu", gor)):
        for yasak in ("TimelineView", "CADisplayLink", "Timer"):
            if yasak in g:
                ih.append(f"R3 `{ad}` içinde `{yasak}` — kare başına uygulama işi geri döndü.")
    g = duz(gor)
    for parca in KATMAN_PARCALARI:
        if parca not in g:
            yasa = "R4" if ("dinlenme" in parca or "removeAnimation" in parca) else "R3"
            ih.append(f"{yasa} katman animasyonu değişti: `{parca}` yok.")
    bic = govde(nefes, r"var dinlenme: \(opaklik: Float, olcek: CGFloat\) \{")
    if bic is None or "case let .nokta(dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)" not in duz(bic) \
            or "case let .halka(_, olcek): return (0.5, CGFloat(1 + olcek * 0.5))" not in duz(bic):
        ih.append("R4 dinlenme faz 0.5 değil (eski `content(0.5)`): nokta dip+(tepe−dip)/2 · halka ölçek 1+olcek/2, opaklık 0.5.")
    sun = duz(yorumsuz(SUNUM.read_text(encoding="utf-8")))
    for parca in ("bicim: .nokta(dip: 0.18, tepe: 0.40))", "bicim: .halka(cizgi: 1, olcek: 0.35))"):
        if parca not in sun:
            ih.append(f"R1 ⓘ nabzı tek sürücüde değil: `SKSunumPaneli` `{parca}` yok.")
    if "AmbientBreath(" in sun:
        ih.append("R1 ⓘ nabzında `AmbientBreath(` — kare başına SwiftUI gövdesi geri döndü.")
    if "v.acik = acik" not in duz(kat) or "v.renk = renk" not in duz(kat) or "v.bicim = bicim" not in duz(kat):
        ih.append("R3 `updateUIView` kapıyı ya da rengi katmana iletmiyor.")

    # R5
    nd = duz(norm)
    cu = govde(norm, r"private static func computeUsableSize\(\) -> CGSize \{")
    kw = govde(norm, r"private static func keyWindow\(\) -> UIWindow\? \{")
    if cu is None or kw is None:
        ih.append("R5 `computeUsableSize` / `keyWindow` gövdesi yok.")
    else:
        if "private static weak var anahtarPencere: UIWindow?" not in nd:
            ih.append("R5 pencere zayıf referansla saklanmıyor.")
        k = duz(kw)
        if "if let w = anahtarPencere, w.isKeyWindow, w.windowScene != nil { return w }" not in k \
                or "scene?.windows.first { $0.isKeyWindow }" not in k or "anahtarPencere = w" not in k:
            ih.append("R5 saklanan pencere doğrulanmadan kullanılıyor ya da yeniden tarama eksik.")
        c = duz(cu)
        if "let window = keyWindow()" not in c or "window?.bounds.size" not in c or "window?.safeAreaInsets" not in c:
            ih.append("R5 `bounds` + `safeAreaInsets` her çağrıda okunmuyor.")

    # R6
    pen = govde(test, r"private func pencere\(_ ad: String\) \{")
    if pen is None:
        ih.append("R6 ölçüm testinde `pencere` yok.")
    else:
        p_ = duz(pen)
        if "sleep(bekle)" not in p_:
            ih.append("R6 ölçüm penceresi `sleep(bekle)` değil.")
        for yasak in ("app.", "XCUIApplication", "matching(", "descendants(", "debugDescription", ".exists", ".tap("):
            if yasak in p_:
                ih.append(f"R6 ölçüm penceresinde erişilebilirlik sorgusu: `{yasak}`.")

    if ih:
        print(f"🔴 ROZET NABZI: {len(ih)} ihlal")
        for i in ih:
            print(f"  ✕ {i}")
        return 1
    tuketici = sum(duz(yorumsuz(p.read_text(encoding="utf-8"))).count("AmbientNabiz(") for p in (ROZET, SUNUM))
    print(f"✅ ROZET NABZI: {len(KATMAN_PARCALARI)} katman parçası · {tuketici} tüketici çağrısı (rozet 1 · ⓘ 2) · "
          f"kapı 5/5 (R1–R4) · `Normalize` pencere önbelleği (R5) · sorgusuz ölçüm penceresi (R6) · 5 dosya")
    return 0


if __name__ == "__main__":
    sys.exit(main())
