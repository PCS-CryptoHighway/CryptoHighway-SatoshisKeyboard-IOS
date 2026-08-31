//
//  EVView.swift
//  CryptoHighway
//
//  EV — yeni anatominin KÖK ekranı (X modeli).
//
//  NE OLDUĞU: Uygulamanın açıldığı yer. Dojo'nun EŞİĞİ.
//  NE OLMADIĞI: Dashboard. Menü. Karşılama koridoru.
//
//  DOKTRİN (anatomi kararı, 2026-08-29 — HUKUM-DEFTERI T8/T9):
//    Kanonik hüküm `LFA( ItemTerminal( CryptoMarket ) )` iç içe kapsama emreder.
//    Paralel sekme mimarisi bunu çiğniyordu. X modeli çözer: TEK KÖK + içeriden
//    varma. EV o tek kök. Matruşka buradan delinir:
//        EV → ODA(H0) → TERMINAL(H1) → MARKET(H2)
//
//  DÖRT KATMAN (sıralama his kararıdır, keyfi değil):
//    1. ReaderStage   — usta NEZARET EDİYOR (beklemiyor). Sahne geride.
//    2. Kimlik şeridi — kim olduğun, tek satır. Avatar = çekmece kapısı.
//    3. TME şeridi    — irade EYLEMİN ÜSTÜNDE durur, onu ezmeden.
//    4. Oynanabilir kart — DOMİNANT. Navigasyon kartı DEĞİL: ilk dokunuş SAYILIR.
//
//  EV'İN TEK YASASI (DOKUNULMAZ #3): buraya quest/PnL/market kartı/teklif rayı
//  SIZAMAZ. Sızdığı gün EV, Activity'nin hatasını tekrarlar ve dashboard olur.
//  Oyuncu uygulamayı açtığında bir PANOYA değil, bir ODAYA girmelidir.
//
//  BU ADIMDA YOK (A.2-A.4'ün işi): tek tuş (ESC kuralı) · matruşka yönlendirme ·
//  kartın büyüyerek ODA'ya dönüşmesi. EV burada TEK BAŞINA AYAKTA DURAN ekran.
//
//  MÜHÜR 2026-08-29 — `EVView` bugün YALNIZ kendi #Preview'undan doğuyor: bu
//  ölü kod değil, SIRASI GELMEMİŞ kök. Rotası A.3'te (`MainFlowRouter` +
//  varsayılan iniş `.main`→EV) bağlanacak; A.1 yalnız ekranı DOĞURUR.
//  Silme değil dönüştürme ([[feedback_transform_dont_delete]]): kanıtı
//  `~/Documents/CryptoHighwayRaporlari/anatomi-tuvali/SPEC.md` §1 ve plan KUŞAK A.
//

import SwiftUI

