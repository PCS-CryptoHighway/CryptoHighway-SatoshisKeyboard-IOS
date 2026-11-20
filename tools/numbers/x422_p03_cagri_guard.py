#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #422 · P03 çağrı kartı karar anında pilotun şart satırını ve «ÜCRET %0,1» satırını taşır.

Pilot `icerik/pilotlar/P03-T014-kirilim.html:366-368` (şablon) · :682-686 (cümleler). Alfa kararı: eksiltme yasak
(ürünün seviye / tepe / dip / hacim satırları kalır) · KARAR 10 · KARAR 7 (a) · KARAR 27 (ücret karar anında görünür).
Sözler Server'da doğdu (#423, uç 63839975, TR bağımsız okur 3/3 ONAY); iOS aynası.

  K1 BAYT — `Localizable.strings` EN + TR: `sk.train.p03.sartSatiri.ust|alt` · `sk.train.etiket.ucretTahmin` Server
     baytıyla aynı (6 satır).
  K2 KART — `cagriSatirlari` `aralikSatirlari`ndan SONRA ve tuşlardan (`if pencereKapali`, #432) ÖNCE `kararAniSatirlari`
     çağırır; `kararAniSatirlari` şart cümlesini ve ücret satırını (`SKKotasyonSatiri`) çizer.
  K3 EKSİLTME YOK — `aralikSatirlari` dört satırını taşır (seviye · tepe · dip · ortalama hacim).
  K4 ORAN SUNUCUDAN — ücret `baglam.ders.sabitler["FEE"]` + `["SIZE"]`; `ucretTahmini` içinde sayı literali yok;
     oran/boyut yoksa `nil` (satır çizilmez, sayı uydurulmaz). Etiket `SKUcretSatiri.etiket(oran:)`.
  K5 ŞART — `sartSatiri` yön → `.ust` / `.alt` anahtarı; seviye, ortalama hacim ve coin kısa adı yer tutucularda;
     biri yoksa `nil`.
  V  VAKUM — okunamayan dosya = 🔴.

Koşum: python3 tools/numbers/x422_p03_cagri_guard.py · Mutasyon: `x422_p03_cagri_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X422_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
KART = U / "SK/Train/Kalip/SKKalipCagri.swift"

BAYT = {
    "sk.train.p03.sartSatiri.ust": ("Wait = candle closes above %1$@ and volume > %2$@ %3$@",
                                    "Bekle = mum %1$@ üstünde kapanır ve hacim > %2$@ %3$@"),
    "sk.train.p03.sartSatiri.alt": ("Wait = candle closes below %1$@ and volume > %2$@ %3$@",
                                    "Bekle = mum %1$@ altında kapanır ve hacim > %2$@ %3$@"),
    "sk.train.etiket.ucretTahmin": ("%1$@ in, ≈%2$@ out", "%1$@ giriş, ≈%2$@ çıkış"),
}


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def govde(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def main() -> int:
    hata: list[str] = []
    try:
        en, tr, k = strings(EN), strings(TR), KART.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1
    if len(en) < 1000 or len(tr) < 1000:
        hata.append(f"V strings az okundu (EN {len(en)} · TR {len(tr)})")

    for a, (e, t) in BAYT.items():
        if en.get(a) != e:
            hata.append(f"K1 EN `{a}` = «{en.get(a)}» — Server baytı «{e}»")
        if tr.get(a) != t:
            hata.append(f"K1 TR `{a}` = «{tr.get(a)}» — Server baytı «{t}»")

    cagri = govde(k, "private func cagriSatirlari(")
    i_aralik, i_karar, i_tus = cagri.find("aralikSatirlari(t, dil)"), cagri.find("kararAniSatirlari(t, dil, pencereKapali: pencereKapali)"), cagri.find("if pencereKapali")
    if min(i_aralik, i_karar, i_tus) < 0 or not (i_aralik < i_karar < i_tus):
        hata.append("K2 `cagriSatirlari`: `kararAniSatirlari` aralık satırlarından sonra, tuşlardan önce çağrılmıyor")
    karar = govde(k, "private func kararAniSatirlari(")
    if "Self.sartSatiri(" not in karar or "Text(verbatim: sart)" not in karar:
        hata.append("K2 `kararAniSatirlari` şart cümlesini çizmiyor")
    if "Self.ucretTahmini(" not in karar or "SKKotasyonSatiri(etiket: u.etiket, deger: u.deger" not in karar:
        hata.append("K2 `kararAniSatirlari` ücret satırını çizmiyor")
    # #438: kapalı pencere dalı da sabitleri okur; tahmin çağrısının KENDİ argümanları denetlenir.
    tahmin = karar[karar.find("Self.ucretTahmini("):]
    tahmin = tahmin[:tahmin.find("{")]
    if 'oran: baglam.ders.sabitler["FEE"]' not in tahmin or 'boyut: baglam.ders.sabitler["SIZE"]' not in tahmin:
        hata.append("K4 ücret oranı/boyutu sunucunun ders sabitlerinden (`FEE` · `SIZE`) okunmuyor")

    aralik = govde(k, "private func aralikSatirlari(")
    for a in ("sk.train.p02.kural.seviye", "sk.train.p03.aralikTepe", "sk.train.p03.aralikDip", "sk.train.p03.ortHacim"):
        if f'"{a}"' not in aralik:
            hata.append(f"K3 eksiltme: `aralikSatirlari` `{a}` satırını taşımıyor")

    ucret = govde(k, "static func ucretTahmini(")
    if not ucret:
        hata.append("K4 `ucretTahmini` yok")
    else:
        if re.search(r"(?<![\w.])\d+(\.\d+)?(?![\w])", ucret.split("{", 1)[1].replace("boyut * oran", "").replace("> 0", "")):
            hata.append("K4 `ucretTahmini` içinde sayı literali var — oran/boyut sabit yazılmaz")
        if "guard let oran, let boyut" not in ucret or "return nil" not in ucret.replace("else { return nil }", "return nil"):
            hata.append("K4 oran/boyut yokken `nil` dönmüyor")
        if "SKUcretSatiri.etiket(oran: oran)" not in ucret or '"sk.train.etiket.ucretTahmin"' not in ucret:
            hata.append("K4 etiket `SKUcretSatiri.etiket(oran:)` ya da değer `etiket.ucretTahmin` değil")

    sart = govde(k, "static func sartSatiri(")
    if not sart:
        hata.append("K5 `sartSatiri` yok")
    else:
        if 'yukari ? "sk.train.p03.sartSatiri.ust" : "sk.train.p03.sartSatiri.alt"' not in sart:
            hata.append("K5 yön `.ust` / `.alt` anahtarını seçmiyor")
        for p in ("SKSanalDolar.fiyat(seviye", "SKSayi.sayi(ortHacim", "SKDefterSunum.kisaAd(sembol)"):
            if p not in sart:
                hata.append(f"K5 şart cümlesi `{p}…` yer tutucusunu doldurmuyor")
        if "guard let seviye, let ortHacim, let yukari" not in sart:
            hata.append("K5 seviye / hacim / yön yokken `nil` dönmüyor")

    if hata:
        print("🔴 x422_p03_cagri_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x422_p03_cagri_guard — K1 {len(BAYT) * 2} bayt Server'la aynı · K2 şart + ücret satırı tuştan önce · "
          f"K3 4 aralık satırı yerinde · K4 oran/boyut sunucudan · K5 yön → 2 anahtar")
    return 0


if __name__ == "__main__":
    sys.exit(main())
