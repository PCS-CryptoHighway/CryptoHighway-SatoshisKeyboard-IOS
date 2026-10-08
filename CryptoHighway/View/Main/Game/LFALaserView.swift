//
//  LFALaserView.swift
//  CryptoHighway
//
//  LFA Laser — passive income surface (memory glossary_lfa.md:
//  "LFALaser = pasif gelir"). Side-Navigator entry under Try-Train.
//
//  Visual rework (2026-04-26): user feedback "hava yok / minmalist
//  milyarder gibi yap". Refactored from 3-card sci-fi stack to a
//  minimalist hero + single harvest card + secondary equip CTA.
//  Bol whitespace + tek-renk accent (laser cyan) + monospaced HUD
//  numerals — Apple/Stripe/Linear aesthetic, not festival of cards.
//
//  Performance: pulse animation kaldırıldı (per-tick @State idle bütçesi
//  yiyordu). Static aura — hero ring + leaf icon yeterli.
//

import SwiftUI

struct LFALaserView: View {
    @StateObject private var tycoonVM = TycoonViewModel()
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    private static var accent: Color { Color.brandCyan }
    private static var textBright: Color { Color.rdlMetinYumusak }
    private static var textMuted: Color { Color.brandMuted }
    private static var bgEnd: Color { TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlZemin }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                // 2026-05-04 — LFA pages cross-page sticky pair-card.
                LFAModeStickyHeader(currentMode: .laser)

