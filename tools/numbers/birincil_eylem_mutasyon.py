#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `birincil_eylem_guard.py` (G5)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131).

⚠ İki hedefli: bazı mutasyonlar NÖBETİ, biri KAYNAĞI bozar. Kaynak
  mutasyonu B2'nin gerçekten ekranı okuduğunu kanıtlar.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "birincil_eylem_guard.py"
EKRAN = KOK / "CryptoHighway/Components/DailyReturn/DailyReturnSceneHost.swift"
KARNE = KOK / "karne/birincil-eylem"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def yazN(yeni: str, eski: str) -> None:
    t = NOBET.read_text(encoding="utf-8")
    assert eski in t, f"nöbette çıpa yok: {eski[:60]}"
    NOBET.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


def yazE(yeni: str, eski: str) -> None:
    t = EKRAN.read_text(encoding="utf-8")
    assert eski in t, f"ekranda çıpa yok: {eski[:60]}"
    EKRAN.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    (
        "vakum-cipa-yok",
        "NOBET",
        lambda: yazN('"fikstur/BirincilEylemFiksturu_YOK.swift.ornek"',
                     '"fikstur/BirincilEylemFiksturu.swift.ornek"'),
        "V2 — çıpa kaybolursa B1 taramasının körlüğünü SÖYLEMELİ",
        "VAKUM V2",
    ),
    (
        "parantez-dengesi-bozuk",
        "NOBET",
        lambda: yazN("while j < len(t) and d > 0 and j - bas < 0:",
                     "while j < len(t) and d > 0 and j - bas < 600:"),
        # 🔴 BU KUSUR GERÇEKTEN OLDU (hüküm 21.173'ün AYNISI, başka dosyada):
        #   `VStack\\([^)]*\\)` iç parantezde durur —
        #   `VStack(spacing: normalizeHeight(8)) {` hiç eşleşmez. İlk yazımda
        #   tarama 18 yerine 2 tuş buldu ve exit 0 verdi: aracın
        #   BAŞARISIZLIĞI başarısıyla aynı şekle sahipti. V1 artık bir
        #   TABANDIR (12), sıfır değil — daralma da yakalanır.
        "V1 — argüman atlama bozulursa tarama daralır ve SESSİZ kalamaz",
        "VAKUM V1",
    ),
    (
        "yigin-tavani-sifir",
        "NOBET",
        lambda: yazN("YIGIN_TAVANI = 0", "YIGIN_TAVANI = 1"),
        "B1 — tavan sıfırlanınca var olan tek-birincil yığınlar aşmalı",
        "B1 AYNI YIĞINDA İKİ DOLU BİRİNCİL",
    ),
    (
        "ekran-sartli-dolgu-sokuldu",
        "EKRAN",
        lambda: yazE(".fill(Color.brandCyan)\n                    )\n"
                     "                    .overlay(",
                     ".fill(ikincil ? Color.clear : Color.brandCyan)\n"
                     "                    )\n"
                     "                    .overlay("),
        # 🔴 B2'nin TAŞIYICI iddiası: bayrak sökülünce iki dolu birincil
        #   GERİ GELİR ve hiçbir derleme hatası doğmaz. Yasa tam bunun için
        #   ekranın KENDİSİNE bakar, nöbetin sabitine değil.
        "B2 — şartlı dolgu sökülürse iki birincil sessizce geri gelir",
        "B2 ŞARTLI DOLGU SÖKÜLMÜŞ",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yazN("def dolu_birincil_YENI(", "def dolu_birincil("),
             NOBET.write_text(
                 NOBET.read_text(encoding="utf-8").replace("if dolu_birincil(g):",
                                                           "if dolu_birincil_YENI(g):"),
                 encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek_n = NOBET.read_bytes()
    yedek_e = EKRAN.read_bytes()
    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    m0 = False
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)           → exit {kod}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, hedef, uygula, yasa, iz in MUTASYONLAR:
            NOBET.write_bytes(yedek_n)
            EKRAN.write_bytes(yedek_e)
            dosya = NOBET if hedef == "NOBET" else EKRAN
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<28} → 🔴 KOŞUCU HATASI: "
                                f"{hedef} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<28} → exit {kod}  "
                            f"{'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{hedef}] [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:500])

        NOBET.write_bytes(yedek_n)
        EKRAN.write_bytes(yedek_e)
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<28} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        NOBET.write_bytes(yedek_n)
        EKRAN.write_bytes(yedek_e)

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
