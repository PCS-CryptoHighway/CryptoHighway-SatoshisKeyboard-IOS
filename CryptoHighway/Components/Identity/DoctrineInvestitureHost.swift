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
}

struct DoctrineInvestitureHost: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var isPresented = false
    @State private var set: IdentitySet?
    @State private var floodIn = false
    @State private var dismissWorkItem: DispatchWorkItem?

    var body: some View {
        ZStack {
            if isPresented, let set {
                // Kenarlardan içe doktrin rengi flood'u + koyu perde.
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }

                RadialGradient(
                    colors: [set.accent.opacity(floodIn ? 0.22 : 0.0), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: normalizeHeight(floodIn ? 520 : 320)
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                investitureCard(set)
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            }
        }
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
        withAnimation(.easeOut(duration: 0.5)) { floodIn = true }

        // Doktrinin sesi — Ryu anı: kimlik zirvede KONUŞUR (heavy haptic).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            guard isPresented else { return }
            SFXManager.shared.playEnhanced(line.sting, haptic: .successPop)
        }
        AnalyticsManager.shared.track("doctrine_invested", props: ["line": line.rawValue])

        // Auto-dismiss ~1.6s (bayat timer'a karşı DispatchWorkItem).
        let work = DispatchWorkItem { dismiss() }
        dismissWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6, execute: work)
    }

    private func dismiss() {
        guard isPresented else { return }
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
        // Kapanış tutarlılığı — IdentityRevealHost dismiss deseniyle aynı.
        SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
        withAnimation(.easeOut(duration: 0.28)) {
            isPresented = false
            floodIn = false
        }
        CelebrationExclusion.doctrineInvestitureActive = false
        set = nil
    }

    // MARK: - Kart (statik dönüşüm anı — sürekli hareket yok)

    private func investitureCard(_ line: IdentitySet) -> some View {
        VStack(spacing: normalizeHeight(16)) {
            Text("◇  THE PATH IS WORN  ◇")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(line.accent)
                .tracking(3)

            // Hattın amiral relic'i — kimliğin yüzü.
            ItemIcon(
                itemCode: line.codes[line.codes.count - 1],
                imageUrl: nil,
                size: normalize(64)
            )
            .shadow(color: line.accent.opacity(0.4), radius: 20)

            Text("YOU NOW WALK THE \(displayName(line))")
                .font(.system(size: normalize(17), weight: .heavy, design: .monospaced))
                .foregroundStyle(Color(hex: "E5E7EB"))
                .tracking(2)
                .multilineTextAlignment(.center)
                .shadow(color: line.accent.opacity(0.45), radius: 6)

            Text(line.doctrineLine)
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .foregroundStyle(line.accent.opacity(0.85))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))

            // 5/5 tamamlanmışsa kazanılmış unvan da görünür (brandGold kanon).
            if line.isComplete(in: userVM.userItems) {
                Text(line.title)
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color(hex: "020E14"))
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(3))
                    .background(Capsule().fill(Color.brandGold))
            }
        }
        .padding(.vertical, normalizeHeight(28))
        .padding(.horizontal, normalizeWidth(28))
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(18))
                .fill(Color.deepNavy)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(18))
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
                .shadow(color: .black.opacity(0.5), radius: 20, y: 4)
        )
        .onTapGesture { dismiss() }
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
}
