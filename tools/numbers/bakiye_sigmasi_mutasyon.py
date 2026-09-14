#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `bakiye_sigmasi_guard.py` (G9 · para hanesi)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131).

⚠ Mutasyonların ÇOĞU KAYNAĞI bozar, nöbeti değil — çünkü bu nöbetin
  iddiası ÜRÜN hakkındadır: "plaka sabit değildir", "bakiye ölçeklenir",
  "şeridin iki kenarı vardır". Yalnız kendi sabitine bakan bir nöbet
  ürünü hiç okumadığını gizleyebilirdi.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "bakiye_sigmasi_guard.py"
COIN = KOK / "CryptoHighway/Components/Silkroad/WalletCoin.swift"
SERIT = KOK / "CryptoHighway/Components/Silkroad/ScoreHeading.swift"
KARNE = KOK / "karne/bakiye-sigmasi"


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


yazN, yazC, yazS = yazici(NOBET), yazici(COIN), yazici(SERIT)

# (ad, hedef, uygula, yasa, iz)
MUTASYONLAR = [
    (
        "kaynak-sabit-plaka-geri",
        COIN,
        lambda: yazC(
            "        .padding(.horizontal, normalizeWidth(6))\n"
            "        Rectangle().frame(width: normalizeWidth(40))\n",
            "        .padding(.horizontal, normalizeWidth(6))\n"),
        # 🔴 KUSURUN KENDİSİ: sabit genişlikli plaka geri gelirse metin
        #   onu aşar ve komşusuna girer (karne/probe/primer.png, 21.189).
        "P1 — sabit genişlikli bakiye plakası geri gelirse GÖRÜLMELİ",
        "P1 SABİT GENİŞLİKLİ BAKİYE PLAKASI",
    ),
    (
        "kaynak-olcekleme-sokuldu",
        COIN,
        lambda: yazC(".minimumScaleFactor_SOKULDU(0.5)", ".minimumScaleFactor(0.5)"),
        "P2 — bakiye ölçeklemesi sökülürse GÖRÜLMELİ (FACT kısaltılmaz)",
        "P2 BAKİYE ÖLÇEKLENMİYOR",
    ),
    (
        "kaynak-sag-kenar-sokuldu",
        SERIT,
        lambda: yazS(".padding(.trailing_SOKULDU, normalizeWidth(16))",
                     ".padding(.trailing, normalizeWidth(16))"),
        # 🔴 Kusurun İKİNCİ yarısı: solda pay vardı, sağda YOKTU.
        "P3 — şeridin sağ kenarı sökülürse GÖRÜLMELİ",
        "P3 ŞERİDİN TEK KENARI VAR",
    ),
    (
        "vakum-bilesen-yok",
        NOBET,
        lambda: yazN('"Components/Silkroad/WalletCoin_YOK.swift"',
                     '"Components/Silkroad/WalletCoin.swift"'),
        "V1 — izlenen bileşen kaybolursa körlüğü SÖYLEMELİ",
        "VAKUM V1",
    ),
    (
        "vakum-yanlis-govde",
        NOBET,
        lambda: yazN('rf"struct\\s+{re.escape(ad)}_YOK\\s*:\\s*View\\s*{{"',
                     'rf"struct\\s+{re.escape(ad)}\\s*:\\s*View\\s*{{"'),
        # Gövde bulunamazsa nöbet "ihlal yok" deyip YEŞİL kalamaz.
        "V1 — gövde bulunamazsa tarama KÖRDÜR, sessiz geçemez",
        "VAKUM V1",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yazN("def govde_YENI(", "def govde("),
             NOBET.write_text(
                 NOBET.read_text(encoding="utf-8").replace("govde(suz(", "govde_YENI(suz("),
                 encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = {p: p.read_bytes() for p in (NOBET, COIN, SERIT)}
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
        satirlar.append(f"M0 (mutasyonsuz)           → exit {kod}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, hedef, uygula, yasa, iz in MUTASYONLAR:
            geri()
            oncesi = hedef.read_bytes()
            uygula()
            if hedef.read_bytes() == oncesi:
                satirlar.append(f"{ad:<26} → 🔴 KOŞUCU HATASI: "
                                f"{hedef.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            nere = "KAYNAK" if hedef is not NOBET else "NÖBET"
            satirlar.append(f"{ad:<26} → exit {kod}  "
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
        satirlar.append(f"{ad:<26} → exit {kod}  "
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
