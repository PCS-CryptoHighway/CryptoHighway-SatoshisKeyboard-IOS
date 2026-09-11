//
//  kavsak_haritasi_probe.swift
//  THE INTERCHANGE çekirdek sınavı — `InterchangeCore.swift` ile birlikte
//  swiftc'e verilip GERÇEKTEN koşturulur. Derlenmeyen kanıt kanıt değildir.
//
//  Sınanan yasalar:
//   1. Aritmetik tek kaynak: adım 5 · 50 tier'da 10 kavşak · 9 çatal · ilk çatal 2.000 HXP.
//   2. Ölçülmemiş çubuk hiçbir kaydı geçirmez (kapı yapısal olarak kapalı).
//   3. Varılmadan kayıt ne olursa olsun LOCKED; seçim kalıcı (ROUTED kayıt düşse de kalır).
//   4. Claim All yalnız READY'de durur, OPEN'da durmaz.
//   5. Yol yalnız ödeme CİNSİNİ değiştirir; relic yalnız kesimin beşinci gişesinde.
//   6. IDENTITY road enum'da YOK (kanalsız dal üretilmez).
//

import Foundation

@main
struct InterchangeProbe {
    static var dusen = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    static func main() {
        // ── 1. ARİTMETİK ────────────────────────────────────────────────
        iddia(InterchangeCore.step == 5, "adım 5 — HighwayPassView `tier % 5 == 0` ile aynı")
        iddia(InterchangeCore.isInterchange(tier: 5) && InterchangeCore.isInterchange(tier: 50), "tier 5 ve 50 kavşak")
        iddia(!InterchangeCore.isInterchange(tier: 4) && !InterchangeCore.isInterchange(tier: 0), "tier 4 ve 0 kavşak DEĞİL")
        iddia(InterchangeCore.interchangeCount(maxTier: 50) == 10, "50 tier'da 10 kavşak düğümü")
        iddia(InterchangeCore.forkCount(maxTier: 50) == 9, "50 tier'da 9 çatal (sonuncusu bitiş)")
        iddia(InterchangeCore.forkIndex(tier: 5, maxTier: 50) == 1, "tier 5 → çatal 1")
        iddia(InterchangeCore.forkIndex(tier: 45, maxTier: 50) == 9, "tier 45 → çatal 9")
        iddia(InterchangeCore.forkIndex(tier: 50, maxTier: 50) == nil, "tier 50 → bitiş, çatal DEĞİL")
        iddia(InterchangeCore.forkIndex(tier: 7, maxTier: 50) == nil, "tier 7 → çatal değil")
        iddia(InterchangeCore.stretch(fork: 1) == 6...10, "çatal 1'in kesimi 6…10")
        iddia(InterchangeCore.firstForkHxp(xpPerTier: 400) == 2000, "ilk çatal 2.000 HXP (5 × 400)")
        iddia(InterchangeGateKind.kind(forFork: 1) == .peakAps && InterchangeGateKind.kind(forFork: 2) == .chain
              && InterchangeGateKind.kind(forFork: 3) == .streak && InterchangeGateKind.kind(forFork: 4) == .peakAps,
              "rotasyon PEAK · CHAIN · STREAK · PEAK")

        // ── 2. ÖLÇÜLMEMİŞ ÇUBUK KAPIYI AÇMAZ ────────────────────────────
        let dev = InterchangeRecord(bestPeakAps: 999, longestChainCount: 9999, currentStreak: 999)
        let olculmemis = InterchangeGate(kind: .peakAps, bar: nil)
        iddia(olculmemis.judge(dev) == .unmeasured, "nil çubuk → unmeasured (dev kayıtla bile)")
        iddia(InterchangeCore.state(fork: 1, currentTier: 5, gate: olculmemis, record: dev, choice: nil, stretchFullyClaimed: false) == .open(olculmemis),
              "ölçülmemiş kapı OPEN'da kalır — READY olamaz")

        // ── 3. KAYIT, VARIŞ, KALICILIK ──────────────────────────────────
        let peak60 = InterchangeGate(kind: .peakAps, bar: 60)
        let az = InterchangeRecord(bestPeakAps: 59, longestChainCount: 0, currentStreak: 0)
        let tam = InterchangeRecord(bestPeakAps: 60, longestChainCount: 0, currentStreak: 0)
        iddia(peak60.judge(az) == .short(1), "59 APS → 1 short (tesellisiz sayı)")
        iddia(peak60.judge(tam) == .clears, "60 APS → clears")
        iddia(InterchangeCore.state(fork: 1, currentTier: 4, gate: peak60, record: tam, choice: nil, stretchFullyClaimed: false) == .locked,
              "tier 4'te kayıt geçse de LOCKED")
        iddia(InterchangeCore.state(fork: 1, currentTier: 5, gate: peak60, record: az, choice: nil, stretchFullyClaimed: false) == .open(peak60),
              "tier 5 + kayıt kısa → OPEN")
        iddia(InterchangeCore.state(fork: 1, currentTier: 5, gate: peak60, record: tam, choice: nil, stretchFullyClaimed: false) == .ready(peak60),
              "tier 5 + kayıt geçti → READY")
        iddia(InterchangeCore.state(fork: 1, currentTier: 5, gate: peak60, record: az, choice: .relic, stretchFullyClaimed: false) == .routed(.relic),
              "seçim kalıcı: kayıt kısa olsa da ROUTED")
        iddia(InterchangeCore.state(fork: 1, currentTier: 12, gate: peak60, record: tam, choice: nil, stretchFullyClaimed: true) == .through,
              "kesim yolsuz tahsil edildi → THROUGH")

        // streak kapısı CANLI sütunu okur
        let streak7 = InterchangeGate(kind: .streak, bar: 7)
        iddia(streak7.judge(InterchangeRecord(bestPeakAps: 0, longestChainCount: 0, currentStreak: 7)) == .clears, "streak 7/7 → clears")
        iddia(streak7.judge(InterchangeRecord(bestPeakAps: 0, longestChainCount: 0, currentStreak: 1)) == .short(6), "streak 1/7 → 6 short")

        // ── 4. CLAIM ALL YALNIZ READY'DE DURUR ──────────────────────────
        iddia(InterchangeCore.claimAllHalt([(1, .routed(.p1x)), (2, .ready(peak60)), (3, .open(peak60))]) == 2, "Claim All 2. çatalda (READY) durur")
        iddia(InterchangeCore.claimAllHalt([(1, .open(peak60)), (2, .locked)]) == nil, "OPEN/LOCKED'ta durmaz")
        iddia(InterchangeCore.claimAllHalt([(3, .ready(peak60)), (1, .ready(peak60))]) == 1, "sıralı: en küçük READY çatal")

        // ── 5. YOL YALNIZ ÖDEME CİNSİNİ DEĞİŞTİRİR ─────────────────────
        iddia(InterchangeCore.payKind(tier: 7, fork: 1, route: nil) == .gold, "rota yok → Gold")
        iddia(InterchangeCore.payKind(tier: 7, fork: 1, route: .gold) == .gold, "gold rota → Gold")
        iddia(InterchangeCore.payKind(tier: 7, fork: 1, route: .p1x) == .p1x, "p1x rota → kesimin her gişesi P1X")
        iddia(InterchangeCore.payKind(tier: 7, fork: 1, route: .relic) == .gold, "relic rota → 7. gişe Gold")
        iddia(InterchangeCore.payKind(tier: 10, fork: 1, route: .relic) == .relic, "relic rota → kesimin beşinci gişesi (10) parça")
        iddia(InterchangeCore.payKind(tier: 11, fork: 1, route: .p1x) == .gold, "kesim dışı tier rotadan etkilenmez")

        // ── 6. KANALSIZ DAL ENUM'DA YOK ─────────────────────────────────
        iddia(!InterchangeRoad.allCases.contains { $0.rawValue.lowercased().contains("identity") }, "IDENTITY road enum'da yok (kanalı yok)")
        iddia(InterchangeRoad.allCases.count == 3, "yol sayısı 3: gold · relic · p1x")

        print(dusen == 0 ? "🟢 çekirdek sınavı: tüm iddialar tuttu" : "🔴 çekirdek sınavı: \(dusen) iddia düştü")
        exit(dusen == 0 ? 0 : 1)
    }
}
