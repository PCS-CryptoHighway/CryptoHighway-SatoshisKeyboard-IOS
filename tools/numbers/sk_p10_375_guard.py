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
  O  ÖLÇEK (544 bulgusu, 11-06) — `TEK-SATIR-OLCEK-SAF` swiftc ile derlenip koşar: `minimumScaleFactor` harf
     aralığını küçültmez → gereken ölçek `(yuva − aralık) / harfsiz`; 544 vakası («…START IS LO…» ekranda kesik,
     eski ölçer %80) KESİK çıkar. Ölçer harfsiz genişliği `skOlcumAraliksiz` ile ölçer, `rdlYazi` çarpanı yalnız
     DEBUG'da 0 olabilir. Hesap iOS'ta ~%1 kötümser: `cizimAdayi` (1,0) altındaki yazının KESİK/ÖLÇEKLİ hükmünü
     kendi yuvasında, atadan gelen ortamla yeniden çizim verir (sondan/baştan kesme kipi aynı çizim mi; çizim
     alınamazsa «ölçülemedi» = kesik). Aday: küçülmesi gereken HER yazı (1,0). P10 ölçümü gerçek sebep satırıyla
     ölçeri sınar, UI testi `|kalibre=KSK|` iddia eder (mini/402 kesik, SE sığar — karelerle).
  V  VAKUM — dosya okunamazsa / palet < 8 → ölçülemedi (kırmızı).

