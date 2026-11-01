#!/usr/bin/env python3
"""
MUTASYON SINAVI — süitte koşan YAZICILAR salt-okur mu (2026-11-01, KUYRUK · orkestra 938ef051)

`nobetler.sh` `sys.exit(main())` taşıyan her betiği nöbet sayıp ÇIPLAK koşar. Dört yazıcı (indirici / mandal)
+ 11 mandal nöbeti (d1, ortak `tools/ortak/yazim_kapisi.py`) bu yüzden süit içinde ağaca yazıyordu; kural artık: yazım YALNIZ `--yaz` ile. Bu sınav her yazıcı için,
deponun GEÇİCİ kopyasında, yazmayı gerektiren bir durum kurar ve üç koşu yapar:
  K   `--yaz` yok          → çıkış ≠ 0 ve hedef dosya BAYT BAYT aynı (salt-okur 🔴, komutu söyler)
  K2  `--yaz` var          → hedef dosya yazılır (indirici/mandal hâlâ çalışıyor)
  M   kapı bozulur (mutant), `--yaz` yok → hedef dosya YAZILIR — kapının tuttuğu şey gerçek
Ek olarak `nobetler.sh`in ağaç parmak izi bloğu metin olarak çivilenir (koşuyu dinamik ölçen son çare).

⚠ Nöbet DEĞİLDİR (kopya kurar, yazıcı koşturur); kuyruğu `raise SystemExit`. Depoya YAZILMAZ.
"""
from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = "CryptoHighway/Localization"


def sha(p: Path) -> str | None:
    return hashlib.sha256(p.read_bytes()).hexdigest() if p.exists() else None


def satir_sil(p: Path, anahtar: str) -> None:
    s = p.read_text(encoding="utf-8").splitlines(keepends=True)
    kalan = [l for l in s if not l.lstrip().startswith(f'"{anahtar}"')]
    assert len(kalan) == len(s) - 1, f"{p.name}: {anahtar} satırı tek değil"
    p.write_text("".join(kalan), encoding="utf-8")


def kopya(td: Path) -> None:
    yok = shutil.ignore_patterns(".kaynak-onbellek", "__pycache__", ".nobet-sureleri.txt", "*.xcassets")
    for d in ("CryptoHighway", "ContentPacks", "tools"):
        shutil.copytree(KOK / d, td / d, ignore=yok, symlinks=True)


# (ad, betik, argümanlar, kur(td) → hedef, kapı çapası, mutant)
VAKALAR = [
    ("hat_ocagi_dizeleri", "tools/i18n/hat_ocagi_dizeleri.py", [],
     lambda td: (satir_sil(td / LOC / "en.lproj/Localizable.strings", "identity.depth.title"),
                 td / LOC / "en.lproj/Localizable.strings")[1],
     "        elif not YAZ:\n", "        elif False:\n"),
    ("set_merdiveni_dizeleri", "tools/i18n/set_merdiveni_dizeleri.py", [],
     lambda td: (satir_sil(td / LOC / "en.lproj/Localizable.strings", "identity.ladder.header"),
                 td / LOC / "en.lproj/Localizable.strings")[1],
     "        if not YAZ:\n", "        if False:\n"),
    ("offscreen_census", "tools/perf/offscreen_census.py", [],
     lambda td: ((td / "tools/perf/offscreen_baseline.txt").unlink(), td / "tools/perf/offscreen_baseline.txt")[1],
     '    yaz = "--yaz" in argv\n', "    yaz = True\n"),
    ("strings_doctor", "tools/i18n/strings_doctor.py", ["--strict"],
     lambda td: ((td / "tools/i18n/c5_baseline.txt").unlink(), td / "tools/i18n/c5_baseline.txt")[1],
     'YAZ = "--yaz" in sys.argv\n', "YAZ = True\n"),
    # d1 (iniş denetimi c64566a9): 11 mandal nöbeti ortak `yazim_kapisi` ile — temsilci: taban 5 yukarıda → mandal iner
    ("metin_kademesi_guard", "tools/numbers/metin_kademesi_guard.py", [],
     lambda td: (taban_artir(td / "tools/numbers/metin_kademesi_taban.txt", 5), td / "tools/numbers/metin_kademesi_taban.txt")[1],
     "yazim_kapisi.kur()\n", "\n"),
    # d2: `--ilk-olcum` taban VARKEN yazamaz (eskiden kapıyı bütünüyle açıyordu); mutant eski muafiyeti geri koyar
    ("metin_kademesi_ilk_olcum", "tools/numbers/metin_kademesi_guard.py", ["--ilk-olcum"],
     lambda td: (taban_artir(td / "tools/numbers/metin_kademesi_taban.txt", 5), td / "tools/numbers/metin_kademesi_taban.txt")[1],
     'if _kuruldu or "--yaz" in sys.argv:', 'if _kuruldu or "--yaz" in sys.argv or "--ilk-olcum" in sys.argv:',
     "tools/ortak/yazim_kapisi.py"),
]

