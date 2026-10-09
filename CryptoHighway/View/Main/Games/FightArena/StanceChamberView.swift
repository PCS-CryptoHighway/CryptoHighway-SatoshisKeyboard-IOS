//
//  StanceChamberView.swift
//  CryptoHighway
//
//  Faz A (DŌJŌ) — Stance Chamber: tam ekran duruş vitrini (MLBB
//  skin-preview damarı; Paquito×Ryu anı). Kilit SAHİPLİKTEN: hattın
//  item'ı duruşu açar — satın alma yolu YOK, fiyat YOK. Kilitli duruş
//  aşağılamaz: hangi sahiplikle açılacağını sessizce söyler.
//  Duruş SALT KOZMETİK (compliance — skor etkisi sıfır).
//

import SwiftUI

struct StanceChamberView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @AppStorage(FightStance.storageKey) private var stanceRaw: String = FightStance.ronin.rawValue
    @State private var focused: FightStance = .ronin

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // Odaklı duruşun aksanı sahneyi yıkar (tek cross-fade, statik).
            RadialGradient(
                colors: [focused.accent.opacity(0.09), .clear],
                center: .center,
                startRadius: 0,
                endRadius: normalizeHeight(420)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(RDLMotion.honest(RDLMotion.arrive), value: focused)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                Spacer()

                // Sahne — büyük glif + unvan + doktrin.
                VStack(spacing: normalizeHeight(12)) {
                    FighterGlyph(accent: focused.accent)
                        .frame(width: normalize(96), height: normalize(150))
                        .shadow(color: focused.accent.opacity(0.35), radius: 24)

                    VStack(spacing: normalizeHeight(6)) {
                        HStack(spacing: normalizeWidth(8)) {
                            Text(focused.title)
                                .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                                .foregroundStyle(focused.accent)
                                .tracking(3)
                            if focused.isMaster(items: userVM.userItems), let line = focused.identityLine {
                                // altın yalnız kanıtla (tur 14); Gold'la alınan 5/5 hat aksanında
                                BrandChip(line.title, accent: line.isProven(in: userVM.userItems) ? Color.brandGold : line.accent,
                                          size: .regular)
                            }
                        }

                        Text(focused.styleSignature)
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.satir)

                        Text(focused.doctrine)
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(40))
                            .padding(.top, normalizeHeight(2))
                    }

                    stanceAction
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: focused)

                Spacer()

                // Duruş rayı — dört kart.
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(FightStance.allCases) { stance in
                        stanceThumb(stance)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(32))
            }
        }
        .navigationTitle(AppLocale.t("page.stanceChamber"))
        .navigationBarTitleDisplayMode(.inline)
        .pageTitle(AppLocale.t("page.stanceChamber"))
        .onAppear {
            focused = FightStance(rawValue: stanceRaw) ?? .ronin
        }
    }

    // MARK: - Eylem (kuşan / sahiplik bilgisi)

    @ViewBuilder
    private var stanceAction: some View {
        let unlocked = focused.isUnlocked(items: userVM.userItems)
        let equipped = stanceRaw == focused.rawValue

        if equipped {
            BrandChip(AppLocale.t("fight.stance.equipped"), accent: focused.accent, size: .regular)
                .padding(.top, normalizeHeight(6))
        } else if unlocked {
            Button {
                stanceRaw = focused.rawValue
                // Kuşanma sting'i — hattın kendi sesi (yeni yüzey sözleşmesi).
                if let line = focused.identityLine {
                    SFXManager.shared.playEnhanced(line.sting, haptic: .successPop)
                } else {
                    SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                }
                AnalyticsManager.shared.track(
                    "fightarena_stance_equipped",
                    props: ["stance": focused.rawValue]
                )
            } label: {
                Text(AppLocale.t("fight.stance.take"))
                    .rdlYazi(.bolum)
                    .foregroundStyle(Color.inkOnGold)
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().fill(focused.accent))
                    .skTekSatir()
            }
            .buttonStyle(PrimaryCTAStyle())
            .padding(.top, normalizeHeight(6))
        } else if let line = focused.identityLine {
            // Kilit sahiplikten — satış dili YOK, yol tarifi VAR.
            VStack(spacing: 2) {
                Text(String(format: AppLocale.t("identity.opensWith"), line.rawValue))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)
                Text(AppLocale.plural("identity.piecesHeld", focused.ownedCount(items: userVM.userItems), line.codes.count))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(48))
            }
            .padding(.top, normalizeHeight(6))
        }
    }

    // MARK: - Ray kartı

    private func stanceThumb(_ stance: FightStance) -> some View {
        let unlocked = stance.isUnlocked(items: userVM.userItems)
        let isFocused = focused == stance

        return Button {
            hapticFeedback()
            focused = stance
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                FighterGlyph(accent: unlocked ? stance.accent : Color.rdlMetin.opacity(0.2))
                    .frame(width: normalize(26), height: normalize(40))
                    .opacity(unlocked ? 1 : 0.55)

                Text(stance.title)
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(
                        isFocused ? stance.accent : Color.rdlMetin.opacity(unlocked ? 0.55 : 0.3)
                    )
                    .tracking(1)

                if !unlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: normalize(7), weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlKart.opacity(isFocused ? 1 : 0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(
                                isFocused ? stance.accent.opacity(0.5) : Color.rdlMetin.opacity(0.06),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
    }
}
