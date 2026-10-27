#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `stok_gorsel_guard.py` (G-serisi · yabancı cisim)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131).

⚠ Bu nöbetin üç ayrı KÖRLÜĞÜ oldu ve üçü de mutasyona bağlandı:
  paletli PNG okunamaması · referans taramasının dar olması ·
  vakum kapısının sıfır olması.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "stok_gorsel_guard.py"
KARNE = KOK / "karne/stok-gorsel"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def yaz(yeni: str, eski: str) -> None:
    t = NOBET.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok: {eski[:60]}"
    NOBET.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    (
        "ekran-tabani-sifir",
        lambda: yaz("EKRAN_TABANI = 0", "EKRAN_TABANI = 1"),
        "S1 — ekranda kalan tek aday taban 0'ı aşmalı",
        "S1 EKRANDA STOK GÖRSEL",
    ),
    (
        "palet-destegi-sokuldu",
        lambda: yaz("if bd != 8 or ct not in (2, 6) or il != 0:",
                    "if bd != 8 or ct not in (2, 3, 6) or il != 0:"),
        # 🔴 BU KÖRLÜK GERÇEKTEN VARDI: ilk taramada 84 varlığın 23'ü
        #   paletli (`ct=3`) diye okunamadı. Okunamayan bir varlık
        #   "şüpheli değil" sayılır ve ölçüm OLDUĞUNDAN TEMİZ görünür.
        "V1 — paletli PNG okunamazsa tarama daralır ve SESSİZ kalamaz",
        "VAKUM V1",
    ),
    (
        "referans-taramasi-daraldi",
        lambda: yaz(r"""desen = re.compile(r'"(ASLA_ESLESMEZ)"')""",
                    r"""desen = re.compile(r'"([A-Za-z0-9_][\w .\-]{1,60})"')"""),
        # 🔴 İKİNCİ KÖRLÜK: referans taraması darsa varlıklar "ekranda değil"
        #   sayılır ve S1 mandalı sıfır görünür. Sayı ürünün değil ARACIN
        #   hâli olur. Daralınca ekrandaki aday YOK olmalı → S1 sessizleşir,
        #   ama ÇIPA (gift-box) hâlâ görülür; bu yüzden iz olarak
        #   "EKRANDA referans verilen şüpheli: 0" aranır.
        "V3 — referans taraması darsa 'ekranda değil' hükmü dayanaksız",
        "VAKUM V3",
    ),
    (
        "cipa-esigi-kacti",
        lambda: yaz('CIPA_ADI = "asla-olmayan-varlik.png"',
                    'CIPA_ADI = "gift-box.png"'),
        "V2 — çıpa bulunamazsa ölçümün körlüğünü SÖYLEMELİ",
        "VAKUM V2",
    ),
    (
        "tarama-tabani-yuksek",
        lambda: yaz("TARAMA_TABANI = 999", "TARAMA_TABANI = 100"),
        "V1 — taban gerçekten okunan sayıyla karşılaştırılıyor mu",
        "VAKUM V1",
    ),
    # Blok 511: palet mutantı iki kapıyla ölür; her kapının TEK BAŞINA yettiği
    # ikili mutantla kilitlenir (biri sökülünce öteki yakalamalı).
    (
        "palet-sokuldu-okunamayan-kapisi-yok",
        lambda: (yaz("if bd != 8 or ct not in (2, 6) or il != 0:",
                     "if bd != 8 or ct not in (2, 3, 6) or il != 0:"),
                 yaz("    if okunamadi and False:", "    if okunamadi:")),
        "V1b — okunamayan kapısı yokken taban (100) 77 okunanı yakalamalı",
        "yalnız 77 PNG okundu",
    ),
    (
        "palet-sokuldu-taban-sifir",
        lambda: (yaz("if bd != 8 or ct not in (2, 6) or il != 0:",
                     "if bd != 8 or ct not in (2, 3, 6) or il != 0:"),
                 yaz("TARAMA_TABANI = 0", "TARAMA_TABANI = 100")),
        "V1a — taban sıfırken okunamayan kapısı 23 paletliyi yakalamalı",
        "23 PNG okunamadı",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yaz("def suphe_YENI(", "def suphe("),
             NOBET.write_text(
                 NOBET.read_text(encoding="utf-8").replace("puan, m = suphe(p)",
                                                           "puan, m = suphe_YENI(p)"),
                 encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = NOBET.read_bytes()
    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    m0 = False
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)             → exit {kod}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, uygula, yasa, iz in MUTASYONLAR:
            NOBET.write_bytes(yedek)
            oncesi = NOBET.read_bytes()
            uygula()
            if NOBET.read_bytes() == oncesi:
                satirlar.append(f"{ad:<28} → 🔴 KOŞUCU HATASI: dosya HİÇ DEĞİŞMEDİ")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<28} → exit {kod}  "
                            f"{'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}   [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:400])

        NOBET.write_bytes(yedek)
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<28} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        NOBET.write_bytes(yedek)

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}")
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    return 0 if (gorulen == len(MUTASYONLAR) and kontrol_ok and m0) else 1


# ⚠ `sys.exit(main())` BİLEREK YAZILMADI — bu bir koşucu, nöbet değil.
_kod = main()
sys.exit(_kod)
