"""`x316_poz_rol_guard` mutasyon sınavı (KARAR 172 · sk-orkestra #316). Geçici kopyada her mutant tek tek; nöbet
KIRMIZI olmalı. Önce mutasyonsuz kopya YEŞİL. Çapa tam bir kez bulunmazsa KURULAMADI (kırmızı)."""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x316_poz_rol_guard.py"
L = "Localization/"
MUTASYONLAR = [
    ("M1 tahta cümlesi yine etiket anahtarı", "SK/Terminal/SKTahtaPaneli.swift",
     'AppLocale.t("sk.terminal.poz.entryCumle", value: "entry")', 'AppLocale.t("sk.terminal.poz.entry", value: "entry")'),
    ("M2 TR etiket küçük harfe döner", L + "tr.lproj/Localizable.strings",
     '"sk.terminal.poz.size" = "Büyüklük";', '"sk.terminal.poz.size" = "büyüklük";'),
    ("M3 EN yedeği katalogdan ayrışır", "SK/Terminal/SKPozisyonPaneli.swift",
     'AppLocale.t("sk.terminal.poz.mark", value: "Mark")', 'AppLocale.t("sk.terminal.poz.mark", value: "mark")'),
    ("M4 cümle anahtarı büyük harf", L + "en.lproj/Localizable.strings",
     '"sk.terminal.poz.entryCumle" = "entry";', '"sk.terminal.poz.entryCumle" = "Entry";'),
    ("M5 cümle anahtarı katalogdan düşer", L + "tr.lproj/Localizable.strings",
     '"sk.terminal.poz.entryCumle" = "giriş";\n', ''),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], env={**os.environ, "SK_X316_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf"))
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            p = gecici / "CryptoHighway" / rel
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                kalan.append(f"{ad}: KURULAMADI (çapa {asil.count(eski)} kez)")
                continue
            p.write_text(asil.replace(eski, yeni), encoding="utf-8")
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI")
            finally:
                p.write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)}: her mutasyon x316_poz_rol_guard'ı kırmızıya düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR. Elle koşum: python3 tools/numbers/x316_poz_rol_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
