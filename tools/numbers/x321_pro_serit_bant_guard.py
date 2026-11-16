#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · P2: Pro sekme şeridi saat bandının altına yapışınca üstünden kayan içerik görünmez (TF 2017, 2026-11-16)

Ölçüm (`TF-2017-kanit/x321-kare/p2/once-tr-serit-03.png`, XCUITest: Pro › Geçmiş › kaydır): şerit (Pozisyonlar · Açık
Emirler · Geçmiş) saat bandının altına yapışınca bandın saydamlaşan alt şeridinde (`SKSaatSeridi.dolu` 0,8 → alt %20)
liste satırı («Boyut») ve kart kenarı görünüyordu. Kök: `CryptoView` şeridinin zemini (`DoctrineBarTint`) yalnız şeridin
kendi çerçevesinde. Emsal Ajan K X321 G19 (934ddf5e, LFA yapışkan kartı): yapışıkken zemin alt kenardan ekran tepesine uzar.

  S1 ZEMİN — `CryptoOptions` şeridinde `.background { DoctrineBarTint() }`ın ARDINDAN `.background(alignment: .bottom)`
     içinde `if seritYapisik { DoctrineBarTint().frame(height: max(0, seritOlcu.seritAlt)) }` (dinlenmede uzamaz).
  S2 ÖLÇÜ — şeridin alt kenarı kenar boşluklarından SONRA global `maxY` → `seritOlcu.seritAlt`; listenin üst işareti
     Section içeriğinin İLK çocuğu (0 pt) global `minY` → `seritOlcu.icerikUst`; ikisi de `seritDurumuTazele()` çağırır.
  S3 YAZIM — `@State` yalnız durum değişince (`if y != seritYapisik { seritYapisik = y }`); ölçü kutusu
     `final class ProSeritOlcu` (ObservableObject DEĞİL), `icerikUst` ilk değer `.infinity` (ölçülmeden yapışık sayılmaz).
  S4 KURAL — `seritYapisikMi`: `icerikUst < seritAlt - 1`.
  V1 VAKUM — dosya okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x321_pro_serit_bant_guard.py · Mutasyon: `x321_pro_serit_bant_mutasyon.py` (SK_X321S_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321S_KOK") or Path(__file__).resolve().parents[2])
DOSYA = KOK / "CryptoHighway" / "View" / "Main" / "Terminal" / "CryptoView.swift"


def yorumsuz(t: str) -> str:
    return "\n".join(l.split("//", 1)[0] for l in t.splitlines())


def main() -> int:
    yasa: dict[str, list[str]] = {"S1": [], "S2": [], "S3": [], "S4": [], "V1": []}
    try:
        t = yorumsuz(DOSYA.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x321_pro_serit_bant: V1 okunamadı ({e})")
        return 1
    i = t.find("CryptoOptions(selectedOption: $selectedOption)")
    j = t.find('.coachmarkAnchor("pro.tabs")', i)
    if i < 0 or j < 0:
        yasa["V1"].append("CryptoOptions şerit zinciri (`CryptoOptions(selectedOption:` … `.coachmarkAnchor(\"pro.tabs\")`) bulunamadı")
        z = ""
    else:
        z = t[i:j]
    if z:
        duz = z.find(".background { DoctrineBarTint() }")
        uz = re.search(r"\.background\(alignment: \.bottom\) \{\s*if seritYapisik \{\s*DoctrineBarTint\(\)\s*"
                       r"\.frame\(height: max\(0, seritOlcu\.seritAlt\)\)\s*\}\s*\}", z)
        if duz < 0:
            yasa["S1"].append("şeridin kendi zemini (`.background { DoctrineBarTint() }`) yok")
        if not uz:
            yasa["S1"].append("yapışıkken ekran tepesine uzanan zemin (`.background(alignment: .bottom) { if seritYapisik { DoctrineBarTint().frame(height: max(0, seritOlcu.seritAlt)) } }`) yok")
        elif duz >= 0 and uz.start() < duz:
            yasa["S1"].append("uzanan zemin şeridin zemininden ÖNCE (sıra)")
        alt = z.find(".onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { seritOlcu.seritAlt = $0; seritDurumuTazele() }")
        son_pad = z.rfind(".padding(.bottom")
        if alt < 0:
            yasa["S2"].append("şeridin alt kenarı `seritOlcu.seritAlt`a yazılmıyor")
        elif son_pad < 0 or alt < son_pad:
            yasa["S2"].append("şeridin alt kenarı kenar boşluklarından ÖNCE ölçülüyor (zemin boşluğu kapsamaz)")
    s = t.find("Section {", t.find("LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])"))
    ilk = t[s:s + 400] if s >= 0 else ""
    if not re.match(r"Section \{\s*Color\.clear\.frame\(height: 0\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.minY \} "
                    r"action: \{ seritOlcu\.icerikUst = \$0; seritDurumuTazele\(\) \}", ilk):
        yasa["S2"].append("listenin üst işareti Section içeriğinin ilk çocuğu değil (`Color.clear.frame(height: 0)` → `seritOlcu.icerikUst`)")
    tz = re.search(r"private func seritDurumuTazele\(\) \{(.*?)\n    \}", t, flags=re.S)
    if not tz or "if y != seritYapisik { seritYapisik = y }" not in tz.group(1) or "seritYapisik = " in tz.group(1).replace("if y != seritYapisik { seritYapisik = y }", ""):
        yasa["S3"].append("`seritYapisik` yalnız durum değişince yazılmıyor (her karede yazım)")
    if len(re.findall(r"(?<!var )\bseritYapisik\s*=(?!=)", t)) != 1:
        yasa["S3"].append("`seritYapisik`ın tek yazarı `seritDurumuTazele` değil")
    k = re.search(r"final class ProSeritOlcu \{(.*?)\n\}", t, flags=re.S)
    if not k or "var icerikUst: CGFloat = .infinity" not in k.group(1):
        yasa["S3"].append("ölçü kutusu `final class ProSeritOlcu` (icerikUst = .infinity) değil")
    if re.search(r"class ProSeritOlcu\s*:\s*ObservableObject", t) or "@State private var seritOlcu = ProSeritOlcu()" not in t:
        yasa["S3"].append("ölçü kutusu gövdeyi yeniden kurar (ObservableObject) ya da `@State` kutusu değil")
    if "static func seritYapisikMi(seritAlt: CGFloat, icerikUst: CGFloat) -> Bool { icerikUst < seritAlt - 1 }" not in t:
        yasa["S4"].append("yapışık kuralı `icerikUst < seritAlt - 1` değil")
    kirmizi = {a: v for a, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_pro_serit_bant:")
        for a, v in kirmizi.items():
            for x in v:
                print(f"   {a}  {x}")
        return 1
    print(f"✅ x321_pro_serit_bant: 4 yasa · CryptoView {t.count(chr(10))} satır tarandı · S1 yapışık Pro sekme şeridinin zemini ekran tepesine uzar (saat bandının saydam alt şeridi dolu) · "
          f"S2 alt kenar + liste işareti ölçülür · S3 durum yalnız değişince yazılır (yazar 1) · S4 kural icerikUst < seritAlt − 1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
