"""
X361 ÖĞRETMEN SÖZÜ + SEÇİM ROZETİ NÖBETİ — KARAR 171 (sk-orkestra #361, P06 kapanışının N1/N2 notları)

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 PİLOT TABLOSU: `SKOgretmenSozu` ders kümeleri pilotlardan türer (`icerik/pilotlar/P*.html`):
     `id="cumle2"` taşıyan pilot → `ayriKutuDersleri`; `class="soluk" data-f="k5-c2"` → `solukIkinciDersleri`;
     öteki pilotlar ikisinde de yok (tek kutu). Pilot okunamazsa ÖLÇÜLEMEDİ (2).
  S2 SAF KURAL (swiftc + fikstür): tek kutu → bütün satırlar TEK kutuda paragraf; ayrı → satır başına kutu;
     soluk → ilk satır + kalanların hepsi soluk (hiçbir satır düşmez); boş → kutu yok; bilinmeyen ders tek kutu.
  S3 KABLO: `SKOgretmenCumlesi` satırı kutuya `SKOgretmenSozu.kutular` ile çevirir ve TEK `SKKarakterSatiri(`
     çağrısıyla çizer (satır başına kutu yok); biçim `@Environment(\\.skOgretmenSozBicimi)`; karne biçimi
     `ders.kart.id`'den verir.
  S4 PARAGRAF: `SKKarakterSatiri.paragraflar` aynı kutuda, aralık `paragrafAraligi` = pilot `.karakter p` alt
     boşluğu (P06 pilotundan okunur); `ikinci` soluk satırı (P03 bekleyen) aynen.
  S5 ROZET (N2): `SKIkiPlanTablosu`'nun iki seçim rozeti `.rdlAmber` (KARAR 145: oyuncunun seçimi amber;
     cyan kâr/veri rolü). Etiket rolündeki «YOUR PICK» metinleri bu yasanın dışında.

Mutasyon: `x361_ogretmen_sozu_mutasyon.py` (`SK_X361_KOK` kopya ağaca bakar).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = Path(os.environ.get("SK_X361_KOK", KOK / "CryptoHighway"))
PILOT = Path(os.environ.get("SK_X361_PILOT", KOK.parent / "icerik" / "pilotlar"))
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
DOSYA = {
    "satir": "SK/Bilesen/SKKarakterSatiri.swift",
    "karne": "SK/Train/SKKarne.swift",
    "p06": "SK/Train/SKP06Parcalari.swift",
}


def yorumsuz(s: str) -> str:
    return "\n".join(re.sub(r"(?<!:)//.*$", "", x) for x in s.splitlines())


def blok(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[i:k + 1]
    return ""


def kume(s: str, ad: str) -> set[str] | None:
    m = re.search(rf"static let {ad}: Set<String> = \[([^\]]*)\]", s)
    return set(re.findall(r'"(P\d+)"', m.group(1))) if m else None


PROBE = r'''
@main struct Probe {
    static var iddia = 0, dusen = 0
    static func bak(_ ad: String, _ k: Bool) { iddia += 1; if !k { dusen += 1; print("✕ " + ad) } }
    static func main() {
        let on2 = (1...12).map { "c\($0)" }
        let t = SKOgretmenSozu.kutular(on2, bicim: .tekKutu)
        bak("tek kutu: 12 satır → 1 kutu", t.count == 1)
        bak("tek kutu: ilk satır metin, 11 paragraf", t.first?.metin == "c1" && t.first?.paragraflar == Array(on2.dropFirst()))
        bak("tek kutu: soluk yok", t.first?.soluk == nil)
        let a = SKOgretmenSozu.kutular(["a", "b"], bicim: .ayriKutular)
        bak("ayrı: 2 satır → 2 kutu, paragrafsız", a.map(\.metin) == ["a", "b"] && a.allSatisfy { $0.paragraflar.isEmpty && $0.soluk == nil })
        let s = SKOgretmenSozu.kutular(["a", "b", "c"], bicim: .tekKutuSolukIkinci)
        bak("soluk: 1 kutu, kalan HEPSİ soluk", s.count == 1 && s[0].metin == "a" && s[0].soluk == "b\nc" && s[0].paragraflar.isEmpty)
        bak("soluk: tek satırda soluk yok", SKOgretmenSozu.kutular(["a"], bicim: .tekKutuSolukIkinci).first?.soluk == nil)
        bak("boş → kutu yok", SKOgretmenSozu.kutular([], bicim: .tekKutu).isEmpty && SKOgretmenSozu.kutular([], bicim: .ayriKutular).isEmpty)
        bak("P06 · P14 tek kutu", SKOgretmenSozu.bicim(dersId: "P06") == .tekKutu && SKOgretmenSozu.bicim(dersId: "P14") == .tekKutu)
        bak("P01 ayrı", SKOgretmenSozu.bicim(dersId: "P01") == .ayriKutular)
        bak("P03 soluk", SKOgretmenSozu.bicim(dersId: "P03") == .tekKutuSolukIkinci)
        bak("bilinmeyen ders tek kutu", SKOgretmenSozu.bicim(dersId: "P99") == .tekKutu)
        print("IDDIA \(iddia) DUSEN \(dusen)")
    }
}
'''


def main() -> int:
    k: dict[str, str] = {}
    for ad, rel in DOSYA.items():
        p = UYG / rel
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
        k[ad] = yorumsuz(p.read_text(encoding="utf-8"))
    pilotlar = sorted(PILOT.glob("P*.html"))
    if len(pilotlar) < 18:
        print(f"🔴 ÖLÇÜLEMEDİ: pilot klasörü {PILOT} ({len(pilotlar)} < 18)")
        return 2
    kir: list[str] = []
    # S1
    ayri, soluk = set(), set()
    for f in pilotlar:
        h = f.read_text(encoding="utf-8")
        d = f.name.split("-")[0]
        if 'id="cumle2"' in h:
            ayri.add(d)
        if 'class="soluk" data-f="k5-c2"' in h:
            soluk.add(d)
    if ayri & soluk:
        kir.append(f"S1 pilot çelişkisi: hem iki söz hem soluk {sorted(ayri & soluk)}")
    sa, ss = kume(k["satir"], "ayriKutuDersleri"), kume(k["satir"], "solukIkinciDersleri")
    if sa != ayri:
        kir.append(f"S1 ayrı kutu dersleri {sorted(sa or [])} ≠ pilot {sorted(ayri)}")
    if ss != soluk:
        kir.append(f"S1 soluk ikinci dersleri {sorted(ss or [])} ≠ pilot {sorted(soluk)}")
    # S2
    soz = blok(k["satir"], "enum SKOgretmenSozu {")
    iddia = "—"
    if not soz:
        kir.append("S2 `enum SKOgretmenSozu` yok")
    else:
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        with tempfile.TemporaryDirectory(prefix="sk-x361-") as d:
            src = Path(d) / "p.swift"
            src.write_text("import Foundation\n" + soz + "\n" + PROBE, encoding="utf-8")
            out = Path(d) / "p"
            c = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(src), "-o", str(out)],
                               capture_output=True, text=True, env=env, timeout=300)
            if c.returncode != 0:
                kir.append("S2 derlenmedi: " + "; ".join(l for l in c.stderr.splitlines() if "error:" in l)[:300])
            else:
                r = subprocess.run([str(out)], capture_output=True, text=True, timeout=60)
                m = re.search(r"IDDIA (\d+) DUSEN (\d+)", r.stdout)
                if not m or m.group(2) != "0" or int(m.group(1)) < 11:
                    kir.append("S2 fikstür düştü: " + "; ".join(l for l in r.stdout.splitlines() if l.startswith("✕"))[:300])
                else:
                    iddia = m.group(1)
    # S3
    og = blok(k["karne"], "struct SKOgretmenCumlesi: View {")
    if "@Environment(\\.skOgretmenSozBicimi) private var bicim" not in og:
        kir.append("S3 `SKOgretmenCumlesi` biçimi environment'tan okumuyor")
    if "ForEach(Array(SKOgretmenSozu.kutular(metinler, bicim: bicim).enumerated()), id: \\.offset) { _, k in" not in og \
            or og.count("SKKarakterSatiri(") != 1 \
            or "SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)" not in og:
        kir.append("S3 `SKOgretmenCumlesi` kutuları `SKOgretmenSozu.kutular` + tek `SKKarakterSatiri(` ile çizmiyor")
    if re.search(r"ForEach\(Array\(metinler\.enumerated\(\)\)", og):
        kir.append("S3 satır başına kutu döngüsü geri geldi")
    if not re.search(r"seferAcik: sefer\.durum == \.acik\)\)\s*\n\s*\.environment\(\\\.skOgretmenSozBicimi, SKOgretmenSozu\.bicim\(dersId: ders\.kart\.id\)\)", k["karne"]):
        kir.append("S3 karne biçimi `ders.kart.id`'den vermiyor")
    # S4
    gor = blok(k["satir"], "struct SKKarakterSatiri: View {")
    css = re.search(r"\.karakter p\{margin:0 0 (\d+)px\}", (PILOT / "P06-Y012-zamana-yayma.html").read_text(encoding="utf-8")
                    if (PILOT / "P06-Y012-zamana-yayma.html").is_file() else "")
    ara = re.search(r"static let paragrafAraligi: CGFloat = (\d+)", gor)
    if not css:
        kir.append("S4 pilot `.karakter p` kuralı okunamadı")
    elif not ara or ara.group(1) != css.group(1):
        kir.append(f"S4 paragrafAraligi {ara.group(1) if ara else '—'} ≠ pilot {css.group(1)}")
    if "var paragraflar: [String] = []" not in gor or \
            "ForEach(Array(paragraflar.enumerated()), id: \\.offset) { _, p in" not in gor or \
            "Text(verbatim: p).padding(.top, normalizeHeight(Self.paragrafAraligi))" not in gor:
        kir.append("S4 paragraflar aynı kutuda çizilmiyor")
    if "var ikinci: String? = nil" not in gor or "Text(verbatim: ikinci).foregroundStyle(Color.rdlSoluk)" not in gor:
        kir.append("S4 `ikinci` soluk satırı bozuldu (P03 bekleyen)")
    # S5
    tablo = k["p06"]
    if 'SKRozet(metin: AppLocale.t("sk.train.ikiplan.secimin", value: "YOUR PICK"), renk: .rdlAmber)' not in tablo:
        kir.append("S5 P06 YOUR PICK rozeti amber değil")
    if "SKRozet(metin: rozet, renk: .rdlAmber)" not in tablo:
        kir.append("S5 P14 PICK rozeti amber değil")
    if re.search(r"SKRozet\([^\n]*renk: \.rdlVurgu", tablo):
        kir.append("S5 iki plan tablosunda vurgu (cyan) renkli rozet kaldı")
    if kir:
        print(f"🔴 X361 ÖĞRETMEN SÖZÜ: {len(kir)} ihlal")
        for x in kir:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ X361 ÖĞRETMEN SÖZÜ — pilot: ayrı {sorted(ayri)} · soluk {sorted(soluk)} · saf kural {iddia} iddia · "
          f"tek SKKarakterSatiri · paragraf {css.group(1)} pt · seçim rozeti amber ×2")
    return 0


if __name__ == "__main__":
    sys.exit(main())
