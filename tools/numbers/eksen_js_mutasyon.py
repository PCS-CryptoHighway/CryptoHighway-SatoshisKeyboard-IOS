#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — eksen_js_guard.py (N6 · K6 · I-K6-3, dal sk-k6-grafik, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Saf bloğa (`EKSEN-JS-SAF`) düşen mutasyon önce
DERLENİR (blok + SKSayi/SKSanalDolar/SymbolFormatting/BuyukHarf, `swiftc
-typecheck`); derlenmezse mutasyon BAYAT sayılır (memory: derlenmeyen mutasyon
askıda). Uygulama gövdesindeki (WKWebView/SwiftUI) mutasyonlar tür-doğru
seçilmiştir: aynı türden değer koyar, çağrı imzasını bozmaz.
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
TC = UYG / "NewComponents/Crypto/TradingChart.swift"
MUM = UYG / "SK/Bilesen/SKMumGrafigi.swift"
CV = UYG / "View/Main/Terminal/CryptoView.swift"
NOBET = Path(__file__).with_name("eksen_js_guard.py")
DERLE = [UYG / "SK/Cekirdek/SKSayi.swift", UYG / "SK/Cekirdek/SKSanalDolar.swift",
         UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
BAS, SON = "// EKSEN-JS-SAF:BAS", "// EKSEN-JS-SAF:SON"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

MUTASYONLAR = [
    ("M1 JS binlik gruplaması yok", "N6 JS", TC,
     "s[0].replace(/\\B(?=(\\d{3})+(?!\\d))/g,b)", "s[0]"),
    ("M2 TR ayraçları dilden gelmez", "N6 JS", TC,
     "'\\(dil.binlik)','\\(dil.ondalik)'", "',','.'"),
    ("M3 sıfıra yuvarlanan negatif eksi taşır", "N6 JS", TC,
     "(n<0&&!z?'-':'')", "(n<0?'-':'')"),
    ("M4 hane son kapanıştan değil (sabit 2)", "N6 JS", TC,
     "return SKSanalDolar.fiyatBasamagi(f)", "return 2"),
    ("M5 zaman ekseni cihaz/EN yereli", "N6 JS", TC,
     'dil == .tr ? "tr-TR" : "en-US"', '"en-US"'),
    ("M6 eksen $ taşır", "N6 JS", TC,
     "return function(p){return E(p,h,b,o);}", "return function(p){return '$'+E(p,h,b,o);}"),
    ("M7 biçimleyici Swift köprüsü (.closure)", "N6 BAĞ", TC,
     "priceFormatter: .javaScript(bicimleyici(hane: hane, dil: dil, gizle: gizle))",
     "priceFormatter: .closure({ String($0) })"),
    # X102 · etiket arkasındaki yuvarlak eksen sayısı
    ("X1 çizginin kendi etiketi de gizlenir", "N6 JS", TC, "if(p!==G[i]&&Math.abs(p-G[i])<G[i]*r)", "if(Math.abs(p-G[i])<G[i]*r)"),
    ("X2 yuvarlak olmayan değer de gizlenir", "N6 JS", TC, "if(Number(p.toPrecision(4))===p){", "if(true){"),
    ("X3 oran aşağı yuvarlanır", "N6 JS", TC, "(r / k).rounded(.up) * k", "(r / k).rounded(.down) * k"),
    ("X4 gizleme boşken metin değişir", "N6 JS", TC, "guard !gizle.merkezler.isEmpty, gizle.oran > 0, gizle.oran.isFinite else {", "guard gizle.oran >= 0, gizle.merkezler.count >= 0, false else {"),
    ("X5 eksen gizlemeyi yazmaz", "N6 BAĞ", TC, "SKEksenJS.yerellestirme(hane: hane, dil: dil, gizle: eksenGizle)", "SKEksenJS.yerellestirme(hane: hane, dil: dil, gizle: .bos)"),
    # X208 · canlı fiyat (LWC son değer etiketi) arkasındaki yuvarlak eksen sayısı
    ("X6 canlı fiyat merkez değil", "N6 BAĞ", TC, "+ (canli.map { [$0] } ?? [])", "+ ([] as [Double])"),
    ("X7 canlı tikte yuvarlak fiyat kümeden düşmez", "N6 JS", TC, "if p != L, abs(p - L) < L * r, yuvarlakMi(p)", "if abs(p - L) < L * r, yuvarlakMi(p)"),
    ("X8 gizli küme sınırı kapalı (≤)", "N6 JS", TC, "if p != L, abs(p - L) < L * r, yuvarlakMi(p)", "if p != L, abs(p - L) <= L * r * 1.02, yuvarlakMi(p)"),
    ("X9 gizli kümede yuvarlak sınaması yok", "N6 JS", TC, "if p != L, abs(p - L) < L * r, yuvarlakMi(p)", "if p != L, abs(p - L) < L * r"),
    ("X10 canlı tik kapıdan geçmez", "N6 BAĞ", TC, "SKEksenJS.canliYenidenYazilir(yazili: yazilanCanli, yeni: candle.close, oran: eksenGizle.oran)", "false"),
    # #518: c82ecabae `setData` ile `updateLast` arasına X381 `boyaninca` girdi → çapa setData kapanışı + X381 yorumu.
    ("X11 çizgisiz grafikte ölçülmez", "N6 BAĞ", TC, "            DispatchQueue.main.async { [weak self] in self?.eksenGizlemeyiOlc() }\n        }\n\n        /// X381 (G5)", "            if !cizgiler.isEmpty { DispatchQueue.main.async { [weak self] in self?.eksenGizlemeyiOlc() } }\n        }\n\n        /// X381 (G5)"),
    ("X12 çizgi ölçümü her güncellemede", "N6 BAĞ", TC, "if degisti { DispatchQueue.main.async", "if true || degisti { DispatchQueue.main.async"),
    ("X13 aynı küme yine yazılır", "N6 JS", TC, "        return a != b\n", "        return a != b || true\n"),
    ("X14 merkez ızgarası kaba (adım ×10)", "N6 JS", TC, "let us = floor(log10(alt)) - 3", "let us = floor(log10(alt)) - 2"),
    ("X15 yalnız ilk merkez (çizgi + canlı birlikte)", "N6 JS", TC, "for(var i=0;i<G.length;i++){", "for(var i=0;i<1;i++){"),
    ("M8 setData ekseni kurmaz", "N6 BAĞ", TC,
     "                eksenUygula(hane: SKEksenJS.hane(sonKapanis: son.close), dil: dil)\n",
     "                _ = son\n"),
    ("M9 minMove hane ile uyumsuz", "N6 BAĞ", TC,
     "precision: Double(hane), minMove: enKucukAdim(hane: hane)", "precision: Double(hane), minMove: 0.01"),
    ("M10 dil değişimi eksene yazılmaz", "N6 BAĞ", TC,
     "            coordinator.eksenUygula(hane: e.hane, dil: dil)\n", "            _ = e\n"),
    ("M11 çağrı dili sabit EN", "N6 BAĞ", CV,
     "dil: AppLocale.paraDili,", "dil: .en,"),
    ("M12 mum grafiği son fiyatı EN", "N6 BAĞ", MUM,
     "SKSayi.fiyatSayisi(son.close, dil: dil)", "SKSayi.fiyatSayisi(son.close, dil: .en)"),
    ("M13 mum grafiği sağ payı sabit 54", "N6 BAĞ", MUM,
     "let sagPay = ceil(sonEtiket.measure(in: boyut).width) + 8", "let sagPay: CGFloat = 54"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def derlenir(dosya, metin, eski):
    """Saf bloğa düşen mutasyon derlenmeli; blok dışı uygulama gövdesi tür-doğru seçildi."""
    if dosya != TC or not (metin.index(BAS) < metin.index(eski) < metin.index(SON)):
        return True, ""
    yeni = dosya.read_text(encoding="utf-8")
    blok = "import Foundation\n" + yeni[yeni.index(BAS): yeni.index(SON)]
    with tempfile.TemporaryDirectory() as td:
        saf = Path(td) / "eksen_js_saf.swift"
        saf.write_text(blok, encoding="utf-8")
        d = subprocess.run(["xcrun", "swiftc", "-typecheck", *map(str, DERLE), str(saf)], capture_output=True,
                           text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, cwd=td)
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
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta tek değil (%d) — sınav bayat." % (ad, metin.count(eski)))
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            ok, hata = derlenir(dosya, metin, eski)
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
