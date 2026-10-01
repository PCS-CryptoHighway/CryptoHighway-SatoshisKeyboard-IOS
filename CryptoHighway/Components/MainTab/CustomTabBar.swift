//
//  CustomTabBar.swift
//  CryptoHighway
//
//  MÜHÜR (Chrome Dalga 6, 2026-08-09) — ÇAĞRISIZ, SİLİNMEZ (transform-don't-
//  delete). KARAR: uygulama native TabView'da KALIR — badge, per-tab toolbar
//  ve erişilebilirlik bedava; LFA tap-zone korumaları ve 120Hz invariantı BU
//  yüzeye karşı ölçüldü (değiştirmek hepsini yeniden hak etmektir). Native'in
//  tek bedava kazancı alındı: currentTabTint worn-aksan (MainTabView).
//  Bu dosyada korunan şey render yolu değil BİLGİ: el yapımı tab bar'ın
//  anatomisi. İçindeki TabBarItem ise TERFİ ETTİ — app'teki el-yapımı segment
//  varyantlarının (DoctrineSegmented/UnderlinePicker/CustomSegmented) kanonik
//  öğesi ilan edildi; ilk benimseme adayı LFA Play navigator şeridi ve YALNIZ
//  cihazda önce/sonra HUD okumasıyla land edilir (Dalga-5 karne oturumu).
//
import SwiftUI

private let tabSelectedColor = Color.brandTunes400

struct NewCustomTabBar: View {
    @Binding var selectedTab: BottomTab
    let activePage: PageContext

    /// Kuşanılan doktrin kimliği (STILL HAND / STORMBORN / UNBROKEN).
    /// Seçili tab bunun accent'iyle "senin" hissi verir — kuşanılmamışsa nil → nötr.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var wornAccent: Color? { IdentitySet(rawValue: identityLineRaw)?.accent }

    var onTapActivity: () -> Void
    var onTapMain: () -> Void
    var onTapPro: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
                .padding(.bottom, normalizeHeight(8))

            HStack(spacing: 0) {

                // 1. ACTIVITY (SOL) — asset image
                TabBarItem(
                    icon: "Logo",
                    title: "Activity",
                    isSystemImage: false,
                    isSelected: selectedTab == .activity,
                    wornAccent: wornAccent,
                    onTap: onTapActivity
                )

                // 2. MAIN CONTEXT (ORTA) — SF Symbol
                TabBarItem(
                    icon: "arrow.up.arrow.down",
                    title: activePage.title,
                    isSystemImage: true,
                    isSelected: selectedTab == .main,
                    wornAccent: wornAccent,
                    onTap: onTapMain
                )

                // 3. PRO (SAĞ) — SF Symbol
                TabBarItem(
                    icon: "chart.line.uptrend.xyaxis",
                    title: AppLocale.t("page.pro"),
                    isSystemImage: true,
                    isSelected: selectedTab == .pro,
                    wornAccent: wornAccent,
                    onTap: onTapPro
                )
            }
        }
        .background(
            Color.rdlDerinlik
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

struct TabBarItem: View {
    let icon: String
    let title: String
    let isSystemImage: Bool
    let isSelected: Bool
    /// Kuşanılan doktrinin accent'i. nil → nötr (mevcut brandTunes400 görünümü korunur).
    let wornAccent: Color?
    let onTap: () -> Void

    @State private var bounceCounter = 0
    /// Tek-atış bloom sürücüsü: seçilme anında 1'e snap → 0'a decay eder. repeatForever YOK.
    @State private var bloom: CGFloat = 0

    /// Seçili tab tint'i: doktrin kuşanıldıysa onun accent'i (MLBB main-hero presence),
    /// değilse mevcut nötr renk.
    private var selectedTint: Color { wornAccent ?? Color.brandCyan }

    var body: some View {
        Button(action: {
            hapticFeedback()
            onTap()
        }) {
            VStack(spacing: normalizeHeight(8)) {
                if isSystemImage {
                    Image(systemName: icon)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .symbolEffect(.bounce, value: bounceCounter)
                        .foregroundStyle(
                            isSelected ? selectedTint : Color.rdlMetin
                        )
                } else {
                    Image(icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(
                            isSelected ? selectedTint : Color.rdlMetin
                        )
                }

                Text(title)
                    .font(.inter(11, weight: .medium))
                    .foregroundStyle(
                        isSelected ? selectedTint : Color.rdlMetin
                    )
            }
            .frame(maxWidth: .infinity)
            // Doktrin accent underline — seçili + kuşanılmış durumda "senin" ışığı.
            // Overlay olduğu için layout'u kaydırmaz; kuşanılmamışsa hiç çizilmez (nötr korunur).
            .overlay(alignment: .bottom) {
                if isSelected, wornAccent != nil {
                    Capsule()
                        .fill(selectedTint)
                        .frame(
                            width: normalizeWidth(22),
                            height: normalizeHeight(2.5)
                        )
                        .scaleEffect(x: 1 + 0.35 * bloom, anchor: .center)
                        .opacity(0.85 + 0.15 * bloom)
                        .shadow(
                            color: selectedTint.glowShadow(),
                            radius: normalize(3 + 7 * bloom)
                        )
                        .offset(y: normalizeHeight(6))
                        .allowsHitTesting(false)
                }
            }
        }
        .onChange(of: isSelected) { _, newValue in
            if newValue {
                bounceCounter += 1
                triggerBloom()
            }
        }
        .onAppear {
            // Girişte zaten seçili main tab bir kez canlı gelsin (MLBB: lobide main'in parlar).
            if isSelected { triggerBloom() }
        }
    }

    /// Tek-atış doktrin-accent bloom: 1'e snap (animasyonsuz) → 0'a easeOut decay.
    /// Kuşanılmamışsa görünür öğe olmadığından no-op.
    private func triggerBloom() {
        guard wornAccent != nil else { return }
        bloom = 1
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
            bloom = 0
        }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.rdlDerinlik
            .ignoresSafeArea()

        NewCustomTabBar(selectedTab: .constant(.main), activePage: .terminal) {
            //
        } onTapMain: {
            //
        } onTapPro: {
            //
        }
    }
}
