#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON ÇAPA TARAMASI (#516) — tools/ altındaki bütün *_mutasyon.py betiklerini KURU kipte tarar.

Hiçbir kaynağa yazmaz, hiçbir nöbet koşmaz: her betiğin yalnız modül düzeyindeki tanımlarını
(import · atama · fonksiyon/sınıf tanımı) çalıştırır — `main()` çağrısı, `sys.exit`, `if __name__`
bloğu atılır — sonra mutant tablolarındaki her (…, <Path>, <çapa str>, <yeni str>, …) demetinde çapanın
hedef dosyada geçip geçmediğine bakar. Çapa düz metin olarak yoksa regex olarak da denenir.

Kardeş araç: `tools/ortak/mutasyon_kuru_kosu.py` mutantı GERÇEKTEN uygular (temiz ağaç ister, ~dakikalar); bu tarama
statik ve salt okurdur (~1 sn), alfanın sık koşusu içindir. «Çözülemedi» betikler (lambda/özel biçim) için o araç koşulur.

⚠ FİLOYA EKLENMEZ (alfa periyodik koşar). Çıktı: betik başına «çapa yok» mutantlar + özet.
   python3 tools/numbers/mutasyon_capa_tarama.py            # yalnız kırıkları yazar
   python3 tools/numbers/mutasyon_capa_tarama.py --ayrinti  # çözülemeyen betikleri de listeler
