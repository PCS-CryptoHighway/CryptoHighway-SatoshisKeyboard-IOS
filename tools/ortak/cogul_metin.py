#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ÇOĞUL GİRİŞİN DÜZ METNİ — `.stringsdict` → {anahtar: metin} (iOS Blok 156).

Sayı + çoğul ad taşıyan şablonlar `.strings`ten `<tablo>.stringsdict`e
taşındı (`tools/i18n/en_cogul_guard.py`). Metni `.strings`ten okuyan nöbetler
o anahtarları "tabloda yok" sanıyordu. Bu okuyucu her girişin biçim anahtarını
(`%2$#@c@`) değişkenin `other` biçimiyle açar ve `.strings` satırının yerini
tutan düz metni verir: EN "%1$d of %2$d chains", TR "%2$d zincirin %1$d'i".
Uygulamadaki karşılığı `AppLocale.duzSablon`dur (TR sayı eki aynı metni görür).

Kullanım: `tablo.update(cogul_metinleri(strings_yolu))` — yol `.strings`
dosyasıdır; aynı adlı `.stringsdict` yoksa boş sözlük döner.
"""
import plistlib
import re
from pathlib import Path

JETON = re.compile(r"%(\d+\$)?#@(\w+)@")


def cogul_metinleri(strings_yolu) -> dict:
    yol = Path(strings_yolu).with_suffix(".stringsdict")
    if not yol.is_file():
        return {}
    with open(yol, "rb") as f:
        sozluk = plistlib.load(f)
    metinler = {}
    for anahtar, giris in sozluk.items():
        if not isinstance(giris, dict):
            continue
        bicim = giris.get("NSStringLocalizedFormatKey", "")
        metinler[anahtar] = JETON.sub(lambda m: _ac(m, giris), bicim)
    return metinler


INDISSIZ = re.compile(r"%%|%(?!\d+\$)")


def _ac(m, giris) -> str:
    """Jetonu `other` biçimiyle açar. Varyanttaki indissiz belirteç (`%d`)
    jetonun argümanıdır: jeton `%2$#@c@` ise `%d` → `%2$d` (Foundation böyle
    okur; düz metinde indissiz kalsa 1. argüman sanılırdı)."""
    diger = (giris.get(m.group(2)) or {}).get("other")
    if diger is None:
        return m.group(0)
    if not m.group(1):
        return diger
    return INDISSIZ.sub(lambda x: x.group(0) if x.group(0) == "%%" else "%" + m.group(1), diger)
