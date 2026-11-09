#!/usr/bin/env python3
"""
X107 · ALT KAPSÜL DİBİ + LFA KOÇ SATIRI NÖBETİ (iOS X107, X97 kalanı)

═══ NEDEN ════════════════════════════════════════════════════════════════
(1) SK alt kapsülü (`SKAltNavigator`, `SKAltKapsul` güvenli alan eki) her cihazda −12 pt
    alt pay kullanıyordu; yorum «güvenli alanı olmayan cihazda 8 pt» diyordu. SE'de (alt
    güvenli alan 0) kapsül 12 pt ekran dışına sarkıyor, tuş yazıları dipte kesiliyordu.
(2) LFA koç satırı `gameArea` tepesinden sabit 20 pt'deydi; kapüşonlu usta lentonun 12 pt
    altından asılı. Kısa ekranda satır ustanın kapüşonuna ve ışık konisine biniyordu.
    Yer artık ustanın kendi ölçüsünden (tek kaynak `ReaderFigure.koniSonuY`).

═══ YASALAR ══════════════════════════════════════════════════════════════
  A1 Kapsülün alt payı tek kaynaktan: `SKAltKapsul` `SKAltNavigator.altPay` okur; çıplak
     `insetAlt` padding'i hiçbir yerde yok.
  A2 `altPay`: alt güvenli alan > 0 ise `insetAlt`, değilse `insetAltKenarsiz` (≥ 0).
  A3 Dibe oturan yüzeyin payı (`ortuPayi`) da `altPay` okur (LFA rayı kapsülle birlikte iner).
  C1 Koç satırının üst payı `coachUstPay`: `ReaderFigure.koniSonuY` + fazın ölçeği `ReaderPresence.olcek`,
     tavanı sayı bloğunun tepesi (`comboUstY − coachKutuBoyu`); kutu boyu tek kaynak.
  C2 Usta çizimi aynı sayıları okur (`kapusonOlcu` · `tepeOrani` · `koniSonuOrani`); çizimde ham
     0.14 / 0.80 yok, yoksa ölçü ile çizim ayrışır.
  C3 Ustanın çizim ölçeği aynı fonksiyondan (`Self.olcek(phase)`), ham ölçek sayısı yok.
  V1 Vakum: dosyalar okundu, sayısal yasa en az bir ölçek buldu.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X107_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
NAV = UYG / "SK/Kabuk/SKAltNavigator.swift"
KABUK = UYG / "SK/Kabuk/SKKabuk.swift"
LFA = UYG / "View/Main/Game/LFAPlayView.swift"
FIG = UYG / "NewComponents/Reader/ReaderFigure.swift"
PRES = UYG / "NewComponents/Reader/ReaderPresence.swift"


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def main() -> int:
    h: list[str] = []
    nav, kabuk, lfa, fig, pres = map(oku, (NAV, KABUK, LFA, FIG, PRES))
    if not all((nav, kabuk, lfa, fig, pres)):
        print("🔴 X107: dosya okunamadı — ÖLÇÜLEMEDİ")
        return 1
    # A1
    if ".padding(.bottom, normalize(SKAltNavigator.altPay))" not in kabuk:
        h.append("A1 `SKAltKapsul` alt payı `SKAltNavigator.altPay` okumuyor")
    for p in UYG.rglob("*.swift"):
        if "padding(.bottom, normalize(SKAltNavigator.insetAlt))" in oku(p):
            h.append(f"A1 çıplak `insetAlt` alt payı: {p.relative_to(KOK)}")
    # A2
    if "altGuvenliAlan > 0 ? insetAlt : insetAltKenarsiz" not in nav:
        h.append("A2 `altPay` güvenli alana göre seçmiyor")
    m = re.search(r"static let insetAltKenarsiz: CGFloat = (-?\d+(?:\.\d+)?)", nav)
    if not m or float(m.group(1)) < 0:
        h.append("A2 `insetAltKenarsiz` yok ya da negatif — güvenli alansız cihazda kapsül ekran dışına sarkar")
    # A3
    if "normalize(yukseklik + altPay + insetUst)" not in nav:
        h.append("A3 `ortuPayi` `altPay` okumuyor")
    # C1
    if ".padding(.top, coachUstPay)" not in lfa:
        h.append("C1 koç satırı `coachUstPay` ile yerleşmiyor")
    if "ReaderFigure.koniSonuY(" not in lfa or "olcek: ReaderPresence.olcek(lfaPhase)" not in lfa:
        h.append("C1 `coachUstPay` ustanın ölçüsünü (koniSonuY · fazın ölçeği) okumuyor")
    if "pay = min(pay, combo - coachKutuBoyu - ust)" not in lfa or "comboUstY = $0" not in lfa:
        h.append("C1 koç satırının tavanı (sayı bloğunun tepesi) yok — kısa ekranda sayıya biner")
    if ".frame(height: coachKutuBoyu)" not in lfa:
        h.append("C1 koç kutusu boyu tek kaynaktan değil")
    # C2
    govde = fig[fig.find("drawKapuson"):] if "drawKapuson" in fig else ""
    for parca in ("Self.kapusonOlcu(ekran: size)", "Self.tepeOrani", "Self.koniSonuOrani"):
        if parca not in govde:
            h.append(f"C2 usta çizimi `{parca}` okumuyor")
    if re.search(r"h \* 0\.14\b|h \* 0\.80\b", govde):
        h.append("C2 çizimde ham 0.14 / 0.80 — ölçü ile çizim ayrışır")
    # C3
    olcekler = re.findall(r"return \(\d\.\d+, (Self\.olcek\(phase\)|\d\.\d+), -?\d+\)", pres)
    if len(olcekler) < 4:
        h.append("V1 vakum: dört faz ölçeği okunamadı")
    elif any(o != "Self.olcek(phase)" for o in olcekler):
        h.append("C3 ustanın çizim ölçeği ham sayı — koç satırı ile çizim ayrışır")
    if "static func olcek(_ phase: ChamberPhase)" not in pres:
        h.append("C3 `ReaderPresence.olcek` yok")
    if h:
        print("🔴 X107 KAPSÜL + KOÇ:")
        for x in h:
            print("   ✕ " + x)
        return 1
    print(f"✅ x107_kapsul_koc: alt kapsül payı güvenli alana göre (A1–A3) · koç satırı ustanın ölçüsünden (C1–C3) · "
          f"{len(olcekler)} faz ölçeği tek kaynaktan")
    return 0


if __name__ == "__main__":
    sys.exit(main())
