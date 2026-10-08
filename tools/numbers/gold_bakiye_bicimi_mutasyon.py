#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — gold_bakiye_bicimi_guard.py (K3, 2026-10-02)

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
VM = UYG / "ViewModel" / "UserViewModel.swift"
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
HEADER = UYG / "NewComponents" / "Activity" / "HeaderView.swift"
CASH = UYG / "NewComponents" / "Terminal" / "TerminalCashCard.swift"
CARAVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"
NOBET = Path(__file__).with_name("gold_bakiye_bicimi_guard.py")

MUTASYONLAR = [
    ("M1 üst çubuk eski '-' biçimine döner", "G1", USTBAR,
     "gold: userVM.goldMetni,",
     "gold: userVM.goldItem.map { TrueScale.exact($0.availableQuantity) } ?? \"-\","),
    ("M2 Caravan onayı goldItem.quantity okur", "G1", CARAVAN,
     "private var goldMetni: String { userVM.goldMetni }",
     "private var goldMetni: String { userVM.goldItem.map { String($0.quantity) } ?? \"—\" }"),
    ("M3 goldMetni yokluğu '-' basar", "G2", VM,
     "goldBakiyesi.map { TrueScale.exact($0) } ?? ZeroLaw.unknownTight",
     "goldBakiyesi.map { TrueScale.exact($0) } ?? \"-\""),
    ("M4 satır yok = bilinmiyor (Gold 0 kaybolur)", "G2", VM,
     "return goldYanitlandi ? 0 : nil",
     "return nil"),
    ("M5 yanıt koşullu yazılır (23 → 0 görünmez)", "G3", VM,
     "                self?.goldItem = gold\n                self?.goldYanitlandi = true\n",
     "                if let gold { self?.goldItem = gold }\n                self?.goldYanitlandi = true\n"),
    ("M6 yanıt bayrağı yazılmaz", "G3", VM,
     "                self?.goldYanitlandi = true\n", ""),
    ("M7 OFFERS kartı GOLD'u userItems'tan basar", "G4", CASH,
     "Text(goldMu ? userVM.goldMetni\n",
     "Text(goldMu ? \"\\(userItem?.availableQuantity ?? 0)\"\n"),
    ("M8 başlıkta yokluk '?? 0' ile uydurulur", "G5", HEADER,
     "guard let gold = userVM.goldBakiyesi else { return false }",
     "let gold = userVM.goldBakiyesi ?? 0"),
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
