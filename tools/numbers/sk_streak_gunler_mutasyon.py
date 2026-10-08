#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_streak_gunler_guard.py (sk-streak-2, 2026-10-08)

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
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
NOBET = Path(__file__).with_name("sk_streak_gunler_guard.py")

SERVIS = UYG / "SK/Servis/SKIlerlemeServisi.swift"
TR = UYG / "Localization/tr.lproj/SKIlerleme.strings"

MUTASYONLAR = [
    ("M1 kept üç hâlini kaybeder", "G1", SERVIS,
     "    let kept: Bool?\n", "    let kept: Bool\n"),
    ("M2 eski sunucu decode'u kırılır (week zorunlu)", "G1", SERVIS,
     "    let week: [SKHaftaSatiriDTO]?\n", "    let week: [SKHaftaSatiriDTO]\n"),
    ("M3 ölçülmeyen hafta satırı 'yapılmadı'ya çökertilir", "G2", GORUNUM,
     "        switch satir.done {", "        switch satir.done ?? false {"),
    ("M4 nil gün dalı düşer", "G2", GORUNUM,
     """            case nil:
                sekil.strokeBorder(cerceve, lineWidth: 1)
                Text(verbatim: ZeroLaw.unknownTight)""",
     """            default:
                sekil.strokeBorder(cerceve, lineWidth: 1)
                Text(verbatim: ZeroLaw.unknownTight)"""),
    ("M5 bilinmeyen gün boş kutu olur", "G3", GORUNUM,
     "                Text(verbatim: ZeroLaw.unknownTight)\n                    .rdlYazi(.satir)\n                    .skTekSatir()\n                    .foregroundStyle(Color.rdlSolukIkincil)",
     "                EmptyView()"),
    ("M6 ilk adımlar pencereye geri döner", "G4", GORUNUM,
     "let liste = y.all ?? y.steps", "let liste = y.steps"),
    ("M7 '15' sabiti yazılır", "G4", GORUNUM,
     "if y.progress.total > 0, y.progress.done >= y.progress.total {",
     "if y.progress.total > 0, y.progress.done >= 15 {"),
    ("M8 28 kapısı gevşer", "G5", GORUNUM,
     "$0.count == SKGunKaydiDTO.sayi", "$0.count > 0"),
    ("M9 TR tablosu yeni anahtarı unutur", "G6", TR,
     '"ilerleme.hafta.sayilmiyor" =', '"ilerleme.hafta.sayilmiyorr" ='),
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
