#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_coins_guard.py (E-3/COINS)

Her mutasyon KENDİ yasasını kırmalıdır; yeşil kalan mutasyon nöbetin o yasayı
aramadığını söyler. Kaynak her mutasyondan sonra baytı baytına geri konur
(SHA karşılaştırılır).

⚠ Mutasyon YORUMA yazılmaz — nöbet yorumları ayıklar.
⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAN betik süite paralel giremez; keşif
  deseni bilerek taşınmaz (kuyruk `_kod = main()`).
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KASA = UYG / "SK" / "Coin" / "SKKasaSayfasi.swift"
MODEL = UYG / "SK" / "Coin" / "SKCoinModel.swift"
GOVDE = UYG / "SK" / "Coin" / "SKCoinsGovdesi.swift"
CARAVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"
PAZAR_VM = UYG / "ViewModel" / "MarketPlaceViewModel.swift"
TR = UYG / "Localization" / "tr.lproj" / "SKCoin.strings"
EN = UYG / "Localization" / "en.lproj" / "SKCoin.strings"
NOBET = Path(__file__).with_name("sk_coins_guard.py")

MUTASYONLAR = [
    ("M1 Kasa takası tek dokunuşta (REVIEW doğrudan takas eder)", "K1", KASA,
     "                            onayAcik = true\n",
     "                            takasEt()\n"),
    ("M2 Caravan alımı tek dokunuşta (BUY doğrudan alır)", "K1", CARAVAN,
     "                        onayAcik = true\n",
     "                        onayliAlim(SKResmiAlimNiyeti(satir: satir, adet: adet, anahtar: UUID().uuidString))\n"),
    ("M3 Kasa net tutarı Double'a döner", "K2", KASA,
     "let net = SKCoinPara.dolarMetni(p1xMetni: islem.netP1x, dil: AppLocale.paraDili) ?? \"—\"",
     "let net = SKSanalDolar.metin(Double(islem.netP1x) ?? 0)"),
    ("M4 istek adedi sayı olur", "K3", MODEL,
     "    let quantity: String\n    /// Tekrar anahtarı",
     "    let quantity: Double\n    /// Tekrar anahtarı"),
    ("M5 yedek fiyat: tahmin canlı akışa kapılı değil", "K4", KASA,
     "let fiyatP1x = canli ? tik.flatMap { SKCoinPara.tikP1x($0.price) } : nil",
     "let fiyatP1x = tik.flatMap { SKCoinPara.tikP1x($0.price) }"),
    ("M6 anahtar girdi değişince yenilenmez", "K5", KASA,
     "        .onChange(of: girdi) { _, _ in yeniAnahtar() }\n", ""),
    ("M7 TR tablosundan anahtar düşer", "K6", TR,
     "\"coin.kasa.ad\" = \"CANLI FİYAT MASASI\";\n", ""),
    ("M8 EN değeri yedekten sapar", "K6", EN,
     "\"coin.defter.bos\" = \"No offers yet.\";",
     "\"coin.defter.bos\" = \"Nothing here.\";"),
    ("M9 coin ağları OFFERS'a sızar", "K7", PAZAR_VM,
     "                self.pairs.removeAll { $0.coinSymbol != nil }\n", ""),
    ("M10 sunucunun 'Vault' dizesi ekrana basılır", "K8", GOVDE,
     "            Text(SKCoinMetin.t(\"coin.defter\"))",
     "            Text(verbatim: \"Vault\")"),
    ("M11 Kasa makbuzu sunucunun sayısını okumaz", "K9", KASA,
     "let ucret = SKCoinPara.dolarMetni(p1xMetni: islem.feeP1x, dil: AppLocale.paraDili) ?? \"—\"",
     "let ucret = \"—\""),
    ("M12 Caravan onayı Gold bakiyesini tek kaynaktan okumaz", "K10", CARAVAN,
     "    private var goldMetni: String { userVM.goldMetni }",
     "    private var goldMetni: String { \"—\" }"),
    ("M13 onay dizesine baskı dili", "K11", EN,
     "\"coin.kasa.onay.baslik.al\" = \"Buy %1$@ %2$@ at the live price?\";",
     "\"coin.kasa.onay.baslik.al\" = \"Buy %1$@ %2$@ at the live price? Last chance!\";"),
    ("M14 Caravan reddi rafın dibine döner", "K12", CARAVAN,
     "                VStack(spacing: normalize(12)) {\n                    raf\n                }",
     "                VStack(spacing: normalize(12)) {\n                    raf\n                    if let hata = servis.alimHatasi { Text(hata.metinAnahtari) }\n                }"),
    ("M15 Caravan reddi satıra kapılı değil", "K12", CARAVAN,
     "if servis.alimHatasiSatiri == satir.itemCode, let hata = servis.alimHatasi {",
     "if let hata = servis.alimHatasi {"),
    ("M16 Caravan reddi satırdan silinir", "K12", CARAVAN,
     "                if servis.alimHatasiSatiri == satir.itemCode, let hata = servis.alimHatasi {\n                    SKYuzeyDurumu(metin: SKCoinMetin.t(hata.metinAnahtari), renk: .rdlZarar)\n                }\n",
     ""),
    ("M17 Kasa durum satırı REVIEW'dan sonra", "K12", KASA,
     "                    durumSatiri(denetim, canli: canli)\n", ""),
    ("M18 NOT AVAILABLE ham kod basar", "K13", CARAVAN,
     "Text(verbatim: ad.adlar.joined(separator: \" · \"))",
     "Text(verbatim: eksik.joined(separator: \" · \"))"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


_kod = main()
sys.exit(_kod)
