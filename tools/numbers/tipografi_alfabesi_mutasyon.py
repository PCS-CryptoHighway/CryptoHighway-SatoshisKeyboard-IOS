#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `tipografi_alfabesi_guard.py` (G7)

⚠ GÖZLENEBİLİRLİK KAPISI: her mutasyon dosyayı GERÇEKTEN değiştirmeli
  (hüküm 21.131). Bu oturumda üç çürümüş çıpa tam bu kapıyla yakalandı.

⚠ Bu bir KOŞUCUdur, nöbet değil — `sys.exit(main())` bilerek yok.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "tipografi_alfabesi_guard.py"
CIPA = BURASI / "fikstur/TipografiFiksturu.swift.ornek"
KARNE = KOK / "karne/tipografi-alfabesi"


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


# X38: ürün kaynağına GEÇİCİ mutant (yedek `main`in `finally`sinde geri yazılır). Yalnız bu worktree'nin dosyası.
KAYNAK_MUTANT = KOK / "CryptoHighway/View/Main/History/HistoryView.swift"
KAYNAK_ESKI = ".skHarfAraligi(1)"


def kaynak(yeni: str) -> None:
    t = KAYNAK_MUTANT.read_text(encoding="utf-8")
    assert KAYNAK_ESKI in t, f"çıpa yok: {KAYNAK_ESKI}"
    KAYNAK_MUTANT.write_text(t.replace(KAYNAK_ESKI, yeni, 1), encoding="utf-8")


def yaz(yeni: str, eski: str) -> None:
    t = NOBET.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok: {eski[:60]}"
    NOBET.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


