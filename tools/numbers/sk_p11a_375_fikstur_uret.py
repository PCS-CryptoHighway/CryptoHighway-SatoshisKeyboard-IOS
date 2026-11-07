#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P11a 375 pt ölçümünün (kart 2–3: mum seçici · ÜCRET ÷ R · NET TP İÇİN STOP ≥ · aynı ücret · bilet) fikstürünü üretir:
`CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift` (yalnız DEBUG). Elle yazılmış SAYI yok; kaynaklar:
  · önizleme (dolu-15m · offline · atr-yok) ← tools/numbers/sk_p11_t9_fikstur.json › onizleme (gerçek Binance ölçümü,
    Server S-P11-1 şeması; `sk_p11_sozlesme_zod` Zod'la sınar)
  · mum aralıkları ← aynı dosya › kart › p11 › mumSecimi.araliklar (Server ders kartı)
  · bilet: tur zarfı ← Server `tests/sk/train/p11-dolum-fikstur.json` › acik (X15: gerçek dolum biçimi — SIZE =
    `dolumlar[0].adet`, dolum ücreti = `dolumlar[0].ucretP1x`, tur ücreti `ucretP1x`; fiyat/adet Dec(36,6) dizesi).
    Sınama: zarfın `gorunurDurum`u, `kapatIstegiMs` · `olay` (X56; ikisi de null) dışında, tools/numbers/sk_p11_karne_fikstur.json › acikGorunur ile
    bayt bayt aynı; karar `{iv, slAtr}` Server vektörü `tests/sk/train/vektorler/p11.json` › aynı girişli turla aynı.
    Uyuşmazsa üretim DURUR (bayat kaynak).
`sk_p11_ucret_guard` P14 gömülü dizelerin bu kaynaklarla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
from __future__ import annotations
import json
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

T9 = KOK / "tools/numbers/sk_p11_t9_fikstur.json"
KARNE = KOK / "tools/numbers/sk_p11_karne_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift"
VEKTOR = "tests/sk/train/vektorler/p11.json"
DOLUM = "tests/sk/train/p11-dolum-fikstur.json"


def kaynaklar(srv: Path | None = None) -> dict[str, str]:
    t9 = json.loads(T9.read_text(encoding="utf-8"))
    g = json.loads(KARNE.read_text(encoding="utf-8"))["acikGorunur"]
    kok = srv or ortak_kok()
    v = json.loads((kok / VEKTOR).read_text(encoding="utf-8"))
    tur = next(t for t in v["turlar"] if t["giris"]["zamanMs"] == g["girisMs"] and t["iv"] == g["iv"])
    o = {x["ad"]: x["yanit"] for x in t9["onizleme"]}
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    zarf = json.loads((kok / DOLUM).read_text(encoding="utf-8"))["acik"]
    # Karne fikstüründen SONRA doğan alanlar (açık P11 turunda ikisi de null): S-P12 `kapatIstegiMs` · X56 `olay`.
    yeni = ("kapatIstegiMs", "olay")
    zg = {k: x for k, x in zarf["gorunurDurum"].items() if k not in yeni}
    if d(zg) != d(g) or any(zarf["gorunurDurum"].get(k, "yok") is not None for k in yeni):
        raise SystemExit("dolum fikstürü › acik.gorunurDurum ≠ karne › acikGorunur (kapatIstegiMs · olay dışında) — bayat kaynak")
    if zarf["karar"] != {"iv": tur["iv"], "slAtr": tur["slAtr"]} or not zarf["dolumlar"]:
        raise SystemExit("dolum fikstürü › acik.karar vektörle aynı değil ya da dolum yok — bayat kaynak")
    return {"onizlemeDolu": d(o["dolu-15m"]), "onizlemeOffline": d(o["offline"]), "onizlemeAtrYok": d(o["atr-yok"]),
            "biletTuru": d(zarf),
            "mumAraliklari": d(next(k for k in t9["kart"] if k["ad"] == "p11")["mumSecimi"]["araliklar"])}


def swift(srv: Path | None = None) -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar(srv).items())
    return f'''//
//  SKP11aGenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11a 375 pt ölçümünün fikstürü — kart 2–3 (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p11a_375_fikstur_uret.py`. Kaynak: `sk_p11_t9_fikstur.json`
//  › onizleme (gerçek Binance ölçümü) · Server `p11-dolum-fikstur.json` › acik (bilet: gerçek dolum, X15; görünür durumu
//  karne › acikGorunur ve vektör p11.json ile sınanır); `sk_p11_ucret_guard` P14 bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP11aGenislikFiksturu {{
{satir}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
