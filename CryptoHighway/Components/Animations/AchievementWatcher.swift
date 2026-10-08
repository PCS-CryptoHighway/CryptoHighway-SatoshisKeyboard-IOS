//
//  AchievementWatcher.swift
//  CryptoHighway
//
//  Invisible leaf — observes UserViewModel + SignalViewModel state and
//  triggers AchievementsViewModel.recompute, which detects newly
//  unlocked milestones and posts `.achievementUnlocked` notifications.
//
//  Mounted in MainTabView so unlocks fire globally (e.g., after a
//  successful forge, after streak +1, after wallet update).
//
//  PERF: signalVM.signalProgress.currentChainCount can update 20+
//  times per second during LFA gameplay (WS lfa:state_update bursts).
//  Recomputing 22 achievements that often was contributing to UI
//  freeze. Debounced via simple "minimum interval since last
//  recompute" gate (1 second window — milestone unlocks aren't
//  time-sensitive on the sub-second axis).
//

import SwiftUI

struct AchievementWatcher: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @StateObject private var achievementsVM = AchievementsViewModel()

    /// Last recompute timestamp — debounce gate.
    @State private var lastRecomputeAt: Date = .distantPast
    private let minIntervalSec: TimeInterval = 1.0

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            // Recompute on key state changes — wallet balance, item
            // inventory, streak progress. Each is a @Published so
            // changes drive re-render of THIS leaf only. Debounced so
            // burst updates don't choke the main thread.
            .onChange(of: userVM.wallet?.p1xBalance ?? "") { _, _ in
                debouncedRecompute()
            }
            .onChange(of: userVM.userItems.count) { _, _ in
                debouncedRecompute()
            }
            .onChange(of: signalVM.signalProgress?.currentStreak ?? 0) { _, _ in
                debouncedRecompute()
            }
            // Existing global event after any game action (forge,
            // execute, sell, etc.) — broad catch.
            .onReceive(NotificationCenter.default.publisher(for: .gameActionPerformed)) { _ in
                debouncedRecompute()
            }
            .onAppear {
                debouncedRecompute()
            }
            // Taban kapısı (`AchievementVeriKapisi`) üç kaynağın SONUNCUSU
            // gelince açılır. O kaynak yukarıdaki tetiklerden birini
            // değiştirmeyebilir (boş envanter: sayı 0→0) ya da 1 sn kapısına
            // takılabilir; açılış anı kaçarsa taban ilk GERÇEK kazanımda
            // kurulur ve o kazanım sessizce mühürlenir. Kenar kapısız koşar.
            .onChange(of: veriHazir) { _, hazir in
                guard hazir else { return }
                lastRecomputeAt = Date()
                achievementsVM.recompute(userVM: userVM, signalVM: signalVM)
            }
    }

    private var veriHazir: Bool {
        AchievementVeriKapisi.hazir(
            ilerleme: signalVM.signalProgress != nil,
            envanter: userVM.envanterTam,
            cuzdan: userVM.wallet != nil
        )
    }

    private func debouncedRecompute() {
        let now = Date()
        guard now.timeIntervalSince(lastRecomputeAt) >= minIntervalSec else { return }
        lastRecomputeAt = now
        achievementsVM.recompute(userVM: userVM, signalVM: signalVM)
    }
}