Ölçümün kendisi (ImageRenderer, sim) UI testidir: `xcodebuild test -only-testing:CryptoHighwayUITests/P10Genislik375Olcum`.
Mutasyon: `python3 tools/numbers/sk_p10_375_mutasyon.py`.
"""
import importlib.util
import os
import re
import subprocess
import sys
import tempfile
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
YAZI = UYG / "Extensions&Enums/RDLYazi.swift"

OLCEK_PROBE = r"""
@main enum P {
    static var n = 0, d = 0
    static func iddia(_ b: Bool, _ s: String) { n += 1; if !b { d += 1; print("✕ " + s) } }
    static func main() {
        func G(_ d: Double, _ y: Double, _ h: Double, _ s: Double = 0) -> Double { SKTekSatirOlcegi.gereken(dogal: d, yuva: y, harfsiz: h, sonAralik: s) }
        // 544 vakası (sim, mini, yarım punto): doğal 923 · yuva 709 · harfsiz 654 · harf başı 4 — eski yuva/doğal 0,77.
        iddia(G(923, 709, 654, 4) < 0.76, "544 vakası: harf aralığı küçülmez → KESİK (eski hesap %77 ölçekli)")
        iddia(abs(G(923, 709, 654, 4) - (709.0 - 265) / 654) < 1e-9, "gereken = (yuva − (aralık − son aralık)) / harfsiz")
        // Deney (macOS SwiftUI, 0,76'da gerçek sınır 310,7 pt): doğal 380 · harfsiz 280 · harf başı 1,887.
        iddia(G(380, 310.0, 280, 1.887) < 0.76 && G(380, 311.5, 280, 1.887) >= 0.76, "deney sınırı 310,7 pt ±1")
        iddia(G(380, 378.2, 280, 1.887) == 1, "son harf aralığı sığmasa da TAM (deney: ölçeksiz sınır 377,6)")
        iddia(G(400, 320, 400) == 0.8, "aralıksız yazıda eski hesapla aynı (yuva/doğal)")
        iddia(G(400, 400, 290) == 1 && G(300, 400, 200) == 1, "sığan yazı TAM (1)")
        iddia(G(400, 100, 290) == 0, "aralık yuvadan büyük → 0 (hiç sığmaz), eksi değil")
        iddia(G(0, 100, 0) == 1 && G(4, 1, 0, 9) == 1, "boş yazı ölçek istemez")
        iddia(G(400, 390, 290) > 0.76 && G(400, 390, 290) < 1, "az taşan aralıklı yazı ÖLÇEKLİ")
        print("IDDIA \(n) DUSEN \(d)")
        exit(d == 0 ? 0 : 1)
    }
}
"""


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
        ("static let mesgulCizgisi = StrokeStyle(lineWidth: 1, dash: [4, 3])", "meşgul kesik çerçeve"),
        ("static let kapaliCizgisi = StrokeStyle(lineWidth: 1)", "kapalı düz çerçeve (K29)"),
        ("configuration.label.opacity(configuration.isPressed ? 0.75 : 1)", "SKTusStili etiketi olduğu gibi çizer (K29)"),
    ]:
        if cipa not in saf:
            h.append(f"T SKTusHali: {not_} yok")
    for ad in ("struct SKPiyasaBirincilTus: View {", "struct SKPiyasaIkincilTus: View {"):
        i = k.find(ad)
        govde = k[i:k.find("\n}\n", i)] if i >= 0 else ""
        if not govde:
            h.append(f"V {ad} okunamadı")
            continue
        if ".buttonStyle(SKTusStili())" not in govde or ".buttonStyle(.plain)" in govde:
            h.append(f"T {ad.split()[1]}: stil SKTusStili değil (plain devre dışı yazıyı kendiliğinden karartır, K29)")
        if re.search(r"^\s*\.opacity\(", govde, re.M):
            h.append(f"T {ad.split()[1]}: tuş soluklaştırılıyor (kapalı/meşgul görünüşü yalnız renk tablosundan, K29)")
        if "SKTusHali.kapaliCizgisi" not in govde:
            h.append(f"T {ad.split()[1]}: kapalı düz çerçeve yok (K29)")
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
    if ".foregroundStyle(hal == .acik ? Color.rdlVurguUstu : (hal == .mesgul ? Color.rdlVurgu : Color.rdlSoluk))" not in b:
        h.append("T birincil: yazı rengi hâl tablosundan değil (açık vurguÜstü · meşgul vurgu · kapalı soluk)")
    if ".background(hal == .acik ? Color.rdlVurgu : Color.clear, in: kose)" not in b:
        h.append("T birincil: dolu zemin yalnız açık tuşta değil")
    if "if hal == .kapali { kose.stroke(Color.rdlSoluk, style: SKTusHali.kapaliCizgisi) }" not in b:
        h.append("T birincil: kapalı soluk düz çerçeve yok")
    i = k[k.find("struct SKPiyasaIkincilTus"):]
    if ".foregroundStyle(hal == .kapali ? Color.rdlSoluk : renk)" not in i or "kose.stroke(hal == .kapali ? Color.rdlSoluk : renk.opacity(0.8)," not in i:
        h.append("T ikincil: kapalı yazı/çerçeve soluk rolde değil")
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
        r"case \.(\w+):\s*return SKPalet\(zemin: \"(\w{6})\", kart: \"(\w{6})\", kartOpaklik: ([0-9.]+),.*?soluk: \"(\w{6})\", vurgu: \"(\w{6})\",.*?zarar: \"(\w{6})\",.*?vurguUstu: \"(\w{6})\"\)",
        t, re.S)
    if len(paletler) < 8:
        h.append(f"V VAKUM: tema paleti {len(paletler)} (< 8)")
        return []
    ozet = []
    ozet_zarar: list[str] = []
    for ad, zemin, kart, op, soluk, vurgu, zarar, ustu in paletler:
        taban = _karis(kart, zemin, float(op))
        # K32: AÇIK zeminli temada (zemin parlaklığı > 0,5) zarar rengi tuş/metin yazısıdır → zemin VE kart ≥ 4,5:1;
        # renksiz (gri) zarar soluktan belirgin koyu olmalı (parlaklık ≤ 0,7 × soluk) — açık tuş kapalıdan soluk görünemez.
        if _lum(zemin) > 0.5:
            zz, zk = _oran(zarar, zemin), _oran(zarar, taban)
            ozet_zarar.append(f"{ad} zarar {zz:.1f}/{zk:.1f}")
            if min(zz, zk) < 4.5:
                h.append(f"C {ad}: zarar yazısı {min(zz, zk):.2f}:1 (< 4,5, zemin/kart)")
            if zarar[0:2] == zarar[2:4] == zarar[4:6] and _lum(zarar) > 0.7 * _lum(soluk):
                h.append(f"C {ad}: gri zarar soluktan belirgin koyu değil (açık tuş kapalıdan soluk görünür)")
        # Eski kapalı/meşgul: vurguÜstü yazı vurgu zeminde, ikisi %45 kart üstünde (plain'in ek karartması HARİÇ — en iyimser).
        eski = _oran(_karis(ustu, taban, 0.45), _karis(vurgu, taban, 0.45))
        mesgul = _oran(vurgu, taban)
        kapali = _oran(soluk, taban)
        ozet.append(f"{ad} {eski:.1f}→meşgul {mesgul:.1f}/kapalı {kapali:.1f}")
        if mesgul < 4.5:
            h.append(f"C {ad}: meşgul yazı kontrastı {mesgul:.2f}:1 (< 4,5)")
        if kapali < 4.5:
            h.append(f"C {ad}: kapalı yazı kontrastı {kapali:.2f}:1 (< 4,5)")
    return ozet + ozet_zarar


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
    if ".frame(width: w)\n                    .fixedSize(horizontal: false, vertical: true)" not in olcum:
        h.append("K ölçüm parçayı uygulamadaki ScrollView gibi ideal yükseklikte çizmiyor (renderer yüksekliği sıkıştırır → sahte kesik)")
    if 'CGSize(width: 375, height: 728)' not in olcum or 'CGSize(width: 375, height: 647)' not in olcum:
        h.append("K ölçüm iki 375 pt cihazını (mini · SE) kapsamıyor")
    if "let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count" not in olcum:
        h.append("K KESİK eşiği sözleşmenin asgari ölçeği değil")
    for cipa, not_ in [('"p10.375.sonuc"', "sonuç etiketi"), ('XCTAssertTrue(ozet.contains("|kesik=0|")', "özet satırında kesik=0 iddiası"),
                       ('let ozet = String(metin.split(separator: "\\n").first ?? "")', "iddia yalnız özet satırına"),
                       ('func testEN() { olc("en") }', "EN"), ('func testTR() { olc("tr") }', "TR")]:
        if cipa not in test:
            h.append(f"K UI testi: {not_} yok")


def olcek(h: list[str]) -> int:
    katman, yazi, olcum, test = oku(KATMAN), oku(YAZI), oku(OLCUM), oku(TEST)
    m = re.search(r"// TEK-SATIR-OLCEK-SAF:BAS\n(.*?)// TEK-SATIR-OLCEK-SAF:SON", katman, re.S)
    if not m or not yazi:
        h.append("V VAKUM: TEK-SATIR-OLCEK-SAF bloğu / RDLYazi okunamadı")
        return 0
    env = {**os.environ, "DEVELOPER_DIR": os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")}
    with tempfile.TemporaryDirectory() as d:
        saf, pr, ikili = Path(d) / "Saf.swift", Path(d) / "Probe.swift", Path(d) / "p"
        saf.write_text("import Foundation\n" + m.group(1), encoding="utf-8")
        pr.write_text("import Foundation\n" + OLCEK_PROBE, encoding="utf-8")
        r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(saf), str(pr), "-o", str(ikili)],
                           capture_output=True, text=True, env=env, timeout=300)
        if r.returncode != 0:
            h.append("O derlenmedi: " + r.stderr[-200:])
            return 0
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
    mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", k.stdout)
    if k.returncode != 0 or not mm or mm.group(2) != "0":
        h.append("O düştü: " + "; ".join(l.strip() for l in k.stdout.splitlines() if l.startswith("✕"))[:400])
        return 0
    for kod, cipa, not_ in [
        (katman, "return SKTekSatirOlcegi.gereken(dogal: h[0], yuva: h[1], harfsiz: h[2], sonAralik: h[3])",
         "kayıt ölçeği saf hesaptan değil"),
        (katman, "hassas: [dogal, yuva, harfsiz, harfAraligi].map { Int(($0 * 100).rounded()) }", "ölçek yarım puntodan hesaplanıyor (eşikte ±0,75 pt)"),
        (katman, ".backgroundPreferenceValue(SKOlcumHarfAraligiKey.self) { harfAraligi in", "ölçer harf başı aralığı okumuyor"),
        (katman, "for i in k.indices where k[i].hesap < cizimAdayi {", "eşiğe yakın yazı çizimle sınanmıyor"),
        (katman, "static let cizimAdayi = 1.0", "küçülmesi gereken her yazı çizimle sınanmıyor (N2: rolü dışarıdaki yazıda hesap iyimser)"),
        (katman, "case .none: k[i].cizim = true; k[i].olculemedi = true", "çizilemeyen yazı «sığdı» sayılıyor (N1)"),
        (katman, ".truncationMode(kip).environment(\\.self, ortam))", "yeniden çizim atadan gelen ortamı taşımıyor ya da sözleşmeyi eziyor (N2)"),
        (katman, "case .some(true): return min(hesap, taban - 0.001)\n            case .some(false): return max(hesap, taban)",
         "KESİK/ÖLÇEKLİ ayrımını çizim vermiyor"),
        (katman, "guard let kuyruk = ciz(.tail), let bas = ciz(.head) else { return nil }\n        return kuyruk != bas",
         "çizim hükmü iki kesme kipini karşılaştırmıyor / çizim yoksa hüküm veriyor"),
        (yazi, ".preference(key: SKOlcumHarfAraligiKey.self, value: araliksiz ? rol.araliki * olcek : 0)", "rdlYazi harf başı aralığı bildirmiyor"),
        (katman, "ham.environment(\\.skOlcumAraliksiz, true).fixedSize()", "ölçer harfsiz genişliği ölçmüyor"),
        (yazi, ".tracking(rol.araliki * olcek * aralikCarpani)", "rdlYazi aralık çarpanı yok"),
        (yazi, "#else\n    private var aralikCarpani: CGFloat { 1 }\n    #endif", "Release'te aralık çarpanı 1 değil"),
        (olcum, "let kal = SKTekSatirKalibrasyonu.olc(genislik: genislik(.oynatici, cihaz: c.alan.width))\n            kalibre += kal.kesik ? \"K\" : \"S\"", "P10 ölçümü ölçeri sınamıyor"),
        (olcum, '"kalibre=\\(kalibre)"', "özet satırında kalibre yok"),
        (test, 'XCTAssertTrue(ozet.contains("|kalibre=KSK|")', "UI testi ölçer sınamasını iddia etmiyor"),
        (test, 'XCTAssertTrue(ozet.contains("|sebep2=SSS|")', "UI testi bugünkü 2 satırlık kilit sebebini iddia etmiyor"),
        (test, 'XCTAssertTrue(ozet.contains("|kalibreDis=KSK|")', "UI testi rolü dışarıdaki yazının sınamasını iddia etmiyor (N2)"),
        (katman, "cizimKesik(AnyView(SKPiyasaBirincilTus(metin: \"START\", acik: false, sebep: sebep) {}), genislik: w, sarmali: true)",
         "bugünkü kilit sebebi ürünün tuşuyla çizilmiyor"),
    ]:
        if cipa not in kod:
            h.append(f"O {not_}")
    if not debug_icinde(katman, "enum SKTekSatirOlcegi {"):
        h.append("O saf ölçek hesabı Release'e derleniyor (oyuncu yolunda ölü kod, N3)")
    if not debug_icinde(yazi, "@Environment(\\.skOlcumAraliksiz) private var araliksiz"):
        h.append("O aralıksız ölçüm ortamı yalnız DEBUG değil")
    return int(mm.group(1))


def main() -> int:
    h: list[str] = []
    tus_hali(h)
    oi = olcek(h)
    ozet = kontrast(h)
    fikstur(h)
    kablo(h)
    if h:
        print("🔴 sk_p10_375:")
        for x in h:
            print("  " + x)
        return 1
    print(f"✅ sk_p10_375: T 2 tuş tek tablodan (meşgul opak · kesik çerçeve · sebep yalnız kapalı) · C {len(ozet)} palette "
          f"kapalı/meşgul yazı kontrastı eski→yeni {' · '.join(ozet)} · F fikstür = üretici · K ölçüm yalnız DEBUG + UI testi EN/TR KESIK=0 · O swiftc {oi} iddia (harf aralığı küçülmez) + kalibre")
    return 0


if __name__ == "__main__":
    sys.exit(main())