MUTASYONLAR = [
    (
        "vakum-inter-yok",
        lambda: yaz('"static func inter_ASLA("', '"static func inter("'),
        "V2 — `.inter` reçetesi kaybolursa 'marka sesi' ölçüsü dayanaksız",
        "VAKUM V2",
    ),
    (
        "vakum-cipa-yok",
        lambda: yaz('fikstur/TipografiFiksturu_YOK.swift.ornek"',
                    'fikstur/TipografiFiksturu.swift.ornek"'),
        "V3 — çıpa kaybolursa tarama körlüğünü SÖYLEMELİ",
        "VAKUM V3",
    ),
    (
        "punto-taban-sifir",
        lambda: yaz("PUNTO_TABAN = 0", "PUNTO_TABAN = 20"),
        "T1 — ölçülen 20 ayrı punto taban 0'ı aşmalı",
        "T1 punto MANDAL KIRILDI",
    ),
    (
        "agirlik-taban-sifir",
        lambda: yaz("AGIRLIK_TABAN = 0", "AGIRLIK_TABAN = 6"),
        "T2 — ölçülen 6 METİN ağırlığı taban 0'ı aşmalı",
        "T2 ağırlık MANDAL KIRILDI",
    ),
    (
        "agirlik-uyelik-kor",
        lambda: yaz('AGIRLIK_OLCEGI = ("regular", "medium", "semibold", "bold", "heavy", "light")',
                    'AGIRLIK_OLCEGI = ("regular", "medium", "semibold", "bold", "black", "light")'),
        # 🔴 SAYMAK ≠ ÜYELİK (T5'te öğrenilen ders, ağırlığa taşındı):
        #   `black`i ölçekten çıkarıp `heavy` koymak SAYIYI değiştirmez
        #   (yine 6 harf) ama 283+ kullanımlık `black` ölçek dışına düşer.
        "T2 — ağırlık ölçeği bir SAYI değil bir KÜMEDİR",
        "T2 ÖLÇEK DIŞI METİN AĞIRLIĞI",
    ),
    (
        "ikon-agirligi-metne-karisti",
        lambda: yaz('                if i_img > i_txt and False:',
                    '                if i_img > i_txt:'),
        # 🔴 İKON/METİN AYRIMI T2'NİN TAŞIYICI PARÇASI: kapalıyken 357 ikon
        #   çizgi kalınlığı METİN ağırlığı sayılır ve `light`/`ultraLight`
        #   ölçek dışına düşer. Bu ayrım 2026-09-14'e kadar YOKTU ve T2'nin
        #   "9"u onun için kirliydi.
        "T2 — ikon/metin ayrımı kapanınca ölçek dışı ağırlık DOĞMALI",
        "T2 ÖLÇEK DIŞI METİN AĞIRLIĞI",
    ),
    (
        "olceksiz-taban-sifir",
        lambda: yaz("OLCEKSIZ_TABAN = 0", "OLCEKSIZ_TABAN = 99"),
        "T3 — ölçeklenmemiş punto tabanı sıfırlanırsa 99 onu aşmalı",
        "T3 ölçeklenmemiş MANDAL KIRILDI",
    ),
    (
        "ikon-ayrimi-kapali",
        lambda: yaz('if False and onceki.rfind("Image(systemName:")',
                    'if onceki.rfind("Image(systemName:")'),
        # ⚠ İKON/METİN ayrımı bu yasanın TAŞIYICI parçası: kapalıyken 381
        #   ikon boyutu "marka sesi ihlali" sayılır ve sayı 48 kat şişer.
        #   Görülmezse ayrım hiç okunmuyor demektir.
        "T4 — ikon/metin ayrımı kapanınca düz-metin sayısı PATLAMALI",
        "T4 düz metin MANDAL KIRILDI",
    ),
    (
        "parantez-dengesi-bozuk",
        lambda: yaz("while j < len(t) and d > 0 and j - bas < 0:",
                    "while j < len(t) and d > 0 and j - bas < 400:"),
        # 🔴 HÜKÜM 21.173'ÜN KENDİSİ: argüman gövdesi alınamazsa `design:
        #   .monospaced` görünmez, 785 mono çağrısı "düz system" sayılır ve
        #   T4 patlar. İlk ölçümümde tam bu oldu (mono 785 yerine 39).
        "T4/21.173 — argüman gövdesi alınamazsa mono'lar düz sayılır",
        "T4 düz metin MANDAL KIRILDI",
    ),
    (
        "inter-imza-taban-sifir",
        lambda: yaz("INTER_IMZA_TABAN = 0", "INTER_IMZA_TABAN = 54"),
        # 🔴 T7 bir ÇÖZÜM değil bir KANAMA DURDURUCUDUR: Inter sesinin
        #   1289 sahasının %85'inin ROLÜ kaynaktan okunamıyor, o yüzden
        #   süpürülemiyor. Mandal alfabenin BÜYÜMESİNİ engeller.
        "T7 — ölçülen 54 Inter imzası taban 0'ı aşmalı",
        "T7 Inter imzası MANDAL KIRILDI",
    ),
    (
        "vakum-cipa-tracking-gormedi",
        lambda: yaz("TRACKING_OLCEGI = (0.0, 0.5, 1.0, 1.5, 2.0, 3.0, 7.0)",
                    "TRACKING_OLCEGI = (0.0, 0.5, 1.0, 1.5, 2.0, 3.0)"),
        # Çıpanın ölçek DIŞI harfi (7) ölçeğin İÇİNE alınırsa çıpa görünmez
        # olur. Nöbet bunu "ihlal yok" diye YEŞİL yutarsa T5 bir süstür.
        "V4 — çıpadaki ölçek dışı harf görünmezse T5 taraması kör",
        "VAKUM V4",
    ),
    (
        "tracking-taban-sifir",
        lambda: yaz("TRACKING_TABAN = 0", "TRACKING_TABAN = 6"),
        "T5 — ölçülen 6 ayrı harf aralığı taban 0'ı aşmalı",
        "T5 harf aralığı MANDAL KIRILDI",
    ),
    (
        "tracking-uyelik-kor",
        lambda: yaz("TRACKING_OLCEGI = (0.0, 0.5, 1.0, 1.5, 2.0, 3.5)",
                    "TRACKING_OLCEGI = (0.0, 0.5, 1.0, 1.5, 2.0, 3.0)"),
        # 🔴 SAYMAK ≠ ÜYELİK: harf SAYISI hâlâ 6 ama 54 kullanımlık `3`
        #   artık ölçek dışı. Yalnız sayan bir nöbet bunu GÖREMEZDİ —
        #   `3`ü söküp `7` koymak sessiz geçerdi.
        "T5 — ölçek bir SAYI değil bir KÜMEDİR; üyelik kontrolü canlı mı",
        "T5 ÖLÇEK DIŞI HARF ARALIĞI",
    ),
    (
        "negatif-taban-eksi",
        lambda: yaz("NEGATIF_TABAN = -1", "NEGATIF_TABAN = 0"),
        # T6'nın nüfusu bugün SIFIR. Sıfır nüfuslu bir yasa "hiç bakmıyor"
        #   ile aynı şekle sahiptir; tabanı -1 yapmak kapının canlı
        #   olduğunu kanıtlar (vakum yasası).
        "T6 — sıfır nüfuslu yasanın kapısı gerçekten çalışıyor mu",
        "T6 NEGATİF (SIKIŞTIRMA) TRACKING",
    ),
]

