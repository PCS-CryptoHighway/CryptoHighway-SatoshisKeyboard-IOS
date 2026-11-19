#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Blok 544 (R3 I2 · KARAR 142) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (a6812ae1: 1m alan grafiği, soluk aralık çizgisi) geri getirir;
`sk_train_grafik_544_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_grafik_544_guard.py"
T = "CryptoHighway/SK/Train/"
GRA, TPS, CAG, BOL, SIN = (T + "SKTrainGrafigi.swift", T + "Kalip/SKKalipTpSlTur.swift", T + "Kalip/SKKalipCagri.swift",
                           T + "Kalip/SKKalipBolge.swift", T + "Kalip/SKKalipSinyal.swift")
CH = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TER = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
PIY = "CryptoHighway/SK/Servis/SKPiyasaServisi.swift"
IV = "aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler)"

MUTANTLAR = [
    # ── C · çağrı ──
    # 544-c: 546 çağrıyı iki satıra böldü (`dikeyler:`) — çapa tazelendi, mutant aynı eski hâli geri getirir.
    # I-P11a: tp-sl-tur çağrısı `aralik: grafikAraligi` (P11 seçili mum; P01/P05 `IV`'ye düşer) — çapa tazelendi.
    ("M1 P01/P05 terminal grafiği (eski)", TPS, "SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: grafikAraligi, cizgiler: cizgiler,\n",
     "SKFiyatGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), cizgiler: cizgiler, fiyatEkseniOlceklenir: false,\n"),
    ("M3 P03 aralık sabit 15m", CAG, IV, 'aralik: "15m"'),
    ("M3b P01/P05 aralığı IV'ye düşmez", TPS, "guard case .p11(let k)? = kip else { return SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }",
     'guard case .p11(let k)? = kip else { return "15m" }'),
    # 544-c: 545 P04 çağrısına `bantlar:` ve `noktalar:` ekledi — çapalar yeni satırdan.
    ("M4 P04 hacim açık", BOL, "bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari)",
     "bantlar: bantlar, hacim: true, cevirici: cevirici, noktalar: degmeNoktalari)"),
    ("M5 P03 hacim kapalı", CAG, "hacim: true, ", ""),
    # 544-c: 549 turu sembolle okur (`turu(s)`).
    ("M6 P03 ortalama hacim yok", CAG, 'ortalamaHacim: turu(s)?.karar["ortHacim"]?.sayi', "ortalamaHacim: nil"),
    ("M7 P04 çizim çeviricisi düştü", BOL, "bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari)",
     "bantlar: bantlar, noktalar: degmeNoktalari)"),
    # 544-c: 548 çağrıyı iki satıra böldü (`kanalCizgileri + islemCizgileri`).
    ("M8 P02 grafik yok", SIN, f"SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), {IV},\n                               cizgiler: kanalCizgileri + islemCizgileri)",
     "EmptyView()"),
    # ── G · sarmalayıcı ──
    ("M9 sarmalayıcı eksen açık", GRA, "fiyatEkseniOlceklenir: false,", "fiyatEkseniOlceklenir: true,"),
    ("M10 sarmalayıcı alan serisi", GRA, ": .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen),", ": .alan,"),
    # 544-c: 549 sembol geçişinde `gorunenMumlar` verir.
    ("M11 sarmalayıcı 1m", GRA, "TradingChart(candles: gorunenMumlar, symbol: sembol, interval: aralik,",
     'TradingChart(candles: gorunenMumlar, symbol: sembol, interval: "1m",'),
    ("M12 kapanan mum yeniden okunmaz", GRA, "            // Kapanan mum sunucunun kesin değerine otursun (hacim dahil).\n            uyandirma += 1\n", ""),
    ("M13 KARAR 97 katmanı kopuk", GRA, "cevrimdisi: $cevrimdisi, sonIslem: $sonIslem)", "cevrimdisi: .constant(false), sonIslem: $sonIslem)"),
    # ── D · saf davranış ──
    ("M14 dakika 30 sn", GRA, 'case "m": return Double(n) * 60', 'case "m": return Double(n) * 30'),
    ("M15 ay aralığı kabul", GRA, "        default: return nil\n        }\n    }\n\n    /// Server mumu",
     '        case "M": return Double(n) * 2_592_000\n        default: return nil\n        }\n    }\n\n    /// Server mumu'),
    ("M16 aralik her şeyi geçirir", GRA, "guard let d = deger, aralikSaniye(d) != nil else { return nil }", "guard let d = deger else { return nil }"),
    ("M17 ms bölünmez", GRA, "return Mum(acilis: acilisMs / 1000,", "return Mum(acilis: acilisMs,"),
    ("M18 fitil denetimi yok", GRA, "              high >= max(open, close), low <= min(open, close) else { return nil }", "              true else { return nil }"),
    ("M19 tik hacmi siler", GRA, "close: fiyat, hacim: son.hacim, kapanis: son.kapanis))", "close: fiyat, hacim: 0, kapanis: son.kapanis))"),
    ("M20 tik fitili genişletmez", GRA, "high: max(son.high, fiyat), low: min(son.low, fiyat)", "high: son.high, low: son.low"),
    ("M21 yeni mum hizasız", GRA, "let bas = floor(simdi / aralikSn) * aralikSn", "let bas = simdi"),
    ("M22 eski tik kabul", GRA, "aralikSn > 0, simdi >= son.acilis else", "aralikSn > 0 else"),
    ("M23 kırpma üstte yok", GRA, "let ust = max(0, k.y), alt", "let ust = k.y, alt"),
    ("M24 OFFLINE mum renkli", GRA, "cevrimdisi ? (soluk, soluk) : (veri, zarar)", "(veri, zarar)"),
    # ── R · rol (f) ──
    ("M25 P03 aralık soluk (eski)", CAG, 'SKFiyatCizgisi(id: "train.ust", fiyat: ust, renkHex: SKTemaHex.veri',
     'SKFiyatCizgisi(id: "train.ust", fiyat: ust, renkHex: SKTemaHex.soluk'),
    ("M26 P02 kanal noktalı", SIN, "renkHex: SKTemaHex.veri, stil: .kesik, baslik: AppLocale.t(anahtar)",
     "renkHex: SKTemaHex.veri, stil: .noktali, baslik: AppLocale.t(anahtar)"),
    # ── V · varsayılan ──
    ("M27 varsayılan mum", CH, "\n    var seriTuru: SeriTuru = .alan\n", '\n    var seriTuru: SeriTuru = .mum(yukselenHex: "#00FFFF", dusenHex: "#FF0000")\n'),
    ("M28 alan çizgisi inceldi", CH, "                    lineWidth: .two\n", "                    lineWidth: .one\n"),
    ("M29 pencere kaydı alanda da", CH, "            if case .alan = seriTuru { return false }\n", ""),
    ("M30 hacim koşulsuz", CH, "if hacim != nil { hacimSeridiniKur(lightweightCharts) }", "hacimSeridiniKur(lightweightCharts)"),
    ("M34 hacim ölçeği tırnaksız (d1 öncesi)", CH, "chart.priceScale(priceScaleId: Self.jsDizesi(Self.hacimOlcegi))", "chart.priceScale(priceScaleId: Self.hacimOlcegi)"),
    ("M35 eksen genişliği tırnaksız", CH, "chart.priceScale(priceScaleId: TradingChart.Coordinator.jsDizesi(TradingChart.Coordinator.sagOlcek))",
     'chart.priceScale(priceScaleId: "right")'),
    ("M36 jsDizesi tırnaksız", CH, "static func jsDizesi(_ kimlik: String) -> String { \"'\\(kimlik)'\" }", "static func jsDizesi(_ kimlik: String) -> String { kimlik }"),
    ("M37 yükleme öncesi çizgi bekletilmez (eski)", CH, "            coordinator.bekleyenCizgiler = fiyatCizgileri\n            return\n", "            return\n"),
    ("M38 ilk veri dalı çizgisiz döner (eski)", CH, "            coordinator.lastInterval = interval\n            coordinator.fiyatCizgileriniUygula(fiyatCizgileri)\n            return",
     "            coordinator.lastInterval = interval\n            return"),
    # ── T · H ──
    ("X212a sembol değişince eski seri kalır", CH, "                if coordinator.yaziliSonMum != nil {\n                    coordinator.setData(candles: [])\n", "                if coordinator.yaziliSonMum != nil {\n                    _ = 0\n"),
    ("X212b boş dal anahtarı günceller (05-07)", CH, "                    coordinator.eksenBosalt()\n                }\n", "                    coordinator.eksenBosalt()\n                    coordinator.lastSymbol = symbol\n                }\n"),  # X248: dal eksenBosalt ile kapanır
    ("M31 terminal 15m", TER, 'TradingChart(candles: mumlar, symbol: sembol, interval: "1m",', 'TradingChart(candles: mumlar, symbol: sembol, interval: "15m",'),
    ("M32 SKMumDTO hacim aldı", PIY, "    let close: Double\n}\n\n/// `GET /market/klines`", "    let close: Double\n    let volume: Double\n}\n\n/// `GET /market/klines`"),
    ("M33 kline DTO Server'da olmayan alan", PIY, "    let closeTime: Double\n}", "    let closeTime: Double\n    let trades: Double\n}"),
    # ── T · KARAR 159 (X231): SK Terminal mum; Arena · LSA alan; varsayılan alan ──
    ("X231 SK Terminal alan serisine döner", TER, "seriTuru: kaynak == .mum ? .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen) : .alan,", "seriTuru: .alan,"),
    ("X231 SK Terminal kaynak vermez (alan)", "CryptoHighway/SK/Terminal/SKTerminalKoku.swift", ",\n                                   kaynak: .mum)", ")"),
    ("X231 varsayılan mum (Arena · LSA mum olur)", TER, "var kaynak: Kaynak = .alan", "var kaynak: Kaynak = .mum"),
    ("X231 Arena düellosu mum", "CryptoHighway/SK/Arena/SKArenaDuelEkrani.swift", "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d))",
     "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d), kaynak: .mum)"),
    ("X231 LSA mum", "CryptoHighway/SK/Lsa/SKLsaEkrani.swift", "SKFiyatGrafigi(sembol: s.market, cizgiler: cizgiler)",
     "SKFiyatGrafigi(sembol: s.market, cizgiler: cizgiler, kaynak: .mum)"),
    ("X231 mum geçmişi 300 değil", TER, "ham = try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: \"1m\", limit: SKFiyatGrafikSunum.mumSayisi)",
     "ham = try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: \"1m\", limit: 120)"),  # X381: çapa `yukle`nin isteği (ön yükleme ayrı satır)
    ("X231 mum dalı hacim şeridi verir", TER, "dusenHex: renk.dusen) : .alan,", "dusenHex: renk.dusen) : .alan, hacim: nil,"),
    ("X231 görünür mum 60 değil", TER, "static let gorunurMum = 60", "static let gorunurMum = 300"),
    ("X231 mum yolunda fitContent geri", TER, "sonMumGorunumu: kaynak == .mum ? SKFiyatGrafikSunum.gorunurMum : nil,", "sonMumGorunumu: nil,"),
    ("X231 görünüm her yazımda (zıplama)", CH, "                if !gorunumKuruldu, !candles.isEmpty {", "                if !candles.isEmpty {"),
    ("X231 görünümde de fitContent", CH, "                    gorunumKuruldu = true\n", "                    gorunumKuruldu = true\n                    chartRef?.timeScale().fitContent()\n"),
    ("X231 varsayılan görünüm değişir (alan yolları)", CH, "    var sonMumGorunumu: Int? = nil\n", "    var sonMumGorunumu: Int? = 60\n"),
    ("X231 anahtar değişince görünüm kurulmaz", CH, "            coordinator.gorunumKuruldu = false\n", ""),
    ("X231 Arena görünüm verir", "CryptoHighway/SK/Arena/SKArenaDuelEkrani.swift", "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d))",
     "SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d), kaynak: .alan)"),
    ("X231 seri her kaynakta mum (Arena · LSA mum olur)", TER, "seriTuru: kaynak == .mum ? .mum(", "seriTuru: kaynak != .yok ? .mum("),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in ("SK/Servis/SKPiyasaServisi.swift",):
            (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
