#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #440 ikinci aşama: canlı tik animasyonu serinin yalnız KUYRUĞUNU yeniden kurar; gövde ayrı, animasyonsuz katmanda.

Kök (#508 izleri, `sonra-8.trace`): Piyasa boşta ana thread işi patlamalı — fiyatın değiştiği her tikte (500 ms'de bir)
`CandleStickGraph.swift` `.animation(veriHareketi, value: items.last?.close)` bütün `Chart`ı 0,22 sn animasyona sokuyor;
Swift Charts o sürede HER karede (≈ 14 kare) çizilen her noktanın `LineMark` + `AreaMark`ını yeniden kuruyordu (kare başına
≈ 6 ms; Charts işinin %72'si `ViewGraphDisplayLink.displayLinkTimer` altında). Oysa tik yalnız SON noktayı oynatır.
Kesim: seri gövde (`GrafikGovdeKatmani`, tik animasyonu uzanmaz) + kuyruk (canlı `Chart`) diye bölünür; tik animasyonu
(Reader 09-14) aynen kalır, görünüm aynı («gerçek eğri» #401: iki katman tek eğri gibi birleşir).

  K  KURAL (swiftc, ürün dosyasındaki `SKGrafikEksenIsaretleri.kuyrukBol` / `dolguUstu` KOŞAR; sınav bağımsız hesaplar):
     K1 oynak noktalar (son nokta + seyreltmenin son kovası) gövdeye girmez: `sabitSon` = son kovanın ilk noktası.
     K2 gövde dikişte doğru: dikiş, gövdenin sondan ikinci noktasının en az `kalem / 2 + 0,5` pt solunda.
     K3 kuyruk dikişte doğru: kuyruğun ikinci noktası dikişin en az `kalem / 2 + 0,5` pt solunda.
     K4 dikiş ekran pikselinde (çizim alanının ekrandaki sol kenarı + ölçek hesaba girer).
     K5 iki maske arasında 0,02 piksel aralık (bitişik / örtüşen maske yok; aralık görünmez).
     K6 son kovaya nokta eklenince / kova içi seçim değişince gövde ve dikiş değişmez (tikte gövde aynı kalır).
     K7 bölünemeyen girdi → `nil` (kısa seri, ölçü yok, NaN, ters pencere, dikiş pencerenin solunda).
     K8 `dolguUstu`: en yüksek kapanışın çizim alanındaki oranı (üst kenar 0 · taban 1), kırpılır, okunamayan → 0.
  P  PİKSEL (macOS `ImageRenderer`, Swift Charts): aynı seri tek `Chart`ta (bölünmeden önceki çizim: dolgu serinin kendi
     kutusunda) ve gövde + kuyruk iki `Chart`ta (ürün kuralıyla bölünür) çizilir; 6 seri × 3 ölçek, en büyük kanal farkı ≤ 3 / 255;
     gövde (söz / çentik taşımayan `Chart`) çerçevesinin tamamını çizim alanı yapar, ızgarası canlı grafiğin işaretlerinde.
  B  BAĞ (`CandleStickGraph.swift` + `GrafikGovdeKatmani.swift`, yorumsuz): canlı `Chart` kuyruğu maskeyle çizer, ızgara
     çizgisi taşımaz; gövde katmanı gövdeyi + ızgarayı çizer, `Equatable`dır ve son kapanışı okumaz (tikte yeniden
     kurulmaz), canlı grafiğin tik animasyonunun DIŞINDA (`.background`), ölçülen çizim alanında durur; dolgu çizim alanına
     hizalı, `dolguUstu`ndan başlar.
  A  ANİMASYON KALIR: `.animation(veriHareketi, value: items.last?.close)` ve `items.count` canlı grafikte yerinde.
  V  VAKUM — dosyalar okunur, swiftc koşar, kareler çizilir; okunamayan / koşmayan = 🔴.

Koşum: python3 tools/numbers/x440b_kuyruk_guard.py · Mutasyon: `x440b_kuyruk_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X440B_KOK") or Path(__file__).resolve().parents[2])
GRAFIK = KOK / "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
GOVDE = KOK / "CryptoHighway/Components/CryptoMarket/GrafikGovdeKatmani.swift"
EKSEN = KOK / "CryptoHighway/NewComponents/Crypto/SKGrafikEksenIsaretleri.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

VAKA_ADLARI = {
    "K1": "oynak nokta (son nokta / son kova) gövdeye girdi",
    "K2": "gövde dikişte yanlış eğimli parçayı gösterir (dikiş gövdenin sondan ikinci noktasına fazla yakın)",
    "K3": "kuyruk dikişte yanlış eğimli parçayı gösterir (kuyruk fazla geç başlıyor)",
    "K4": "dikiş ekran pikseline oturmuyor",
    "K5": "maskeler arasındaki aralık 0,02 piksel değil (bitişik / örtüşen / geniş)",
    "K6": "son kovadaki değişim gövdeyi / dikişi değiştirdi",
    "K7": "bölünemeyen girdide `nil` dönmedi",
    "K8": "`dolguUstu` en yüksek kapanışın oranı değil",
    "P": "gövde + kuyruk çizimi tek `Chart` çiziminden ayrışıyor (en büyük kanal farkı > 3 / 255)",
}

SINAV = r'''
import SwiftUI
import Charts
import AppKit
typealias E = SKGrafikEksenIsaretleri

func yaz(_ ad: String, _ d: Bool) { print("\(ad)|\(d)") }

struct LCG { var s: UInt64
    mutating func sonraki() -> Double { s = s &* 6364136223846793005 &+ 1442695040888963407; return Double((s >> 33) % 200001) / 100000.0 - 1.0 } }

func kovaSuresi(_ bas: Double, _ son: Double, _ en: Double) -> Double {
    let ham = (son - bas) / (en / 2).rounded(.down)
    let b = pow(10, log10(ham).rounded(.down) - 2)
    return (ham / b).rounded() * b
}

struct Durum { let xs: [Double]; let bas: Double; let son: Double; let solu: Double; let en: Double; let olcek: Double; let sure: Double? }

func durumlar() -> [Durum] {
    var d: [Durum] = []
    var r = LCG(s: 440)
    let t0 = 1_800_000_000.0
    for (i, n) in [40, 120, 506, 1200, 77, 300, 900, 13, 64, 250].enumerated() {
        for (solu, en, olcek) in [(16.0, 303.0, 3.0), (16.5, 302.6667, 3.0), (20.0, 331.5, 2.0), (0.0, 280.0, 1.0)] {
            let pencere = [600.0, 7200.0, 86400.0][i % 3]
            var xs: [Double] = []
            var x = t0
            for _ in 0..<n { x += pencere / Double(n) * (0.2 + abs(r.sonraki()) * 1.6); xs.append(x) }
            let son = xs[n - 1], bas = son - pencere
            let gorunen = xs.filter { $0 >= bas }
            d.append(Durum(xs: gorunen, bas: bas, son: son, solu: solu, en: en, olcek: olcek, sure: i % 4 == 3 ? nil : kovaSuresi(bas, son, en.rounded())))
        }
    }
    return d
}

func kural() {
    let pay = 1.5
    var k1 = true, k2 = true, k3 = true, k4 = true, k5 = true, k6 = true
    var bolunen = 0
    for d in durumlar() {
        guard let b = E.kuyrukBol(d.xs, bas: d.bas, son: d.son, alanSolu: d.solu, alanEni: d.en, olcek: d.olcek, kovaSuresi: d.sure) else { continue }
        bolunen += 1
        let n = d.xs.count, pt = (d.son - d.bas) / d.en
        // K1 — bağımsız: son kovanın ilk noktası
        var oynak = n - 1
        if let s = d.sure { oynak = d.xs.firstIndex { ($0 / s).rounded(.down) == (d.xs[n - 1] / s).rounded(.down) }! }
        if b.sabitSon != oynak || b.sabitSon < 3 || b.kuyrukBas < 0 || b.kuyrukBas + 1 >= b.sabitSon { k1 = false; continue }
        let dikis = (b.solSon + b.sagBas) / 2
        if (d.xs[b.sabitSon - 2] - dikis) / pt < pay - 1e-6 { k2 = false }
        if (dikis - d.xs[b.kuyrukBas + 1]) / pt < pay - 1e-6 { k3 = false }
        if b.kuyrukBas + 2 < n, (dikis - d.xs[b.kuyrukBas + 2]) / pt >= pay + 1e-6, b.kuyrukBas + 2 <= b.sabitSon - 2 { k3 = false }   // gereğinden erken başlamaz
        let px = (d.solu + (dikis - d.bas) / pt) * d.olcek
        if abs(px - px.rounded()) > 1e-4 { k4 = false }
        if (d.solu + (d.xs[b.sabitSon - 2] - d.bas) / pt - pay) * d.olcek - px >= 1 + 1e-4 { k4 = false }   // en yakın piksel: bir pikselden fazla geride değil
        let aralik = (b.sagBas - b.solSon) / pt * d.olcek
        if !(b.solSon < b.sagBas) || abs(aralik - 0.02) > 1e-4 { k5 = false }
        // K6 — son kovaya bir nokta eklenir / son nokta kovada kayar: gövde + dikiş aynı
        if let s = d.sure {
            let kovaBasi = (d.xs[n - 1] / s).rounded(.down) * s
            var ekli = d.xs
            ekli.insert((max(kovaBasi, d.xs[max(0, oynak - 1)]) + d.xs[oynak]) / 2 + 1e-7, at: oynak)
            if ekli[oynak] >= kovaBasi, ekli[oynak] < ekli[oynak + 1], ekli[oynak] > ekli[oynak - 1] {
                let b2 = E.kuyrukBol(ekli, bas: d.bas, son: d.son, alanSolu: d.solu, alanEni: d.en, olcek: d.olcek, kovaSuresi: d.sure)
                if b2?.sabitSon != b.sabitSon || b2?.solSon != b.solSon || b2?.sagBas != b.sagBas || b2?.kuyrukBas != b.kuyrukBas { k6 = false }
            }
        }
    }
    yaz("K1", k1 && bolunen >= 20); yaz("K2", k2 && bolunen >= 20); yaz("K3", k3 && bolunen >= 20)
    yaz("K4", k4 && bolunen >= 20); yaz("K5", k5 && bolunen >= 20); yaz("K6", k6 && bolunen >= 20)

    // K7 — nil
    let xs = (0..<200).map { 1_800_000_000.0 + Double($0) * 3 }
    let bas = xs[0], son = xs[199]
    var k7 = E.kuyrukBol(xs, bas: bas, son: son, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) != nil
    k7 = k7 && E.kuyrukBol(Array(xs.prefix(8)), bas: bas, son: xs[7], alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol([], bas: bas, son: son, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: bas, son: son, alanSolu: 16, alanEni: 0, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: bas, son: son, alanSolu: 16, alanEni: 303, olcek: 0, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: son, son: bas, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: Double.nan, son: son, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: bas, son: son, alanSolu: Double.nan, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil
    k7 = k7 && E.kuyrukBol(xs, bas: son - 3, son: son, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil       // dikiş pencerenin solunda
    k7 = k7 && E.kuyrukBol(xs, bas: bas, son: son, alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: 1e9) == nil            // hepsi tek kovada: hepsi oynak
    k7 = k7 && E.kuyrukBol(Array(xs.prefix(10)), bas: bas, son: xs[9], alanSolu: 16, alanEni: 303, olcek: 3, kovaSuresi: nil) == nil   // gövde 8 noktadan kısa
    yaz("K7", k7)

    var k8 = E.dolguUstu(enYuksek: 110, alt: 90, ust: 110) == 0 && E.dolguUstu(enYuksek: 90, alt: 90, ust: 110) == 1
    k8 = k8 && abs(E.dolguUstu(enYuksek: 105, alt: 90, ust: 110) - 0.25) < 1e-12
    k8 = k8 && E.dolguUstu(enYuksek: 200, alt: 90, ust: 110) == 0 && E.dolguUstu(enYuksek: 10, alt: 90, ust: 110) == 1
    k8 = k8 && E.dolguUstu(enYuksek: 100, alt: 110, ust: 90) == 0 && E.dolguUstu(enYuksek: Double.nan, alt: 90, ust: 110) == 0
    yaz("K8", k8)
    print("ozet|\(bolunen) bölünen durum")
}

// ── P: piksel ───────────────────────────────────────────────────────────────────────────────────────────────────────
struct M { let t: Double; let c: Double; var gun: Date { Date(timeIntervalSince1970: t) } }
enum Kat { case tek, govde, kuyruk }
nonisolated(unsafe) var olculen = CGRect.zero
nonisolated(unsafe) var govdeAlani = CGRect.zero

@ChartContentBuilder func seri(_ m: [M], taban: Double, renk: Color, ustu: Double?) -> some ChartContent {
    ForEach(m, id: \.t) { n in
        LineMark(x: .value("T", n.gun), y: .value("C", n.c)).interpolationMethod(.monotone).lineStyle(.init(lineWidth: 2)).foregroundStyle(renk)
        if let u = ustu {
            AreaMark(x: .value("T", n.gun), yStart: .value("B", taban), yEnd: .value("C", n.c)).interpolationMethod(.monotone)
                .foregroundStyle(LinearGradient(stops: [.init(color: renk.opacity(0.22), location: u), .init(color: renk.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom))
                .alignsMarkStylesWithPlotArea()
        } else {
            AreaMark(x: .value("T", n.gun), yStart: .value("B", taban), yEnd: .value("C", n.c)).interpolationMethod(.monotone)
                .foregroundStyle(LinearGradient(colors: [renk.opacity(0.22), renk.opacity(0)], startPoint: .top, endPoint: .bottom))
        }
    }
}

struct Grafik: View {
    let m: [M]; let kat: Kat; let sure: Double?; let alan: CGRect; let olcek: Double
    var body: some View {
        let lo = m.map(\.c).min()!, hi = m.map(\.c).max()!
        let pad = max((hi - lo) * 0.05, hi * 0.0001)
        let yD = (lo - pad)...(hi + pad)
        let bas = m.first!.t, son = m.last!.t
        let b = alan.width > 0 ? E.kuyrukBol(m.map(\.t), bas: bas, son: son, alanSolu: alan.minX, alanEni: alan.width, olcek: olcek, kovaSuresi: sure) : nil
        let ustu = E.dolguUstu(enYuksek: hi, alt: yD.lowerBound, ust: yD.upperBound)
        let solu = Date(timeIntervalSince1970: bas - (son - bas)), sagi = Date(timeIntervalSince1970: son + (son - bas))
        Chart {
            switch kat {
            case .tek: seri(m, taban: lo - pad, renk: .green, ustu: nil)
            case .govde:
                seri(b.map { Array(m[..<$0.sabitSon]) } ?? [], taban: lo - pad, renk: .green, ustu: ustu)
                    .mask { RectangleMark(xStart: .value("T", solu), xEnd: .value("T", b.map { Date(timeIntervalSince1970: $0.solSon) } ?? solu)) }
            case .kuyruk:
                seri(b.map { Array(m[$0.kuyrukBas...]) } ?? m, taban: lo - pad, renk: .green, ustu: ustu)
                    .mask { RectangleMark(xStart: .value("T", b.map { Date(timeIntervalSince1970: $0.sagBas) } ?? solu), xEnd: .value("T", sagi)) }
            }
            if kat != .govde {
                RuleMark(y: .value("P", m.last!.c)).lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3])).foregroundStyle(.gray)
                    .annotation(position: .trailing, alignment: .leading) { Text("62803,08").font(.caption2.bold()).padding(4).background(Color.gray) }
                PointMark(x: .value("T", m.last!.gun), y: .value("C", m.last!.c)).symbolSize(8).foregroundStyle(.white.opacity(0.5))
            }
        }
        .chartXScale(domain: m.first!.gun...m.last!.gun).chartYScale(domain: yD)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                if kat != .kuyruk { AxisGridLine() }
                if kat != .govde {
                    AxisTick().foregroundStyle(Color.white)
                    AxisValueLabel { Text("12:34") }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic) { v in
                if kat != .kuyruk { AxisGridLine() }
                if kat != .govde {
                    AxisTick().foregroundStyle(Color.white)
                    if let d = v.as(Double.self) { AxisValueLabel { Text(String(format: "%.2f", d)) }.font(.caption2) }
                }
            }
        }
        .chartOverlay { p in GeometryReader { g in let r = g[p.plotFrame!]; let _ = (kat == .govde ? (govdeAlani = r) : (olculen = r)); Color.clear } }
        .frame(width: kat == .govde ? alan.width : 360, height: kat == .govde ? alan.height : 250)
    }
}

@MainActor func ciz<V: View>(_ v: V, _ olcek: Double) -> [UInt8]? {
    let r = ImageRenderer(content: v.background(Color.black).environment(\.colorScheme, .dark)); r.scale = olcek
    guard let im = r.cgImage else { return nil }
    var buf = [UInt8](repeating: 0, count: im.width * im.height * 4)
    guard let ctx = CGContext(data: &buf, width: im.width, height: im.height, bitsPerComponent: 8, bytesPerRow: im.width * 4,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    ctx.draw(im, in: CGRect(x: 0, y: 0, width: im.width, height: im.height))
    return buf
}

@MainActor func piksel() {
    var enBuyuk = 0, cizilen = 0, bolunen = 0, tamAlan = true
    var r = LCG(s: 4401)
    for (n, olcek, sik) in [(37, 3.0, false), (120, 3.0, false), (211, 2.0, false), (300, 3.0, true), (506, 3.0, true), (800, 2.0, true)] {
        var y = 62800.0
        let m: [M] = (0..<n).map { i in y += r.sonraki() * 6; return M(t: 1_800_000_000 + Double(i) * 1.19, c: (y * 100).rounded() / 100) }
        _ = ciz(Grafik(m: m, kat: .kuyruk, sure: nil, alan: .zero, olcek: olcek), olcek)
        let alan = olculen
        let sure: Double? = sik ? kovaSuresi(m.first!.t, m.last!.t, alan.width) : nil
        if E.kuyrukBol(m.map(\.t), bas: m.first!.t, son: m.last!.t, alanSolu: alan.minX, alanEni: alan.width, olcek: olcek, kovaSuresi: sure) != nil { bolunen += 1 }
        guard let a = ciz(Grafik(m: m, kat: .tek, sure: sure, alan: alan, olcek: olcek), olcek),
              let b = ciz(Grafik(m: m, kat: .kuyruk, sure: sure, alan: alan, olcek: olcek).background(alignment: .topLeading) { Grafik(m: m, kat: .govde, sure: sure, alan: alan, olcek: olcek).offset(x: alan.minX, y: alan.minY) }, olcek),
              a.count == b.count, a.contains(where: { $0 > 150 }) else { continue }
        cizilen += 1
        if govdeAlani != CGRect(x: 0, y: 0, width: alan.width, height: alan.height) { tamAlan = false }
        for i in 0..<a.count { enBuyuk = max(enBuyuk, abs(Int(a[i]) - Int(b[i]))) }
    }
    yaz("P", cizilen == 6 && bolunen == 6 && enBuyuk <= 3 && tamAlan)
    print("pozet|\(cizilen) seri çizildi, \(bolunen) bölündü, en büyük kanal farkı \(enBuyuk) / 255, gövdenin çizim alanı \(tamAlan ? "çerçevesinin tamamı" : "çerçevesinden FARKLI")")
}

@main struct Sinav { @MainActor static func main() { kural(); piksel() } }
'''


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def main() -> int:
    hata: list[str] = []
    try:
        grafik = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        govde = yorumsuz(GOVDE.read_text(encoding="utf-8"))
        eksen_ham = EKSEN.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1

    # K + P — ürün kuralı swiftc altında koşar
    ozet = pozet = "?"
    if not re.search(r"// KUYRUK:BAS\n.*?static func kuyrukBol\(.*?static func dolguUstu\(.*?// KUYRUK:SON", eksen_ham, re.S):
        hata.append("V `SKGrafikEksenIsaretleri` içinde KUYRUK:BAS…SON bloğu / `kuyrukBol` / `dolguUstu` yok")
    else:
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        with tempfile.TemporaryDirectory(prefix="x440b-") as d:
            (Path(d) / "p.swift").write_text(SINAV, encoding="utf-8")
            try:
                r = subprocess.run(["xcrun", "--sdk", "macosx", "swiftc", "-parse-as-library", str(EKSEN), str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                                   capture_output=True, text=True, env=env, timeout=600)
                if r.returncode != 0:
                    hata.append("V swiftc derlemedi: " + r.stderr.strip()[-300:])
                else:
                    c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=240)
                    cikti = dict(s.split("|", 1) for s in c.stdout.splitlines() if "|" in s)
                    if c.returncode != 0:
                        hata.append(f"V sınav çöktü (çıkış {c.returncode})")
                    for k, ne in VAKA_ADLARI.items():
                        if cikti.get(k) != "true":
                            hata.append(f"{k} {ne}" + ("" if k in cikti else " — vaka koşmadı") + (f" [{cikti.get('pozet', '?')}]" if k == "P" else ""))
                    ozet, pozet = cikti.get("ozet", "?"), cikti.get("pozet", "?")
            except (OSError, subprocess.TimeoutExpired) as e:
                hata.append(f"V swiftc / sınav koşmadı: {e}")

    # B — canlı grafik
    if not re.search(r"let bolum: SKGrafikEksenIsaretleri\.Kuyruk\? = SKGrafikEksenIsaretleri\.kuyrukBol\(\s*"
                     r"seyrek\.map\(\\\.openTime\), bas: domainStart\.timeIntervalSince1970, son: domainEnd\.timeIntervalSince1970,\s*"
                     r"alanSolu: Double\(cizimAlaniSolu\), alanEni: Double\(cizimAlaniTamEni\), olcek: Double\(ekranOlcegi\),\s*"
                     r"kovaSuresi: SKGrafikEksenIsaretleri\.seyreltKovaSuresi\(bas: domainStart\.timeIntervalSince1970, son: domainEnd\.timeIntervalSince1970, en: Double\(cizimAlaniEni\)\)\)", grafik):
        hata.append("B bölüm kuraldan gelmiyor (`kuyrukBol(seyrek.map(\\.openTime), …, kovaSuresi: seyreltKovaSuresi(… en: cizimAlaniEni))`)")
    if "let govde: [Candle] = bolum.map { Array(seyrek[..<$0.sabitSon]) } ?? []" not in grafik \
            or "let kuyruk: [Candle] = bolum.map { Array(seyrek[$0.kuyrukBas...]) } ?? seyrek" not in grafik:
        hata.append("B gövde / kuyruk bölümden kesilmiyor (bölünemezse hepsi kuyrukta)")
    if "let govdeSonu: Date = bolum.map { Date(timeIntervalSince1970: $0.solSon) } ?? maskeSolu" not in grafik \
            or "let kuyrukBasi: Date = bolum.map { Date(timeIntervalSince1970: $0.sagBas) } ?? maskeSolu" not in grafik \
            or "let maskeSolu: Date = domainStart.addingTimeInterval(-pencereSuresi)" not in grafik \
            or "let maskeSagi: Date = domainEnd.addingTimeInterval(pencereSuresi)" not in grafik:
        hata.append("B maske kenarları bölümden gelmiyor (gövde `solSon`da biter, kuyruk `sagBas`ta başlar)")
    if not re.search(r"seriesContent\(items: kuyruk, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu\)\s*"
                     r"\.mask \{ RectangleMark\(xStart: \.value\(\"Time\", kuyrukBasi\), xEnd: \.value\(\"Time\", maskeSagi\)\) \}", grafik) \
            or grafik.count("seriesContent(") != 2:
        hata.append("B canlı grafik kuyruğu maskeyle çizmiyor (ya da seriyi ikinci kez çiziyor)")
    if "AxisGridLine" in grafik:
        hata.append("B canlı grafikte ızgara çizgisi var (gövdenin üstüne çizilir, iki kez boyanır)")
    if "let dolguUstu: Double = SKGrafikEksenIsaretleri.dolguUstu(enYuksek: seyrek.map(\\.close).max() ?? yMax, alt: yDomain.lowerBound, ust: yDomain.upperBound)" not in grafik:
        hata.append("B dolgunun başı çizilen serinin en yüksek kapanışından gelmiyor (`dolguUstu`)")
    if not re.search(r"\.onGeometryChange\(for: CGRect\.self\) \{ \$0\.frame\(in: \.global\) \} action: \{ c in\s*"
                     r"if abs\(c\.minX - cizimAlaniSolu\) >= 0\.01 \{ cizimAlaniSolu = c\.minX \}\s*"
                     r"if abs\(c\.width - cizimAlaniTamEni\) >= 0\.01 \{ cizimAlaniTamEni = c\.width \}", grafik) \
            or "@Environment(\\.displayScale) private var ekranOlcegi" not in grafik:
        hata.append("B çizim alanının ekrandaki sol kenarı / tam eni / piksel ölçeği ölçülmüyor (dikiş piksele oturamaz)")
    ia, ib = grafik.find(".animation(veriHareketi, value: items.last?.close)"), grafik.find(".background(alignment: .topLeading) {\n                    if cizimAlani.width >= 1, cizimAlani.height >= 1 {\n                        GrafikGovdeKatmani(")
    ic = grafik.find(".coordinateSpace(.named(Self.grafikZemini))")
    if grafik.count("GrafikGovdeKatmani(") != 1 or ia < 0 or ib < ia or ic < 0 or ic > ib or grafik.find(".frame(width: normalizeWidth(360), height: cizimBoyu)") > ic:
        hata.append("B gövde katmanı canlı grafiğin altında değil (çerçeveden ve tik animasyonundan SONRA `.background(alignment: .topLeading) { GrafikGovdeKatmani(…) }`)")
    if not re.search(r"GrafikGovdeKatmani\(\s*govde: govde, mumSayisi: items\.count,\s*"
                     r"domain: domain, yDomain: yDomain, yMin: yMin, pad: pad, renk: yonRenk, dolguUstu: dolguUstu,\s*"
                     r"maskeSolu: maskeSolu, govdeSonu: govdeSonu, veriHareketi: veriHareketi, ticks: ticks,\s*"
                     r"en: cizimAlani\.width, boy: cizimAlani\.height\s*\)\s*\.equatable\(\)\s*\.offset\(x: cizimAlani\.minX, y: cizimAlani\.minY\)", grafik):
        hata.append("B gövde katmanı canlı grafiğin ölçeğini / ızgara işaretlerini almıyor, çizim alanına oturmuyor ya da `.equatable()` değil (tikte yeniden kurulur)")
    if not re.search(r"\.onGeometryChange\(for: CGRect\.self\) \{ \$0\.frame\(in: \.named\(Self\.grafikZemini\)\) \} action: \{ c in\s*"
                     r"if abs\(c\.minX - cizimAlani\.minX\) >= 0\.01 \|\| abs\(c\.minY - cizimAlani\.minY\) >= 0\.01\s*"
                     r"\|\| abs\(c\.width - cizimAlani\.width\) >= 0\.01 \|\| abs\(c\.height - cizimAlani\.height\) >= 0\.01 \{ cizimAlani = c \}", grafik):
        hata.append("B çizim alanının grafik içindeki yeri / boyutu ölçülmüyor (gövde katmanı oturamaz)")
    if not re.search(r"LinearGradient\(\s*stops: \[\s*\.init\(color: renk\.opacity\(0\.22\), location: dolguUstu\),\s*\.init\(color: renk\.opacity\(0\), location: 1\),\s*\],\s*"
                     r"startPoint: \.top,\s*endPoint: \.bottom\s*\)\s*\)\s*\.alignsMarkStylesWithPlotArea\(\)", grafik):
        hata.append("B dolgu çizim alanına hizalı değil / `dolguUstu`ndan başlamıyor (iki katmanın dolgusu ayrışır)")

    # B — gövde katmanı
    if not re.search(r"struct GrafikGovdeKatmani: View, Equatable \{", govde) or "static func ==" in govde:
        hata.append("B gövde katmanı `Equatable` değil (ya da eşitliği elle yazılmış: bir girdi atlanabilir)")
    if re.search(r"sonKapanis|\.last\b|\.close\b|@State|@Environment|@Observed|@Binding|\(\) ->", govde):
        hata.append("B gövde katmanı son kapanışı / canlı veriyi okuyor ya da kendi durumu var (tikte yeniden kurulur)")
    if not re.search(r"Chart \{\s*seriesContent\(items: govde, yMin: yMin, pad: pad, renk: renk, dolguUstu: dolguUstu\)\s*"
                     r"\.mask \{ RectangleMark\(xStart: \.value\(\"Time\", maskeSolu\), xEnd: \.value\(\"Time\", govdeSonu\)\) \}\s*\}\s*"
                     r"\.chartXScale\(domain: domain\)\s*\.chartYScale\(domain: yDomain\)", govde) or govde.count("Mark(") != 1:
        hata.append("B gövde katmanı gövdeyi maskeyle, canlı grafiğin ölçeğinde çizmiyor (ya da başka işaret taşıyor)")
    anim = re.findall(r"\.animation\(([^\n]*)\)\n", govde)
    if anim != ["nil, value: domain", "veriHareketi, value: mumSayisi", "veriHareketi, value: yDomain", "veriHareketi, value: renk", "veriHareketi, value: dolguUstu"] \
            or "withAnimation" in govde or ".transaction" in govde:
        hata.append("B gövde katmanının hareketi: pencere animasyonsuz; yalnız yeni mum · ölçek · yön rengi · dolgu başı akar (tike / son kapanışa BAĞLANMAZ)")
    if not re.search(r"\.chartXAxis \{\s*AxisMarks\(values: ticks\) \{ _ in\s*AxisGridLine\(\)\s*\}\s*\}\s*"
                     r"\.chartYAxis \{\s*AxisMarks\(position: \.trailing, values: \.automatic\) \{ _ in\s*AxisGridLine\(\)\s*\}\s*\}", govde) \
            or govde.count("AxisGridLine()") != 2 or "AxisTick" in govde or "AxisValueLabel" in govde:
        hata.append("B gövde katmanının eksenleri: yalnız ızgara, canlı grafiğin işaretlerinde (`ticks` · fiyatta `.automatic`, sağda); söz / çentik taşımaz (çizim alanı çerçevesinin tamamı kalsın)")
    if not re.search(r"\.frame\(width: en, height: boy\)\s*\.allowsHitTesting\(false\)\s*\.accessibilityHidden\(true\)", govde):
        hata.append("B gövde katmanı verilen çerçevede değil / dokunuş ya da seslendirme alıyor")

    # A — tik animasyonu kalır
    if "let veriHareketi: Animation? = RDLMotion.honest(RDLMotion.reveal)" not in grafik:
        hata.append("A `veriHareketi` = `RDLMotion.honest(RDLMotion.reveal)` değil")
    for satir in (".animation(veriHareketi, value: items.last?.close)", ".animation(veriHareketi, value: items.count)"):
        if grafik.count(satir) != 1:
            hata.append(f"A tik animasyonu yok: `{satir}`")

    if hata:
        print(f"🔴 x440b_kuyruk_guard: {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ x440b_kuyruk_guard: K 8 vaka (swiftc, ürün kuralı; {ozet}) · P piksel ({pozet}) · B bağ (canlı grafik + gövde katmanı) · A tik animasyonu yerinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())
