"""
`x422_p03_cagri_guard` mutasyon sınavı (#422).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
K = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
DOSYALAR = (EN, TR, K, "tools/numbers/x422_p03_cagri_guard.py")

MUTASYONLAR = [
    ("M1 EN şart baytı", EN, '"sk.train.p03.sartSatiri.ust" = "Wait = candle closes above %1$@ and volume > %2$@ %3$@";',
     '"sk.train.p03.sartSatiri.ust" = "Wait = candle closes above %1$@";'),
    ("M2 TR şart baytı (alt)", TR, '"sk.train.p03.sartSatiri.alt" = "Bekle = mum %1$@ altında kapanır ve hacim > %2$@ %3$@";',
     '"sk.train.p03.sartSatiri.alt" = "Bekle = mum %1$@ altında kapanır";'),
    ("M3 TR ücret tahmini baytı", TR, '"sk.train.etiket.ucretTahmin" = "%1$@ giriş, ≈%2$@ çıkış";',
     '"sk.train.etiket.ucretTahmin" = "%1$@ giriş, %2$@ çıkış";'),
    ("M4 kart iki satırı çağırmaz", K, "            aralikSatirlari(t, dil)\n            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n",
     "            aralikSatirlari(t, dil)\n"),
    ("M5 iki satır tuşların altına kayar", K,
     "            aralikSatirlari(t, dil)\n            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n            if pencereKapali {",
     "            aralikSatirlari(t, dil)\n            if pencereKapali {"),
    ("M6 şart cümlesi çizilmez", K, "            Text(verbatim: sart)\n", "            Text(verbatim: \"\")\n"),
    ("M7 ücret satırı çizilmez", K, "            SKKotasyonSatiri(etiket: u.etiket, deger: u.deger, degerRengi: .rdlSoluk)\n",
     "            EmptyView()\n"),
    ("M8 oran sabit yazılır", K, 'Self.ucretTahmini(oran: baglam.ders.sabitler["FEE"]?.deger.sayi,',
     "Self.ucretTahmini(oran: 0.001,"),
    ("M9 boyut sabit yazılır", K, 'boyut: baglam.ders.sabitler["SIZE"]?.deger.sayi, dil: dil)',
     "boyut: 1000, dil: dil)"),
    ("M10 ücret içinde sabit tutar", K, "let tutar = SKIkiPlanKarneSunum.eksi(boyut * oran, dil)",
     "let tutar = SKIkiPlanKarneSunum.eksi(1.0, dil)"),
    ("M11 eksiltme: hacim satırı düşer", K,
     '            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.ortHacim", SKSayi.sayi(n, hane: 0, dil: dil)),',
     '            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.ortHacimX", SKSayi.sayi(n, hane: 0, dil: dil)),'),
    ("M12 yön tek anahtara düşer", K, 'yukari ? "sk.train.p03.sartSatiri.ust" : "sk.train.p03.sartSatiri.alt"',
     '"sk.train.p03.sartSatiri.ust"'),
    ("M13 şart coin adını basmaz", K, "                           SKDefterSunum.kisaAd(sembol))",
     '                           "")'),
    ("M14 etiket oranı göstermez", K, "return (SKUcretSatiri.etiket(oran: oran), ", "return (SKUcretSatiri.etiket(), "),
]
KONTROL = ("K yalnız yorum değişir", K, "/// #422 şart cümlesi (Server", "/// #422 · şart cümlesi (Server")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x422_p03_cagri_guard.py")],
                          env={**os.environ, "SK_X422_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in DOSYALAR:
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x422_p03_cagri_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x422_p03_cagri_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
