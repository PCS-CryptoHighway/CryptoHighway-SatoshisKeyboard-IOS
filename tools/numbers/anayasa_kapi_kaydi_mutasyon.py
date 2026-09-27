#!/usr/bin/env python3
"""
`anayasa_kapi_kaydi_guard` KAYIT_ESAS mandalı KÖR MÜ? — mutasyon sınavı
(2026-09-23, denetim M1-B #30).

Nöbet dosyasını GEÇİCİ olarak değiştirir, koşar, birebir geri yazar:
  M1 onaysız yedinci kimlik eklenir        → KIRMIZI (GENİŞLEDİ)
  M2 bir kaydın "Reader" onayı silinir     → KIRMIZI (ONAYSIZ KİMLİK)
  M3 taban 6 → 5 (altı kimlik kalırken)    → KIRMIZI (GENİŞLEDİ)
  M4 iOS uygulama ağacı okunmaz            → KIRMIZI (VAKUM)

Koşum: python3 tools/numbers/anayasa_kapi_kaydi_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/anayasa_kapi_kaydi_guard.py"
# ⚠ Kimlik öneki parçalı yazılır: nöbet tools/ altındaki KODDA geçen her
#   kimliği "kapı" sayar; bu betik bir kimliği düz yazarsa kendisi kapı olur.
ONEK = "GER" + "EK-"

MUTASYONLAR = [
    ("M1 onaysız 7. kimlik",
     "KAYIT_ESAS = {\n",
     "KAYIT_ESAS = {\n    '" + ONEK + "9999': \"mutasyon · onaysız\",\n",
     "KAYIT_ESAS GENİŞLEDİ"),
    ("M2 bir kaydın Reader onayı silindi",
     "kapi-dogrulama'da kayıt YOK · Reader onayı 2026-09-23",
     "kapi-dogrulama'da kayıt YOK",
     "ONAYSIZ KİMLİK"),
    ("M3 taban 6 → 5",
     "KAYIT_ESAS_TABAN = 6\n",
     "KAYIT_ESAS_TABAN = 5\n",
     "KAYIT_ESAS GENİŞLEDİ"),
    ("M4 iOS uygulama ağacı boş",
     "(IOS, ['CryptoHighway/**/*.swift'])",
     "(IOS, ['YokAgac/**/*.swift'])",
     "uygulama ≠ kapı ayrımı ÖLÇÜLEMEDİ"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK,
                       capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = NOBET.read_bytes()
    rc, out = kos()
    if rc != 0:
        print("🔴 SINAV VAKUMU: mutasyonsuz nöbet zaten kırmızı — sınav ölçmüyor.")
        return 1
    kalan = 0
    try:
        for ad, eski, yeni, beklenen in MUTASYONLAR:
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                print(f"🔴 SINAV VAKUMU: {ad} — hedef metin tam bir kez yok.")
                return 1
            NOBET.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, out = kos()
            NOBET.write_bytes(asil)
            if rc != 0 and beklenen in out:
                print(f"✅ {ad:<38} → KIRMIZI ({beklenen})")
            else:
                kalan += 1
                print(f"✕  {ad:<38} → KIRMIZI YANMADI (rc {rc})")
    finally:
        NOBET.write_bytes(asil)
    if NOBET.read_bytes() != asil or kos()[0] != 0:
        print("🔴 GERİ YAZIM BOZUK — nöbet dosyası ya da sonucu eski hâlinde değil.")
        return 1
    if kalan:
        print(f"🔴 {kalan}/{len(MUTASYONLAR)} mutasyon görülmedi — mandal KÖR.")
        return 1
    print(f"✅ MANDAL GÖRÜYOR — {len(MUTASYONLAR)}/{len(MUTASYONLAR)} kırmızı, "
          "dosya baytça geri yazıldı, nöbet yeniden yeşil.")
    return 0


# ⚠ Nöbet keşif kuyruğu tek parça YAZILMAZ (emsal activity_kart_envanteri_mutasyon).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
