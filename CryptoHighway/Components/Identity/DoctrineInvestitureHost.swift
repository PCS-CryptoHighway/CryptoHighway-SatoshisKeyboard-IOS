//
//  DoctrineInvestitureHost.swift
//  CryptoHighway
//
//  Ryu Etkisi — THE INVESTITURE (kayıp merkez an). Paquito'nun tam Ryu
//  olduğu AN: bir doktrin hattını KUŞANDIĞIN saniyede duruş+renk+ses+
//  felsefe+sergileme tek anda giyilir. Eskiden equipItem 'bushido' yazıp
//  sessizce geçiyordu — dünya sessizce recolor oluyordu ama oyuncu
//  dönüşümü HİSSETMİYORDU. Bu host o yazımı bir törene çevirir.
//
//  Tetiklenme: LFAViewModel equip yolunda hat GEÇİŞİ (none→X / X→Y)
//  olduğunda .doctrineInvested yayınlanır. Sunum gate'leri deneme ANINDA
//  imperatif okunur (CelebrationExclusion + Daily Return sahnesi).
//
//  Kanon: kimlik SATIN ALINMAZ — tetikleyici zaten SAHİP OLUNAN item'ın
//  equip'idir (kozmetik dönüşüm, pay-to-win değil). One-shot ~1.6s,
//  repeatForever YOK, .onDisappear cleanup zorunlu, kendi exclusion
//  bayrağı. brandGold yalnız 5/5 unvan çipinde (kanon).
//

import SwiftUI

extension Notification.Name {
    /// LFAViewModel equip yolundan hat geçişinde post edilir.
    static let doctrineInvested = Notification.Name("doctrineInvested")
    /// SAHNE GİRİŞ TÖRENİ — LFA Play / Activity'ye kuşanılı girişte post edilir
    /// (dojo ritüeli + hail ile senkron). FocusChamberEnvironment bunu dinleyip
    /// dünyayı IGNITE eder ("arena eğilir"): accent merkezden bloom + söner.
    static let doctrineArenaIgnite = Notification.Name("doctrineArenaIgnite")
}

