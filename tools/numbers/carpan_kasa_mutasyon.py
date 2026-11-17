#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — carpan_kasa_guard.py (K6 · I-K6-7, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("carpan_kasa_guard.py")
KASA = U / "Extensions&Enums/RDLKasa.swift"

MUTASYONLAR = [
    ("M1 yardımcı x'i büyük bırakır", "K1", KASA, 'length: 1), with: "x")', 'length: 1), with: "X")'),
    ("M2 yardımcı rol kasasını kapatmaz", "K2", KASA, "RDLKasa.buyut(metin)).appBuyukHarf(nil)", "RDLKasa.buyut(metin)).appBuyukHarf(.uppercase)"),
    ("M3 emir paneli rozeti Text'e döner", "K3", U / "SK/Terminal/SKEmirPaneli.swift",
     "            RDLCarpanliMetin(durum.kusanilanKaldirac(servis.acikPozisyonlar).map", "            Text(verbatim: durum.kusanilanKaldirac(servis.acikPozisyonlar).map"),
    ("M4 SKRozet bileşeni Text'e döner", "K3", U / "SK/Bilesen/SKRozet.swift",
     "            RDLCarpanliMetin(metin)\n", "            Text(metin)\n"),
    ("M5 kademe bandı üreticiyle Text'e döner", "K4", U / "SK/Ors/SKKademeMerdiveni.swift",
     "                RDLCarpanliMetin(araligi(b))",
     "                Text(verbatim: SKKlavyeMerdiveni.kaldiracYazisi(b.baslangic, dil: AppLocale.paraDili))"),
    ("M6 kombo sayacı büyük X", "K5", U / "NewComponents/Activity/InstantComboView.swift",
     'Text(verbatim: "\\(lfaStore.displayCombo)x")', 'Text(verbatim: "\\(lfaStore.displayCombo)X")'),
    ("M8 nabız şeridi Text'e döner (Onay 293 kalem 2)", "K3", U / "NewComponents/Common/PulseCollectStrip.swift",
     "                    RDLCarpanliMetin(stripLabel)\n", "                    Text(stripLabel)\n"),
    ("M7 rol deseni körleşir", "VAKUM", NOBET, 'ROL_UST = re.compile(r"\\.rdlYazi\\(\\.(?:"',
     'ROL_UST = re.compile(r"\\.rdlYaziYOK\\(\\.(?:"'),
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
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta tek değil (%d) — sınav bayat." % (ad, metin.count(eski)))
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc != 0 and yasa in cikti:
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
