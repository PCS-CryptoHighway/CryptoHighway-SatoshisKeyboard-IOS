//
//  AchievementsTeaserCard.swift
//  CryptoHighway
//
//  Profile hub teaser for the Achievement system. Shows unlock count,
//  progress bar, and the most recently unlocked badge (if any). Tap →
//  full AchievementsView grid.
//
//  Plan §29 retention loop: visible progress on the player's home tab
//  drives them back to grind for the next unlock. MONEY IN — engaged
//  players upgrade subscriptions.
//

import SwiftUI

struct AchievementsTeaserCard: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @StateObject private var vm = AchievementsViewModel()
    let onTap: () -> Void

    // Worn kimlik hattı accent'i teaser'a sızar (StreakHeroCard P8 dili);
    // hat yoksa brandPurple → kuşanmasız hal birebir korunur. @AppStorage
    // yalnız equip'te yazılır — tap-frekans yükü yok, ek animasyon yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? Color.brandPurple
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: normalizeWidth(12)) {
                // Sci-fi badge slot — purple ring + rosette glyph
                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(46), height: normalize(46))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accent.opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(22),
                            )
                        )
                        .frame(width: normalize(40), height: normalize(40))
                    Image(systemName: latestUnlock?.icon ?? "rosette")
                        .font(.system(size: normalize(20), weight: .semibold))
                        .foregroundStyle(Color(hex: latestUnlock?.category.color ?? Color.brandPurpleHex))
                        .shadow(color: Color(hex: latestUnlock?.category.color ?? Color.brandPurpleHex).opacity(0.5), radius: 4)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(AppLocale.t("chrome.achievements"))
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                        Spacer()
                        // ZERO LAW (Doktrin 2. Kural) — "0 / 42" yerine hedefe
                        // bakan sıkı biçim; sahte ilerleme uydurulmaz.
                        // X311 · G28 aynı rol: kaynaklar okunmadan «— / N».
                        Text(!vm.veriHazir
                             ? "\(ZeroLaw.unknownTight) / \(vm.totalCount)"
                             : vm.totalUnlocked > 0
                             ? "\(vm.totalUnlocked) / \(vm.totalCount)"
                             : ZeroLaw.toTarget(vm.totalCount))
                            .foregroundStyle(accent)
                            .rdlYazi(.bolum)
                            .contentTransition(.numericText())
                    }

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.rdlMetin.opacity(0.06))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [accent, Color.brandBlue],
                                        startPoint: .leading, endPoint: .trailing,
                                    )
                                )
                                .frame(width: max(0, geo.size.width * progress))
                        }
                    }
                    .frame(height: normalize(5))

                    // Latest unlock teaser OR next-up hint
                    if let unlock = latestUnlock {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: normalize(9)))
                                .foregroundStyle(Color(hex: unlock.category.color))
                            Text("Latest: \(unlock.title)")
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlSoluk)
                                .lineLimit(1)
                        }
                    } else if let nextUp = nextLockedAchievement {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.right.circle")
                                .font(.system(size: normalize(9)))
                                .foregroundStyle(Color.rdlSoluk)
                            // ZERO LAW — "· 0/10" yerine hedefe bakan biçim.
                            Text("Next: \(nextUp.title) · \(Self.ilerlemeMetni(nextUp))")
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlSoluk)
                                .lineLimit(1)
                        }
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .semibold))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(accent.accentBorder(), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .onAppear {
            vm.recompute(userVM: userVM, signalVM: signalVM)
            // X311 · G28 aynı rol: okunmamış kaynak istenir (ekranla aynı kural).
            if !userVM.envanterTam { userVM.getUserItems() }
            if userVM.wallet == nil { userVM.getUserWallet() }
        }
        // Denetim fix (build 206) — async veri gelince yeniden hesapla (soğuk
        // açılışta sayaç 0 kalmasın; recompute idempotent).
        .onChange(of: signalVM.signalProgress?.currentStreak ?? -1) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        .onChange(of: userVM.userItems.count) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        // X311 · G28: tüketilen HER girdi (`AchievementsViewModel.girdiImzasi`).
        .onChange(of: AchievementsViewModel.girdiImzasi(userVM: userVM, signalVM: signalVM)) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
    }

    private var progress: Double {
        guard vm.veriHazir, vm.totalCount > 0 else { return 0 }
        return Double(vm.totalUnlocked) / Double(vm.totalCount)
    }

    /// Most recently unlocked achievement (last one in computed list).
    private var latestUnlock: Achievement? {
        vm.achievements.last { $0.unlocked }
    }

    /// İlerleme metni — okunmadıysa "—" (okunamaz rolü), 0'da hedefe bakan
    /// biçim (ZERO LAW "TO 10"), değilse "n/N".
    private static func ilerlemeMetni(_ a: Achievement) -> String {
        guard let p = a.progress else { return ZeroLaw.unknownTight }
        return p > 0 ? "\(formattedQuantity(p, dil: AppLocale.paraDili))/\(formattedQuantity(a.threshold, dil: AppLocale.paraDili))" : ZeroLaw.toTarget(a.threshold)
    }

    /// Closest-to-unlock locked achievement — drives "Next" hint.
    private var nextLockedAchievement: Achievement? {
        vm.achievements
            .filter { !$0.unlocked }
            .max { lhs, rhs in lhs.progressPercentage < rhs.progressPercentage }
    }
}
