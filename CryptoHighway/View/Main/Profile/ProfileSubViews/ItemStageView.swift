//
//  ItemStageView.swift
//  CryptoHighway
//
//  Vitrin-1 — MLBB skin vitrini × Diablo duruşu: envanter satırına tık artık
//  metin sheet'i değil TAM EKRAN SAHNE açar. Her item bir KARAKTER gibi
//  sergilenir: tier künyesi iner (drop-reveal kadansının yankısı), relic
//  .stage TierFrame'de .display duruşuyla (dövülmüş-metal bevel + oturma
//  gölgesi) kendi zemin ışığında yükselir, kimlik relic'i hattının doktrin
//  satırı + sting'iyle karşılanır, kimlik-dışı relic RelicLore'dan kazınmış
//  cümlesini söyler; altta mono sicil bandı DTO'daki gerçek kaydı İLK KEZ
//  sergiler: OWNED / LEVEL / MASTERY / FORGED / GILDED (dürüst eksiklikle).
//
//  Perf: giriş TEK ATIŞ (spot → relic → bant kademeli); repeatForever yalnız
//  Primal çerçevenin kendi (onDisappear temizlikli) overlay'i. Sahne ışıkları
//  statik RadialGradient. Pixel-art SANATINA dokunulmadı — sahnesi kuruldu.
//

import SwiftUI

struct ItemStageView: View {
    let item: UserItem
    @Environment(\.dismiss) private var dismiss

    // Tek-atış giriş kademeleri (sahne ışığı → relic → sicil bandı).
    @State private var lit = false
    @State private var heroIn = false
    @State private var bandIn = false

    /// Item bir kimlik hattına aitse hattı (sahne aksanı + doktrin + sting).
    private var line: IdentitySet? {
        IdentitySet.allCases.first { $0.codes.contains(item.itemCode) }
    }

    /// Sahne ışığının rengi — kimlik hattı imzası, yoksa tier çerçeve rengi.
    private var accent: Color {
        line?.accent ?? item.tierInfo.tier.frameBorderColor
    }

