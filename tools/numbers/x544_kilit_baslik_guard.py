#!/usr/bin/env python3
"""X544 P04 ÇİZİM KİLİDİ BAŞLIKLA TUTARLI OLSUN (sk-orkestra #544, #365 elle sürüş 52)

Kök: başlık şeridi «ÇEVRİMDIŞI · BAĞLI DEĞİL» (Train okuması düştü: `baglam.okumaHatasi`, sayaç 0:00) derken `SKKalipBolge.kilitli`
yalnız soketi ve taze fiyatı okuyordu → soket bağlıyken grafikte kilit örtüsü yoktu ve sürükleme istek atıyordu (sunucuya
ulaşılamazken). P17 emsali (`SKKalipKabulRet.cevrimdisi`, KARAR 97): okuma düştüyse ÇEVRİMDIŞI.
  C1 `SKKalipBolge.kilitli` grafik çevrimdışı girdisi `baglam.okumaHatasi != nil` içerir (örtü + sürükleme + a11y tek kapı).
  C2 örtü ve sürükleme hâlâ `kilitli` kapısından geçer (`if kilitli { kilitOrtusu }` · `guard !kilitli`).
Koşum: python3 tools/numbers/x544_kilit_baslik_guard.py (kaynak yoksa ÖLÇÜLEMEDİ, 2)
"""
from __future__ import annotations
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KALIP = KOK / "CryptoHighway/SK/Train/Kalip/SKKalipBolge.swift"


def main() -> int:
    if not KALIP.is_file():
        print(f"⚪ X544 ÖLÇÜLEMEDİ: kaynak yok {KALIP}"); return 2
    kaynak = "\n".join(re.sub(r"//.*", "", l) for l in KALIP.read_text(encoding="utf-8").splitlines())
    duz = " ".join(kaynak.split())
    m = re.search(r"private var kilitli: Bool \{(.*?)\n    \}", kaynak, re.S)
    if not m:
        print("⚪ X544 ÖLÇÜLEMEDİ: `kilitli` bloğu bulunamadı"); return 2
    govde = " ".join(m.group(1).split())
    kirik = []
    if not re.search(r"grafikCevrimdisi:[^)]*baglam\.okumaHatasi != nil", govde):
        kirik.append("C1 `kilitli` okuma düşüşünü (`baglam.okumaHatasi != nil`) çevrimdışı saymıyor — başlık OFFLINE iken örtü yok")
    if not re.search(r"if kilitli \{ kilitOrtusu \}", duz):
        kirik.append("C2 kilit örtüsü `kilitli` kapısından değil")
    if "guard !kilitli else { return }" not in duz:
        kirik.append("C2 sürükleme/istek `kilitli` kapısından geçmiyor")
    for k in kirik:
        print("🔴 X544 " + k)
    if kirik:
        return 1
    iddia = 3
    print(f"✅ X544 P04 çizim kilidi: okuma düşüşü = çevrimdışı · {iddia} iddia (C1 okuma düşüşü · C2 örtü · C2 sürükleme), tek kapı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
