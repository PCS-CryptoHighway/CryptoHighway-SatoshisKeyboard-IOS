//
//  sk_uyanis_zamanlayici_probe.swift
//  UYANIŞ ZAMANLAYICISI fikstür sınavı (orkestra denetimi 2 · 2026-09-26;
//  #523 · 2026-11-26 sahte saat) — `SKUyanisZamanlayici.swift` ile birlikte
//  swiftc'e verilip koşturulur.
//
//  ═══ İKİ KATMAN ═══════════════════════════════════════════════════════════
//  D · MANTIK (deterministik, yükten bağımsız): zamanlayıcıya SAHTE saat +
//      sahte uyku enjekte edilir. Her uyku isteği (bitiş anı) kaydedilir; saat
//      yalnız sınav ilerletince akar. İddialar KESİN eşitliktir (ms ±0):
//       D1 nominal: 1000 ms'lik iş TEK uyku ister (t=1000), 999'da koşmaz,
//          1000'de koşar, sonra uyku kalmaz.
//       D2 duraklat/sürdür: 600 ms iş, 100'de duraklat → uyku iptal; 400 ms
//          açık; sürdür() TAM 400 döner, yeni TEK uyku t=1000 ister, 999'da
//          koşmaz, 1000'de koşar. Toplam 2 istek.
//       D3 tek uyku: 120 + 50 ms iki iş → canlı uyku 1, son istek t=50; 50'de
//          1 koşar, yeni uyku t=120; 120'de 2 koşar. Sıra [1, 2].
//       D4 düşürme: dusur() → canlı uyku 0, iş hiç koşmaz.
//       D5 duraklatılmışken yazılan iş uyku istemez; 150 ms sonra sürdür → 150
//          döner, uyku t=250 (100 + 150).
//       D6 ikinci duraklat() no-op: 100'de duraklat, 150'de yine duraklat,
//          200'de sürdür → 100 döner (ilk anı korur).
//       D7 iptal yolu: iptal edilmiş uyku GEÇ uyansa da iş koşturmaz, yeni
//          uyku kurmaz, canlı uykuyu iptal etmez (`guard !Task.isCancelled`).
//  G · GERÇEK SAAT (varsayılan `ContinuousClock` + `Task.sleep`): iş KOŞAR ve
//      ERKEN koşmaz (alt sınır yükten bağımsızdır); kaba tavan +500 ms her
//      yükte; SIKI tavan ±(30 + Z0 taban) yalnız 1 dk yük < 60 iken iddia,
//      üstünde «ölçülemedi: yük» satırı (kırmızı değil).
//      Kaba tavan +500 ms yalnız varsayılan uykunun bozulmasını (yanlış an)
//      yakalar — yük oynaklığı (yük ~150'de +30…60 ms, #523) tavanın çok
//      altındadır. Eski 50 ms adımlı yazım D1'de 20 uyku isteğiyle düşer.
//

import Foundation   // yalnız `String(format:)` — zamanlayıcının kendisi Foundation'sız

/// Sahte saat: `simdi` yalnız `ilerle` ile akar; `uyu` isteği kaydeder ve saat
/// bitiş anına varınca (ya da görev iptal edilince) döner.
@MainActor
final class SahteSaat {
    let taban = ContinuousClock.now
    private(set) var ofset: Duration = .zero
    var simdi: ContinuousClock.Instant { taban + ofset }
    /// İstenen her uykunun bitiş anı, tabandan ms.
    private(set) var istekler: [Double] = []
    private(set) var iptalSayisi = 0
    private var sayac = 0
    private var bekleyen: [Int: (an: ContinuousClock.Instant, k: CheckedContinuation<Void, Never>)] = [:]
    var canliUyku: Int { bekleyen.count }
    /// `true`: iptal uykuyu hemen bırakmaz, bitiş anında uyanır — iptal edilmiş
    /// görevin GEÇ uyanmasını modeller (D7: `guard !Task.isCancelled` yolu).
    var iptaliYoksay = false

