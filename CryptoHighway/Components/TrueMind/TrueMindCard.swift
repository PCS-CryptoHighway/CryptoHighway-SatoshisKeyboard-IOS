//
//  TrueMindCard.swift
//  CryptoHighway
//
//  TRUE MIND (TME) — kartın kendisi. Tasarım: Doctrine/TME_STREAK_DESIGN_V3.md §7-§8.
//

// ─────────────────────────────────────────────────────────────────────────────
// BU KART NE SÖYLER — ve neden bu sırayla
//
// Belgenin bütün yükü tek bir cümlede: **son satır bir kutlama değil, bir
// sonraki zorluğun sorusudur** (§8/F12). "Hepsi tamam" satırı YOKTUR. Bu yüzden
// kartın dizilimi ödülle değil SORUYLA biter:
//
//   1. WILL · n           ← hiç kaybolmayan taban ("The base is 1.")
//   2. KALAN              ← günün işi (`18 TO GO`), 0 glifi hiç doğmaz
//   3. ○ ● pip'leri       ← oturuşlar, BAŞINDAN görünür (H1 sürpriz olmasın)
//   4. borç               ← varsa; 0'da SATIR ÇİZİLMEZ (F8)
//   5. askLine            ← TEK soru, hep HOW ile, önceliği ACIYA göre
//
// ⚠ GÖRSEL DİL İCAT EDİLMEZ. RDL tokenleri + mevcut kart grameri kullanılır;
// TME'nin "muhteşem bağ"ı yeni bir dilden değil, **var olan dilin bu doktrine
// uygulanmasından** doğar. Yeni bir tasarım dili doğurmak, RDL'nin tekilliğini
// bozar ve bu deponun kayıtlı kusurudur.
//
// ⚠ TÖREN BÜTÇESİ: bu kart bir ODA öğesi değil, bir KART. `.ceremony` yok,
// `repeatForever` yok, ambient yok (§4.10.D.1 katman yasası).
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct TrueMindCard: View {
    @ObservedObject private var vm = TrueMindViewModel.shared

    var body: some View {
        // Karanlık sistemin yüzeyi olmaz — `available:false` iken HİÇ ÇİZİLMEZ.
        if let h = vm.home, h.available {
            VStack(alignment: .leading, spacing: 14) {
                baslik(h)
                kalanSatiri(h)
                pipSatiri(h)
                borcSatiri(h)          // 0'da kendini gizler
                askSatiri(h)
                tabanSatiri(h)         // HİÇ KAYBOLMAZ
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.colorTabBar.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.brandCyan.opacity(0.18), lineWidth: 1)
                    )
            )
            .onAppear { vm.fetchIfStale() }
        }
    }

    // MARK: - Parçalar

    private func baslik(_ h: TmeHome) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: "TRUE MIND")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1.6)
                .foregroundStyle(Color.brandCyan.opacity(0.75))
            Spacer(minLength: 0)
            // Lig adı sunucudan gelir ve KANONİK addır — çevrilmez.
            Text(verbatim: h.league.name.uppercased())
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(
                    h.league.slipping ? Color.brandAmber : Color.white.opacity(0.55)
                )
        }
    }

    /// Günün işi KALAN olarak — `18 TO GO` / `THE DAY IS OPEN`.
    /// ⚠ Sayı ve metin AYRI `Text`: `NSLocalizedString` bu depoda yasak çağrıdır
    /// (C7 bloklayıcı) ve `String(format:)` onu gerektirirdi.
    @ViewBuilder
    private func kalanSatiri(_ h: TmeHome) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if TrueMind.showsCount(h.today.remaining) {
                Text(verbatim: "\(h.today.remaining)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("tme.day.toGo")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.55))
            } else {
                Text("tme.day.open")
                    .font(.system(size: 15, weight: .semibold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    /// Oturuş pip'leri — hedef 0 değilse HER ZAMAN görünür (H1 kapısı).
    @ViewBuilder
    private func pipSatiri(_ h: TmeHome) -> some View {
        if h.state.sessionTarget > 0 {
            Text(verbatim: TrueMind.sittingPips(
                reached: h.today.sittingsReached,
                target: h.state.sessionTarget
            ))
            .font(.system(size: 13, weight: .medium, design: .monospaced))
            .tracking(2)
            .foregroundStyle(Color.brandCyan.opacity(0.8))
        }
    }

    /// 🔴 BORÇ — 0'da SATIRIN KENDİSİ ÇİZİLMEZ (F8). `floor1` BURAYA UYGULANMAZ:
    /// borç bir SAYIMDIR, duruş değil; 1'e yuvarlanırsa olmayan bir borç doğar.
    @ViewBuilder
    private func borcSatiri(_ h: TmeHome) -> some View {
        if TrueMind.showsCount(h.debt.amount) {
            HStack(spacing: 6) {
                Text(verbatim: "DEBT")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.4))
                Text(verbatim: "\(h.debt.amount)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(accent(h.debt.tier))
            }
        }
    }

    /// TEK soru satırı — sunucu üretir, istemci seçmez.
    private func askSatiri(_ h: TmeHome) -> some View {
        Text(verbatim: h.askLine)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .tracking(0.8)
            .foregroundStyle(Color.brandCyan)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Sabit taban satırı — HİÇ KAYBOLMAZ (§7).
    private func tabanSatiri(_ h: TmeHome) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(verbatim: "WILL")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.35))
                // 🔴 DURUŞ sayısı — TEK GEÇİTTEN geçer.
                Text(verbatim: TrueMind.floor1(h.state.willDays))
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.6))
            }
            Text("tme.base.line")
                .font(.system(size: 8, weight: .regular, design: .monospaced))
                .foregroundStyle(.white.opacity(0.3))
        }
    }

    private func accent(_ tier: String) -> Color {
        switch TrueMind.debtAccent(tier) {
        case "brandRed":   return .brandRed
        case "brandAmber": return .brandAmber
        default:           return .brandCyan
        }
    }
}
