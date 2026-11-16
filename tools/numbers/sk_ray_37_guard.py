#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""sk_ray_37_guard — X124-i (X114-Ö1 KARARI): SK ray satırının GÖRÜNEN boyu M0'daki gibi 37 pt, ÖLÇEKSİZ.

Karar notu `X114-O1-RAY-NOTU-2026-11-10.md` (orkestra kabulü): M0 ray satırı 37 (36 + 1 çizgi); iOS 28 (SE 23,
`normalize` ile küçülüyordu), RN 45 dp. İki platform tek adlı sabitten 37 okur, dokunma alanı 44 kalır (X97).
Dayanak (KARAR 16): AI Automation L203 «Booking CRM Planning» [00:03:39] tek marka rehberi · L258 ortak parça tek kaynak.

  Y1  `RDLOlcu.rayYuksekligi` 37 (sabit, `static let`, ölçeksiz).
  Y2  `SKRaySatiri.satirBoyu` = `RDLOlcu.rayYuksekligi`; satırın kendisi `.frame(height: Self.satirBoyu)`.
  Y3  `SKRaySatiri.swift` kodunda `normalize(` / `normalizeHeight(` YOK (yatay `normalizeWidth` serbest) — SE'de küçülmez.
  Y4  Dokunma 44 korunur: pil seçeneği ve çip `hedefSekli` taşır (2), hedef = `RDLOlcu.dokunmaTabani + cubukTasmasi`.
  Y5  Üst çubuğun boyu tek yerde: `SKUstBar.cubukBoyu`; ray onu okur (kendi sayısı yok).
  Y6  Rayın getirdiği kaymanın bedeli (orkestra 11-10: SE Pro'da «REALIZE ALL» kapsülün ardına düştü):
      Pro grafik boyu SK kabuğunda da kısalır. `proGrafikYuksekligi` SK'yi dışlamaz (`!skKabukIcinde` yok),
      SK hedefi `x60AksiyonAlt` (`aksiyonPaneli`nden ölçülür), sınırı `SKAltNavigator.ortuPayi`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
OLCU = KOK / "CryptoHighway/Extensions&Enums/RDLOlcu.swift"
RAY = KOK / "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
BAR = KOK / "CryptoHighway/SK/Kabuk/SKUstBar.swift"
PRO = KOK / "CryptoHighway/View/Main/Terminal/CryptoView.swift"


def kod(p: Path) -> str:
    """Yorumları atar (satır sonu `//` ve `///`); dize içindeki `//` bu dosyalarda yok."""
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def main() -> int:
    eksik = [p.name for p in (OLCU, RAY, BAR, PRO) if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    o, r, b, pr = kod(OLCU), kod(RAY), kod(BAR), kod(PRO)
    h: list[str] = []
    m = re.search(r"static let rayYuksekligi: CGFloat = (\d+(?:\.\d+)?)\b", o)
    if not m:
        h.append("Y1 `RDLOlcu.rayYuksekligi` yok ya da `static let` sabit değil")
    elif float(m.group(1)) != 37:
        h.append(f"Y1 ray yüksekliği {m.group(1)} ≠ 37 (M0, X114-Ö1)")
    if not re.search(r"satirBoyu: CGFloat \{ RDLOlcu\.rayYuksekligi \}", r):
        h.append("Y2 `satirBoyu` `RDLOlcu.rayYuksekligi`ten okunmuyor")
    # X321 Y4: satır iki parça — sabit pil bloğu + kayan çipler; ikisi de aynı boyda (2 çerçeve).
    if len(re.findall(r"\.frame\(height: Self\.satirBoyu\)", r)) != 2:
        h.append("Y2 ray satırı (pil bloğu + çip yığını) `.frame(height: Self.satirBoyu)` taşımıyor (2 bekleniyor)")
    olcekli = re.findall(r"\bnormalize(?:Height)?\(", r)
    if olcekli:
        h.append(f"Y3 SKRaySatiri'de {len(olcekli)} ölçekli çağrı (`normalize(`/`normalizeHeight(`) — ray ölçeksiz olmalı")
    if r.count(".contentShape(Self.hedefSekli)") != 2:
        h.append(f"Y4 `hedefSekli` {r.count('.contentShape(Self.hedefSekli)')} yerde (2 bekleniyor: pil + çip)")
    if not re.search(r"hedefBoyu: CGFloat \{ RDLOlcu\.dokunmaTabani \+ cubukTasmasi \}", r):
        h.append("Y4 dokunma hedefi 44 tabanından değil")
    if not re.search(r"static var cubukBoyu: CGFloat", b):
        h.append("Y5 `SKUstBar.cubukBoyu` yok")
    if not re.search(r"SKUstBar\.cubukBoyu", r):
        h.append("Y5 ray üst çubuk boyunu `SKUstBar.cubukBoyu`dan okumuyor")
    g = re.search(r"private var proGrafikYuksekligi: CGFloat \{(.*?)\n    \}", pr, re.S)
    if not g:
        h.append("Y6 `proGrafikYuksekligi` gövdesi bulunamadı")
    else:
        gv = g.group(1)
        if "!skKabukIcinde" in gv:
            h.append("Y6 Pro grafik boyu SK kabuğunu dışlıyor (`!skKabukIcinde`) — SE'de ACTION kapsülün ardına düşer")
        if not re.search(r"skKabukIcinde \? x60AksiyonAlt", gv):
            h.append("Y6 SK hedefi `x60AksiyonAlt` değil")
        if not re.search(r"SKAltNavigator\.altGuvenliAlan - SKAltNavigator\.ortuPayi", gv):
            h.append("Y6 SK sınırı `SKAltNavigator.ortuPayi`ten değil")
    if not re.search(r"aksiyonPaneli\s*\n(?:\s*\n)*\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.maxY \} action: \{ y in\s*\n\s*guard x60Dinlenmede else \{ return \}\s*\n\s*x60AksiyonAlt = y", pr):
        h.append("Y6 `aksiyonPaneli` alt kenarı (`x60AksiyonAlt`) dinlenmede ölçülmüyor")
    if h:
        print(f"🔴 sk_ray_37_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ sk_ray_37_guard — ray satırı {m.group(1)} pt (RDLOlcu.rayYuksekligi) · ölçekli dikey çağrı {len(olcekli)} · "
          f"dokunma şekli {r.count('.contentShape(Self.hedefSekli)')} (44 tabanı) · çubuk boyu tek kaynak · Pro SK kapsül sınırı · 6 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
