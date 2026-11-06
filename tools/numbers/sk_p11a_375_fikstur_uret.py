#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P11a 375 pt ölçümünün (kart 2–3: mum seçici · ÜCRET ÷ R · NET TP İÇİN STOP ≥ · aynı ücret · bilet) fikstürünü üretir:
`CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift` (yalnız DEBUG). Elle yazılmış SAYI yok; kaynaklar:
  · önizleme (dolu-15m · offline · atr-yok) ← tools/numbers/sk_p11_t9_fikstur.json › onizleme (gerçek Binance ölçümü,
    Server S-P11-1 şeması; `sk_p11_sozlesme_zod` Zod'la sınar)
  · mum aralıkları ← aynı dosya › kart › p11 › mumSecimi.araliklar (Server ders kartı)
  · bilet: görünür durum ← tools/numbers/sk_p11_karne_fikstur.json › acikGorunur (Server `tpSlGorunurDurum`);
    karar `{iv, slAtr}` ← Server vektörü `tests/sk/train/vektorler/p11.json` › turlar, girişi (`girisMs`) aynı olan tur.
    Tur zarfının kimlik alanları (id · zaman dizgileri) gösterilmez; dolum yok (Server dolum fikstürü yok → SIZE «—»).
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


def kaynaklar(srv: Path | None = None) -> dict[str, str]:
    t9 = json.loads(T9.read_text(encoding="utf-8"))
    g = json.loads(KARNE.read_text(encoding="utf-8"))["acikGorunur"]
    v = json.loads(((srv or ortak_kok()) / VEKTOR).read_text(encoding="utf-8"))
    tur = next(t for t in v["turlar"] if t["giris"]["zamanMs"] == g["girisMs"] and t["iv"] == g["iv"])
    o = {x["ad"]: x["yanit"] for x in t9["onizleme"]}
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    zarf = {"id": "olcum-p11-375", "sira": 7, "kalip": "tp-sl-tur", "durum": "ACIK", "sembol": g["sembol"], "aralik": g["iv"],
            "acilisMumMs": None, "kapanisMumMs": None, "karar": {"iv": tur["iv"], "slAtr": tur["slAtr"]}, "sonuc": None,
            "netP1x": None, "ucretP1x": 0, "oyuncuKarari": True, "kararAni": None, "kapatan": None, "sinyalId": None,
            "olusturuldu": "", "kapandi": None, "dolumlar": [], "gorunurDurum": g, "odul": None}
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
//  › onizleme (gerçek Binance ölçümü) · `sk_p11_karne_fikstur.json` › acikGorunur (Server) · Server vektörü p11.json
//  (aynı girişli turun `iv · slAtr`ı); `sk_p11_ucret_guard` P14 bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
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
