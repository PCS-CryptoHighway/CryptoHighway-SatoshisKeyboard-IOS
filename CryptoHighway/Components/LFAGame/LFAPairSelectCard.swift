//
//  LFAPairSelectCard.swift
//  CryptoHighway
//
//  LFA mode select kartı — Pro/CryptoView'daki `ProCoinCard` ve Terminal/
//  NewTerminalView'daki `TerminalMerchantsCard` ile birebir aynı pozisyon
//  (HeaderView'ın hemen altı, ScrollView dışı sticky) ve görsel dilde.
//
//  LFAPlayView'da HeaderView altına yerleştirilir; tap → LFAModeSelectSheet
//  açılır, kullanıcı LFA ile ilgili sayfalardan birini seçer:
//    • Core      → bu sayfa (gameplay tap chains)
//    • Laser     → router.pushLFALaser()  (passive yield)
//    • Equipment → router.pushLFA()       (loadout & stats — LFAGame)
//
//  Layout: ProCoinCard pattern (12pt all-side padding, 12pt full corner
//  radius, .colorBlack.opacity(0.2) fill). Brand teal #2DD4A8 accent —
//  LFA ortak rengi (BTC orange / ETH blue / SOL purple gibi mode-spesifik
//  renk YOK; LFA tek brand).
//

import SwiftUI

// MARK: - LFAMode

enum LFAMode: String, CaseIterable, Identifiable {
    case core
    case hub
    case laser
    case equipment
    case rank
    case information

    var id: String { rawValue }

    var title: String {
        switch self {
        case .core:        return "LFA Core"
        case .hub:         return "LFA Hub"
        case .laser:       return "LFA Laser"
        case .equipment:   return "LFA Equipment"
        case .rank:        return "LFA Rank"
        case .information: return "LFA Information"
        }
    }

    var subtitle: String {
        // ADIM-6: altyazılar anahtarlı (EN+TR lock-step). Hub yeni metin
        // (denetçi hükmü: "Your unbroken days."); Laser dürüst getiri dili
        // (E-16 nedensellik sökümüyle hizalı — Masters iması yok).
        switch self {
        case .core:        return AppLocale.t("lfa.mode.sub.core")
        case .hub:         return AppLocale.t("lfa.mode.sub.hub")
        case .laser:       return AppLocale.t("lfa.mode.sub.laser")
        case .equipment:   return AppLocale.t("lfa.mode.sub.equipment")
        case .rank:        return AppLocale.t("lfa.mode.sub.rank")
        case .information: return AppLocale.t("lfa.mode.sub.information")
        }
    }

    var systemIcon: String {
        switch self {
        case .core:        return "scope"
        case .hub:         return "rectangle.grid.2x2.fill"
        case .laser:       return "bolt.fill"
        case .equipment:   return "wrench.adjustable.fill"
        case .rank:        return "trophy.fill"
        case .information: return "questionmark.circle.fill"
        }
    }
}

// MARK: - LFAPairSelectCard

struct LFAPairSelectCard: View {
    let mode: LFAMode
    var action: () -> Void = {}

    private let accent = Color.brandCyan

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: mode.systemIcon)
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(accent)
                    .frame(
                        width: normalizeWidth(32),
                        height: normalizeWidth(32)
                    )
                    .background(
                        Circle()
                            .fill(accent.opacity(0.15))
                            .frame(
                                width: normalizeWidth(32),
                                height: normalizeWidth(32)
                            )
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 0) {
                        Text(mode.title)
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    Text(mode.subtitle)
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)
                        .lineLimit(1)
                }

                Spacer()
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(.colorBlack.opacity(0.2))
            )
        }
        .buttonStyle(LFAPressStyle())
    }
}

// MARK: - View+authenticCard
//
// 2026-05-04 — Terminal master pattern parite. Tüm LFA-ilişkili sayfaların
// content kartları bu modifier ile sarılır → Pro/Terminal/LFA Core ile
// birebir aynı görsel dil (12pt full corner + .colorBlack.opacity(0.2) bg
// + 12pt all-side padding). Tek kaynak — her sayfa custom background
// yazmak yerine `.authenticCard()` çağırır.
extension View {
    func authenticCard() -> some View {
        self
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(.colorBlack.opacity(0.2))
            )
    }
}

