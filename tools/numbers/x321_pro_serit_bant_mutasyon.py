#!/usr/bin/env python3
"""X321 · P2 PRO SEKME ŞERİDİ BANDI — mutasyon koşusu (2026-11-16) · tools/numbers/x321_pro_serit_bant_guard.py

`CryptoView.swift`in GEÇİCİ kopyası bozulur; nöbet `SK_X321S_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x321_pro_serit_bant_guard.py"
YOL = "CryptoHighway/View/Main/Terminal/CryptoView.swift"

MUTANTLAR = [
    ("M1 eski hâl: uzanan zemin yok", "                                .background(alignment: .bottom) {\n                                    if seritYapisik {\n                                        DoctrineBarTint()\n                                            .frame(height: max(0, seritOlcu.seritAlt))\n                                    }\n                                }\n", "", "S1"),
    ("M2 zemin dinlenmede de uzar", "                                    if seritYapisik {\n                                        DoctrineBarTint()", "                                    if true {\n                                        DoctrineBarTint()", "S1"),
    ("M3 zemin şerit boyunda kalır", ".frame(height: max(0, seritOlcu.seritAlt))", ".frame(height: 0)", "S1"),
    ("M4 alt kenar ölçülmez", ".onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { seritOlcu.seritAlt = $0; seritDurumuTazele() }", ".onAppear {}", "S2"),
    ("M5 liste işareti yok", "                            Color.clear.frame(height: 0)\n                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { seritOlcu.icerikUst = $0; seritDurumuTazele() }\n", "", "S2"),
    ("M6 her karede yazım", "if y != seritYapisik { seritYapisik = y }", "seritYapisik = y", "S3"),
    ("M7 kutu ObservableObject", "final class ProSeritOlcu {", "final class ProSeritOlcu: ObservableObject {", "S3"),
    ("M8 ölçülmeden yapışık", "var icerikUst: CGFloat = .infinity", "var icerikUst: CGFloat = 0", "S3"),
    ("M9 kural ters", "{ icerikUst < seritAlt - 1 }", "{ icerikUst > seritAlt - 1 }", "S4"),
    ("KONTROL yorum satırı", "final class ProSeritOlcu {\n", "final class ProSeritOlcu {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321S_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321s-mut-") as d:
        kopya = Path(d)
        hedef = kopya / YOL
        hedef.parent.mkdir(parents=True)
        shutil.copy2(KOK / YOL, hedef)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        t = hedef.read_text(encoding="utf-8")
        for ad, eski, yeni, beklenen in MUTANTLAR:
            if eski not in t:
                print(f"🔴 {ad}: çapa yok")
                continue
            hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            hedef.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
