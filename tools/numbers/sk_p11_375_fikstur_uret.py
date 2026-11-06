#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P11b 375 pt ölçümünün fikstürünü üretir: `CryptoHighway/SK/Train/SKP11GenislikFiksturu.swift` (yalnız DEBUG).

⚠ TASLAK (543 · 2026-11-06 · WIP): Server S-P11-2 (`p11Karne`) henüz yok. Karne şekli P11-PLAN §3 «Uçlar» sözleşmesinden;
sayılar P11-PLAN §0 canlı ölçümünden (2026-11-06 11:14 UTC, gerçek Binance: fiyat $76.006,11 · 1m ATR $35,22 · 15m ATR
$209,84; ÜCRET ÷ R ve TP net'i stop çarpanına göre). Tur dizisi (hangi turun TP/SL olduğu) yalnız GENİŞLİK içindir: en
uzun $ ve yüzde metinleri. S-P11-2 inince kaynak Server'ın gerçek `p11Karne` çıktısı olur (P10 `sk_p10_375_fikstur_uret`
emsali: `sk_p11_karne_fikstur.json`) ve bu TASLAK tablo silinir. Oyuncuya hiçbir yolda gösterilmez. Nöbet DEĞİLDİR.
"""
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway/SK/Train/SKP11GenislikFiksturu.swift"

# (iv, stop çarpanı, stopYuzde %, ÜCRET ÷ R, sonuç, TP net $) — §0 tablosu; SL net = −RISK ($100).
# stopYuzde = çarpan × ATR ÷ fiyat × 100 (§0 değerleri); brüt = net + turun ücreti (≈ ÜCRET ÷ R × RISK).
TURLAR = [
    ("1m", 0.5, 0.023, 0.90, "SL", None),
    ("1m", 3, 0.139, 0.59, "TP", 22.94),
    ("1m", 1, 0.046, 0.81, "TP", -43.61),
    ("15m", 1, 0.276, 0.42, "TP", 73.90),
    ("15m", 3, 0.828, 0.19, "SL", None),
    ("15m", 2, 0.552, 0.27, "TP", 120.17),
    ("1m", 2, 0.093, 0.68, "TP", -5.07),
    ("15m", 0.5, 0.138, 0.59, "SL", None),
    ("15m", 3, 0.828, 0.19, "TP", 141.60),
    ("1m", 3, 0.139, 0.59, "SL", None),
]
RISK = 100


def p1x(usd: float) -> int:
    return int(round(usd * 100))


def satirlar(adet: int) -> list[dict]:
    out = []
    for i, (iv, _k, sy, fr, res, tpnet) in enumerate(TURLAR[:adet], start=1):
        net = -RISK if res == "SL" else tpnet
        brut = net + fr * RISK
        out.append({"i": i, "iv": iv, "stopYuzde": sy, "ucretOrani": fr, "res": res,
                    "brutP1x": p1x(brut), "netP1x": p1x(net), "sureS": 754 if iv == "1m" else 9_421})
    return out


def karne(adet: int, void: int, bitti: bool) -> dict:
    t = satirlar(adet)
    by = lambda iv: [x for x in t if x["iv"] == iv]
    avg = lambda a: (sum(x["ucretOrani"] for x in a) / len(a)) if a else None
    return {
        "n": len(t), "tp": sum(x["res"] == "TP" for x in t), "sl": sum(x["res"] == "SL" for x in t),
        "kayip": sum(x["brutP1x"] > 0 and x["netP1x"] < 0 for x in t),
        "brutP1x": sum(x["brutP1x"] for x in t), "netP1x": sum(x["netP1x"] for x in t),
        "ucretP1x": sum(x["brutP1x"] - x["netP1x"] for x in t),
        "ort1m": avg(by("1m")), "n1m": len(by("1m")), "ort15m": avg(by("15m")), "n15m": len(by("15m")),
        "enDar": max(x["ucretOrani"] for x in t), "enGenis": min(x["ucretOrani"] for x in t),
        "void": void, "turlar": t, "cumle": [] if not bitti else None,
    }


def kaynaklar() -> dict[str, str]:
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return {"karneUzun": d(karne(10, 2, True)), "karneAra": d(karne(4, 1, False))}


def swift() -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar().items())
    return f'''//
//  SKP11GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11b 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p11_375_fikstur_uret.py`.
//  ⚠ TASLAK (WIP): Server `p11Karne` (S-P11-2) inince Server'ın gerçek çıktısıyla yeniden üretilir; sayılar P11-PLAN §0
//  canlı ölçümünden, tur dizisi yalnız genişlik içindir. Oyuncu yolu bu dosyayı görmez.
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
