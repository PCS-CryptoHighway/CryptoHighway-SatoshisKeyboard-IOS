#!/usr/bin/env python3
"""X306 24 SAAT DEĞİŞİM — mutasyon koşusu (2026-11-15) · tools/numbers/x306_24saat_degisim_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X306_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x306_24saat_degisim_guard.py"
SAF = "CryptoHighway/NewComponents/Crypto/SK24SaatDegisim.swift"
MVM = "CryptoHighway/ViewModel/MarketViewModel.swift"
SERVIS = "CryptoHighway/Service/BackendService/MarketService.swift"
DEPO = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
YOKLAMA = "CryptoHighway/Service/RealTime/PriceTickService.swift"
SATIR = "CryptoHighway/View/Main/Pro/CryptoTickerRow.swift"
DETAY = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"

MUTANTLAR = [
    ("M1 referans işareti ters (anlık + değişim)", SAF, "let r = anlik - degisim", "let r = anlik + degisim", "D"),
    ("M2 yüzde anlık fiyata bölünür", SAF, "yuzde: d / referans * 100", "yuzde: d / canli * 100", "D"),
    ("M3 canlı yokken sıfır uydurulur", SAF, "return Goruntu(degisim: gelenDegisim, yuzde: gelenYuzde)", "return Goruntu(degisim: 0, yuzde: 0)", "D"),
    ("M4 anlık 0 iken referans kurulur", SAF, "guard let degisim, degisim.isFinite, anlik.isFinite, anlik > 0", "guard let degisim, degisim.isFinite, anlik.isFinite", "D"),
    ("M5 negatif referans geçer", SAF, "return r.isFinite && r > 0 ? r : nil", "return r", "D"),
    ("M6 sonsuz canlı geçer", SAF, "canli.isFinite, canli > 0 else", "canli > 0 else", "D"),
    ("M7 depo yazarı bağlamaz (eski hâl)", MVM, "                self.lastPrice = price\n                self.degisimiCanliyaBagla()\n                self.applyTickToCandles(price: price)\n                self.tazelikYaz()",
     "                self.lastPrice = price\n                self.applyTickToCandles(price: price)\n                self.tazelikYaz()", "R"),
    ("M8 WS yazarı bağlamaz", MVM, "                self.lastPrice = price\n                self.degisimiCanliyaBagla()\n                self.applyTickToCandles(price: price)\n            }",
     "                self.lastPrice = price\n                self.applyTickToCandles(price: price)\n            }", "R"),
    ("M9 referans yüksek uçtan", MVM, "self.gun24Referans = binanceAcilis ?? self.cgReferans",
     "self.gun24Referans = SK24SaatDegisim.referans(anlik: ticker.high24h ?? 0, degisim: ticker.priceChange24h)", "R"),
    ("M16 ticker referansı yüksek uçtan", SERVIS, "acilisAn: open24hAt, anlik: currentPrice, degisim: priceChange24h) }",
     "acilisAn: open24hAt, anlik: high24h ?? 0, degisim: priceChange24h) }", "K"),
    ("M52 CoinGecko referansı yüksek uçtan", SERVIS, "var cgReferans: Double? { SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h) }",
     "var cgReferans: Double? { SK24SaatDegisim.referans(anlik: high24h ?? 0, degisim: priceChange24h) }", "K"),
    # K163 (c)+(d)
    ("M17 açılış yok sayılır (CoinGecko kalır)", SAF, "binanceAcilis(acilis, acilisAn) ?? referans(anlik: anlik, degisim: degisim)",
     "referans(anlik: anlik, degisim: degisim)", "B"),
    ("M18 yarım alan kabul edilir", SAF, "guard let acilis, let acilisAn, acilis.isFinite, acilis > 0, acilisAn.isFinite, acilisAn > 0 else",
     "guard let acilis, acilis.isFinite, acilis > 0 else", "B"),
    ("M19 sıfır açılış geçer", SAF, "acilis.isFinite, acilis > 0, acilisAn", "acilis.isFinite, acilisAn", "B"),
    ("M20 liste başka formülle (Pro ile bit farkı)", SAF,
     "goster(referans: referans, canli: canli, gelenDegisim: 0, gelenYuzde: gelenYuzde).yuzde",
     "(referans.map { canli > 0 ? (canli / $0 - 1) * 100 : gelenYuzde } ?? gelenYuzde)", "B"),
    ("M21 alan zorunlu (eski Server çözülmez)", SERVIS, "    let open24h: Double?\n", "    let open24h: Double\n", "B"),
    ("M22 açılış depoya gitmez", YOKLAMA, "yigin.append((base, pct, ticker.binanceAcilis, ticker.open24hAt))", "yigin.append((base, pct, nil, nil))", "L"),
    ("M23 açılış yalnız depodaki sembole yazılır", DEPO,
     "            if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }\n            guard let eski = next[g.symbol] else { continue }\n",
     "            guard let eski = next[g.symbol] else { continue }\n            if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }\n", "L"),
    ("M24 liste CoinGecko yüzdesini basar (eski hâl)", DEPO,
     "SK24SaatDegisim.yuzde(referans: gun24Acilis[g.symbol], canli: eski.price, gelenYuzde: g.pct)", "g.pct", "L"),
    # X350 — açılışsız okuma + tek yeniden okuma + başlık = satır
    ("M30 açılış deftere yazılmaz", DEPO,
     "            if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }\n", "", "L"),
    ("M46 okumanın başında bayat açılış bırakılmaz", DEPO, "var degisti = yaslananlariBirak(simdi: simdi, next: &next)", "var degisti = false", "L"),
    ("M47 açılış defter dışı sözlükte (yaşsız)", DEPO, "    var gun24Acilis: [String: Double] { acilisDefteri.fiyatlar }\n",
     "    private(set) var gun24Acilis: [String: Double] = [:]\n", "L"),
    ("M48 depo bırakınca başlık bırakmaz (dinleyici)", MVM, "                } else if self.gun24Binance {\n                    self.bayatAcilisiBirak()\n",
     "                } else if self.gun24Binance {\n", "L"),
    ("M49 bırakılan açılışta başlık referansı kalır", MVM, "        gun24Referans = b.referans\n", "", "L"),
    ("M50 başlık bırakır ama bağlamaz", MVM, "        if dayChangePct != (b.depodanYuzde ?? 0) { dayChangePct = b.depodanYuzde ?? 0 }\n        degisimiCanliyaBagla()\n",
     "        if dayChangePct != (b.depodanYuzde ?? 0) { dayChangePct = b.depodanYuzde ?? 0 }\n", "L"),
    ("M53 bırakınca başlık kendi yaşlanan CoinGecko referansına düşer (X358, tur 10 delta 1)", MVM, "        gun24Referans = b.referans\n",
     "        gun24Referans = cgReferans\n", "L"),
    ("M31 yüzde okumanın açılışından (kalan açılış yok sayılır)", DEPO,
     "SK24SaatDegisim.yuzde(referans: gun24Acilis[g.symbol], canli: eski.price, gelenYuzde: g.pct)",
     "SK24SaatDegisim.yuzde(referans: g.acilis, canli: eski.price, gelenYuzde: g.pct)", "L"),
    ("M32 başlık referansı depo dışından (yanıttan) alır", MVM, "let binanceAcilis = PriceStore.shared.gun24Acilis[symbol]",
     "let binanceAcilis = ticker.binanceAcilis ?? PriceStore.shared.gun24Acilis[symbol]", "L"),
    ("M33 başlık okuduğunu depoya yazmaz", MVM,
     "                        PriceStore.shared.applyYuzdeler([(symbol, pct, ticker.binanceAcilis, ticker.open24hAt),", "                        _ = ([(symbol, pct, ticker.binanceAcilis, ticker.open24hAt),", "L"),
    ("M34 başlık alansız yanıtta yeniden okutmaz", MVM, "                    if tazelenmeli { PriceTickService.shared.acilisIcinYenidenOku() }\n", "", "L"),
    ("M51 başlık taze kayıtta da yeniden okutur", MVM, "let tazelenmeli = ticker.binanceAcilis == nil && PriceStore.shared.acilisTazelenmeli(symbol)",
     "let tazelenmeli = ticker.binanceAcilis == nil", "L"),
    ("M35 yoklama açılış eksikken yeniden okumaz", YOKLAMA, "                if acilisEksik, self?.buOkumaYeniden == false { self?.acilisIcinYenidenOku() }\n", "", "L"),
    ("M36 yeniden okuma zincirler (sel)", YOKLAMA, "if acilisEksik, self?.buOkumaYeniden == false {", "if acilisEksik {", "L"),
    ("M37 yeniden okuma bayrağı bırakılmaz", YOKLAMA, "                self?.buOkumaYeniden = false\n", "", "L"),
    ("M38 bekleyen varken ikinci yeniden okuma", YOKLAMA, "        guard !acilisYenidenOkumaBekliyor else { return }\n", "", "L"),
    ("M39 bekleme bayrağı bırakılmaz", YOKLAMA, "            self.acilisYenidenOkumaBekliyor = false\n", "", "L"),
    ("M40 taze kaydı olan coin de eksik sayılır", YOKLAMA, "if ticker.binanceAcilis == nil, PriceStore.shared.acilisTazelenmeli(base, simdi: simdi) { acilisEksik = true }",
     "if ticker.binanceAcilis == nil { acilisEksik = true }", "L"),
    ("M41 depodaki yüzde başlığa alınmaz", MVM, "                if self.depodanYuzdeAl(data.changePercent) { self.degisimiCanliyaBagla() }\n", "", "L"),
    ("M42 depodan yüzde kendi ticker'ını ezer", MVM, "guard gun24Referans == nil, !tickerYuzdeGeldi, let yuzde,", "guard gun24Referans == nil, let yuzde,", "L"),
    ("M43 kendi yanıtı gelince depodan alınan kalır", MVM, "                    self.depodanYuzde = nil\n", "", "L"),
    ("M25 WS tiki yüzdeyi tazelemez", DEPO, "pct: self.yuzde24(sym, fiyat: price, eski: next[sym]?.changePercent)",
     "pct: next[sym]?.changePercent", "L"),
    ("M26 yedek fiyat yüzdeyi tazelemez", DEPO, "pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent)",
     "pct: next[sym]?.changePercent", "L"),
    ("M27 Pro referansı kaymaz", MVM, "                        self.gun24Referans = acilis\n", "", "L"),
    ("M28 Pro coin listesi CoinGecko", SATIR, "if depo.gun24Acilis[ticker.symbol] != nil, let p = depo.tickers[ticker.symbol]?.changePercent { return p }\n", "", "L"),
    ("M29 CoinDetail kartı CoinGecko", DETAY, "change24h: marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h", "change24h: statsVM.change24h", "L"),
    ("M10 ticker gelince bağlanmaz", MVM, "                    self.degisimiCanliyaBagla()\n                    self.day24High", "                    self.day24High", "R"),
    ("M11 sembol değişince referans kalır", MVM, "        gun24Referans = g.referans\n", "", "R"),
    ("M44 sembol değişince tutar kalır", MVM, "        depodanYuzde = g.depodanYuzde\n        if dayChange != 0 { dayChange = 0 }\n", "        depodanYuzde = g.depodanYuzde\n", "R"),
    ("M45 start semboleGec çağırmaz", MVM, "        if self.symbol != cleanSymbol { self.semboleGec(cleanSymbol) }\n", "", "R"),
    ("M12 bağlayıcı ticker fiyatını kullanır", MVM, "canli: lastPrice, gelenDegisim", "canli: day24High, gelenDegisim", "R"),
    ("M13 başka bir yazar dayChange'i sıfırlar", MVM, "        if canliTikUygulandi { canliTikUygulandi = false }\n",
     "        if canliTikUygulandi { canliTikUygulandi = false }\n        self.dayChange = 0\n", "R"),
    ("M14 saf blok UIKit alır", SAF, "import Foundation\n", "import Foundation\nimport UIKit\n", "K"),
    ("M15 ticker currentPrice taşımaz", SERVIS, "    let currentPrice: Double\n    let high24h", "    let currentPrice: Double?\n    let high24h", "K"),
    ("KONTROL yorum satırı", SAF, "enum SK24SaatDegisim {\n", "enum SK24SaatDegisim {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X306_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x306-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
