#!/usr/bin/env python3
"""X537 EKSEN SAYISI YIĞILMIŞ ETİKETİN ARKASINDAN TAŞMASIN (sk-orkestra #537, #365 elle sürüş 10 · 14 · 67) · mutasyon: x537_eksen_tasma_mutasyon.py

Kök: LWC üst üste binen eksen etiketlerini (R3 · canlı · S2 · LAST ...) yerinden iter; itilen etiket gerçek fiyat çizgisinden
uzaklaşır. X102/X208 gizleme bandı her merkez için yalnız ±`etiketPayi` (18 pt) fiyat karşılığıydı → yığının uçlarında
yuvarlak eksen sayısı (60.800 · 60.400) itilmiş etiketin kenarından taşıyordu.
  S1 YIĞIN GENİŞLİĞİ — `SKEksenJS.gizle` ardışık aralığı bir etiket payından (`etiketPayi` fiyat karşılığı) kısa merkezleri
     yığın sayar; n etiketli yığında oran (1 + (n−1)/2) × tek-etiket oranı. Tek etiketli durumda oran aynen (X102/X208 bayt).
  S2 ÇIPA — `gizle` yığın hesabını kullanır (`yiginBoyu`).
Saf blok `// EKSEN-JS-SAF` swiftc'de derlenir; derlenemezse ⚪ (çıkış 2).
"""
from __future__ import annotations
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X537_KOK") or Path(__file__).resolve().parents[2])
TC = KOK / "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
DEV = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
UYG = KOK / "CryptoHighway"
KAYNAKLAR = [UYG / "SK/Cekirdek/SKSayi.swift", UYG / "SK/Cekirdek/SKSanalDolar.swift",
             UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
BAS, SON = "// EKSEN-JS-SAF:BAS", "// EKSEN-JS-SAF:SON"

MAIN = r'''
import Foundation
func oran(_ m: [Double], c: Double, u: Double) -> Double { SKEksenJS.gizle(merkezler: m, c: c, p2: c - u).oran }
var o: [String: Double] = [:]
// 11-27 ölçümü (kare 10): 5 yığılmış etiket, 1 etiket payı ≈ 83 $.
let m5 = [60703.77, 60661.82, 60612.01, 60540.61, 60489.33]
o["n5"] = oran(m5, c: 60612.01, u: 83) * 60612.01          // fiyat yarıçapı
o["n1"] = oran([60612.01], c: 60612.01, u: 83) * 60612.01
o["n2ayrik"] = oran([60000, 61000], c: 60500, u: 83) * 60500  // yığın değil
o["n3"] = oran([100.0, 100.5, 101.0], c: 100.5, u: 1) * 100.5
print(String(data: try! JSONSerialization.data(withJSONObject: o), encoding: .utf8)!)
'''

def swiftc():
    s = shutil.which("swiftc")
    if s: return s
    p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEV})
    return p.stdout.strip() if p.returncode == 0 else None

def main() -> int:
    t = TC.read_text(encoding="utf-8")
    if t.count(BAS) != 1 or t.count(SON) != 1:
        print(f"⚪ X537: saf blok çıpaları yok"); return 2
    blok = "import Foundation\n" + t[t.index(BAS): t.index(SON)]
    sc = swiftc()
    if not sc:
        print("⚪ X537: swiftc yok"); return 2
    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        (td / "saf.swift").write_text(blok); (td / "main.swift").write_text(MAIN)
        d = subprocess.run([sc, *map(str, KAYNAKLAR), str(td / "saf.swift"), str(td / "main.swift"), "-o", str(td / "p")],
                           capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEV})
        if d.returncode != 0:
            print("⚪ X537: swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]); return 2
        r = subprocess.run([str(td / "p")], capture_output=True, text=True)
    o = json.loads(r.stdout)
    kirik = []
    # n5: yarıçap ≥ (1 + 4/2) × 83 = 249 (kare 10: 60.800 R3 etiketinin 97 $ üstü, 60.400 S2 etiketinin 89 $ altı gizlenmeli)
    if o["n5"] < 3 * 83 - 1: kirik.append(f"S1 5 etiketli yığın yarıçapı {o['n5']:.1f} < 249")
    if abs(o["n1"] - 83) > 1: kirik.append(f"S1 tek etiket yarıçapı {o['n1']:.1f} ≠ 83 (X102 bayt)")
    if abs(o["n2ayrik"] - 83) > 1: kirik.append(f"S1 ayrık iki merkez yığın sayıldı: {o['n2ayrik']:.1f}")
    if o["n3"] < 2 - 0.01: kirik.append(f"S1 3 etiketli yığın yarıçapı {o['n3']:.2f} < 2")
    if "yiginBoyu" not in t: kirik.append("S2 `yiginBoyu` çıpası yok")
    for k in kirik: print("🔴 X537 " + k)
    if kirik: return 1
    print(f"✅ X537 eksen taşma nöbeti: 5 etiketli yığın yarıçapı {o['n5']:.0f} $ (≥ 249) · tek etiket {o['n1']:.0f} $ aynen · 3 etiketli {o['n3']:.2f} · 4 iddia + çıpa")
    return 0

if __name__ == "__main__":
    sys.exit(main())
