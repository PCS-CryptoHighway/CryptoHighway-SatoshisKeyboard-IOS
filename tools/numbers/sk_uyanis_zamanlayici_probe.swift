//
//  sk_uyanis_zamanlayici_probe.swift
//  UYANIŞ ZAMANLAYICISI fikstür sınavı (orkestra denetimi 2 · 2026-09-26) —
//  `SKUyanisZamanlayici.swift` ile birlikte swiftc'e verilip GERÇEK zamanda
//  koşturulur. Süre bir iddia değil, `ContinuousClock` ile ölçülen sayıdır.
//
//  Ölçülen (tolerans 30 ms + Z0 ham uyku tabanı — host'ta ham `Task.sleep`
//  boşta +5…20, paralel derleme altında +20…60 ms sapıyor; eski 50 ms adımlı
//  yazım 1000 ms'de +70…90 ms uzatıyordu, tolerans onu yük altında da yakalar):
//   Z1 nominal süre: 1000 ms'lik iş 1000 ± 30 ms'de koşar.
//   Z2 duraklat/sürdür: 600 ms'lik iş, 100. ms'de 400 ms duraklatılınca
//      1000 ± 30 ms'de koşar (bitiş anı + açık kalınan süre).
//   Z3 düşürme: `dusur()` sonrası iş HİÇ koşmaz.
//   Z4 sıra: 50 ve 120 ms'lik iki iş bu sırayla koşar; tek uyku onları
//      birer birer uyandırır.
//   Z5 duraklatılmışken yazılan iş de sürdürülünce ötelenir.
//

import Foundation   // yalnız `String(format:)` — zamanlayıcının kendisi Foundation'sız

@main
struct UyanisZamanlayiciProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func ms(_ d: Duration) -> Double {
        let (s, atto) = d.components
        return Double(s) * 1000 + Double(atto) / 1e15
    }

    static func uyu(_ n: Int) async {
        try? await Task.sleep(for: .milliseconds(n), tolerance: .zero, clock: .continuous)
    }

    @MainActor
    static func main() async {
        // ── Z0 taban: aynı süreçte HAM `Task.sleep(until:)` ne kadar sapıyor?
        // Host yük altındayken (paralel derleme) ham uyku bile +20…60 ms
        // gecikebilir; zamanlayıcının payı bu tabanın ÜSTÜNDEKİ farktır.
        // Tolerans = 30 ms + taban (eski 50 ms adımlı yazım 1000 ms'de
        // +70…90 ms ekler: 20 adım × adım başı gecikme — taban tek uykudur,
        // o yüzden eski yazım yük altında da yakalanır).
        var taban = 0.0
        do {
            let bas = ContinuousClock.now
            try? await Task.sleep(until: bas + .milliseconds(300), tolerance: .zero, clock: .continuous)
            taban = max(0, ms(bas.duration(to: .now)) - 300)
        }
        let tolerans = 30.0 + taban
        print("  ⓘ Z0 ham uyku tabanı: +\(String(format: "%.1f", taban)) ms → tolerans ±\(String(format: "%.1f", tolerans)) ms")

        // ── Z1 nominal ──────────────────────────────────────────────────
        do {
            let z = SKUyanisZamanlayici()
            let bas = ContinuousClock.now
            var an: Duration?
            z.sonra(ms: 1000) { an = bas.duration(to: .now) }
            await uyu(1150)
            let olcum = an.map(ms)
            iddia(olcum != nil && abs(olcum! - 1000) <= tolerans,
                  "Z1 nominal 1000 ms → \(olcum.map { String(format: "%.1f", $0) } ?? "koşmadı") ms (±\(Int(tolerans)))")
        }

        // ── Z2 duraklat/sürdür ──────────────────────────────────────────
        do {
            let z = SKUyanisZamanlayici()
            let bas = ContinuousClock.now
            var an: Duration?
            z.sonra(ms: 600) { an = bas.duration(to: .now) }
            await uyu(100)
            z.duraklat()
            iddia(z.duraklatildi, "Z2 duraklat() → duraklatıldı")
            await uyu(400)
            iddia(an == nil, "Z2 duraklatılmışken iş koşmadı (500 ms geçti, nominal 600 değil; 400 ms açık)")
            let eklenen = z.surdur()
            iddia(abs(ms(eklenen) - 400) <= tolerans, "Z2 sürdür() açık kalınan süreyi döner: \(String(format: "%.1f", ms(eklenen))) ms")
            await uyu(650)
            let olcum = an.map(ms)
            // Sözleşme: bitiş anı + AÇIK KALINAN süre (ölçülen `eklenen`), nominal 400 değil.
            let beklenen = 600 + ms(eklenen)
            iddia(olcum != nil && abs(olcum! - beklenen) <= tolerans,
                  "Z2 600 ms + \(String(format: "%.1f", ms(eklenen))) ms duraklama → \(olcum.map { String(format: "%.1f", $0) } ?? "koşmadı") ms (beklenen \(String(format: "%.1f", beklenen)))")
        }

        // ── Z3 düşürme ──────────────────────────────────────────────────
        do {
            let z = SKUyanisZamanlayici()
            var kostu = false
            z.sonra(ms: 60) { kostu = true }
            z.dusur()
            iddia(z.bekleyenSayisi == 0, "Z3 dusur() listeyi boşaltır")
            await uyu(150)
            iddia(!kostu, "Z3 düşürülen iş hiç koşmaz")
        }

        // ── Z4 sıra ─────────────────────────────────────────────────────
        do {
            let z = SKUyanisZamanlayici()
            var sira: [Int] = []
            z.sonra(ms: 120) { sira.append(2) }
            z.sonra(ms: 50) { sira.append(1) }
            await uyu(220)
            iddia(sira == [1, 2], "Z4 50 ms işi 120 ms işinden önce: \(sira)")
        }

        // ── Z5 duraklatılmışken yazılan iş ──────────────────────────────
        do {
            let z = SKUyanisZamanlayici()
            let bas = ContinuousClock.now
            var an: Duration?
            z.duraklat()
            z.sonra(ms: 100) { an = bas.duration(to: .now) }
            await uyu(150)
            iddia(an == nil, "Z5 duraklatılmışken yazılan iş beklemede")
            let eklenen = z.surdur()
            await uyu(180)
            let olcum = an.map(ms)
            let beklenen = 100 + ms(eklenen)
            iddia(olcum != nil && abs(olcum! - beklenen) <= tolerans,
                  "Z5 100 ms + \(String(format: "%.1f", ms(eklenen))) ms duraklama → \(olcum.map { String(format: "%.1f", $0) } ?? "koşmadı") ms (beklenen \(String(format: "%.1f", beklenen)))")
        }

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        // `exit(1)`: tamponlanan ✕ satırları koşucuya ulaşsın (fatalError tamponu düşürüyordu).
        if dusen > 0 { exit(1) }
    }
}
