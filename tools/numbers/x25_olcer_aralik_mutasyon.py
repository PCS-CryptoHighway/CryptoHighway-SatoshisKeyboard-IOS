#!/usr/bin/env python3
"""x25_olcer_aralik_guard mutasyonu — her mutant geçici kopyada nöbeti KIRMIZI yakmalı (çıkış 1).

Kopya `CryptoHighway/` ağacının tamamıdır (A3 bütün Swift'i tarar); nöbet `SK_X25_KOK` ile kopyaya bakar.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x25_olcer_aralik_guard.py"
KATMAN = "CryptoHighway/SK/Bilgi/SKIkiKatman.swift"
GECMIS = "CryptoHighway/View/Main/History/HistoryView.swift"
# #488: SK eşiği saran sözleşmeye taşındı (skTekSatir yok) → M10 çapası tek satır zincirindeki deneme töreni başlığı.
TOREN = "CryptoHighway/SK/Rehber/SKDenemeToreni.swift"
PNL = "CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift"
# M12 kabı: Text → aralık → kapsül zemin + çerçeve (çok satırlı parantez kümeleri) → skTekSatir. Eski çapa HistoryView
# «SIMULATED» mührüydü; X390 (4319ef241) onu `.rdlYazi(.rozet)`e taşıdı → çapa öldü (#491). Aynı biçimin bugünkü karşılığı:
HOLO = "CryptoHighway/NewComponents/Common/HoloFrame.swift"


def metin(yol: str, eski: str, yeni: str):
    def uygula(td: Path) -> None:
        p = td / yol
        s = p.read_text(encoding="utf-8")
        if eski not in s:
            raise LookupError("ÇAPA YOK")
        p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return uygula


def bosalt(td: Path) -> None:
    for p in (td / "CryptoHighway").rglob("*.swift"):
        if p.name != "SKIkiKatman.swift":
            p.unlink()


MUTANTLAR = [
    ("M1 ölçer atanın aralığını sıfırlamaz (549 hâli)", metin(KATMAN, ".fixedSize().skOlcumDisAraliksiz().hidden()",
                                                             ".fixedSize().hidden()")),
    ("M2 sıfırlayıcı boş", metin(KATMAN, "func skOlcumDisAraliksiz() -> some View { tracking(0) }",
                                 "func skOlcumDisAraliksiz() -> some View { self }")),
    ("M3 sıfırlayıcı yanlış değer", metin(KATMAN, "func skOlcumDisAraliksiz() -> some View { tracking(0) }",
                                         "func skOlcumDisAraliksiz() -> some View { tracking(0.5) }")),
    ("M4 skHarfAraligi ölçüm kipini dinlemez", metin(KATMAN, ".tracking(araliksiz ? 0 : pt)", ".tracking(pt)")),
    ("M5 skHarfAraligi harf başı bildirmez", metin(KATMAN, "value: araliksiz ? pt : 0)", "value: 0)")),
    ("M6 skHarfAraligi çizimi farklı", metin(KATMAN, ".tracking(araliksiz ? 0 : pt)", ".tracking(araliksiz ? 0 : pt * 0.9)")),
    ("M7 Release yolu aralıksız", metin(KATMAN, "        #else\n        content.tracking(pt)\n        #endif",
                                         "        #else\n        content\n        #endif")),
    ("M8 ölçüm bloğu DEBUG dışında", metin(KATMAN, "// HARF-ARALIGI-OLCUM-SAF:BAS", "#endif\n// HARF-ARALIGI-OLCUM-SAF:BAS")),
    ("M9 zincire Text'e yapışık tracking döndü", metin(GECMIS, ".skHarfAraligi(1)", ".tracking(1)")),
    ("M10 zincire kerning", metin(TOREN, ".skHarfAraligi(normalize(3.6))", ".kerning(normalize(3.6))")),
    ("M11 yorumlu satırdaki aralık (PnL nefes)", metin(PNL, ".skHarfAraligi(2 + CGFloat(heatTier) * 0.6)",
                                                     ".tracking(2 + CGFloat(heatTier) * 0.6)")),
    ("M12 kabın içindeki yazıda tracking (HoloFrame künye kapsülü)",
     metin(HOLO, ".foregroundStyle(accent.color)\n                    .skHarfAraligi(2)",
           ".foregroundStyle(accent.color)\n                    .tracking(2)")),
    ("M13 vakum: ağaç boş", bosalt),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_X25_KOK": str(td)}).returncode


def kopya(td: Path) -> None:
    hedef = td / "CryptoHighway"
    if hedef.exists():
        shutil.rmtree(hedef)
    shutil.copytree(KOK / "CryptoHighway", hedef, ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.mp3", "*.wav"))


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, uygula in MUTANTLAR:
            kopya(td)
            try:
                uygula(td)
            except LookupError:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            r = kos(td)
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
