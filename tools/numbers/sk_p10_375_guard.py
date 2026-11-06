#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
K4 · 375 pt + MEŞGUL TUŞ NÖBETİ — iOS sk-p10-k4-375 (2026-11-06, orkestra KARARI)

═══ YASALAR ═══════════════════════════════════════════════════════════════
  T  TUŞ HÂLİ (K4 bulgu 1, rol kuralı) — birincil ve ikincil tuşun üç hâli TEK tablodan (`SKTusHali`): meşgul
     kapalıyla aynı %45 soluklukta DEĞİL (opaklık 1), kesik çerçeveli; birincilde meşgul dolu zemini bırakır, yazı
     vurgu rengine geçer; sebep satırı yalnız KAPALI hâlde. Uygulamada `acik && !yukleniyor ? 1 : 0.45` kalmaz.
  C  KONTRAST — her tema paletinde meşgul birincil tuş yazısı (vurgu, kart zemininde) ≥ 4,5:1 (WCAG AA); eskisi
     (vurguÜstü yazı, vurgu zemin, ikisi %45 kart üstünde) hesaplanıp basılır — iyileşme ölçülür, iddia edilmez.
  F  FİKSTÜR — `SKP10GenislikFiksturu.swift` üreticinin çıktısıyla bayt bayt aynı (Server fikstürü elle oynanmaz).
  K  KABLO — ölçüm yalnız DEBUG: `Normalize.olcumBoyutu` · `SKTekSatirOlcumu`/`SKTekSatirOlcer` · `SKP10GenislikOlcumu`
     · kök kaplaması `#if DEBUG` içinde; UI testi `p10.375.sonuc`tan okuyup `|kesik=0|` iddia eder, EN+TR.
  V  VAKUM — dosya okunamazsa / palet < 8 → ölçülemedi (kırmızı).

