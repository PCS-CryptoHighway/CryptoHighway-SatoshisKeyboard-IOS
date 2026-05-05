//
//  TopNavigatorBar.swift
//  CryptoHighway
//
//  Yeni Top-Navigator (eski HeaderView'in yerine).
//  Live sync indicator + 3 metric (chains/streak/effort) + tap action:
//   • Leaderboard'a push (LFA module pre-selected)
//   • Side-Navigator (sidebar) açılır
//
//  Tasarım: hairline border, monospaced numerics, pulsing live dot.
//  Refresh: 15s timer + WS combo update + pull/onAppear.
//

import SwiftUI

struct TopNavigatorBar: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @Environment(\.openSidebar) var openSidebar

    @State private var lastSyncDate: Date = Date()
    @State private var syncPulse: Bool = false
    @State private var nowTick: Date = Date()

    /// Auto-refresh 15s — drift'i engeller.
    private let refreshTimer = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    /// Time-ago label tick 1s — "synced X ago" canlı kalır.
    private let nowTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Button(action: handleTap) {
            content
        }
        .buttonStyle(LFAPressStyle())
        .onAppear {
            triggerSync()
        }
        .onReceive(refreshTimer) { _ in
            triggerSync()
        }
        .onReceive(nowTimer) { date in
            // Sadece "synced X ago" label re-render — fetch yok.
            nowTick = date
        }
        .onChange(of: lfaStore.rawCombo) { _, _ in
            pulse()
        }
    }

    // MARK: - Content

    private var content: some View {
        let p = signalVM.signalProgress
        let streak = p?.currentStreak ?? 0
        let online = realTimeVM.onlineCount

        return VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            // Plan §59 PASS 4 (2026-04-27) — User feedback: "top-navigatoru
            // tekrar en üste al, bazı sayfalarda cut oluyor, muhteşem görünüm".
            // Page title sol-üst, sayfa-aware. Status bar altında nefes alacak
            // padding (.top 12), font 18pt mono caps (kompakt + brand-aligned).
            if !router.pageTitle.isEmpty {
                Text(router.pageTitle.uppercased())
                    .font(.system(size: normalize(18), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .tracking(2)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                // Live sync header strip — Plan §59: online count başa
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(Color(hex: "2DD4A8"))
                        .frame(width: normalize(6), height: normalize(6))
                        .scaleEffect(syncPulse ? 1.5 : 1.0)
                        .opacity(syncPulse ? 1.0 : 0.7)
                        .animation(.easeOut(duration: 0.18), value: syncPulse)
                    Text("\(online) ONLINE • LIVE • SYNCED \(syncedAgo())")
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.65))
                        .tracking(1)
                        .contentTransition(.numericText())

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }

                // Plan §59 — Metric strip horizontal scrollable. Daha çok
                // metric eklenirse (bestPeakAps, daily challenge progress vs.)
                // kaydırma ile sığar. Snap behavior viewAligned.
                // 2026-05-03 — User direktifi: chains ve effort metric'leri
                // kaldırıldı. Sadece streak ve online metric'leri kaldı —
                // minimalist görsel akış. Horizontal scroll kalkmadı, ileride
                // metric eklenirse kayar.
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        metricCol(label: "streak", value: "\(streak)d")
                        divider
                        metricCol(label: "online", value: "\(online)")
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(10))
            .frame(maxWidth: .infinity, alignment: .leading)
            // Plan §60 PASS 32 — TopNavigator transparency.
            // User: "sayfa isimlerinin altında saydam olmalı". Mevcut dark overlay
            // (0A1128 opacity 0.55) opaque blok yapıyordu; kaldırıldı. UltraThinMaterial
            // blur korunur (frosted glass), border + shadow ayrımı sürer. Scroll
            // content metric strip'in arkasından yarı saydam akar (iOS Music app stili).
            .background(
                RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                            .strokeBorder(Color(hex: "2DD4A8").opacity(0.12), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
            )
            .padding(.horizontal, normalizeWidth(12))
        }
        .padding(.bottom, normalizeHeight(6))
    }

    private func metricCol(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label.uppercased())
                .font(.system(size: normalize(8), weight: .semibold, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .tracking(1)
            Text(value)
                .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var divider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.1))
            .frame(width: 0.5, height: normalize(20))
    }

    // MARK: - Tap action

    private func handleTap() {
        SFXManager.shared.haptic(.light)
        // İki aksiyon eş zamanlı: leaderboard push (arka planda, sessiz) +
        // sidebar açılır. Loading overlay (ReaderLoadingView) sidebar'ın
        // ÜZERINE binip stuck görünüyordu (zIndex 1000 vs sidebar in-stack)
        // — overlay'i suppress et. Sidebar'ın slide-in animasyonu zaten
        // user feedback'i; kullanıcı sidebar'ı kapatınca leaderboard'a
        // düşer, başka loading shimmer'a gerek yok.
        router.pushLeaderBoard(context: .lfa)
        router.dismissNavLoading()
        openSidebar()
    }

    // MARK: - Sync helpers

    private func triggerSync() {
        signalVM.fetchSignalProgress()
        lastSyncDate = Date()
        pulse()
    }

    private func pulse() {
        withAnimation(.easeOut(duration: 0.18)) { syncPulse = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeIn(duration: 0.4)) { syncPulse = false }
        }
    }

    private func syncedAgo() -> String {
        let secs = Int(nowTick.timeIntervalSince(lastSyncDate))
        if secs < 5 { return "just now" }
        if secs < 60 { return "\(secs)s ago" }
        let mins = secs / 60
        if mins < 60 { return "\(mins)m ago" }
        let hours = mins / 60
        return "\(hours)h ago"
    }
}
