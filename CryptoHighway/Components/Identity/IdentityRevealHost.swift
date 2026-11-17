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
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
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

        withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.78))) {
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
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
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
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
            isPresented = false
        }
        CelebrationExclusion.identityRevealActive = false
        self.line = nil
        // Merchant'a giden kapı — Terminal tab'ı + amiral relic'in pair'i
        // seçili gelir (2026-07-19 deep-link direktifi).
        router.pendingPairItemCode = line.codes[line.codes.count - 1]
        // 🔴 SEKME YENİDEN DİZİLİNCE BU SATIR SESSİZCE YANLIŞ EKRANA GİTTİ
        //    (2026-09-15 · hüküm 21.226'nın kardeşi). `.main` bir zamanlar
        //    TERMINAL'di; LFA · Activity · Pro dizilişinden sonra ACTIVITY.
        //    Bu satır o turda okunmadı ve KULLANICI YOLUNDAYDI: Terminal
        //    isteyen oyuncu Activity'de kalıyordu. Terminal artık bir SEKME
        //    değil İTİLEN bir ekran.
        router.navigateToTerminal(.item)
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
                    .foregroundStyle(line.accent)
                    .rdlYazi(.bolum)
                    .padding(.top, normalizeHeight(20))

                // Hattın amiral relic'i — kimliğin yüzü.
                ItemIcon(
                    itemCode: line.codes[line.codes.count - 1],
                    imageUrl: nil,
                    size: normalize(64)
                )

                Text(displayName(line))
                    .font(.monoOlcekli(normalize(24), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(Color.rdlMetinYumusak)
                    .tracking(3)
                    .shadow(color: line.accent.opacity(0.45), radius: 6)

                Text(line.doctrineLine)
                    .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlMetinYumusak.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(24))

                Text(String(format: AppLocale.t("identity.relicsTitle"), line.codes.count, line.title))
                    .foregroundStyle(Color.brandMuted)
                    .rdlYazi(.mantra)

                Button {
                    explore(line)
                } label: {
                    Text(AppLocale.t("identity.reveal.explore"))
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .skHarfAraligi(2)
                        .foregroundStyle(Color.inkOnGold)
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.vertical, normalizeHeight(12))
                        .background(Capsule().fill(line.accent))
                        .skTekSatir()
                }
                .buttonStyle(ScaleButtonStyle())

                Button {
                    dismiss(method: "later")
                } label: {
                    Text(AppLocale.t("identity.reveal.notNow"))
                        .foregroundStyle(Color.brandMuted)
                        .rdlYazi(.bolum)
                        .padding(.vertical, normalizeHeight(4))
                }
                .buttonStyle(ScaleButtonStyle())

                // Baskısızlık imzası — dojo acele etmez.
                Text(AppLocale.t("identity.reveal.noTimer"))
                    .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.brandMuted.opacity(0.6))
                    .padding(.bottom, normalizeHeight(16))
            }
        }
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlDerinlik)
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
                .shadow(color: Color.rdlGolge(0.5), radius: 20, y: 4)
        )
        .padding(.horizontal, normalizeWidth(24))
    }

    private func displayName(_ line: IdentitySet) -> String {
        switch line {
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu: return "TETSU"
        }
    }
}
