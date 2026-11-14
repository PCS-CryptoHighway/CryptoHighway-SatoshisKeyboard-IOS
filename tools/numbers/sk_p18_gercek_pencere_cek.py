#!/usr/bin/env python3
"""sk_p18_gercek_pencere_cek — X224 vitrin fikstürünün `pencere` satırlarını GERÇEK Binance 1m mumlarından bir kez çeker.
Nöbet değildir; çıktıyı (`sk_p18_gercek_pencere.json`) `sk_p18_vitrin_uret.py` okur (sk_p18_gercek_btc.json emsali, X115).

Neden Server'ı içe almıyor: `akisOlusanPenceresi` saf ama modülü (`p18.okuma.ts`) canlı fiyat / Redis okuyucularını içe alır;
fikstür betiği Server servisini içe almaz (BRIF kuralı). Hesap Server `src/features/sk-train/p18.okuma.ts` › `akisOlusanPenceresi`
(X223, c5d9cf2f) ile BİREBİR aynı adımlar: pencere [W, şimdi] = W'den oluşan dakikaya kadar kapanmış 1m mumlar + oluşan mum;
alınan = Σ takerAlis (kline alan 9) · satılan = Σ (hacim − takerAlis) · hacim = alınan + satılan · dX = (alınan − satılan) ÷ hacim
(0 ise 0) · pX = (oluşanın kapanışı − ilk açılış) ÷ ATR. ATR çağıranın (fikstürün) değeridir.

Koşum: python3 tools/numbers/sk_p18_gercek_pencere_cek.py   (ağ ister; çıktı dondurulur, yeniden koşulmadıkça değişmez)
"""
from __future__ import annotations

import json
import time
import urllib.request
from pathlib import Path

CIKTI = Path(__file__).resolve().parent / "sk_p18_gercek_pencere.json"
WIN, DK = 900_000, 60_000
TABAN = "https://data-api.binance.vision/api/v3/klines"


def mumlar(sym: str, bas: int) -> list[list]:
    url = f"{TABAN}?symbol={sym}&interval=1m&startTime={bas}&limit=20"
    with urllib.request.urlopen(url, timeout=15) as r:
        return json.loads(r.read())


def main() -> int:
    simdi = int(time.time() * 1000)
    W = simdi - simdi % WIN
    satirlar = {}
    for sym in ("BTCUSDT", "ETHUSDT", "SOLUSDT"):
        k = mumlar(sym, W)
        olusan = [m for m in k if m[0] <= simdi <= m[6]]
        kapanmis = [m for m in k if m[6] < simdi]
        if not olusan:
            raise SystemExit(f"{sym}: oluşan mum yok")
        o = olusan[0]
        bul = {m[0]: m for m in kapanmis}
        dakikalar = []
        for t in range(W, o[0], DK):
            if t not in bul:
                raise SystemExit(f"{sym}: {t} dakikası yok (delik)")
            dakikalar.append(bul[t])
        dakikalar.append(o)
        alinan = sum(float(m[9]) for m in dakikalar)
        satilan = sum(float(m[5]) - float(m[9]) for m in dakikalar)
        satirlar[sym] = {
            "alinan": alinan, "satilan": satilan, "hacim": alinan + satilan,
            "dX": (alinan - satilan) / (alinan + satilan) if alinan + satilan > 0 else 0,
            "ilkAcilis": float(dakikalar[0][1]), "sonKapanis": float(o[4]), "dakikaSayisi": len(dakikalar),
        }
    CIKTI.write_text(json.dumps({
        "_not": "X224 vitrin `pencere` kaynağı: GERÇEK Binance spot 1m kline (data-api.binance.vision), Server p18.okuma.ts "
                "akisOlusanPenceresi (X223 c5d9cf2f) adımlarıyla. pX'i üretici fikstürün ATR'siyle hesaplar (Server da aynı "
                "yanıttaki atr'yi kullanır). Zamanlar üreticide fikstür penceresine kaydırılır; sayılar değişmez.",
        "kaynak": {"simdiMs": simdi, "W": W, "iso": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(simdi / 1000))},
        "satirlar": satirlar,
    }, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(json.dumps(satirlar, indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