struct EVView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var authVM: AuthViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    @EnvironmentObject private var lfaStore: LFAStore

    @ObservedObject private var pulse = PulseLedger.shared
    @ObservedObject private var tmVM = TrueMindViewModel.shared

    /// Çekmece tetiği — A.3'te MainTabView'ın `showSidebar` binding'ine bağlanır.
    /// Şimdilik yerel: EV tek başına ayakta dururken de avatar bir şey yapmalı.
    @Binding var showSidebar: Bool

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }

    /// Streak tek kaynaktan: HeaderView ile AYNI okuma (`signalProgress`).
    /// İki ekranın aynı sayıyı farklı yerden okuması ikiz-ekran sapmasıdır.
    private var streak: Int { signalVM.signalProgress?.currentStreak ?? 0 }

    /// TME şeridi YALNIZ sunucu açıkken çizilir. Karanlık sistemin yüzeyi olmaz —
    /// `TrueMindCard`'ın kendi kuralının aynısı (Components/TrueMind/TrueMindCard.swift:73).
    private var tmeAvailable: Bool { tmVM.home?.available == true }

    init(showSidebar: Binding<Bool> = .constant(false)) {
        self._showSidebar = showSidebar
    }

    var body: some View {
        ZStack {
            // 1 — SAHNE
            ReaderStage()

            VStack(spacing: 0) {
                // 2 — KİMLİK ŞERİDİ
                identityStrip
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(6))

                // 3 — TME ŞERİDİ (yoksa hiç çizilmez; kart yukarı yaslanır)
                if tmeAvailable {
                    tmeStrip
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                }

                // Usta yukarıda nezaret eder; kart aşağıda yaşar. Aradaki boşluk
                // dekor değil: sahnenin nefes aldığı yer (tuvaldeki dizilim).
                Spacer(minLength: normalizeHeight(40))

                // 4 — DOMİNANT OYNANABİLİR KART
                playableCard
                    .padding(.horizontal, normalizeWidth(16))

                Spacer(minLength: normalizeHeight(40))
            }
        }
        // EV kök yüzeydir: başlık taşımaz (zincir notasyonu derinlikte başlar).
        .onAppear { router.pageTitle = "" }
        // ÖLÇÜM ÇIPASI — UI testinin "iniş gerçekten EV mi" sorusunu SAYIYLA
        // değil BASARAK cevaplaması için. Görünmez; yalnız makine tutunur.
        //
        // ⚠ `children: .contain` ŞART: kimlik yalnız kaba yapışsın diye.
        // Onsuz kimlik BÜTÜN ÇOCUKLARA yayılıyor ve onların kendi kimliklerini
        // EZİYOR — ağaç dökümünde avatar da, ODAYA GİR de "ev.root" görünüyordu,
        // yani testler kapıları bulamıyordu. (Ölçmeseydim "kapı yok" derdim.)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("ev.root")

    }

    // MARK: - 2. Kimlik şeridi

    private var identityStrip: some View {
        HStack(spacing: normalizeWidth(10)) {
            // Avatar = ÇEKMECE KAPISI (X'in hesap menüsü deseni)
            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                withAnimation(RDLMotion.panel) { showSidebar = true }
            } label: {
                Avatar(imageName: authVM.user?.avatarUrl ?? "", frame: normalize(36))
                    .overlay(
                        Circle().stroke(accent.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.avatar")
            .accessibilityLabel(AppLocale.t("a11y.ev.drawer"))

            // Unvan / doktrin — kuşanmamışta da bir şey yazar (boş satır bırakılmaz).
            VStack(alignment: .leading, spacing: 1) {
                Text(worn?.title ?? "UNSWORN")
                    .font(.dmSans(normalize(13), weight: .semibold))
                    .kerning(1.4)
                    .foregroundStyle(worn == nil ? Color.brandMuted : accent)
                // KORUNAN EN — ThresholdGate'in kanonik kapı adı
                // ("THE HIGHWAY REMEMBERS YOU"). Çevrilmez: kapı adları sırayla
                // okununca tören metni olur. verbatim → strings_doctor muaf.
                Text(verbatim: "the highway remembers you")
                    .font(.dmSans(normalize(11), weight: .medium))
                    .foregroundStyle(Color.colorTextDark.opacity(0.6))
            }

            Spacer(minLength: 0)

            // Streak — ZERO LAW: 0 glifi basılmaz, "DAY ONE" denir.
            HStack(spacing: normalizeWidth(5)) {
                StreakBadgeView(streak: streak, size: normalize(18))
                Text(ZeroLaw.days(streak))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(Color.colorTextDark)
            }
            .padding(.horizontal, normalizeWidth(10))
            .padding(.vertical, normalizeHeight(5))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )

            // Zil — okunmamış varsa nokta.
            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                router.pushNotificationsScreen()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .foregroundStyle(.colorBlack.opacity(0.2))
                        .frame(width: normalize(34), height: normalize(34))
                    Image(systemName: "bell")
                        .font(.system(size: normalize(15), weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.85))
                        .frame(width: normalize(34), height: normalize(34))
                    if pulse.count(PulseCategory.accountManagement) > 0 {
                        Circle()
                            .foregroundStyle(Color.brand)
                            .frame(width: normalize(7), height: normalize(7))
                            .offset(x: -normalizeWidth(7), y: normalizeHeight(6))
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("a11y.ev.notifications"))

            // ALEV ROZETİ (hype bildirimi) — A.7 Deeds Feed gelene kadar GİZLİ.
            // Yer tutucu bırakılmadı: var olmayan şeyin ikonu yalandır.
        }
    }

    // MARK: - 3. TME şeridi

    private var tmeStrip: some View {
        Button {
            SFXManager.shared.playEnhanced(.tap, haptic: .light)
            router.pushDojoHome()
        } label: {
            HStack(spacing: normalizeWidth(10)) {
                Text("TME")
                    .font(.dmSans(normalize(12), weight: .bold))
                    .kerning(1.6)
                    .foregroundStyle(Color.colorTextDark.opacity(0.6))

                if let h = tmVM.home {
                    // Taban 1 — "The base is 1." Kart ile AYNI formatter:
                    // iki yüzey aynı sayıyı farklı basarsa ikiz-ekran sapması olur.
                    Text(verbatim: "WILL·" + TrueMind.floor1(h.state.willDays))
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(Color.colorTextDark)
                }

                Spacer(minLength: 0)

                // ASK satırı SUNUCUDAN gelir — istemci soru uydurmaz.
                Text(tmVM.home?.askLine ?? "")
                    .font(.dmSans(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.colorTextDark.opacity(0.6))

                Text(AppLocale.t("ev.tme.cta"))
                    .font(.dmSans(normalize(12), weight: .bold))
                    .kerning(1)
                    .foregroundStyle(Color.inkOnAccent)
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(5))
                    .background(Capsule().foregroundStyle(Color.brand))
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - 4. Oynanabilir kart

    private var playableCard: some View {
        VStack(spacing: normalizeHeight(10)) {
            // KART — InstantComboView. Bu bir navigasyon kartı DEĞİL:
            // ilk dokunuş combo BAŞLATIR ("First combo. It counts.").
            // Bileşen yazılmış, bitmiş ve bugüne kadar hiçbir ekranda mount
            // edilmemişti (tek referansı kendi #Preview'ıydı) — EV onu sahneye
            // çıkarır. Sıfırdan yazılmadı; yerine kondu.
            // 🔴 BURAYA `.fixedSize(horizontal: false, vertical: true)` KOYMAK
            // TÜM EKRANIN DOKUNUŞUNU KESİYOR (2026-08-30, ters bisect kanıtı:
            // çalışan bir ekranın kopyasına SADECE bu satır eklendi, anında öldü).
            // A.1'de metin binmesini önlemek için konmuştu; bedeli tüm ekranın
            // sağırlaşmasıydı. Metin binmesi KARTIN İÇİNDE çözülür.
            InstantComboView()

            // Bilinçli giriş kapısı — kart büyümesini (A.4) beklemeden de
            // odaya girebilmek için. Kart dokunuşu ile AYNI yere varır.
            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                router.pushLFA()
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("ev.enter.depth"))
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.5))
                    Spacer(minLength: 0)
                    Text(AppLocale.t("ev.enter.cta"))
                        .font(.dmSans(normalize(13), weight: .bold))
                        .kerning(1.2)
                        .foregroundStyle(Color.brand)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color.brand)
                }
                .padding(.horizontal, normalizeWidth(4))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.enterRoom")
        }
    }
}

#Preview {
    EVView()
        .environmentObject(MainFlowRouter())
}