    func uyu(_ an: ContinuousClock.Instant) async {
        istekler.append(UyanisZamanlayiciProbe.ms(taban.duration(to: an)))
        let id = sayac
        sayac += 1
        await withTaskCancellationHandler {
            await withCheckedContinuation { k in
                if an <= simdi { k.resume() } else { bekleyen[id] = (an, k) }
            }
        } onCancel: {
            Task { @MainActor in
                if self.iptaliYoksay { self.iptalSayisi += 1 } else { self.birak(id, iptal: true) }
            }
        }
    }

    private func birak(_ id: Int, iptal: Bool) {
        guard let b = bekleyen.removeValue(forKey: id) else { return }
        if iptal { iptalSayisi += 1 }
        b.k.resume()
    }

    func ilerle(_ ms: Int) async {
        ofset += .milliseconds(ms)
        for (id, b) in bekleyen where b.an <= simdi { birak(id, iptal: false) }
        await yerles()
    }

    /// MainActor kuyruğundaki görevler (uyanış, iptal bırakma) koşsun.
    func yerles() async {
        for _ in 0..<64 { await Task.yield() }
    }
}

@main
struct UyanisZamanlayiciProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    nonisolated static func ms(_ d: Duration) -> Double {
        let (s, atto) = d.components
        return Double(s) * 1000 + Double(atto) / 1e15
    }

    static func f(_ x: Double) -> String { String(format: "%.1f", x) }

    @MainActor
    static func yeni() -> (SKUyanisZamanlayici, SahteSaat) {
        let s = SahteSaat()
        let z = SKUyanisZamanlayici(simdi: { MainActor.assumeIsolated { s.simdi } },
                                    uyu: { an in await s.uyu(an) })
        return (z, s)
    }

    /// Gerçek saatte `kosul` sağlanana dek (en çok `tavanMs`) bekle — sabit
    /// bekleme yük altında oynardı.
    @MainActor
    static func bekle(_ tavanMs: Int, _ kosul: () -> Bool) async {
        let son = ContinuousClock.now + .milliseconds(tavanMs)
        while !kosul() && ContinuousClock.now < son {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    @MainActor
    static func main() async {
        // ═══ D · MANTIK (sahte saat) ═══════════════════════════════════════

        // D1 nominal
        do {
            let (z, s) = yeni()
            var an: Double?
            z.sonra(ms: 1000) { an = ms(s.taban.duration(to: s.simdi)) }
            await s.yerles()
            iddia(s.istekler == [1000] && s.canliUyku == 1,
                  "D1 1000 ms iş tek uyku ister, bitiş t=1000: \(s.istekler)")
            await s.ilerle(999)
            iddia(an == nil && s.istekler.count == 1, "D1 t=999'da koşmadı, ek uyku yok")
            await s.ilerle(1)
            iddia(an == 1000, "D1 t=1000'de koştu: \(an.map(f) ?? "koşmadı")")
            iddia(s.istekler.count == 1 && s.canliUyku == 0, "D1 iş bitince uyku kalmadı (istek \(s.istekler.count), canlı \(s.canliUyku))")
        }

        // D2 duraklat/sürdür
        do {
            let (z, s) = yeni()
            var an: Double?
            z.sonra(ms: 600) { an = ms(s.taban.duration(to: s.simdi)) }
            await s.yerles()
            await s.ilerle(100)
            z.duraklat()
            await s.yerles()
            iddia(z.duraklatildi && s.canliUyku == 0 && s.iptalSayisi == 1,
                  "D2 t=100 duraklat → uyku iptal (canlı \(s.canliUyku), iptal \(s.iptalSayisi))")
            await s.ilerle(400)
            iddia(an == nil && s.istekler.count == 1, "D2 duraklatılmışken (t=500) koşmadı, yeni uyku yok")
            let eklenen = ms(z.surdur())
            iddia(eklenen == 400, "D2 sürdür() açık kalınan süreyi TAM döner: \(f(eklenen)) ms")
            await s.yerles()
            iddia(s.istekler == [600, 1000] && s.canliUyku == 1,
                  "D2 sürdürünce tek uyku, bitiş 600 + 400 = t=1000: \(s.istekler)")
            await s.ilerle(499)
            iddia(an == nil, "D2 t=999'da koşmadı")
            await s.ilerle(1)
            iddia(an == 1000 && s.istekler.count == 2,
                  "D2 600 ms + 400 ms duraklama → t=\(an.map(f) ?? "koşmadı") (beklenen 1000, istek \(s.istekler.count))")
        }

        // D3 tek uyku, sıra
        do {
            let (z, s) = yeni()
            var sira: [Int] = []
            z.sonra(ms: 120) { sira.append(2) }
            z.sonra(ms: 50) { sira.append(1) }
            await s.yerles()
            iddia(s.canliUyku == 1 && s.istekler.last == 50,
                  "D3 iki iş → TEK canlı uyku, en erken bitişe (canlı \(s.canliUyku), istekler \(s.istekler))")
            await s.ilerle(50)
            iddia(sira == [1] && s.canliUyku == 1 && s.istekler.last == 120,
                  "D3 t=50: 1 koştu, sonraki tek uyku t=120 (\(sira), \(s.istekler))")
            await s.ilerle(70)
            iddia(sira == [1, 2] && s.canliUyku == 0, "D3 t=120: sıra \(sira), uyku kalmadı")
        }

        // D4 düşürme
        do {
            let (z, s) = yeni()
            var kostu = false
            z.sonra(ms: 60) { kostu = true }
            await s.yerles()
            z.dusur()
            await s.yerles()
            iddia(z.bekleyenSayisi == 0 && s.canliUyku == 0, "D4 dusur() listeyi ve uykuyu boşaltır (canlı \(s.canliUyku))")
            await s.ilerle(200)
            iddia(!kostu, "D4 düşürülen iş hiç koşmaz")
        }

        // D5 duraklatılmışken yazılan iş
        do {
            let (z, s) = yeni()
            var an: Double?
            z.duraklat()
            z.sonra(ms: 100) { an = ms(s.taban.duration(to: s.simdi)) }
            await s.yerles()
            iddia(s.istekler.isEmpty, "D5 duraklatılmışken yazılan iş uyku istemez: \(s.istekler)")
            await s.ilerle(150)
            iddia(an == nil, "D5 duraklatılmışken (t=150) beklemede")
            let eklenen = ms(z.surdur())
            await s.yerles()
            iddia(eklenen == 150 && s.istekler == [250], "D5 sürdür → \(f(eklenen)) ms, uyku t=250: \(s.istekler)")
            await s.ilerle(100)
            iddia(an == 250, "D5 t=\(an.map(f) ?? "koşmadı") (beklenen 250)")
        }

        // D6 ikinci duraklat() no-op
        do {
            let (z, s) = yeni()
            z.sonra(ms: 1000) {}
            await s.ilerle(100)
            z.duraklat()
            await s.ilerle(50)
            z.duraklat()
            await s.ilerle(50)
            let eklenen = ms(z.surdur())
            iddia(eklenen == 100, "D6 ikinci duraklat() ilk anı korur: sürdür → \(f(eklenen)) ms (beklenen 100)")
        }

        // D7 iptal edilen görev geç uyansa da hiçbir şey yapmaz
        do {
            let (z, s) = yeni()
            s.iptaliYoksay = true
            var a = 0, b = 0
            z.sonra(ms: 100) { a += 1 }
            await s.yerles()
            z.dusur()
            z.sonra(ms: 300) { b += 1 }
            await s.yerles()
            let istekOnce = s.istekler, iptalOnce = s.iptalSayisi
            await s.ilerle(100)   // iptal edilmiş t=100 uykusu şimdi uyanır
            iddia(a == 0 && b == 0, "D7 iptal edilen görev uyanınca düşürülen iş koşmaz (a=\(a), b=\(b))")
            iddia(s.istekler == istekOnce && s.iptalSayisi == iptalOnce,
                  "D7 iptal edilen görev yeni uyku kurmaz, canlı uykuyu iptal etmez (\(s.istekler), iptal \(s.iptalSayisi))")
            await s.ilerle(200)
            iddia(a == 0 && b == 1 && s.istekler == [100, 300],
                  "D7 canlı uyku t=300'de işi BİR kez koşar (b=\(b), \(s.istekler))")
        }

        // ═══ G · GERÇEK SAAT (varsayılan saat + uyku) ══════════════════════
        // Z0 ham uyku tabanı yalnız ⓘ: host yükünü raporlar.
        var taban = 0.0
        do {
            let bas = ContinuousClock.now
            try? await Task.sleep(until: bas + .milliseconds(300), tolerance: .zero, clock: .continuous)
            taban = max(0, ms(bas.duration(to: .now)) - 300)
        }
        // Sıkı tavan (eski ±30 + taban) yalnız 1 dk yük < 60 iken iddiadır; üstünde
        // «ölçülemedi: yük» satırı — mantığı D kesin sınar, varsayılan uyku
        // metnini nöbetin statik yasası kilitler (#523 denetçi-3).
        var yukler = [Double](repeating: 0, count: 3)
        let yuk = getloadavg(&yukler, 3) > 0 ? yukler[0] : .infinity
        let sikiAcik = yuk < 60
        let tolerans = 30.0 + taban
        print("  ⓘ Z0 ham uyku tabanı: +\(f(taban)) ms · yük(1 dk) \(f(yuk)) → sıkı tavan " +
              (sikiAcik ? "±\(f(tolerans)) ms" : "ölçülemedi: yük ≥ 60"))
        let tavan = 500.0

        // G1 nominal
        do {
            let z = SKUyanisZamanlayici()
            let bas = ContinuousClock.now
            var an: Duration?
            z.sonra(ms: 1000) { an = bas.duration(to: .now) }
            await bekle(1000 + Int(tavan) + 500) { an != nil }
            let o = an.map(ms)
            print("  ⓘ Z1 nominal 1000 ms → \(o.map(f) ?? "koşmadı") ms (sapma \(o.map { f($0 - 1000) } ?? "?"))")
            iddia(o != nil && o! >= 1000 && o! <= 1000 + tavan,
                  "G1 gerçek saat: koştu, erken değil, kaba tavan +\(Int(tavan)) içinde")
            if sikiAcik {
                iddia(o != nil && abs(o! - 1000) <= tolerans, "G1 sıkı: \(o.map(f) ?? "koşmadı") ms (1000 ±\(f(tolerans)))")
            } else {
                print("  ⓘ G1 sıkı ±\(f(tolerans)) ölçülemedi: yük \(f(yuk)) ≥ 60")
            }
        }

        // G2 duraklat/sürdür
        do {
            let z = SKUyanisZamanlayici()
            let bas = ContinuousClock.now
            var an: Duration?
            z.sonra(ms: 600) { an = bas.duration(to: .now) }
            await bekle(100) { false }
            z.duraklat()
            let duraklamadanOnceKostu = an != nil
            await bekle(400) { false }
            let eklenen = ms(z.surdur())
            await bekle(600 + Int(tavan) + 500) { an != nil }
            let o = an.map(ms)
            let beklenen = 600 + eklenen
            print("  ⓘ Z2 600 ms + \(f(eklenen)) ms duraklama → \(o.map(f) ?? "koşmadı") ms (beklenen \(f(beklenen)), sapma \(o.map { f($0 - beklenen) } ?? "?"))")
            if duraklamadanOnceKostu {
                // Yük duraklatmayı 600 ms'nin ötesine itti: gerçek-saat duraklama
                // sınanamaz (mantığı D2 kesin sınar) — oynak kırmızı yakılmaz.
                print("  ⓘ G2 atlandı: host yükü duraklatmayı geciktirdi, iş önce koştu")
            } else {
                iddia(o != nil && o! >= beklenen && o! <= beklenen + tavan,
                      "G2 gerçek saat: duraklama kadar ötelendi, erken değil, kaba tavan +\(Int(tavan)) içinde")
                if sikiAcik {
                    iddia(o != nil && abs(o! - beklenen) <= tolerans,
                          "G2 sıkı: \(o.map(f) ?? "koşmadı") ms (\(f(beklenen)) ±\(f(tolerans)))")
                } else {
                    print("  ⓘ G2 sıkı ±\(f(tolerans)) ölçülemedi: yük \(f(yuk)) ≥ 60")
                }
            }
        }

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        // `exit(1)`: tamponlanan ✕ satırları koşucuya ulaşsın (fatalError tamponu düşürüyordu).
        if dusen > 0 { exit(1) }
    }
}
