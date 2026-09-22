"""
SK ETİKET RENGİ + ⓘ ROLÜ NÖBETİ (2026-09-22, M1-B düzeltme · denetim #8 · #9)

§0.3 rol kuralı: *aynı rol = aynı görünüm*. Etiket rolü SK kodunda üç ayrı
renkte çiziliyordu (soluk · vurgu · vurgu α0,4) ve ⓘ düğmesi etiket rolünü
ödünç alıp tariften dört noktada sapıyordu (büyük harf, 2,2 pt aralık,
vurgu çerçeve, etiket ailesi).

  E1 · `CryptoHighway/SK/**` içinde `.rdlYazi(.etiket)` taşıyan her metnin
       rengi `Color.rdlSoluk`tır (ilk `.foregroundStyle`, 5 satır içinde).
  E2 · ⓘ glifi `.rdlYazi(.bilgi)` ile çizilir, çerçevesi `rdlBilgiCerceve`
       (soluk %40), glifi `rdlBilgi` (vurgu %40).
  E3 · `.bilgi` rolü RDLYazi'de kasasız, aralıksız, 10 pt, 400, gövde ailesi.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

SK = KOK / "CryptoHighway" / "SK"
DUGME = SK / "Bilgi" / "SKBilgiDugmesi.swift"
YAZI = KOK / "CryptoHighway" / "Extensions&Enums" / "RDLYazi.swift"


def main() -> int:
    for f in (DUGME, YAZI):
        if not f.exists():
            print(f"🔴 KAYNAK YOK: {f.relative_to(KOK)}")
            return 1
    hata, sayi = [], 0
    for f in sorted(SK.rglob("*.swift")):
        satirlar = yorumsuz(f.read_text(encoding="utf-8")).split("\n")
        for i, l in enumerate(satirlar):
            if ".rdlYazi(.etiket)" not in l:
                continue
            sayi += 1
            pencere = " ".join(satirlar[i:i + 5])
            m = re.search(r"foregroundStyle\(([^()]*(?:\([^()]*\))?)\)", pencere)
            renk = m.group(1).strip() if m else "—"
            if renk != "Color.rdlSoluk":
                hata.append(f"E1 {f.relative_to(KOK)}:{i + 1} etiket rengi `{renk}` (soluk olmalı)")
    if sayi < 5:
        print(f"🔴 VAKUM — SK'de yalnız {sayi} etiket bulundu; desen ya da yol kaydı.")
        return 1
    d = yorumsuz(DUGME.read_text(encoding="utf-8"))
    if ".rdlYazi(.bilgi)" not in d:
        hata.append("E2 ⓘ glifi `.bilgi` rolüyle çizilmiyor")
    if "Circle().stroke(Color.rdlBilgiCerceve" not in d:
        hata.append("E2 ⓘ çerçevesi soluk %40 (`rdlBilgiCerceve`) değil")
    if ".foregroundStyle(Color.rdlBilgi)" not in d:
        hata.append("E2 ⓘ glifi vurgu %40 (`rdlBilgi`) değil")
    y = yorumsuz(YAZI.read_text(encoding="utf-8"))
    def dal(var: str) -> str:
        m = re.search(rf"var {var}:.*?\n    \}}", y, flags=re.S)
        return m.group(0) if m else ""
    beklenen = {"punto": r"\.bilgi[^\n]*return 10", "araliki": r"\.bilgi[^\n]*return 0\b",
                "kasa": r"\.bilgi[^\n]*return nil", "agirlik": r"\.bilgi[^\n]*return \.regular"}
    for var, desen in beklenen.items():
        if not re.search(desen, dal(var)):
            hata.append(f"E3 `.bilgi` rolünün `{var}` değeri §0.3 ile aynı değil")
    if not re.search(r"\.bilgi:\s*\n\s*return TemaYonetici\.yazi\.govde", dal("aile")):
        hata.append("E3 `.bilgi` rolü gövde ailesinde değil")
    if hata:
        print("🔴 SK ETİKET RENGİ / ⓘ ROLÜ — aynı rol aynı görünmüyor:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK ETİKET RENGİ: {sayi} etiketin hepsi soluk · ⓘ `.bilgi` rolünde, çerçeve soluk %40, glif vurgu %40")
    return 0


sys.exit(main())