MANDAL_NOBETLERI = ("alt_serit_borcu", "dinamik_tip", "metin_kademesi", "haptik_ayari", "kanon_hex", "kanon_disi_hex",
                    "rdl_alert", "rdl_token", "bicim_dili", "hareket_dili", "kap_zemini",
                    # d2 (iniş denetimi ikinci tur): ilk turun 11 sayımı 3 eksikti
                    "tus_grameri", "renk_rolu", "../yesil_kapsami")


def taban_artir(p: Path, n: int) -> None:
    ilk, *kalan = p.read_text(encoding="utf-8").split("\n", 1)
    p.write_text("\n".join([str(int(ilk.split()[0]) + n), *kalan]), encoding="utf-8")


def kos(td: Path, betik: str, args: list[str]) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(td / betik), *args], capture_output=True, text=True, cwd=td, timeout=900)
    return r.returncode, r.stdout[-400:] + r.stderr[-200:]


def main() -> int:
    kotu = 0
    nob = (KOK / "tools/nobetler.sh").read_text(encoding="utf-8")
    for capa in ('AGAC_ONCE="$(agac_izi)"', 'AGAC_SONRA="$(agac_izi)"', 'BASARISIZ+=("SÜİT-AĞACI-DEĞİŞTİ")',
                 "git ls-files -o --exclude-standard -z"):
        if capa not in nob:
            print(f"🔴 nobetler.sh ağaç parmak izi çapası yok: {capa}")
            kotu += 1
    for m in MANDAL_NOBETLERI:
        g = (KOK / f"tools/numbers/{m}_guard.py").read_text(encoding="utf-8")
        if not any(l.strip() == "yazim_kapisi.kur()" for l in g.splitlines()):
            print(f"🔴 {m}_guard: `yazim_kapisi.kur()` çağrısı yok — süitte mandal yazar")
            kotu += 1
    # d2 I: taban YOKKEN `--ilk-olcum` kurar (çıkış 0), bayraksız kuramaz (çıkış 1, dosya yok)
    with tempfile.TemporaryDirectory(prefix="yazici-ilk-") as t:
        td = Path(t)
        kopya(td)
        tb = td / "tools/numbers/metin_kademesi_taban.txt"
        tb.unlink()
        rc0, _ = kos(td, "tools/numbers/metin_kademesi_guard.py", [])
        ok_i0 = rc0 != 0 and not tb.exists()
        print(f"{'✅' if ok_i0 else '🔴'} ilk ölçüm I0 bayraksız, taban yok: çıkış {rc0}, taban {'yok' if not tb.exists() else 'KURULDU'}")
        rc1, _ = kos(td, "tools/numbers/metin_kademesi_guard.py", ["--ilk-olcum"])
        ok_i1 = rc1 == 0 and tb.exists()
        print(f"{'✅' if ok_i1 else '🔴'} ilk ölçüm I1 --ilk-olcum, taban yok: çıkış {rc1}, taban {'kuruldu' if tb.exists() else 'YOK'}")
        kotu += (not ok_i0) + (not ok_i1)
    for ad, betik, args, kur, capa, mutant, *mdosya in VAKALAR:
        with tempfile.TemporaryDirectory(prefix=f"yazici-{ad}-") as t:
            td = Path(t)
            kopya(td)
            hedef = kur(td)
            once = sha(hedef)
            rc, out = kos(td, betik, args)
            ok_k = rc != 0 and sha(hedef) == once
            print(f"{'✅' if ok_k else '🔴'} {ad} K  salt-okur: çıkış {rc}, hedef {'aynı' if sha(hedef) == once else 'DEĞİŞTİ'}")
            if not ok_k:
                print("   " + out.strip().replace("\n", "\n   ")[:400])
            rc2, out2 = kos(td, betik, [*args, "--yaz"])
            ok_k2 = sha(hedef) != once
            print(f"{'✅' if ok_k2 else '🔴'} {ad} K2 --yaz: çıkış {rc2}, hedef {'yazıldı' if ok_k2 else 'YAZILMADI'}")
        with tempfile.TemporaryDirectory(prefix=f"yazici-{ad}-m-") as t:
            td = Path(t)
            kopya(td)
            hedef = kur(td)
            once = sha(hedef)
            b = td / (mdosya[0] if mdosya else betik)
            metin = b.read_text(encoding="utf-8")
            if metin.count(capa) != 1:
                print(f"⚪ {ad} M  kapı çapası {metin.count(capa)} kez (1 olmalı) — mutant kurulamadı")
                kotu += 1
                continue
            b.write_text(metin.replace(capa, mutant), encoding="utf-8")
            kos(td, betik, args)
            ok_m = sha(hedef) != once
            print(f"{'✅' if ok_m else '🔴'} {ad} M  kapı bozuk, --yaz yok: hedef {'YAZILDI (kapı gerçek)' if ok_m else 'yazılmadı — sınav kör'}")
        kotu += (not ok_k) + (not ok_k2) + (not ok_m)
    n = 3 * len(VAKALAR) + 4 + len(MANDAL_NOBETLERI) + 2
    print(f"{'✅' if kotu == 0 else '🔴'} YAZICI SALT-OKUR MUTASYON {n - kotu}/{n}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
