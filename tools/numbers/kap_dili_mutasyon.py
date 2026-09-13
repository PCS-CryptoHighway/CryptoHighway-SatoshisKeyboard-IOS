#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `kap_dili_guard.py` (G6)

Her mutasyon KENDİ yasasını kırmalı ve nöbet onu GÖRMELİ.

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli.
  Değiştirmediyse bu bir KOŞUCU hatasıdır, "nöbet kaçırdı" değil — ve ikisi
  aynı şekle sahip olamaz (hüküm 21.131). Bu kapı bu oturumda üç kez
  çürümüş çıpa yakaladı.

⚠ Bu dosya bir NÖBET DEĞİL bir KOŞUCUdur — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "kap_dili_guard.py"
CIPA = BURASI / "fikstur/KapDiliFiksturu.swift.ornek"
TABAN = BURASI / "kap_dili_taban.txt"
KARNE = KOK / "karne/kap-dili"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def yaz(yeni: str, eski: str, hedef: Path = NOBET) -> None:
    t = hedef.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok: {eski[:50]}"
    hedef.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    (
        "vakum-kanon-yok",
        lambda: yaz('"func cardStyle_ASLA("', '"func cardStyle("'),
        "V2 — kanonik reçete kaybolursa nöbetin dayanağı çürür",
        "VAKUM V2",
    ),
    (
        "vakum-cipa-yok",
        lambda: yaz('fikstur/KapDiliFiksturu_YOK.swift.ornek"',
                    'fikstur/KapDiliFiksturu.swift.ornek"'),
        "V3 — çıpa kaybolursa tarama körlüğünü SÖYLEMELİ",
        "VAKUM V3",
    ),
    (
        "desen-korlugu",
        lambda: yaz('re.compile(r"ASLA_ESLESMEZ_(\\d+)")',
                    're.compile(r"cornerRadius:\\s*normalize\\((\\d+(?:\\.\\d+)?)\\)")'),
        # 🔴 BEKLENTİM YANLIŞTI, NÖBET DAHA İYİSİNİ YAPTI (2026-09-14).
        #   "Desen çürürse sayı düşer, mandal gevşer" diye bekliyordum.
        #   Gerçekte ÇIPA da aynı desenle yazılmış (`normalize(77)`) ⇒ desen
        #   ölünce çıpa da görünmez oldu ve V3 ateşlendi: "tarama kör".
        #   Bu, mandalın SESSİZCE gevşemesinden İYİDİR — vakum kapısı
        #   körelmiş bir aracın yeşil dönmesini engelledi.
        "V3/K1 — desen çürürse ÇIPA da görünmez olur; araç körlüğünü SÖYLEMELİ",
        "VAKUM V3",
    ),
    (
        "taban-sifir",
        lambda: TABAN.write_text("0\n", encoding="utf-8"),
        "K1 — ölçülen 21 ayrı değer taban 0'ı aşmalı",
        "K1 MANDAL KIRILDI",
    ),
    (
        "olceksiz-taban-sifir",
        lambda: yaz("OLCEKSIZ_TABAN = 0", "OLCEKSIZ_TABAN = 48"),
        "K3 — ölçeklenmemiş yarıçap tabanı sıfırlanırsa 48 onu aşmalı",
        "K3 ÖLÇEKLENMEMİŞ YARIÇAP ARTTI",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: yaz("def sayim(", "def say("),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = {p: p.read_bytes() for p in (NOBET, TABAN) if p.exists()}
    if TABAN not in yedek:
        TABAN.write_text("21\n", encoding="utf-8")
        yedek[TABAN] = TABAN.read_bytes()

    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)             → exit {kod}  {'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-500:])

        for ad, uygula, yasa, iz in MUTASYONLAR:
            for p, b in yedek.items():
                p.write_bytes(b)
            oncesi = {q: q.read_bytes() for q in yedek}
            uygula()
            if not any(q.read_bytes() != oncesi[q] for q in yedek):
                satirlar.append(f"{ad:<24} → 🔴 KOŞUCU HATASI: dosya HİÇ DEĞİŞMEDİ — sonuç kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<24} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}   [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])

        for p, b in yedek.items():
            p.write_bytes(b)
        ad, uygula, yasa = KONTROL
        uygula()
        # `say(` çağrıları da yeniden adlandırılmalı, yoksa NameError
        t = NOBET.read_text(encoding="utf-8").replace("say([", "sayim([")
        NOBET.write_text(t, encoding="utf-8")
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<24} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        for p, b in yedek.items():
            p.write_bytes(b)

    ozet = f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}"
    satirlar.append(ozet)
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    return 0 if (gorulen == len(MUTASYONLAR) and kontrol_ok and m0) else 1


# ⚠ `sys.exit(main())` BİLEREK YAZILMADI — bu bir koşucu, nöbet değil.
_kod = main()
sys.exit(_kod)
