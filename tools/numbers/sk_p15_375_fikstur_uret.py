#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P15b 375 pt ölçümünün fikstürünü üretir: `CryptoHighway/SK/Train/SKP15GenislikFiksturu.swift` (yalnız DEBUG).
Kaynak Server'ın kendi çıktısı (elle yazılmış veri yok; P11 `sk_p11_375_fikstur_uret` emsali):
  · karne (bos · ara · bitti · hepsiYok) ← tools/numbers/sk_p15_karne_fikstur.json › durumlar (Server `sikismaKarnesi`)
  · defter turları ← aynı dosya › turOrnekleri.bitti (Server `sikismaKalibi` turlarının `durum` · `sonuc` · ücreti);
    `TurDtoSemasi` kabuğu (id · sira · sembol · aralik …) ölçüm için sabit, değerler turun kendisi.
`sk_p15_karne_guard` gömülü dizelerin bu kaynakla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KARNE = KOK / "tools/numbers/sk_p15_karne_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP15GenislikFiksturu.swift"


def tur_dto(i: int, t: dict) -> dict:
    s = t["sonuc"]
    return {"acilisMumMs": None, "aralik": "15m", "dolumlar": [], "durum": t["durum"], "gorunurDurum": None, "id": f"olcum-p15-{i}",
            "kalip": "sikisma", "kapandi": None, "kapanisMumMs": None, "kapatan": None, "karar": {"sembol": "BTCUSDT", "yon": (s or {}).get("yon", 1)},
            "kararAni": None, "netP1x": ((s or {}).get("netP1x") or 0) if t["durum"] == "KAPANDI" else None, "odul": None, "olusturuldu": "",
            "oyuncuKarari": False, "sembol": "BTCUSDT", "sinyalId": None, "sira": i, "sonuc": s, "ucretP1x": t["ucretP1x"]}


def kaynaklar() -> dict[str, str]:
    f = json.loads(KARNE.read_text(encoding="utf-8"))
    karne = {d["ad"]: d["karne"] for d in f["durumlar"]}
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return {"karneBos": d(karne["bos"]), "karneAra": d(karne["ara"]), "karneBitti": d(karne["bitti"]), "karneHepsiYok": d(karne["hepsiYok"]),
            "defterTurlari": d([tur_dto(i + 1, t) for i, t in enumerate(f["turOrnekleri"]["bitti"])]), "ucretOrani": d(f["ucretOrani"]),
            "voidSebepleri": d({x["ad"]: x["voidSebepleri"] for x in f["durumlar"]})}


def swift() -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar().items())
    return f'''//
//  SKP15GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P15b 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p15_375_fikstur_uret.py`. Kaynak Server çıktısı
//  (`sk_p15_karne_fikstur.json` › bos · ara · bitti · hepsiYok · turOrnekleri.bitti; Server `sikismaKarnesi` +
//  `sikismaKalibi`, gerçek Binance 15m); `sk_p15_karne_guard` bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP15GenislikFiksturu {{
{satir}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
