#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P08b (P08 son kapanış + karne) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (satır kaynağı · sıra · işaret · oran · rol · dal · kablo · sözlük); `sk_p08_karne_guard`
onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet
`SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p08_karne_guard.py"
K8 = "CryptoHighway/SK/Train/SKP08Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
KA = "CryptoHighway/SK/Train/SKKarne.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"

MUTANTLAR = [
    # ── satır kaynağı / takas ──
    ("M1 çıkış ↔ açılış ücreti", K8, 'ucretli(p1x(s["cikisUcretiP1x"]))', 'ucretli(p1x(s["acilisUcretiP1x"]))'),
    ("M2 kalan bakım yerine teminat", K8, 'deger: p1x(s["kalanBakimP1x"]).map { eksi($0, dil) }', 'deger: p1x(s["teminatP1x"]).map { eksi($0, dil) }'),
    ("M3 fiyat kaybı net'ten", K8, 'deger: p1x(s["brutP1x"]).map {', 'deger: p1x(s["netP1x"]).map {'),
    ("M4 başa baş $ ↔ %", K8, 'if let h = sayi(bb["hareket"]), let y = sayi(bb["yuzde"])', 'if let h = sayi(bb["yuzde"]), let y = sayi(bb["hareket"])'),
    ("M5 ATR son değer (açılış değil)", K8, 'sayi(atr["acilis"]).map', 'sayi(atr["son"]).map'),
    ("M6 süre yukarı yuvarlar (geri sayım biçimi)", K8, "SKM3Bicim.gecen($0 / 1000)", "SKM3Bicim.sure($0 / 1000)"),
    # ── sıra / dal ──
    ("M7 döküm sırası (= MARGIN ↔ OPEN FEE)", K8,
     # X198: satırların rolü `kayipRolu` (basılan değerden); sıra mutantı aynı.
     '''                Satir(etiket: soz.t("sk.train.p08.karne.teminat", "= MARGIN"),
                      deger: p1x(s["teminatP1x"]).map { eksi($0, dil) } ?? "—", rol: kayipRolu(p1x(s["teminatP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.acilisUcreti", "OPEN FEE"), deger: ucretli(p1x(s["acilisUcretiP1x"])),
                      rol: kayipRolu(p1x(s["acilisUcretiP1x"]))),''',
     '''                Satir(etiket: soz.t("sk.train.p08.karne.acilisUcreti", "OPEN FEE"), deger: ucretli(p1x(s["acilisUcretiP1x"])),
                      rol: kayipRolu(p1x(s["acilisUcretiP1x"]))),
                Satir(etiket: soz.t("sk.train.p08.karne.teminat", "= MARGIN"),
                      deger: p1x(s["teminatP1x"]).map { eksi($0, dil) } ?? "—", rol: kayipRolu(p1x(s["teminatP1x"]))),'''),
    ("M8 döküm oyuncu kapanışında da", K8, "        if tasfiye {\n            // LKQGRXRH", "        if true {\n            // LKQGRXRH"),
    ("M9 bilinmeyen kapanış kabul", K8, 'guard let tur = metin(s["kapanis"]), tur == "tasfiye" || tur == "oyuncu" else { return nil }',
     'guard let tur = metin(s["kapanis"]) else { return nil }'),
    # ── işaret / oran / rol ──
    ("M10 ücret eksisiz", K8, 'return SKSanalDolar.yon(usd) == 0 ? m : "-" + m', "return m"),
    ("M11 ücret oranı yok", K8, 'return eksi(p1x, dil) + (oran.map { " · " + $0 } ?? "")', "return eksi(p1x, dil)"),
    ("M12 SHORT başa baş da +", K8, '(yon == "long" ? "+" : "-")', '"+"'),
    ("M13 ATR satırı rolü metin", K8, 'deger: sayi(atr["acilis"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—", rol: .veri)',
     'deger: sayi(atr["acilis"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—", rol: .metin)'),
    ("M14 tasfiye rozeti soluk", K8, "rozetRolu: tasfiye ? .zarar : .soluk", "rozetRolu: .soluk"),
    ("M15 kaldıraç 1 haneli (50.0x)", K8, "SKSayi.kaldirac($0, dil: dil, hane: 0)", "SKSayi.kaldirac($0, dil: dil, hane: 1)"),
    ("M16 başa baş ATR hanesi 1", K8, 'SKSayi.sayi($0, hane: 2, dil: dil) + " ATR"', 'SKSayi.sayi($0, hane: 1, dil: dil) + " ATR"'),
    ("M17 iflas satırı yok", K8, 'if metin(k["seferSonu"]) == "IFLAS" {', 'if metin(k["seferSonu"]) == "BITTI" {'),
    ("M18 sayı çevrilir (tekli eksi)", K8, 'deger: p1x(s["teminatP1x"]).map { eksi($0, dil) } ?? "—"',
     'deger: p1x(s["teminatP1x"]).map { SKSanalDolar.metin(SKTrainPara.dolar(-$0), dil: dil) } ?? "—"'),
    # ── kablo ──
    ("M19 SKKalipKarnesi P08 vakası yok", KK, 'case "P08": SKP08Karnesi(karne: karne)\n', ""),
    ("M20 varMi P08 yok", KK, '"P07", "P08", "P09"', '"P07", "P09"'),
    ("M21 SKKarne kart bağı yok", KA, "if tur.kalip == .tasfiye {", "if tur.kalip == .likidite, false {"),
    ("M22 tasfiyede GROSS iki kez", KA, ', tur.sonuc?["kapanis"]?.metinDegeri != "tasfiye" {', " {"),
    ("M23 saf blok AppLocale okur", K8, "        let dil = soz.dil\n        let tasfiye", "        let dil = AppLocale.paraDili\n        let tasfiye"),
    # ── sözlük ──
    ("M24 TR anahtar yok", TR, '"sk.train.p08.karne.cikisUcreti" = "ÇIKIŞ ÜCRETİ";\n', ""),
    ("M25 TR = EN", TR, '"sk.train.p08.karne.fiyatKaybi" = "FİYAT KAYBI";', '"sk.train.p08.karne.fiyatKaybi" = "PRICE LOSS";'),
    ("M26 EN bayt bozuk (pilot)", EN, '"sk.train.p08.karne.cikisUcreti" = "EXIT FEE";', '"sk.train.p08.karne.cikisUcreti" = "CLOSE FEE";'),
    ("M27 TR bayt bozuk (elle tablo)", TR, '"sk.train.p08.karne.kalanBakim" = "KALAN BAKIM";', '"sk.train.p08.karne.kalanBakim" = "KALAN TEMİNAT";'),
    ("M29 BAŞA BAŞ ATR metne gömülür (Z1)", K8, 'basaBasAtr = sayi(bb["atr"]).map { SKSayi.sayi($0, hane: 2, dil: dil) + " ATR" }',
     'basaBasAtr = nil'),
    ("M30 ATR parçası metin renginde (Z1)", K8, "+ Text(verbatim: ek).foregroundColor(Self.renk(.veri)))", "+ Text(verbatim: ek).foregroundColor(Self.renk(s.rol)))"),
    ("M31 tasfiyede FEE toplamı üçüncü kez (Z2)", KA, '            if tur.sonuc?["kapanis"]?.metinDegeri != "tasfiye" {\n                SKKarneSatiri(etiket: String(format: AppLocale.t("sk.train.etiket.ucret"',
     '            if true {\n                SKKarneSatiri(etiket: String(format: AppLocale.t("sk.train.etiket.ucret"'),
    ("M28 rozet «tasfiye» anahtarına döner (KARAR 57)", K8, 'soz.t("sk.m3.piyasa.pozisyon.likide", "LIQUIDATED")', 'soz.t("sk.train.p08.karne.tasfiye", "LIQUIDATED")'),
    ("X198-a kalan bakım satırı sabit zarar («$0.00» kırmızı)", K8, 'rol: kayipRolu(p1x(s["kalanBakimP1x"]))', "rol: .zarar"),
    ("X198-b döküm rolü ham varlıktan (sıfır zarar)", K8, "guard let p1x, SKSanalDolar.yon(SKTrainPara.dolar(p1x)) != 0 else { return .soluk }",
     "guard p1x != nil else { return .soluk }"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
