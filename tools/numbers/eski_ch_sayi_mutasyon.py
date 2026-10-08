#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — eski_ch_sayi_guard.py (K6 · I-K6-9, dal sk-k6-eskich, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Nöbet kaynağı derlemez (regex); çapalar yine de
derlenebilir Swift olarak yazılır. Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
KART = UYG / "Components/CryptoMarket/OrdersCard.swift"
TRADES = UYG / "Components/CryptoMarket/TradesCard.swift"
SEMBOL = UYG / "Extensions&Enums/SymbolFormatting.swift"
YUK = UYG / "Components/LFAGame/Loadout/TasinanYuk.swift"
API = UYG / "Service/Core/APIClient.swift"
NOBET = Path(__file__).with_name("eski_ch_sayi_guard.py")

MUTASYONLAR = [
    ("M1 dilsiz formattedPrice çağrısı", "E1", KART,
     'Text("$\\(formattedPrice(limitPrice, dil: AppLocale.paraDili))")',
     'Text("$\\(formattedPrice(limitPrice))")'),
    ("M2 formattedPrice SKSayi yerine kendi biçimi", "E2", SEMBOL,
     "func formattedPrice(_ p: Double, dil: SKParaDili) -> String {\n    SKSayi.fiyatSayisi(p, dil: dil)",
     "func formattedPrice(_ p: Double, dil: SKParaDili) -> String {\n    String(format: \"%.2f\", p)"),
    ("M3 kısa sayı harfi EN tablosuna döner", "E2", SEMBOL,
     "tier < dil.harfler.count ? dil.harfler[tier] : suffixes[tier]", "suffixes[tier]"),
    ("M4 eski CH yüzdesi String(format: %.2f%%)", "E3", TRADES,
     "return SKSayi.yuzde(percent, dil: AppLocale.paraDili)", 'return String(format: "%.2f%%", percent)'),
    ("M5 önde × çarpan geri gelir", "E4", YUK,
     'TrueScale.exactAmount(omegatsuCarpani, dil: AppLocale.paraDili) + "x",',
     '"×\\(TrueScale.exactAmount(omegatsuCarpani, dil: AppLocale.paraDili))",'),
    ("M6 ağ hatası cihaz dilinde", "E5", API,
     'case .network: return AppLocale.t("errors.auth.network")',
     'case .network(let e): return "Network Error: \\(e.localizedDescription)"'),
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
        if metin.count(eski) < 1:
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


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir).
_kod = main()
sys.exit(_kod)
