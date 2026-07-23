//
//  DropMultiplierLockedOverlayHost.swift
//  CryptoHighway
//
//  Ultimate basıldığı an consumed_combo backend'de lock'landığında dedicated
//  görsel feedback. Toast'tan daha bilgi-dolu: stacked multiplier + Primal/Ancient/Paragon
//  tier rates preview. 1.8s'de auto-dismiss; refined minimalist (mono digits, hairline border).
//
//  LFAOnegetsuOverlayHost pattern — MainTabView leaf, scoped observer.
//

import SwiftUI

struct DropMultiplierLockedOverlayHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var snapshot: LockedSnapshot? = nil
    /// 2026-05-05 — User: "drop locked pop-up'u 'drop chain completed' yazısı
    /// çıkana kadar ekranda kalsın ama süre boyunca fade olsun."
    /// Banner artık 1.8s'de snap-dismiss değil; Ultimate→Omegatsu→Chain
    /// Complete zincirinin tüm süresini boyunca yavaşça soluyor.
    /// Tipik zincir süresi: canOmegatsu 1.9s + phase 3.7s + result delivery
    /// ~0.5s ≈ 6.1s. Linear fade duration 6.0s ile parite.
    @State private var bannerOpacity: Double = 0.0

    // Frame-mogging entry choreography. One-shot, layered on the
    // existing spring slide-from-top. Stroke draws clockwise, top hairline
    // opens center-out, ×combo counts up from 1 to stacked.
    @State private var strokeTrim: CGFloat = 0
    @State private var topStripScaleX: CGFloat = 0
    @State private var comboDisplay: Double = 1

    var body: some View {
        ZStack(alignment: .top) {
            if let snap = snapshot {
                bannerView(snap)
                    .opacity(bannerOpacity)
                    .transition(.move(edge: .top))
                    .padding(.top, normalizeHeight(72))
                    .padding(.horizontal, normalizeWidth(16))
                    // 2026-06-11 — Tap-to-dismiss (Blade & Soul). Banner alanına
                    // tap → animation cancel + dismiss. Banner DIŞI tap'ler ZStack
                    // boş alanından doğal olarak altındaki LFA tap zone'a düşer
                    // (Color background yok, allowsHitTesting kaldırıldı).
                    .contentShape(Rectangle())
                    .onTapGesture { dismissBanner() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: lfaStore.lastP1xEarned) { _, earned in
            guard earned != "0" else { return }
            let combo = Double(earned) ?? 0
            let comboMul = computeComboMul(combo)
            // 2026-05-05 — Faz 1.2: streak factor banner'dan kaldırıldı.
            // Backend `LFAWaterfallService.calculateDrop(consumedCombo)` SADECE
            // consumed_combo'ya bakıyor — streak çarpanı backend formülünde YOK.
            // Eski "stacked = comboMul × streakMul" UI yalan söylüyordu.
            // Şimdi banner gerçeği gösterir: sadece comboMul.
            let stacked = comboMul

            let snap = LockedSnapshot(
                comboMul: comboMul,
                streakMul: 1,
                stacked: stacked,
                primal:  min(0.00009 * stacked, 1_000_000),
                ancient: min(0.0009  * stacked, 1_000_000),
                paragon: min(0.0099  * stacked, 1_000_000),
                normal:  min(0.0999  * stacked, 1_000_000),
                basic:   min(1.00    * stacked, 1_000_000)
            )

            SFXManager.shared.play(.combo, haptic: .selectionChange)

            // Banner'ı tam opaklıkta göster — entry transition spring ile slide.
            bannerOpacity = 1.0
            // Frame-mog reset: yeni banner her tetiklendiğinde sıfırdan başla.
            strokeTrim = 0
            topStripScaleX = 0
            comboDisplay = 1
            withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                snapshot = snap
            }
            // T+0.05: top hairline merkez-dışa açılır
            withAnimation(.easeOut(duration: 0.45).delay(0.05)) {
                topStripScaleX = 1
            }
            // T+0.10: outer stroke saat yönünde çizilir
            withAnimation(.easeOut(duration: 0.70).delay(0.10)) {
                strokeTrim = 1
            }
            // T+0.20: ×combo 1'den stacked'e count-up
            withAnimation(.easeOut(duration: 0.55).delay(0.20)) {
                comboDisplay = stacked
            }
            // tükettik — toast trigger'ı kapat
            lfaStore.lastP1xEarned = "0"

            // Slow linear fade — Ultimate'tan Chain Complete'e kadar yumuşak söner.
            // Entry spring ~0.4s; fade'i hafif gecikmeyle başlat ki giriş okunsun.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.linear(duration: 6.0)) {
                    bannerOpacity = 0.0
                }
            }

            // Fallback dismiss — eğer Chain Complete hiç gelmezse (Omegatsu
            // window kullanılmadıysa) banner DOM'dan temizlensin. Snapshot
            // identity check ile yeni Ultimate'ın banner'ını ezmez.
            let snapId = snap
            DispatchQueue.main.asyncAfter(deadline: .now() + 6.8) { [snapId] in
                if snapshot == snapId {
                    snapshot = nil
                }
            }
        }
        .onChange(of: lfaStore.omegatsuResult) { _, result in
            // "Chain Completed" pop-up'ı geldi → Drop Locked banner'ını
            // hızlıca kapat. Kullanıcı odak'ı yeni overlay'e kayar.
            guard result != nil, snapshot != nil else { return }
            withAnimation(.easeOut(duration: 0.35)) {
                bannerOpacity = 0.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                snapshot = nil
            }
        }
    }

    // MARK: - Tap-to-dismiss (Blade & Soul animation cancel)
    //
    // 2026-06-11 — Manuel dismiss snapshot'ı nil'ler; mevcut 6.8s fallback
    // (line 106) identity guard ile `snapshot == snapId` check yapıyor →
    // fallback no-op olur. 6.0s linear fade animation withAnimation easeOut
    // ile üzerine yazılır (SwiftUI yeni transaction önceki linear'ı iptal
    // eder). Frame-mog state'leri (strokeTrim, topStripScaleX, comboDisplay)
    // sonraki banner için sıfırlanır.
    private func dismissBanner() {
        guard snapshot != nil else { return }
        SFXManager.shared.play(.dismiss, haptic: .light)
        withAnimation(.easeOut(duration: 0.25)) {
            bannerOpacity = 0.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            snapshot = nil
            strokeTrim = 0
            topStripScaleX = 0
            comboDisplay = 1
        }
    }

    // MARK: - Banner

    private func bannerView(_ snap: LockedSnapshot) -> some View {
        // $+5 kimlik bağı: accent kuşanılan doktrini takip eder (RealizePopView
        // ACCENT parity). Fallback .brandCyan → kuşanılmamış banner birebir eski
        // (regresyon yok). İsim `cyan` kalıyor, downstream referanslar değişmez.
        let cyan = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandCyan
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Frame-mog top hairline — banner'ın tepesinde dar bir cyan
            // çizgi, merkezden dışa scan-sweep ile açılır. One-shot, 0.45s.
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [cyan.opacity(0.0), cyan, cyan.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
                .frame(maxWidth: normalizeWidth(80))
                .frame(maxWidth: .infinity, alignment: .center)
                .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)

            // Header strip
            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(cyan)
                    .frame(width: normalize(5), height: normalize(5))
                Text("DROP LOCKED")
                    .font(.inter(normalize(10), weight: .black))
                    .foregroundStyle(cyan)
                    .tracking(2.5)

                Spacer()

                CountingText(
                    value: comboDisplay,
                    formatter: { "×\(formatMul($0))" },
                    font: .system(size: normalize(20), weight: .black, design: .monospaced),
                    color: .colorTextDark
                )

                Text("combo")
                    .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .tracking(1)
            }

            // Hairline divider
            Rectangle()
                .fill(.colorTextDark.opacity(0.08))
                .frame(height: 0.5)

            // Per-tier preview (top 3 — Primal/Ancient/Paragon)
            HStack(spacing: 0) {
                tierCol(label: "PRIMAL",  value: snap.primal,  color: Color.brandRed)
                tierDivider
                tierCol(label: "ANCIENT", value: snap.ancient, color: Color.tierAncient)
                tierDivider
                tierCol(label: "PARAGON", value: snap.paragon, color: Color.tierParagon)
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                        .fill(Color.deepNavy.opacity(0.45))
                )
                .overlay(
                    // Frame-mog: cyan vertical-gradient stroke, saat yönünde
                    // çizilir (trim 0→1, 0.7s). Eski düz hairline opacity 0.18
                    // gradient'le sönümleniyor; restraint anchor bottom 0.10.
                    RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                        .trim(from: 0, to: strokeTrim)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    cyan.opacity(0.55),
                                    cyan.opacity(0.10)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.7
                        )
                )
                .shadow(color: cyan.opacity(0.15), radius: 18, y: 4)
                .shadow(color: .black.opacity(0.4), radius: 10, y: 2)
        )
    }

    private func tierCol(label: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: normalize(4), height: normalize(4))
                Text(label)
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    .tracking(1)
            }
            Text(formatRate(value))
                .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tierDivider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.08))
            .frame(width: 0.5, height: normalize(22))
    }

    // MARK: - Helpers (backend formula mirrors)

    private func computeComboMul(_ combo: Double) -> Double {
        guard combo.isFinite, combo >= 0 else { return 1 }
        if combo > 1_000_000_000 { return 1_000_000 }
        if combo == 0 { return 1 }
        return max(1, combo * 0.0001)
    }

    private func formatMul(_ value: Double) -> String {
        if value >= 1_000_000_000 { return String(format: "%.1fB", value / 1_000_000_000) }
        if value >= 1_000_000     { return String(format: "%.1fM", value / 1_000_000) }
        if value >= 1_000         { return String(format: "%.1fK", value / 1_000) }
        return "\(Int(value))"
    }

    private func formatRate(_ v: Double) -> String {
        if v >= 1_000_000 { return "1M%" }
        if v >= 1_000     { return String(format: "%.1fK%%", v / 1_000) }
        if v >= 100       { return String(format: "%.0f%%", v) }
        if v >= 1         { return String(format: "%.1f%%", v) }
        if v >= 0.01      { return String(format: "%.2f%%", v) }
        if v >= 0.0001    { return String(format: "%.4f%%", v) }
        return "<0.0001%"
    }

    // MARK: - Snapshot

    private struct LockedSnapshot: Equatable {
        let comboMul: Double
        let streakMul: Double
        let stacked: Double
        let primal: Double
        let ancient: Double
        let paragon: Double
        let normal: Double
        let basic: Double
    }
}
