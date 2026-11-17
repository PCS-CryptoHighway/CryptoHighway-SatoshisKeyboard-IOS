//
//  DropMultiplierLockedOverlayHost.swift
//  CryptoHighway
//
//  Ultimate basıldığı an consumed_combo backend'de lock'landığında dedicated
//  görsel feedback: kilidin GERÇEKLEŞTİĞİ olgu + stacked multiplier.
//  K4 (2026-08-05) — tier drop oranları bu banner'dan kalktı; zincir sırasında
//  yüzde okutulmaz (yerleri: StreakHubView "DROP RATE × STREAK").
//  Refined minimalist (mono digits, hairline border); zincir boyunca fade eder.
//
//  LFAOnegetsuOverlayHost pattern — MainTabView leaf, scoped observer.
//

import SwiftUI

struct DropMultiplierLockedOverlayHost: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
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
                    .padding(.top, normalizeHeight(64))
                    .padding(.horizontal, normalizeWidth(16))
                    // 2026-06-11 — Tap-to-dismiss (Blade & Soul). Banner alanına
                    // tap → animation cancel + dismiss. Banner DIŞI tap'ler ZStack
                    // boş alanından doğal olarak altındaki LFA tap zone'a düşer
                    // (Color background yok, allowsHitTesting kaldırıldı).
                    .contentShape(Rectangle())
                    .onTapGesture { dismissBanner() }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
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

            // KARAR 66/68 — aynı ödemenin Gold bonusu ve tavan bayrağı
            // (`LFAStore` bunları `lastP1xEarned`ten önce yazar).
            let snap = LockedSnapshot(
                comboMul: comboMul,
                streakMul: 1,
                stacked: stacked,
                goldSatiri: LFAGoldBonusu.kazanc(lfaStore.lastGoldEarned),
                goldTavanDoldu: lfaStore.lastGoldBonusTavan
            )
            lfaStore.lastGoldEarned = "0"
            lfaStore.lastGoldBonusTavan = false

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
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) {
                topStripScaleX = 1
            }
            // T+0.10: outer stroke saat yönünde çizilir
            withAnimation(.easeOut(duration: 0.7).delay(0.10)) {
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
            withAnimation(RDLMotion.honest(RDLMotion.settle, travel: false)) {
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
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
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
                Text(AppLocale.t("lfa.drop.locked.banner"))
                    .font(.inter(normalize(10), weight: .black))
                    .foregroundStyle(cyan)
                    .tracking(2)

                Spacer()

                CountingText(
                    value: comboDisplay,
                    formatter: { "\(formatMul($0))x" },   // KARAR 62 c: sonda `x`
                    font: .monoOlcekli(normalize(20), relativeTo: .title2, weight: .black),
                    color: Color.rdlMetin
                )

                Text(AppLocale.t("etiket.combo"))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .tracking(1)
            }

            // KARAR 66 + 68 (U2 10-08) — Ultimate artık sanal $'ı ÇARPMAZ;
            // bonusu GOLD olarak öder. Bonus varsa tek satır; günlük tavan
            // kestiyse kesinti sessiz değil, altında söylenir (D1 · D11).
            if let gold = snap.goldSatiri {
                Text(gold)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.brandGold)
            }
            if snap.goldTavanDoldu {
                Text(AppLocale.t("lfa.gold.capFull"))
                    .rdlYazi(.bilgi)
                    .foregroundStyle(Color.rdlSoluk)
            }

            // K4 (2026-08-05, The Reader kararı) — PRIMAL/ANCIENT/PARAGON drop
            // oranları zincir sırasında ARTIK HİÇ GÖSTERİLMEZ (erteleme değil,
            // kaldırma). Neden: zincirin ortasında yüzde okutmak oyuncuyu hesap
            // yapmaya çağırır; bu odağın zıddıdır. Banner artık yalnız OLGUYU
            // taşır — kilit gerçekleşti ve şu ağırlıkta. Yüzdeler evlerinde
            // yaşamaya devam eder: StreakHubView "DROP RATE × STREAK" kartı.
            // Yüzde kolonlarıyla birlikte onları başlıktan ayıran hairline de
            // gereksizleşti, o da kaldırıldı.
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(Color.rdlDerinlik.opacity(0.45))
                )
                .overlay(
                    // Frame-mog: cyan vertical-gradient stroke, saat yönünde
                    // çizilir (trim 0→1, 0.7s). Eski düz hairline opacity 0.18
                    // gradient'le sönümleniyor; restraint anchor bottom 0.10.
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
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
                .shadow(color: Color.rdlGolge(0.4), radius: 10, y: 2)
        )
    }

    // K4 — `tierCol` / `tierDivider` / `formatRate` yardımcıları buradan
    // kaldırıldı: tek çağıranları silinen yüzde kolonlarıydı, ölü kod olarak
    // bırakmak bir sonraki okuyucuya "bu yüzey geri gelecek" yalanını söylerdi.
    // Yüzde biçimlendirmesi StreakHubView.formatTierRate'te birebir yaşıyor.

    // MARK: - Helpers (backend formula mirrors)

    /// Sunucunun drop çarpanının AYNASI.
    ///
    /// 🔴 AYNA BOZUKTU (2026-08-22). Sunucu (`lfa.waterfall.ts#applyComboBonus`):
    ///     base × combo × 0.0001 + base   ≡   base × (1 + combo × 0.0001)
    /// yani çarpan **1 + combo×0.0001**. Buradaki hâli `max(1, combo × 0.0001)`
    /// idi — `+ base` terimi düşmüştü. Sonuç, banner'ın HER ZAMAN düşük
    /// göstermesi:
    ///     combo   5.000 → gerçek 1,5×   ekranda 1×
    ///     combo  10.000 → gerçek 2×     ekranda 1×
    ///     combo  20.000 → gerçek 3×     ekranda 2×
    ///     combo 100.000 → gerçek 11×    ekranda 10×
    /// 10.000'in altındaki her combo için banner sabit "1×" diyordu — yani
    /// oyuncunun combo biriktirmesinin drop'a etkisi HİÇ GÖRÜNMÜYORDU, oysa
    /// tam da o an ödüllendiriliyordu.
    ///
    /// ⚠ LFA MEKANİĞİNE SIFIR TEMAS: sunucunun formülü değişmedi, drop oranları
    /// değişmedi. Düzeltilen şey AYNANIN kendisi — bu dosya zaten bir kez
    /// (2026-05-05) `streakMul` yalanı için düzeltilmişti; o tur `+ base`
    /// terimi gözden kaçmıştı.
    private func computeComboMul(_ combo: Double) -> Double {
        guard combo.isFinite, combo >= 0 else { return 1 }
        // Taşma koruması — sunucu tarafında oran zaten %100'de kırpılıyor.
        if combo > 1_000_000_000 { return 1 + 1_000_000_000 * 0.0001 }
        return 1 + combo * 0.0001
    }

    private func formatMul(_ value: Double) -> String {
        // SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (2026-08-20).
        // Yerel `String(format: "%.1fK")` HALF-UP yuvarlar: 1_999_999 → "2.0M".
        // "hiçbir yuvarlama oyuncunun LEHİNE olamaz" (TrueScale.swift başlığı) →
        // kanonik geçit floor'lar ve kademe atlamasını da klipler (999_999 → "999.9K",
        // yereldeki hâli "1000.0K" idi).
        formatToShortNumber(value, dil: AppLocale.paraDili)
    }

    // MARK: - Snapshot

    private struct LockedSnapshot: Equatable {
        let comboMul: Double
        let streakMul: Double
        let stacked: Double
        /// "+700 Gold · Ultimate bonus" — bonus yoksa `nil`.
        let goldSatiri: String?
        /// KARAR 68 — "Today's Gold bonus is full."
        let goldTavanDoldu: Bool
        // K4 — tier oran alanları (primal/ancient/paragon/normal/basic)
        // kaldırıldı: yalnız zincir-içi yüzde kolonlarını besliyorlardı.
        // Hesapları da tetik bloğundan çıktı; backend formülü (computeComboMul)
        // ve 1M cap aynen duruyor, yalnız çizilen yüzey azaldı.
    }
}
