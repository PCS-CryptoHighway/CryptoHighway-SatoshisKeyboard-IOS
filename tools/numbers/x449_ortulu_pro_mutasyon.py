#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
`x449_ortulu_pro_guard` mutasyon sınavı (#449).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme kaybı dersi), her mutasyonu tek tek
uygular ve nöbetin KIRMIZI döndüğünü ölçer. Önce mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL
kalmalı. Çapa kaynakta tek değilse mutasyon «KURULAMADI» sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
P = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
A = "CryptoHighway/View/Main/Pro/ProOrtuluAyna.swift"
M = "CryptoHighway/View/Main/Market/Market.swift"
D = "CryptoHighway/SK/Kabuk/SKDunyaKoku.swift"
S = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
YENI = "CryptoHighway/SK/Kabuk/X449YeniIzleyici.swift"

MUTASYONLAR = [
    # K — ürün aynası
    ("M1 örtülüyken yayın geçer", A, "            guard let self, self.kapi.yayinGecer else { return }\n", "            guard let self else { return }\n"),
    ("M2 örtülüyken canlı değer okunur", A, "        if let d = kapi.donuk { return d[keyPath: donuk] }\n", ""),
    ("M3 `ort()` saklamaz", A, "    func ort() { kapi.ort(goruntuAl(model)) }", "    func ort() {}"),
    ("M4 `ac()` yayınlamaz", A, "        if kapi.ac() { objectWillChange.send() }", "        _ = kapi.ac()"),
    ("M5 `ac()` her çağrıda yayınlar", A, "        if kapi.ac() { objectWillChange.send() }", "        _ = kapi.ac(); objectWillChange.send()"),
    ("M6 ikinci `ort()` son görüleni ezer", A, "        if donuk == nil { donuk = simdiki() }", "        donuk = simdiki()"),
    ("M7 kapı açılmaz", A, "        donuk = nil\n        return true", "        return true"),
    ("M8 `ort()` anında yayınlar", A, "    func ort() { kapi.ort(goruntuAl(model)) }", "    func ort() { kapi.ort(goruntuAl(model)); objectWillChange.send() }"),
    ("M9 saklanan fiyat başka alandan", A, "lastError: m.lastError, lastPrice: m.lastPrice,", "lastError: m.lastError, lastPrice: m.day24High,"),
    ("M10 mumlar saklanmaz", A, "                candles: m.candles, isLoading:", "                candles: [], isLoading:"),
    ("M11 mumlar örtülüyken canlı", A, "    var candles: [Candle] { oku(\\.candles, canli: model.candles) }", "    var candles: [Candle] { model.candles }"),
    ("M12 fiyat örtülüyken canlı", A, "    var lastPrice: Double { oku(\\.lastPrice, canli: model.lastPrice) }", "    var lastPrice: Double { model.lastPrice }"),
    ("M13 yüzde kapısı çapraz", A, "oku(\\.dayChangePctBilinen, canli: model.dayChangePctBilinen)", "oku(\\.dayChangeTutarBilinen, canli: model.dayChangePctBilinen)"),
    ("M14 24s en düşük ↔ en yüksek", A, "    var day24Low: Double { oku(\\.day24Low, canli: model.day24Low) }", "    var day24Low: Double { oku(\\.day24High, canli: model.day24Low) }"),
    ("M15 tazelik örtülüyken canlı", A, "    var fiyatTaze: Bool { oku(\\.fiyatTaze, canli: model.fiyatTaze) }", "    var fiyatTaze: Bool { model.fiyatTaze }"),
    ("M16 canlı tik bayrağı saklanmaz", A, "akisCanli: m.akisCanli, canliTikUygulandi: m.canliTikUygulandi)", "akisCanli: m.akisCanli, canliTikUygulandi: false)"),
    ("M17 `start` sahibi düşürür", A, "forceRefresh: forceRefresh, sahip: sahip)", "forceRefresh: forceRefresh, sahip: nil)"),
    ("M18 `start` örtülüyken gitmez", A, "        model.start(symbol: symbol,", "        if ortulu { return }\n        model.start(symbol: symbol,"),
    ("M19 `stop` sahipsiz keser", A, "        model.stop(sahip: sahip)", "        model.stop()"),
    ("M20 `start` yenilemeyi düşürür", A, "interval: interval, forceRefresh: forceRefresh,", "interval: interval, forceRefresh: false,"),
    ("M21 uPnL örtülüyken canlı", A, "    var unrealizedPnl: Decimal { oku(\\.unrealizedPnl, canli: model.unrealizedPnl) }", "    var unrealizedPnl: Decimal { model.unrealizedPnl }"),
    ("M22 uPnL anı saklanmaz", A, "unrealizedPnlAn: m.unrealizedPnlAn,", "unrealizedPnlAn: nil,"),
    ("M23 uPnL bilinen kapısı ters", A, "unrealizedPnlBilinen: m.unrealizedPnlBilinen)", "unrealizedPnlBilinen: !m.unrealizedPnlBilinen)"),
    ("M24 ayna derlenmez", A, "    func ort() { kapi.ort(goruntuAl(model)) }", "    func ort() { kapi.ort(goruntuAl(model) }"),
    ("M25 kapı bloğu işaretsiz", A, "// ORTULU-KAPI:BAS\n", ""),
    ("M26 hata metni saklanmaz", A, "isLoading: m.isLoading, lastError: m.lastError,", "isLoading: m.isLoading, lastError: nil,"),
    ("M27 24s hacim örtülüyken canlı", A, "    var day24Vol: Double { oku(\\.day24Vol, canli: model.day24Vol) }", "    var day24Vol: Double { model.day24Vol }"),
    # B — bağ
    ("M30 Pro modeli yeniden doğrudan izler", P, "    @StateObject private var marketVM: ProPiyasaAynasi\n", "    @EnvironmentObject var marketVM: MarketViewModel\n"),
    ("M31 Pro uPnL modelini doğrudan izler", P, "    @StateObject private var realTimeVM: ProPnlAynasi\n", "    @EnvironmentObject var realTimeVM: RealTimeViewModel\n"),
    ("M32 kabuk eşitlik kapısız", P, "        CryptoView(piyasaModeli: piyasaModeli, pnlModeli: pnlModeli)\n            .equatable()\n", "        CryptoView(piyasaModeli: piyasaModeli, pnlModeli: pnlModeli)\n"),
    ("M33 eşitlik hep yanlış", P, "        a.piyasaModeli === b.piyasaModeli && a.pnlModeli === b.pnlModeli\n", "        false\n"),
    ("M34 eşitlik uPnL modelini atlar", P, "        a.piyasaModeli === b.piyasaModeli && a.pnlModeli === b.pnlModeli\n", "        a.piyasaModeli === b.piyasaModeli\n"),
    ("M35 örtülünce piyasa aynası örtülmez", P, "                    marketVM.ort()\n", ""),
    ("M36 örtülünce uPnL aynası örtülmez", P, "                    realTimeVM.ort()\n", ""),
    ("M37 dönüşte piyasa aynası açılmaz", P, "                    marketVM.ac()\n", ""),
    ("M38 dönüşte uPnL aynası açılmaz", P, "                    realTimeVM.ac()\n", ""),
    ("M39 örtme `stop`tan önce", P, "                    marketVM.stop(sahip: \"pro\")\n                    // #449 — ekran örtüldü", "                    marketVM.ort()\n                    marketVM.stop(sahip: \"pro\")\n                    // #449 — ekran örtüldü"),
    ("M40 gövde ham modelden okur (bayat)", P, "                        price: marketVM.lastPrice,\n                        dayChangePct: marketVM.dayChangePct,", "                        price: piyasaModeli.lastPrice,\n                        dayChangePct: marketVM.dayChangePct,"),
    ("M41 gövde ham uPnL modelinden okur", P, "        let pnl = realTimeVM.unrealizedPnl\n", "        let pnl = pnlModeli.unrealizedPnl\n"),
    ("M42 piyasa aynası başka modelden", P, "_marketVM = StateObject(wrappedValue: ProPiyasaAynasi(piyasaModeli))", "_marketVM = StateObject(wrappedValue: ProPiyasaAynasi(MarketViewModel()))"),
    ("M43 kök `CryptoView`i doğrudan kurar", D, "            ProKoku()   // #449", "            CryptoView(piyasaModeli: MarketViewModel(), pnlModeli: RealTimeViewModel())   // #449"),
    ("M44 kabuk uPnL modelini izlemez", P, "    @EnvironmentObject private var pnlModeli: RealTimeViewModel\n\n    var body", "    private let pnlModeli = RealTimeViewModel()\n\n    var body"),
    ("M45 dönüşte hiçbir ayna açılmaz", P, "                    marketVM.ac()\n                    realTimeVM.ac()\n", ""),
    ("M46 açma örten zincirin dışında (kökün dış `onAppear`i)", P, "                    marketVM.ac()\n                    realTimeVM.ac()\n", "", ("            if !proSimNoticeShown {\n", "            marketVM.ac()\n            realTimeVM.ac()\n            if !proSimNoticeShown {\n")),
    ("M47 `Equatable` düşer", P, "struct CryptoView: View, Equatable {", "struct CryptoView: View {"),
    # R — rol
    ("M50 Piyasa örtülünce akışını kesmez", M, "        marketVM.stop(sahip: \"piyasa\")\n        marketVM.ekranGorunur(\"piyasa\", false)", "        marketVM.ekranGorunur(\"piyasa\", false)"),
    ("M51 yeni izleyici dosyası", YENI, None, "import SwiftUI\nstruct X449YeniIzleyici: View {\n    @EnvironmentObject var marketVM: MarketViewModel\n    var body: some View { Text(\"\\(marketVM.lastPrice)\") }\n}\n"),
    ("M52 var olan dosyada ikinci izleyici", S, "    @EnvironmentObject private var realTimeVM: RealTimeViewModel\n", "    @EnvironmentObject private var realTimeVM: RealTimeViewModel\n    @EnvironmentObject private var marketVM: MarketViewModel\n"),
    ("M53 yeni `@ObservedObject` izleyici", D, "struct SKBekleyenDunya: View {\n", "struct SKBekleyenDunya: View {\n    @ObservedObject var canli: RealTimeViewModel\n"),
    ("M54 Piyasa sahipsiz keser (Pro'nun isteğini de)", M, "        marketVM.stop(sahip: \"piyasa\")\n        marketVM.ekranGorunur(\"piyasa\", false)", "        marketVM.stop()\n        marketVM.ekranGorunur(\"piyasa\", false)"),
]
KONTROL = ("K yalnız yorum değişir", P, "    /// #449 — `RealTimeViewModel`in aynası (uPnL; equity yayını ≤ 10 Hz).", "    /// #449 — `RealTimeViewModel`in aynası (yorum).")

IZ = re.compile(r"MarketViewModel|RealTimeViewModel|\bCryptoView\b")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x449_ortulu_pro_guard.py")],
                          env={**os.environ, "SK_X449_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=900).returncode


def uygula(kok: Path, rel: str, eski: str | None, yeni: str):
    """Dönen: geri alma kaydı (yol → eski metin ya da None = dosya yoktu); çapa tek değilse None."""
    p = kok / rel
    if eski is None:
        if p.exists():
            return None
        p.write_text(yeni, encoding="utf-8")
        return {p: None}
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return {p: asil}


def geri(kayit: dict) -> None:
    for p, asil in kayit.items():
        if asil is None:
            p.unlink(missing_ok=True)
        else:
            p.write_text(asil, encoding="utf-8")


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for p in sorted((KOK / "CryptoHighway").rglob("*.swift")):
            try:
                t = p.read_text(encoding="utf-8")
            except OSError:
                continue
            if IZ.search(t):
                hedef = gecici / p.relative_to(KOK)
                hedef.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(p, hedef)
        (gecici / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / "tools/numbers/x449_ortulu_pro_guard.py", gecici / "tools/numbers/x449_ortulu_pro_guard.py")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for m in MUTASYONLAR:
            ad, rel, eski, yeni = m[:4]
            kayit = uygula(gecici, rel, eski, yeni)
            if kayit is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if len(m) > 4:   # ikinci adım (aynı dosya)
                    p = gecici / rel
                    t = p.read_text(encoding="utf-8")
                    if t.count(m[4][0]) != 1:
                        kalan.append(f"{ad}: KURULAMADI (ikinci çapa tek değil)")
                        continue
                    p.write_text(t.replace(m[4][0], m[4][1]), encoding="utf-8")
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                geri(kayit)
        ad, rel, eski, yeni = KONTROL
        kayit = uygula(gecici, rel, eski, yeni)
        if kayit is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                geri(kayit)
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x449_ortulu_pro_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x449_ortulu_pro_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
