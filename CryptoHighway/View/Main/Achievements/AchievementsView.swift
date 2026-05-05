//
//  AchievementsView.swift
//  CryptoHighway
//
//  Sci-fi achievement wall — grid of badges (locked/unlocked) computed
//  from existing user state. Reachable from Profile hub + Side-Navigator.
//
//  Plan §29 retention loop: progress visible = dopamine = retention.
//  User explicit ask: "achivements rozets cerceveler".
//

import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @StateObject private var vm = AchievementsViewModel()
    @State private var selectedCategory: AchievementCategory? = nil

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                ScrollView(showsIndicators: false) {
                    ZStack(alignment: .top) {
                        StarfieldBackdrop(
                            starCount: 60,
                            height: normalizeHeight(200),
                            accent: Color(hex: "8B5CF6")
                        )

                        VStack(spacing: normalizeHeight(20)) {
                            heroSection
                            categoryFilters
                            achievementsGrid
                            Spacer().frame(height: normalizeHeight(40))
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                    }
                }
            }
        }
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        .pageTitle("Achievements")
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            ZStack {
                Circle()
                    .stroke(Color(hex: "8B5CF6").opacity(0.4), lineWidth: 1)
                    .frame(width: normalize(110), height: normalize(110))
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "8B5CF6").opacity(0.4), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(45)
                        )
                    )
                    .frame(width: normalize(96), height: normalize(96))
                Image(systemName: "rosette")
                    .font(.system(size: normalize(40), weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "8B5CF6"), Color(hex: "60A5FA")],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .shadow(color: Color(hex: "8B5CF6").opacity(0.6), radius: 8)
            }

            Text("◇  ACHIEVEMENTS  ◇")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(Color(hex: "8B5CF6"))
                .tracking(2.5)

            Text("\(vm.totalUnlocked) / \(vm.totalCount) unlocked")
                .font(.dmSans(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            ProgressView(value: vm.totalCount > 0 ? Double(vm.totalUnlocked) / Double(vm.totalCount) : 0)
                .tint(Color(hex: "8B5CF6"))
                .frame(maxWidth: normalizeWidth(220))
                .padding(.top, normalizeHeight(4))
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Category Filters

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                allChip
                ForEach(AchievementCategory.allCases) { cat in
                    categoryChip(cat)
                }
            }
        }
    }

    private var allChip: some View {
        Button {
            hapticFeedback()
            withAnimation(.easeOut(duration: 0.18)) { selectedCategory = nil }
        } label: {
            let isActive = selectedCategory == nil
            Text("All  ·  \(vm.totalUnlocked)/\(vm.totalCount)")
                .font(.inter(normalize(11), weight: isActive ? .black : .semibold))
                .foregroundStyle(isActive ? .colorBackgroundDark : Color(hex: "8B5CF6"))
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(7))
                .background(
                    Capsule()
                        .fill(isActive ? Color(hex: "8B5CF6") : Color(hex: "8B5CF6").opacity(0.12))
                )
        }
        .buttonStyle(LFAPressStyle())
    }

    private func categoryChip(_ cat: AchievementCategory) -> some View {
        Button {
            hapticFeedback()
            withAnimation(.easeOut(duration: 0.18)) { selectedCategory = cat }
        } label: {
            let isActive = selectedCategory == cat
            HStack(spacing: 6) {
                Image(systemName: cat.icon)
                    .font(.system(size: normalize(11), weight: .semibold))
                Text("\(cat.rawValue)  ·  \(vm.unlockedCount(for: cat))/\(vm.totalCount(for: cat))")
                    .font(.inter(normalize(11), weight: isActive ? .black : .semibold))
            }
            .foregroundStyle(isActive ? .colorBackgroundDark : Color(hex: cat.color))
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(7))
            .background(
                Capsule()
                    .fill(isActive ? Color(hex: cat.color) : Color(hex: cat.color).opacity(0.12))
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Grid

    private var filtered: [Achievement] {
        guard let cat = selectedCategory else { return vm.achievements }
        return vm.achievements.filter { $0.category == cat }
    }

    private var achievementsGrid: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(10)) {
            ForEach(filtered) { ach in
                badgeCard(ach)
            }
        }
    }

    // MARK: - Badge Card

    private func badgeCard(_ ach: Achievement) -> some View {
        let color = ach.unlocked ? Color(hex: ach.category.color) : Color.gray
        let bgOpacity = ach.unlocked ? 0.12 : 0.04
        let strokeOpacity = ach.unlocked ? 0.4 : 0.15

        return VStack(spacing: normalizeHeight(8)) {
            ZStack {
                // Hexagonal-like frame using rotated squares
                if ach.unlocked {
                    Circle()
                        .stroke(color.opacity(0.3), lineWidth: 0.8)
                        .frame(width: normalize(60), height: normalize(60))
                }
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(color.opacity(bgOpacity))
                    .frame(width: normalize(54), height: normalize(54))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .stroke(color.opacity(strokeOpacity), lineWidth: 1)
                    )

                if ach.unlocked {
                    Image(systemName: ach.icon)
                        .font(.system(size: normalize(22), weight: .semibold))
                        .foregroundStyle(color)
                        .shadow(color: color.opacity(0.4), radius: 4)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }
            }
            .frame(height: normalize(70))

            Text(ach.title)
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(ach.unlocked ? .colorTextDark : .colorTextDark.opacity(0.4))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)

            // Progress sub-line
            if ach.unlocked {
                Text("✓ Unlocked")
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    .tracking(1)
            } else {
                Text("\(ach.progress)/\(ach.threshold)")
                    .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(6))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(.colorBlack.opacity(0.25))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(color.opacity(strokeOpacity * 0.6), lineWidth: 0.5)
                )
        )
    }
}