struct DoctrineInvestitureHost: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var userVM: UserViewModel

    @State private var isPresented = false
    @State private var set: IdentitySet?
    @State private var floodIn = false
    @State private var dismissWorkItem: DispatchWorkItem?
    // Sinematik dönüşüm — Ryu skin giyme anı (tek atış).
    @State private var ignite: CGFloat = 0    // relic ateşlenme + ışın patlaması
    @State private var flash: CGFloat = 0     // investiture anı beyaz-doktrin flash
    @State private var textIn = false         // kademeli metin

    var body: some View {
        ZStack {
            if isPresented, let set {
                // Kenarlardan içe doktrin rengi flood'u + koyu perde.
                Color.rdlOrtu.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }

                RadialGradient(
                    colors: [set.accent.opacity(floodIn ? 0.24 : 0.0), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: normalizeHeight(floodIn ? 520 : 320)
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                // Investiture anı flash — doktrin renginde tek-atış ışık dalgası.
                RadialGradient(
                    colors: [set.accent.opacity(0.5 * flash), .clear],
                    center: .center, startRadius: 0,
                    endRadius: normalizeHeight(300 + 400 * (1 - flash))
                )
                .ignoresSafeArea()
                .blendMode(.plusLighter)
                .allowsHitTesting(false)

                investitureCard(set)
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if isPresented { dismiss() } }
        .onReceive(NotificationCenter.default.publisher(for: .doctrineInvested)) { note in
            guard let raw = note.userInfo?["line"] as? String,
                  let line = IdentitySet(rawValue: raw) else { return }
            present(line)
        }
    }

    // MARK: - Sunum

    private func present(_ line: IdentitySet) {
        // Gate'ler deneme ANINDA imperatif okunur; geçmezse sessiz düş —
        // ambiyans tint yine reaktif değişir (tören kaçar, dünya döner).
        guard CelebrationExclusion.quietForAutoPresent else { return }
        guard !DailyReturnViewModel.shared.isScenePresented else { return }
        guard !isPresented else { return }

        set = line
        CelebrationExclusion.doctrineInvestitureActive = true
        isPresented = true
        ignite = 0; textIn = false; flash = 0
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) { floodIn = true }
        // Sinematik dönüşüm (tek atış): flash → relic ateşlenme+ışın → metin.
        flash = 1
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) { flash = 0 }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) { ignite = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.22)) { textIn = true }

        // Doktrinin sesi — Ryu anı: kimlik zirvede KONUŞUR (heavy haptic).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            guard isPresented else { return }
            SFXManager.shared.playEnhanced(line.sting)
            line.playSignatureHaptic()
        }
        AnalyticsManager.shared.track("doctrine_invested", props: ["line": line.rawValue])

        // Auto-dismiss ~2.4s (zenginleşen tören — okuma+his için; bayat timer'a
        // karşı DispatchWorkItem). Dokunarak erken kapatılabilir.
        let work = DispatchWorkItem { dismiss() }
        dismissWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4, execute: work)
    }

    private func dismiss() {
        guard isPresented else { return }
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
        // Kapanış tutarlılığı — IdentityRevealHost dismiss deseniyle aynı.
        SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.28))) {
            isPresented = false
            floodIn = false
        }
        // Sinematik state reset (tek-atış hijyeni).
        ignite = 0; textIn = false; flash = 0
        CelebrationExclusion.doctrineInvestitureActive = false
        set = nil
    }

    // MARK: - Kart (statik dönüşüm anı — sürekli hareket yok)

    private func investitureCard(_ line: IdentitySet) -> some View {
        VStack(spacing: normalizeHeight(16)) {
            Text(AppLocale.t("identity.investiture.title"))
                .foregroundStyle(line.accent)
                .rdlYazi(.bolum)
                .opacity(textIn ? 1 : 0)

            // Hattın amiral relic'i — kimliğin yüzü. ATEŞLENIR: ışın patlaması +
            // spring ölçek + glow flare (Ryu skin giyme anı).
            ZStack {
                // Enerji ışın patlaması — relic'ten dışa (tek atış, ignite ile).
                ForEach(0..<12, id: \.self) { i in
                    Capsule()
                        .fill(line.accent)
                        .frame(width: normalize(2), height: normalize(16))
                        .offset(y: -normalize(40) - ignite * normalize(24))
                        .rotationEffect(.degrees(Double(i) * 30))
                        .opacity(Double(sin(min(max(ignite, 0), 1) * .pi)) * 0.8)
                }
                ItemIcon(
                    itemCode: line.codes[line.codes.count - 1],
                    imageUrl: nil,
                    size: normalize(64)
                )
                .scaleEffect(0.55 + 0.45 * ignite)
                .shadow(color: line.accent.opacity(0.4 + 0.4 * ignite), radius: 20 + 10 * ignite)
            }
            .frame(height: normalize(96))

            Text(String(format: AppLocale.t("identity.investiture"), displayName(line)))
                .font(.monoOlcekli(normalize(16), relativeTo: .footnote, weight: .black))
                .foregroundStyle(Color.rdlMetinYumusak)
                .tracking(2)
                .multilineTextAlignment(.center)
                .shadow(color: line.accent.opacity(0.45), radius: 6)
                .opacity(textIn ? 1 : 0)
                .offset(y: textIn ? 0 : normalizeHeight(6))

            Text(line.doctrineLine)
                .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(line.accent.opacity(0.85))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))
                .opacity(textIn ? 1 : 0)

            // GERÇEK yolculuk tanıması — investiture herkese aynı şeyi söylemesin.
            // Doktrin (evrensel) → SENİN yolun (kişisel, somut) → kazanılmış unvan
            // daralması. Kalıcı yüksek-su-işaretleri (salt-okuma, environment
            // dependency YOK); veri yoksa satır çizilmez (yeni oyuncu → nötr,
            // sıfır regresyon). Mevcut textIn stagger'ına katılır → koreografi bozulmaz.
            if let journey = journeyLine() {
                VStack(spacing: normalizeHeight(2)) {
                    Text(AppLocale.t("identity.investiture.subtitle"))
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                        .foregroundStyle(line.accent.opacity(0.5))
                        .tracking(2)
                    Text(journey)
                        .foregroundStyle(Color.rdlMetinYumusak.opacity(0.8))
                        .rdlYazi(.bolum)
                        .multilineTextAlignment(.center)
                }
                .opacity(textIn ? 1 : 0)
            }

            // 5/5 toplanmışsa unvan da görünür; ALTIN yalnız beşi de
            // kazanılmışsa (`isProven`, tur 14) — Gold'la alınan 5/5 hat aksanında.
            if line.isComplete(in: userVM.userItems) {
                let kanitli = line.isProven(in: userVM.userItems)
                Text(line.title)
                    .rdlYazi(.satir)
                    .foregroundStyle(kanitli ? Color.inkOnGold : line.accent)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Capsule().fill(kanitli ? Color.brandGold : line.accent.opacity(0.12)))
                    .skTekSatir()
            }
        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeWidth(24))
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
                .shadow(color: line.accent.opacity(0.2), radius: 40, y: 8)
                .shadow(color: Color.rdlGolge(0.5), radius: 20, y: 4)
        )
        .onTapGesture { dismiss() }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .onDisappear {
            // Güvenlik ağı — view herhangi bir yolla söküldüyse bayrak sızmasın.
            CelebrationExclusion.doctrineInvestitureActive = false
            dismissWorkItem?.cancel()
        }
    }

    private func displayName(_ line: IdentitySet) -> String {
        switch line {
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu:   return "TETSU"
        }
    }

    /// GERÇEK yolculuk — bu kimliği KAZANDIRAN somut yolun yüksek-su-işaretleri.
    /// Kalıcı UserDefaults (LFAOmegatsuResultHost streak'i, LFAPlayView zirve
    /// combo'yu yazar); salt-okuma, environment dependency YOK → investiture
    /// host'unun leaf-izolasyonu korunur. Hiç sinyal yoksa nil → satır çizilmez.
    private func journeyLine() -> String? {
        let streak = UserDefaults.standard.integer(forKey: "lfaLastChainStreak")
        let peak = UserDefaults.standard.integer(forKey: "lfaPeakCombo")
        var parts: [String] = []
        // Ham İngilizce «\(streak) days of watch» (1 → «1 days», TR'de de İngilizce) yerelleşti: EN tekil/çoğul, TR tek biçim.
        if streak > 0 { parts.append(AppLocale.plural("identity.investiture.journey.watch", "\(streak)", streak)) }
        if peak > 0 { parts.append(String(format: AppLocale.t("identity.investiture.journey.chain"), "\(peak)")) }
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: "  ·  ")
    }
}