MUTASYONLAR += [
    (
        "x38-yardimci-olcek-disi",
        lambda: kaynak(".skHarfAraligi(2.7)"),
        # X25'in 30 yeri `.tracking(` desenini terk etti; ölçek dışı değer yardımcıdan da doğabilmeli GÖRÜLMELİ.
        "T5 — `skHarfAraligi(2.7)` ölçek dışı harf aralığıdır",
        "T5 ÖLÇEK DIŞI HARF ARALIĞI",
    ),
    (
        "x38-yardimci-negatif",
        lambda: kaynak(".skHarfAraligi(-0.5)"),
        "T6 — `skHarfAraligi(-0.5)` sıkıştırmadır",
        "T6 NEGATİF (SIKIŞTIRMA) TRACKING",
    ),
    (
        "x38-desen-eski",
        lambda: yaz('re.compile(r"\\.(?:tracking)\\(\\s*(-?\\d+(?:\\.\\d+)?)\\s*\\)")',
                    're.compile(r"\\.(?:tracking|skHarfAraligi)\\(\\s*(-?\\d+(?:\\.\\d+)?)\\s*\\)")'),
        # 549/X25 öncesi desen: yardımcı görünmez → vakum söylemeli.
        "V5 — desen `skHarfAraligi`yi okumazsa 28 harf aralığı sessizce düşer",
        "VAKUM V5",
    ),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (yaz("def olcum(", "def olc("),
             NOBET.write_text(NOBET.read_text(encoding="utf-8").replace("olc([", "olcum(["),
                              encoding="utf-8")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = NOBET.read_bytes()
    kaynak_yedek = KAYNAK_MUTANT.read_bytes()
    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = False
    m0 = False
    try:
        kod, cikti = kos()
        m0 = kod == 0
        satirlar.append(f"M0 (mutasyonsuz)          → exit {kod}  {'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + cikti.strip()[-400:])

        for ad, uygula, yasa, iz in MUTASYONLAR:
            NOBET.write_bytes(yedek)
            KAYNAK_MUTANT.write_bytes(kaynak_yedek)
            oncesi = NOBET.read_bytes() + KAYNAK_MUTANT.read_bytes()
            uygula()
            if NOBET.read_bytes() + KAYNAK_MUTANT.read_bytes() == oncesi:
                satirlar.append(f"{ad:<26} → 🔴 KOŞUCU HATASI: dosya HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos()
            gordu = iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<26} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}   [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:500])

        NOBET.write_bytes(yedek)
        KAYNAK_MUTANT.write_bytes(kaynak_yedek)
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos()
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<26} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        NOBET.write_bytes(yedek)
        KAYNAK_MUTANT.write_bytes(kaynak_yedek)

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
