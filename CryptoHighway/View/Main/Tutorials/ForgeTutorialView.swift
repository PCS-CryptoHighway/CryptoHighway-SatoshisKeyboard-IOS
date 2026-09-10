//
//  ForgeTutorialView.swift
//  CryptoHighway
//
//  Dedicated Quantum Forge tutorial. Reachable from TutorialHubView.
//  Apple gambling defense (plan §26 + §35) — explains the deterministic
//  100% guaranteed path BEFORE the player commits resources.
//

import SwiftUI

struct ForgeTutorialView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        heroBlock
                        // ÖNCE KAPI (2026-08-12, ADIM 3): RefineMaster kapısı
                        // eskiden 3. bölümün ortasında bir satırdı; oysa maliyet
                        // ve oran hesabının HİÇBİRİ o kapı geçilmeden anlam
                        // taşımıyor. Sıra oyuncunun yaşadığı sıraya çevrildi.
                        sectionView(titleKey: "forge.tut.gate.title", subtitleKey: "forge.tut.gate.subtitle", items: [
                            ("lock.fill", Color.brandMutedHex, "forge.tut.gate.row.title", "forge.tut.gate.desc"),
                        ])
                        sectionView(titleKey: "forge.tut.cost.title", subtitleKey: "forge.tut.cost.subtitle", items: [
                            // PARA İŞARETİ (P1XSymbol.swift) — "P1X cost"
                            // satırının ikonu dollarsign.circle.fill idi:
                            // gerçek para YOK, dolar glifi de olmamalı.
                            // x.circle.fill = P1X'in kendi harfi.
                            ("x.circle.fill", Color.brandCyanHex, "forge.tut.cost.p1x.title", "forge.tut.cost.p1x.desc"),
                            ("circle.grid.cross.fill", Color.brandGoldHex, "forge.tut.cost.gold.title", "forge.tut.cost.gold.desc"),
                        ])
                        sectionView(titleKey: "forge.tut.rate.title", subtitleKey: "forge.tut.rate.subtitle", items: [
                            ("percent", Color.brandBlueHex, "forge.tut.rate.base.title", "forge.tut.rate.base.desc"),
                            ("checkmark.seal.fill", Color.brandCyanHex, "forge.tut.rate.sacrifice.title", "forge.tut.rate.sacrifice.desc"),
                            ("scroll.fill", Color.brandAmberHex, "forge.tut.rate.boost.title", "forge.tut.rate.boost.desc"),
                        ])
                        sectionView(titleKey: "forge.tut.path.title", subtitleKey: "forge.tut.path.subtitle", items: [
                            ("crown.fill", Color.brandRedHex, "forge.tut.path.math.title", "forge.tut.path.math.desc"),
                            ("arrow.up.circle.fill", Color.tierAncientHex, "forge.tut.path.transition.title", "forge.tut.path.transition.desc"),
                        ])
                        // KAYIP LİSTESİ ARTIK TAM (ADIM 3, en zayıf eşik).
                        // Eski liste "Materials burned: Sacrifice + Boost Scrolls"
                        // diyordu — P1X ve GOLD'dan HİÇ söz etmiyordu. Oysa ikisi
                        // de zardan ÖNCE alınıyor ve ıskada geri gelmiyor
                        // (`refinement.service.ts:336-362` → `:370` → `:395-408`).
                        // Kaybın yarısını yazmak, kaybı gizlemenin kibar hâlidir.
                        sectionView(titleKey: "forge.tut.fail.title", subtitleKey: "forge.tut.fail.subtitle", items: [
                            ("minus.circle.fill", Color.brandRedHex, "forge.tut.fail.spent.title", "forge.tut.fail.spent.desc"),
                            ("flame.fill", Color.tierAncientHex, "forge.tut.fail.burned.title", "forge.tut.fail.burned.desc"),
                            ("shield.fill", Color.brandCyanHex, "forge.tut.fail.preserved.title", "forge.tut.fail.preserved.desc"),
                        ])
                        // İÇ NOT EKRANDAN ÇIKTI (ADIM 3). Bölüm başlığı
                        // "Compliance / Apple gambling defense" idi ve son satırı
                        // "17+ rating + flag · Simulated Gambling flagged in App
                        // Store" diyordu. İkisi de OYUNCUYA değil App Review'a
                        // yazılmış cümlelerdi; oyuncu ekranında savunma refleksi
                        // gibi okunuyor ve anlatılanın güvenilirliğini düşürüyordu.
                        // Derecelendirme satırı mağaza sayfasına ait; buradan iner.
                        sectionView(titleKey: "forge.tut.transparency.title", subtitleKey: "forge.tut.transparency.subtitle", items: [
                            ("eye.fill", Color.brandBlueHex, "forge.tut.transparency.rate.title", "forge.tut.transparency.rate.desc"),
                            ("checkmark.shield.fill", Color.brandCyanHex, "forge.tut.transparency.determinism.title", "forge.tut.transparency.determinism.desc"),
                            ("banknote", Color.brandMutedHex, "forge.tut.transparency.currency.title", "forge.tut.transparency.currency.desc"),
                        ])
                        // K-D — ÇIKIŞI OLAN KAPANIŞ. Sayfanın tek çıkışı sağ
                        // üstteki X'ti (§6: tetikleyen öğe satırı boş kalamaz).
                        footerBlock
                    }
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    /// Kapanış — sayfanın arkasında Forge zaten açık; çıkış onu ADIYLA anar.
    private var footerBlock: some View {
        VStack(spacing: normalizeHeight(10)) {
            Text(LocalizedStringKey("forge.tut.footer.line.forge"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .multilineTextAlignment(.center)

            Button {
                hapticFeedback()
                dismiss()
            } label: {
                Text(LocalizedStringKey("forge.tut.footer.cta.back"))
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Color.brandCyan)
                    .padding(.horizontal, normalizeWidth(22))
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(Color.brandCyan.opacity(0.45), lineWidth: 1)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
        .padding(.top, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var header: some View {
        HStack {
            Text(LocalizedStringKey("forge.tut.title"))
                .font(.inter(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Spacer()
            // his:[YOK] — eğitim sheet'i kapatma.
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    private var heroBlock: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.brandGold],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .padding(.top, normalizeHeight(12))

            Text(LocalizedStringKey("forge.tut.hero.title"))
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(LocalizedStringKey("forge.tut.hero.desc"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
        }
    }

    /// F3.3 — başlık/gövde nokta-anahtarla gelir ve `LocalizedStringKey`
    /// olarak basılır; `NSLocalizedString` in-app dil değişimine cevap vermez.
    private func sectionView(titleKey: String, subtitleKey: String, items: [(String, String, String, String)]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(titleKey))
                    .font(.inter(normalize(18), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(LocalizedStringKey(subtitleKey))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            ForEach(items, id: \.2) { item in
                tutorialRow(icon: item.0, color: item.1, titleKey: item.2, descKey: item.3)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func tutorialRow(icon: String, color: String, titleKey: String, descKey: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            ZStack {
                Circle()
                    .fill(Color(hex: color).opacity(0.15))
                    .frame(width: normalize(40), height: normalize(40))
                Image(systemName: icon)
                    .font(.system(size: normalize(18), weight: .semibold))
                    .foregroundStyle(Color(hex: color))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(titleKey))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(LocalizedStringKey(descKey))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }
}

#Preview { ForgeTutorialView() }
