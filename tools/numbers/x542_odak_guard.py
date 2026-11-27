#!/usr/bin/env python3
"""X542 P04 ODAK KARTI BEKLEYEN BÖLGEYİ GÖSTERSİN (sk-orkestra #542, #365 elle sürüş 05 · 13)

Kök: `SKBolgeSunum.odak` önce puanlananı, sonra EN SON SONUÇLANANI, ancak o da yoksa bekleyeni seçiyordu; oyuncu henüz
sonuçlanmamış bölgeleri izlerken kart bitmiş bölgeyi (R1 KIRILDI) gösteriyordu. Beklenen: puanlanan > bekleyen (ATR'ce en
yakın) > en son sonuçlanan. VOID/SINANMADI sınanmış sayılmaz (Server `sinandiMi`, değişmedi).
  D  DAVRANIŞ — `x542_odak_probe.swift` 545 probe'unun kesimiyle swiftc'de koşar (aynı fikstür); sıra yukarıdaki gibi.
  V1 VAKUM — kaynaklar yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/x542_odak_guard.py
"""
from __future__ import annotations
import importlib.util
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
_s = importlib.util.spec_from_file_location("sk_train_p04_545_guard", BURASI / "sk_train_p04_545_guard.py")
G = importlib.util.module_from_spec(_s)
_s.loader.exec_module(G)  # type: ignore[union-attr]
G.PROBE = BURASI / "x542_odak_probe.swift"


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in G.YASALAR}
    hukum = G.probe(yasa)
    if yasa["V1"]:
        print("🔴 ÖLÇÜLEMEDİ: x542")
        for b in yasa["V1"]:
            print(f"  V1 {b}")
        return 2
    if yasa["D"]:
        print(f"🔴 x542: {len(yasa['D'])} bulgu")
        for b in yasa["D"]:
            print(f"  D {b}")
        return 1
    print(f"✅ x542 odak nöbeti: {hukum}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
