#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — x314_cihaz_kaydi_guard.py (X314, 2026-11-15)
Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAPI = KOK / "CryptoHighway/ViewModel/Notifications/CihazKaydiKapisi.swift"
VM = KOK / "CryptoHighway/ViewModel/Notifications/NotificationsDevicesViewModel.swift"
APP = KOK / "CryptoHighway/AppDelegate.swift"
NOBET = Path(__file__).with_name("x314_cihaz_kaydi_guard.py")

MUTASYONLAR = [
    ("tekrar her zaman (dedupe yok)", "P ·", KAPI,
     "        guard let anahtar, izinli, !kayitSuruyor else { return false }\n        return anahtar != sonYazilan\n",
     "        guard let anahtar, izinli, !kayitSuruyor else { return false }\n        return true\n"),
    ("hiç tekrar yok (gecikme kaybolur)", "P ·", KAPI,
     "        guard let anahtar, izinli, !kayitSuruyor else { return false }\n",
     "        return false\n"),
    ("izin yok sayıldı", "P ·", KAPI,
     "guard let anahtar, izinli, !kayitSuruyor else", "guard let anahtar, !kayitSuruyor else"),
    ("dil anahtarda yok", "P ·", KAPI,
     'return uid + "|" + fcmToken + "|" + dil', 'return uid + "|" + fcmToken'),
    ("boş uid kabul", "P ·", KAPI,
     "guard let uid, !uid.isEmpty, let fcmToken", "guard let uid, let fcmToken"),
    ("tetik boş", "T ·", APP,
     "            NotificationsDevicesViewModel.shared?.fcmTokenGeldi(fcmToken)\n", ""),
    ("izin istendi", "K ·", VM,
     "                self.registerCurrentDevice()\n            }\n        }\n    }\n\n    init() {",
     "                self.requestPermissionAndRegister()\n            }\n        }\n    }\n\n    init() {"),
    ("izin kümesi daraldı", "K ·", VM,
     "case .authorized, .provisional, .ephemeral: izinli = true", "case .authorized: izinli = true"),
    ("kapı atlandı", "K ·", VM,
     "                guard CihazKaydiKapisi.yenidenDene(", "                guard !CihazKaydiKapisi.yenidenDene("),
    ("başarıda anahtar yazılmıyor", "Y ·", VM,
     "            Self.sonYazilanKayit = yazilanAnahtar\n", ""),
    ("çıkışta sıfırlanmıyor", "Y ·", VM,
     "        sonYazilanKayit = nil // X314", "        // sonYazilanKayit = nil X314"),
    ("açılış çift kaydı (dedupe kalktı)", "D ·", VM,
     "            guard CihazKaydiKapisi.istekGerekli(anahtar: anahtar, sonYazilan: sonYazilan) else {",
     "            guard true else {"),
    ("istekGerekli hep evet", "P ·", KAPI,
     "        guard let anahtar else { return true }\n        return anahtar != sonYazilan\n    }\n}",
     "        return true\n    }\n}"),
    ("anahtarsız istek kesildi", "P ·", KAPI,
     "        guard let anahtar else { return true }", "        guard let anahtar else { return false }"),
    ("anahtar istekten önce yazıldı", "Y ·", VM,
     "                ) else { return }\n                self.registerCurrentDevice()",
     "                ) else { return }\n                Self.sonYazilanKayit = anahtar\n                self.registerCurrentDevice()"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=900)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    tutulan = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = dosya.read_bytes()
        ozet = sha(dosya)
        metin = once.decode("utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s → çapa %d kez (tek olmalı)" % (ad, metin.count(eski)))
            continue
        dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
        try:
            rc, cikti = kos()
        finally:
            dosya.write_bytes(once)
        if sha(dosya) != ozet:
            print("🔴 %s → geri yükleme baytı tutmadı" % ad)
            return 1
        if rc == 1 and yasa in cikti:
            tutulan += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet «%s»i YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s" % (tutulan, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if tutulan == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/x308_classic_rozet_mutasyon.py`). Elle koşum: python3 tools/numbers/x314_cihaz_kaydi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
