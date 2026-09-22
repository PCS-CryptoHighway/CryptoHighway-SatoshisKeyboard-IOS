"""
MUTASYON SINAVI — sk_insaatci_notu_guard.py (2026-09-22, denetim #20 · #7)

Her mutasyon kaynağı geçici olarak bozar, nöbeti koşar, geri yükler.
Beklenen: M1–M3 KIRMIZI · M4 (yalnız yorum) YEŞİL.
⚠ Bu dosya nöbet DEĞİLDİR (kaynağı YAZAR; süite paralel giremez) — keşif
  deseni bilerek taşınmaz.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_insaatci_notu_guard.py")
KOKU = KOK / "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift"
RAY = KOK / "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"

ESKI_BASLIK = 'Text(AppLocale.t("sk.pending.title", value: "NOT OPEN YET"))'
ESKI_IPUCU = '        if case .henuzYok = self {\n'

MUTASYONLAR = [
    ("M1 taş yeniden karta basıldı", KOKU, ESKI_BASLIK,
     'Text(AppLocale.t("sk.pending.title", value: "NOT OPEN YET") + " · M1-D")', 1),
    ("M2 ipucu yükü okuyor", RAY, ESKI_IPUCU,
     '        if case .henuzYok(let tas) = self { _ = tas }\n        if case .henuzYok = self {\n', 1),
    ("M3 eski 'NOT BUILT YET' geri geldi", KOKU, ESKI_BASLIK,
     ESKI_BASLIK.replace("NOT OPEN YET", "NOT BUILT YET"), 1),
    ("M4 yalnız YORUMA taş yazıldı (yeşil kalmalı)", KOKU, ESKI_BASLIK,
     ESKI_BASLIK + ' // NOT BUILT YET · M1-D', 0),
]


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main_() -> int:
    if kos() != 0:
        print("🔴 temiz ağaçta nöbet zaten kırmızı — sınav anlamsız"); return 1
    hata = 0
    for ad, dosya, eski, yeni, beklenen in MUTASYONLAR:
        asil = dosya.read_text(encoding="utf-8")
        if eski not in asil:
            print(f"   🔴 {ad}: çapa kaynakta yok (sürüklenme)"); hata += 1; continue
        try:
            dosya.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            rc = kos()
        finally:
            dosya.write_text(asil, encoding="utf-8")
        ok = (rc != 0) == bool(beklenen)
        print(f"   {'✓' if ok else '🔴'} {ad}: {'KIRMIZI' if rc else 'YEŞİL'}")
        hata += 0 if ok else 1
    print("── MUTASYON YEŞİL" if hata == 0 else f"── 🔴 {hata} mutasyon beklenen sonucu vermedi")
    return hata


if __name__ == "__main__":
    raise SystemExit(main_())
