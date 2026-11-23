//
//  Onboarding.swift
//  CryptoHighway
//
//  Multi-page first-launch onboarding flow. Each page teaches one core
//  concept so a fresh player can grasp the game in ~30 seconds before
//  ever tapping Activity. Pages are swipeable + skip-able.
//
//  Plan §29 — onboarding/first-run experience polish. Goal: opener can
//  immediately understand "what is this game?" without trial-and-error.
//

import SwiftUI

struct Onboarding: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var onFinished: () -> Void = {}

    @State private var currentPage: Int = Onboarding.ilkSayfa
    /// #485 ölçüm kökü (yalnız DEBUG): `-sk_x485_onboarding_sayfa N` onboarding'i N. sayfadan açar (simülatörde dokunuşsuz
    /// kare). Release'de her zaman 0.
    private static var ilkSayfa: Int {
        #if DEBUG
        let arg = ProcessInfo.processInfo.arguments
        guard let i = arg.firstIndex(of: "-sk_x485_onboarding_sayfa"), i + 1 < arg.count, let n = Int(arg[i + 1]) else { return 0 }
        return min(max(n, 0), 4)
        #else
        return 0
        #endif
    }
    // The Oath — final sayfa kader-seçim töreni; üç dünya sıralı reveal olur.
    @State private var oathRevealed: Bool = false
    private let totalPages = 5

    var body: some View {
        ZStack {
            // Brand backdrop
            Color.rdlZemin.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button (top-right) — always available so user isn't trapped
                HStack {
                    Spacer()
                    if currentPage < totalPages - 1 {
                        Button(AppLocale.t("common.skip")) {
                            FunnelTelemetry.shared.emit(
                                .onboardingDone,
                                props: ["how": "skip", "ix": String(currentPage)],
                                dedupe: "onboarding_done"
                            )
                            onFinished()
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · atla — ikincil; çıkış ucuz kalır
                        .font(.inter(14, weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .padding(.trailing, normalizeWidth(20))
                        .padding(.top, normalizeHeight(16))
                    }
                }
                .frame(height: normalizeHeight(44))

                // Pageable carousel
                TabView(selection: $currentPage) {
                    sayfaKabi { welcomePage }.tag(0)
                    sayfaKabi { lfaPage }.tag(1)
                    sayfaKabi { streakPage }.tag(2)
                    sayfaKabi { forgePage }.tag(3)
                    sayfaKabi { finalPage }.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                // Custom page indicator dots
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(0..<totalPages, id: \.self) { idx in
                        Circle()
                            .fill(idx == currentPage ? Color.brandCyan : Color.rdlMetin.opacity(0.25))
                            .frame(width: normalize(8), height: normalize(8))
                            .scaleEffect(idx == currentPage ? 1.2 : 1.0)
                            .animation(.easeOut(duration: 0.18), value: currentPage)
                    }
                }
                .padding(.bottom, normalizeHeight(20))

                // CTA — Next / Get Started
                GradientButton(
                    title: currentPage == totalPages - 1 ? "Get Started" : AppLocale.t("etiket.next"),
                    gradientColors: [.brandCyan, .brandBlue]
                ) {
                    if currentPage < totalPages - 1 {
                        // Vizyon sayfası ilerletme — yumuşak adım (feeling).
                        SFXManager.shared.playEnhanced(.step, haptic: .light)
                        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.25))) {
                            currentPage += 1
                        }
                    } else {
                        // Oyuna ilk giriş eşiği — enerji sting'i + başarı (winner feeling).
                        SFXManager.shared.playEnhanced(.login, haptic: .successPop)
                        FunnelTelemetry.shared.emit(
                            .onboardingDone,
                            props: ["how": "finish", "ix": String(currentPage)],
                            dedupe: "onboarding_done"
                        )
                        onFinished()
                    }
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.bottom, normalizeHeight(40))
            }
        }
        // ADIM BAŞINA DROP-OFF (2026-08-06). "%70 tamamladı" değil, "%12
        // üçüncü sayfada düştü". Bu ekran auth'tan ÖNCE görülür → anonim
        // kanaldan gider (AnalyticsManager yapısal olarak göremez).
        // İsimlendirme: `onboarding_page_3` gibi türetilmiş ad ÜRETİLMEZ;
        // tek ad + `ix` parametresi (backend regex kuralı).
        // Dedupe sayfa başına: geri kaydırma mükerrer satır üretmez, ölçtüğümüz
        // "en uzağa nereye kadar gitti".
        .onAppear {
            FunnelTelemetry.shared.emit(
                .onboardingPageView,
                props: ["ix": "0"],
                dedupe: "onboarding_page:0"
            )
        }
        .onChange(of: currentPage) { _, page in
            FunnelTelemetry.shared.emit(
                .onboardingPageView,
                props: ["ix": String(page)],
                dedupe: "onboarding_page:\(page)"
            )
        }
    }

    // MARK: - Page 1: Welcome

    private var amblemBoyu: CGFloat { dinamikTip.isAccessibilitySize ? 150 : 220 }

    private var welcomePage: some View {
        VStack(spacing: normalizeHeight(24)) {
            Spacer()

            // #485: erişilebilirlik metin boyunda (AX1) yer yazıya kalır — amblem 220 → 150; yazılar küçülmez. Yine
            // sığmazsa sayfa kayar (`sayfaKabi`).
            Image("cryptohighway")
                .resizable()
                .scaledToFit()
                .frame(width: normalizeHeight(amblemBoyu), height: normalizeHeight(amblemBoyu))

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("onboarding.s1.eyebrow"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.bolum)

                // #485 (TF AX1 TR 402 pt «CryptoHighw…»): marka adı kesilmez, küçülmez, harf ortasından bölünmez.
                // Tek satır doğal eninde sığmazsa adın kendi sınırından (Crypto | Highway) iki satır; yazım aynı.
                ViewThatFits(in: .horizontal) {
                    markaAdi(Text("CryptoHighway"))
                    VStack(spacing: 0) {
                        markaAdi(Text(verbatim: "Crypto"))
                        markaAdi(Text(verbatim: "Highway"))
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(AppLocale.t("a11y.brand.mark"))
                .accessibilityAddTraits(.isHeader)

                // Plan §60 PASS 11 — "Build" not "Forge" (TR fallback'i önler).
                Text(AppLocale.t("onboarding.s1.tagline"))
                    .font(.inter(16, weight: .medium))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // ─────────────────────────────────────────────────────────────
            // 🔴 ÜÇ VAAT BURAYA TAŞINDI (2026-08-17) — NUMUNE, ölçüm sonucu.
            //
            // ÖLÇÜLDÜ: bu ekrana %100 varıyor ama **%95 buradan ATLIYOR**
            // (atlayanların %82'si tam bu panelde) ve ekran medyan **26 sn**
            // tutuyor. Yani külliyatın AN-0'da özenle yazdığı üç eşik-oynatan
            // vaat — LFA (panel 1) · disiplin (panel 2) · kimlik (panel 4) —
            // oyuncuların ~%5'ine ulaşıyordu. Vaat, kimsenin gitmediği yerde
            // duruyordu.
            //
            // Motor hükmü (referans/24 §3.4): Seviye 1→4 sıkıştırması ANLATARAK
            // değil olur; üç ekran yerine ÜÇ SATIR. §7 karar yükü: üçten fazla
            // seçenek kesilir — üç vaat, tek ekran, tek eylem.
            //
            // ⚠ TEK DEĞİŞKEN: yalnız İÇERİĞİN YERİ değişti. Paneller DURUYOR
            // (transform-don't-delete), CTA/Skip yapısı DOKUNULMADI — yoksa
            // sonraki ölçümde neyin işe yaradığı okunamazdı.
            VStack(spacing: normalizeHeight(4)) {
                Text(AppLocale.t("onboarding.s1.promise.lfa"))
                Text(AppLocale.t("onboarding.s1.promise.discipline"))
                Text(AppLocale.t("onboarding.s1.promise.identity"))
            }
            .font(.inter(14, weight: .medium))
            .foregroundStyle(Color.rdlMetin.opacity(0.9))
            .multilineTextAlignment(.center)
            .padding(.horizontal, normalizeWidth(24))
            .fixedSize(horizontal: false, vertical: true)

            // Konumlama cümlesi (§4.5 ADIM 2 kararı) + SIMULATED çerçevesi.
            // Güven eşiği bu ekranda ZATEN 7/10 — o yüzden cümle korunur,
            // yalnız kanonik hâline getirilir.
            Text(AppLocale.t("onboarding.s1.position"))
                .font(.inter(13, weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    /// #485: AX1'de sayfa ekrana sığmayınca SwiftUI dikey yer için yazıları tek satıra ezip «…» ile kesiyordu (marka
    /// adı iki satıra inince slogan «Streak'ini bü…»). Sayfa içeriği sığarsa eskisi gibi ortada durur (en az sayfa boyu),
    /// sığmazsa dikey kayar; hiçbir yazı ezilmez, küçülmez.
    private func sayfaKabi<Icerik: View>(@ViewBuilder _ icerik: () -> Icerik) -> some View {
        let govde = icerik()
        return GeometryReader { g in
            ScrollView(.vertical) {
                govde
                    .frame(maxWidth: .infinity, minHeight: g.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }

    /// #485: marka adının tek parçası — doğal eninde tek satır (`fixedSize`), satır sınırı / ölçek tabanı yok.
    private func markaAdi(_ metin: Text) -> some View {
        metin
            .font(.inter(32, weight: .bold))
            .foregroundStyle(Color.brandCyan)
            .fixedSize()
    }

    // MARK: - Page 2: LFA Core

    private var lfaPage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "scope")
                .font(.system(size: normalize(80), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.tierParagon],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("onboarding.s2.eyebrow"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.bolum)

                Text(AppLocale.t("lfa.name"))
                    .font(.inter(24, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(AppLocale.t("onboarding.s2.subtitle"))
                    .font(.inter(14, weight: .medium))
                    .foregroundStyle(Color.brandCyan)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                onboardingPoint(icon: "hand.tap.fill", color: Color.brandCyanHex, text: AppLocale.t("onboarding.point.combo.tapSwipe"))
                onboardingPoint(icon: "bolt.trianglebadge.exclamationmark.fill", color: Color.brandAmberHex, text: AppLocale.t("onboarding.point.combo.chain"))
                onboardingPoint(icon: "star.fill", color: Color.brandGoldHex, text: AppLocale.t("onboarding.point.combo.complete"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(24))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 3: Streak

    private var streakPage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "flame.fill")
                .font(.system(size: normalize(80), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.brandRed],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("onboarding.s3.eyebrow"))
                    .foregroundStyle(Color.tierAncient.opacity(0.85))
                    .rdlYazi(.bolum)

                Text(AppLocale.t("onboarding.s3.title"))
                    .font(.inter(24, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(AppLocale.t("onboarding.s3.subtitle"))
                    .font(.inter(14, weight: .medium))
                    .foregroundStyle(Color.tierAncient)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                onboardingPoint(icon: "calendar", color: Color.tierAncientHex, text: AppLocale.t("onboarding.point.streak.showUp"))
                onboardingPoint(icon: "chart.line.uptrend.xyaxis", color: Color.brandCyanHex, text: AppLocale.t("onboarding.point.streak.multiplies"))
                onboardingPoint(icon: "exclamationmark.triangle.fill", color: Color.brandRedHex, text: AppLocale.t("onboarding.point.streak.miss"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(24))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 4: Forge

    private var forgePage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: normalize(80), weight: .light))
                // Yeni oyuncu henüz hiçbir şey kazanmamışken brandGold yakılmaz
                // (kazanılan-yalnız kanonu); token seremoni/relic katına rezerve.
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.tierParagon],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("onboarding.forge.eyebrow"))
                    .foregroundStyle(Color.tierAncient.opacity(0.85))
                    .rdlYazi(.bolum)

                Text(AppLocale.t("onboarding.quantumReforge"))
                    .font(.inter(24, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(AppLocale.t("onboarding.forge.subtitle"))
                    .font(.inter(14, weight: .medium))
                    .foregroundStyle(Color.tierAncient)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // i18n:[K] — TIER MERDİVENİ: dördü de F3.1 [K] listesinde.
                onboardingPoint(icon: "arrow.up.circle.fill", color: Color.tierAncientHex, text: "Standard → Paragon → Ancient → Primal Ancient")
                onboardingPoint(icon: "checkmark.seal.fill", color: Color.brandCyanHex, text: AppLocale.t("onboarding.point.forge.guaranteed"))
                onboardingPoint(icon: "percent", color: Color.brandBlueHex, text: AppLocale.t("onboarding.point.forge.probability"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(24))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 5: Final / Dive In

    // The Oath — kader-seçim töreni: üç doktrin dünyası birer birer belirir; her
    // biri accent'i + creed'i ile. KİLİTLİ ("EARN" — grant YOK, brandGold dokunulmaz).
    // İlk hissedilen şey: "birileri olmak üzereyim."
    private var finalPage: some View {
        VStack(spacing: normalizeHeight(16)) {
            Spacer(minLength: normalizeHeight(8))

            VStack(spacing: normalizeHeight(6)) {
                Text(AppLocale.t("onboarding.s4.eyebrow"))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.bolum)
                Text(AppLocale.t("onboarding.s4.title"))
                    .font(.inter(24, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .opacity(oathRevealed ? 1 : 0)
            .animation(RDLMotion.honest(RDLMotion.arrive), value: oathRevealed)

            VStack(spacing: normalizeHeight(12)) {
                doctrineBand(.bushido, index: 0)
                doctrineBand(.tempest, index: 1)
                doctrineBand(.tetsu, index: 2)
            }
            .padding(.horizontal, normalizeWidth(20))
            .padding(.top, normalizeHeight(6))

            Text(AppLocale.t("onboarding.oath.note"))
                .font(.inter(11, weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(4))
                .opacity(oathRevealed ? 1 : 0)
                .animation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.6), value: oathRevealed)

            Spacer(minLength: normalizeHeight(8))
        }
        .padding(.horizontal, normalizeWidth(20))
        .onAppear {
            var t = Transaction(); t.disablesAnimations = true
            withTransaction(t) { oathRevealed = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { oathRevealed = true }
        }
    }

    // MARK: - The Oath: doktrin dünya bandı (kilitli, kazanılacak)

    private func doctrineBand(_ set: IdentitySet, index: Int) -> some View {
        let c = DoctrineAtmosphere.palette(set)
        let motif: String = {
            switch set {
            case .bushido: return "circle"          // ensō
            case .tempest: return "bolt.fill"       // şimşek
            case .tetsu:   return "hammer.fill"     // örs
            }
        }()
        return HStack(spacing: normalizeWidth(12)) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [set.accent.opacity(0.35), .clear], center: .center, startRadius: 0, endRadius: normalize(26)))
                Image(systemName: motif)
                    .font(.system(size: normalize(20), weight: .bold))
                    .foregroundStyle(set.accent)
                    .shadow(color: set.accent.opacity(0.6), radius: normalize(6))
            }
            .frame(width: normalize(50), height: normalize(50))

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(set.title)
                    .font(.monoOlcekli(normalize(14), relativeTo: .headline, weight: .black))
                    .foregroundStyle(set.accent)
                    .tracking(2)
                Text(set.doctrineLine)
                    .font(.inter(11, weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)

            // 🔴 `Text("EARN")` SİLİNDİ (2026-08-21, envanter [150]).
            // İki sebep: (a) HAM İNGİLİZCE ve anahtarsızdı — TR oyuncu kartta
            // "EARN" okuyordu; (b) TEKRARDI: aynı sayfanın eyebrow'u zaten
            // `onboarding.s4.eyebrow` ile "THREE PATHS · EARN ONE" / "ÜÇ YOL ·
            // BİRİNİ KAZAN" diyor (bu görünümün 337. satırı).
            // Kilit glifi mesajı tek başına taşıyor; bilgi GİZLENMESİN diye
            // ekran okuyucuya açık etiket verildi ("gizleme değil, basmama").
            Image(systemName: "lock.fill")
                .font(.system(size: normalize(8)))
                .accessibilityLabel(AppLocale.t("onboarding.s4.locked.a11y"))
                .foregroundStyle(set.accent.opacity(0.75))
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .background(Capsule().strokeBorder(set.accent.opacity(0.4), lineWidth: 1))
        }
        .padding(normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16), style: .continuous)
                .fill(LinearGradient(colors: [c.mid.opacity(0.95), c.bottom.opacity(0.75)], startPoint: .leading, endPoint: .trailing))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16), style: .continuous)
                        .strokeBorder(set.accent.opacity(0.28), lineWidth: 1)
                )
        )
        .shadow(color: set.accent.opacity(0.18), radius: normalize(10))
        // Sıralı reveal — dünyalar birer birer belirir.
        .opacity(oathRevealed ? 1 : 0)
        .offset(y: oathRevealed ? 0 : normalize(18))
        .animation(.spring(response: 0.55, dampingFraction: 0.82).delay(Double(index) * 0.18 + 0.1), value: oathRevealed)
    }

    // MARK: - Helper: Bullet Point Row

    private func onboardingPoint(icon: String, color: String, text: String) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .semibold))
                .foregroundStyle(Color(hex: color))
                .frame(width: normalize(28))
            // Hüküm süpürmesi: literal String localize edilmiyordu — anahtar
            // lookup'ına çevrildi (anahtar yoksa EN literal aynen görünür).
            Text(LocalizedStringKey(text))
                .font(.inter(14, weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    Onboarding()
}
