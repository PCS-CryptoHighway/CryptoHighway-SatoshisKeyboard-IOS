//
//  IdentityRevealHost.swift
//  CryptoHighway
//
//  Celebration-anchored reveal (Ryu Etkisi backlog → canlı) — Primal/Ancient
//  Omegatsu zirvesinin HEMEN SONRASINDA, sahip olunmayan bir doktrin hattını
//  tanıtan tek "incele" kartı. Paquito×Ryu dersi: bağ kimlikle kurulur;
//  kimliği en yüksek duygu anına demirle.
//
//  BASKISIZ kanon: geri sayım yok, kıtlık dili yok, fiyat yok. Hat başına
//  ÖMÜRDE BİR gösterim (@AppStorage) — kart yalnız tanıtır, Merchant'a
//  giden kapıyı gösterir.
//
//  Mimari: MainFlowRouter + UserViewModel observe eder (tab/item frekansı —
//  tap frekansı DEĞİL; lfaStore OBSERVE EDİLMEZ). Zirve sinyali
//  LFAOmegatsuResultHost'tan Notification ile gelir; sunum gate'leri
//  deneme ANINDA imperatif okunur (CelebrationExclusion). LFA tabında
//  yakalanan zirve çıkış kapısında bekler (auto-present LFA'da yasak).
//

import SwiftUI

extension Notification.Name {
    /// LFAOmegatsuResultHost → Primal/Ancient chain kapanışında post edilir.
    static let identityRevealCandidate = Notification.Name("identityRevealCandidate")
}

