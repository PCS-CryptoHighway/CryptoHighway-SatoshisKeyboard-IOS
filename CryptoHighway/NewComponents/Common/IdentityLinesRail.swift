//
//  IdentityLinesRail.swift
//  CryptoHighway
//
//  ANA EKRAN VİTRİNİ (Ryu Etkisi) — üç doktrin hattının ilk-bakış sergisi.
//  Kullanıcı geri bildirimi (2026-07-19): "oyuna girdim, görsel gelişim
//  göremiyorum" — bağ makinesi kurulmuştu ama vitrin alt ekranlardaydı.
//  Bu rail HERKESE görünür: sahip olunanlar sayaçla, olmayanlar EXPLORE
//  hâliyle — ilk ekrandan Merchant'a inen canlı yol (MONEY IN hunisi).
//
//  120Hz: tamamen statik kartlar; animasyon yok. Kendi verisini userVM'den
//  okur (item refetch frekansı — tap-frequency değil).
//

import SwiftUI

struct IdentityLinesRail: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// Takılı doktrin — vitrin section header'ını hat aksanına boyar.
    /// Kuşanılmamışsa nötr (beyaz — mevcut davranışla birebir aynı).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? .white
    }
    /// Terminal'de tap zaten oradadır → scroll hedefi yok; Activity'den
    /// gelişte Terminal tab'ına geçirir.
    var switchesToTerminal: Bool = false

    private func ownedCount(_ set: IdentitySet) -> Int {
        let owned = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        return set.codes.filter { owned.contains($0) }.count
    }

    /// Hattın vitrin (amiral) item'ı — sahip olunan en yüksek seviyeli, yoksa amiral kod.
    private func heroCode(_ set: IdentitySet) -> String {
        let ownedOfLine = userVM.userItems
            .filter { $0.quantity > 0 && set.codes.contains($0.itemCode) }
            .max { $0.level < $1.level }
        return ownedOfLine?.itemCode ?? set.codes[set.codes.count - 1]
    }

    /// P11 — ilk sahip OLUNMAYAN relic (silüet için); dürüst ilerleme
    /// gösterimi: 4/5'te beşincinin gölgesi görünür, sahte kıtlık değil.
    private func nextMissingCode(_ set: IdentitySet) -> String? {
        let owned = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        return set.codes.first { !owned.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(AppLocale.t("identity.rail.title"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(wornAccent.opacity(0.6))
                    .tracking(2)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(10)) {
                    ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                        lineCard(set)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
        }
        .onAppear {
            if userVM.userItems.isEmpty {
                userVM.getUserItems(forceRefresh: false)
            }
        }
    }

    @ViewBuilder
    private func lineCard(_ set: IdentitySet) -> some View {
        let owned = ownedCount(set)
        let complete = owned >= set.codes.count

        Button {
            hapticFeedback()
            // Dalga 7 (ses denetimi) — gezinme katmanı (0.38, fısıltı).
            SFXManager.shared.playEnhanced(ActionSound.select)
            AnalyticsManager.shared.track(
                "identity_rail_tap",
                props: ["line": set.rawValue, "owned": "\(owned)"]
            )
            // 2026-07-19 kullanıcı direktifi — rail tap'i Terminal'de o
            // item'ın pair'ini SEÇER (yalnız tab değiştirmek yetmiyordu).
            // Hedef: hattın vitrin item'ı (sahip olunan en yüksek, yoksa amiral).
            router.pendingPairItemCode = heroCode(set)
            if switchesToTerminal {
                // İŞLEV #1 — kanonik iki-alan deseni: selectedBottomTab tek başına
                // activeTab'ı güncellemez (tabBinding.set programatik değişimde
                // koşmaz) → Terminal push'ları görünmez stack'e giderdi.
                router.selectedBottomTab = .main
                router.activeTab = .main
            }
        } label: {
            HStack(spacing: normalizeWidth(10)) {
                // Ryu Etkisi — 5/5 tamamlama vitrin relic'ini KALICI altına
                // çevirir (CR Star Level): tamamlama ana ekranda görünür bir
                // costly-signal olur. brandGold yıldız = kazanılan dil.
                ItemIcon(itemCode: heroCode(set), imageUrl: nil, size: normalize(40), gilded: complete)

                VStack(alignment: .leading, spacing: 3) {
                    Text(set.rawValue.uppercased())
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .foregroundStyle(set.accent)
                        .tracking(1.5)

                    if complete {
                        // Kazanılan unvan — brandGold kanon.
                        Text(set.title)
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .tracking(0.8)
                            .foregroundStyle(Color.inkOnAccent)
                            .padding(.horizontal, normalizeWidth(5))
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.brandGold))
                    } else if owned > 0 {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(String(format: AppLocale.t("identity.collected"), owned, set.codes.count))
                                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.65))
                                .tracking(0.5)
                            // P11 — eksik relic'in gölgesi (grayscale silüet).
                            if let missing = nextMissingCode(set) {
                                ItemIcon(itemCode: missing, imageUrl: nil, size: normalize(14))
                                    .grayscale(1)
                                    .opacity(0.35)
                            }
                        }
                    } else {
                        Text(AppLocale.t("identity.rail.explore"))
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(set.accent.opacity(0.85))
                            .tracking(1)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(
                        LinearGradient(
                            colors: [set.accent.opacity(0.16), Color.white.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .strokeBorder(set.accent.opacity(complete ? 0.55 : 0.3), lineWidth: 1.2)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
