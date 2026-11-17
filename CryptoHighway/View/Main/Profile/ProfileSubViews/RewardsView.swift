//
//  RewardsView.swift
//  CryptoHighway
//

import SwiftUI

struct RewardsView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var rewardVM = RewardViewModel()
    // Boş durumun çıkış kapısı SEASON'ın canlı olup olmadığına göre dallanır
    // (bkz. `sezonCanli`). Singleton + 30sn bayatlık penceresi: ekran başına
    // yeni bir ağ yükü değil, uygulama genelinde zaten sıcak olan kaynak.
    @ObservedObject private var passVM = HighwayPassViewModel.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandPurple
                    )

                    VStack(spacing: normalizeHeight(16)) {
                        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                        HStack(spacing: 6) {
                            Image(systemName: "gift.fill")
                                .font(.system(size: normalize(13), weight: .bold))
                                .foregroundStyle(Color.brandPurple)
                            Text(AppLocale.t("rewards.title"))
                                .foregroundStyle(Color.brandPurple)
                                .rdlYazi(.bolum)
                        }
                        .padding(.top, normalizeHeight(12))

                        Text(AppLocale.t("rewards.active"))
                            .font(.inter(normalize(20), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)

                    switch RewardsHali.sec(yukleniyor: rewardVM.isLoading,
                                           hata: rewardVM.errorMessage,
                                           kampanyaSayisi: rewardVM.campaigns.count) {
                    case .yukleniyor:
                        ProgressView()
                            .tint(Color.rdlVurgu)
                            .padding(.top, normalizeHeight(40))
                    case .hata(let error):
                        okunamadi(error)
                    case .bos:
                        emptyState
                    case .liste:
                        campaignsList
                        if let error = rewardVM.errorMessage {
                            Text(error)
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(Color.rdlZararCH)
                                .padding(.horizontal, normalizeWidth(16))
                        }
                    }

                        Spacer()
                            .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            rewardVM.fetchCampaigns()
            // Kampanya listesi boş çıkarsa `emptyState` SEASON'ın canlı olup
            // olmadığını bilmek zorunda: bilmeden basılan buton oyuncuyu boş
            // ekrandan BAŞKA bir boş ekrana gönderir (emsal kusur:
            // LiveEventCalendarView `noRunningEventBlock`, 2026-08-22).
            passVM.fetchIfStale()
        }
        .pageTitle(AppLocale.t("page.rewards"))
    }

    // MARK: - Okunamadı

    /// Okuma düştü, liste yok: sebep + yeniden dene (`MyOrdersView` kalıbı).
    /// Boş durumun "kampanya yok" iddiası burada ÇİZİLMEZ — bilmiyoruz.
    private func okunamadi(_ error: String) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            Text(error)
                .font(.interOlcekli(normalize(14), relativeTo: .body, weight: .regular))
                .foregroundStyle(Color.rdlZararCH)
                .multilineTextAlignment(.center)
            Button(AppLocale.t("common.retry")) { rewardVM.fetchCampaigns() }
                .buttonStyle(ScaleButtonStyle())
                .font(.interOlcekli(normalize(14), relativeTo: .body, weight: .medium))
                .foregroundStyle(Color.rdlKazancCH)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(40))
    }

    // MARK: - Empty State

    /// Highway Pass (SEASON fazı) ŞU AN gerçekten açık mı.
    ///
    /// Kapının nereye gideceği bu bayrakla belirlenir. SideMenuView aynı
    /// gerçeği zaten uyguluyor: `seasonVM.available` false iken Highway-Pass
    /// SATIRI HİÇ ÇİZİLMİYOR ("çift karanlık"). Kapalı bir fazın yüzeyine
    /// yönlendirmek, o disiplini boş durumdan delmek olurdu.
    private var sezonCanli: Bool { passVM.available }

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "gift")
                .font(.system(size: normalize(40)))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text(AppLocale.t("rewards.empty.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("rewards.empty.body"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            // PK-gorsel-11 (2026-08-22) — KUSUR: bu boş durum ÇIKIŞSIZDI.
            // Glif + başlık + sebep vardı, kapı yoktu: oyuncu "kampanya yok"
            // deyip geri dönüyordu. Depoda şablonun dört emsali vardı
            // (Inventory · Wallet · CreateStoreItem · Forge) — eksik olan
            // bilgi değil, bu yüzeye uygulanmasıydı. Buton grameri
            // `Inventory.inventoryEmptyState`ten kopyalandı; yeni tasarım
            // icat edilmedi. brandGold KULLANILMAZ (yalnız KAZANILANA
            // ayrılmış aksan).
            //
            // 🔴 KAPI KOŞULLU. Kalemin tarifi koşulsuz `pushHighwayPass()`
            // diyordu; aynı biçim LiveEventCalendarView'da BİR KUSUR olarak
            // kapatılmıştı (boş ekran → basınca BAŞKA boş ekran). Kampanya
            // listesi ile SEASON bayrağı birbirinden bağımsız: sezon
            // kapalıyken kapı, her koşulda canlı olan tek yüzeye (LFA)
            // açılır. Metin de o dala göre seçilir — CTA YÖN gösterir,
            // ödülün VARLIĞINI iddia etmez (kampanyayı sunucu doğurur).
            // B · KÖPRÜ — sezon canlıysa Highway Pass, değilse LFA.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                if sezonCanli {
                    router.pushHighwayPass()
                } else {
                    router.pushLFA()
                }
            } label: {
                HStack(spacing: 6) {
                    // Highway Pass'in kanonik glifi "flag.checkered"
                    // (SideMenuView + HighwayPassView); LFA dalında emsal
                    // dört yüzeyin kullandığı "scope".
                    Image(systemName: sezonCanli ? "flag.checkered" : "scope")
                    Text(sezonCanli
                         ? AppLocale.t("rewards.empty.cta")
                         : AppLocale.t("empty.cta.openLFA"))
                        .skTekSatir()
                }
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    Capsule().fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(8))
        }
        .padding(.top, normalizeHeight(40))
    }

    // MARK: - Campaigns List

    private var campaignsList: some View {
        LazyVStack(spacing: normalizeHeight(12)) {
            ForEach(rewardVM.campaigns) { campaign in
                campaignCard(campaign)
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    // MARK: - Campaign Card

    private func campaignCard(_ campaign: RewardCampaign) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Header row — sci-fi icon badge + status pill
            HStack {
                HStack(spacing: normalizeWidth(8)) {
                    ZStack {
                        Circle()
                            .stroke(
                                Color(hex: campaign.isActive ? Color.brandPurpleHex : Color.brandMutedHex).opacity(0.45),
                                lineWidth: 1
                            )
                            .frame(width: normalize(34), height: normalize(34))
                        Image(systemName: campaignIcon(campaign.type))
                            .font(.system(size: normalize(14), weight: .bold))
                            .foregroundStyle(
                                campaign.isActive
                                    ? Color.brandPurple
                                    : Color.rdlMetin.opacity(0.3)
                            )
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocale.t(campaign.isActive ? "rewards.campaign.active" : "rewards.campaign.ended"))
                            .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(
                                campaign.isActive
                                    ? Color.brandPurple
                                    : Color.rdlMetin.opacity(0.4)
                            )
                            .tracking(2)
                        Text(campaign.name)
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                }

                Spacer()
            }

            // Description
            if let description = campaign.description, !description.isEmpty {
                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Info row — mono numerics for sci-fi readout feel
            HStack {
                // ZERO LAW (Doktrin 2. Kural) — "0d" süre çipi basılmaz.
                if let duration = campaign.durationDays, duration > 0 {
                    infoChip(label: AppLocale.t("rewards.info.duration"), value: AppLocale.t("rewards.info.days", duration))
                }

                Spacer()

                infoChip(label: AppLocale.t("rewards.info.reward"), value: campaign.formattedReward)

                if !campaign.participantProgress.isEmpty {
                    Spacer()
                    infoChip(label: AppLocale.t("rewards.info.players"), value: campaign.participantProgress)
                }
            }
            .padding(.top, normalizeHeight(2))
        }
        .padding(normalizeWidth(12))
        .holoFrame(
            accent: campaign.isActive ? .purple : .cyan,
            label: campaign.isActive ? "OP" : nil
        )
    }

    // MARK: - Helpers

    private func infoChip(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)
            Text(value)
                .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                .foregroundStyle(Color.rdlMetin)
        }
    }

    private func campaignIcon(_ type: String) -> String {
        switch type {
        case "NEW_USER_DAILY": return "calendar.badge.clock"
        case "FIRST_N_USERS": return "person.3.fill"
        default: return "gift.fill"
        }
    }
}

#Preview {
    RewardsView()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