// MARK: - LFAModeRouter
//
// 6 LFA mode'unun route helper'ı. Her sayfa kendi `currentMode`'unu bilir;
// bu helper sheet'ten gelen mode seçimine göre router'a doğru push'u atar.
// Tekrar kodu tek yerde toplar (her sayfa kendi switch'ini yazmaz).
enum LFAModeRouter {
    @MainActor
    static func go(
        to mode: LFAMode,
        router: MainFlowRouter,
        currentMode: LFAMode
    ) {
        // Aynı sayfadayız — sheet kapanır, navigate yok.
        guard mode != currentMode else { return }
        switch mode {
        case .core:        router.pushLFAPlay()
        case .hub:         router.pushStreakHub()
        case .laser:       router.pushLFALaser()
        case .equipment:   router.pushLFACoreSettings()
        case .rank:        router.pushLeaderBoard(context: .lfa)
        case .information: router.pushTutorials()
        }
    }
}

// MARK: - LFAModeStickyHeader
//
// LFA-ilişkili tüm sayfalarda (Core / Hub / Laser / Equipment / Rank /
// Information) HeaderView'ın hemen altına yerleştirilen sticky kart +
// mode select sheet wrapper. Pro/Terminal'deki ProCoinCard /
// TerminalMerchantsCard pattern'iyle birebir aynı pozisyon ve görsel dil.
//
// Kullanım (her sayfada HeaderView'dan sonra):
//   LFAModeStickyHeader(currentMode: .laser)
//
struct LFAModeStickyHeader: View {
    let currentMode: LFAMode
    @State private var showModeSheet = false
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        LFAPairSelectCard(mode: currentMode) {
            hapticFeedback()
            showModeSheet = true
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
        .sheet(isPresented: $showModeSheet) {
            LFAModeSelectSheet(currentMode: .constant(currentMode)) { mode in
                LFAModeRouter.go(to: mode, router: router, currentMode: currentMode)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
    }
}

// MARK: - LFAModeSelectSheet

struct LFAModeSelectSheet: View {
    @Binding var currentMode: LFAMode
    let onSelect: @MainActor (LFAMode) -> Void
    @Environment(\.dismiss) private var dismiss

    private let accent = Color.brandCyan

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppLocale.t("lfa.pair.selectMode"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
            .padding(.bottom, normalizeHeight(12))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(lfaModeGroups, id: \.0) { groupKey, groupModes in
                    // E-14 — karar yükü: 6 düz satır iki görsel kümeye ayrıldı.
                    // Denetim kalemi 3 küme önermişti (PLAY/PREPARE/MEASURE);
                    // skill hükmü 2 küme (OYNA/YÖNET) — daha geç ve onaylı
                    // karar kazanır.
                    Text(AppLocale.t(groupKey))
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextMutedDark)
                        .tracking(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, normalizeHeight(4))
                ForEach(groupModes) { mode in
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        currentMode = mode
                        onSelect(mode)
                        dismiss()
                    } label: {
                        HStack(spacing: normalizeWidth(12)) {
                            Image(systemName: mode.systemIcon)
                                .font(.system(size: normalize(16), weight: .semibold))
                                .foregroundStyle(accent)
                                .frame(
                                    width: normalizeWidth(32),
                                    height: normalizeWidth(32)
                                )
                                .background(
                                    Circle()
                                        .fill(accent.opacity(0.15))
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(mode.title)
                                    .font(.inter(normalize(15), weight: .bold))
                                    .foregroundStyle(currentMode == mode ? accent : .colorTextDark)

                                Text(mode.subtitle)
                                    .font(.inter(normalize(12), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark)
                            }

                            Spacer()

                            if currentMode == mode {
                                Image(systemName: "checkmark")
                                    .font(.system(size: normalize(14), weight: .semibold))
                                    .foregroundStyle(accent)
                            }
                        }
                        .padding(normalizeWidth(14))
                        // Aktif seçim aksan kenarlığı + başlık tint — tam ekran
                        // detent'te 0.4/0.2 fill farkı okunmuyordu (RDL kart aksanı).
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(.colorBlack.opacity(currentMode == mode ? 0.4 : 0.2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .strokeBorder(accent.opacity(currentMode == mode ? 0.4 : 0), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(LFAPressStyle())
                }
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            Spacer()
        }
    }
}


/// E-14 kume tanimi — rotalar AYNEN, yalniz gruplama.
private let lfaModeGroups: [(String, [LFAMode])] = [
    ("lfa.mode.group.play", [.core, .laser]),
    ("lfa.mode.group.manage", [.hub, .equipment, .rank, .information]),
]