                // 2026-05-04 — Terminal pattern parite: StarfieldBackdrop ve
                // sarmalayan ZStack(.top) kaldırıldı. Sayfa tek tonlu
                // colorTabBar zemin + sticky pair + ScrollView { content }.
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(48)) {
                        heroSection
                            .padding(.top, normalizeHeight(40))

                        harvestCard

                        equipFooter

                        Spacer().frame(height: normalizeHeight(40))
                    }
                    // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (24pt → 16pt · 2026-09-15 · hüküm 21.233)
                    //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
                    //    içerik 8pt içeri kayıyordu.
                    .padding(.horizontal, normalizeWidth(16))
                }
            } // VStack
        }
        .navigationBarBackButtonHidden(false)
        .navigationTitle(AppLocale.t("lfa.laser.name"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            userVM.getUserWallet(forceRefresh: true)
        }
    }

    // MARK: - Hero (minimalist: ring + leaf + tek HUD title)

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(20)) {
            ZStack {
                Circle()
                    .stroke(Self.accent.opacity(0.18), lineWidth: 1)
                    .frame(width: normalize(140), height: normalize(140))

                Circle()
                    .stroke(Self.accent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(96), height: normalize(96))

                Image(systemName: "leaf.fill")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(Self.accent)
            }

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("lfa.laser.title"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    // Ryu Etkisi — yalnız üst eyebrow chrome doktrin renginde
                    // yanar; ring/leaf/harvest/claim = LFA mekaniği, Self.accent
                    // ile DONUK kalır. Kuşanma yoksa brandCyan bit-for-bit.
                    .foregroundStyle(Self.accent)
                    .tracking(3)

                Text(AppLocale.t("lfa.laser.yieldTitle"))
                    .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.textBright)
                    .tracking(0.5)

                // GERÇEK-DIŞI NEDENSELLİK SÖKÜLDÜ (2026-08-12, E-16).
                // Eski cümle "Masters you earned keep the laser burning ...
                // THEIR yield" diyordu. Sunucu (`tycoon.service.ts:8-52`)
                // TEK girdi kullanıyor: geçen süre —
                // `amount = floor(offlineHours * P1X_PER_HOUR)`. Kuşanılan
                // Master'lar, badge slotları, set tamamlama fonksiyona HİÇ
                // girmiyor. Yani item kuşanmak çıktıyı ZERRE değiştirmiyordu:
                // yerine getirilmeyen bir söz (Authenticity yasa-4).
                // 12 SAAT KALIYOR — o DOĞRU (`MAX_OFFLINE_HOURS = 12`).
                // Mekaniğe dokunulmadı; yalnız iddia gerçeğe indirildi.
                Text(LocalizedStringKey("lfa.laser.blurb"))
                    .font(.system(size: normalize(13), weight: .regular, design: .monospaced))
                    .foregroundStyle(Self.textMuted.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.top, normalizeHeight(4))

                oranSatiri
            }
        }
    }

    // MARK: - Oran satırı

    /// 📈 ORAN GÖRÜNÜR — "yoklukta da büyüme + ORANI GÖSTER" (derinlik ilke 6).
    ///
    /// ═══ NEDEN ══════════════════════════════════════════════════════════
    /// Referans ölçümü: *"dakika-başı oranlar ekranda yazılı (+1443/min);
    /// oran görünür olduğu için 'oranı yükselt' hedefi kendiliğinden doğuyor."*
    /// Bizde blurb 12 saatlik TAVANI söylüyordu ama **saatte ne kadar**
    /// biriktiğini hiç söylemiyordu: oyuncu dönüp 18.000.000 P1X görüyor ve
    /// nereden geldiğini bilmiyordu. Bir sayıyı göstermek ama kaynağını
    /// göstermemek, Authenticity yasa-1'in (GERÇEK) sınırında durmaktır.
    ///
    /// ⚠ SAYI SUNUCUDAN — burada SABİT YAZILMAZ. `TycoonHarvestResult`
    /// alanları opsiyoneldir: gelmezse satır **çizilmez** (eski sunucu ya da
    /// kısmi yanıt ekranı bozmaz). Sabit yazmak aynı gerçeğin iki kaynağı
    /// olurdu ve bu deponun kayıtlı kusur sınıfıdır.
    ///
    /// ⚠ DÜRÜST SINIR: bizde oranı YÜKSELTEN bir mekanik YOK (kuşanılan
    /// Master'lar çıktıya girmiyor — `tycoon.service.ts` tek girdi olarak
    /// geçen süreyi kullanıyor ve o yalan 2026-08-12'de zaten söküldü).
    /// O yüzden satır bir HEDEF değil bir AÇIKLAMA: "bu sayı buradan geliyor."
    @ViewBuilder
    private var oranSatiri: some View {
        if let r = tycoonVM.harvestResult, let oran = r.formattedRate {
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "arrow.up.right")
                    .font(.system(size: normalize(9), weight: .black))
                Text(String(format: AppLocale.t("lfa.laser.rate"), oran))
                    .monospacedDigit()
                if let tavan = r.maxHours {
                    Text(verbatim: "· " + SureBirimi.saat(Int(tavan)))
                        .monospacedDigit()
                        .opacity(0.6)
                }
            }
            .rdlYazi(.satir)
            .foregroundStyle(Self.accent.opacity(0.75))
            .padding(.top, normalizeHeight(6))
        }
    }

    // MARK: - Harvest Card (single, focused)

    private var harvestCard: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Status block — pre-claim hint OR result lines.
            if let result = tycoonVM.harvestResult, result.claimed {
                resultBlock(result: result)
            } else if tycoonVM.harvestResult?.claimed == false {
                // "Equip Masters and return" HİÇBİR ŞEYİ DEĞİŞTİRMİYORDU —
                // oyuncuyu sonuçsuz bir eyleme yolluyordu.
                statusLine(text: AppLocale.t("lfa.laser.status.none"))
            } else {
                // "1+ hour" YALANDI: sunucu eşiği `offlineHours < 0.01`,
                // yani 36 SANİYE (`tycoon.service.ts:22`). Oyuncuya bir saat
                // beklemesi söyleniyordu ve bunun hiçbir kod karşılığı yoktu —
                // üstelik geri dönüşü geciktiriyordu. Sayı UYDURULMAZ:
                // yanlış eşik yazmaktansa eşik hiç yazılmaz.
                statusLine(text: AppLocale.t("lfa.laser.status.ready"))
            }

            harvestButton

            if let error = tycoonVM.errorMessage {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text(error)
                        .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                }
                .foregroundStyle(Color.brandRed)
            }
        }
        .frame(maxWidth: .infinity)
        // 2026-05-04 — Terminal pair-card pattern parite (12pt corner +
        // .colorBlack.opacity(0.2) + 12pt all padding).
        .padding(normalizeWidth(12))
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle(cornerRadius: normalize(12))
    }

    private func statusLine(text: String) -> some View {
        Text(text)
            .font(.system(size: normalize(12), weight: .regular, design: .monospaced))
            .foregroundStyle(Self.textMuted.opacity(0.8))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private func resultBlock(result: TycoonHarvestResult) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            VStack(spacing: normalizeHeight(4)) {
                Text(AppLocale.t("lfa.laser.offlineHours"))
                    .foregroundStyle(Self.textMuted)
                    .rdlYazi(.satir)
                Text(verbatim: SureBirimi.saat(result.formattedHours))
                    .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.textBright)
            }

            Rectangle()
                .fill(Self.accent.opacity(0.18))
                .frame(height: 0.5)
                .padding(.horizontal, normalizeWidth(40))

            VStack(spacing: normalizeHeight(4)) {
                Text(AppLocale.t("lfa.laser.p1xEarned"))
                    .foregroundStyle(Self.textMuted)
                    .rdlYazi(.satir)
                Text("+\(result.formattedAmount)")
                    .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.accent)
                    .contentTransition(.numericText())
            }
        }
    }

    @ViewBuilder
    private var harvestButton: some View {
        // A · KAZANIM — biriken hasadı toplar; `.harvest` bu deponun hasat sesi.
        Button {
            SFXManager.shared.playEnhanced(.harvest, haptic: .successPop)
            tycoonVM.claimPassiveHarvest()
        } label: {
            HStack(spacing: 8) {
                if tycoonVM.isLoading {
                    ProgressView().tint(Color.rdlVurguUstu)
                } else {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: normalize(13), weight: .bold))
                    Text(AppLocale.t("lfa.laser.claim"))
                        .tracking(2)
                }
            }
            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
            .foregroundStyle(Color.rdlVurguUstu)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Self.accent)
            )
        }
        .buttonStyle(LFAPressStyle())   // 12.1 · merdiven
        .disabled(tycoonVM.isLoading)
    }

    // MARK: - Equip Footer (secondary, single line link)

    private var equipFooter: some View {
        // B · KÖPRÜ — Core ayarlarına.
        Button {
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            router.pushLFACoreSettings()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: normalize(11), weight: .semibold))
                Text(AppLocale.t("lfa.laser.manageEquipment"))
                    .rdlYazi(.bolum)
                Image(systemName: "arrow.right")
                    .font(.system(size: normalize(10), weight: .bold))
            }
            .foregroundStyle(Self.accent.opacity(0.85))
            .padding(.vertical, normalizeHeight(8))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
    }
}
