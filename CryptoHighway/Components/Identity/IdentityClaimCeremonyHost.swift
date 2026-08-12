//
//  IdentityClaimCeremonyHost.swift
//  CryptoHighway
//
//  MİSAFİR S8 — isim töreni sunum kararı. FounderPeakCardHost DNA'sı:
//  yüksek-frekans store OBSERVE ETMEZ; gate'ler deneme ANINDA imperatif.
//
//  B8: AchievementCTA'ya CASE EKLENMEZ (MainTabView'de default'suz İKİ
//  switch var — yeni case derlemeyi kırar). Sinyal NotificationCenter'la
//  taşınır (.identityClaimCandidate — .identityRevealCandidate'in eşleniği;
//  o KOZMETİK hat tanıtımıdır, bu İSİM hakkıdır, karıştırılmaz).
//
//  R8: Omegatsu tanığı BullMQ ile ASENKRON yazılır — ilk GET eligible:false
//  dönebilir; retry bütçesi (15 × 2sn) tanığın oturmasını tolere eder.
//
//  Hak SUNUCUDA (identityNamedAt): AppStorage tek-atım bayrağı YOK —
//  misafir→bağlama→yeni cihaz yolunda hak kaybolmaz/çift doğmaz. Cihazda
//  yalnız oturum-içi debounce var (nag önleme, hak kaynağı değil).
//

import SwiftUI

extension Notification.Name {
    /// Tören adayı: ilk Omegatsu ilanı kapandı YA DA ilk manuel kapanış
    /// kutlaması bitti. Sunum kararının tamamı bu host'ta — kaynaklar
    /// yalnız sinyal verir.
    static let identityClaimCandidate = Notification.Name("identityClaimCandidate")
}

struct IdentityClaimCeremonyHost: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var claimVM = IdentityClaimViewModel.shared

    private struct CeremonyInvite: Identifiable {
        let id = UUID()
    }

    @State private var invite: CeremonyInvite? = nil
    @State private var retryBudget = 0
    /// Oturum-içi nag debounce'u — hak değil, görgü: aynı açılışta töreni
    /// bir kez sunarız; erteleyen oyuncu AccountInfo kalıcı girişinden döner.
    @State private var presentedThisLaunch = false

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .onReceive(
                NotificationCenter.default.publisher(for: .identityClaimCandidate)
            ) { _ in
                guard !presentedThisLaunch, invite == nil else { return }
                claimVM.fetchIfStale(force: true)
                retryBudget = 15
                schedulePresentAttempt(after: 0.8)
            }
            .sheet(item: $invite, onDismiss: {
                CelebrationExclusion.modalSheetActive = false
            }) { _ in
                IdentityClaimSheet()
                    .environmentObject(authVM)
                    // Arıza sözleşmesinin "Gold al" ilerleten aksiyonu router
                    // ister. Sheet sınırında @EnvironmentObject propagasyonuna
                    // GÜVENİLMEZ (bu depo authVM'i de elle enjekte ediyor —
                    // yazılı emsal). Eksik enjeksiyon derleme değil ÇALIŞMA
                    // ZAMANI çökmesidir; o yüzden açıkça verilir.
                    .environmentObject(router)
            }
    }

    private func schedulePresentAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryPresent()
        }
    }

    private func tryPresent() {
        guard !presentedThisLaunch, invite == nil else { return }

        // Kalıcı uygunluk SUNUCUDAN: flag açık + isimsiz + tanık oturmuş.
        // R8 — tanık asenkron yazılır: henüz değilse bütçeyle yeniden sor.
        guard claimVM.isCeremonyReady else {
            claimVM.fetchIfStale(force: true)
            retryScheduleIfBudget()
            return
        }

        // Anlık ortam gate'leri (imperatif — observation YOK; FounderPeak
        // ile aynı liste): sahne sessizliği + LFA tab yasağı + disclaimer.
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        let busy = !CelebrationExclusion.quietForAutoPresent
        let dailySceneOpen = DailyReturnViewModel.shared.isScenePresented
        let onLfaTab = router.selectedBottomTab == .lfa

        if disclaimerPending || busy || dailySceneOpen || onLfaTab {
            retryScheduleIfBudget()
            return
        }

        // Debounce YALNIZ fiilen sunulunca yakılır (FounderPeak kuralı) —
        // bloklu deneme hakkı sonraki sinyale devreder.
        presentedThisLaunch = true
        CelebrationExclusion.modalSheetActive = true
        invite = CeremonyInvite()
    }

    private func retryScheduleIfBudget() {
        guard retryBudget > 0 else { return }
        retryBudget -= 1
        schedulePresentAttempt(after: 2.0)
    }
}
