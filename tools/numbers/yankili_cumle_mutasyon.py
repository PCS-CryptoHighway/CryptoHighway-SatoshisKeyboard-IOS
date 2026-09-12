#!/usr/bin/env python3
"""YANKILI CÜMLE NÖBETİNİN MUTASYON SINAVI.

Bir nöbet YEŞİL olduğu için doğru değildir; KIRMIZI OLABİLDİĞİ için doğrudur.
Bu koşucu nöbeti kendi yasalarından kırar ve her mutasyonun KENDİ yasasını
kırdığını gösterir.

⚠ BU DOSYA `sys.exit(main())` KUYRUĞU TAŞIMAZ. O desen `nobetler.sh`in
  KEŞİF imzasıdır; bir mutasyon koşucusu o imzayı taşırsa nöbet listesine
  girer ve süit kendi sınavını nöbet sanır.

⚠ KOPYA ÜSTÜNDE ÇALIŞIR: gerçek `Localization` ağacı bir geçici dizine
  kopyalanır, mutasyon ORADA yapılır. Depo ağacına yazılmaz — düşen bir
  koşum kirli bir ağaç bırakmaz.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/yankili_cumle_guard.py"
KAYNAK = KOK / "CryptoHighway/Localization"


def kos(kok: Path) -> tuple[int, str]:
    """Nöbeti SAHNEDEKİ KOPYASIYLA koşar.

    ⚠ İLK YAZIMDA BU SATIR YANLIŞTI ve sınav sessizce YALAN SÖYLEDİ: depo
      içindeki ASIL nöbet dosyası `cwd` değiştirilerek koşuluyordu. Nöbet
      kökünü `Path(__file__)` üzerinden bulduğu için `cwd`yi hiç dinlemedi
      ve her mutasyonda AYNI sayıyı bastı (32 tablo · 1166 kayıt) — tablolar
      silinen mutasyonda bile. Yani sahne kurulup hiç kullanılmadı; aracın
      başarısızlığı başarısıyla aynı şekle sahipti.
    """
    p = subprocess.run([sys.executable, str(kok / "tools/numbers" / NOBET.name)],
                       cwd=str(kok), capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def sahne() -> Path:
    """Nöbetin görebileceği en küçük ağacı kurar (kaynak + ortak modül)."""
    d = Path(tempfile.mkdtemp(prefix="yankili-"))
    (d / "tools/numbers").mkdir(parents=True)
    (d / "tools/ortak").mkdir(parents=True)
    shutil.copy(NOBET, d / "tools/numbers" / NOBET.name)
    for f in (KOK / "tools/ortak").glob("*.py"):
        shutil.copy(f, d / "tools/ortak" / f.name)
    (d / "CryptoHighway").mkdir()
    shutil.copytree(KAYNAK, d / "CryptoHighway/Localization")
    return d


def ekle(kok: Path, dosya: str, satir: str) -> None:
    p = kok / "CryptoHighway/Localization" / dosya
    p.write_text(p.read_text(encoding="utf-8").rstrip("\n") + "\n" + satir + "\n",
                 encoding="utf-8")


MUTASYONLAR = [
    ("M1 · Y1 önek (EN)", "🔴", lambda d: ekle(
        d, "en.lproj/Proving.strings",
        '"proving.echo.test" = "The ledger writes what happened here.";\n'
        '"proving.echo.long" = "The ledger writes what happened here. '
        'And it does not come off.";')),
    ("M2 · Y1 önek (TR)", "🔴", lambda d: ekle(
        d, "tr.lproj/Sicil.strings",
        '"sicil.echo.test" = "Bu raf ne yaptığını olduğu gibi yazar.";\n'
        '"sicil.echo.long" = "Bu raf ne yaptığını olduğu gibi yazar. '
        've bir daha silmez.";')),
    ("M3 · Y2 vakum (tablolar silinir)", "🔴", lambda d: [
        f.unlink() for f in (d / "CryptoHighway/Localization/en.lproj").glob("*.strings")]),
    ("M4 · Y1 ortak tablo muafiyeti ÇALIŞIYOR", "🟢", lambda d: ekle(
        d, "en.lproj/Localizable.strings",
        '"kontrol.echo.test" = "This alert explains the situation.";\n'
        '"kontrol.echo.long" = "This alert explains the situation. In detail.";')),
    ("M5 · KONTROL: kısa etiket öneki (eşik altı)", "🟢", lambda d: ekle(
        d, "en.lproj/Sefer.strings",
        '"sefer.kisa.a" = "WRITTEN";\n'
        '"sefer.kisa.b" = "WRITTEN TODAY";')),
]


def main() -> int:
    print("═══ YANKILI CÜMLE — MUTASYON SINAVI ═══")
    taban = sahne()
    kod, cikti = kos(taban)
    print(f"M0 (mutasyonsuz)                          → çıkış {kod}  {cikti.splitlines()[-1]}")
    shutil.rmtree(taban)
    if kod != 0:
        print("🔴 M0 YEŞİL DEĞİL — mutasyon sınavı anlamsız.")
        return 1

    gecen = 0
    for ad, beklenen, mutasyon in MUTASYONLAR:
        d = sahne()
        mutasyon(d)
        kod, cikti = kos(d)
        shutil.rmtree(d)
        gercek = "🔴" if kod != 0 else "🟢"
        tuttu = gercek == beklenen
        gecen += tuttu
        son = cikti.splitlines()[-1] if cikti else "(çıktı yok)"
        print(f"{'✓' if tuttu else '✗'} {ad:42s} bekleniyor {beklenen} · gerçek {gercek}  {son[:70]}")

    print(f"═══ {gecen}/{len(MUTASYONLAR)} ═══")
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
