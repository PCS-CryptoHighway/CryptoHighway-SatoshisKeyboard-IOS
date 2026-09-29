//
//  DailyReturnCalendarGrid.swift
//  CryptoHighway
//
//  FAZ-2 — 28 günlük ödül takvimi (7×4). Saf props-driven; hücreler
//  etkileşimsiz, state'ler server'dan gelir (istemcide takvim mantığı yok).
//  120Hz bütçesi: repeatForever YASAK — tek geçişli spring'ler dışında
//  her şey statik. Milestone hücreleri TierFrameView'le çerçevelenir
//  (7/14 paragon, 21/28 ancient; primalAncient KULLANILMAZ — onun
//  repeatForever AngularGradient'i bütçeyi ihlal eder).
//
//  Kaçırılmış günler için CEZA GÖRSELİ YOK (integrity tonu) — geçmiş,
//  yalnız düşük opaklıkla geride kalır.
//

import SwiftUI

struct DailyReturnCalendarGrid: View {
    let track: [DailyReturnTrackEntry]
    let justClaimedDay: Int?

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 8),
        count: 7
    )

    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(8)) {
            ForEach(track, id: \.day) { entry in
                DayCell(entry: entry, justClaimed: justClaimedDay == entry.day)
            }
        }
    }
}

private struct DayCell: View {
    let entry: DailyReturnTrackEntry
    let justClaimed: Bool

    @State private var appeared = false

    private var isClaimed: Bool { entry.state == "claimed" }
    private var isNext: Bool { entry.state == "next" }

    var body: some View {
        Group {
            if entry.milestone {
                TierFrameView(
                    tier: entry.day <= 14 ? .paragon : .ancient,
                    size: .small
                ) {
                    cellCore
                }
            } else {
                cellCore
            }
        }
        .opacity(isClaimed ? 0.4 : 1.0)
        .scaleEffect(justClaimed ? 1.0 : (appeared ? 1.0 : 0.94))
        .onAppear {
            // Tek geçişli görünüm spring'i — repeatForever değil.
            withAnimation(RDLMotion.honest(RDLMotion.panel)) {
                appeared = true
            }
        }
    }

    private var cellCore: some View {
        VStack(spacing: normalizeHeight(2)) {
            if isClaimed {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: normalize(12), weight: .bold))
                    .foregroundStyle(Color.brandCyan.opacity(0.9))
            } else {
                Text("\(entry.day)")
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.rdlMetin.opacity(isNext ? 1.0 : 0.55))
            }

            if let item = entry.items.first {
                ItemIcon(itemCode: item.itemCode, imageUrl: nil, size: normalize(16))
            } else {
                Text("\(entry.gold)g")
                    .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(isNext ? 1.0 : 0.7))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: normalize(44))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.white.opacity(isNext ? 0.08 : 0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: normalize(8))
                .strokeBorder(
                    isNext ? Color.brandGold : Color.white.opacity(0.08),
                    lineWidth: isNext ? 1.5 : 0.5
                )
        )
        // Bugünün hücresi: statik altın parıltı (animasyonsuz — 120Hz bütçesi).
        .shadow(color: isNext ? Color.brandGold.opacity(0.45) : .clear, radius: 8)
    }
}
