#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X381 · sk-orkestra #400: soket açılışındaki fiyat anlık görüntüsü tik saatine YAŞIYLA yazılır (2026-11-19)

Sunucu soket açılınca son bilinen fiyatları `market:price_update` çerçevesiyle, sembol başına işlem anıyla (`payload.asOf`,
epoch ms; add-only) bir kez yollayacak (#400). İstemci o çerçeveyi «şimdi gelen tik» sayarsa 20 sn'lik fiyat 5 sn boyunca
«CANLI» yazar. Kural: fiyatın anı `SKSonFiyatDefteri`nde tutulur; tik saati ve fiyat deposu yaşı oradan okur.

  D  DEFTER (swiftc, `SKSonFiyatDefteri.swift` KOŞAR) — damgasız çerçeve = geliş anı · damga = o an (geliş anını aşamaz) ·
     okunamayan damga = 0 (taze değil) · yaş eksiye düşmez, an 0 → sınırsız · eski damga yeni kaydı ezmez · `BTCUSDT` = `BTC`.
  R  SOKET — `market:price_update` `payload["asOf"]`i okur ve defteri yayından ÖNCE yazar.
  S  TİK SAATİ — `isle` anı defterden hesaplar (`simdi - yaş`), geri sarmaz (`max`), akış nabzını aynı andan yazar; saat
     kurulurken defterden tohumlanır (anlık görüntü bağlantı başına bir kez gelir).
  P  FİYAT DEPOSU — fiyat VE an AYNI defter kaydından (`kayit`; çerçevenin fiyatı yazılmaz: eski damgalı anlık görüntü yeni
     kaydın anıyla görünmesin — denetim 2 Ş1); depo kurulurken defterden tohumlanır.
  A  AYRIŞTIRICI (swiftc, soketin `asOf` okuma bloğu `RealTimeService.swift`ten AYNEN alınır, gerçek çerçeve JSON'u
     `JSONSerialization`dan geçer) — denetim 3 Ş1: `asOf: null` anahtarı SİLMEZ (an 0, yaş SINIRSIZ, depo taze saymaz) ·
     ISO metin damga (`toISOString()`) milisaniyeye çevrilir, yaş doğru.
  V1 VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x381_son_fiyat_guard.py · Mutasyon: `x381_son_fiyat_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
DEFTER = U / "SK/Cekirdek/SKSonFiyatDefteri.swift"
SOKET = U / "Service/RealTime/RealTimeService.swift"
BESLEME = U / "SK/Terminal/SKTerminalBesleme.swift"
DEPO = U / "ViewModel/MarketVM/PriceStore.swift"
HARF = U / "Utils/BuyukHarf.swift"
YEDEK = U / "ViewModel/MarketVM/YedekFiyat.swift"
CANLI = U / "ViewModel/MarketVM/CanliOncelik.swift"
TAZELIK = U / "SK/Cekirdek/SKTerminalTazelik.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

SINAV = r'''
import Foundation
typealias D = SKSonFiyatDefteri
@main struct P { static func main() {
    func y(_ ad: String, _ kosul: Bool) { print(ad, kosul ? "ok" : "KIRIK") }
    y("an-damgasiz", D.islemAni(asOfVar: false, asOfMs: nil, gelisMs: 1000) == 1000)
    y("an-damga", D.islemAni(asOfVar: true, asOfMs: 400, gelisMs: 1000) == 400)
    y("an-ileri", D.islemAni(asOfVar: true, asOfMs: 5000, gelisMs: 1000) == 1000)
    y("an-okunamaz-nil", D.islemAni(asOfVar: true, asOfMs: nil, gelisMs: 1000) == 0)
    y("an-okunamaz-nan", D.islemAni(asOfVar: true, asOfMs: .nan, gelisMs: 1000) == 0)
    y("an-okunamaz-eksi", D.islemAni(asOfVar: true, asOfMs: -5, gelisMs: 1000) == 0)
    y("an-okunamaz-sonsuz", D.islemAni(asOfVar: true, asOfMs: .infinity, gelisMs: 1000) == 0)
    y("yas-duz", D.yasMs(anMs: 1000, simdiMs: 21_000) == 20_000)
    y("yas-eksi", D.yasMs(anMs: 2000, simdiMs: 1000) == 0)
    y("yas-sifir-an", D.yasMs(anMs: 0, simdiMs: 1000) == Int.max)
    y("yas-nan", D.yasMs(anMs: .nan, simdiMs: 1000) == Int.max)
    let d = D()
    d.yaz(fiyatlar: ["BTCUSDT": 100, "SOL": 5, "JUP": 2, "X": 0, "ETH": 9], asOfMs: ["SOL": 80_000, "JUP": nil, "ETH": 200_000], gelisMs: 100_000)
    y("yaz-damgasiz", d.oku("BTC") == D.Kayit(fiyat: 100, anMs: 100_000))
    y("yaz-usdt-ayni", d.oku("BTCUSDT") == d.oku("BTC") && d.oku("BTCUSD") == d.oku("BTC"))
    y("yaz-damga", d.oku("SOL") == D.Kayit(fiyat: 5, anMs: 80_000))
    y("yaz-okunamaz", d.oku("JUP") == D.Kayit(fiyat: 2, anMs: 0))
    y("yaz-ileri", d.oku("ETH") == D.Kayit(fiyat: 9, anMs: 100_000))
    y("yaz-sifir-fiyat", d.oku("X") == nil)
    d.yaz(fiyatlar: ["BTC": 90], asOfMs: ["BTC": 70_000], gelisMs: 101_000)
    y("yaz-eski-ezmez", d.oku("BTC") == D.Kayit(fiyat: 100, anMs: 100_000))
    d.yaz(fiyatlar: ["SOL": 6, "JUP": 3], asOfMs: [:], gelisMs: 102_000)
    y("yaz-yeni-ezer", d.oku("SOL") == D.Kayit(fiyat: 6, anMs: 102_000) && d.oku("JUP") == D.Kayit(fiyat: 3, anMs: 102_000))
    y("hepsi", d.hepsi().count == 4)
    // Denetim 2 Ş1: eski damgalı anlık görüntüden sonra kayıt TEK parça kalır — fiyat ve an aynı çerçeveden.
    let e = D()
    e.yaz(fiyatlar: ["BTC": 64000], asOfMs: [:], gelisMs: 200_000)
    e.yaz(fiyatlar: ["BTC": 63000], asOfMs: ["BTC": 140_000], gelisMs: 201_000)
    y("kayit-tek-parca", e.oku("BTC") == D.Kayit(fiyat: 64000, anMs: 200_000) && D.yasMs(anMs: e.oku("BTC")!.anMs, simdiMs: 201_000) == 1000)
    // Denetim 3 Ş1: ham damga okuyucu.
    y("damga-null", D.damgaMs(NSNull()) == nil && D.damgaMs(nil) == nil)
    y("damga-sayi", D.damgaMs(NSNumber(value: 1_795_082_400_000.0)) == 1_795_082_400_000)
    y("damga-iso", D.damgaMs("2026-11-19T10:00:00Z") == 1_795_082_400_000)
    y("damga-iso-kesir", D.damgaMs("2026-11-19T10:00:00.250Z") == 1_795_082_400_250)
    y("damga-bozuk", D.damgaMs("dun") == nil && D.damgaMs(["x": 1]) == nil)
    // A — gerçek çerçeve soketin ayrıştırıcısından (RealTimeService bloğu aynen) geçer.
    let cerceve = #"{"type":"market:price_update","payload":{"prices":{"BTC":63000,"SOL":150},"asOf":{"btc":null,"SOL":"2026-11-19T10:00:00Z"}}}"#
    let json = try! JSONSerialization.jsonObject(with: Data(cerceve.utf8)) as! [String: Any]
    let payload = json["payload"] as! [String: Any]
    let asOf = ayristir(payload)
    let gelis = 1_795_082_420_000.0   // ISO damgadan 20 sn sonra
    let a = D()
    a.yaz(fiyatlar: ["BTC": 63000, "SOL": 150], asOfMs: asOf, gelisMs: gelis)
    func depoTaze(_ k: D.Kayit?) -> Bool {   // PriceStore: `simdi = min(gelis, kayit.anMs / 1000)` → `YedekFiyat.taze`
        let an = min(gelis / 1000, k.map { $0.anMs / 1000 } ?? gelis / 1000)
        return YedekFiyat.taze(sonFiyatAn: an, esikMs: SKTerminalTazelik.tazeMs, simdi: gelis / 1000)
    }
    y("a-null-anahtar-kalir", asOf.keys.contains("BTC") && asOf["BTC"]! == nil)
    y("a-null-sinirsiz", a.oku("BTC") == D.Kayit(fiyat: 63000, anMs: 0) && D.yasMs(anMs: a.oku("BTC")!.anMs, simdiMs: gelis) == Int.max)
    y("a-null-depo-canli-degil", !depoTaze(a.oku("BTC")))
    y("a-iso-yas", a.oku("SOL") == D.Kayit(fiyat: 150, anMs: 1_795_082_400_000) && D.yasMs(anMs: a.oku("SOL")!.anMs, simdiMs: gelis) == 20_000)
    y("a-iso-depo-canli-degil", !depoTaze(a.oku("SOL")))
} }
'''
VAKA = 31


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def davranis(yasa, soket: str) -> None:
    # A: soketin `asOf` okuma bloğu (yorumsuz) aynen bir işleve konur — ayrıştırıcı değişirse sınav onu koşar.
    i = soket.find("var asOf: [String: Double?] = [:]")
    j = soket.find("var buyuk: [String: Double] = [:]", i)
    if i < 0 or j < 0:
        yasa["V1"].append("soketin `asOf` okuma bloğu bulunamadı")
        return
    ayir = "import Foundation\nfunc ayristir(_ payload: [String: Any]) -> [String: Double?] {\n" + soket[i:j] + "\nreturn asOf\n}\n"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x381sf-") as d:
        (Path(d) / "p.swift").write_text(SINAV, encoding="utf-8")
        (Path(d) / "ayir.swift").write_text(ayir, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(DEFTER), str(HARF), str(YEDEK), str(CANLI), str(TAZELIK),
                                str(Path(d) / "ayir.swift"), str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                               capture_output=True, text=True, env=env, timeout=600)
            if r.returncode != 0:
                yasa["V1"].append(f"swiftc derlemedi: {r.stderr.strip()[:300]}")
                return
            c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
    satirlar = [s.split(" ", 1) for s in c.stdout.strip().splitlines() if " " in s]
    if c.returncode != 0 or len(satirlar) != VAKA:
        yasa["V1"].append(f"sınav {len(satirlar)} vaka yazdı, beklenen {VAKA} (rc {c.returncode})")
    for ad, sonuc in satirlar:
        if sonuc != "ok":
            yasa["A" if ad.startswith("a-") else "D"].append(f"vaka {ad}: {sonuc}")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "A", "R", "S", "P", "V1")}
    try:
        soket = yorumsuz(SOKET.read_text(encoding="utf-8"))
        besleme = yorumsuz(BESLEME.read_text(encoding="utf-8"))
        depo = yorumsuz(DEPO.read_text(encoding="utf-8"))
        DEFTER.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x381_son_fiyat: V1 · dosya okunamadı: {e}")
        return 1

    davranis(yasa, soket)

    # R — soket
    i = soket.find('case "market:price_update":')
    r = soket[i:soket.find("case \"", i + 10)] if i >= 0 else ""
    if not r:
        yasa["V1"].append("`market:price_update` dalı bulunamadı")
    if not re.search(r'if let ham = payload\["asOf"\] as\? \[String: Any\] \{\s*'
                     r'for \(key, value\) in ham \{ asOf\[key\.buyukHarf\(\.kod\)\] = \.some\(SKSonFiyatDefteri\.damgaMs\(value\)\) \}\s*\}', r):
        yasa["R"].append("`payload.asOf` sembol başına `damgaMs` ile okunmuyor (okunamayan değer `.some(nil)`: anahtar silinmez)")
    if "for (key, value) in prices { buyuk[key.buyukHarf(.kod)] = value }" not in r:
        yasa["R"].append("defter anahtarı büyük harfe çevrilmiyor (okuyanlar `buyukHarf(.kod)` ile sorar)")
    if not re.search(r"SKSonFiyatDefteri\.ortak\.yaz\(fiyatlar: buyuk, asOfMs: asOf,\s*"
                     r"gelisMs: Date\(\)\.timeIntervalSince1970 \* 1000\)\s*marketPriceUpdates\.send\(prices\)", r):
        yasa["R"].append("defter yayından ÖNCE, çerçevenin fiyatları + damgaları + geliş anıyla yazılmalı")
    if soket.count("marketPriceUpdates.send(") != 1:
        yasa["R"].append(f"`marketPriceUpdates.send(` tek yerde olmalı: {soket.count('marketPriceUpdates.send(')}")

    # S — tik saati
    s = govde(besleme, "private func isle(_ semboller: [String])") or ""
    if not re.search(r"guard let k = SKSonFiyatDefteri\.ortak\.oku\(s\), k\.fiyat > 0 else \{ continue \}\s*"
                     r"let yas = SKSonFiyatDefteri\.yasMs\(anMs: k\.anMs, simdiMs: duvarMs\)\s*"
                     r"let an = simdi - min\(Double\(yas\) / 1000, 86_400\)\s*"
                     r"sonTik\[s\] = max\(sonTik\[s\] \?\? an, an\)\s*"
                     r"sonAkisMesaji = max\(sonAkisMesaji \?\? an, an\)", s):
        yasa["S"].append("isle: tik anı ve akış nabzı defterdeki yaştan (`simdi - yaş`), geri sarmadan yazılmalı")
    if "let duvarMs = Date().timeIntervalSince1970 * 1000" not in s:
        yasa["S"].append("isle: yaş duvar saatiyle (epoch ms) hesaplanmalı")
    if re.search(r"sonTik\[[^\]]+\] = simdi\b", besleme) or re.search(r"sonAkisMesaji = simdi\b", besleme):
        yasa["S"].append("tik saati «şimdi» ile yazılıyor (bayat anlık görüntü CANLI görünür)")
    kur = govde(besleme, "private init()") or ""
    if "MainActor.assumeIsolated { self?.isle(fiyatlar.keys.map { $0 }) }" not in kur:
        yasa["S"].append("fiyat çerçevesi `isle`ye gitmiyor")
    if "isle(Array(SKSonFiyatDefteri.ortak.hepsi().keys))" not in kur:
        yasa["S"].append("tik saati kurulurken defterden tohumlanmıyor")

    # P — fiyat deposu
    p = govde(depo, "private func listenToBackendPrices()") or ""
    if not re.search(r"let kayit = SKSonFiyatDefteri\.ortak\.oku\(base\)\s*let price = kayit\?\.fiyat \?\? price\s*"
                     r"let simdi = min\(gelis, kayit\.map \{ \$0\.anMs / 1000 \} \?\? gelis\)", p) \
            or "let gelis = Date().timeIntervalSince1970" not in p:
        yasa["P"].append("depo: fiyat ve an AYNI defter kaydından okunmuyor (`kayit`)")
    i1, i2 = p.find("let price = kayit?.fiyat ?? price"), p.find("self.putInto(&next, symbol: sym, price: price, pct: self.yuzde24(sym, fiyat: price,")
    if not (0 <= i1 < i2) or p.count("self.putInto(") != 1:
        yasa["P"].append("depo çerçevenin fiyatını yazıyor (eski damgalı anlık görüntü yeni kaydın anıyla görünür) — defter kaydının fiyatı yazılmalı")
    for alan in ("canliAn[base]", 'canliAn[base + "USDT"]', "fiyatAn[base]", 'fiyatAn[base + "USDT"]'):
        if f"self.{alan} = simdi" not in p:
            yasa["P"].append(f"depo: `{alan}` defter anıyla yazılmıyor")
    if not re.search(r"let tohum = SKSonFiyatDefteri\.ortak\.hepsi\(\)\.mapValues\(\\\.fiyat\)\s*if !tohum\.isEmpty \{ isle\(tohum\) \}", p):
        yasa["P"].append("depo kurulurken defterden tohumlanmıyor")
    if ".sink(receiveValue: isle)" not in p:
        yasa["P"].append("depo: soket yayını ile tohum aynı işleyiciden geçmeli")

    kirik = {k: v for k, v in yasa.items() if v}
    if kirik:
        print("🔴 x381_son_fiyat:")
        for k, v in kirik.items():
            for m in v:
                print(f"  {k} · {m}")
        return 1
    print(f"✅ X381 SON FİYAT DEFTERİ: D+A swiftc {VAKA} vaka (damga · yaş · ezmeme · ayrıştırıcı null/ISO) · R soket asOf + yayından önce · S tik saati yaşıyla + tohum · P depo anı + tohum")
    return 0


if __name__ == "__main__":
    sys.exit(main())