struct IdentityRevealHost: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel

    @State private var isPresented = false
    @State private var line: IdentitySet? = nil
    @State private var pendingCandidate = false

    // Hat başına ömürde bir gösterim — kart sunulduğu anda yakılır.
    @AppStorage("identityRevealShown.bushido") private var shownBushido = false
    @AppStorage("identityRevealShown.tempest") private var shownTempest = false
    @AppStorage("identityRevealShown.tetsu") private var shownTetsu = false

    var body: some View {
        ZStack {
            if isPresented, let line {
                Color.black
                    .opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss(method: "backdrop") }

                revealCard(line)
                    .transition(.scale(scale: 0.94).combined(with: .opacity))
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if isPresented { dismiss(method: "escape") } }
        .onReceive(NotificationCenter.default.publisher(for: .identityRevealCandidate)) { _ in
            pendingCandidate = true
            // Chain Complete kapandı ama drop popup'ının kendi anı var —
            // zirveye saygı: 4.5s nefes, sonra sakinlik kontrolü.
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
                attemptPresent()
            }
        }
        .onChange(of: router.selectedBottomTab) { _, tab in
            // LFA tabında yakalanan zirve — kart oyunun içine giremez
            // (auto-present LFA'da yasak); çıkış kapısında bekler.
            if pendingCandidate && tab != .lfa {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    attemptPresent()
                }
            }
        }
    }

    // MARK: - Sunum denemesi (imperatif gate'ler — deneme anında okunur)

    private func attemptPresent() {
        guard pendingCandidate, !isPresented else { return }
        guard router.selectedBottomTab != .lfa else { return }
        guard CelebrationExclusion.quietForAutoPresent else { return }
        // Dalga 7 fix — Daily Return tam-ekran sahnesi açıkken reveal
        // ÜSTÜNE açılamaz (SetCompletionHost'taki gate ile aynı desen).
        guard !DailyReturnViewModel.shared.isScenePresented else { return }
        guard let candidate = candidateLine() else {
            // Tanıtılacak hat kalmadı — sinyali söndür.
            pendingCandidate = false
            return
        }

        pendingCandidate = false
        markShown(candidate)
        line = candidate
        CelebrationExclusion.identityRevealActive = true

        withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
            isPresented = true
        }
        // Hattın leitmotif sting'i — Ryu anı: kimlik önce KULAKLA tanışır.
        //
        // 🔒 İMZA HAPTİĞİ BURAYA BİLEREK KONMADI (2026-08-24, ölçüldü).
        // O turda `IdentitySet.playSignatureHaptic()` tek kaynağa taşındı ve
        // ses-var/dokunuş-yok olan yüzeyler tarandı; burası listeye girdi ama
        // ELENDİ — çünkü yukarıdaki cümle bir eksiklik değil bir KADEME:
        //
        //     TANIŞMA (burası)  → yalnız SES     · "önce kulakla tanışır"
        //     KUŞANMA (Investiture) → ses + İMZA · kimlik artık senin
        //     5/5 SET (SetCompletionHost) → ses + İMZA · hak edildi
        //
        // Buraya imza koymak merdiveni DÜZLER: henüz kuşanmadığın bir hattın
        // parmak izini sana basar ve kuşanma anının farkını siler. Aynı
        // kanonun kardeşi: "kuşanmamışa kazanılmamış bir hattın davulu
        // çalınmaz" (`LFAPlayView` K2).
        //
        // 🔓 GERİ AÇILIRSA ÖN KOŞUL: tanışma↔kuşanma kademesinin KENDİSİ
        // kaldırılmalı — yani ikisi arasında bir fark olmadığına karar
        // verilmeli. Tek satır ekleme değildir.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            SFXManager.shared.playEnhanced(candidate.sting)
        }
        AnalyticsManager.shared.track(
            "identity_reveal_view",
            props: ["line": candidate.rawValue]
        )
    }

    /// Sahip olunmayan + henüz tanıtılmamış ilk hat. Envanter henüz
    /// yüklenmediyse (boş liste) sunum yapılmaz — yanlış-pozitif "hiç
    /// item'ı yok" okuması engellenir.
    private func candidateLine() -> IdentitySet? {
        guard !userVM.userItems.isEmpty else { return nil }
        let owned = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        return IdentitySet.allCases.first { set in
            !isShown(set) && !set.codes.contains(where: { owned.contains($0) })
        }
    }

    private func isShown(_ set: IdentitySet) -> Bool {
        switch set {
        case .bushido: return shownBushido
        case .tempest: return shownTempest
        case .tetsu: return shownTetsu
        }
    }

    private func markShown(_ set: IdentitySet) {
        switch set {
        case .bushido: shownBushido = true
        case .tempest: shownTempest = true
        case .tetsu: shownTetsu = true
        }
    }

    private func dismiss(method: String) {
        guard isPresented else { return }
        // Dalga 7 — yeni yüzey ses sözleşmesi: playEnhanced.
        SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
        withAnimation(.easeOut(duration: 0.22)) {
            isPresented = false
        }
        CelebrationExclusion.identityRevealActive = false
        if let line {
            AnalyticsManager.shared.track(
                "identity_reveal_dismiss",
                props: ["line": line.rawValue, "method": method]
            )
        }
        line = nil
    }

    private func explore(_ line: IdentitySet) {
        AnalyticsManager.shared.track(
            "identity_reveal_tap",
            props: ["line": line.rawValue]
        )
        hapticFeedback()
        withAnimation(.easeOut(duration: 0.22)) {
            isPresented = false
        }
        CelebrationExclusion.identityRevealActive = false
        self.line = nil
        // Merchant'a giden kapı — Terminal tab'ı + amiral relic'in pair'i
        // seçili gelir (2026-07-19 deep-link direktifi).
        router.pendingPairItemCode = line.codes[line.codes.count - 1]
        // İŞLEV #1 paritesi — kanonik iki-alan deseni: selectedBottomTab tek
        // başına activeTab'ı güncellemez (tabBinding.set programatik değişimde
        // koşmaz) → Terminal push'ları görünmez stack'e giderdi.
        router.selectedBottomTab = .main
        router.activeTab = .main
    }

    // MARK: - Kart (statik — geri sayım yok, baskı yok)

    private func revealCard(_ line: IdentitySet) -> some View {
        VStack(spacing: 0) {
            // Tier indicator strip — Chain Complete modalıyla aynı dil.
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [line.accent.opacity(0.0), line.accent, line.accent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1.5)
                .frame(maxWidth: normalizeWidth(180))

            VStack(spacing: normalizeHeight(16)) {
                Text(AppLocale.t("identity.reveal.title"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(line.accent)
                    .tracking(3)
                    .padding(.top, normalizeHeight(22))

                // Hattın amiral relic'i — kimliğin yüzü.
                ItemIcon(
                    itemCode: line.codes[line.codes.count - 1],
                    imageUrl: nil,
                    size: normalize(64)
                )

                Text(displayName(line))
                    .font(.system(size: normalize(24), weight: .heavy, design: .monospaced))
                    .foregroundStyle(Color.textBright)
                    .tracking(3)
                    .shadow(color: line.accent.opacity(0.45), radius: 6)

                Text(line.doctrineLine)
                    .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.textBright.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(28))

                Text(String(format: AppLocale.t("identity.relicsTitle"), line.codes.count, line.title))
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.brandMuted)
                    .tracking(1)

                Button {
                    explore(line)
                } label: {
                    Text(AppLocale.t("identity.reveal.explore"))
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(Color.inkOnAccent)
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.vertical, normalizeHeight(11))
                        .background(Capsule().fill(line.accent))
                }
                .buttonStyle(ScaleButtonStyle())

                Button {
                    dismiss(method: "later")
                } label: {
                    Text(AppLocale.t("identity.reveal.notNow"))
                        .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.brandMuted)
                        .tracking(2)
                        .padding(.vertical, normalizeHeight(4))
                }
                .buttonStyle(ScaleButtonStyle())

                // Baskısızlık imzası — dojo acele etmez.
                Text(AppLocale.t("identity.reveal.noTimer"))
                    .font(.system(size: normalize(8), weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.brandMuted.opacity(0.6))
                    .padding(.bottom, normalizeHeight(18))
            }
        }
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.deepNavy)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(
                            LinearGradient(
                                colors: [line.accent.opacity(0.55), line.accent.opacity(0.08)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.7
                        )
                )
                .shadow(color: line.accent.opacity(0.18), radius: 40, y: 8)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 4)
        )
        .padding(.horizontal, normalizeWidth(28))
    }

    private func displayName(_ line: IdentitySet) -> String {
        switch line {
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu: return "TETSU"
        }
    }
}
