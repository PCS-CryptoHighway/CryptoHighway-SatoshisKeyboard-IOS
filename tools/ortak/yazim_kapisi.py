#!/usr/bin/env python3
"""
ORTAK YAZIM KAPISI — mandal nöbetleri süitte depoya YAZMAZ (2026-11-01, DÜZELT-dar d1 · orkestra 938ef051)

`nobetler.sh` koşudan önce/sonra ağaç parmak izi alır; değişirse «SÜİT-AĞACI-DEĞİŞTİ» kırmızıdır. Mandal nöbetleri
(sayı düşünce tabanı «kendiliğinden kilitleyen») ilk iyileştirmede ✅ «MANDAL İNDİ» basarken aynı koşu 🔴 veriyordu.
Kural (dört yazıcı + `strings_doctor` emsali): depoya yazım YALNIZ `--yaz` ile. `--ilk-olcum` yalnız HENÜZ OLMAYAN
dosyayı kurar (taban yokken ilk ölçüm); taban varken onu tazeleyemez — d2 (iniş denetimi ikinci tur): bayrak eskiden
kapıyı bütünüyle açıyordu, elle çağrıda `--ilk-olcum` ≡ `--yaz` idi.

    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
    import yazim_kapisi; yazim_kapisi.kur()

`kur()` `--yaz` yoksa `Path.write_text/write_bytes`, `Path.open(w…)` ve `open(…, w/a/x/+)` çağrılarını DEPO İÇİ yollarda yutar (geçici
dizindeki öz-sınavlar ve `.kaynak-onbellek`/`__pycache__` serbest), yutulanları listeler; süreç biterken 🔴
«MANDAL İNEBİLİR · --yaz ile koş» basar ve çıkışı 1 yapar (nöbet ne döndürürse döndürsün).
"""
from __future__ import annotations

import atexit
import builtins
import os
import pathlib
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
SERBEST = (".kaynak-onbellek", "__pycache__", ".nobet-sureleri.txt")
BEKLEYEN: list[str] = []
_kuruldu = False


ILK_OLCUM = "--ilk-olcum" in sys.argv


def _depo_ici(yol) -> bool:
    try:
        p = pathlib.Path(os.fspath(yol)).resolve()
    except (TypeError, ValueError, OSError):
        return False
    if any(s in p.parts or p.name == s for s in SERBEST):
        return False
    if ILK_OLCUM and not p.exists():
        return False  # ilk ölçüm: yalnız olmayan tabanı kurar
    return p == KOK or KOK in p.parents


def _bitir() -> None:
    if not BEKLEYEN:
        return
    betik = os.path.relpath(os.path.abspath(sys.argv[0]), KOK)
    adlar = ", ".join(sorted({os.path.relpath(b, KOK) for b in BEKLEYEN}))
    print(f"🔴 MANDAL İNEBİLİR — salt-okur koşu, {len(BEKLEYEN)} yazım yutuldu ({adlar}) · `python3 {betik} --yaz` ile koş, commit et")
    sys.stdout.flush()
    sys.stderr.flush()
    os._exit(1)


def kur() -> None:
    global _kuruldu
    if _kuruldu or "--yaz" in sys.argv:
        return
    _kuruldu = True
    ozgun_open = builtins.open
    ozgun_wt = pathlib.Path.write_text
    ozgun_wb = pathlib.Path.write_bytes
    ozgun_po = pathlib.Path.open

    def open_(file, mode="r", *a, **k):
        if isinstance(mode, str) and any(c in mode for c in "wax+") and _depo_ici(file):
            BEKLEYEN.append(str(pathlib.Path(os.fspath(file)).resolve()))
            return ozgun_open(os.devnull, "wb" if "b" in mode else "w")
        return ozgun_open(file, mode, *a, **k)

    def write_text(self, data, *a, **k):
        if _depo_ici(self):
            BEKLEYEN.append(str(self.resolve()))
            return len(data)
        return ozgun_wt(self, data, *a, **k)

    def write_bytes(self, data):
        if _depo_ici(self):
            BEKLEYEN.append(str(self.resolve()))
            return len(data)
        return ozgun_wb(self, data)

    def path_open(self, mode="r", *a, **k):
        if isinstance(mode, str) and any(c in mode for c in "wax+") and _depo_ici(self):
            BEKLEYEN.append(str(self.resolve()))
            return ozgun_open(os.devnull, "wb" if "b" in mode else "w")
        return ozgun_po(self, mode, *a, **k)

    builtins.open = open_
    pathlib.Path.open = path_open
    pathlib.Path.write_text = write_text
    pathlib.Path.write_bytes = write_bytes
    atexit.register(_bitir)
