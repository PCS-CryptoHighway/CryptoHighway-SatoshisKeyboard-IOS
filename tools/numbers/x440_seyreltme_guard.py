#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #440: Piyasa grafiğinin çizilen serisi ekran çözünürlüğüne seyreltilir; tepe / dip kaybolmaz («her şey gerçek», #401).

Kök (#439 ölçümü): canlı tik (~2 sn) animasyonunun her karesinde Swift Charts çizilen her nokta için `LineMark` +
`AreaMark` kurar; «Süre» açılışta ≈ 1 200 nokta → Piyasa boşta ana thread 160–300 ms/s. Alfa kararı: seyreltme, kova
başına EN DÜŞÜK + EN YÜKSEK (ve çizgi kopmasın diye İLK + SON) korunur; tik animasyonu (Reader 09-14) KALIR; son
(canlı) nokta asla seyreltilmez.

  K  KURAL (swiftc, ürün dosyasındaki `SKGrafikEksenIsaretleri.seyrelt` KOŞAR; kovalar sınavda bağımsız hesaplanır):
     K1 elle vaka: iki kova → «0 2 3 5 6 11» (ilk · en düşük · en yüksek · son, zaman sırasıyla).
     K2 sık seri (1 200 nokta, 600 sn, 330 pt): her kovanın en düşüğü ve en yükseği kalanlarda aynen.
     K3 aynı seri: her kovanın ilk ve son noktası kalır (çizgi kovadan kovaya kopmaz).
     K4 tek örneklik iğne (bir tepe + bir dip, kovanın ortasında) kalır; serinin en düşüğü / en yükseği aynen.
     K5 son (canlı) nokta her zaman kalır — son nokta kovasında tek değilken ve değeri değişirken de.
     K6 kalanlar artan sıra numarası, yinelenmez, hepsi geçerli (uydurma nokta yok: çıktı sıra numarasıdır).
     K7 seyreltir: kova başına en çok 4 nokta ve sık seride nokta sayısı en az yarıya iner.
     K8 seyrek seri (kova başına ≤ 1 nokta) ve okunamayan girdi (en 0, pencere ters, NaN) → hepsi aynen.
     K9 pencere kayınca (30 sn) eski kovaların seçtiği noktalar değişmez (kovalar mutlak zamana oturur).
     K10 kova eni çizgi kalınlığını (2 pt) aşmaz, 1 pt'den dar değildir.
  B  BAĞ (`CandleStickGraph.swift`, yorumsuz): seri `seyrekMumlar(cizilen, bas: domainStart, son: domainEnd, en:
     cizimAlaniEni)`den çizilir; `seyrekMumlar` kuralı x = `openTime`, y = kapanış ile çağırır ve mumları sıra
     numarasından seçer; ölçek, inceleme ve güncel fiyat işareti TAM veriden (`items`).
  A  ANİMASYON KALIR: `veriHareketi` = `RDLMotion.honest(RDLMotion.reveal)`; `.animation(veriHareketi, value:
     items.last?.close)` ve `items.count` yerinde.
  V  VAKUM — dosyalar okunur, swiftc koşar; okunamayan / koşmayan = 🔴.

Koşum: python3 tools/numbers/x440_seyreltme_guard.py · Mutasyon: `x440_seyreltme_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X440_KOK") or Path(__file__).resolve().parents[2])
GRAFIK = KOK / "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
EKSEN = KOK / "CryptoHighway/NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

VAKA_ADLARI = {
    "K1": "elle vaka «0 2 3 5 6 11» (ilk · en düşük · en yüksek · son)",
    "K2": "kovanın en düşüğü / en yükseği kayboldu",
    "K3": "kovanın ilk / son noktası kayboldu (çizgi kopar)",
    "K4": "tek örneklik tepe / dip kayboldu",
    "K5": "son (canlı) nokta seyreltildi",
    "K6": "çıktı artan, yinelenmeyen, geçerli sıra numarası değil",
    "K7": "seyreltmiyor (kova başına > 4 nokta ya da sık seri yarıya inmedi)",
    "K8": "seyrek seri / okunamayan girdi aynen dönmedi",
    "K9": "pencere kayınca eski kovaların noktaları değişti (kovalar mutlak zamana oturmuyor)",
    "K10": "kova eni 1–2 pt dışında (çizgi kalınlığını aşan kova ayrıntı yutar)",
}

# Sınav: kovaları ürün kodundan BAĞIMSIZ hesaplar (kural: kova = ⌊x / süre⌋, süre = pencere / ⌊en / kova eni⌋, üç anlamlı
# basamağa yuvarlı). Seriler belirlenimci (LCG); rastgelelik yok.
SINAV = r'''
import Foundation
typealias E = SKGrafikEksenIsaretleri

func sure(_ bas: Double, _ son: Double, _ en: Double, _ kovaEni: Double) -> Double {
    let ham = (son - bas) / (en / kovaEni).rounded(.down)
    let b = pow(10, log10(ham).rounded(.down) - 2)
    return (ham / b).rounded() * b
}
func kovalar(_ n: [E.Nokta], _ s: Double) -> [[Int]] {
    var k: [[Int]] = []
    var onceki = Double.nan
    for i in n.indices {
        let q = (n[i].x / s).rounded(.down)
        if q == onceki { k[k.count - 1].append(i) } else { k.append([i]); onceki = q }
    }
    return k
}
func yuruyus(_ adet: Int, t0: Double, adim: Double, tohum: UInt64) -> [E.Nokta] {
    var z = tohum
    var y = 62_850.0
    return (0..<adet).map { i in
        z = z &* 6364136223846793005 &+ 1442695040888963407
        let r = Double((z >> 33) % 2001) / 1000.0 - 1.0
        if (z >> 20) % 3 != 0 { y += r * 4.5 }
        return E.Nokta(x: t0 + Double(i) * adim, y: (y * 100).rounded() / 100)
    }
}
func yaz(_ ad: String, _ dogru: Bool) { print("\(ad)|\(dogru)") }

@main struct P { static func main() {
    let kovaEni = E.seyreltKovaEni
    // K1
    let el = [5.0, 7, 1, 9, 5, 5, 3, 3, 3, 3, 3, 4].enumerated().map { E.Nokta(x: Double($0.offset), y: $0.element) }
    yaz("K1", E.seyrelt(el, bas: 0, son: 12, en: 4, kovaEni: 2) == [0, 2, 3, 5, 6, 11])

    // K2 · K3 · K6 · K7 — üç tohum, sık seri
    var k2 = true, k3 = true, k6 = true, k7 = true
    let t0 = 1_795_000_000.25, pencere = 600.0, en = 330.0
    for tohum: UInt64 in [7, 440, 2017] {
        let n = yuruyus(1200, t0: t0, adim: 0.5, tohum: tohum)
        let bas = t0, son = t0 + pencere
        let kalan = E.seyrelt(n, bas: bas, son: son, en: en)
        let kume = Set(kalan)
        if kalan != kalan.sorted() || kume.count != kalan.count || kalan.contains(where: { $0 < 0 || $0 >= n.count }) { k6 = false; continue }
        let ks = kovalar(n, sure(bas, son, en, kovaEni))
        if ks.count < 100 { k7 = false }
        for k in ks {
            let tum = k.map { n[$0].y }, kal = k.filter { kume.contains($0) }.map { n[$0].y }
            if kal.isEmpty || kal.min() != tum.min() || kal.max() != tum.max() { k2 = false }
            if !kume.contains(k[0]) || !kume.contains(k[k.count - 1]) { k3 = false }
            if kal.count > 4 { k7 = false }
        }
        if kalan.count * 2 > n.count { k7 = false }
    }
    yaz("K2", k2); yaz("K3", k3); yaz("K6", k6); yaz("K7", k7)

    // K4 — düz seride kovanın ortasında tek örneklik tepe ve dip
    var k4 = true
    for (tepe, dip) in [(301, 777), (5, 1190), (640, 641)] {
        var n = (0..<1200).map { E.Nokta(x: t0 + Double($0) * 0.5, y: 100) }
        n[tepe] = E.Nokta(x: n[tepe].x, y: 137.5)
        n[dip] = E.Nokta(x: n[dip].x, y: 61.25)
        let kalan = E.seyrelt(n, bas: t0, son: t0 + pencere, en: en)
        if !kalan.contains(tepe) || !kalan.contains(dip) { k4 = false }
        let y = kalan.map { n[$0].y }
        if y.max() != 137.5 || y.min() != 61.25 || kalan.count >= n.count { k4 = false }
    }
    yaz("K4", k4)

    // K5 — son nokta: kovasında tek değil; değeri ortada, en düşük, en yüksek
    var k5 = true
    for sonDeger in [62_850.0, 1.0, 99_999.0] {
        var n = yuruyus(1200, t0: t0, adim: 0.5, tohum: 11)
        n[n.count - 1] = E.Nokta(x: n[n.count - 1].x, y: sonDeger)
        for adet in [1200, 1199, 1198, 1197, 1196, 1195, 1194, 1193] {
            let d = Array(n.prefix(adet - 1)) + [E.Nokta(x: n[adet - 1].x, y: sonDeger)]
            let kalan = E.seyrelt(d, bas: t0, son: t0 + pencere, en: en)
            if kalan.last != d.count - 1 || kalan.first != 0 { k5 = false }
        }
    }
    yaz("K5", k5)

    // K8 — seyrek seri ve okunamayan girdi aynen
    let seyrek = (0..<20).map { E.Nokta(x: t0 + Double($0) * 30, y: 100 + Double($0 % 5)) }
    let sik = yuruyus(1200, t0: t0, adim: 0.5, tohum: 3)
    let hepsi = Array(sik.indices)
    var k8 = E.seyrelt(seyrek, bas: t0, son: t0 + pencere, en: en) == Array(0..<20)
    k8 = k8 && E.seyrelt(sik, bas: t0, son: t0 + pencere, en: 0) == hepsi
    k8 = k8 && E.seyrelt(sik, bas: t0 + pencere, son: t0, en: en) == hepsi
    k8 = k8 && E.seyrelt(sik, bas: Double.nan, son: t0, en: en) == hepsi
    k8 = k8 && E.seyrelt(sik, bas: t0, son: t0 + pencere, en: Double.infinity) == hepsi
    k8 = k8 && E.seyrelt([], bas: t0, son: t0 + pencere, en: en).isEmpty
    k8 = k8 && E.seyrelt(Array(sik.prefix(2)), bas: t0, son: t0 + pencere, en: en) == [0, 1]
    yaz("K8", k8)

    // K9 — pencere 30 sn kayar (yeni mum), aynı veri: ortak iç bölgede seçilen noktalar aynı
    let kayan = yuruyus(1400, t0: t0, adim: 0.5, tohum: 21)
    var k9 = true
    for kayma in [30.0, 30.000000119, 61.5] {
        let a = Set(E.seyrelt(kayan, bas: t0, son: t0 + pencere, en: en))
        let b = Set(E.seyrelt(kayan, bas: t0 + kayma, son: t0 + kayma + pencere, en: en))
        let ic = kayan.indices.filter { kayan[$0].x > t0 + 80 && kayan[$0].x < t0 + 560 }
        if ic.contains(where: { a.contains($0) != b.contains($0) }) { k9 = false }
        if a.count == kayan.count { k9 = false }
    }
    yaz("K9", k9)

    yaz("K10", kovaEni >= 1 && kovaEni <= 2)
    let ornek = E.seyrelt(sik, bas: t0, son: t0 + pencere, en: en)
    print("ozet|\(sik.count) nokta → \(ornek.count) (330 pt, kova \(kovaEni) pt)")
} }
'''


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def main() -> int:
    hata: list[str] = []
    try:
        grafik = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        eksen_ham = EKSEN.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1

    # K — ürün kuralı swiftc altında koşar
    ozet = "?"
    if not re.search(r"// SEYRELT:BAS\n.*?static func seyrelt\(.*?// SEYRELT:SON", eksen_ham, re.S):
        hata.append("V `SKGrafikEksenIsaretleri` içinde SEYRELT:BAS…SON bloğu / `seyrelt` yok")
    else:
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        with tempfile.TemporaryDirectory(prefix="x440s-") as d:
            (Path(d) / "p.swift").write_text(SINAV, encoding="utf-8")
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(EKSEN), str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                                   capture_output=True, text=True, env=env, timeout=600)
                if r.returncode != 0:
                    hata.append("V swiftc derlemedi: " + r.stderr.strip()[-300:])
                else:
                    c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
                    cikti = dict(s.split("|", 1) for s in c.stdout.splitlines() if "|" in s)
                    if c.returncode != 0:
                        hata.append(f"V sınav çöktü (çıkış {c.returncode})")
                    for k, ne in VAKA_ADLARI.items():
                        if cikti.get(k) != "true":
                            hata.append(f"{k} {ne}" + ("" if k in cikti else " — vaka koşmadı"))
                    ozet = cikti.get("ozet", "?")
            except (OSError, subprocess.TimeoutExpired) as e:
                hata.append(f"V swiftc koşmadı: {e}")

    # B — bağ
    if "let cizilen: [Candle] = Self.pencereMumlari(items, bas: domainStart, son: domainEnd)" not in grafik \
            or "let seyrek: [Candle] = Self.seyrekMumlar(cizilen, bas: domainStart, son: domainEnd, en: cizimAlaniEni)" not in grafik:
        hata.append("B seri seyreltilmeden çiziliyor (`seyrekMumlar(cizilen, bas: domainStart, son: domainEnd, en: cizimAlaniEni)`)")
    # İkinci aşama (`x440b_kuyruk_guard`): seri gövde + kuyruk diye iki katmanda çizilir; ikisi de `seyrek`ten kesilir.
    if "let govde: [Candle] = bolum.map { Array(seyrek[..<$0.sabitSon]) } ?? []" not in grafik \
            or "let kuyruk: [Candle] = bolum.map { Array(seyrek[$0.kuyrukBas...]) } ?? seyrek" not in grafik \
            or "seriesContent(items: kuyruk, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu)" not in grafik or grafik.count("seriesContent(") != 2:
        hata.append("B `seriesContent` seyreltilmiş seriyi (`seyrek`) çizmiyor")
    if not re.search(r"static func seyrekMumlar\(_ mumlar: \[Candle\], bas: Date, son: Date, en: CGFloat\) -> \[Candle\] \{\s*"
                     r"let kalan = SKGrafikEksenIsaretleri\.seyrelt\(mumlar\.map \{ SKGrafikEksenIsaretleri\.Nokta\(x: \$0\.openTime, y: \$0\.close\) \},\s*"
                     r"bas: bas\.timeIntervalSince1970, son: son\.timeIntervalSince1970, en: Double\(en\)\)\s*"
                     r"return kalan\.count == mumlar\.count \? mumlar : kalan\.map \{ mumlar\[\$0\] \}\s*\}", grafik):
        hata.append("B `seyrekMumlar` kuraldan seyreltmiyor (`seyrelt`: x = `openTime`, y = kapanış, varsayılan kova eni; mumlar sıra numarasından)")
    if "if abs(w - cizimAlaniEni) >= 1 { cizimAlaniEni = w }" not in grafik:
        hata.append("B çizim alanının eni ölçülmüyor (`cizimAlaniEni`) — kova sayısı ekrandan türemez")
    if "let closes: [Double] = items.map(\\.close)" not in grafik \
            or "let yMin: Double = (closes.min() ?? 0)" not in grafik or "let yMax: Double = (closes.max() ?? 1)" not in grafik:
        hata.append("B ölçek tam veriden okunmuyor (`closes = items.map(\\.close)`)")
    if not re.search(r"inspectContent\(\s*items: items,", grafik):
        hata.append("B inceleme tam veriden okumuyor (`inspectContent(items: items, …)`)")
    if not re.search(r"if let lastItem = items\.last \{\s*currentPriceIndicator\(symbol: symbol, item: lastItem,", grafik):
        hata.append("B güncel fiyat işareti tam verinin son mumundan okumuyor")

    # A — tik animasyonu kalır
    if "let veriHareketi: Animation? = RDLMotion.honest(RDLMotion.reveal)" not in grafik:
        hata.append("A `veriHareketi` = `RDLMotion.honest(RDLMotion.reveal)` değil")
    for satir in (".animation(veriHareketi, value: items.last?.close)", ".animation(veriHareketi, value: items.count)"):
        if grafik.count(satir) != 1:
            hata.append(f"A tik animasyonu yok: `{satir}`")

    if hata:
        print(f"🔴 x440_seyreltme_guard: {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ x440_seyreltme_guard: K 10 vaka (swiftc, ürün kuralı; {ozet}) · B bağ · A tik animasyonu yerinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
