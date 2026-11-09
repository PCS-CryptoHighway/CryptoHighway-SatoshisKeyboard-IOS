#!/usr/bin/env python3
"""x32_ders_bilgi_guard mutasyonu — her mutant geçici kopyada nöbeti KIRMIZI yakmalı (çıkış 1)."""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/sk-bilgi/x32_ders_bilgi_guard.py"
DOSYALAR = ["CryptoHighway/SK/Train/SKDersOynatici.swift", "CryptoHighway/SK/Train/SKDersKarti.swift",
            "CryptoHighway/SK/Bilgi/SKBilgiDugmesi.swift", "CryptoHighway/SK/Bilgi/icerik/train.icerik.json",
            "CryptoHighway/SK/Bilgi/icerik/AYNA.json", "CryptoHighway/SK/Bilgi/icerik-tr/train.icerik.tr.json"]
OYN, KRT, DGM = DOSYALAR[0], DOSYALAR[1], DOSYALAR[2]
EN, AYNA, TR = DOSYALAR[3], DOSYALAR[4], DOSYALAR[5]


def json_mutant(yol: str, f):
    def uygula(td: Path) -> None:
        p = td / yol
        d = json.loads(p.read_text(encoding="utf-8"))
        f(d)
        p.write_text(json.dumps(d, ensure_ascii=False), encoding="utf-8")
    return uygula


def metin_mutant(yol: str, eski: str, yeni: str):
    def uygula(td: Path) -> None:
        p = td / yol
        s = p.read_text(encoding="utf-8")
        if eski not in s:
            raise LookupError("ÇAPA YOK")
        p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return uygula


MUTANTLAR = [
    ("M1 kimlik büyük harf", metin_mutant(OYN, '"train.ders." + id.lowercased()', '"train.ders." + id')),
    ("M2 kart kendi kimliği", metin_mutant(KRT, "SKDersOynatici.bilgiKimligi(kart.id)", '"train.ders.p01"')),
    ("M3 oynatıcı ⓘ'siz", metin_mutant(OYN, "bilgi: Self.bilgiKimligi(ders.id)", "bilgi: nil")),
    ("M4 sayfasız ⓘ çizilir", metin_mutant(DGM, "gorunur && SKBilgiKatalog.sayfa(kimlik) != nil", "gorunur")),
    ("M5 EN P13 yok", json_mutant(EN, lambda d: d["sayfalar"].pop("train.ders.p13"))),
    ("M6 EN P15 nedir boş", json_mutant(EN, lambda d: d["sayfalar"]["train.ders.p15"].update(nedir=" "))),
    ("M7 TR P09 nasil boş", json_mutant(TR, lambda d: d["sayfalar"]["train.ders.p09"].update(nasil=[]))),
    ("M8 TR P11 başlık yok", json_mutant(TR, lambda d: d["sayfalar"]["train.ders.p11"].pop("baslik"))),
    ("M9 TR aynadan düştü", json_mutant(AYNA, lambda d: d["aynaliTr"].pop("train.icerik.tr.json"))),
    ("M10 EN nasil dize değil", json_mutant(EN, lambda d: d["sayfalar"]["train.ders.p10"].update(nasil=[1]))),
    ("M11 EN P18 yok", json_mutant(EN, lambda d: d["sayfalar"].pop("train.ders.p18"))),
    ("M12 TR P16 yok", json_mutant(TR, lambda d: d["sayfalar"].pop("train.ders.p16"))),
    ("M13 TR P18 nasil baytı oynadı (mühür)", json_mutant(TR, lambda d: d["sayfalar"]["train.ders.p18"]["nasil"].__setitem__(4, "değişti"))),
    ("M14 EN P17 başlık baytı oynadı (mühür)", json_mutant(EN, lambda d: d["sayfalar"]["train.ders.p17"].update(baslik="changed"))),
    ("M15 TR P17 dengeler satırı eklendi (mühür)", json_mutant(TR, lambda d: d["sayfalar"]["train.ders.p17"].setdefault("dengeler", []).append("ek"))),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_X32_KOK": str(td)}).returncode


def kopya(td: Path) -> None:
    for d in DOSYALAR:
        (td / d).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, td / d)


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, uygula in MUTANTLAR:
            kopya(td)
            try:
                uygula(td)
            except LookupError:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            r = kos(td)
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
