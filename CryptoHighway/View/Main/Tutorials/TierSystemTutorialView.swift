//
//  TierSystemTutorialView.swift
//  CryptoHighway
//
//  Equipment & Tier system tutorial. Standard / Paragon / Ancient /
//  Primal Ancient — internal level encoding + display rules + tier
//  promotion mechanics.
//
//  Plan §29 — onboarding gap: a fresh player sees "Ancient +1
//  Keyboard" and "Paragon Keyboard" without context. This page makes
//  the progression mental model explicit.
//

import SwiftUI

struct TierSystemTutorialView: View {
    @Environment(\.dismiss) private var dismiss

    /// Ç10 — "Forge'u aç" ilerleten aksiyonu. ORTAK anahtar
    /// (`forge.tut.footer.cta.open`); ForgeTutorial'ın "Forge'a dön"u ile aynı
    /// aile, aynı hedef, tek isim.
    ///
    /// EnvironmentObject DEĞİL, kapanış: sheet sınırında environment
    /// propagasyonuna güvenilmez ve eksik enjeksiyon ÇALIŞMA ZAMANI çökmesidir
    /// (IdentityClaim'de bugün yaşandı). Rota veremeyen çağıran `nil` geçer →
    /// buton HİÇ ÇİZİLMEZ. Ölü kontrol yasağı: gitmeyen bir buton olmaz.
    var onOpenForge: (() -> Void)? = nil

