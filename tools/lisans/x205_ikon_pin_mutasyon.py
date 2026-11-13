#!/usr/bin/env python3
"""X205 UZAK İKON SABİT COMMIT — mutasyon koşusu (2026-11-13) · tools/lisans/x205_ikon_pin_guard.py

Geçici kopyada (`CryptoHighway` Swift dosyaları + `tools/lisans/kayit.json`) bozulur; nöbet `SK_X205_KOK=<kopya>`
ile koşar ve beklenen yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/lisans/x205_ikon_pin_guard.py"
SRV = "CryptoHighway/Service/CoinIcon/CoinIconService.swift"
KAY = "tools/lisans/kayit.json"
SHA = "1a63530be6e374711a8554f31b17e4cb92c25fa5"
GH = "cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@"
YENI_SATIR = "    static let ek = \"{}\"\n}}\n"


def ekle(adres: str):
    return (SRV, "        return URL(string: \"\\(Self.base)/\\(base).png\")\n    }\n}\n",
            "        return URL(string: \"\\(Self.base)/\\(base).png\")\n    }\n" + YENI_SATIR.format(adres))


def kayit_bozul(fn):
    def f(kok: Path) -> bool:
        p = kok / KAY
        d = json.loads(p.read_text(encoding="utf-8"))
        fn(d)
        p.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        return True
    return f


def metin(dosya, eski, yeni):
    def f(kok: Path) -> bool:
        p = kok / dosya
        s = p.read_text(encoding="utf-8")
        if s.count(eski) != 1:
            return False
        p.write_text(s.replace(eski, yeni), encoding="utf-8")
        return True
    return f


MUTANTLAR = [
    ("M1 adres @master'a döner", metin(SRV, GH + SHA, GH + "master"), "P1"),
    ("M2 adres @main", metin(SRV, GH + SHA, GH + "main"), "P1"),
    ("M3 adres @latest", metin(SRV, GH + SHA, GH + "latest"), "P1"),
    ("M4 adres etiket sürümüne (0.18.1) bağlanır", metin(SRV, GH + SHA, GH + "0.18.1"), "P1"),
    ("M5 adres sürümsüz (varsayılan dal)", metin(SRV, GH + SHA, "cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons"), "P1"),
    ("M6 ikinci dosyada ham GitHub master adresi", metin(*ekle("https://raw.githubusercontent.com/spothq/cryptocurrency-icons/master/32/color")), "P1"),
    ("M7 kod commit'i değişir, kayıt değişmez", metin(SRV, GH + SHA, GH + "0" * 40), "P2"),
    ("M8 kayıtta uzak satırı yok", kayit_bozul(lambda d: d.pop("uzak")), "P2"),
    ("M9 kayıt lisansı yanlış", kayit_bozul(lambda d: d["uzak"][0].update(lisans="MIT")), "P2"),
    ("M10 kayıt commit'i farklı", kayit_bozul(lambda d: d["uzak"][0].update(commit="f" * 40)), "P2"),
    ("M11 kayıt kaynağı başka commit", kayit_bozul(lambda d: d["uzak"][0].update(kaynak="https://github.com/spothq/cryptocurrency-icons")), "P2"),
    ("M12 CoinIconService yok", lambda kok: (kok / SRV).unlink() or True, "V1"),
    ("M13 kayıt bozuk JSON", lambda kok: (kok / KAY).write_text("{", encoding="utf-8") or True, "V1"),
]

KONTROLLER = [
    ("K1 yorumdaki @master adresi sayılmaz", metin(SRV, "struct CoinIconService {\n",
        "// eski: https://cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@master/32/color\nstruct CoinIconService {\n")),
    ("K2 başka sha'lı ek adres yeşil", metin(*ekle("https://cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@" + SHA + "/128/color"))),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X205_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)
    (hedef / KAY).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(KOK / KAY, hedef / KAY)


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x205-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, boz, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not boz(d):
                print(f"  ✕ {ad}: çapa bulunamadı")
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += rc == istenen
        for ad, boz in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not boz(d):
                print(f"  ✕ {ad}: çapa bulunamadı")
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} (rc={rc})")
            ok += rc == 0
    print(f"{'✅' if ok == toplam else '🔴'} x205_ikon_pin mutasyon {ok}/{toplam}")
    return 0 if ok == toplam else 1


raise SystemExit(main())
