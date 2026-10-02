#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — hata_yerinde_guard.py (K1 rol taraması, 2026-10-02)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
CARAVAN = UYG / "SK/Ekranlar/SKCaravanOfficial.swift"
EMIR = UYG / "SK/Terminal/SKEmirPaneli.swift"
BILET = UYG / "SK/Ekranlar/Manipulation/SKManipBileti.swift"
DETAY = UYG / "SK/Ekranlar/Launch/SKLaunchDetayi.swift"
SEFER = UYG / "Components/Sefer/SeferView.swift"
VITRIN = UYG / "View/Main/Profile/ProfileSubViews/ShowcaseManagement.swift"
TEZGAH = UYG / "View/Main/Terminal/TerminalCaravanView.swift"
LS = UYG / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
MAGAZA = UYG / "View/Main/Purchase/PurchaseScreen.swift"
RIFT = UYG / "View/Main/Rift/RiftView.swift"
HUNT = UYG / "Components/Hunt/HuntLedgerView.swift"
NOBET = Path(__file__).with_name("hata_yerinde_guard.py")

MUTASYONLAR = [
    ("M1 Caravan reddi satırdan silinir", "H1", CARAVAN,
     "                if servis.alimHatasiSatiri == satir.itemCode, let hata = servis.alimHatasi {\n",
     "                if false, let hata = servis.alimHatasi {\n"),
    ("M2 Terminal durum bandı kartın dibine döner", "H1", EMIR,
     "            durumBandi\n", ""),
    ("M3 Manip MARKET reddi silinir", "H1", BILET,
     "SKPiyasaHataSatiri(metin: model.hataMetni(.piyasa))", "EmptyView()"),
    ("M4 Launch SELL reddi silinir", "H1", DETAY,
     "SKPiyasaHataSatiri(metin: model.hataMetni(.sat))", "EmptyView()"),
    ("M5 Sefer reddi karttan silinir", "H1", SEFER,
     "if vm.hataSeferi == s.id, let hata = vm.hataMesaji { hataBlogu(hata) }", "EmptyView()"),
    ("M6 Showcase reddi yeniden sessiz", "H1", VITRIN,
     "if let hata = cosmeticVM.slotHatasi {", "if let hata = Optional<String>.none {"),
    ("M7 Manip ortak hata geri", "H2", BILET,
     "SKPiyasaHataSatiri(metin: model.hataMetni(.piyasa))", "SKPiyasaHataSatiri(metin: model.hata)"),
    ("M8 Merchant Zone reddi toast'a döner", "H3", TEZGAH,
     "        if activeSheet != nil {\n            tezgahHatasi = title + \" — \" + error\n            return\n        }\n", ""),
    ("M9 LongShort ön kontrol toast'a döner", "H3", LS,
     "                    onKontrolReddi = (AppLocale.t(\"trade.amount.zeroTitle\"),",
     "                    NotificationCenter.default.post(name: .showInAppToast, object: nil)\n                    onKontrolReddi = (AppLocale.t(\"trade.amount.zeroTitle\"),"),
    ("M10 Store Gold reddi satırdan silinir", "H1", MAGAZA,
     "if caravanTopupsVM.errorItemID == pack.id, let goldErr",
     "if false, let goldErr"),
    ("M11 Rift ENTER reddi silinir", "H1", RIFT,
     "            if vm.hataKaynagi == .giris, let h = vm.hata { hataMetni(h) }\n", ""),
    ("M12 Hunt reddi slottan silinir", "H1", HUNT,
     "            if vm.hataSlotu == hedef.slot, let hata = vm.hataMesaji { hataBlogu(hata) }\n", ""),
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
