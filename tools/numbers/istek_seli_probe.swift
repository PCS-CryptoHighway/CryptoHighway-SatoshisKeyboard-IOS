// İSTEK SELİ FİKSTÜRÜ — `WSGeriCekilme.swift` + `IstekGeriCekilme.swift` ile derlenir
// (istek_seli_guard.py). Ölçülen hata (2026-10-02, izole sunucu 3062, Binance kapalı):
// Fun grafiği `GET /market/chart`ı ~60/sn çağırdı; ağ kalkanı 1.200/dk 20 sn'de doldu.
// Sanal saatle koşar: gerçek bekleme yok, sonuç her koşuda aynı (tohumlu üreteç).

import Foundation

@main
struct Probe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ kosul: Bool, _ ad: String) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    /// Tohumlu üreteç (SplitMix64) → [0, 1]; koşular arası aynı.
    struct Uretec {
        var s: UInt64
        mutating func sonraki() -> Double {
            s &+= 0x9E37_79B9_7F4A_7C15
            var z = s
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            z ^= z >> 31
            return Double(z >> 11) / Double(1 << 53)
        }
    }

    final class Saat { var t: TimeInterval = 0 }

    /// `sure` sn boyunca görünür kalan tek ekranın attığı istek anları.
    @MainActor
    static func kos(sure: TimeInterval, etkin: @escaping (TimeInterval) -> Bool = { _ in true },
                    rastgele: @escaping () -> Double, sonuc: @escaping (Int) -> IstekGeriCekilme.Sonuc)
        async -> (anlar: [TimeInterval], gecikmeler: [TimeInterval]) {
        let saat = Saat()
        var anlar: [TimeInterval] = []
        var gecikmeler: [TimeInterval] = []
        await IstekGeriCekilme.kos(
            etkin: { etkin(saat.t) },
            getir: {
                anlar.append(saat.t)
                return sonuc(anlar.count)
            },
            uyu: { d in
                gecikmeler.append(d)
                saat.t += d
                // Süre bitti = ekran kapandı → görev iptal (gerçekte `.task` iptali).
                if saat.t >= sure { throw CancellationError() }
                // Sıfır gecikmede sanal saat ilerlemez: sel 10.000 istekte kesilir ve SAYILIR
                // (fikstür asılı kalmaz; iddia düşer).
                if gecikmeler.count >= 10_000 { throw CancellationError() }
            },
            rastgele: rastgele)
        return (anlar.filter { $0 < sure }, gecikmeler)
    }

    @MainActor
    static func main() async {
        let tavan = IstekGeriCekilme.tavan
        bak(IstekGeriCekilme.taban == WSGeriCekilme.taban && tavan == WSGeriCekilme.tavan,
            "I0 sayılar WS'ten (taban \(IstekGeriCekilme.taban) s · tavan \(Int(tavan)) s)")

        // ── Dizi + sarsıntı sınırları ─────────────────────────────────────────
        let ust = (1...8).map { IstekGeriCekilme.gecikme(deneme: $0, sinirli: false, rastgele: 1) }
        let alt = (1...8).map { IstekGeriCekilme.gecikme(deneme: $0, sinirli: false, rastgele: 0) }
        bak(ust == (1...8).map { WSGeriCekilme.gecikme(deneme: $0) }, "I1 üst uç = WS dizisi (ölçülen \(ust.map { Int($0) }))")
        bak(zip(alt, ust).allSatisfy { $0 == $1 / 2 }, "I2 alt uç = yarısı (eşit sarsıntı; ölçülen \(alt))")
        var u = Uretec(s: 7)
        var tasan = 0
        for _ in 0..<20_000 {
            let n = Int(u.sonraki() * 40) + 1
            let d = IstekGeriCekilme.gecikme(deneme: n, sinirli: u.sonraki() < 0.2, rastgele: u.sonraki())
            if d > tavan || d < IstekGeriCekilme.taban / 2 { tasan += 1 }
        }
        bak(tasan == 0, "I3 20.000 örnekte gecikme [taban/2, tavan] dışına taşmadı (\(tasan))")
        bak(IstekGeriCekilme.gecikme(deneme: 3, sinirli: false, rastgele: .nan) == 2,
            "I4 bozuk rastgele (NaN) alt uca düşer, sıfıra değil")

        // ── Boş yanıt 60 s → istek tavanlı ───────────────────────────────────
        let enKotu = await kos(sure: 60, rastgele: { 0 }, sonuc: { _ in .bos })
        bak(enKotu.anlar.count <= 8, "B1 Binance kapalı 60 s, en kötü sarsıntı: \(enKotu.anlar.count) istek ≤ 8 (önce ~3.600)")
        var u2 = Uretec(s: 42)
        let tipik = await kos(sure: 60, rastgele: { u2.sonraki() }, sonuc: { _ in .bos })
        bak(tipik.anlar.count <= 8 && tipik.anlar.count >= 5, "B2 tohumlu sarsıntı: \(tipik.anlar.count) istek (5–8)")
        let uzun = await kos(sure: 600, rastgele: { 0 }, sonuc: { _ in .bos })
        let son5dk = uzun.anlar.filter { $0 >= 300 }.count
        bak(son5dk <= 20, "B3 kalıcı hâl: son 5 dk \(son5dk) istek ≤ 20 (dakikada ≤ 4; kalkan 1.200/dk)")
        let ardisik = zip(uzun.anlar.dropFirst(), uzun.anlar).map { $0 - $1 }
        bak(ardisik.allSatisfy { $0 >= IstekGeriCekilme.taban / 2 }, "B4 iki istek arası hiç < 0,5 s değil")
        let hata = await kos(sure: 60, rastgele: { 0 }, sonuc: { _ in .hata })
        bak(hata.anlar.count <= 8, "B5 ağ/5xx hatası da aynı tavanda: \(hata.anlar.count) istek")

        // ── 429 → geri çekilme ───────────────────────────────────────────────
        let sinir = await kos(sure: 60, rastgele: { 0 }, sonuc: { _ in .sinirli })
        bak(sinir.gecikmeler.allSatisfy { $0 >= tavan / 2 }, "R1 429'dan sonra her bekleme ≥ \(Int(tavan / 2)) s (ölçülen ilk 6: \(sinir.gecikmeler.prefix(6).map { Int($0) }))")
        bak(sinir.anlar.count <= 4, "R2 sürekli 429, 60 s: \(sinir.anlar.count) istek ≤ 4")
        let karisik = await kos(sure: 120, rastgele: { 0 }, sonuc: { $0 == 3 ? .sinirli : .bos })
        bak(karisik.gecikmeler.count >= 3 && karisik.gecikmeler[2] >= tavan / 2,
            "R3 boş-boş-429: üçüncü bekleme tavana sıçrar (ölçülen \(karisik.gecikmeler.prefix(4).map { $0 }))")

        // ── Ekran kapalı → 0 ─────────────────────────────────────────────────
        let kapali = await kos(sure: 60, etkin: { _ in false }, rastgele: { 0 }, sonuc: { _ in .bos })
        bak(kapali.anlar.isEmpty, "K1 ekran kapalı açılış: \(kapali.anlar.count) istek")
        let yarim = await kos(sure: 600, etkin: { $0 < 10 }, rastgele: { 0 }, sonuc: { _ in .bos })
        let sonra = yarim.anlar.filter { $0 >= 10 }.count
        bak(sonra == 0, "K2 10. sn'de ekran kapandı (iptalsiz): sonrası \(sonra) istek")
        let iptal = Task { @MainActor in
            await IstekGeriCekilme.kos(etkin: { true }, getir: { .bos },
                                       uyu: { try await Task.sleep(nanoseconds: UInt64($0 * 1_000_000_000)) })
        }
        try? await Task.sleep(nanoseconds: 50_000_000)
        iptal.cancel()
        let iptalSayisi = await iptal.value
        bak(iptalSayisi == 1, "K3 gerçek görev iptali (onDisappear): uykudan çıkar, ek istek yok (\(iptalSayisi))")

        // ── Durma koşulları ──────────────────────────────────────────────────
        let dolu = await kos(sure: 600, rastgele: { 0 }, sonuc: { $0 >= 4 ? .dolu : .bos })
        bak(dolu.anlar.count == 4, "D1 dördüncü yanıt dolu → döngü biter (\(dolu.anlar.count) istek)")
        let kalici = await kos(sure: 600, rastgele: { 0 }, sonuc: { _ in .kalici })
        bak(kalici.anlar.count == 1, "D2 hesap yok → tek istek, yeniden deneme yok (\(kalici.anlar.count))")

        // ── Aynı NAT arkasında Binance'i aynı anda kaybeden 400 cihaz ─────────
        // Kalkan 1.200/dk = ağ başına; sarsıntısız hepsi aynı saniyede vurur.
        func tepe(_ r: (Int) -> () -> Double) async -> (tepe: Int, dakika: Int) {
            var kova: [Int: Int] = [:]
            var dakika = 0
            for c in 0..<400 {
                let a = await kos(sure: 240, rastgele: r(c), sonuc: { _ in .bos }).anlar
                for t in a where t >= 120 { kova[Int(t), default: 0] += 1 }
                dakika += a.filter { $0 >= 180 }.count
            }
            return (kova.values.max() ?? 0, dakika)
        }
        let sarsintisiz = await tepe { _ in { 1 } }
        let sarsintili = await tepe { c in var g = Uretec(s: UInt64(c) &+ 1); return { g.sonraki() } }
        bak(sarsintisiz.tepe == 400, "J0 kontrol: sarsıntısız 400 cihaz aynı saniyede (tepe \(sarsintisiz.tepe)/s) — fikstür ısırır")
        bak(sarsintili.tepe <= 120, "J1 eşit sarsıntı: tepe \(sarsintili.tepe)/s ≤ 120 (400 cihaz dağılır)")
        bak(sarsintili.dakika < 1_200, "J2 400 cihaz kalıcı hâlde \(sarsintili.dakika)/dk < kalkan 1.200/dk")

        print("IDDIA \(iddia) DUSEN \(dusen)")
        if dusen > 0 { exit(1) }
    }
}
