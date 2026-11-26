#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
`x440_seyreltme_guard` mutasyon sınavı (#440).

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

MUTASYONLAR = [
    ("M1 kovanın erken uç noktası (en düşük / en yüksek) atılır", E, "            if once > ilk, once < sonSira { kalan.append(once) }\n", ""),
    ("M2 kovanın geç uç noktası atılır", E, "            if sonra > ilk, sonra < sonSira, sonra != once { kalan.append(sonra) }\n", ""),
    ("M3 en düşük izlenmez (yalnız en yüksek)", E, "if noktalar[sonSira].y < noktalar[enDusuk].y { enDusuk = sonSira }", "if noktalar[sonSira].y > noktalar[enDusuk].y { enDusuk = sonSira }"),
    ("M4 en yüksek izlenmez (yalnız en düşük)", E, "if noktalar[sonSira].y > noktalar[enYuksek].y { enYuksek = sonSira }", "if noktalar[sonSira].y < noktalar[enYuksek].y { enYuksek = sonSira }"),
    ("M5 kovanın son noktası atılır (canlı nokta dahil)", E, "            if sonSira > ilk { kalan.append(sonSira) }\n", ""),
    ("M6 kovanın ilk noktası yalnız seride ilkse kalır", E, "            kalan.append(ilk)\n", "            if ilk == 0 { kalan.append(ilk) }\n"),
    ("M7 kova 8 pt (çizgiden geniş)", E, "static let seyreltKovaEni: Double = 2", "static let seyreltKovaEni: Double = 8"),
    ("M8 kova 0,25 pt (seyreltmez)", E, "static let seyreltKovaEni: Double = 2", "static let seyreltKovaEni: Double = 0.25"),
    ("M9 kovalar pencereye oturur (kayınca noktalar değişir)", E, "func kovaNo(_ x: Double) -> Double { (x / sure).rounded(.down) }", "func kovaNo(_ x: Double) -> Double { ((x - bas) / sure).rounded(.down) }"),
    ("M10 okunamayan girdide boş döner", E, "else { return Array(noktalar.indices) }", "else { return [] }"),
    ("M11 seri seyreltilmeden çizilir", G, "Array(seyrek[$0.kuyrukBas...]) } ?? seyrek", "Array(seyrek[$0.kuyrukBas...]) } ?? cizilen"),
    ("M12 seyreltme kırpılmamış veriden", G, "Self.seyrekMumlar(cizilen, bas: domainStart", "Self.seyrekMumlar(items, bas: domainStart"),
    ("M13 seyreltme eni sabit 0 (hiç seyreltmez)", G, "son: son.timeIntervalSince1970, en: Double(en))", "son: son.timeIntervalSince1970, en: 0)"),
    ("M14 seyreltme y = açılış", G, "SKGrafikEksenIsaretleri.seyrelt(mumlar.map { SKGrafikEksenIsaretleri.Nokta(x: $0.openTime, y: $0.close) }", "SKGrafikEksenIsaretleri.seyrelt(mumlar.map { SKGrafikEksenIsaretleri.Nokta(x: $0.openTime, y: $0.open) }"),
    ("M15 tik animasyonu kapatılır", G, ".animation(veriHareketi, value: items.last?.close)", ".animation(nil, value: items.last?.close)"),
    ("M16 veri hareketi yok", G, "let veriHareketi: Animation? = RDLMotion.honest(RDLMotion.reveal)", "let veriHareketi: Animation? = nil"),
    ("M17 ölçek seyreltilmiş seriden", G, "let closes: [Double] = items.map(\\.close)", "let closes: [Double] = Self.seyrekMumlar(items, bas: domainStart, son: domainEnd, en: 40).map(\\.close)"),
    ("M18 kural derlenmez", E, "    static func seyrelt(_ noktalar: [Nokta], bas: Double", "    static func seyrelt(_ noktalar: [Nokta] bas: Double"),
]
KONTROL = ("K yalnız yorum değişir", E, "/// #440 (Piyasa boşta 160–300 ms/s): canlı tik", "/// #440 (Piyasa boşta, yorum): canlı tik")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x440_seyreltme_guard.py")],
                          env={**os.environ, "SK_X440_KOK": str(kok)},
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
        for rel in (G, E):
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        (gecici / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / "tools/numbers/x440_seyreltme_guard.py", gecici / "tools/numbers/x440_seyreltme_guard.py")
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
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x440_seyreltme_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x440_seyreltme_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