Çıkış: 0 = hiç «çapa yok» yok · 1 = en az bir «çapa yok».
"""
from __future__ import annotations

import ast
import re
import sys
import time
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ARAC = KOK / "tools"
YASA_KODU = re.compile(r"[A-Z]{1,4}\d{1,3}[a-z]?")
GUVENLI = (ast.Import, ast.ImportFrom, ast.Assign, ast.AnnAssign, ast.FunctionDef, ast.ClassDef)


def _cagrilan_adlar(dugum: ast.AST) -> set[str]:
    adlar = set()
    for d in ast.walk(dugum):
        if isinstance(d, ast.Call):
            f = d.func
            if isinstance(f, ast.Name):
                adlar.add(f.id)
            elif isinstance(f, ast.Attribute):
                adlar.add(f.attr)
    return adlar


def _kuru_modul(yol: Path) -> dict:
    """Yan etkisiz tanımları çalıştırır; tanımlı fonksiyonları ÇAĞIRAN atamaları atar."""
    agac = ast.parse(yol.read_text(encoding="utf-8"), filename=str(yol))
    yerel_fonk = {d.name for d in agac.body if isinstance(d, (ast.FunctionDef, ast.ClassDef))}
    yasak = yerel_fonk | {"exit", "run", "call", "check_output", "Popen", "system", "write_text", "write_bytes"}
    govde = []
    for d in agac.body:
        if not isinstance(d, GUVENLI):
            continue
        if isinstance(d, (ast.Assign, ast.AnnAssign)) and d.value is not None and _cagrilan_adlar(d.value) & yasak:
            continue
        govde.append(d)
    agac.body = govde
    ad_alani = {"__file__": str(yol), "__name__": "mutasyon_capa_tarama_kuru"}
    eski_yol = list(sys.path)
    sys.path.insert(0, str(yol.parent))
    try:
        exec(compile(agac, str(yol), "exec"), ad_alani)
    finally:
        sys.path[:] = eski_yol
    return ad_alani


def _demetler(deger, derinlik=0):
    if derinlik > 4:
        return
    if isinstance(deger, tuple):
        yield deger
        for x in deger:
            if isinstance(x, (list, tuple, dict)):
                yield from _demetler(x, derinlik + 1)
    elif isinstance(deger, list):
        for x in deger:
            yield from _demetler(x, derinlik + 1)
    elif isinstance(deger, dict):
        for x in deger.values():
            yield from _demetler(x, derinlik + 1)


def _dosya_mi(x) -> bool:
    """Path ya da kök-göreli dosya yolu olan str (ör. x403: `TUS = "CryptoHighway/…swift"`)."""
    if isinstance(x, Path):
        return True
    return isinstance(x, str) and "\n" not in x and len(x) < 300 and "/" in x and _var(x, dosya=True)


def _var(x: str, dosya: bool = False) -> bool:
    try:
        return (KOK / x).is_file() if dosya else (KOK / x).exists()
    except (OSError, ValueError):  # çok uzun / geçersiz ad: yol değildir
        return False


def _mutantlar(ad_alani: dict):
    """(ad, dosya, çapa) — demette ilk dosyadan (Path ya da kök-göreli yol) sonraki ilk str çapadır."""
    gorulen = set()
    for isim, deger in ad_alani.items():
        if isim.startswith("__") or not isinstance(deger, (list, tuple, dict)):
            continue
        for d in _demetler(deger):
            yollar = [i for i, x in enumerate(d) if _dosya_mi(x)]
            if not yollar:
                continue
            i = yollar[0]
            # mutant demeti: dosyadan önce bir ad (str) olmalı; lambda/fonksiyon taşıyan demet çözülmez
            adlar = [x for x in d[:i] if isinstance(x, str) and "\n" not in x and not _var(x)]
            if not adlar or any(callable(x) for x in d):  # dosya listesi ya da lambda demeti
                continue
            hedef = d[i] if isinstance(d[i], Path) else KOK / d[i]
            # yasa kodu (ör. ("M1 …", ROZET, "R1", eski, yeni)) çapa değildir
            sonra = [x for x in d[i + 1:] if isinstance(x, str) and not YASA_KODU.fullmatch(x)]
            if len(sonra) < 2:  # çapa + yeni metin yoksa mutant değil (ör. dosya listesi)
                continue
            ad = adlar[0]
            anahtar = (ad, str(hedef), sonra[0])
            if anahtar in gorulen:
                continue
            gorulen.add(anahtar)
            yield ad, hedef, sonra[0]


def _capa_var(metin: str, capa: str) -> bool:
    if capa.startswith("RE:"):  # x403_metin_boyu M47 gibi açık regex çapası
        try:
            return re.search(capa[3:], metin) is not None
        except re.error:
            return False
    if capa in metin:
        return True
    try:
        return re.search(capa, metin, re.M) is not None
    except re.error:
        return False


def main() -> int:
    ayrinti = "--ayrinti" in sys.argv
    t0 = time.monotonic()
    betikler = sorted(ARAC.rglob("*_mutasyon.py"))
    kirik, cozulemeyen, hatali, mutant_say = {}, [], {}, 0
    onbellek: dict[Path, str | None] = {}
    for b in betikler:
        try:
            ad_alani = _kuru_modul(b)
        except Exception as e:  # noqa: BLE001 — betik kendi başına koşar; tarama yalnız raporlar
            hatali[b] = f"{type(e).__name__}: {e}"
            continue
        liste = list(_mutantlar(ad_alani))
        if not liste:
            cozulemeyen.append(b)
            continue
        for ad, dosya, capa in liste:
            mutant_say += 1
            if dosya not in onbellek:
                onbellek[dosya] = dosya.read_text(encoding="utf-8", errors="replace") if dosya.is_file() else None
            metin = onbellek[dosya]
            if metin is None:
                kirik.setdefault(b, []).append(f"{ad}: hedef dosya yok ({dosya.relative_to(KOK) if dosya.is_relative_to(KOK) else dosya})")
            elif not _capa_var(metin, capa):
                kirik.setdefault(b, []).append(f"{ad}: çapa yok ({dosya.name})")
    sure = time.monotonic() - t0
    for b, satirlar in kirik.items():
        print(f"🔴 {b.relative_to(KOK)} — {len(satirlar)} çapa yok")
        for s in satirlar:
            print(f"     · {s}")
    for b, e in hatali.items():
        print(f"⚠ {b.relative_to(KOK)} — kuru yükleme hatası: {e}")
    if ayrinti:
        for b in cozulemeyen:
            print(f"· {b.relative_to(KOK)} — mutant demeti çözülemedi (Path+çapa biçimi değil)")
    toplam_kirik = sum(len(v) for v in kirik.values())
    print(f"── {len(betikler)} betik · {mutant_say} mutant çapası tarandı · {len(kirik)} betikte {toplam_kirik} «çapa yok»"
          f" · {len(cozulemeyen)} betik çözülemedi · {len(hatali)} yükleme hatası · {sure:.1f} sn")
    return 1 if toplam_kirik else 0


# Nöbet keşif deseni bilerek tek parça yazılmaz: bu tarama FİLOYA GİRMEZ (#516; emsal `golge_rol_mutasyon.py`).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
