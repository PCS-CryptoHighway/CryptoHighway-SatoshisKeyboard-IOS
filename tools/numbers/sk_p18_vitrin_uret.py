#!/usr/bin/env python3
"""sk_p18_vitrin_uret — I-P18b vitrin fikstürü (YALNIZ DEBUG `-sk_p18_vitrin`). Nöbet değildir.

P18 dersi (`dersler/p18.json`, durum `denetimli`) Server'da oynanamaz → ekran canlı açılamaz. Görsel kabul karesi için
gerçek `SKKalipAkis` gövdesi bu fikstürle çizilir. Ders detayı Server'ın KENDİ `p18.json`ından (sabitler, başlık,
nasıl çalışır); kart durumları `AkisGorunurDurumSemasi` biçiminde (sk_p18_t9_fikstur.json emsali). Üretilen dosya
`sk_p18_vitrin_zod.ts` ile Server `DersDetayDtoSemasi` · `SeferDtoSemasi` · `AkisGorunurDurumSemasi`ndan geçirilir.

Zaman: bütün `W` · `dakikaMs` · `sonKararMs` T0 tabanında yazılır; vitrin açılışta onları şimdiki pencereye kaydırır.

Koşum: SK_SUNUCU_WORKTREE=<kök> python3 tools/numbers/sk_p18_vitrin_uret.py
Çıktı: tools/numbers/sk_p18_vitrin_fikstur.json + CryptoHighway/SK/Train/SKP18VitrinFiksturu.swift (bayt bayt aynı JSON).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = BURASI.parent.parent
CIKTI = BURASI / "sk_p18_vitrin_fikstur.json"
SWIFT = KOK / "CryptoHighway/SK/Train/SKP18VitrinFiksturu.swift"
T0 = 1762470000000  # pencere başı (15m sınırı)
WIN = 900_000
DK = 60_000


def serit(W: int, adimlar: list[float | None]) -> list[dict]:
    """Dakika başına birikimli fark; pencere başında 0, `None` delik."""
    return [{"dakikaMs": W + i * DK, "birikimli": v} for i, v in enumerate(adimlar)]


def ders(srv: dict, dil: str) -> dict:
    m = srv["metin"][dil]
    return {
        "id": "P18", "baslik": m["baslik"], "vaat": m["vaat"], "kalip": "akis", "tur": "ALGI", "yol": None, "sure": None,
        "yayma": None, "turSuresi": None, "bitis": None, "okuma": None, "bolge": None, "tahmin": None, "mumSecimi": None,
        "adim": None, "itki": None, "akis": {"sayi": srv["sabitler"]["ROUND"]["deger"], "sembolSayisi": 3, "aralik": srv["sabitler"]["IV"]["deger"]},
        "aynaYeri": None, "akisKapsam": None,
        "kaynakIzleri": sorted({s["kaynakIzi"] for s in srv["sabitler"].values()}),
        "oyuncuDurumu": "devam", "kosul": None, "sunucuAcar": False, "yeniSeferAcilis": None,
        "nasilCalisir": m["nasilCalisir"], "sonucCumleleri": m.get("sonucCumleleri", {}),
        "sabitler": srv["sabitler"],
    }


BTC_SERIT = [0, 12.4, 30.1, 41.8, 38.2, 55.0, 71.3, 69.9, 84.6, 97.2, 104.5, 118.0, 126.7, 131.2, 140.9]
ETH_SERIT = [0, -40.2, -88.5, -120.4, -95.1, -130.7, -160.2, -149.9, -170.0, -188.3, -201.4, -199.0, -215.6, -230.1, -228.4]
SOL_SERIT = [0, 210.0, 180.5, None, None, 320.4, 410.2, 380.0, 455.1, 490.7, 520.3, 515.8, 560.4, 590.2, 610.0]


# X115 (Y1-a′) — BTC satırı GERÇEK Server çıktısı (`sk_p18_gercek_btc.json`, kaynak notu içinde): şerit, oluşan nokta
# ve ATR Server'ın `akis.bekleme` parçalarından, canlı Binance. Bütün zamanlar TEK farkla bu pencereye kaydırılır
# (oluşan dakikanın penceresi → `W`); sayılar değişmez. ETH ve SOL `olusan: null` kalır: «—» anı (borsa deliği,
# kapanıştan sonraki 5 sn, bütçe) aynı karede görünür.
GERCEK_BTC = json.loads((BURASI / "sk_p18_gercek_btc.json").read_text(encoding="utf-8"))
# X224 — `pencere` (Server X223 `AkisOlusanPenceresiSemasi`): GERÇEK Binance 1m mumlarından, Server `akisOlusanPenceresi` adımlarıyla
# (`sk_p18_gercek_pencere.json`, üreticisi `sk_p18_gercek_pencere_cek.py`, kaynak notu içinde). `W` fikstür penceresi; `pX`
# satırın kendi ATR'siyle (Server da aynı yanıttaki `atr`yi kullanır).
GERCEK_PENCERE = json.loads((BURASI / "sk_p18_gercek_pencere.json").read_text(encoding="utf-8"))["satirlar"]


def pencere(sym: str, W: int, atr: float | None) -> dict:
    g = GERCEK_PENCERE[sym]
    return {"W": W, "dX": g["dX"], "pX": (g["sonKapanis"] - g["ilkAcilis"]) / atr if atr else None,
            "alinan": g["alinan"], "satilan": g["satilan"], "hacim": g["hacim"]}


def gercek_btc(W: int) -> dict:
    ol = GERCEK_BTC["olusan"]
    fark = W - (ol["dakikaMs"] - ol["dakikaMs"] % WIN)
    return {
        "sembol": "BTCUSDT", "atr": GERCEK_BTC["atr"], "mumlar": [],
        "serit": [{"dakikaMs": n["dakikaMs"] + fark, "birikimli": n["birikimli"]} for n in GERCEK_BTC["serit"]],
        "olusan": {"dakikaMs": ol["dakikaMs"] + fark, "birikimli": ol["birikimli"]},
        "hukumler": [],
        "pencere": pencere("BTCUSDT", W, GERCEK_BTC["atr"]),
    }


def izleme(W: int) -> list[dict]:
    """Nöbet: son 60 dk (dört pencere) — BTC gerçek satır (şerit + oluşan), ETH/SOL kapanan pencerenin şeridi + `olusan` null."""
    satirlar = [gercek_btc(W)]
    for sym, atr, s in (("ETHUSDT", 21.4, ETH_SERIT), ("SOLUSDT", 1.92, SOL_SERIT)):
        satirlar.append({
            # 1m mumları ekran çizmez (grafik canlı mumu kendisi okur) → boş; fikstür küçük kalır.
            "sembol": sym, "atr": atr, "mumlar": [],
            "serit": serit(W - WIN, s),
            "olusan": None,  # «—» anı: Server Y1-a'dan beri oluşan mumdan verir; null yalnız delik / 5 sn / bütçe
            "hukumler": [],
            "pencere": pencere(sym, W, atr),
        })
    return satirlar


def bant() -> dict:
    return {"fiyatAlt": 98050.4, "fiyatUst": 98297.9, "farkAlt": -61.3, "farkUst": 61.3}


def kart(W: int, sym: str, durum: str, **ek) -> dict:
    k = {"W": W, "sym": sym, "durum": durum, "okuma": None, "secim": None, "isabet": None, "voidNeden": None}
    k.update(ek)
    return k


def gorunur(hal: str, W: int) -> dict:
    kapanan = W - WIN
    defter = [
        kart(kapanan - 4 * WIN, "ETHUSDT", "KILITLI", okuma="D", secim="D", isabet=True),
        kart(kapanan - 3 * WIN, "BTCUSDT", "SECILMEDI"),
        kart(kapanan - 2 * WIN, "SOLUSDT", "VOID", voidNeden="nodata"),
        kart(kapanan - WIN, "BTCUSDT", "KILITLI", okuma="A", secim="H", isabet=False),
    ]
    son = {"W": kapanan - WIN, "sym": "BTCUSDT", "secim": "H",
           "ol": {"dX": 0.142, "pX": 0.12, "alinan": 412.8, "satilan": 310.1, "atr": 412.75, "okuma": "A"}, "isabet": False}
    if hal == "pencere" or hal == "cevrimdisi":
        # X195: Server `akisGorunurDurum` PENCERE kartında `seri: []` verir (`e.ol` kilitte doğar, akis.ts) — şerit nöbetten.
        e = {"sym": "BTCUSDT", "W": W, "durum": "PENCERE", "sonKararMs": None, "bant": None,
             "seri": [], "deneme": None}
        return {"etkinKart": e, "son": son, "kartlar": defter + [kart(W, "BTCUSDT", "PENCERE")], "turYeri": None}
    if hal == "kayit":
        e = {"sym": "SOLUSDT", "W": kapanan, "durum": "KAYIT", "sonKararMs": None, "bant": None,
             "seri": serit(kapanan, SOL_SERIT), "deneme": {"n": 3, "tavan": 10}}
        return {"etkinKart": e, "son": son, "kartlar": defter + [kart(kapanan, "SOLUSDT", "KAYIT")], "turYeri": None}
    if hal == "cagri":
        e = {"sym": "BTCUSDT", "W": kapanan, "durum": "CAGRI", "sonKararMs": kapanan + WIN + 15_000, "bant": bant(),
             "seri": serit(kapanan, BTC_SERIT), "deneme": None}
        return {"etkinKart": e, "son": son, "kartlar": defter + [kart(kapanan, "BTCUSDT", "CAGRI")], "turYeri": None}
    if hal == "kilitli":
        son2 = {"W": kapanan, "sym": "BTCUSDT", "secim": "H",
                "ol": {"dX": 0.194, "pX": 0.61, "alinan": 520.4, "satilan": 351.3, "atr": 412.75, "okuma": "H"}, "isabet": True}
        return {"etkinKart": None, "son": son2,
                "kartlar": defter + [kart(kapanan, "BTCUSDT", "KILITLI", okuma="H", secim="H", isabet=True)], "turYeri": None}
    if hal == "eszamanli":
        # X58 N2: açık sefer, etkin kart yok, bu pencerenin kartı yok → ekran kartı kendiliğinden açar; vitrinin `turAc`ı
        # Server'ın gerçek 400 ESZAMANLI gövdesini (`hatalar.eszamanli`) döndürür → satır gerçek bileşende çizilir.
        return {"etkinKart": None, "son": son, "kartlar": list(defter), "turYeri": None}
    if hal == "bitti":
        return {"etkinKart": None, "son": son,
                "kartlar": defter + [kart(kapanan, "ETHUSDT", "VOID", voidNeden="offline")], "turYeri": None}
    raise SystemExit(f"hal yok: {hal}")


def _s(v: int) -> dict:
    return {"tur": "sayi", "deger": v, "ondalik": 0}


def _m(v: str) -> dict:
    return {"tur": "metin", "deger": v, "ondalik": 0}


def _e(anahtar: str) -> dict:
    """X63 `etiket` değeri (Server `etiketDegeri`): `train:` i18n anahtarı, istemci oyuncunun dilinde çizer."""
    return {"tur": "etiket", "deger": anahtar, "ondalik": 0}


def _k(v: str) -> dict:
    """X63 dağılım (Server `p18Cumleleri` › `okumaKisa`): dörder sayı aynen + `onEtiket` harf dizisi."""
    return {**_m(v), "onEtiket": "train:p18.okumaKisa"}


def _cumle(anahtar: str, **degerler) -> dict:
    return {"anahtar": anahtar, "degerler": degerler}


def _cekirdek(sayilan, isabet, tembel, kazandi, secim, piyasa, secilmedi, void, cumle) -> dict:
    return {"sayilan": sayilan, "isabet": isabet, "tembel": tembel, "kazandi": kazandi,
            "secim": {o: {"n": n, "isabet": i} for o, (n, i) in zip("HADB", secim)},
            "piyasa": dict(zip("HADB", piyasa)), "secilmedi": secilmedi,
            "void": {"n": void[0] + void[1], "nodata": void[0], "offline": void[1]}, "cumle": cumle, "puan": None}


def karne(hal: str) -> dict | None:
    """Karne hâlleri (`AkisKarnesiSemasi` {tur, ders, puan}, e55c7669): ara (sürerken, `turBitmedi`) · suresi (SURESI_DOLDU)."""
    ders = _cekirdek(9, 5, {"okuma": "A", "isabet": 4}, True, [(3, 2), (4, 2), (2, 1), (0, 0)], [2, 4, 3, 0], 2, (1, 1), [
        _cumle("isabet", hits=_s(5), n=_s(9)), _cumle("tembel", read=_e("train:p18.okuma.A"), lazy=_s(4)), _cumle("tembelGecti"),
        _cumle("dagilim", picked=_k("3/4/2/0"), market=_k("2/4/3/0"))])
    ders["sefer"] = 2
    if hal == "karne-ara":
        tur = _cekirdek(2, 1, {"okuma": "A", "isabet": 1}, None, [(1, 1), (0, 0), (1, 0), (0, 0)], [0, 1, 1, 0], 1, (1, 0),
                        [_cumle("turBitmedi", round=_s(6))])
        return {"tur": tur, "ders": ders, "puan": None}
    if hal == "karne-suresi":
        tur = _cekirdek(2, 1, {"okuma": "A", "isabet": 1}, None, [(1, 1), (0, 0), (1, 0), (0, 0)], [0, 1, 1, 0], 1, (1, 1), None)
        tur["rozet"] = "SURESI_DOLDU"
        tur["sureSatiri"] = _cumle("train:p18.sure.kapandi", p1=_s(2), p2=_s(14))
        return {"tur": tur, "ders": ders, "puan": None}
    return None


def sefer(hal: str, W: int) -> dict:
    k = karne(hal)
    suresi = hal == "karne-suresi"
    return {
        "id": "vitrin-sefer", "dersId": "P18", "durum": "SURESI_DOLDU" if suresi else "ACIK", "baslangicP1x": 0, "bakiyeP1x": 0,
        "hedefTur": 1, "bitenTur": 1 if suresi else 0, "acildi": "2026-11-06T20:00:00.000Z",
        "bitti": "2026-11-20T20:00:00.000Z" if suresi else None, "karne": k if suresi else None,
        "araKarne": k if hal == "karne-ara" else None, "siradakiTur": None,
        "p05Olcer": None, "p03Izleme": None, "p15Izleme": None, "p16Izleme": None, "p18Izleme": izleme(W),
        "turlar": [{
            "id": "vitrin-tur-1", "sira": 1, "kalip": "akis", "durum": "SURESI_DOLDU" if suresi else "ACIK", "sembol": "BTCUSDT", "aralik": "-",
            "acilisMumMs": None, "kapanisMumMs": None, "karar": {}, "sonuc": None, "netP1x": None, "ucretP1x": 0,
            "oyuncuKarari": True, "kararAni": None, "kapatan": None, "sinyalId": None,
            "olusturuldu": "2026-11-06T20:00:00.000Z", "kapandi": None, "dolumlar": [],
            "gorunurDurum": gorunur("bitti" if hal.startswith("karne") else hal, W),
        }],
    }


HALLER = ("pencere", "kayit", "cagri", "kilitli", "bitti", "cevrimdisi", "karne-ara", "karne-suresi", "eszamanli")


def main() -> int:
    kok = ortak_kok("ev")
    srv = json.loads((kok / "src/content/sk/train/dersler/p18.json").read_text(encoding="utf-8"))
    f = {
        "_not": "I-P18b vitrin (YALNIZ DEBUG `-sk_p18_vitrin`): sk_p18_vitrin_uret.py üretir; ders detayı Server p18.json'dan; "
                "sk_p18_vitrin_zod.ts Server DersDetayDtoSemasi + SeferDtoSemasi + AkisGorunurDurumSemasi ile doğrular. "
                f"Zaman T0 {T0} tabanında; vitrin şimdiki pencereye kaydırır.",
        "T0": T0,
        "dersler": {d: ders(srv, d) for d in ("en", "tr")},
        "seferler": {h: sefer(h, T0) for h in HALLER},
        # X58 N2 (orkestra 11-10 c): vitrin eylemlerinin cevabı — Server'ın GERÇEK hata gövdesi, kaynak notuyla (uydurma değil).
        "hatalar": {
            "eszamanli": {
                "_kaynak": "Server tur.service.ts turAc · ANLIK_DENEME tavanı → TrainHatasi('INVALID_DECISION', …, { neden: 'ESZAMANLI' }); "
                           "gövde src/core/middlewares/error.ts biçimi; Server testi tests/sk/sk-train-k.test.ts:1299 [400, INVALID_DECISION, ESZAMANLI]",
                "status": 400,
                "govde": {"status": "error", "message": "The campaign changed while deciding; try again",
                          "code": "INVALID_DECISION", "details": {"neden": "ESZAMANLI"}},
            },
        },
    }
    metin = json.dumps(f, ensure_ascii=False, indent=1) + "\n"
    CIKTI.write_text(metin, encoding="utf-8")
    SWIFT.write_text(
        "//\n//  SKP18VitrinFiksturu.swift — I-P18b vitrin fikstürü (YALNIZ DEBUG). ÜRETİLİR: `tools/numbers/sk_p18_vitrin_uret.py`\n"
        "//  (`sk_p18_vitrin_fikstur.json` bayt bayt; Server şemalarıyla `sk_p18_vitrin_zod.ts` doğrular).\n//\n\n"
        "#if DEBUG\nenum SKP18VitrinFiksturu {\n    static let json = #\"\"\"\n" + metin + "\"\"\"#\n}\n#endif\n",
        encoding="utf-8")
    print(f"✅ vitrin fikstürü yazıldı · {len(HALLER)} hâl · Server {kok.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())  # yazıcı: nöbet DEĞİL (keşif deseni bilerek taşınmaz)
