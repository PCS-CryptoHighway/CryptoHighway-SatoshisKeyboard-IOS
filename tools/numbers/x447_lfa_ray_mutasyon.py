#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x447_lfa_ray_guard.py` (#447, 2026-11-20). Dosya GERÇEKTEN değiştirilir, her koşudan sonra bayt bayt
geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x447_lfa_ray_guard.py"
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
CER = ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(Self.rayHapBoyu))"

MUT = [
    ("M1 #443 esnek hap geri", CER, ".frame(width: normalizeWidth(Self.rayHapGenislik))\n            .frame(minHeight: normalizeWidth(Self.rayHapYuksekligi), maxHeight: .infinity)", "G1"),
    ("M2 sabit 56 (AX1'de taşar)", CER, ".frame(width: normalizeWidth(Self.rayHapGenislik), height: normalizeWidth(56))", "G1"),
    ("M3 rayda fixedSize", "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n",
     "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n        .fixedSize(horizontal: false, vertical: true)\n", "G1"),
    ("M4 L boyu değişir", "static let rayHapYuksekligi: CGFloat = 56", "static let rayHapYuksekligi: CGFloat = 60", "G1"),
    ("M5 daire sınırı yok", "return min(max(rayHapYuksekligi, boy), rayHapGenislik * 0.8)", "return max(rayHapYuksekligi, boy)", "G2"),
    ("M6 L'de de büyür", "guard oran > 1.001 else { return rayHapYuksekligi }", "guard oran > 0 else { return rayHapYuksekligi }", "G2"),
    ("M7 tavan AX1", "static let rayTavani: UIContentSizeCategory = .extraLarge", "static let rayTavani: UIContentSizeCategory = .accessibilityMedium", "O1"),
    ("M8 oran 1'i aşar", "return min(1, tavanli / uygulama)", "return tavanli / uygulama", "O1"),
    ("M9 adlar tavansız", "        .environment(\\.skYaziOlcegi, Self.rayOlcegi)\n", "", "O1"),
    ("M10 alt yazı tavansız", "normalize(rol.punto) * Self.rayOlcegi", "normalize(rol.punto)", "O1"),
    ("M11 alt yazı küçülür", "            .lineLimit(2)\n", "            .lineLimit(2)\n            .minimumScaleFactor(0.85)\n", "A1"),
    ("M12 alt yazı tek satır", "            .lineLimit(2)\n", "            .lineLimit(1)\n", "A1"),
    ("M13 alt yazı sarmaz", "            .lineLimit(2)\n            .fixedSize(horizontal: false, vertical: true)\n", "            .lineLimit(2)\n", "A1"),
    ("M14 ikon yine üstte (büyüyünce)", "? AnyLayout(HStackLayout(spacing: normalizeWidth(4)))", "? AnyLayout(VStackLayout(spacing: normalizeHeight(2)))", "D1"),
    ("M15 bir hap uyarlanmaz", "                Self.rayUstDuzen {\n", "                Group {\n", "D1"),
    ("M16 hap boyu üç satır+ikon", "let boy = max(rayIkonKutusu, satir) + 2 + satir * 2 + 6", "let boy = rayIkonKutusu + 4 + satir * 3 + 4", "D1"),
    ("M17 gösterge kaymaz (yer sabit)", ".offset(x: raySecimSirasi * (w + g))", ".offset(x: 0)", "I1"),
    ("M18 gösterge hap boyunu aşar", "Capsule().fill(raySecimRengi)\n                .frame(width: w, height: h)", "Capsule().fill(raySecimRengi)\n                .frame(width: w * 1.4, height: h)", "I1"),
    ("M19 ray katmanı yok", "        .background(alignment: .leading) { raySecimKatmani }\n", "", "I1"),
    ("M20 kayma animasyonu yok", ".animation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.78)), value: activeActionSlot)", ".transaction { $0.animation = nil }", "K1"),
    ("M21 yer seçimden türemez", "switch activeActionSlot { case .left: return 0; case .center: return 1; case .right: return 2 }", "switch activeActionSlot { case .left: return 1; case .center: return 1; case .right: return 1 }", "K1"),
    ("M22 gölge eski yarıçap", "radius: normalizeWidth(Self.rayGolgeYaricapi), y: 0)", "radius: 8, y: 2)", "S1"),
    ("M23 gölge yarıçapı büyür", "static let rayGolgeYaricapi: CGFloat = 3", "static let rayGolgeYaricapi: CGFloat = 6", "S1"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=120)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = LFA.read_bytes()
    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, eski, yeni, iz in MUT:
            t = LFA.read_text(encoding="utf-8")
            n = t.count(eski)
            if n == 0:
                print(f"✕ {ad}: çıpa yok — sınav bayat")
                sonuc.append(False)
                continue
            LFA.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            LFA.write_bytes(yedek)
            ok = rc != 0 and f"  {iz} ·" in cikti
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if ok else 'KAÇTI'}")
            sonuc.append(ok)
    finally:
        LFA.write_bytes(yedek)
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} #447 LFA RAY MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
