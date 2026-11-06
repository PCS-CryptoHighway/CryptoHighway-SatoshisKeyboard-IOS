#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
K4 375 pt ölçümünün fikstürünü üretir: `CryptoHighway/SK/Train/SKP10GenislikFiksturu.swift` (yalnız DEBUG).
Kaynak Server'ın kendi çıktıları (elle yazılmış veri yok):
  · görünür durum  ← tools/numbers/sk_p10_t9_fikstur.json › gorunurDurum › karisik.yanit
  · karne (uzun · ara) ← tools/numbers/sk_p10_karne_fikstur.json › durumlar
`sk_p10_375_guard` gömülü dizelerin bu kaynaklarla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
T9 = KOK / "tools/numbers/sk_p10_t9_fikstur.json"
KARNE = KOK / "tools/numbers/sk_p10_karne_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP10GenislikFiksturu.swift"


def kaynaklar() -> dict[str, str]:
    t9 = json.loads(T9.read_text(encoding="utf-8"))
    karne = {d["ad"]: d["karne"] for d in json.loads(KARNE.read_text(encoding="utf-8"))["durumlar"]}
    g = next(x["yanit"] for x in t9["gorunurDurum"] if x["ad"] == "karisik")
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return {"gorunur": d(g), "karneUzun": d(karne["uzun"]), "karneAra": d(karne["ara"])}


def swift() -> str:
    k = kaynaklar()
    satirlar = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in k.items())
    return f'''//
//  SKP10GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · K4 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p10_375_fikstur_uret.py`. Kaynak Server çıktıları
//  (`sk_p10_t9_fikstur.json` › gorunurDurum › karisik · `sk_p10_karne_fikstur.json` › uzun · ara);
//  `sk_p10_375_guard` bayt bayt eşitliği ölçer.
//

#if DEBUG
enum SKP10GenislikFiksturu {{
{satirlar}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
