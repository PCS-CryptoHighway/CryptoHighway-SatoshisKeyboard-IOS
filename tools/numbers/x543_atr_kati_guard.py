#!/usr/bin/env python3
"""X543 AYNI KARTTA ATR KATI TEK BİÇİM (sk-orkestra #543, #365 sürüş; rol kuralı)

  P05: «STOP AT FLAG» / «STOP NOW» satırı ile iz etiketi («FLAG 4,3x») aynı sunucu sayısını gösterir → ikisi de
       `SKSayi.carpan(…, hane: 1...1)` (iz etiketi, defter ve karne emsali); varsayılan 0...2 («4,25x» ↔ «4,3x») YOK.
  P04: «DISTANCE TO FIRST TOUCH» satırı ile odak kartı aynı ATR uzaklığını `SKSayi.sayi(…, hane: 2)` + « ATR» yazar
       (odak ve «MOVE AWAY» satırı/odak emsali); satırda `carpan` («1,9x ATR» ↔ «1,90 ATR») YOK.
Koşum: python3 tools/numbers/x543_atr_kati_guard.py (kaynak yoksa ÖLÇÜLEMEDİ, 2)
"""
from __future__ import annotations
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
K = KOK / "CryptoHighway/SK/Train/Kalip"


def oku(p: Path) -> str | None:
    if not p.is_file():
        return None
    return "\n".join(re.sub(r"(^|\s)//.*$", "", l) for l in p.read_text(encoding="utf-8").splitlines())


def main() -> int:
    canli, bolge = oku(K / "SKTrainCanliSatirlari.swift"), oku(K / "SKKalipBolge.swift")
    if canli is None or bolge is None:
        print("⚪ X543 ÖLÇÜLEMEDİ: kaynak yok"); return 2
    kirik = []
    for ad in ("stopIsaretteAtr", "s.stopATR"):
        m = re.search(r"SKSayi\.carpan\(\s*(?:s\.)?" + re.escape(ad.replace("s.", "")) + r"([^)]*)\)", canli)
        if not m:
            kirik.append(f"P05 {ad} satırı `SKSayi.carpan(` ile bulunamadı"); continue
        if "hane: 1...1" not in m.group(1):
            kirik.append(f"P05 {ad} satırı iz etiketiyle aynı biçimde değil (`hane: 1...1` yok)")
    if re.search(r"SKSayi\.carpan\(u\.atr", bolge):
        kirik.append("P04 uzaklık satırı `carpan` («1,9x ATR»); odak kartı `sayi(hane: 2)` («1,90 ATR»)")
    if not re.search(r"SKSayi\.sayi\(u\.atr, hane: 2, dil: dil\) \+ \" ATR", bolge):
        kirik.append("P04 uzaklık satırı `SKSayi.sayi(u.atr, hane: 2, …) + \" ATR\"` değil")
    for k in kirik:
        print("🔴 X543 " + k)
    if kirik:
        return 1
    iddia = 4
    print(f"✅ X543 ATR katı aynı kartta tek biçim: P05 satırlar = iz (1 hane) · P04 satır = odak (2 hane) · {iddia} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())
