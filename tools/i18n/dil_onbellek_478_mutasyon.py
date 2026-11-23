#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — dil_onbellek_478_guard.py (#478, 2026-11-23)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyonlar tür-doğrudur (aynı imza, derlenir);
derlenmeyen mutasyonu nöbet "prob DERLENMEDİ" diye kırmızı yakar ve bu
sınav onu GEÇMİŞ SAYMAZ (yasa adı çıktıda aranır).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
BH = KOK / "CryptoHighway/Utils/BuyukHarf.swift"
CE = KOK / "CryptoHighway/Components/Tutorial/CoachmarkEngine.swift"
NOBET = Path(__file__).with_name("dil_onbellek_478_guard.py")

MUTASYONLAR = [
    ("M1 iki gözcü de susar (bildirim + KVO)", "D1", BH,
     [("object: nil, queue: nil) { _ in bayatla() }", "object: nil, queue: nil) { _ in }"),
      ("            UygulamaDili.bayatla()\n", "            _ = keyPath\n")]),
    ("M2 KVO gözcüsü susar (süreç dışı yazım görülmez)", "D5", BH,
     [("            UygulamaDili.bayatla()\n", "            _ = keyPath\n")]),
    ("M3 bayatla önbelleği düşürmez", "D1", BH,
     [("        nesil &+= 1\n        bellek = nil\n", "        nesil &+= 1\n")]),
    ("M4 önbellek hiç dolmaz (her okuma UserDefaults)", "D4", BH,
     [("        if nesil == okunan { bellek = k }\n", "        _ = okunan\n")]),
    ("M5 varsayılan dil en değil", "D2", BH,
     [('let k = UserDefaults.standard.string(forKey: "app_language") ?? "en"',
       'let k = UserDefaults.standard.string(forKey: "app_language") ?? "tr"')]),
    ("M6 ikinci doğrudan okuyucu (CoachmarkEngine)", "D6", CE,
     [('private var isTR: Bool { UygulamaDili.kod == "tr" }',
       'private var isTR: Bool { (UserDefaults.standard.string(forKey: "app_language") ?? "en") == "tr" }')]),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=600)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, degisimler in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        yeni = metin
        bayat = False
        for eski, ye in degisimler:
            if yeni.count(eski) < 1:
                bayat = True
                break
            yeni = yeni.replace(eski, ye)
        if bayat:
            print("🔴 %s: bozulacak metin kaynakta yok — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(yeni, encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and ("🔴 %s " % yasa) in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir).
_kod = main()
sys.exit(_kod)
