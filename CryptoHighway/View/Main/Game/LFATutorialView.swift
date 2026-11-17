//
//  LFATutorialView.swift
//  CryptoHighway
//

import SwiftUI

struct LFATutorialView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var router: MainFlowRouter

    // 2026-05-03 — LFA evrenine açılan sayfalar (info butonu sheet'inin
    // başında nav grid'i olarak gösterilir). Tap → sheet dismiss + delayed
    // push (Sidebar pattern: 0.3s gecikme dismiss animation'ı tamamlasın
    // sonra navigation push).
    private struct LFAPageEntry {
        let title: String
        let subtitle: String
        let icon: String
        let accentHex: String
        let push: (MainFlowRouter) -> Void
    }

    private var lfaPages: [LFAPageEntry] {
        [
            // lfa.tut.* lokalizasyonu (2026-08-16, derin-okuma OPEN kalemi):
            // başlıklar KANONİK AD [K] — EN literal kalır; alt yazılar [Ç].
            LFAPageEntry(
                title: AppLocale.t("lfa.hub.name"),
                subtitle: AppLocale.t("lfa.tut.nav.hub.sub"),
                icon: "flame.fill",
                accentHex: Color.brandAmberHex,
                push: { $0.pushStreakHub() }
            ),
            LFAPageEntry(
                title: AppLocale.t("lfa.equipment.name"),
                subtitle: AppLocale.t("lfa.tut.nav.equip.sub"),
                icon: "scope",
                accentHex: Color.brandCyanHex,
                push: { $0.pushLFACoreSettings() }
            ),
            LFAPageEntry(
                title: AppLocale.t("lfa.laser.name"),
                subtitle: AppLocale.t("lfa.tut.nav.laser.sub"),
                icon: "bolt.fill",
                accentHex: Color.brandBlueHex,
                push: { $0.pushLFALaser() }
            ),
            LFAPageEntry(
                title: AppLocale.t("page.quantumForge"),
                subtitle: AppLocale.t("lfa.tut.nav.forge.sub"),
                icon: "sparkles",
                accentHex: Color.brandPurpleHex,
                push: { $0.pushQuantumForge() }
            )
        ]
    }

    // tutorialImages array kaldırıldı — Assets.xcassets'te `lfa_tutorial_1..4`
    // resimleri YOKTU; carousel her açılışta 4 boş frame + console'a "No image
    // named lfa_tutorial_X" warn'u atıyordu. Tutorial zaten 7 sectionlu detaylı
    // anlatımla yeterli; carousel placeholder'sız Apple/Stripe-grade minimalism.

    // Plan §60 PASS 8 (2026-04-27) — Text polish: tüm description'lar
    // kısaltıldı, tekrar/gereksiz uzunluk temizlendi. Tutorial netliği
    // korunur; kelime sayısı yarıya iner. Brand: kısa, mono-friendly.
    private let sections: [TutorialSection] = [
        TutorialSection(
            title: AppLocale.t("lfa.tut.basics.title"),
            subtitle: AppLocale.t("lfa.tut.basics.sub"),
            items: [
                TutorialItem(icon: "hand.tap.fill", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.basics.tap.t"), description: AppLocale.t("lfa.tut.basics.tap.d")),
                TutorialItem(icon: "hand.draw.fill", color: Color.tierParagonHex, title: AppLocale.t("lfa.tut.basics.swipe.t"), description: AppLocale.t("lfa.tut.basics.swipe.d")),
                TutorialItem(icon: "bolt.fill", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.basics.combo.t"), description: AppLocale.t("lfa.tut.basics.combo.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.chain.title"),
            subtitle: AppLocale.t("lfa.tut.chain.sub"),
            items: [
                // Ultimate/Omegatsu başlıkları [K] — kazanılmış hamle adları.
                TutorialItem(icon: "bolt.trianglebadge.exclamationmark.fill", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.chain.ulti.t"), description: AppLocale.t("lfa.tut.chain.ulti.d")),
                TutorialItem(icon: "scope", color: Color.brandPurpleHex, title: AppLocale.t("lfa.tut.chain.omeg.t"), description: AppLocale.t("lfa.tut.chain.omeg.d")),
                TutorialItem(icon: "timer", color: Color.brandRedHex, title: AppLocale.t("lfa.tut.chain.timing.t"), description: AppLocale.t("lfa.tut.chain.timing.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.moves.title"),
            subtitle: AppLocale.t("lfa.tut.moves.sub"),
            items: [
                TutorialItem(icon: "bolt.circle.fill", color: Color.brandPurpleHex, title: AppLocale.t("lfa.tutorial.onegetsu.title"), description: AppLocale.t("lfa.tutorial.onegetsu.desc")),
                TutorialItem(icon: "star.fill", color: Color.brandGoldHex, title: AppLocale.t("lfa.tut.moves.drops.t"), description: AppLocale.t("lfa.tut.moves.drops.d")),
                TutorialItem(icon: "chart.line.uptrend.xyaxis", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.moves.score.t"), description: AppLocale.t("lfa.tut.moves.score.d")),
                // K2 L3 — ekranın en dikkat çekici sayacının el kitabındaki adı.
                // >35 APS eşiği zaten Chain Mechanics'te beyan ediliyordu; burada
                // sayacın KENDİSİ isimlendirilir.
                TutorialItem(icon: "speedometer", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.moves.aps.t"), description: AppLocale.t("lfa.tut.moves.aps.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.flow.title"),
            subtitle: AppLocale.t("lfa.tut.flow.sub"),
            items: [
                TutorialItem(icon: "1.circle.fill", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.flow.s1.t"), description: AppLocale.t("lfa.tut.flow.s1.d")),
                TutorialItem(icon: "2.circle.fill", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.flow.s2.t"), description: AppLocale.t("lfa.tut.flow.s2.d")),
                TutorialItem(icon: "3.circle.fill", color: Color.brandPurpleHex, title: AppLocale.t("lfa.tut.flow.s3.t"), description: AppLocale.t("lfa.tut.flow.s3.d")),
                TutorialItem(icon: "4.circle.fill", color: Color.brandGoldHex, title: AppLocale.t("lfa.tut.flow.s4.t"), description: AppLocale.t("lfa.tut.flow.s4.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.mech.title"),
            subtitle: AppLocale.t("lfa.tut.mech.sub"),
            items: [
                TutorialItem(icon: "link", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.mech.attempt.t"), description: AppLocale.t("lfa.tut.mech.attempt.d")),
                TutorialItem(icon: "chart.bar.xaxis", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.mech.odds.t"), description: AppLocale.t("lfa.tut.mech.odds.d")),
                TutorialItem(icon: "bolt.fill", color: Color.brandRedHex, title: AppLocale.t("lfa.tut.mech.multi.t"), description: AppLocale.t("lfa.tut.mech.multi.d")),
                TutorialItem(icon: "trophy.fill", color: Color.brandAmberBrightHex, title: AppLocale.t("lfa.tut.mech.rank.t"), description: AppLocale.t("lfa.tut.mech.rank.d"))
            ]
        ),
        TutorialSection(
            // G28 — WHY THIS HURTS: el kitabı mekaniği anlatıyordu, TEZİ
            // anlatmıyordu. Copy didaktik değil — yaşananı İSİMLENDİRİR
            // (pedagoji kararı); kapanış cümlesi 1. Kural'ın kendisi [K].
            title: AppLocale.t("lfa.tutorial.hurts.title"),
            subtitle: AppLocale.t("lfa.tutorial.hurts.sub"),
            items: [
                TutorialItem(icon: "waveform.path.ecg", color: Color.brandRedHex, title: AppLocale.t("lfa.tutorial.hurts.i1.t"), description: AppLocale.t("lfa.tutorial.hurts.i1.d")),
                TutorialItem(icon: "eye.fill", color: Color.brandCyanHex, title: AppLocale.t("lfa.tutorial.hurts.i2.t"), description: AppLocale.t("lfa.tutorial.hurts.i2.d")),
                TutorialItem(icon: "seal.fill", color: Color.brandAmberHex, title: AppLocale.t("lfa.tutorial.hurts.i3.t"), description: AppLocale.t("lfa.tutorial.hurts.i3.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.rates.title"),
            subtitle: AppLocale.t("lfa.tut.rates.sub"),
            items: [
                // Hüküm süpürmesi: merdiven backend gerçeğiyle (lfa.config.ts)
                // birebir hizalandı — iki tier tek satırdaydı, oranlar sapmıştı.
                //
                // 🔴 2026-09-09 — ÜSTTEKİ YORUM DA YALANDI. *"oranlar SAYI —
                // iki dilde aynı, DÜRÜST birebir"* diyordu; ölçüldü:
                //   · ilk satır `100%.` basıyordu, sunucu `BASE_DROP_RATES.Basic
                //     = 1.00` ve birim YÜZDE (`Math.random() * 100`) → 100 KAT;
                //   · "iki dilde aynı" da tutmuyordu: `"100%."` ve `"0.0009%."`
                //     TR tablosunda karşılığı OLAN cümle-anahtarlardı ("%100."),
                //     diğer üçününki YOKTU — aynı listede iki ondalık biçimi.
                // Sayılar artık NOKTA-ANAHTARDA (`…rates.<tier>.d`): tek yerde
                // durur, iki dilde de Türkçe ondalık ayıracıyla basılır ve
                // cümle-anahtar borcu (strings_doctor C4/C20) büyümez.
                //
                // ⚠ Düzeltilen EKRANDAKİ SAYIDIR: sunucu değeri lfa-freeze.test.ts
                // ile çivili ve LFA mekaniği DONUK.
                //
                // HİÇBİRİ kalemi eklendi — Σ taban %1,11079 ⇒ %98,9'unda hiçbir
                // şey düşmez. El kitabı bunu söylemezse "sahte kıtlık yok" iddiası
                // ölçülemez. NÖBET: tools/numbers/drop_merdiveni_aynasi_guard.py
                TutorialItem(icon: "minus.circle.fill", color: Color.brandMutedHex, title: AppLocale.t("lfa.tut.rates.none.t"), description: AppLocale.t("lfa.tut.rates.none.d")),
                TutorialItem(icon: "circle.fill", color: Color.brandGoldHex, title: AppLocale.t("lfa.tut.rates.basic.t"), description: AppLocale.t("lfa.tut.rates.basic.d")),
                TutorialItem(icon: "diamond.fill", color: Color.tierParagonHex, title: AppLocale.t("lfa.tut.rates.normal.t"), description: AppLocale.t("lfa.tut.rates.normal.d")),
                TutorialItem(icon: "sparkles", color: Color.brandPurpleHex, title: AppLocale.t("lfa.tut.rates.paragon.t"), description: AppLocale.t("lfa.tut.rates.paragon.d")),
                TutorialItem(icon: "crown.fill", color: Color.brandRedHex, title: AppLocale.t("lfa.tut.rates.ancient.t"), description: AppLocale.t("lfa.tut.rates.ancient.d")),
                TutorialItem(icon: "crown.fill", color: "FF0000", title: AppLocale.t("lfa.tut.rates.primal.t"), description: AppLocale.t("lfa.tut.rates.primal.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("page.quantumForge"),
            subtitle: AppLocale.t("lfa.tut.forge.sub"),
            items: [
                TutorialItem(icon: "percent", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.forge.prob.t"), description: AppLocale.t("lfa.tut.forge.prob.d")),
                TutorialItem(icon: "checkmark.seal.fill", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.forge.path.t"), description: AppLocale.t("lfa.tut.forge.path.d")),
                TutorialItem(icon: "arrow.up.forward.circle", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.forge.grind.t"), description: AppLocale.t("lfa.tut.forge.grind.d"))
            ]
        ),
        TutorialSection(
            title: AppLocale.t("lfa.tut.virtual.title"),
            subtitle: AppLocale.t("lfa.tut.virtual.sub"),
            items: [
                TutorialItem(icon: "lock.fill", color: Color.brandMutedHex, title: AppLocale.t("lfa.tut.virtual.p1x.t"), description: AppLocale.t("lfa.tut.virtual.p1x.d")),
                TutorialItem(icon: "circle.grid.cross.fill", color: Color.brandAmberHex, title: AppLocale.t("lfa.tut.virtual.gold.t"), description: AppLocale.t("lfa.tut.virtual.gold.d")),
                TutorialItem(icon: "shield.lefthalf.filled", color: Color.brandCyanHex, title: AppLocale.t("lfa.tut.virtual.value.t"), description: AppLocale.t("lfa.tut.virtual.value.d"))
            ]
        )
    ]

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(AppLocale.t("tutorials.hub.title"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                    // his:[YOK]
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(24)))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(8))

                // Single scrollable page (carousel kaldırıldı — asset yoktu)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(24)) {
                        // 2026-05-03 — LFA universe nav grid (info butonu
                        // sheet'i artık tutorial + tüm LFA sayfalarına shortcut).
                        lfaPagesSection

                        // K2 L3 — COMBO MERDİVENİ: on basamağın tam haritası.
                        // ForEach(ComboTier.allCases) — hiçbir sayı elle
                        // yazılmaz (aralıklar ComboTier.range'den gelir; kaynak
                        // forCombo). Drift imkânsız, LFA mekaniği temassız.
                        comboLadderSection

                        // All sections — direct go to content, no broken hero
                        ForEach(sections, id: \.title) { section in
                            sectionView(section)
                        }

                        // ADIM-6 [39] — okuma bitti, iş başlasın: el kitabının
                        // sonunda oyuna köprü (LFAGame PLAY deseni). YALNIZ
                        // dismiss: el kitabı LFA yüzeylerinin ÜSTÜNDE açılır;
                        // pushLFAPlay çağırmak sekme köküne İKİNCİ LFAPlay
                        // yığardı — Activity'nin iki-ev çökmesiyle aynı sınıf.
                        Button {
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            dismiss()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "scope")
                                    .font(.system(size: normalize(13), weight: .bold))
                                Text(AppLocale.t("lfa.tutorial.train"))
                                    .tracking(2)
                            }
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(16))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.brandCyan)
                            )
                        }
                        .buttonStyle(LFAPressStyle())
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    // MARK: - LFA Universe Pages Section

    /// LFA evrenindeki sayfalara shortcut sunan üst grid. 2x2 layout, her
    /// tile LFALaser dilinde (deep navy gradient + cyan stroke + accent
    /// icon). Tap → sheet dismiss + 0.3s gecikmeyle ilgili push.
    private var lfaPagesSection: some View {
        let accent = Color.brandCyan
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("lfa.tutorial.universe"))
                    .foregroundStyle(accent)
                    .rdlYazi(.bolum)
                Spacer()
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: normalizeWidth(8)),
                    GridItem(.flexible(), spacing: normalizeWidth(8))
                ],
                spacing: normalizeHeight(8)
            ) {
                ForEach(lfaPages.indices, id: \.self) { idx in
                    pageTile(lfaPages[idx])
                }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func pageTile(_ entry: LFAPageEntry) -> some View {
        let accent = Color(hex: entry.accentHex)
        Button {
            hapticFeedback()
            dismiss()
            // 0.3s — sheet dismiss animation tamamlansın, sonra navigation
            // push (Sidebar handleAction pattern'i ile birebir).
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                entry.push(router)
            }
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ZStack {
                    Circle()
                        .strokeBorder(accent.opacity(0.35), lineWidth: 0.5)
                        .frame(width: normalize(38), height: normalize(38))
                    Image(systemName: entry.icon)
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.5), radius: 2)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title)
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                    Text(AppLocale.t(entry.subtitle))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: TemaYonetici.ortak.etkinTema == .pro ? [Color.deepNavy, Color.bgDeepEnd] : [Color.rdlKart, Color.rdlKart],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                    .strokeBorder(accent.opacity(0.22), lineWidth: 0.5)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Combo Ladder (K2 L3)

    /// On basamağın tablosu — tek gerçek ComboTier enum'u (label/range/glow).
    /// Oyun içindeki "1/10" çipinin tam açılımı; merdiveni gören tırmanır.
    ///
    /// İÇ-A8 (2026-09-04) — SİCİL: merdiven herkese aynı statik tabloydu,
    /// oyuncunun ULAŞTIĞI basamak işaretsizdi. `lfaPeakCombo` (cihaz-yerel
    /// yüksek-su işareti; yazarları LFAOmegatsuResultHost chain-complete
    /// flush + LFAPlayView onDisappear) burada YALNIZ OKUNUR — üçüncü yazar
    /// açılmaz. Eşik burada yazılmaz: peak→basamak eşlemesi `ComboTier.forCombo`
    /// (LFA DONUK, tek kaynak). ZeroLaw: peak 0 → `.idle` → hiçbir satır
    /// işaretli, sıfır glifi yok. Karanlık vaat yok: yalnız GEÇMİŞTE ulaşılan
    /// işaretlenir; "sonrakine şu kadar kaldı" türü hedef cümlesi basılmaz.
    /// Dürüstlük: değer cihaza aittir — hesap/cihaz değişince sicil sıfırdan
    /// başlar; çip bir "tüm zamanlar" iddiası taşımaz.
    private var comboLadderSection: some View {
        let peak = UserDefaults.standard.integer(forKey: "lfaPeakCombo")
        let reached = ComboTier.forCombo(peak)
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("Combo Ladder"))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t("Ten rungs. The chip in the chamber shows yours."))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }

            VStack(spacing: normalizeHeight(4)) {
                ForEach(ComboTier.allCases.filter { $0 != .idle }, id: \.rawValue) { tier in
                    // Ulaşılan basamak KENDİNİ de işaretler (<=): spark'a çıkan
                    // oyuncu 1/10'u dolu görür. rawValue zaten sıra; eşik yok.
                    let climbed = tier.rawValue <= reached.rawValue
                    HStack(spacing: normalizeWidth(8)) {
                        Text(tier.rung)
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Color.rdlSoluk)
                            .frame(width: normalizeWidth(34), alignment: .leading)
                        Text(tier.label)
                            .foregroundStyle(tier.glow.opacity(0.9))
                            .rdlYazi(.bolum)
                        if tier == reached {
                            // Zirve çipi: yalnız ulaşılan EN ÜST basamakta.
                            Text(AppLocale.t("lfa.ladder.yourPeak"))
                                .rdlYazi(.satir)
                                .foregroundStyle(Color.inkOnGold)
                                .padding(.horizontal, normalizeWidth(6))
                                .padding(.vertical, normalizeHeight(2))
                                .background(Capsule().fill(tier.glow))
                                .skTekSatir()
                        }
                        Spacer()
                        Text(tier.range)
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(Color.rdlSoluk)
                        // ✓ sütunu sabit genişlik: tırmanılmamış satırda boş
                        // kalır, aralık sütununun hizası bozulmaz.
                        if climbed {
                            Image(systemName: "checkmark")
                                .font(.system(size: normalize(9), weight: .black))
                                .foregroundStyle(tier.glow)
                                .frame(width: normalizeWidth(12))
                        } else {
                            Color.clear
                                .frame(width: normalizeWidth(12), height: normalize(9))
                        }
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(climbed
                                  ? tier.glow.opacity(0.14)
                                  : Color.rdlKart)
                    )
                }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Section View

    private func sectionView(_ section: TutorialSection) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                // C3 fix (Adım 1) — tutorial yüzeyi TAMAMEN İngilizceydi
                // (NSLocalizedString sayısı: 0; TR cihaz varsayılanı tr iken).
                // Anahtar = İngilizce kaynak metin (repo deseni: "Every name
                // here was typed…"); TR karşılıkları Localizable'da lock-step.
                Text(AppLocale.t(section.title))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t(section.subtitle))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }

            ForEach(section.items, id: \.title) { item in
                tutorialItemRow(item)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Item Row

    private func tutorialItemRow(_ item: TutorialItem) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            ZStack {
                Circle()
                    .fill(Color(hex: item.color).opacity(0.15))
                    .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                Image(systemName: item.icon)
                    .font(.system(size: normalize(20), weight: .semibold))
                    .foregroundStyle(Color(hex: item.color))
            }

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t(item.title))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t(item.description))
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlKart)
        )
    }
}

// MARK: - Models

private struct TutorialSection {
    let title: String
    let subtitle: String
    let items: [TutorialItem]
}

private struct TutorialItem {
    let icon: String
    let color: String
    let title: String
    let description: String
}

#Preview {
    LFATutorialView()
        .environmentObject(MainFlowRouter())
}