Ölçümün kendisi (ImageRenderer, sim) UI testidir: `xcodebuild test -only-testing:CryptoHighwayUITests/P10Genislik375Olcum`.
Mutasyon: `python3 tools/numbers/sk_p10_375_mutasyon.py`.
"""
import importlib.util
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TUS = UYG / "SK/Bilesen/SKPiyasaParcalari.swift"
TEMA = UYG / "Extensions&Enums/SKTema.swift"
NORM = UYG / "Utils/Normalize.swift"
KATMAN = UYG / "SK/Bilgi/SKIkiKatman.swift"
OLCUM = UYG / "SK/Train/SKP10GenislikOlcumu.swift"
FIKSTUR = UYG / "SK/Train/SKP10GenislikFiksturu.swift"
KOK_KABUK = UYG / "SK/Kabuk/SKKokKabuk.swift"
TEST = KOK / "CryptoHighwayUITests/P10Genislik375Olcum.swift"
VITRIN = UYG / "SK/Bilesen/SKTusVitrini.swift"
VITRIN_TEST = KOK / "CryptoHighwayUITests/TusVitriniKare.swift"
URETEC = Path(__file__).resolve().parent / "sk_p10_375_fikstur_uret.py"


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def debug_icinde(kod: str, cipa: str) -> bool:
    """`cipa` bir `#if DEBUG` … `#endif` aralığının içinde mi (iç içe olmayan basit sayım)."""
    i = kod.find(cipa)
    if i < 0:
        return False
    once = kod[:i]
    return once.rfind("#if DEBUG") > once.rfind("#endif")


def tus_hali(h: list[str]) -> None:
    k = oku(TUS)
    m = re.search(r"// TUS-HALI-SAF:BAS\n(.*?)// TUS-HALI-SAF:SON", k, re.S)
    if not m:
        h.append("V VAKUM: TUS-HALI-SAF bloğu okunamadı")
        return
    saf = m.group(1)
    for cipa, not_ in [
        ("self = yukleniyor ? .mesgul : (acik ? .acik : .kapali)", "hâl tablosu: meşgul önce, sonra açık/kapalı"),
        ("var opaklik: Double { self == .kapali ? 0.45 : 1 }", "yalnız KAPALI soluk; meşgul tam opak"),
        ("static let mesgulCizgisi = StrokeStyle(lineWidth: 1, dash: [4, 3])", "meşgul kesik çerçeve"),
    ]:
        if cipa not in saf:
            h.append(f"T SKTusHali: {not_} yok")
    for ad in ("struct SKPiyasaBirincilTus: View {", "struct SKPiyasaIkincilTus: View {"):
        i = k.find(ad)
        govde = k[i:k.find("\n}\n", i)] if i >= 0 else ""
        if not govde:
            h.append(f"V {ad} okunamadı")
            continue
        if ".opacity(SKTusHali(acik: acik, yukleniyor: yukleniyor).opaklik)" not in govde:
            h.append(f"T {ad.split()[1]}: opaklık hâl tablosundan değil")
        if "if SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali, let sebep {" not in govde:
            h.append(f"T {ad.split()[1]}: sebep satırı yalnız kapalıda değil (meşgulken sebep yazılır)")
        if ".disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)" not in govde:
            h.append(f"T {ad.split()[1]}: meşgul tuş `disabled` (plain stil yazıyı karartır)")
        if ".allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)" not in govde:
            h.append(f"T {ad.split()[1]}: meşgulken dokunma kesilmiyor")
        if "guard SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik else { return }" not in govde:
            h.append(f"T {ad.split()[1]}: basış hâli denetlemiyor (VoiceOver meşgul tuşu etkinleştirir)")
        if "SKTusHali.mesgulCizgisi" not in govde:
            h.append(f"T {ad.split()[1]}: meşgul kesik çerçeve yok")
    b = k[k.find("struct SKPiyasaBirincilTus"):k.find("struct SKPiyasaIkincilTus")]
    if ".foregroundStyle(hal == .mesgul ? Color.rdlVurgu : Color.rdlVurguUstu)" not in b:
        h.append("T birincil: meşgulken yazı vurgu rengine geçmiyor (soluk zeminde koyu yazı)")
    if ".background(hal == .mesgul ? Color.clear : Color.rdlVurgu, in: kose)" not in b:
        h.append("T birincil: meşgulken dolu zemin kalıyor")
    for p in sorted(UYG.rglob("*.swift")):
        if "acik && !yukleniyor ? 1 : 0.45" in oku(p):
            h.append(f"T {p.relative_to(KOK)}: meşgulü kapalıyla aynı soluklaştıran eski satır")


def _lum(hx: str) -> float:
    def c(v: float) -> float:
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b)


def _karis(ust: str, alt: str, a: float) -> str:
    u = [int(ust[i:i + 2], 16) for i in (0, 2, 4)]
    d = [int(alt[i:i + 2], 16) for i in (0, 2, 4)]
    return "".join(f"{round(x * a + y * (1 - a)):02X}" for x, y in zip(u, d))


def _oran(a: str, b: str) -> float:
    la, lb = sorted((_lum(a), _lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def kontrast(h: list[str]) -> list[str]:
    t = oku(TEMA)
    paletler = re.findall(
        r"case \.(\w+):\s*return SKPalet\(zemin: \"(\w{6})\", kart: \"(\w{6})\", kartOpaklik: ([0-9.]+),.*?vurgu: \"(\w{6})\",.*?vurguUstu: \"(\w{6})\"\)",
        t, re.S)
    if len(paletler) < 8:
        h.append(f"V VAKUM: tema paleti {len(paletler)} (< 8)")
        return []
    ozet = []
    for ad, zemin, kart, op, vurgu, ustu in paletler:
        taban = _karis(kart, zemin, float(op))
        eski = _oran(_karis(ustu, taban, 0.45), _karis(vurgu, taban, 0.45))
        yeni = _oran(vurgu, taban)
        ozet.append(f"{ad} {eski:.1f}→{yeni:.1f}")
        if yeni < 4.5:
            h.append(f"C {ad}: meşgul yazı kontrastı {yeni:.2f}:1 (< 4,5)")
    return ozet


def fikstur(h: list[str]) -> None:
    if not URETEC.is_file() or not FIKSTUR.is_file():
        h.append("V VAKUM: fikstür ya da üretici yok")
        return
    spec = importlib.util.spec_from_file_location("uretec", URETEC)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)  # type: ignore[union-attr]
    if mod.swift() != oku(FIKSTUR):
        h.append("F SKP10GenislikFiksturu.swift üreticinin çıktısı değil (Server fikstürü elle değişmiş ya da kaynak kaydı)")


def kablo(h: list[str]) -> None:
    norm, katman, olcum, kok, test = oku(NORM), oku(KATMAN), oku(OLCUM), oku(KOK_KABUK), oku(TEST)
    if not (norm and katman and olcum and kok and test):
        h.append("V VAKUM: kablo dosyaları okunamadı")
        return
    for kod, cipa, not_ in [
        (norm, "if let o = olcumBoyutu { return o }", "Normalize ölçüm boyutu yalnız DEBUG değil"),
        (katman, "if SKTekSatirOlcumu.acik {", "skTekSatir ölçüm dalı yalnız DEBUG değil"),
        (katman, "enum SKTekSatirOlcumu {", "SKTekSatirOlcumu yalnız DEBUG değil"),
        (kok, "if SKP10GenislikOlcumu.acik { SKP10GenislikOlcumu() }", "kök ölçüm kaplaması yalnız DEBUG değil"),
    ]:
        if not debug_icinde(kod, cipa):
            h.append(f"K {not_}")
    if not olcum.lstrip().startswith("//") or "\n#if DEBUG\n" not in olcum or not olcum.rstrip().endswith("#endif"):
        h.append("K SKP10GenislikOlcumu.swift baştan sona `#if DEBUG` değil")
    vitrin, vtest = oku(VITRIN), oku(VITRIN_TEST)
    if "\n#if DEBUG\n" not in vitrin or not vitrin.rstrip().endswith("#endif"):
        h.append("K SKTusVitrini.swift baştan sona `#if DEBUG` değil")
    if not debug_icinde(kok, "else if SKTusVitrini.acik { SKTusVitrini() }"):
        h.append("K tuş vitrini kaplaması yalnız DEBUG değil")
    if 'tus.vitrini.sonuc' not in vtest or "XCTAssertEqual(" not in vtest:
        h.append("K tuş vitrini testi her yerin karesini iddia etmiyor")
    if 'ProcessInfo.processInfo.arguments.contains("-sk_p10_375")' not in olcum:
        h.append("K ölçüm `-sk_p10_375` argümanına bağlı değil")
    if "ImageRenderer(content:" not in olcum or "Normalize.olcumBoyutu = c.alan" not in olcum:
        h.append("K ölçüm ImageRenderer + 375 pt ölçeğiyle çizmiyor")
    if 'CGSize(width: 375, height: 728)' not in olcum or 'CGSize(width: 375, height: 647)' not in olcum:
        h.append("K ölçüm iki 375 pt cihazını (mini · SE) kapsamıyor")
    if "let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count" not in olcum:
        h.append("K KESİK eşiği sözleşmenin asgari ölçeği değil")
    for cipa, not_ in [('"p10.375.sonuc"', "sonuç etiketi"), ('XCTAssertTrue(ozet.contains("|kesik=0|")', "özet satırında kesik=0 iddiası"),
                       ('let ozet = String(metin.split(separator: "\\n").first ?? "")', "iddia yalnız özet satırına"),
                       ('func testEN() { olc("en") }', "EN"), ('func testTR() { olc("tr") }', "TR")]:
        if cipa not in test:
            h.append(f"K UI testi: {not_} yok")


def main() -> int:
    h: list[str] = []
    tus_hali(h)
    ozet = kontrast(h)
    fikstur(h)
    kablo(h)
    if h:
        print("🔴 sk_p10_375:")
        for x in h:
            print("  " + x)
        return 1
    print(f"✅ sk_p10_375: T 2 tuş tek tablodan (meşgul opak · kesik çerçeve · sebep yalnız kapalı) · C {len(ozet)} palette "
          f"meşgul yazı kontrastı eski→yeni {' · '.join(ozet)} · F fikstür = üretici · K ölçüm yalnız DEBUG + UI testi EN/TR KESIK=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