    var body: some View {
        ZStack {
            Color.colorBackgroundDark.ignoresSafeArea()
            DoctrineAtmosphere()

            // Sahne spotu — üstten tek ışık (statik; girişte bir kez açılır).
            RadialGradient(
                colors: [accent.opacity(0.22), accent.opacity(0.06), .clear],
                center: .top,
                startRadius: 0,
                endRadius: normalizeHeight(460)
            )
            .ignoresSafeArea()
            .opacity(lit ? 1 : 0)
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                header
                Spacer(minLength: normalizeHeight(8))
                stageBlock
                Spacer(minLength: normalizeHeight(12))
                bottomPanel
            }
        }
        .onAppear { enter() }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("RELIC RECORD")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
                .tracking(3)
            Spacer()
            Button {
                hapticFeedback()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: normalize(14), weight: .bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: normalize(34), height: normalize(34))
                    .background(Circle().fill(Color.white.opacity(0.08)))
            }
            .buttonStyle(LFAPressStyle())
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Stage

    private var tierBanner: String {
        let tag = item.tierInfo.stageTag
        return tag.isEmpty ? "◆ STANDARD ◆" : "◆ \(tag) ◆"
    }

    private var stageBlock: some View {
        VStack(spacing: normalizeHeight(14)) {
            // Künye önce iner — drop reveal kadansının sahne yankısı.
            Text(tierBanner)
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(
                    item.tierInfo.tier == .standard
                        ? Color.white.opacity(0.5)
                        : item.tierInfo.tier.nameColor
                )
                .tracking(2.5)
                .opacity(lit ? 1 : 0)
                .offset(y: lit ? 0 : normalizeHeight(-6))

            ZStack {
                // Zemin ışığı — relic kendi ışığında durur (radyal, statik).
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.38), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalizeWidth(95)
                        )
                    )
                    .frame(width: normalizeWidth(190), height: normalizeHeight(46))
                    .offset(y: normalizeHeight(84))
                    .opacity(heroIn ? 1 : 0)
                    .allowsHitTesting(false)

                // Diablo DURUŞU — .display: dövülmüş-metal bevel + zemine
                // oturma gölgesi. Relic havada asılı değil, sahnede DURUR.
                TierFrameView(
                    tier: item.tierInfo.tier,
                    size: .stage,
                    motif: TierFrameMotif.forItemCode(item.itemCode),
                    staging: .display
                ) {
                    ItemIcon(
                        itemCode: item.itemCode,
                        imageUrl: item.imageUrl.isEmpty ? nil : item.imageUrl,
                        tier: item.tierInfo.tier,
                        gilded: item.isGilded
                    )
                    .padding(normalize(10))
                }
                .scaleEffect(heroIn ? 1 : 0.9)
                .opacity(heroIn ? 1 : 0)
            }

            VStack(spacing: normalizeHeight(6)) {
                // Temiz relic adı — tier öneki künyede, burada tekrar yok.
                Text(item.name)
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))

                if let line {
                    Text(line.rawValue.uppercased())
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(line.accent)
                        .tracking(2)
                }

                // Kazınmış kimlik cümlesi — RelicLore (kimlik relic'inde
                // parçanın kendi cümlesi; bilinmeyende dürüst sessizlik).
                if let lore = RelicLore.line(for: item.itemCode) {
                    Text("“\(lore)”")
                        .font(.inter(normalize(11), weight: .medium))
                        .italic()
                        .foregroundStyle((line?.accent ?? Color.white).opacity(0.65))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(30))
                }
            }
            .opacity(heroIn ? 1 : 0)
            .offset(y: heroIn ? 0 : normalizeHeight(8))
        }
    }

    // MARK: - Bottom Panel (mono sicil bandı + inscription)

    private var bottomPanel: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(8)) {
                statCell("OWNED", "×\(item.quantity)")
                statCell("LEVEL", levelLabel)
                if let m = item.masteryCount, m > 0 {
                    statCell("MASTERY", "\(m)")
                }
            }
            HStack(spacing: normalizeWidth(8)) {
                statCell("FORGED", RelicTime.stampLabel(item.createdAt) ?? "—")
                if item.isGilded {
                    // Yaldız KAZANILIR (kullanımla) → brandGold kanon dili.
                    statCell("GILDED ★", RelicTime.stampLabel(item.gildedAt) ?? "EARNED", accent: .brandGold)
                } else {
                    // Dürüst eksiklik — kazanılmamış yaldız brandGold DEĞİL.
                    statCell("GILDED", "NOT YET — EARNED IN USE", accent: Color.white.opacity(0.35))
                }
            }

            if !item.description.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(5)) {
                    Text("INSCRIPTION")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.45))
                        .tracking(2)
                    Text(item.description)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.colorBackgroundDark.opacity(0.4))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .stroke(accent.opacity(0.18), lineWidth: 0.5)
                        )
                )
            }

            Text(item.itemCode)
                .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.25))
                .tracking(1.5)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(24))
        .opacity(bandIn ? 1 : 0)
        .offset(y: bandIn ? 0 : normalizeHeight(10))
    }

    private func statCell(_ label: String, _ value: String, accent: Color? = nil) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(3)) {
            Text(label)
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .foregroundStyle((accent ?? Color.white).opacity(accent == nil ? 0.4 : 0.8))
                .tracking(1.5)
            Text(value)
                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                .foregroundStyle(accent ?? Color.colorTextDark)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(9))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.colorBackgroundDark.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .stroke(Color.white.opacity(0.06), lineWidth: 0.5)
                )
        )
    }

    // MARK: - Derived

    private var levelLabel: String {
        let info = item.tierInfo
        if info.isPrimalAncient { return "MAX" }
        return "+\(info.displayLevel ?? 0)"
    }

    // MARK: - Entrance (tek atış)

    private func enter() {
        guard !lit else { return }
        // Kimlik relic'i kendi sting'iyle karşılanır; diğerleri yakın select.
        if let line {
            SFXManager.shared.playEnhanced(line.sting, haptic: .light)
        } else {
            SFXManager.shared.playEnhanced(.select, haptic: .light)
        }
        withAnimation(.easeOut(duration: 0.35)) { lit = true }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8).delay(0.15)) { heroIn = true }
        withAnimation(.easeOut(duration: 0.4).delay(0.35)) { bandIn = true }
    }
}

#Preview {
    ItemStageView(item: UserItem(
        id: "1", userId: "u", itemId: "i", itemCode: "BUSHIDO_ZANSHIN_BLADE",
        quantity: 2, availableQuantity: 2, level: 1015, consumable: false,
        name: "Zanshin Blade",
        description: "The cut that remains after the cut.",
        imageUrl: "",
        createdAt: "2026-05-12T10:00:00.000Z",
        masteryCount: 12,
        gildedAt: "2026-06-01T10:00:00.000Z"
    ))
}
