#!/usr/bin/env python3
"""
`activity_kart_envanteri_guard` KÖR MÜ? — mutasyon sınavı (M1-B5).

Nöbetin yeşili, ancak kırmızıyı GÖREBİLDİĞİ kanıtlanmışsa bir şey söyler.
Bu betik `ActivityView.swift`ten bir kart çağrısını GEÇİCİ olarak siler,
nöbeti koşar ve dosyayı geri yazar. Nöbet o silmeyi görmezse sınav düşer.

Koşum: python3 tools/numbers/activity_kart_envanteri_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway/View/Main/Activity/ActivityView.swift"
NOBET = KOK / "tools/numbers/activity_kart_envanteri_guard.py"
# 1.3'te de bizde de çağrılan, self-gating bir kart.
KURBAN = "CharacterHeroCard("


def kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          cwd=KOK, capture_output=True, text=True).returncode


def main() -> int:
    asil = HEDEF.read_text(encoding="utf-8")
    if KURBAN not in asil:
        print(f"🔴 SINAV VAKUMU: kurban `{KURBAN}` dosyada YOK.")
        return 2
    if kos() != 0:
        print("🔴 SINAV VAKUMU: nöbet MUTASYONDAN ÖNCE zaten kırmızı.")
        return 2

    # Kart iki dalda çağrılır (Blok 520 sade/tam); nöbet bileşen KÜMESİ
    # sayar → kart envanterden ancak HER çağrısı silinince düşer.
    HEDEF.write_text(asil.replace(KURBAN, "EmptyView("), encoding="utf-8")
    try:
        kod = kos()
    finally:
        HEDEF.write_text(asil, encoding="utf-8")

    if kod != 1:
        print(f"🔴 NÖBET KÖR: `{KURBAN}` silindi, nöbet {kod} döndü (1 bekleniyordu).")
        return 1
    print(f"✅ NÖBET GÖRÜYOR  (`{KURBAN}` silinince kırmızı yandı, dosya geri yazıldı)")
    return 0


# ⚠ `sys.exit(main())` YAZILMAZ: `nobetler.sh` o deseni NÖBET keşfi sayıyor ve
# bir mutasyon koşusu paralel suite girip öteki nöbetlerin okuduğu ağacı oyardı
# (koşucunun kendi kaydı: TestFlight 347 kapısı). Emsal `renk_rolu_mutasyon.py`.
# Elle koşum:  python3 tools/numbers/activity_kart_envanteri_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
