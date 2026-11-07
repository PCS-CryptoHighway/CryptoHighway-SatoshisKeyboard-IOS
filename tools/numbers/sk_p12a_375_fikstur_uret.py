#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P12a 375 pt ölçümünün (kare 2–3: TP/SL kartı · bilet + TUTMA + CANLI SONUÇ · ŞİMDİ KAPAT / TUT · ara hâl 6 · «Son tur,
sonrası») fikstürünü üretir: `CryptoHighway/SK/Train/SKP12aGenislikFiksturu.swift` (yalnız DEBUG). Elle yazılmış SAYI yok;
tek kaynak `tools/numbers/sk_p12a_fikstur.json` (Server'ın kendi `p12Onizleme` · `tpSlGorunurDurum` · motor + karne çıktısı,
`sk_p12a_fikstur_uret.sh`):
  · önizleme dolu · offline · atrYok — aynen.
  · bilet: tur zarfı (kimlik alanları gösterilmez) + görünür durum (acik · kapatIstegi · offline) + motorun giriş dolumu
    (`DolumDtoSemasi` biçimine taşınır: ms → ISO zaman, sayılar dize; değer aynı).
  · kapanan bilet: sonrası çözülen elle turun `sonuc` · `netP1x` · dolumları (aynı taşıma).
  · «Son tur, sonrası»: karnenin `sonTur`u + turun `sonuc.t1`i (sonraCozuldu · izleniyor · sonraVoid).
`sk_p12_elle_guard` gömülü dizelerin bu kaynakla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
from __future__ import annotations

import json
from datetime import datetime, timezone
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "tools/numbers/sk_p12a_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP12aGenislikFiksturu.swift"


def d(x) -> str:
    return json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def dolum(x: dict) -> dict:
    an = datetime.fromtimestamp(x["zamanMs"] / 1000, tz=timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z")
    return {"zaman": an, "fiyat": repr(x["fiyat"]), "adet": repr(x["adet"]), "yon": x["yon"], "ucretP1x": x["ucretP1x"],
            "kaynak": x["kaynak"]}


def kaynaklar(kaynak: Path = KAYNAK) -> dict[str, str]:
    f = json.loads(kaynak.read_text(encoding="utf-8"))
    o = {x["ad"]: x["yanit"] for x in f["onizleme"]}
    g = {x["ad"]: x["yanit"] for x in f["gorunurDurum"]}
    giris = dolum(f["girisDolumu"])

    def zarf(gorunur: dict) -> dict:
        return {"id": "olcum-p12a-375", "sira": 4, "kalip": "tp-sl-tur", "durum": "ACIK", "sembol": gorunur["sembol"],
                "aralik": "1s", "acilisMumMs": None, "kapanisMumMs": None, "karar": {}, "sonuc": None, "netP1x": None,
                "ucretP1x": 0, "oyuncuKarari": True, "kararAni": None, "kapatan": None, "sinyalId": None, "olusturuldu": "",
                "kapandi": None, "dolumlar": [giris], "gorunurDurum": gorunur, "odul": None}

    k = {x["ad"]: x for x in f["kapanan"]}
    kt = k["sonraCozuldu"]["tur"]
    kapanan = {**zarf(g["acik"]), "durum": "KAPANDI", "sonuc": kt["sonuc"], "netP1x": kt["netP1x"], "ucretP1x": kt["ucretP1x"],
               "dolumlar": [dolum(x) for x in kt["dolumlar"]], "gorunurDurum": None}
    son = lambda ad: d({**k[ad]["sonTur"], "t1": k[ad]["tur"]["sonuc"]["t1"]})
    return {"onizlemeDolu": d(o["dolu"]), "onizlemeOffline": d(o["offline"]), "onizlemeAtrYok": d(o["atrYok"]),
            "turAcik": d(zarf(g["acik"])), "turKapanan": d(kapanan), "turKapatIstegi": d(zarf(g["kapatIstegi"])), "turOffline": d(zarf(g["offline"])),
            "sonTurCozuldu": son("sonraCozuldu"), "sonTurIzleniyor": son("izleniyor"), "sonTurVoid": son("sonraVoid")}


def swift(kaynak: Path = KAYNAK) -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar(kaynak).items())
    return f'''//
//  SKP12aGenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P12a 375 pt ölçümünün fikstürü — kare 2–3 (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p12a_375_fikstur_uret.py`. Kaynak `sk_p12a_fikstur.json`
//  (Server `p12Onizleme` · `tpSlGorunurDurum` · motor + karne, gerçek BTCUSDT vektörü); `sk_p12_elle_guard` bayt bayt
//  eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP12aGenislikFiksturu {{
{satir}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))
