#!/usr/bin/env python3
"""
TEK ATIŞ HESAP NÖBETİ — MUTASYON SINAVI

Her mutasyon KENDİ yasasını kırmalı. Nöbet SAHNELENMİŞ kopyadan koşar;
depodaki nöbeti çağırmak bütün mutasyonlarda aynı sayıyı üreten sessiz bir
yalan doğurur.

⚠ BU DOSYA BİR NÖBET DEĞİLDİR: keşif deseni (`sys.exit(main())`) KULLANILMAZ.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).resolve().parent / "tek_atis_hesap_guard.py"
SAHNE = Path(os.environ.get("CLAUDE_JOB_DIR", "/tmp")) / "tmp" / "tek-atis-mutasyon"


def sahnele(ad: str) -> Path:
    hedef = SAHNE / ad
    if hedef.exists():
        shutil.rmtree(hedef)
    (hedef / "tools" / "numbers").mkdir(parents=True)
    shutil.copytree(KOK / "tools" / "ortak", hedef / "tools" / "ortak")
    shutil.copy2(NOBET, hedef / "tools" / "numbers" / NOBET.name)
    for kaynak in (KOK / "CryptoHighway").rglob("*.swift"):
        bagil = kaynak.relative_to(KOK)
        (hedef / bagil).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(kaynak, hedef / bagil)
    return hedef


def kos(kutu: Path) -> tuple[int, str]:
    s = subprocess.run([sys.executable, str(kutu / "tools" / "numbers" / NOBET.name)],
                       capture_output=True, text=True)
    return s.returncode, (s.stdout + s.stderr).strip()


def tetikleri_sok(kutu: Path, bagil: str) -> None:
    """Dosyadaki her `.onChange(of:` çağrısını etkisizleştir (ad değiştir)."""
    p = kutu / bagil
    s = p.read_text(encoding="utf-8")
    n = s.count(".onChange(of:")
    if n == 0:
        raise SystemExit(f"çıpa yok: {bagil} içinde .onChange(of: yok")
    p.write_text(s.replace(".onChange(of:", ".onReceiveNothing(of:"), encoding="utf-8")


def main() -> int:
    satirlar: list[str] = []
    basarili = toplam = 0

    def kaydet(ad: str, yasa: str, kod: int, cikti: str, kirmizi_bekle: bool) -> None:
        nonlocal basarili, toplam
        toplam += 1
        kirmizi = kod != 0
        tamam = kirmizi == kirmizi_bekle and (not kirmizi_bekle or yasa in cikti)
        basarili += 1 if tamam else 0
        satirlar.append(
            f"{'✅' if tamam else '❌'} {ad:<38} bekle={'🔴' if kirmizi_bekle else '✅'} "
            f"al={'🔴' if kirmizi else '✅'} yasa={yasa}\n"
            f"     {cikti.splitlines()[0][:150] if cikti else '(çıktı yok)'}")

    # KONTROL
    k = sahnele("kontrol")
    kod, cikti = kos(k)
    kaydet("KONTROL (mutasyonsuz)", "", kod, cikti, False)

    # M1 · rozet ızgarasının tetikleri söküldü (2026-09-13'ün gerçek kusuru)
    k = sahnele("m1")
    tetikleri_sok(k, "CryptoHighway/View/Main/Achievements/AchievementsView.swift")
    kod, cikti = kos(k)
    kaydet("M1 rozet ızgarası tetiksiz", "Y1", kod, cikti, True)

    # M2 · profildeki ÖZET KART tetiksiz (build 206'da kapatılan ikiz)
    k = sahnele("m2")
    tetikleri_sok(k, "CryptoHighway/Components/Profile/AchievementsTeaserCard.swift")
    kod, cikti = kos(k)
    kaydet("M2 özet kart tetiksiz (ikiz)", "Y1", kod, cikti, True)

    # M3 · kahraman kartı tetiksiz
    k = sahnele("m3")
    tetikleri_sok(k, "CryptoHighway/NewComponents/Activity/CharacterHeroCard.swift")
    kod, cikti = kos(k)
    kaydet("M3 kahraman kartı tetiksiz", "Y1", kod, cikti, True)

    # M4 · VAKUM: çapa adı değişti, nöbet KÖR olduğunu söylemeli
    k = sahnele("m4")
    for p in (k / "CryptoHighway").rglob("*.swift"):
        t = p.read_text(encoding="utf-8")
        if "signalVM: signalVM" in t:
            p.write_text(t.replace("signalVM: signalVM", "sinyal: signalVM"), encoding="utf-8")
    kod, cikti = kos(k)
    kaydet("M4 çapa yeniden adlandırıldı (vakum)", "Y2", kod, cikti, True)

    karne = ("TEK ATIŞ HESAP — MUTASYON KARNESİ\n" + "=" * 72 + "\n"
             + "\n".join(satirlar) + f"\n{'=' * 72}\n{basarili}/{toplam} geçti\n")
    print(karne)
    hedef = KOK / "karne" / "tek-atis-hesap"
    hedef.mkdir(parents=True, exist_ok=True)
    (hedef / "mutasyon.txt").write_text(karne, encoding="utf-8")
    print(f"→ {hedef / 'mutasyon.txt'}")
    return 0 if basarili == toplam else 1


_kod = main()
sys.exit(_kod)
