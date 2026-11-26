#!/usr/bin/env python3
"""X259 24 SAAT ARALIĞI — mutasyon koşusu (2026-11-14) · tools/numbers/x259_24saat_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X259_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x259_24saat_guard.py"
SAF = "CryptoHighway/NewComponents/Crypto/SK24SaatAraligi.swift"
DEGER = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
MVM = "CryptoHighway/ViewModel/MarketViewModel.swift"
SERVIS = "CryptoHighway/Service/BackendService/MarketService.swift"

MUTANTLAR = [
    ("M1 düşük canlıya çekilmez", SAF, "min(dusuk, canli)", "dusuk", "D"),
    ("M2 yüksek canlıya çekilmez", SAF, "max(yuksek, canli)", "yuksek", "D"),
    ("M3 canlı yokken uçlar sıfırlanır (uydurma «—»)", SAF, "guard canli.isFinite, canli > 0 else { return Goruntu(dusuk: dusuk, yuksek: yuksek) }",
     "guard canli.isFinite, canli > 0 else { return Goruntu(dusuk: 0, yuksek: 0) }", "D"),
    ("M4 veri yokken düşük canlı olur (uydurma)", SAF, "dusuk.isFinite && dusuk > 0 ? min(dusuk, canli) : dusuk", "dusuk.isFinite && dusuk > 0 ? min(dusuk, canli) : canli", "D"),
    ("M5 NaN canlı geçer", SAF, "guard canli.isFinite, canli > 0", "guard canli > 0", "D"),
    ("M6 min/max yer değiştirir", SAF, "min(dusuk, canli)", "max(dusuk, canli)", "D"),
    ("M7 CoinValue ham yüksek yazar", DEGER, "formatPrice(aralik24.yuksek)", "formatPrice(high24)", "R"),
    ("M8 CoinValue ham düşük yazar", DEGER, "formatPrice(aralik24.dusuk)", "formatPrice(low24)", "R"),
    ("M9 kurulum canlı yerine değişimi alır", DEGER, "canli: price)", "canli: change)", "R"),
    ("M10 ikinci kurulum (iki yazar)", DEGER, "    private var aralik24: SK24SaatAraligi.Goruntu { SK24SaatAraligi.goster(dusuk: low24, yuksek: high24, canli: price) }\n",
     "    private var aralik24: SK24SaatAraligi.Goruntu { SK24SaatAraligi.goster(dusuk: low24, yuksek: high24, canli: price) }\n    private var aralik24b: SK24SaatAraligi.Goruntu { SK24SaatAraligi.goster(dusuk: low24, yuksek: high24, canli: price) }\n", "R"),
    ("M11 başka dosyada «24h Low» etiketi doğar", "CryptoHighway/NewComponents/Crypto/CoinIconView.swift",
     "    var body: some View {\n", '    var body: some View {\n        let _ = AppLocale.t("24h Low")\n', "R"),
    ("M12 day24Low başka alandan", MVM, "self.day24Low = ", "self.day24Low = 0 * ", "K"),
    ("M13 saf blok UIKit alır", SAF, "import Foundation\n", "import Foundation\nimport UIKit\n", "K"),
    ("M14 ticker ucu değişir", SERVIS, 'Endpoint(path: "/market/tickers", method: .GET)', 'Endpoint(path: "/market/ticker", method: .GET)', "K"),
    ("KONTROL yorum satırı", SAF, "enum SK24SaatAraligi {\n", "enum SK24SaatAraligi {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X259_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x259-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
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


if __name__ == "__main__":
    raise SystemExit(main())
