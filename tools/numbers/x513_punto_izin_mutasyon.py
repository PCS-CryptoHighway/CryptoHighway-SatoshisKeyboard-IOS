#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `x513_punto_izin_guard.py` (#513, 2026-11-26). Dosya GERÇEKTEN değiştirilir, her koşudan sonra bayt
bayt geri konur. Koşarken dosya düzenlenmez; alarmla kesilmez.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x513_punto_izin_guard.py"
LFA = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
GAME = KOK / "CryptoHighway/View/Main/Game/LFAGame.swift"
RDL = KOK / "CryptoHighway/Extensions&Enums/RDLYazi.swift"

MUT = [
    ("M1 başka dosyada yeni kullanım", GAME, ".rdlYazi(.eylem)", ".rdlYazi(.eylem, punto: 8)", "P1"),
    ("M2 rayda çıplak sayı", LFA, ".rdlYazi(.eylem, punto: rayBaslikPuntosu)", ".rdlYazi(.eylem, punto: 8)", "P1"),
    ("M3 rayda dördüncü kullanım", LFA, ".rdlYazi(.eylem, punto: rayBaslikPuntosu)",
     ".rdlYazi(.eylem, punto: rayBaslikPuntosu)\n                    .rdlYazi(.eylem, punto: rayBaslikPuntosu)", "P2"),
    ("M4 tanım kaybolur", RDL, "func rdlYazi(_ rol: RDLYaziRolu, punto: CGFloat)", "func rdlYaziP(_ rol: RDLYaziRolu, punto: CGFloat)", "V1"),
    ("M5 başka rolle yeni kullanım", GAME, ".rdlYazi(.eylem)", ".rdlYazi(.rozet, punto: rayBaslikPuntosu)", "P1"),
    ("M6 başka dosyada çok satırlı kaçak", GAME, ".rdlYazi(.eylem)", ".rdlYazi(.eylem,\n                             punto: 7)", "P1"),
    ("M7 rayda çok satırlı çıplak sayı", LFA, ".rdlYazi(.eylem, punto: rayBaslikPuntosu)", ".rdlYazi(\n                        .eylem,\n                        punto: 8\n                    )", "P1"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=120)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {d: d.read_bytes() for d in (LFA, GAME, RDL)}
    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, dosya, eski, yeni, iz in MUT:
            t = dosya.read_text(encoding="utf-8")
            if t.count(eski) == 0:
                print(f"✕ {ad}: çıpa yok — sınav bayat")
                sonuc.append(False)
                continue
            dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            dosya.write_bytes(yedek[dosya])
            ok = rc != 0 and f"  {iz} ·" in cikti
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if ok else 'KAÇTI'}")
            sonuc.append(ok)
    finally:
        for d, b in yedek.items():
            d.write_bytes(b)
    rc, _ = kos()
    tamam = all(sonuc) and rc == 0
    print(f"{'✅' if tamam else '🔴'} #513 PUNTO İZİN MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if tamam else 1


if __name__ == "__main__":
    raise SystemExit(main())
