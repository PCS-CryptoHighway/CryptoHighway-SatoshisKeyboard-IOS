#!/usr/bin/env python3
"""HAM KOD NÖBETİNİN MUTASYON SINAVI.

⚠ Bu dosya keşif imzasını TAŞIMAZ — kuyruğu bilerek parçalıdır.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/ham_kod_guard.py"
KAYNAK = KOK / "CryptoHighway/Localization"


def sahne() -> Path:
    d = Path(tempfile.mkdtemp(prefix="hamkod-"))
    (d / "tools/numbers").mkdir(parents=True)
    (d / "tools/ortak").mkdir(parents=True)
    shutil.copy(NOBET, d / "tools/numbers" / NOBET.name)
    for f in (KOK / "tools/ortak").glob("*.py"):
        shutil.copy(f, d / "tools/ortak" / f.name)
    (d / "CryptoHighway").mkdir()
    shutil.copytree(KAYNAK, d / "CryptoHighway/Localization")
    return d


def kos(d: Path):
    p = subprocess.run([sys.executable, str(d / "tools/numbers" / NOBET.name)],
                       cwd=str(d), capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def ekle(d: Path, dosya: str, satir: str) -> None:
    p = d / "CryptoHighway/Localization" / dosya
    p.write_text(p.read_text(encoding="utf-8").rstrip("\n") + "\n" + satir + "\n",
                 encoding="utf-8")


MUTASYONLAR = [
    ("M1 · öge kodu (EN)", "🔴", lambda d: ekle(
        d, "en.lproj/Localizable.strings", '"mut.kod.a" = "You receive ITM_007 at +0.";')),
    ("M2 · sezon kodu (TR)", "🔴", lambda d: ekle(
        d, "tr.lproj/Localizable.strings", '"mut.kod.b" = "season_4 kademesi açıldı.";')),
    ("M3 · sarf kodu (EN)", "🔴", lambda d: ekle(
        d, "en.lproj/Localizable.strings", '"mut.kod.c" = "3x REFINEMENT_BOOST_SCROLL";')),
    ("M4 · büyük harfli kod (EN)", "🔴", lambda d: ekle(
        d, "en.lproj/Localizable.strings", '"mut.kod.d" = "Granted: LFA_DROP_BONUS today.";')),
    ("M5 · Y2 vakum: EN tabloları silinir", "🔴", lambda d: [
        f.unlink() for f in (d / "CryptoHighway/Localization/en.lproj").glob("*.strings")]),
    ("M6 · KONTROL: masum cümle", "🟢", lambda d: ekle(
        d, "en.lproj/Localizable.strings", '"mut.kod.e" = "You receive a Chaos Blade at +0.";')),
    ("M7 · KONTROL: kısa büyük harf (eşik altı)", "🟢", lambda d: ekle(
        d, "en.lproj/Localizable.strings", '"mut.kod.f" = "P1X and GOLD are in-game only.";')),
]


def main() -> int:
    print("═══ HAM KOD — MUTASYON SINAVI ═══")
    d = sahne()
    kod, cikti = kos(d)
    shutil.rmtree(d)
    print(f"M0 (mutasyonsuz)                        → çıkış {kod}  {cikti.splitlines()[-1][:70]}")
    if kod != 0:
        print("🔴 M0 YEŞİL DEĞİL — sınav anlamsız.")
        return 1

    gecen = 0
    for ad, beklenen, mut in MUTASYONLAR:
        d = sahne()
        mut(d)
        kod, cikti = kos(d)
        shutil.rmtree(d)
        gercek = "🔴" if kod != 0 else "🟢"
        tuttu = gercek == beklenen
        gecen += tuttu
        son = cikti.splitlines()[-1] if cikti else "(çıktı yok)"
        print(f"{'✓' if tuttu else '✗'} {ad:40s} bekleniyor {beklenen} · gerçek {gercek}  {son[:55]}")

    print(f"═══ {gecen}/{len(MUTASYONLAR)} ═══")
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
