//
//  GamesHubView.swift
//  CryptoHighway
//
//  Faz A — GAME MODULES vitrini. Üç modül kartı: aktif olan canlı
//  (DŌJŌ), olmayanlar "IN FORGING" sessiz placeholder — tarih vaadi
//  YOK, sahte yakında-baskısı YOK (guardrail). RDL vitrin dili
//  (IdentityLinesRail kalıbı: koyu kart + accent hairline + mono eyebrow).
//

import SwiftUI

struct GamesHubView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var arenaVM = FightArenaViewModel.shared
    /// 19.7 · Clash/Rift kartları sunucu bayrağına bağlı — bayrak yenilenince yeniden çizilsin.
    @ObservedObject private var remoteFlags = RemoteConfigManager.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(14)) {
                        // Vitrin girişi — modüllerin tek cümlelik felsefesi.
                        VStack(spacing: normalizeHeight(4)) {
                            Text(AppLocale.t("games.hub.title"))
                                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                                .foregroundStyle(.colorTextDark.opacity(0.55))
                                .tracking(2.4)
                            Text(AppLocale.t("games.hub.subtitle"))
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextMutedDark2)
                        }
                        .padding(.top, normalizeHeight(18))
                        .padding(.bottom, normalizeHeight(6))

                        if arenaVM.isAvailable {
                            dojoCard
                        }

                        // 🔴 CLASH BU LİSTEDE YOKTU — ve ölçüm karesi gösterdi
                        // (`karne/probe/gameshub.png`, 2026-08-28). Ekranın adı
                        // "OYUN MODÜLLERİ"; Clash bir oyun modülü ve tek girişi
                        // yan menüdeydi. Oyun arayan oyuncu buraya gelir ve
                        // olmayan bir şeyi aramaya devam eder.
                        if FeatureGate.clashSurfaceEnabled {
                            clashCard
                        }

                        forgingCard(
                            title: "MERGEFALL",
                            subtitle: AppLocale.t("games.mergefall.subtitle"),
                            icon: "square.stack.3d.down.forward"
                        )
                        // 🔴 MINERIFT ARTIK "DÖVÜLÜYOR" DEĞİL — mod tamamlandı
                        // (sunucu + bu istemci). Ama bayrak kapalıyken kart
                        // ESKİ hâlinde kalır: *açılmamış sistem yüzey olamaz*,
                        // ve "dövülüyor" o hâlin DÜRÜST cümlesidir.
                        if FeatureGate.riftSurfaceEnabled {
                            riftCard
                        } else {
                            forgingCard(
                                title: "MINERIFT",
                                subtitle: AppLocale.t("games.minerift.subtitle"),
                                icon: "diamond"
                            )
                        }

                        Spacer().frame(height: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
            }
        }
        .navigationTitle("Game Modules")
        .navigationBarTitleDisplayMode(.inline)
        .pageTitle(AppLocale.t("page.games"))
        .onAppear { arenaVM.fetchIfStale() }
    }

    // MARK: - DŌJŌ (canlı modül)

    /// MINERIFT kartı — `dojoCard`/`clashCard` grameri AYNEN.
    private var riftCard: some View {
        Button {
            hapticFeedback()
            router.pushRift()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                HStack {
                    Text(AppLocale.t("games.hub.rift"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .tracking(2)
                    Spacer()
                    BrandChip("LIVE", accent: Color.brandCyan)
                }
                Text("MINERIFT")
                    .font(.system(size: normalize(32), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .tracking(4)
                Text(AppLocale.t("rift.subtitle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Spacer()
                    Text("ENTER")
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(Color.brandCyan)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalizeWidth(14))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.colorSurfaceDark))
            .overlay(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .stroke(Color.brandCyan.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    /// CLASH kartı — `dojoCard`ın grameri AYNEN; yeni bir kart dili icat
    /// edilmedi (RDL: *"tek yerden ayarlanamayan arayüz tek yerden
    /// iyileştirilemez"*).
    private var clashCard: some View {
        Button {
            hapticFeedback()
            router.pushClashLobby()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                HStack {
                    Text(AppLocale.t("games.hub.clash"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .tracking(2)
                    Spacer()
                    BrandChip("LIVE", accent: Color.brandCyan)
                }
                Text("CLASH")
                    .font(.system(size: normalize(32), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .tracking(4)
                Text(AppLocale.t("clash.lobby.subtitle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    Spacer()
                    Text("ENTER")
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(Color.brandCyan)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalizeWidth(14))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .fill(Color.colorSurfaceDark)
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalizeWidth(12))
                    .stroke(Color.brandCyan.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    private var dojoCard: some View {
        Button {
            hapticFeedback()
            router.pushFightArenaGate()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                HStack {
                    Text(AppLocale.t("games.hub.fightArena"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .tracking(2)
                    Spacer()
                    BrandChip("LIVE", accent: Color.brandCyan)
                }

                Text("DŌJŌ")
                    .font(.system(size: normalize(32), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .tracking(4)

                Text(AppLocale.t("gamesHub.sub"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: normalizeWidth(8)) {
                    if let daily = arenaVM.home?.daily {
                        // ZERO LAW (Doktrin 2. Kural) — "TODAY 0/3" yerine
                        // durumun kendisi: hepsi açık. Sayı uydurulmaz,
                        // yalnız sıfır glifi kalkar.
                        let used = min(daily.fullSlotsUsed, daily.fullSlots)
                        Text(used > 0
                             ? String(format: AppLocale.t("games.bouts.used"), "\(used)", "\(daily.fullSlots)")
                             : String(format: AppLocale.t("games.bouts.allOpen"), "\(daily.fullSlots)"))
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                            .tracking(0.8)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Text("ENTER")
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .tracking(1.2)
                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(9), weight: .black))
                    }
                    .foregroundStyle(Color.brandCyan)
                }
            }
            .padding(normalize(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(Color.brandCyan.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - IN FORGING (sessiz placeholder — vaat yok, baskı yok)

    private func forgingCard(title: String, subtitle: String, icon: String) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.25))
                .frame(width: normalize(36), height: normalize(36))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .tracking(2)
                Text(subtitle)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.25))
            }

            Spacer()

            Text(AppLocale.t("games.hub.inForging"))
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.3))
                .tracking(1.2)
        }
        .padding(normalize(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.deepNavy.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(Color.colorTextDark.opacity(0.06), lineWidth: 1)
                )
        )
    }
}
