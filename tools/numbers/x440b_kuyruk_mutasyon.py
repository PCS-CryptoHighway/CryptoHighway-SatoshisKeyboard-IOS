#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
`x440b_kuyruk_guard` mutasyon sınavı (#440 ikinci aşama).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme kaybı dersi), her mutasyonu tek tek
uygular ve nöbetin KIRMIZI döndüğünü ölçer. Önce mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL
kalmalı. Çapa kaynakta tek değilse mutasyon «KURULAMADI» sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
G = "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
E = "CryptoHighway/NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
K = "CryptoHighway/Components/CryptoMarket/GrafikGovdeKatmani.swift"

MUTASYONLAR = [
    ("M1 son kova oynak sayılmaz (yalnız son nokta)", E, "            while oynak > 0, (xs[oynak - 1] / sure).rounded(.down) == kova { oynak -= 1 }\n", ""),
    ("M2 oynak nokta gövdeye girer", E, "return Kuyruk(sabitSon: oynak, kuyrukBas:", "return Kuyruk(sabitSon: oynak + 1, kuyrukBas:"),
    ("M3 kalem payı yok (dikiş yanlış parçaya değer)", E, "        let pay = kalem / 2 + 0.5\n", "        let pay = 0.0\n"),
    ("M4 dikiş gövdenin son noktasında", E, "let ham = alanSolu + (xs[oynak - 2] - bas) / ptSuresi - pay", "let ham = alanSolu + (xs[oynak - 1] - bas) / ptSuresi - pay"),
    ("M5 dikiş piksele oturmaz", E, "let piksel = (ham * olcek).rounded(.down) / olcek", "let piksel = ham"),
    ("M6 dikiş çizim alanının sol kenarını saymaz", E, "let dikis = bas + (piksel - alanSolu) * ptSuresi", "let dikis = bas + (piksel - alanSolu.rounded()) * ptSuresi"),
    ("M7 kuyruk dikişin dibinde başlar", E, "return Kuyruk(sabitSon: oynak, kuyrukBas: j - 1,", "return Kuyruk(sabitSon: oynak, kuyrukBas: j + 1,"),
    ("M8 maskeler bitişik (aralık 0)", E, "static let kuyrukDikisPayi: Double = 0.01", "static let kuyrukDikisPayi: Double = 0"),
    ("M9 maskeler örtüşür", E, "solSon: dikis - aralik, sagBas: dikis + aralik)", "solSon: dikis + aralik, sagBas: dikis - aralik)"),
    ("M10 maskeler arası yarım piksel", E, "static let kuyrukDikisPayi: Double = 0.01", "static let kuyrukDikisPayi: Double = 0.25"),
    ("M11 kısa seride de bölünür", E, "        guard j >= kuyrukEnAzGovde else { return nil }\n", ""),
    ("M13 dolgu çizim alanının üstünden başlar", E, "return min(1, max(0, (ust - enYuksek) / (ust - alt)))", "return 0"),
    ("M14 dolgu oranı ters", E, "return min(1, max(0, (ust - enYuksek) / (ust - alt)))", "return min(1, max(0, (enYuksek - alt) / (ust - alt)))"),
    ("M15 canlı grafik bütün seriyi çizer", G, "let kuyruk: [Candle] = bolum.map { Array(seyrek[$0.kuyrukBas...]) } ?? seyrek", "let kuyruk: [Candle] = seyrek"),
    ("M16 kuyruk maskesiz", G, "                        .mask { RectangleMark(xStart: .value(\"Time\", kuyrukBasi), xEnd: .value(\"Time\", maskeSagi)) }\n", ""),
    ("M17 kuyruk maskesi gövdenin kenarından", G, "RectangleMark(xStart: .value(\"Time\", kuyrukBasi), xEnd:", "RectangleMark(xStart: .value(\"Time\", govdeSonu), xEnd:"),
    ("M18 gövde oynak noktayı taşır", G, "bolum.map { Array(seyrek[..<$0.sabitSon]) } ?? []", "bolum.map { Array(seyrek[...$0.sabitSon]) } ?? []"),
    ("M19 bölüm seyreltmenin kovasını bilmez", G, "kovaSuresi: SKGrafikEksenIsaretleri.seyreltKovaSuresi(bas: domainStart.timeIntervalSince1970, son: domainEnd.timeIntervalSince1970, en: Double(cizimAlaniEni)))", "kovaSuresi: nil)"),
    ("M20 dikiş ≥ 1 pt kapılı enden", G, "alanEni: Double(cizimAlaniTamEni), olcek:", "alanEni: Double(cizimAlaniEni), olcek:"),
    ("M21 piksel ölçeği sabit 1", G, "olcek: Double(ekranOlcegi),", "olcek: 1,"),
    ("M22 canlı grafikte ızgara geri gelir", G, "                        AxisTick().foregroundStyle(Color.rdlMetin)\n                        // X420 denetim 2: güncel", "                        AxisGridLine()\n                        AxisTick().foregroundStyle(Color.rdlMetin)\n                        // X420 denetim 2: güncel"),
    ("M25 dolgu parçanın kendi kutusunda", G, "        .alignsMarkStylesWithPlotArea()\n", ""),
    ("M26 dolgu en üstten başlar", G, ".init(color: renk.opacity(0.22), location: dolguUstu),", ".init(color: renk.opacity(0.22), location: 0),"),
    ("M27 dolgunun başı tam veriden (pencere dışı tepe)", G, "SKGrafikEksenIsaretleri.dolguUstu(enYuksek: seyrek.map(\\.close).max() ?? yMax,", "SKGrafikEksenIsaretleri.dolguUstu(enYuksek: yMax,"),
    ("M29 gövde maskesiz", K, "                .mask { RectangleMark(xStart: .value(\"Time\", maskeSolu), xEnd: .value(\"Time\", govdeSonu)) }\n", ""),
    ("M35 gövde pencere değişiminde akar", K, "        .animation(nil, value: domain)\n", ""),
    ("M36 gövde yeni mumda zıplar", K, "        .animation(veriHareketi, value: mumSayisi)\n", ""),
    ("M37 gövde ayrı çerçevede", K, "        .frame(width: en, height: boy)\n", ""),
    ("M23 gövde katmanı gövdesiz", G, "                        GrafikGovdeKatmani(\n                            govde: govde,", "                        GrafikGovdeKatmani(\n                            govde: [],"),
    ("M24 gövde her tikte yeniden kurulur (eşitlik yok)", G, "                        .equatable()\n", ""),
    ("M28 gövde tikle akar", K, "    let mumSayisi: Int\n", "    let mumSayisi: Int\n    var sonKapanis: Double? = nil\n"),
    ("M30 gövde ızgarasız (saat)", K, "            AxisMarks(values: ticks) { _ in\n                AxisGridLine()\n", "            AxisMarks(values: ticks) { _ in\n"),
    ("M31 gövde söz taşır (çizim alanı küçülür)", K, "            AxisMarks(position: .trailing, values: .automatic) { _ in\n                AxisGridLine()\n", "            AxisMarks(position: .trailing, values: .automatic) { _ in\n                AxisGridLine()\n                AxisValueLabel()\n"),
    ("M32 gövde çizim alanına oturmaz", G, "                        .offset(x: cizimAlani.minX, y: cizimAlani.minY)\n", ""),
    ("M33 gövde grafiğin bütün çerçevesinde", G, "en: cizimAlani.width, boy: cizimAlani.height", "en: normalizeWidth(360), boy: cizimBoyu"),
    ("M34 gövdenin eşitliği elle (girdi atlar)", K, "    var body: some View {\n        Chart {", "    static func == (a: Self, b: Self) -> Bool { a.mumSayisi == b.mumSayisi }\n\n    var body: some View {\n        Chart {"),
    ("M38 tik animasyonu kapatılır", G, ".animation(veriHareketi, value: items.last?.close)", ".animation(nil, value: items.last?.close)"),
    ("M39 kural derlenmez", E, "    static func kuyrukBol(_ xs: [Double], bas: Double", "    static func kuyrukBol(_ xs: [Double] bas: Double"),
]
KONTROL = ("K yalnız yorum değişir", E, "/// #440 ikinci aşama (Piyasa boşta patlama): canlı tik", "/// #440 ikinci aşama (yorum): canlı tik")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x440b_kuyruk_guard.py")],
                          env={**os.environ, "SK_X440B_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=900).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in (G, E, K):
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        (gecici / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / "tools/numbers/x440b_kuyruk_guard.py", gecici / "tools/numbers/x440b_kuyruk_guard.py")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x440b_kuyruk_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x440b_kuyruk_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
