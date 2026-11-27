#!/usr/bin/env python3
"""X541 DERS KARTINDA «HOW IT WORKS» LİSTESİ KATLI (sk-orkestra #541; ders kararı A, issue yorumu 7226038094)

P01–P18 ortak kartı (`SKDersOynatici.dersKarti`): 27 satırlık kural listesi duvar gibi grafiğin önündeydi. Karar: başlık her
zaman görünür, liste varsayılan KAPALI, dokununca açılır; vaat + tür rozeti + süre açık; satırlar aynen (eksiltme yok).
  K1 `dersKarti` satırları doğrudan `ForEach(…nasilCalisir…)` ile çizmez; `SKDersNasilBolumu(satirlar: ders.nasilCalisir, acik: $nasilAcik)`.
  K2 `nasilAcik` varsayılan `false` (kapalı gelir).
  K3 bölüm: başlık `sk.bilgi.nasil` (onaylı ad, yeni söz yok) HER ZAMAN çizilir; satır ForEach'i yalnız `if acik` içinde;
     satır metni `"› " + satir` (aynen, `skSatirSarar`, kısaltma yok).
  K4 hareket + haptik emsali (defter «MORE ›»): `hapticFeedback()` + `withAnimation(RDLMotion.honest(RDLMotion.panel))`; çıplak withAnimation yok.
  K5 a11y: `.accessibilityAddTraits(.isButton)` + `.accessibilityValue(` (açık/kapalı).
Koşum: python3 tools/numbers/x541_nasil_katli_guard.py (kaynak yoksa ÖLÇÜLEMEDİ, 2)
"""
from __future__ import annotations
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
OYN = KOK / "CryptoHighway/SK/Train/SKDersOynatici.swift"


def blok(t: str, bas: str, son: str | None = None) -> str | None:
    i = t.find(bas)
    if i < 0:
        return None
    j = t.find(son, i + len(bas)) if son else len(t)
    return t[i:j if j > 0 else len(t)]


def main() -> int:
    if not OYN.is_file():
        print(f"⚪ X541 ÖLÇÜLEMEDİ: kaynak yok {OYN}"); return 2
    t = "\n".join(re.sub(r"(^|\s)//.*$", "", l) for l in OYN.read_text(encoding="utf-8").splitlines())
    kart = blok(t, "private func dersKarti(_ ders: SKTrainDersDetayDTO)", "static func bilgiKimligi")
    bolum = blok(t, "private struct SKDersNasilBolumu: View")
    if kart is None:
        print("⚪ X541 ÖLÇÜLEMEDİ: dersKarti bulunamadı"); return 2
    kirik = []
    if "ForEach(Array(ders.nasilCalisir" in kart or re.search(r"ForEach\([^)]*nasilCalisir", kart):
        kirik.append("K1 dersKarti kural satırlarını doğrudan çiziyor (katlı bölümden değil)")
    if not re.search(r"SKDersNasilBolumu\(satirlar: ders\.nasilCalisir, acik: \$nasilAcik\)", kart):
        kirik.append("K1 dersKarti `SKDersNasilBolumu(satirlar: ders.nasilCalisir, acik: $nasilAcik)` çağırmıyor")
    if not re.search(r"@State private var nasilAcik = false\b", t):
        kirik.append("K2 `nasilAcik` varsayılanı `false` değil")
    if bolum is None:
        kirik.append("K3 `SKDersNasilBolumu` yok")
    else:
        duz = " ".join(bolum.split())
        if 'AppLocale.t("sk.bilgi.nasil", value: "HOW IT WORKS")' not in duz:
            kirik.append("K3 başlık `sk.bilgi.nasil` değil")
        m = re.search(r"if acik \{(.*)", duz)
        i_basl = duz.find("sk.bilgi.nasil")
        if not m or "ForEach(Array(satirlar.enumerated())" not in m.group(1):
            kirik.append("K3 satır listesi `if acik` içinde değil")
        elif i_basl < 0 or i_basl > duz.find("if acik {"):
            kirik.append("K3 başlık koşulsuz çizilmiyor")
        if 'Text(verbatim: "› " + satir)' not in duz or ".skSatirSarar()" not in duz:
            kirik.append("K3 satır metni `› ` + satır aynen / sarar değil")
        if "hapticFeedback()" not in duz or "withAnimation(RDLMotion.honest(RDLMotion.panel))" not in duz:
            kirik.append("K4 haptik + RDLMotion.honest(panel) hareketi yok")
        if re.search(r"withAnimation\((?!RDLMotion\.honest)", duz):
            kirik.append("K4 çıplak withAnimation")
        if ".accessibilityAddTraits(.isButton)" not in duz or ".accessibilityValue(" not in duz:
            kirik.append("K5 a11y: isButton izi + accessibilityValue yok")
    for k in kirik:
        print("🔴 X541 " + k)
    if kirik:
        return 1
    print("✅ X541 ders kartı «HOW IT WORKS»: katlı (varsayılan kapalı), başlık hep görünür, satırlar aynen, haptik+panel hareketi, a11y değer · 10 iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
