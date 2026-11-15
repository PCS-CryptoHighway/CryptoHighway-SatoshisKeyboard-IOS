"""X313 KABUK + TRAIN — mutasyon koşusu (2026-11-15) · tools/numbers/x313_kabuk_train_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X313_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x313_kabuk_train_guard.py"
TPSL = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
P12 = "CryptoHighway/SK/Train/SKP12Parcalari.swift"
RAY = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"

MUTANTLAR = [
    ("M1 G27 SL ücreti yine etikette (iki satıra bölünmüş)", TPSL,
     'SKKotasyonSatiri(etiket: SKUcretSatiri.etiket() + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),\n                                         deger: SKUcretSatiri.deger(p.ucretSlP1x), degerRengi: SKUcretSatiri.renk(p.ucretSlP1x))',
     'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(p.ucretSlP1x))\n                                         + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: "")', "U"),
    ("M2 G27 TP ücreti değer sütununda değil", TPSL, "deger: SKUcretSatiri.deger(p.ucretTpP1x)", 'deger: ""', "U"),
    ("M3 P12 dolum ücreti etikette", P12,
     "SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: SKUcretSatiri.deger(d.ucretP1x), degerRengi: SKUcretSatiri.renk(d.ucretP1x))",
     'SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(d.ucretP1x)),\n                                 deger: "")', "U"),
    ("M4 G1 çip değişiminde ray kaymaz", RAY, ".onChange(of: etkinCip) { _, yeni in\n            if let yeni { ray.scrollTo(yeni, anchor: nil) }\n        }", "", "R"),
    ("M5 G1 değişimde ray başa döner", RAY, "if let yeni { ray.scrollTo(yeni, anchor: nil) }", "if let yeni { _ = yeni; ray.scrollTo(\"pil\", anchor: .leading) }", "R"),
    ("KONTROL yorum satırı", TPSL, "                        // X313 G27:", "                        // kontrol\n                        // X313 G27:", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X313_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x313-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
