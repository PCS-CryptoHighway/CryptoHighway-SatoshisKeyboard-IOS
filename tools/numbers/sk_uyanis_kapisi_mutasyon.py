#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_uyanis_kapisi_guard.py (M1-C, 2026-09-24)

  M1  RootView'un `welcomeCarouselPending = true` yazımı silindi → U1 🔴
  M2  İkinci bir yer `SKUyanisKapisi.acik` soruyor              → U2 🔴
  M3  `"sk_uyanis"` başka bir dosyada yazıldı                    → U3 🔴

Dosyalar geçici bozulur, nöbet koşar, bayt bayt geri yazılır.
Koşum: python3 tools/numbers/sk_uyanis_kapisi_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_uyanis_kapisi_guard.py")
ROOT = KOK / "CryptoHighway/View/RootView.swift"
SAHNE = KOK / "CryptoHighway/SK/Uyanis/SKUyanisRoot.swift"

MUTASYONLAR = [
    ("M1 Onboarding yazımı silindi", "U1", ROOT,
     'UserDefaults.standard.set(true, forKey: "welcomeCarouselPending")',
     'UserDefaults.standard.set(false, forKey: "welcomeCarouselPending")'),
    ("M2 ikinci kapı sorusu", "U2", SAHNE,
     "struct SKUyanisRoot: View {\n",
     "struct SKUyanisRoot: View {\n    let ikinci = SKUyanisKapisi.acik\n"),
    ("M3 anahtar ikinci dosyada", "U3", SAHNE,
     "struct SKUyanisRoot: View {\n",
     "struct SKUyanisRoot: View {\n    let k = \"sk_uyanis\"\n"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = {p: p.read_bytes() for p in (ROOT, SAHNE)}
    if kos()[0] != 0:
        print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE kırmızı; sınav anlamsız.")
        return 1
    gecen = 0
    try:
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            metin = asil[hedef].decode("utf-8")
            if metin.count(eski) != 1:
                print(f"🔴 {ad:34s} → ÇAPA TUTMADI ({metin.count(eski)})")
                continue
            hedef.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                hedef.write_bytes(asil[hedef])
            if kod == 1 and f"✕ {yasa} " in cikti:
                gecen += 1
                print(f"🟢 {ad:34s} → {yasa} kırıldı")
            else:
                print(f"🔴 {ad:34s} → {yasa} KIRILMADI (çıkış {kod})")
    finally:
        for p, b in asil.items():
            p.write_bytes(b)
    geri = all(p.read_bytes() == b for p, b in asil.items())
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · geri yazım "
          f"{'✅' if geri else '🔴'}")
    return 0 if gecen == len(MUTASYONLAR) and geri else 1


# Keşif deseni tek parça YAZILMAZ (nobetler.sh onu nöbet sayar).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
