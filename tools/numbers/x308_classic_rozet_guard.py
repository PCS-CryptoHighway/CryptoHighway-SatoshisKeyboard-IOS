#!/usr/bin/env python3
"""X308 CLASSIC ROZET NÖBETİ — TF 2017 son doğrulama (2026-11-15)

Kanıt: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR.md` satır 126 (Pro Classic işlemi Fun ›
İŞLEM KAYDI'nda «FUN» etiketli). Kök: Server tek defterde (h.30) Classic satırı için
`mode: "classic"` yollar (`Server src/features/sk-terminal/terminal.service.ts` `modAdi`);
`SKModRozeti.ad` tanımadığı ham değeri `varsayilan` (.fun) moduna düşürüyordu.

  M · `SKModRozeti.ad(_ ham:)` tek girdili: `SKMod(rawValue:)` tanınırsa kendi adı (R5 sabit
      büyütme `buyukHarf(.kod)`), `classic` → var olan `sk.kabuk.classic` (yeni söz yok),
      başka her ham değer «—» (plan § 0.3 yeni ham değer kuralı, KARAR 149). Varsayılan moda
      düşüş (`varsayilan`, `?? `) yok.
  C · Çağıranlar (işlem kaydı + açık pozisyon kartı) aynı tek girdili fonksiyonu çağırır;
      `varsayilan:` argümanı hiçbir yerde kalmaz.
  S · `sk.kabuk.classic` EN ve TR'de «CLASSIC»; rozet sözü elle yazılmaz (anahtar).
  K · `SKMod` vakaları yalnız `fun` · `ranked` (kapsam: yalnız rozet metni).
  V · Vakum: dosyalar okunur; bakamadım ≠ ihlal yok (çıkış 2).

`SK_X308_KOK=<kök>` ile depo başka kökten okunur.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X308_KOK") or Path(__file__).resolve().parents[2])
SK = KOK / "CryptoHighway/SK"
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
GECMIS = SK / "Terminal/SKIslemGecmisi.swift"
MERDIVEN = SK / "Cekirdek/SKKlavyeMerdiveni.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def main() -> int:
    eksik = [p for p in (POZ, GECMIS, MERDIVEN, EN, TR) if not p.is_file()]
    if eksik:
        print("⚪ V · okunamadı: " + ", ".join(str(p) for p in eksik))
        return 2
    ihlal: list[str] = []
    poz = yorumsuz(POZ.read_text(encoding="utf-8"))
    rozet = govde(poz, "enum SKModRozeti")
    if not rozet:
        print("⚪ V · `enum SKModRozeti` bulunamadı")
        return 2

    # M
    if not re.search(r"static func ad\(_ ham: String\) -> String", rozet):
        ihlal.append("M · `ad(_ ham: String) -> String` tek girdili değil")
    if "varsayilan" in rozet or "??" in rozet:
        ihlal.append("M · tanınmayan ham değer varsayılan moda düşüyor (`varsayilan` / `??`)")
    if not re.search(r"if let m = SKMod\(rawValue: ham\) \{ return m\.tusAdi\.buyukHarf\(\.kod\) \}", rozet):
        ihlal.append("M · tanınan mod kendi adını R5 sabit büyütmeyle döndürmüyor")
    if not re.search(r'if ham == "classic" \{ return AppLocale\.t\("sk\.kabuk\.classic"\) \}', rozet):
        ihlal.append("M · `classic` → `sk.kabuk.classic` dalı yok")
    sonlar = re.findall(r"return ([^\n]+)\n\s*\}\s*\}\s*$", rozet)
    if sonlar != ['"—"']:
        ihlal.append("M · tanınmayan ham değer «—» dönmüyor (son dönüş %r)" % (sonlar,))
    if '"CLASSIC"' in rozet or '"FUN"' in rozet:
        ihlal.append("M · rozet sözü elle yazılmış (anahtar yerine)")

    # C
    cagri = 0
    for yol in sorted(SK.rglob("*.swift")):
        t = yorumsuz(yol.read_text(encoding="utf-8"))
        for m in re.finditer(r"SKModRozeti\.ad\(([^()\n]*(?:\([^()\n]*\)[^()\n]*)*)\)", t):
            cagri += 1
            if "varsayilan" in m.group(1) or "," in m.group(1):
                ihlal.append("C · %s: `SKModRozeti.ad(%s)` tek girdili değil" % (yol.relative_to(KOK), m.group(1)))
    gecmis = yorumsuz(GECMIS.read_text(encoding="utf-8"))
    if "SKModRozeti.ad(kayit.mode)" not in gecmis:
        ihlal.append("C · işlem kaydı rozeti `SKModRozeti.ad(kayit.mode)` değil")
    if "SKModRozeti.ad(pozisyon.mode)" not in poz:
        ihlal.append("C · açık pozisyon kartı rozeti `SKModRozeti.ad(pozisyon.mode)` değil")
    if cagri < 2:
        ihlal.append("C · çağrı sayısı %d (en az 2: işlem kaydı + pozisyon kartı)" % cagri)

    # S
    for ad, yol in (("EN", EN), ("TR", TR)):
        degerler = re.findall(r'^"sk\.kabuk\.classic" = "([^"]*)";', yol.read_text(encoding="utf-8"), flags=re.M)
        if degerler != ["CLASSIC"]:
            ihlal.append("S · %s `sk.kabuk.classic` = %r (tek «CLASSIC» olmalı)" % (ad, degerler))

    # K
    mod = govde(yorumsuz(MERDIVEN.read_text(encoding="utf-8")), "public enum SKMod:")
    vakalar = re.findall(r"^\s*case (\w+)", mod, flags=re.M)
    if vakalar != ["fun", "ranked"]:
        ihlal.append("K · `SKMod` vakaları %r (yalnız fun · ranked)" % (vakalar,))

    if ihlal:
        print("🔴 x308_classic_rozet_guard — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   " + s)
        return 1
    print("🟢 x308_classic_rozet_guard — M · C (%d çağrı) · S · K" % cagri)
    return 0


if __name__ == "__main__":
    sys.exit(main())
