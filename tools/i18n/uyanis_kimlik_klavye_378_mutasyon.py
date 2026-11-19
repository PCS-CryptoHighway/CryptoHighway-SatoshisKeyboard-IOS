#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — uyanis_kimlik_klavye_378_guard.py (sk-orkestra #378, 2026-11-19)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway/SK/Uyanis"
SAHNE = U / "SKUyanisBaglantiSahnesi.swift"
AKIS = U / "SKUyanisAkisi.swift"
NOBET = Path(__file__).with_name("uyanis_kimlik_klavye_378_guard.py")

MUTASYONLAR = [
    ("M1 sahne yine sabit satır basar", "K1", SAHNE,
     "let klavye = SKUyanisKimlikKlavyesi.coz(SKCuzdanServisi.ortak)",
     "let klavye = SKUyanisKimlikKlavyesi.varsayilan"),
    ("M2 404 OFFLINE sayılır", "K2", SAHNE,
     "if servis.kapali { return .kapali }", "if servis.kapali { return .offline }"),
    ("M2b hesap isteyen cevap OFFLINE sayılır", "K2", SAHNE,
     "if servis.hesap { return .hesap }", "if servis.hesap { return .offline }"),
    ("M2c kalan düşüş varsayılan satır (uydurma)", "K2", SAHNE,
     "            return .offline\n        }\n", "            return .varsayilan\n        }\n"),
    ("M3 equipped yokken OFFLINE", "K2", SAHNE,
     "guard let k = durum.keyboard?.equipped else { return .varsayilan }",
     "guard let k = durum.keyboard?.equipped else { return .offline }"),
    ("M4 kaldıraç uydurulur", "K2", SAHNE,
     "case .kusanili(_, let x): return SKSayi.kaldirac(x, dil: dil)",
     "case .kusanili(_, _): return SKSayi.kaldirac(1.0, dil: dil)"),
    ("M5 leaderboard canAsk'e bakmaz", "K3", AKIS,
     "let sor = SKUyanisBaglantiKarari.sor(bagli: d?.connected == true, canAsk: d?.connectPrompt?.canAsk)",
     "let sor = d?.connected != true"),
    ("M6 karar canAsk=false'ta da sorar", "D", AKIS,
     "static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli && canAsk != false }",
     "static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli }"),
    ("M7 karar alan yokken sormaz", "D", AKIS,
     "static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli && canAsk != false }",
     "static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli && canAsk == true }"),
    ("M8 efsane bayrağı düşer", "D", SAHNE,
     "SKKlavyeMerdiveni.gorunenAd(kademe: $0, arti: plus, efsane: legend)",
     "SKKlavyeMerdiveni.gorunenAd(kademe: $0, arti: plus, efsane: false)"),
    ("M9 Prisma yazımı çözülmez", "D", SAHNE,
     '.replacingOccurrences(of: "_", with: "-")', '.replacingOccurrences(of: "_", with: "_")'),
    ("M10 karar enum'u kesilemez", "V1", AKIS,
     "enum SKUyanisBaglantiKarari {", "enum SKUyanisBaglantiKarariX {"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=1200)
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


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/sk_kok_durum_mutasyon.py`).
_kod = main()
sys.exit(_kod)
