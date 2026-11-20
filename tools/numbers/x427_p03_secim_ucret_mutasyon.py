"""
`x427_p03_secim_ucret_guard` mutasyon sınavı (#427).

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
DOSYALAR = (EN, TR, K, "tools/numbers/x427_p03_secim_ucret_guard.py")

MUTASYONLAR = [
    ("M1 EN doğrulanırsa baytı", EN, '"sk.train.etiket.ucretDogrulanirsa" = "%@ in if confirmed";', '"sk.train.etiket.ucretDogrulanirsa" = "%@ in";'),
    ("M2 TR dolum yok baytı", TR, '"sk.train.etiket.ucretDolumYok" = "dolum yok · %@";', '"sk.train.etiket.ucretDolumYok" = "dolum yok";'),
    ("M3 TR çıkış bekliyor baytı", TR, '"sk.train.etiket.ucretCikisBekliyor" = "%1$@ giriş, çıkış %2$@. mumda";', '"sk.train.etiket.ucretCikisBekliyor" = "%1$@ giriş";'),
    ("M4 EN gerçek baytı", EN, '"sk.train.etiket.ucretGercek" = "%1$@ in, %2$@ out";', '"sk.train.etiket.ucretGercek" = "%1$@ in";'),
    ("M5 seçim bloğu dört hâli kurmaz (eski satır döner)", K, "if let s = g.secim, let u = Self.secimUcreti(", "if let s = g.secim, let u = Self.secimUcretiX("),
    ("M6 M sabit yazılır", K, 'cikisMumu: baglam.ders.sabitler["M"]?.deger.sayi, dil: dil)', "cikisMumu: 5, dil: dil)"),
    ("M7 etiket oranı göstermez", K, 'SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(oran: baglam.ders.sabitler["FEE"]?.deger.sayi), deger: u.metin,', "SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: u.metin,"),
    ("M8 BEKLE şartı yok sayılır (her dolumsuz «doğrulanırsa»)", K, "if secim == Self.bekle && dogrulandi == nil {", "if true {"),
    ("M9 doğrulanırsa tutarı sabit", K, '"sk.train.etiket.ucretDogrulanirsa", SKIkiPlanKarneSunum.eksi(boyut * oran, dil))', '"sk.train.etiket.ucretDogrulanirsa", SKIkiPlanKarneSunum.eksi(1.0, dil))'),
    ("M10 dolum yok tutarı eksi/uydurma", K, '"sk.train.etiket.ucretDolumYok", SKIkiPlanKarneSunum.eksi(0, dil))', '"sk.train.etiket.ucretDolumYok", SKUcretSatiri.deger(1))'),
    ("M11 çıkış ücreti girişle aynı yazılır", K, "SKUcretSatiri.deger(dolumUcretleri[1])", "SKUcretSatiri.deger(dolumUcretleri[0])"),
    ("M12 eksiltme: SIZE satırı düşer", K, 'SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: d.adetMetni)\n            }\n            // #427', 'EmptyView()\n            }\n            // #427'),
    ("M13 tek dolum dalı gerçek ücrete düşer", K, '"sk.train.etiket.ucretCikisBekliyor", SKUcretSatiri.deger(dolumUcretleri[0]),', '"sk.train.etiket.ucretGercek", SKUcretSatiri.deger(dolumUcretleri[0]),'),
    ("M14 #438 kapalı kart yine tahmin gösterir", K, "        if pencereKapali {\n            if let u = Self.secimUcreti(secim: Self.yok,", "        if false {\n            if let u = Self.secimUcreti(secim: Self.yok,"),
    ("M15 #438 kapı karta verilmez", K, "kararAniSatirlari(t, dil, pencereKapali: pencereKapali)", "kararAniSatirlari(t, dil, pencereKapali: false)"),
    ("M16 #438 kapalı dalda seçim BEKLE (doğrulanırsa)", K, "Self.secimUcreti(secim: Self.yok, dogrulandi: nil, dolumUcretleri: []", "Self.secimUcreti(secim: Self.bekle, dogrulandi: nil, dolumUcretleri: []"),
    ("M17 #438 kapalı dal satırı çizmez", K, "                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(oran: baglam.ders.sabitler[\"FEE\"]?.deger.sayi),\n                                 deger: u.metin, degerRengi: .rdlSoluk)", "                EmptyView()"),
    ("M18 #438 kapı yerel (yalnız 409)", K, "        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n            || Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))", "        let pencereKapali = kapananTur == t.id"),
]
KONTROL = ("K yalnız yorum değişir", K, "/// #427 seçim sonrası ücret satırının", "/// #427 · seçim sonrası ücret satırının")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x427_p03_secim_ucret_guard.py")],
                          env={**os.environ, "SK_X427_KOK": str(kok)},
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
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x427_p03_secim_ucret_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x427_p03_secim_ucret_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
