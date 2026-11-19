// #401 · x401_egri_gercek_guard'ın swiftc vakası: fiyat çizgisinin eğrisi veri aralığında kalır mı.
//
// Vaka verisi GERÇEK: Binance spot `GET /api/v3/klines` kapanışları, 2026-11-20'de çekildi
//   BTCUSDT 1m · ilk mum 2026-11-19T20:43:00Z · 48 mum
//   SOLUSDT 15m · ilk mum 2026-11-18T22:45:00Z · 48 mum
// Bu dosya Apple'ın `InterpolationMethod.monotone` kodunu koşturamaz (kapalı); tekdüze kübik Hermite'nin (Fritsch–Carlson)
// sınır özelliğini ve Catmull-Rom'un aynı gerçek seride taştığını ölçer. Grafikte görünen sonuç kareyle doğrulanır.
import Foundation

let btc: [Double] = [62141.99,62124.01,62164,62138.01,62204,62128,62204.99,62262.59,62240.08,62326.01,62320.01,62254.01,62216.01,62143.92,62100.01,62080.01,62128.57,62058.01,62032.52,62029.8,61960.23,61909.16,61954.27,61949.39,62024.31,62028.19,61974.06,62043.83,61987.2,61993.19,61991.06,61997.35,61862,61753.05,61648.32,61675,61630.3,61600.25,61675.2,61608.19,61598.01,61612,61624.01,61600,61625.13,61683.67,61529.12,61572.02]
let sol: [Double] = [72.57,73.21,73.42,73.78,73.64,73.45,73.5,73.75,73.71,73.61,73.26,73.45,73.53,73.57,73.36,73.2,73.18,73.01,73.54,73.83,74.24,74.32,74.46,74.69,74.61,74.49,74.55,74.57,74.65,74.81,74.88,74.92,75.15,74.95,74.77,74.75,74.94,74.69,74.44,74.35,74.56,74.56,74.31,74.55,74.55,74.45,74.48,74.58]

/// Tekdüze kübik Hermite (Fritsch–Carlson) — her aralıkta `adim` örnek.
func tekduze(_ x: [Double], _ y: [Double], adim: Int) -> [[Double]] {
    let n = y.count
    guard n >= 2 else { return [y] }
    var d = [Double](repeating: 0, count: n - 1), m = [Double](repeating: 0, count: n)
    for i in 0..<(n - 1) { d[i] = (y[i + 1] - y[i]) / (x[i + 1] - x[i]) }
    m[0] = d[0]; m[n - 1] = d[n - 2]
    for i in 1..<(n - 1) { m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2 }
    for i in 0..<(n - 1) {
        if d[i] == 0 { m[i] = 0; m[i + 1] = 0; continue }
        let a = m[i] / d[i], b = m[i + 1] / d[i], s = a * a + b * b
        if s > 9 { let t = 3 / s.squareRoot(); m[i] = t * a * d[i]; m[i + 1] = t * b * d[i] }
    }
    return (0..<(n - 1)).map { i in
        let h = x[i + 1] - x[i]
        return (1..<adim).map { k in
            let t = Double(k) / Double(adim), t2 = t * t, t3 = t2 * t
            return (2*t3 - 3*t2 + 1) * y[i] + (t3 - 2*t2 + t) * h * m[i] + (-2*t3 + 3*t2) * y[i + 1] + (t3 - t2) * h * m[i + 1]
        }
    }
}

/// Düzgün Catmull-Rom (eski `.catmullRom`un ölçüsü) — uçlarda nokta tekrarı.
func catmullRom(_ y: [Double], adim: Int) -> [[Double]] {
    let n = y.count
    return (0..<(n - 1)).map { i in
        let p0 = y[max(i - 1, 0)], p1 = y[i], p2 = y[i + 1], p3 = y[min(i + 2, n - 1)]
        return (1..<adim).map { k in
            let t = Double(k) / Double(adim)
            return 0.5 * (2*p1 + (-p0 + p2)*t + (2*p0 - 5*p1 + 4*p2 - p3)*t*t + (-p0 + 3*p1 - 3*p2 + p3)*t*t*t)
        }
    }
}

/// Uç noktalarının dışına çıkan aralık sayısı.
func tasan(_ y: [Double], _ ornek: [[Double]]) -> Int {
    var say = 0
    for (i, o) in ornek.enumerated() {
        let a = min(y[i], y[i + 1]), b = max(y[i], y[i + 1]), tol = 1e-9 * max(abs(b), 1)
        if o.contains(where: { $0 < a - tol || $0 > b + tol }) { say += 1 }
    }
    return say
}

var gecen = 0, toplam = 0
func vaka(_ ad: String, _ kosul: Bool) { toplam += 1; if kosul { gecen += 1 } else { print("🔴 \(ad)") } }

let esit: [Double] = Array(0..<48).map(Double.init)
// Canlı kuyruk seyrek (`applyTickToCandles`, slot başına bir mum): aynı seriden düzensiz aralıklı alt küme.
let seyrekIdx = [0, 1, 2, 5, 6, 7, 9, 13, 14, 20, 21, 22, 30, 32, 33, 34, 40, 46, 47]
let seyrekX = seyrekIdx.map(Double.init), seyrekY = seyrekIdx.map { btc[$0] }

vaka("V1 BTC 1m tekdüze eğri taşmaz", tasan(btc, tekduze(esit, btc, adim: 40)) == 0)
vaka("V2 SOL 15m tekdüze eğri taşmaz", tasan(sol, tekduze(esit, sol, adim: 40)) == 0)
vaka("V3 seyrek canlı kuyruk (düzensiz x) taşmaz", tasan(seyrekY, tekduze(seyrekX, seyrekY, adim: 40)) == 0)
vaka("V4 düz aralık düz kalır", tekduze([0, 1, 2, 3], [5, 5, 5, 7], adim: 10)[1].allSatisfy { abs($0 - 5) < 1e-9 })
vaka("V5 iki nokta: eğri doğru parçası, aralıkta", tasan([1, 3], tekduze([0, 1], [1, 3], adim: 10)) == 0)
vaka("V6 tek nokta çökmez", tekduze([0], [62000], adim: 10).count == 1)
// Ayırt edicilik: aynı gerçek seride eski eğri taşıyordu — vaka verisi tehlikeyi gerçekten taşıyor.
vaka("V7 BTC 1m Catmull-Rom taşar (vaka ayırt edici)", tasan(btc, catmullRom(btc, adim: 40)) > 0)
vaka("V8 SOL 15m Catmull-Rom taşar (vaka ayırt edici)", tasan(sol, catmullRom(sol, adim: 40)) > 0)
// Grafiğin Y alanı `yMin - pad … yMax + pad` (pad = aralığın %5'i): tekdüze eğri kapanışların [min, max]'ında.
let ornekler = tekduze(esit, btc, adim: 40).flatMap { $0 }
vaka("V9 BTC örnekleri [min kapanış, max kapanış] içinde", ornekler.allSatisfy { $0 >= btc.min()! && $0 <= btc.max()! })

print("x401 egri vakalari \(gecen)/\(toplam)")
exit(gecen == toplam ? 0 : 1)
