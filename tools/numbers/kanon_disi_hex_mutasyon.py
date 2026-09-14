#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `kanon_disi_hex_guard.py` (G2 · kaynakta renk üyeliği)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131).

⚠ Bir mutasyon KAYNAĞI bozar (uydurma bir hex ekler) — nöbetin ÜRÜNÜ
  okuduğunu kanıtlar. Yalnız kendi sabitine bakan bir nöbet, ürünü hiç
  görmediğini gizleyebilirdi.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "kanon_disi_hex_guard.py"
TABAN = BURASI / "kanon_disi_hex_taban.txt"
KURBAN = KOK / "CryptoHighway/NewComponents/Settings/UpgradeBadge.swift"
KARNE = KOK / "karne/kanon-disi-hex"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def yazici(hedef: Path):
    def _(yeni: str, eski: str) -> None:
        t = hedef.read_text(encoding="utf-8")
        assert eski in t, f"{hedef.name}: çıpa yok — {eski[:50]}"
        hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
    return _


yazN, yazK = yazici(NOBET), yazici(KURBAN)

MUTASYONLAR = [
    (
        "kaynak-uydurma-hex-eklendi",
        KURBAN,
        lambda: yazK('.background(Color.colorSurfaceDark)\n'
                     '                    .overlay(Color(hex: "AB12EF"))',
                     '.background(Color.colorSurfaceDark)'),
        # 🔴 KUSURUN KENDİSİ: kanonda OLMAYAN bir renk uydurmak. Bu tam
        #   `35464E`in yaptığıydı ve HİÇBİR KAPI görmüyordu.
        "K1 — kanona üye OLMAYAN yeni bir hex doğarsa GÖRÜLMELİ",
        "K1 KANON DIŞI HEX ARTTI",
    ),
    (
        "taban-dosyasi-sifirlandi",
        TABAN,
        lambda: TABAN.write_text("0\n# mutasyon\n", encoding="utf-8"),
        # Mandal DOSYADAN okunuyor mu? Taban 0'a çekilince 71 onu aşmalı.
        # ⚠ Bu mutasyon nöbette ÖLÜ BİR SATIRI da ortaya çıkardı:
        #   `taban_oku() and []` ifadesi taban 0 iken TypeError atıyordu —
        #   yani kapı tam kırıldığı AN çöküyordu. Satır söküldü.
        "K1 — mandal taban DOSYASINDAN okunuyor mu",
        "K1 KANON DIŞI HEX ARTTI",
    ),
    (
        "vakum-kanon-okunamadi",
        NOBET,
        lambda: yazN('KANON_TABANI = 999', 'KANON_TABANI = 20'),
        # 🔴 Palet okunamazsa HER renk "kanonda yok" olur ve sayı patlar —
        #   ya da hiçbiri sayılmaz. İkisi de ölçüm DEĞİL, körlüktür.
        "V1 — palet okunamazsa körlüğü SÖYLEMELİ",
        "VAKUM V1",
    ),
    (
        "vakum-tarama-daraldi",
        NOBET,
        lambda: yazN('SATIR_TABANI = 9999', 'SATIR_TABANI = 60'),
        "V2 — taranan `hex:` satırı azalırsa daralmayı SÖYLEMELİ",
        "VAKUM V2",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yazN("def kanon_oku_YENI(", "def kanon_oku("),
             NOBET.write_text(
                 NOBET.read_text(encoding="utf-8").replace("kanon = kanon_oku()",
                                                           "kanon = kanon_oku_YENI()"),
                 encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = {p: p.read_bytes() for p in (NOBET, KURBAN, TABAN) if p.exists()}
    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    m0 = False

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)             → exit {kod}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, hedef, uygula, yasa, iz in MUTASYONLAR:
            geri()
            oncesi = hedef.read_bytes()
            uygula()
            if hedef.read_bytes() == oncesi:
                satirlar.append(f"{ad:<28} → 🔴 KOŞUCU HATASI: "
                                f"{hedef.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            nere = "KAYNAK" if hedef is KURBAN else "NÖBET"
            satirlar.append(f"{ad:<28} → exit {kod}  "
                            f"{'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{nere}] [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:400])

        geri()
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<28} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        geri()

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
