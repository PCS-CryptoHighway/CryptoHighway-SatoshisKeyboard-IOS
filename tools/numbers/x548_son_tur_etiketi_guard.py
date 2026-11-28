#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #548: P05 karnesinin üst bloğu «son tur» etiketi taşır (2026-11-28)

═══ BULGU ══════════════════════════════════════════════════════════════════
  Karnede üstte son turun neti «NET SONUÇ +$6,20», altta girişler toplamı «NET −$23,44»; üst blokta «son tur» yoktu.
  Reader 2026-11-28 «Hepsi olur»: EN `LAST ROUND · NET RESULT` · TR `SON TUR · NET SONUÇ` (bayt bayt).

═══ YASALAR ════════════════════════════════════════════════════════════════
  M  METİN — `sk.train.etiket.sonTurNet` EN/TR baytları yukarıdaki gibi.
  U  ÜST BLOK — `SKTurSonucu` NET satırı `sk.train.etiket.sonTurNet` okur (`sk.train.etiket.net` DEĞİL).
  S  SEFER — sefer satırı (`seferEtiketi`) `sk.train.etiket.net`i okumaya devam eder (iki net ayrık etiketli).
  V  VAKUM — dosya okunamaz / gövde bulunamaz = 🔴.

Koşum: python3 tools/numbers/x548_son_tur_etiketi_guard.py (SK_X548_KOK=<kopya> ile başka köke).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X548_KOK") or Path(__file__).resolve().parents[2])
KARNE = KOK / "CryptoHighway/SK/Train/SKKarne.swift"
STR = KOK / "CryptoHighway/Localization/{}.lproj/Localizable.strings"
YASALAR = ["M", "U", "S", "V"]


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return None


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in YASALAR}
    for dil, bek in (("en", "LAST ROUND · NET RESULT"), ("tr", "SON TUR · NET SONUÇ")):
        try:
            s = Path(str(STR).format(dil)).read_text(encoding="utf-8")
        except OSError:
            y["V"].append(f"{dil} Localizable okunamadı")
            continue
        m = re.findall(r'^"sk\.train\.etiket\.sonTurNet" = "([^"]*)";$', s, re.M)
        if m != [bek]:
            y["M"].append(f"{dil}: sonTurNet {m!r}, beklenen {bek!r}")
    try:
        k = yorumsuz(KARNE.read_text(encoding="utf-8"))
    except OSError:
        y["V"].append("SKKarne.swift okunamadı")
        k = ""
    tur = govde(k, "struct SKTurSonucu: View")
    if tur is None:
        y["V"].append("`SKTurSonucu` gövdesi yok")
        tur = ""
    if 'AppLocale.t("sk.train.etiket.sonTurNet", value: "LAST ROUND · NET RESULT")' not in tur:
        y["U"].append("SKTurSonucu NET satırı `sk.train.etiket.sonTurNet` okumuyor")
    if '"sk.train.etiket.net"' in tur:
        y["U"].append("SKTurSonucu hâlâ `sk.train.etiket.net` okuyor")
    if 'sefer + " · " + AppLocale.t("sk.train.etiket.net", value: "NET RESULT")' not in k:
        y["S"].append("sefer satırı `sk.train.etiket.net`i okumuyor")
    kirmizi = {a: v for a, v in y.items() if v}
    for a, v in kirmizi.items():
        for x in v:
            print(f"🔴 {a}: {x}")
    print(("🔴" if kirmizi else "🟢") + f" x548 son tur etiketi: {len(YASALAR) - len(kirmizi)}/{len(YASALAR)} yasa yeşil")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
