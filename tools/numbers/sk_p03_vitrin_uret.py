#!/usr/bin/env python3
"""sk_p03_vitrin_uret — #462 P03 vitrin fikstürü (YALNIZ DEBUG `-sk_p03_vitrin -sk_p03_hal <hal>`). Nöbet değildir.

P03'ün canlı piyasaya bağlı hâlleri (çağrı açık · BEKLE seçildi · girildi · çıktı · tur sonu karnesi) kırılım gelmeden
ölçülemiyordu (TF 2017 son tarama 7–10). Fikstür elle yazılmaz: `sk_p03_vitrin_uret.ts` Server kökünde Server'ın KENDİ
yolunu koşar (BellekTurMotoru + cagriAc/cagriKarariIsle/mumlariIsle, turDto/seferDto, cagriGorunurDurum, p03Izleme,
cagri karnesi; mumlar Server vektörü `tests/sk/train/vektorler/p03.json`, gerçek Binance). Ardından
`sk_p03_vitrin_zod.ts` Server şemalarından geçirir (DÜŞEN 0 değilse yazmaz).

Koşum: [SK_SUNUCU_WORKTREE=<klasör>] python3 tools/numbers/sk_p03_vitrin_uret.py
Çıktı: tools/numbers/sk_p03_vitrin_fikstur.json + CryptoHighway/SK/Train/SKP03VitrinFiksturu.swift (bayt bayt aynı JSON).
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = BURASI.parent.parent
FIKSTUR = BURASI / "sk_p03_vitrin_fikstur.json"
SWIFT = KOK / "CryptoHighway/SK/Train/SKP03VitrinFiksturu.swift"
URET = BURASI / "sk_p03_vitrin_uret.ts"
ZOD = BURASI / "sk_p03_vitrin_zod.ts"

SWIFT_BAS = '''//
//  SKP03VitrinFiksturu.swift — #462 P03 vitrin fikstürü (YALNIZ DEBUG). ÜRETİLDİ — elle düzenlenmez:
//  `python3 tools/numbers/sk_p03_vitrin_uret.py` (`sk_p03_vitrin_fikstur.json` bayt bayt; Server şemalarıyla
//  `sk_p03_vitrin_zod.ts` doğrular; nöbet `x462_p03_vitrin_guard` eşitliği sınar).
//

#if DEBUG
enum SKP03VitrinFiksturu {
    static let json = #"""
'''
SWIFT_SON = '''"""#
}
#endif
'''


def tsx(kok: Path, *a: str) -> str:
    r = subprocess.run([str(kok / "node_modules/.bin/tsx"), *a], cwd=kok, capture_output=True, text=True, timeout=180)
    if r.returncode != 0:
        sys.exit(f"🔴 {a[0]} rc={r.returncode}\n{r.stderr[-2000:]}")
    return r.stdout


def main() -> int:
    kok = ortak_kok("ev")
    f = json.loads(tsx(kok, str(URET), str(kok)))
    metin = json.dumps(f, ensure_ascii=False, indent=1) + "\n"
    gecici = BURASI / ".sk_p03_vitrin_fikstur.tmp.json"
    gecici.write_text(metin, encoding="utf-8")
    try:
        son = tsx(kok, str(ZOD), str(kok), str(gecici)).strip().splitlines()[-1]
    finally:
        gecici.unlink()
    print(son)
    if not son.endswith("DUSEN 0"):
        return 1
    FIKSTUR.write_text(metin, encoding="utf-8")
    SWIFT.write_text(SWIFT_BAS + metin + SWIFT_SON, encoding="utf-8")
    print(f"✓ {FIKSTUR.name} + {SWIFT.name} ({len(metin)} bayt)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())  # yazıcı: nöbet DEĞİL (keşif deseni bilerek taşınmaz)
