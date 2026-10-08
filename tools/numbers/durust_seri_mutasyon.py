#!/usr/bin/env python3
"""
DÜRÜST SERİ NÖBETİ — MUTASYON SINAVI

Her mutasyon KENDİ yasasını kırmalı; kırmazsa yasa süstür.
Kontrol koşumu (mutasyonsuz kopya) YEŞİL olmalı — yoksa kırmızılar
mutasyondan değil ortamdan geliyordur.

⚠ NÖBET SAHNELENMİŞ KOPYADAN KOŞAR. Depodaki nöbeti çağırmak, bütün
  mutasyonlarda AYNI sayıyı üreten sessiz bir yalan doğurur (2026-09-12'de
  yaşandı: 32 tablo / 1166 kayıt, beş mutasyonda da aynı).

⚠ BU DOSYA BİR NÖBET DEĞİLDİR: keşif deseni (`sys.exit(main())`) KULLANILMAZ,
  yoksa `nobetler.sh` bunu bir kapı sanır.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).resolve().parent / "durust_seri_guard.py"
SAHNE = Path(os.environ.get("CLAUDE_JOB_DIR", "/tmp")) / "tmp" / "durust-seri-mutasyon"


def sahnele(ad: str) -> Path:
    """Ağacın nöbet için gereken kesitini temiz bir kopyaya al."""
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


def yaz(kutu: Path, bagil: str, eski: str, yeni: str) -> None:
    p = kutu / bagil
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        raise SystemExit(f"çıpa yok ({s.count(eski)} isabet): {bagil} « {eski[:60]} »")
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def sil_swift(kutu: Path, birak: int) -> None:
    """VAKUM sınavı: ağacın çoğunu sil — nöbet KÖR olduğunu söylemeli."""
    hepsi = sorted((kutu / "CryptoHighway").rglob("*.swift"))
    for p in hepsi[birak:]:
        p.unlink()


def main() -> int:
    satirlar: list[str] = []
    basarili = 0
    toplam = 0

    def kaydet(ad: str, yasa: str, kod: int, cikti: str, beklenen_kirmizi: bool) -> None:
        nonlocal basarili, toplam
        toplam += 1
        kirmizi = kod != 0
        tamam = kirmizi == beklenen_kirmizi and (not beklenen_kirmizi or yasa in cikti)
        basarili += 1 if tamam else 0
        satirlar.append(
            f"{'✅' if tamam else '❌'} {ad:<34} bekle={'🔴' if beklenen_kirmizi else '✅'} "
            f"al={'🔴' if kirmizi else '✅'} yasa={yasa}\n"
            f"     {cikti.splitlines()[0][:150] if cikti else '(çıktı yok)'}")

    # ── KONTROL · mutasyonsuz kopya YEŞİL olmalı ─────────────────────────
    k = sahnele("kontrol")
    kod, cikti = kos(k)
    kaydet("KONTROL (mutasyonsuz)", "", kod, cikti, False)

    # ── M1 · YASA-1 · gösterim geçidini sök ──────────────────────────────
    k = sahnele("m1")
    # TAKMA AD SINAVI: burada alan `p`ye bağlı (`let p = signalVM.signalProgress`),
    # yani mutasyon `p?.currentStreak` yazar. Nöbetin ilk hâli bu biçimi HİÇ
    # görmüyordu; bu mutasyon tam o körlüğü sınar.
    yaz(k, "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift",
        "let streak = DurustSeri.gosterilecek(\n            sayac: p?.currentStreak ?? 0, sonAktifISO: p?.lastActiveDate)",
        "let streak = p?.currentStreak ?? 0")
    kod, cikti = kos(k)
    kaydet("M1 geçit söküldü (üst şerit)", "Y1", kod, cikti, True)

    # ── M2 · YASA-1 · kahraman kartı ham okumaya döndü ───────────────────
    k = sahnele("m2")
    # sk-streak-okunamaz (2026-10-08): kart artık `Int?` döner (okunmadıysa nil →
    # "—"); geçit `p` takma adıyla tek satırda — mutasyon onu ham okumaya çevirir.
    yaz(k, "CryptoHighway/NewComponents/Activity/CharacterHeroCard.swift",
        "        return DurustSeri.gosterilecek(sayac: p.currentStreak, sonAktifISO: p.lastActiveDate)",
        "        return p.currentStreak")
    kod, cikti = kos(k)
    kaydet("M2 kahraman kartı ham okuma", "Y1", kod, cikti, True)

    # ── M3 · YASA-2 · sıfırlanan alan kalıcı hâl belirliyor ──────────────
    k = sahnele("m3")
    yaz(k, "CryptoHighway/ViewModel/AchievementsViewModel.swift",
        "                unlocked: streakPeak >= 365",
        "                unlocked: (signalVM.signalProgress?.currentStreak ?? 0) >= 365")
    kod, cikti = kos(k)
    kaydet("M3 rozet sıfırlanan alandan", "Y2", kod, cikti, True)

    # ── M4 · YASA-2b · kanıt çekirdeğine sıfırlanan alan giriyor ─────────
    k = sahnele("m4")
    yaz(k, "CryptoHighway/Components/Locker/KazanimDolabiView.swift",
        "            seri: signalVM.signalProgress?.longestStreak ?? 0,",
        "            seri: signalVM.signalProgress?.currentStreak ?? 0,")
    kod, cikti = kos(k)
    kaydet("M4 dolap sıfırlanan alandan", "Y2b", kod, cikti, True)

    # ── M5 · YASA-3 · ağaç budandı, tarama KÖR ───────────────────────────
    k = sahnele("m5")
    sil_swift(k, 40)
    kod, cikti = kos(k)
    kaydet("M5 ağaç budandı (vakum)", "Y3", kod, cikti, True)

    # ── M6 · YASA-3 · çapa yok edildi, nöbet yine KÖR demeli ─────────────
    # Nöbetin kendi çapası (`signalProgress?.currentStreak`) hiç kalmazsa
    # nöbet "temiz" değil "KÖR"dür — aracın başarısızlığı başarısına benzeyemez.
    k = sahnele("m6")
    for p in (k / "CryptoHighway").rglob("*.swift"):
        metin = p.read_text(encoding="utf-8")
        if "currentStreak" in metin:
            p.write_text(metin.replace("currentStreak", "streakNow"), encoding="utf-8")
    kod, cikti = kos(k)
    kaydet("M6 çapa yok edildi (vakum)", "Y3", kod, cikti, True)

    karne = (f"DÜRÜST SERİ — MUTASYON KARNESİ\n"
             f"{'=' * 72}\n" + "\n".join(satirlar) +
             f"\n{'=' * 72}\n{basarili}/{toplam} geçti\n")
    print(karne)
    hedef = KOK / "karne" / "durust-seri"
    hedef.mkdir(parents=True, exist_ok=True)
    (hedef / "mutasyon.txt").write_text(karne, encoding="utf-8")
    print(f"→ {hedef / 'mutasyon.txt'}")
    return 0 if basarili == toplam else 1


_kod = main()
sys.exit(_kod)