    private let tiers: [TierExample] = [
        // Ç2 — CANLI YALAN DÜZELDİ (2026-08-12, ADIM 3): Standard kartı
        // "no sacrifice required" diyordu. Sunucu bunun tersini söylüyor:
        // `refinement.service.ts:220-228` feda YA DA Copy Scroll yoksa
        // `SACRIFICE_REQUIRED` fırlatır; `:259-268` Standard'da fedanın
        // TAM AYNI seviyede olmasını şart koşar. Yani Standard'ın "kolay"
        // olan yanı şans (%100), bedel değil. Oyuncu bunu ancak butona
        // bastıktan sonra öğreniyordu.
        TierExample(
            name: "Standard",
            rangeKey: "tier.tut.standard.range",
            // AYRIK ve bilinçli: `ItemTier.standard.nameColor` BEYAZdır — o renk
            // koyu kart üstünde eşya ADI için doğrudur, merdivenin EN ALT
            // basamağı için değil (beyaz en yüksek basamak gibi okunur).
            // Burada rol "en alt rung" olduğu için token `brandMuted`.
            color: .brandMuted,
            backgroundColor: Color.kademeZeminStandartHex,
            descriptionKey: "tier.tut.standard.desc",
            exampleKey: "tier.tut.standard.example"
        ),
        TierExample(
            name: "Paragon",
            rangeKey: "tier.tut.paragon.range",
            color: ItemTier.paragon.nameColor,
            backgroundColor: Color.kademeZeminParagonHex,
            descriptionKey: "tier.tut.paragon.desc",
            exampleKey: "tier.tut.paragon.example"
        ),
        TierExample(
            name: "Ancient",
            rangeKey: "tier.tut.ancient.range",
            color: ItemTier.ancient.nameColor,
            backgroundColor: Color.kademeZeminAncientHex,
            descriptionKey: "tier.tut.ancient.desc",
            exampleKey: "tier.tut.ancient.example"
        ),
        TierExample(
            name: "Primal Ancient",
            rangeKey: "tier.tut.primal.range",
            color: ItemTier.primalAncient.nameColor,
            backgroundColor: Color.kademeZeminPrimalHex,
            descriptionKey: "tier.tut.primal.desc",
            exampleKey: "tier.tut.primal.example"
        ),
    ]

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        heroBlock
                        tiersList
                        promotionRules
                    }
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text(LocalizedStringKey("tier.tut.title"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
            // his:[YOK] — eğitim sheet'i kapatma.
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(Color.rdlMetin.opacity(0.5))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    private var heroBlock: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [ItemTier.paragon.nameColor, ItemTier.primalAncient.nameColor],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .padding(.top, normalizeHeight(12))

            Text(LocalizedStringKey("tier.tut.hero.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(LocalizedStringKey("tier.tut.hero.desc"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))
        }
    }

    private var tiersList: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(LocalizedStringKey("tier.tut.ladder.header"))
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.4))
                .tracking(1.5)
                .padding(.horizontal, normalizeWidth(16))

            ForEach(tiers, id: \.name) { tier in
                tierCard(tier)
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    private func tierCard(_ tier: TierExample) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(tier.color.opacity(0.18))
                        .frame(width: normalize(48), height: normalize(48))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .stroke(tier.color, lineWidth: 2)
                        )
                    Text(tier.name.prefix(1))
                        .font(.inter(normalize(20), weight: .black))
                        .foregroundStyle(tier.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.name)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(tier.color)
                    Text(LocalizedStringKey(tier.rangeKey))
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.55))
                        .tracking(0.5)
                }
                Spacer()
            }

            Text(LocalizedStringKey(tier.descriptionKey))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: normalize(11)))
                    .foregroundStyle(tier.color.opacity(0.7))
                Text(LocalizedStringKey(tier.exampleKey))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.5))
            }
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: tier.backgroundColor).opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(tier.color.opacity(0.25), lineWidth: 1)
                )
        )
    }

    private var promotionRules: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(LocalizedStringKey("tier.tut.rules.header"))
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.4))
                .tracking(1.5)

            ruleRow(
                icon: "arrow.up.right.circle.fill",
                // SAPMA DÜZELDİ (RDL DALGA-3): satır "Standard +9 → Paragon +0"
                // diyor, yani hedef PARAGON. Renk `F97316`ydı — hiçbir tier'in
                // `nameColor`ı değil (o değer `Color.tierAncient` token'ı, ve
                // `ItemTier.ancient` bile FB923C kullanıyor). Aşağıdaki üç kural
                // hedef tier'in rengini taşırken bu biri taşımıyordu: merdiveni
                // öğrenen oyuncu Paragon'u kartta MAVİ, kuralda TURUNCU görüyordu.
                color: ItemTier.paragon.nameColor,
                titleKey: "tier.tut.rule.paragon.title",
                descKey: "tier.tut.rule.paragon.desc"
            )
            ruleRow(
                icon: "arrow.up.right.circle.fill",
                color: ItemTier.ancient.nameColor,
                titleKey: "tier.tut.rule.ancient.title",
                descKey: "tier.tut.rule.ancient.desc"
            )
            ruleRow(
                icon: "arrow.up.right.circle.fill",
                color: ItemTier.primalAncient.nameColor,
                titleKey: "tier.tut.rule.primal.title",
                descKey: "tier.tut.rule.primal.desc"
            )
            ruleRow(
                icon: "lock.fill",
                color: .brandMuted,   // kilitli/tavan — tier değil DURUM rengi
                titleKey: "tier.tut.rule.max.title",
                descKey: "tier.tut.rule.max.desc"
            )
            // BEŞİNCİ KURAL (ADIM 3): dört kural da BASAMAKLARI anlatıyordu;
            // hiçbiri, her basamağın önünde duran kapıdan söz etmiyordu.
            // RefineMaster eksikse yukarıdaki dört kuralın hiçbiri yürümez —
            // oyuncu bunu ancak ölü Forge butonuna bakarken öğreniyordu.
            ruleRow(
                icon: "key.fill",
                color: .brandCyan,    // kapı/anahtar — tier değil SİSTEM rengi
                titleKey: "tier.tut.rule.refinemaster.title",
                descKey: "tier.tut.rule.refinemaster.desc"
            )
            // K-D — kapanış satırı: merdivenin tırmanıldığı yer adıyla anılır.
            Text(LocalizedStringKey("tier.tut.footer.line"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.5))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, normalizeHeight(6))

            // …ve o yere GİDEN aksiyon. Cümle tek başına bir tetikleyici
            // değildir (§6): "tek bir yerde tırmanılır" diyorsan o yeri
            // açacaksın.
            if let onOpenForge {
                Button {
                    hapticFeedback()
                    onOpenForge()
                } label: {
                    Text(LocalizedStringKey("forge.tut.footer.cta.open"))
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(Color.brandCyan)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .stroke(Color.brandCyan.opacity(0.45), lineWidth: 1)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(8))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func ruleRow(icon: String, color: Color, titleKey: String, descKey: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .semibold))
                .foregroundStyle(color)
                .frame(width: normalize(28))
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(LocalizedStringKey(titleKey))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(LocalizedStringKey(descKey))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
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

/// Alanlar artık nokta-ANAHTAR taşır (ham dize değil) — merdiven metni
/// F3.3 gereği `LocalizedStringKey` olarak basılır. `name` [K] kalır:
/// Standard/Paragon/Ancient/Primal Ancient kanonik tier adlarıdır.
private struct TierExample {
    let name: String
    let rangeKey: String
    /// RDL DALGA-3: hex STRING değil `Color`. Merdiveni ÖĞRETEN ekran,
    /// merdivenin renklerini kendi kopyasından çiziyordu — kaynak
    /// (`ItemTier.nameColor`) değişirse burası sessizce yanlış öğretirdi.
    let color: Color
    let backgroundColor: String
    let descriptionKey: String
    let exampleKey: String
}

#Preview { TierSystemTutorialView() }
