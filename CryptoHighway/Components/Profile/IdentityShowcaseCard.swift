//
//  IdentityShowcaseCard.swift
//  CryptoHighway
//
//  B5 sergi sahnesi — profil seyircisi "oyuncunun gelecekteki benliği".
//  Sahip olunan kimlik hatları (Bushidō/Tempest) + KAZANILMIŞ mantralar.
//  Kanon ayrımı: kazanılan dil brandGold, satın alınan hat rozetleri nötr
//  (sinyal dürüstlüğü — statü parayla sahtelenemez).
//
//  Self-gating: hiç kimlik item'ı ve kazanılmış mantra yoksa EmptyView
//  (yeni oyuncunun profilinde sıfır gürültü).
//

import SwiftUI

struct IdentityShowcaseCard: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    private var identityItems: [UserItem] {
        userVM.userItems.filter {
            ($0.itemCode.hasPrefix("BUSHIDO_") || $0.itemCode.hasPrefix("TEMPEST_")
                || $0.itemCode.hasPrefix("TETSU_"))
                && $0.quantity > 0
        }
    }

    private var bushidoCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("BUSHIDO_") }.map(\.itemCode)).count
    }
    private var tempestCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("TEMPEST_") }.map(\.itemCode)).count
    }
    private var tetsuCount: Int {
        Set(identityItems.filter { $0.itemCode.hasPrefix("TETSU_") }.map(\.itemCode)).count
    }
    private var earnedMantraCount: Int { MantraVault.earnedTexts().count }

    /// En yüksek seviyeli kimlik item'ı — serginin kahramanı.
    private var heroItem: UserItem? {
        identityItems.max { $0.level < $1.level }
    }

    var body: some View {
        if !identityItems.isEmpty || earnedMantraCount > 0 {
            Button {
                hapticFeedback()
                router.pushInventory()
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    // Kahraman ikon — tier'ıyla (forge merdiveni görünür statü)
                    if let hero = heroItem {
                        TierFrameView(
                            tier: hero.tierInfo.tier,
                            size: .small,
                            motif: TierFrameMotif.forItemCode(hero.itemCode)
                        ) {
                            ItemIcon(
                                itemCode: hero.itemCode,
                                imageUrl: nil,
                                tier: hero.tierInfo.tier,
                                gilded: hero.isGilded
                            )
                        }
                    } else {
                        Image(systemName: "text.quote")
                            .font(.system(size: normalize(22), weight: .black))
                            .foregroundStyle(Color.brandGold)
                            .frame(width: normalize(44), height: normalize(44))
                    }

                    VStack(alignment: .leading, spacing: normalizeHeight(3)) {
                        HStack(spacing: normalizeWidth(6)) {
                            Text("IDENTITY — THE DŌJŌ")
                                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.85))
                                .tracking(1.5)

                            // Kazanılmış unvanlar (set 5/5) — brandGold kanon.
                            ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                                if set.isComplete(in: userVM.userItems) {
                                    Text(set.title)
                                        .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundStyle(Color(hex: "020E14"))
                                        .padding(.horizontal, normalizeWidth(5))
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(Color.brandGold))
                                }
                            }
                        }

                        HStack(spacing: normalizeWidth(10)) {
                            if bushidoCount > 0 {
                                HStack(spacing: 3) {
                                    Circle()
                                        .trim(from: 0.06, to: 0.96)
                                        .stroke(Color(hex: "E8E0CD").opacity(0.8), lineWidth: 1.4)
                                        .rotationEffect(.degrees(-60))
                                        .frame(width: normalize(9), height: normalize(9))
                                    Text("BUSHIDŌ \(bushidoCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color(hex: "E8E0CD").opacity(0.8))
                                }
                            }
                            if tempestCount > 0 {
                                HStack(spacing: 3) {
                                    TempestBoltShape()
                                        .stroke(Color(hex: "35E0FF").opacity(0.85), lineWidth: 1.4)
                                        .frame(width: normalize(7), height: normalize(9))
                                    Text("TEMPEST \(tempestCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color(hex: "35E0FF").opacity(0.85))
                                }
                            }
                            if tetsuCount > 0 {
                                HStack(spacing: 3) {
                                    Circle()
                                        .fill(Color(hex: "E0562B"))
                                        .frame(width: normalize(7), height: normalize(7))
                                    Text("TETSU \(tetsuCount)/5")
                                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color(hex: "E0562B").opacity(0.9))
                                }
                            }
                        }

                        // KAZANILAN dil — brandGold kanon (parayla alınamaz).
                        Text("MANTRAS EARNED \(earnedMantraCount)/\(MantraVault.earnable.count)")
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .tracking(0.8)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(.white.opacity(0.3))
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .fill(Color.white.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(14))
                                .strokeBorder(Color.brandGold.opacity(0.2), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .onAppear {
                if userVM.userItems.isEmpty {
                    userVM.getUserItems(forceRefresh: false)
                }
            }
        }
    }
}
