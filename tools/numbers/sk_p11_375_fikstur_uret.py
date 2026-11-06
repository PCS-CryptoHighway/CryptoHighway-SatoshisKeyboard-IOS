#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P11b 375 pt ölçümünün fikstürünü üretir: `CryptoHighway/SK/Train/SKP11GenislikFiksturu.swift` (yalnız DEBUG).
Kaynak Server'ın kendi çıktısı (elle yazılmış veri yok; P10 `sk_p10_375_fikstur_uret` emsali):
  · karne (uzun · ara · void2) ← tools/numbers/sk_p11_karne_fikstur.json › durumlar (Server `p11Karne`, S-P11-2)
  · açık turun görünür durumu ← tools/numbers/sk_p11_karne_fikstur.json › acikGorunur (`tpSlGorunurDurum`)
`sk_p11_karne_guard` gömülü dizelerin bu kaynakla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KARNE = KOK / "tools/numbers/sk_p11_karne_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP11GenislikFiksturu.swift"


def kaynaklar() -> dict[str, str]:
    f = json.loads(KARNE.read_text(encoding="utf-8"))
    karne = {d["ad"]: d["karne"] for d in f["durumlar"]}
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return {"karneUzun": d(karne["uzun"]), "karneAra": d(karne["void2"]), "acikGorunur": d(f["acikGorunur"])}


def swift() -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar().items())
    return f'''//
//  SKP11GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11b 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p11_375_fikstur_uret.py`. Kaynak Server çıktısı
//  (`sk_p11_karne_fikstur.json` › uzun · void2 · acikGorunur; Server `p11Karne` + `tpSlGorunurDurum`, gerçek BTCUSDT
//  vektörü); `sk_p11_karne_guard` bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP11GenislikFiksturu {{
{satir}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
