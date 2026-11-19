"""
X402 «LIVE» DÜĞMESİ NÖBETİ — sk-orkestra #402 (TF 2017; #259 odaklı denetimi 11-20)

Yakınlaştırınca çıkan «LIVE / CANLI» düğmesi `CandleStickGraph`ın sağ üst köşesine basılıyordu; orası Y ekseni bandı
(`AxisMarks(position: .trailing)`) ve en üst söz düğmenin altında kalıyordu (AX1 «62.», L'de de).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  C1 SAF KURAL (swiftc): `SKGrafikEksenIsaretleri.canliDugmeSagPayi` = (grafik eni − çizim alanı eni) + pay;
     ölçü yoksa / bozuksa yalnız pay; çizim alanı grafikten genişse yalnız pay.
  C2 KABLO: düğme `.overlay(alignment: .topTrailing)` içinde, sağ payı bu kuraldan alır
     (`grafikEni: Double(normalizeWidth(360))` = grafiğin kendi `.frame(width:)` eni, `cizimEni: Double(cizimAlaniEni)`);
     eski düz `.padding(8)` yok.
  C3 ÖLÇÜM: çizim alanının eni `chartPlotStyle` içinde ölçülür, ≥ 1 pt kapısıyla, tek yazımla.
  C4 ROL: «LIVE» canlıya dönüş düğmesi tek bileşende (`CandleStickGraph`); Piyasa · Pro · Train aynı bileşeni kullanır.

Mutasyon: `x402_canli_dugme_mutasyon.py` (`SK_X402_KOK` kopya ağaca bakar).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = Path(os.environ.get("SK_X402_KOK", KOK / "CryptoHighway"))
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
DOSYA = {
    "grafik": "Components/CryptoMarket/CandleStickGraph.swift",
    "eksen": "NewComponents/Crypto/SKGrafikEksenIsaretleri.swift",
}

PROBE = r'''
@main struct Probe {
    static var iddia = 0, dusen = 0
    static func bak(_ ad: String, _ k: Bool) { iddia += 1; if !k { dusen += 1; print("✕ " + ad) } }
    static func main() {
        typealias E = SKGrafikEksenIsaretleri
        bak("bant 60 + pay 8 = 68", E.canliDugmeSagPayi(grafikEni: 360, cizimEni: 300) == 68)
        bak("AX1 geniş bant 110 + 8", E.canliDugmeSagPayi(grafikEni: 360, cizimEni: 250) == 118)
        bak("ölçü yok → yalnız pay", E.canliDugmeSagPayi(grafikEni: 360, cizimEni: 0) == 8)
        bak("çizim > grafik → yalnız pay", E.canliDugmeSagPayi(grafikEni: 300, cizimEni: 360) == 8)
        bak("NaN → yalnız pay", E.canliDugmeSagPayi(grafikEni: .nan, cizimEni: 300) == 8)
        bak("bant 0 → yalnız pay", E.canliDugmeSagPayi(grafikEni: 360, cizimEni: 360) == 8)
        bak("pay sabiti 8", E.canliDugmePayi == 8)
        print("IDDIA \(iddia) DUSEN \(dusen)")
    }
}
'''


def yorumsuz(s: str) -> str:
    return "\n".join(re.sub(r"(?<!:)//.*$", "", x) for x in s.splitlines())


def main() -> int:
    k: dict[str, str] = {}
    for ad, rel in DOSYA.items():
        p = UYG / rel
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
        k[ad] = p.read_text(encoding="utf-8")
    kir: list[str] = []
    # C1
    m = re.search(r"    // CANLI-DUGME-YERI:BAS\n(.*?)    // CANLI-DUGME-YERI:SON", k["eksen"], re.S)
    iddia = "—"
    if not m:
        kir.append("C1 `CANLI-DUGME-YERI` bloğu yok")
    else:
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        with tempfile.TemporaryDirectory(prefix="sk-x402-") as d:
            src = Path(d) / "p.swift"
            src.write_text("import Foundation\nenum SKGrafikEksenIsaretleri {\n" + m.group(1) + "}\n" + PROBE, encoding="utf-8")
            out = Path(d) / "p"
            c = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(src), "-o", str(out)],
                               capture_output=True, text=True, env=env, timeout=300)
            if c.returncode != 0:
                kir.append("C1 derlenmedi: " + "; ".join(l for l in c.stderr.splitlines() if "error:" in l)[:300])
            else:
                r = subprocess.run([str(out)], capture_output=True, text=True, timeout=60)
                mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", r.stdout)
                if not mm or mm.group(2) != "0" or int(mm.group(1)) < 7:
                    kir.append("C1 fikstür düştü: " + "; ".join(l for l in r.stdout.splitlines() if l.startswith("✕"))[:300])
                else:
                    iddia = mm.group(1)
    g = yorumsuz(k["grafik"])
    # C2
    i = g.find('Text("LIVE")')
    ov = g.rfind(".overlay(alignment: .topTrailing) {", 0, i) if i >= 0 else -1
    blok = g[ov:g.find(".frame(width: normalizeWidth(360), height: cizimBoyu)", i)] if ov >= 0 else ""
    if not blok or "if !isLiveFollowing {" not in blok:
        kir.append("C2 «LIVE» düğmesi `.overlay(alignment: .topTrailing)` + `if !isLiveFollowing` içinde değil")
    if not re.search(r"\.padding\(\.trailing, CGFloat\(SKGrafikEksenIsaretleri\.canliDugmeSagPayi\(\s*"
                     r"grafikEni: Double\(normalizeWidth\(360\)\), cizimEni: Double\(cizimAlaniEni\)\)\)\)", blok):
        kir.append("C2 düğmenin sağ payı `canliDugmeSagPayi(grafikEni: normalizeWidth(360), cizimEni: cizimAlaniEni)` değil")
    if re.search(r"\.padding\(8\)", blok):
        kir.append("C2 eski düz `.padding(8)` geri geldi (düğme Y ekseni bandına biner)")
    if ".frame(width: normalizeWidth(360), height: cizimBoyu)" not in g:
        kir.append("C2 grafik eni `normalizeWidth(360)` değil — kuralın grafik eni girdisi yeniden eşlenmeli")
    # C3
    if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ w in\s*"
                     r"if abs\(w - cizimAlaniEni\) >= 1 \{ cizimAlaniEni = w \}", g) or g.count("cizimAlaniEni = ") != 1:
        kir.append("C3 çizim alanının eni ölçülmüyor (ya da ≥ 1 pt kapısı yok / birden çok yazım)")
    ps = g.find(".chartPlotStyle { alan in")
    if ps < 0 or g.find("cizimAlaniEni = w", ps) < 0 or g.find("cizimAlaniEni = w", ps) > g.find(".chartBackground", ps):
        kir.append("C3 en ölçümü `chartPlotStyle` içinde değil")
    # C4
    cagri = subprocess.run(["git", "-C", str(KOK), "grep", "-l", 'Text("LIVE")', "--", "CryptoHighway/*.swift"],
                           capture_output=True, text=True).stdout.split()
    if os.environ.get("SK_X402_KOK") is None and cagri != ["CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"]:
        kir.append(f"C4 canlıya dönüş düğmesi tek bileşende değil: {cagri}")
    if kir:
        print(f"🔴 X402 LIVE DÜĞMESİ: {len(kir)} ihlal")
        for x in kir:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ X402 LIVE DÜĞMESİ — Y ekseni bandının solunda · saf kural {iddia} iddia · çizim eni ölçülü · tek bileşen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
