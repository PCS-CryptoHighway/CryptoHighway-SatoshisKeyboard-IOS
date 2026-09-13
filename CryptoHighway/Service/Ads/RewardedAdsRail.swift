import SwiftUI

/// FAZ-2 rewarded-ads mağaza rayı — opt-in "ücretsiz Gold" kartları
/// (yalnız currency placement'lar: DAILY SPIN / DOUBLE UP). OFFERS rayının
/// (CaravanSection) görsel dilini birebir izler (RDL). Hazır placement yoksa
/// HİÇBİR ŞEY render etmez → SDK bağlı değilken / flag kapalıyken tamamen
/// karanlık (sıfır iz). Baskı dili yok: geri sayım / sahte-kıtlık / sahte
/// değer yok; ödül miktarı sunucudan gelir (istemci sayı vaat etmez).
struct RewardedAdsRail: View {
    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var manager = RewardedAdManager.shared

    /// Ç12 — KUTLAMA BAKİYE DELTASIDIR, "izleme bitti" sinyali DEĞİL.
    ///
    /// 🔴 Eskiden tacı `RewardedAdManager` atıyordu ve `.rewarded` sinyalinde
    /// KOŞULSUZ atıyordu. Ama ödül orada doğmuyor: sunucuda doğuyor ve üç
    /// kapıdan geçiyor (SSV doğrulaması · günlük hak · abone bastırma).
    /// Hakkı dolmuş bir oyuncu reklamı sonuna kadar izleyip TAÇ görüyor,
    /// bakiyesi kıpırdamıyordu — ödülden önce atılan kutlama kanıtlanmış bir
    /// yalandır.
    ///
    /// Tören artık BURADA, çünkü bakiyeyi gören taraf burası. Bekleyen
    /// izlemenin Gold'u ölçülür; GERÇEKTEN artarsa tören atılır.
    @State private var bekleyen: (placement: RewardedPlacement, oncekiGold: Int)?
    /// Zaman aşımı görevi — SSV sunucudan sunucuya gelir ve gecikebilir.
    /// Süre dolarsa SUSULMAZ: dürüst bir satır basılır (sessiz no-op yasak).
    @State private var bekleyenGorev: Task<Void, Never>?

    /// Cüzdandaki Gold — tören kararının TEK ölçüsü.
    private var goldMiktari: Int {
        userVM.userItems.first(where: { $0.itemCode == "GOLD" })?.availableQuantity ?? 0
    }

    var body: some View {
        Group {
            if !manager.readyShopPlacements.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    Text(AppLocale.t("ads.rail.freeGold"))
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(2)
                        .padding(.horizontal, normalizeWidth(16))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: normalizeWidth(10)) {
                            ForEach(manager.readyShopPlacements) { placement in
                                rewardCard(placement)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                    }
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        // BLOKER-0 — `.onAppear` BURADAN KALDIRILDI: bu `Group` placement
        // yokken `EmptyView`a çöküyor ve o modifier hiç ateşlenmiyordu
        // (kendi kendini kilitleyen döngü). Tazeleme artık her zaman görünen
        // ebeveynin yaşam döngüsünde: `CaravanSection.onAppear`.
    }

    private func rewardCard(_ placement: RewardedPlacement) -> some View {
        Button {
            SFXManager.shared.playEnhanced(ActionSound.select)
            AnalyticsManager.shared.track(
                "rewarded_ad_tap",
                props: ["placement": placement.rawValue]
            )
            bekleyeniKur(placement)
            manager.present(placement) { userVM.refreshAfterAction() }
        } label: {
            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: placement.icon)
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(placement.accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(placement.title)
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(placement.accent)
                        .tracking(1)
                    Text(placement.line)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .lineLimit(1)
                }

                // 🔴 FİYAT SÖYLENMİYORDU (indeks:3.8). Kart "FREE GOLD"
                // başlığı, bir hediye ikonu ve "WATCH" çipi gösteriyordu —
                // hiçbir yerde REKLAM demiyordu. Oyuncu dokunuyor ve karşısına
                // video çıkıyordu. Bedel PARA değil DİKKAT, ama yine de bir
                // bedeldir ve söylenmeden alınamaz. "WATCH" tek başına neyi
                // izleyeceğini de söylemiyordu.
                BrandChip(AppLocale.t("ads.rail.watchCta"),
                          accent: placement.accent, size: .regular)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.deepNavy.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(placement.accent.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .onChange(of: goldMiktari) { yeni in
            guard let bekleyen else { return }
            guard yeni > bekleyen.oncekiGold else { return }
            toreniAt(delta: yeni - bekleyen.oncekiGold)
        }
    }

    /// İzleme başlıyor: bakiyeyi mühürle ve dürüstlük saatini kur.
    private func bekleyeniKur(_ placement: RewardedPlacement) {
        bekleyenGorev?.cancel()
        bekleyen = (placement, goldMiktari)
        bekleyenGorev = Task { @MainActor in
            // 12 sn: SSV sunucudan sunucuya gelir; ağ gecikmesi normaldir.
            // Süre dolduğunda TÖREN ATILMAZ ve SUSULMAZ.
            try? await Task.sleep(nanoseconds: 12_000_000_000)
            guard !Task.isCancelled, bekleyen != nil else { return }
            bekleyen = nil
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": AppLocale.t("ads.reward.pending.title"),
                    "message": AppLocale.t("ads.reward.pending.body"),
                    "icon": "clock.arrow.circlepath",
                    "color": Color.brandAmberHex,
                ]
            )
        }
    }

    /// Bakiye GERÇEKTEN arttı — tören şimdi dürüsttür.
    private func toreniAt(delta: Int) {
        bekleyenGorev?.cancel()
        bekleyenGorev = nil
        bekleyen = nil
        // accentHex worn doktrin ya da amber — placement accent'i
        // (dailyWheel = brandGold) KULLANILMAZ (brandGold earned-only).
        let wornHex = IdentitySet(
            rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
        )?.accentHex ?? Color.brandAmberHex
        NotificationCenter.default.post(
            name: .purchaseAscension,
            object: PurchaseAscensionPayload(
                title: AppLocale.t("ads.tribute.title"),
                subtitle: String(format: AppLocale.t("ads.tribute.sub"), delta),
                accentHex: wornHex,
                rank: 0
            )
        )
    }
}
