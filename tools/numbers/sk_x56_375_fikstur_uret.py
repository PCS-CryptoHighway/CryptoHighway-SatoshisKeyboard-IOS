#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
X56 375 pt ölçümünün tost fikstürünü üretir: `CryptoHighway/SK/Train/SKTpSlOlayGenislikFiksturu.swift` (yalnız DEBUG). Elle
yazılmış cümle YOK: `sk_x56_olay_uret.ts` Server'ın KENDİ tsx'iyle, Server kökünde koşar (X15 gerçek açık tur + Server
`tpSlKapanisCumlesi`; her vaka Server `TpSlGorunurDurumSemasi`ndan geçer) ve olayı dolu vakaların cümlesi gömülür.
`sk_x56_olay_guard` F yasası gömülü dizenin bu çıktıyla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ARAC = Path(__file__).resolve().parent
KOK = ARAC.parents[1]
sys.path.insert(0, str(ARAC.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

HEDEF = KOK / "CryptoHighway/SK/Train/SKTpSlOlayGenislikFiksturu.swift"
URET = ARAC / "sk_x56_olay_uret.ts"


def cumleler_json(fik: dict) -> str:
    v = [{"ad": x["ad"], "cumle": x["beklenen"]} for x in fik["vakalar"] if x["beklenen"] is not None]
    return json.dumps(v, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def swift(fik: dict) -> str:
    return f'''//
//  SKTpSlOlayGenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · X56 375 pt ölçümünün tost fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_x56_375_fikstur_uret.py`. Kaynak: Server'ın `tpSlKapanisCumlesi`
//  (`sk_x56_olay_uret.ts`, Server tsx'i; X15 gerçek açık turu üstüne, Server şemasından geçmiş). `sk_x56_olay_guard` F
//  bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKTpSlOlayGenislikFiksturu {{
    static let cumleler = #"{cumleler_json(fik)}"#
}}
#endif
'''


def uret(srv: Path | None = None) -> dict:
    kok = srv or ortak_kok()
    tsx = kok / "node_modules/.bin/tsx"
    with tempfile.TemporaryDirectory(prefix="sk-x56-375-") as d:
        cikti = Path(d) / "olay.json"
        r = subprocess.run([str(tsx), str(URET), str(kok), str(cikti)], capture_output=True, text=True, timeout=180, cwd=str(kok))
        if r.returncode != 0 or "DUSEN 0" not in r.stdout or not cikti.is_file():
            raise SystemExit("Server olay fikstürü üretilemedi: " + (r.stdout + r.stderr)[-300:])
        return json.loads(cikti.read_text(encoding="utf-8"))


if __name__ == "__main__":
    HEDEF.write_text(swift(uret()), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
