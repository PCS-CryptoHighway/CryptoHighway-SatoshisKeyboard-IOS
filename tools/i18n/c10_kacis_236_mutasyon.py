#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `strings_doctor` C10 kaçış + alt satır kör noktası (Blok 236)

Blok 218 gözle buldu: ProSearchView:135 `description: "…market.\\n You can't…"`
TR cihazda İngilizce basıyordu, C10 0 diyordu. İki kör nokta:
  1. literal gövdesi `[^"\\\\]` — kaçış (`\\n`, `\\'`) taşıyan dize hiç eşleşmiyordu;
  2. parametre satır sonunda (`text:`), literal bir alt satırda.

Her mutasyon kalıbı kaynağa YAZAR ve:
  · yeni doktorun onu ADIYLA söylediğini (exit ≠ 0 + beklenen iz),
  · taban doktorun (`2fc7dabd`, dalın çıktığı yer) onu KAÇIRDIĞINI (exit 0)
    aynı satırda gösterir — "kapı genişledi" iddiasının kanıtı budur.
  · H — enterpolasyonlu literal (`\\(`) C10 sayısını DEĞİŞTİRMEMELİ: o sınıf
    C11/C13'ün; içeri alınca telemetri gürültüsü geliyordu (ölçüldü, 6 site).

⚠ Her koşudan sonra dokunulan bütün dosyalar (c*_baseline.txt dahil) bayt
  bayt geri konur; taban doktor kopyası koşu bitince silinir.
⚠ Bu bir KOŞUCUdur, nöbet değil — ana çağrı kuyruğu bilerek ayrık yazılı.
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
TABAN_COMMIT = "2fc7dabd"
DOKTOR = BURASI / "strings_doctor.py"
ESKI_DOKTOR = BURASI / "_taban236_strings_doctor.py"
CH = KOK / "CryptoHighway"
PRO = CH / "View/Main/Pro/ProSearchView.swift"
KALDIRAC = CH / "Components/Market/LeverageWarningSheet.swift"
TABANLAR = sorted(BURASI.glob("c*_baseline.txt"))
KORUNAN = [DOKTOR, PRO, KALDIRAC, *TABANLAR]
C10_SAYI = re.compile(r"C10 GÖRÜNÜR PARAMETREDE ÇEVİRİSİZ NESİR — CIRCIR: (\d+)")


def kos(hedef: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(hedef), "--strict", "--tam"],
                       capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def c10(cikti: str) -> int:
    m = C10_SAYI.search(cikti)
    return int(m.group(1)) if m else -1


def degistir(dosya: Path, eski: str, yeni: str) -> None:
    t = dosya.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({dosya.name}): {eski[:60]}"
    dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


# (ad, değişen dosya, uygula, yasa, beklenen iz)
MUTASYONLAR = [
    ("prosearch-kalibi", PRO,
     lambda: degistir(PRO, 'title: AppLocale.t("market.delete.title"),',
                      'title: "This will remove your listing from the market.\\n You can\'t undo this action.",'),
     "kaçışlı EN literal görünür parametrede (ProSearchView kalıbı)",
     'ProSearchView.swift:134 "This will remove your listing'),
    ("kacis-kesme", PRO,
     lambda: degistir(PRO, 'title: AppLocale.t("market.delete.title"),',
                      'title: "Delete \\"this\\" listing for good",'),
     "kaçışlı tırnak `\\\"` taşıyan EN literal",
     'ProSearchView.swift:134 "Delete \\"this\\" listing'),
    ("alt-satir", KALDIRAC,
     lambda: degistir(KALDIRAC, 'text: AppLocale.t("market.leverage.simulatedStats")',
                      'text:\n                            "Trading here moves only virtual money"'),
     "parametre satır sonunda, literal alt satırda",
     '"Trading here moves only virtual money"'),
]

# H — enterpolasyon C10'a GİRMEZ (C11/C13'ün işi): C10 sayısı M0 ile aynı kalmalı.
KONTROL = ("H-enterpolasyon", PRO,
           lambda: degistir(PRO, 'title: AppLocale.t("market.delete.title"),',
                            'title: "\\(item.id) will leave the market now",'),
           "enterpolasyonlu literal C10 sayısını değiştirmez")


def main() -> int:
    yedek = {p: p.read_bytes() for p in KORUNAN}
    r = subprocess.run(["git", "show", f"{TABAN_COMMIT}:tools/i18n/strings_doctor.py"],
                       capture_output=True, text=True, cwd=str(KOK), check=True)
    ESKI_DOKTOR.write_text(r.stdout, encoding="utf-8")

    def geri_koy() -> None:
        for p, b in yedek.items():
            p.write_bytes(b)

    satirlar: list[str] = []
    gorulen = kacan_taban = 0
    kontrol_ok = m0 = False
    try:
        k0, c0 = kos(DOKTOR)
        geri_koy()
        m0_c10 = c10(c0)
        m0 = k0 == 0 and m0_c10 >= 0
        satirlar.append(f"M0 (mutasyonsuz)       → doktor exit {k0} · C10 {m0_c10}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + c0.strip()[-400:])

        for ad, dosya, uygula, yasa, iz in MUTASYONLAR:
            geri_koy()
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<22} → 🔴 KOŞUCU HATASI: {dosya.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos(DOKTOR)
            gordu = kod != 0 and iz in cikti
            gorulen += 1 if gordu else 0
            geri_koy()
            uygula()
            ek, eski_cikti = kos(ESKI_DOKTOR)
            kacti = ek == 0 and iz not in eski_cikti     # taban sayıyı da, izi de görmemeli
            kacan_taban += 1 if kacti else 0
            satirlar.append(f"{ad:<22} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  [{yasa}]"
                            f"  · taban {TABAN_COMMIT}: exit {ek} "
                            f"{'(KAÇIRDI ✓)' if kacti else '(gördü — kör nokta DEĞİL)'}")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])

        geri_koy()
        ad, dosya, uygula, yasa = KONTROL
        uygula()
        _, cikti = kos(DOKTOR)
        h_c10 = c10(cikti)
        kontrol_ok = h_c10 == m0_c10
        satirlar.append(f"{ad:<22} → C10 {h_c10} (M0 {m0_c10})  "
                        f"{'🟢 DEĞİŞMEDİ (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        geri_koy()
        ESKI_DOKTOR.unlink(missing_ok=True)

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"taban doktor {kacan_taban}/{len(MUTASYONLAR)} kör noktayı KAÇIRDI · "
                    f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}")
    print("\n".join(satirlar))
    ok = gorulen == kacan_taban == len(MUTASYONLAR) and kontrol_ok and m0
    return 0 if ok else 1


_kod = main()
sys.exit(_kod)
