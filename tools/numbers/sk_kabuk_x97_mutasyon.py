#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — sk_kabuk_x97_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme (DURUM: mutasyon kaybı).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_kabuk_x97_guard.py")
K = KOK / "CryptoHighway"
LFA = K / "View/Main/Game/LFAPlayView.swift"
ALT = K / "SK/Kabuk/SKAltNavigator.swift"
RAY = K / "SK/Kabuk/SKRaySatiri.swift"
BAR = K / "SK/Kabuk/SKUstBar.swift"
KAB = K / "SK/Kabuk/SKKabuk.swift"
BIL = K / "SK/Bilgi/SKBilgiDugmesi.swift"
PRO = K / "View/Main/Terminal/CryptoView.swift"
LWC = K / "NewComponents/Crypto/TradingChart.swift"
BTC = K / "SK/BtcFall/SKBtcFallOyunu.swift"
SRV = K / "SK/Terminal/SKTerminalServisi.swift"
TAH = K / "SK/Terminal/SKTahtaPaneli.swift"
AKS = K / "SK/Terminal/SKAkisPaneli.swift"
ENV = K / "SK/Ekranlar/SKEnvanterKoku.swift"
UYA = K / "SK/Uyanis/SKUyanisSatirlari.swift"

M = [
    ("M1 LFA eski alt pay", "G1", LFA, "(skKabukIcinde || skItilenEkran) ? 0 : normalizeHeight(40)", "normalizeHeight(40)"),
    ("M1b LFA çift pay (X258 öncesi örtü + kabuğun payı)", "G1", LFA, "(skKabukIcinde || skItilenEkran) ? 0 :", "(skKabukIcinde || skItilenEkran) ? SKAltNavigator.ortuPayi :"),
    # #518: #513 ray başlık puntosu da `(skKabukIcinde || skItilenEkran) ?` taşıyor (çapa 2 kez → ilki, punto, bozuluyordu;
    # nöbet doğru yeşil kaldı) → çapa alt pay satırının kendisi.
    ("M2 itilen LFA unutuldu", "G1", LFA, "(skKabukIcinde || skItilenEkran) ? 0 :", "skKabukIcinde ? 0 :"),
    ("M3 örtü elle sayı", "G1", ALT, "normalize(yukseklik + altPay + insetUst)", "normalize(57)"),
    # #518: 697c977e3 (#482) çipin `hedefSekli` satırının ardına `.transaction` (seçim animasyonsuz) geldi → çapa çipin
    # kendi satırı + #482 yorumu (pilin `hedefSekli`si 24 boşlukta, bu 16 boşlukta: tekil).
    ("M4 çip şekli söküldü", "G2", RAY, "                .contentShape(Self.hedefSekli)\n                // #482 aynı rol", "                // #482 aynı rol"),
    ("M5 kap uzamıyor", "G2", RAY, "                .padding(.bottom, Self.hedefTasmasi)\n            }\n", "            }\n"),  # X321 Y4: kaydırma kabı (pil bloğu ayrı)
    ("M6 yerleşim büyüdü", "G2", RAY, "            }\n            .padding(.bottom, -Self.hedefTasmasi)\n", "            }\n"),
    ("M7 ray ⓘ kaymasız", "G2", RAY, ", dokunmaKaymasi: Self.hedefTasmasi / 2", ""),
    ("M8 ray tabanı ölçekli", "G2", RAY, "{ RDLOlcu.dokunmaTabani + cubukTasmasi }", "{ normalize(44) + cubukTasmasi }"),
    ("M9 ikon tuşu ölçekli", "G3", BAR, ".frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)\n                    .contentShape(Rectangle())\n                    .skAyakIzi(20)", ".frame(width: normalize(44), height: normalize(44))\n                    .contentShape(Rectangle())\n                    .skAyakIzi(20)"),
    ("M10 para çipi şekilsiz", "G3", BAR, "label: { cip.contentShape(SKDokunmaSekli()) }", "label: { cip }"),
    ("M11 GUIDE şekilsiz", "G3", BAR, "            .contentShape(SKDokunmaSekli())\n        }\n        .buttonStyle(.plain)\n        .fixedSize()\n        // Açılışta", "        }\n        .buttonStyle(.plain)\n        .fixedSize()\n        // Açılışta"),
    ("M12 seri ölçekli", "G3", BAR, ".frame(height: RDLOlcu.dokunmaTabani)", ".frame(height: normalize(44))"),
    ("M13 çubuk rayın altında", "G3", KAB, "SKUstBar(dunya: dunya).zIndex(1)", "SKUstBar(dunya: dunya)"),
    ("M14 ⓘ ölçekli", "G3", BIL, "(RDLOlcu.dokunmaTabani - RDLOlcu.bilgiCapi) / 2", "(normalize(44) - RDLOlcu.bilgiCapi) / 2"),
    ("M15 Pro payı söküldü", "G4", PRO, 'etkinCip: "PRO")\n                            // X97 #4 (X60-C #3 emsali, aynı ölçü): çubuk öteki dünyalardan 9,1 pt aşağıdaydı,\n                            // sekme değişince zıplıyordu. İşaret ilk çocuk kalır, çubuk payı geri alır.\n                            .padding(.top, -Self.tepeIsaretiPayi)\n', 'etkinCip: "PRO")\n'),
    ("M16 dikey LWC'de", "G5", LWC, "vertTouchDrag: false", "vertTouchDrag: true"),
    ("M17 dikey ataması yoruma", "G5", LWC, "        options.handleScroll = .options", "        // options.handleScroll = .options"),
    ("M18 yatay kapatıldı", "G5", LWC, "HandleScrollOptions.Options(vertTouchDrag: false)", "HandleScrollOptions.Options(horzTouchDrag: false, vertTouchDrag: false)"),
    ("M19 START açık", "G9", BTC, " && baslatmaHatasi != .modulKapali", ""),
    ("M20 satır eski anahtar", "G10", SRV, '"sk.m3.durum.kapali" : metinAnahtari', '"sk.terminal.kapali" : metinAnahtari'),
    ("M21 tahta eski", "G10", TAH, "servis.tahtaHatasi?.modulSatiri", "servis.tahtaHatasi?.metinAnahtari"),
    ("M22 akış eski", "G10", AKS, "servis.neden?.modulSatiri", "servis.neden?.metinAnahtari"),
    ("M23 başlık eski", "G11", ENV, 'dilAnahtari: kabukIcinde ? "sk.cip.keyboard" : "sk.cekmece.sk.inventory"', 'dilAnahtari: "sk.cekmece.sk.inventory"'),
    ("M24 EN yedek eski", "G11", ENV, 'baslik: kabukIcinde ? Self.rayAdi : Self.cekmeceAdi', 'baslik: Self.cekmeceAdi'),
    ("M27 kademe halesiz", "G13", LFA, "            .background { okunurlukHalesi(yaricap: 90) }\n", ""),
    ("M28 hale ezik çizgi", "G13", LFA, "            .frame(width: normalize(yaricap * 2), height: normalize(yaricap * 2))\n", ""),
    ("M25 uyanış nabzı RM'de", "G16", UYA, "if hareketiAzalt {", "if false {"),
    ("M26 0×0 geri", "G17", BAR, "if depo.ozet.h2o != nil {\n                cuzdanCipi(SKParaCipi(deger: depo.ozet.h2o, birim: .h2o, renk: .rdlVeri))\n            }", "cuzdanCipi(SKParaCipi(deger: depo.ozet.h2o, birim: .h2o, renk: .rdlVeri))"),
]


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def main() -> int:
    kod, c = kos()
    if kod != 0:
        print("🔴 ÖN KOŞUL: nöbet yeşil değil\n" + c[:600])
        return 2
    gecen = 0
    for ad, yasa, dosya, eski, yeni in M:
        asil = dosya.read_bytes()
        try:
            metin = asil.decode()
            if metin.count(eski) != 1:  # #518: çapa 2 kez → ilk (yanlış) eşleşme bozuluyordu (M2)
                print(f"🔴 {ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            kod, c = kos()
            if kod == 1 and yasa in c:
                gecen += 1
                print(f"✅ {ad} → KIRMIZI ({yasa})")
            else:
                print(f"🔴 {ad}: nöbet tutmadı (çıkış {kod})\n{c[:300]}")
        finally:
            dosya.write_bytes(asil)
    kod, _ = kos()
    print(f"── {gecen}/{len(M)} mutasyon kırmızı · geri yüklemede nöbet {'YEŞİL' if kod == 0 else 'KIRMIZI'}")
    return 0 if gecen == len(M) and kod == 0 else 1


# Elle koşum:  python3 tools/numbers/sk_kabuk_x97_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
