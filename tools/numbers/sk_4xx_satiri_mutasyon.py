#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_4xx_satiri_guard.py (dürüst 4xx satırı, 2026-11-02)

  M1  D · terminal 4xx yine «ulaşılamadı» (dal söküldü — P09 penceresinin hâli)
  M2  D · terminal 429 yine «ulaşılamadı»
  M3  D · terminal `istekReddi` satırı yine `sk.terminal.hata.ag` («Could not reach the server.»)
  M4  K · Train 4xx yine «ulaşılamadı»
  M5  K · Train `istekReddi` satırı `sk.m3.durum.offline`
  M6  K · grafik reddedilen isteği yeniden sorar
  M7  K · P05 4xx yine «ulaşılamadı»
  M8  K · P01 önizleme reddi «çevrimdışı»
  M9  D · 403 ACCOUNT_LINK_REQUIRED 4xx dalına kayar (tanınan kod kaybolur)
  M10 K · Terminal grafiği (`SKFiyatGrafigi`) reddedilen isteği yeniden sorar (iniş d1 K1)

Her mutasyon kopya ağaçta (`SK_TRAIN_KOK`), kaynak YAZILMAZ. ⚠ Nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_4xx_satiri_guard.py")
TERM = "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"
TRS = "CryptoHighway/SK/Train/SKTrainServisi.swift"
GRF = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
FGR = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
P05 = "CryptoHighway/SK/Train/SKP05Parcalari.swift"
P01 = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
DOSYALAR = ("CryptoHighway/SK/Train", "CryptoHighway/SK/Terminal", "CryptoHighway/Localization/en.lproj", "CryptoHighway/Localization/tr.lproj",
            "tools/numbers/sk_4xx_satiri_guard.py", "tools/numbers/sk_4xx_satiri_probe.swift", "tools/numbers/sk_defter_sunum_534_guard.py")

MUTANTLAR = (
    ("M1 terminal 4xx ulaşılamadı", TERM, "        case (400...499, _): return .istekReddi\n        default: return .ulasilamadi\n        }\n    }\n\n    /// 422", "        default: return .ulasilamadi\n        }\n    }\n\n    /// 422"),
    ("M2 terminal 429 ulaşılamadı", TERM, "        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n", "        case (400...499, _): return .istekReddi\n"),
    ("M3 terminal istekReddi satırı ag", TERM, '        case .istekReddi: return "errors.http.badRequest"\n', '        case .istekReddi: return "sk.terminal.hata.ag"\n'),
    ("M4 Train 4xx ulaşılamadı", TRS, "        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n", "        case (429, _): return .sinirli\n"),
    ("M5 Train istekReddi satırı offline", TRS, '        case .istekReddi:    return ("errors.http.badRequest", "Invalid request")\n', '        case .istekReddi:    return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")\n'),
    ("M6 grafik yeniden sorar", GRF, "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata", "return not == .hesapGerekli ? .kalici : .hata"),
    ("M7 P05 4xx ulaşılamadı", P05, "            if durum == 429 { return .sinirli }\n            return (400...499).contains(durum) ? .istekReddi : .ulasilamadi\n", "            return .ulasilamadi\n"),
    ("M8 P01 önizleme reddi çevrimdışı", P01, "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici", "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?: return .kalici"),
    ("M9 403 tanınan kod kayar", TERM, '        case (403, "ACCOUNT_LINK_REQUIRED"): return .hesapBagla\n', ""),
    ("M10 Terminal grafiği yeniden sorar (d1 K1)", FGR, "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata", "return not == .hesapGerekli ? .kalici : .hata"),
)


def kos(kok: Path) -> int:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=dict(os.environ, SK_TRAIN_KOK=str(kok)))
    return r.returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory(prefix="sk-4xx-satiri-mut-") as d:
        td = Path(d)
        for rel in DOSYALAR:
            src = KOK / rel
            if src.is_dir():
                shutil.copytree(src, td / rel)
            else:
                (td / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, td / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
