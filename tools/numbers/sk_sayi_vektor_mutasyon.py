#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_sayi_vektor_guard.py (K6 · I-K6-1, dal sk-k6-cekirdek, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Swift çapası önce DERLENİR (derlenmeyen mutasyon
"ölçülemedi" doğurur, yasayı sınamaz — memory: macos-no-timeout-mutation-compile);
derlenmezse mutasyon BAYAT sayılır. Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SAYI = UYG / "SK/Cekirdek/SKSayi.swift"
SD = UYG / "SK/Cekirdek/SKSanalDolar.swift"
KM = UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift"
PB = UYG / "SK/Bilesen/SKPiyasaBicim.swift"
AYNA = KOK / "tools/numbers/sayi-vektorleri.json"
NOBET = Path(__file__).with_name("sk_sayi_vektor_guard.py")
DERLE = [UYG / "SK/Cekirdek/SKSayi.swift", SD, KM, UYG / "SK/Uyanis/SKStrikeBicim.swift",
         UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

MUTASYONLAR = [
    ("M1 tam yarım çifte yuvarlanır (printf %.Nf)", "N1", SAYI,
     "let yukari = (r - 0.5) + artik >= 0", "let yukari = (r - 0.5) + artik > 0 || ((r - 0.5) + artik == 0 && q.truncatingRemainder(dividingBy: 2) == 1)"),
    ("M2 FMA artığı yok sayılır (n·10^h).rounded", "N1", SAYI,
     "let yukari = (r - 0.5) + artik >= 0", "let yukari = r >= 0.5"),
    ("M3 TR ondalık ayracı nokta", "N1", SD,
     'var ondalik: String { self == .tr ? "," : "." }', 'var ondalik: String { self == .tr ? "." : "." }'),
    ("M4 TR yüzde % sonda", "N1", SAYI,
     'return dil == .tr ? isaret + "%" + govde : isaret + govde + "%"\n    }\n\n    /// Yüzdenin GÖVDESİ',
     'return isaret + govde + "%"\n    }\n\n    /// Yüzdenin GÖVDESİ'),
    ("M5 sıfıra yuvarlanan negatif eksi taşır", "N1", SAYI,
     'let isaret = sifir ? "" : (n < 0 ? "-" : (isaretli ? "+" : ""))', 'let isaret = n < 0 ? "-" : (isaretli ? "+" : "")'),
    ("M6 fiyat eksisi $'dan sonra", "N1", SAYI,
     'return s.hasPrefix("-") ? "-$" + s.dropFirst() : "$" + s', 'return "$" + s'),
    ("M7 dize sıfır değerde eksi taşır", "N1", SAYI,
     'return (eksi && !sifir ? "-" : "") + grupla(tam, dil.binlik)', 'return (eksi ? "-" : "") + grupla(tam, dil.binlik)'),
    ("M8 dilli fiyat sarmalayıcısı SKSayi'ye devretmez", "N1", SD,
     "    public static func fiyat(_ fiyat: Double, dil: SKParaDili) -> String {\n        SKSayi.fiyat(fiyat, dil: dil)",
     "    public static func fiyat(_ fiyat: Double, dil: SKParaDili) -> String {\n        Self.fiyat(fiyat)"),
    ("M9 piyasa adedi SKSayi'ye devretmez (DEVİR)", "N1", PB,
     "SKSayi.sayi(n, hane: abs(n) >= 100 ? 1 : 2, dil: dil)", "adet(n)"),
    ("M10 kaldıraç x'i önde (×)", "N2", SAYI,
     'return sayi(x, hane: hane, dil: dil) + "x"', 'return "×" + sayi(x, hane: hane, dil: dil)'),
    ("M11 çarpan sondaki sıfırı korur", "N2", SAYI,
     "public static func carpan(_ x: Double, dil: SKParaDili, hane: ClosedRange<Int> = 0...2) -> String {\n        guard x.isFinite else { return \"—\" }\n        return sayi(x, hane: hane, dil: dil)",
     "public static func carpan(_ x: Double, dil: SKParaDili, hane: ClosedRange<Int> = 0...2) -> String {\n        guard x.isFinite else { return \"—\" }\n        return sayi(x, hane: hane.upperBound...hane.upperBound, dil: dil)"),
    ("M12 klavye kaldıracı dilsiz kalır", "N2", KM,
     "        SKSayi.kaldirac(x, dil: dil)\n", '        String(format: "%.1fx", x)\n'),
    ("M13 yerel ayna Server'dan sapar", "A", AYNA,
     '"tr": "1.234.567,891"', '"tr": "1,234,567.891"'),
    ("M14 KARAR 154 (a): 1–1000 bandı 3 haneye döner", "N1", SD,
     "        if p >= 1 { return 2 }\n", "        if p >= 1 { return 3 }\n"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def derlenir(dosya):
    if dosya.suffix != ".swift" or dosya not in DERLE:
        return True, ""
    with tempfile.TemporaryDirectory() as td:
        d = subprocess.run(["xcrun", "swiftc", "-typecheck", *map(str, DERLE)], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, cwd=td)
    hata = [l for l in d.stderr.splitlines() if "error:" in l]
    return d.returncode == 0, (hata or [""])[0]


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
            ok, hata = derlenir(dosya)
            rc, cikti = kos() if ok else (-1, "")
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if not ok:
            print("🔴 %s: çapa DERLENMEDİ — mutasyon bayat (%s)" % (ad, hata))
        elif rc == 1 and (yasa + " ") in cikti:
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
