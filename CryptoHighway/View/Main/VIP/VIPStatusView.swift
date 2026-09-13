//
//  VIPStatusView.swift
//  CryptoHighway
//
//  FAZ-5 — VIP Hub / durum ekranı (§136). Frame'li avatar (TierFrameView) +
//  lifetime points ladder + İÇ-A10 5/5 kademe merdiveni (sunucu `tiers`, eşik
//  literali YOK) + Active Perks (stipend/kozmetik). GUARDRAIL copy'de
//  açık: VIP = kozmetik + konfor, ASLA pay-to-win; lifetime rank kalıcı, active
//  perks sub'a bağlı. Karanlık: available:false → boş ekran (çift karanlık).
//

import SwiftUI
import Kingfisher

struct VIPStatusView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var vm = VIPViewModel.shared
    // Court standing — kuşanılan doktrinin Order'ındaki GERÇEK yerin (server-
    // authoritative rank/members/vanguard). Taht bireysel VIP-puanını gösterir;
    // bu satır onun üstüne kolektif içindeki tanınmayı bindirir (Core 5). Order
    // karanlık / me yok / worn≠me.order ise hiç render edilmez — taht korunur.
    @ObservedObject private var ordersVM = OrdersViewModel.shared
    // Girişte crown presence — tek-atış frame scale-in (DI legendary-item reveal
    // damarı). repeatForever YOK. igniteFlash = perkler off→on olunca tahtın
    // ISINMASI (resubscribe anı) — tek-atış, ses YOK, coronation'la gate'li.
    @State private var frameIn: CGFloat = 0.78
    @State private var igniteFlash: CGFloat = 0

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            if let s = vm.status, s.available {
                content(s)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandPurple)
            } else {
                unavailableState
            }
        }
        .pageTitle(AppLocale.t("page.vip"))
        .onAppear {
            vm.fetchIfStale()
            ordersVM.fetchIfStale()
        }
    }

    private func tierColor(_ s: VipStatusData) -> Color {
        if let hex = s.color, !hex.isEmpty { return Color(hex: hex) }
        return .brandPurple
    }

    // Kuşanılan doktrin — tahtı sahibinin Order'ına bağlar ("THRONE OF THE
    // STORMBORN"). Kuşanılmamışsa nil → aidiyet satırı render EDİLMEZ (uydurma
    // aidiyet yok). Kanonik IdentitySet accessor'ı (DoctrineAtmosphere ile aynı key).
    private var wornDoctrine: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }

    private func frameTier(_ motif: String?) -> ItemTier {
        switch motif {
        case "paragon": return .paragon
        case "ancient": return .ancient
        case "primal": return .primalAncient
        default: return .standard
        }
    }

    @ViewBuilder
    private func content(_ s: VipStatusData) -> some View {
        let accent = tierColor(s)
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(16)) {
                hero(s, accent: accent)
                lifetimeCard(s, accent: accent)
                // İÇ-A10 (2026-09-04) — 5/5 merdiven; `tiers` nil ise hiç çizilmez.
                tierLadder(s, accent: accent)
                if let next = s.nextTier {
                    ladderBar(s, next: next, accent: accent)
                } else {
                    maxTierBanner(accent: accent)
                }
                perksCard(s, accent: accent)
                guardrailNote
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
        .onChange(of: s.activePerksEnabled) { old, on in
            // Perkler off→on: taht ISINIR — tek-atış bloom (sessiz). Global taç
            // töreni (PurchaseAscension) oynuyorsa BASTIRILIR: coronation zaten
            // kutlar, ikinci şölen değil; taht sessizce yanık kalır (data-türevli).
            guard (old ?? false) == false, (on ?? false) == true else { return }
            guard !CelebrationExclusion.purchaseAscensionActive else { return }
            igniteFlash = 1
            withAnimation(.easeOut(duration: 1.1)) { igniteFlash = 0 }
        }
    }

    private func hero(_ s: VipStatusData, accent: Color) -> some View {
        // Taht = ANIT: rank taşa oyulur (kalıcı), taht perkler AKTİFken YANAR,
        // sönükken SOĞUK-ama-senin. Statü okuması; güç iddiası değil (compliance).
        let lit = s.activePerksEnabled ?? false
        return ZStack {
            StarfieldBackdrop(starCount: 48, height: normalizeHeight(210), accent: accent)

            // Taht hâlesi — aktifken sıcak radial yanar, sönükken cılız ember;
            // igniteFlash = resubscribe anında tek-atış ısınma. repeatForever YOK.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            accent.opacity((lit ? 0.30 : 0.05) + 0.45 * Double(igniteFlash)),
                            accent.opacity((lit ? 0.08 : 0.02) + 0.12 * Double(igniteFlash)),
                            .clear,
                        ],
                        center: .center, startRadius: 0, endRadius: normalize(112)
                    )
                )
                .frame(width: normalize(224), height: normalize(224))
                .scaleEffect(0.86 + 0.14 * frameIn + 0.16 * igniteFlash)
                .offset(y: -normalizeHeight(14))
                .allowsHitTesting(false)

            VStack(spacing: normalizeHeight(6)) {
                // Taç — anıt işareti; aktifken tier-accent parıltı, sönükken ember hattı.
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(20), weight: .black))
                    .foregroundStyle(lit ? accent : accent.opacity(0.32))
                    .shadow(color: accent.opacity(lit ? 0.7 : 0), radius: normalize(10))
                    .scaleEffect(0.7 + 0.3 * frameIn)

                // Avatar frame TAŞ KAİDENİN (plinth) üstünde oturur — "tahta çıkmış".
                ZStack(alignment: .bottom) {
                    ThronePlinth()
                        .fill(
                            LinearGradient(
                                colors: [Color.deepNavy.opacity(0.92), accent.opacity(0.16)],
                                startPoint: .bottom, endPoint: .top
                            )
                        )
                        .overlay(
                            ThronePlinth().stroke(accent.opacity(lit ? 0.5 : 0.22), lineWidth: 1)
                        )
                        .frame(width: normalize(150), height: normalize(48))
                        .offset(y: normalize(22))

                    TierFrameView(tier: frameTier(s.frameMotif), size: .hero) {
                        KFImage(URL(string: authVM.user?.avatarUrl ?? ""))
                            .placeholder { Circle().fill(Color.colorSurfaceDark) }
                            .cacheMemoryOnly()
                            .resizable()
                            .scaledToFill()
                    }
                    .scaleEffect(frameIn)
                }
                .padding(.top, normalize(2))

                Text(AppLocale.t("vip.card.membership"))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                    .tracking(2.5)
                    .padding(.top, normalize(10))

                // Kazınmış rank — taşa oyulmuş çift-metin (inset derinlik).
                engravedText(s.tierName ?? "Standard", size: 20)

                // Aidiyet — taht sahibinin Order'ına oturur. Kuşanılan doktrin
                // varsa taht ISİMLENDİRİLİR ("THRONE OF THE STORMBORN") + ustanın
                // sözü sessizce altında. Order'ın kendi accent'i (VIP tier rengi
                // DEĞİL, brandGold DEĞİL). Statik, leaf-izole, tap-zone'a temassız.
                if let d = wornDoctrine {
                    VStack(spacing: normalizeHeight(3)) {
                        Text(AppLocale.t("vip.throne", d.title))
                            .font(.system(size: normalize(8.5), weight: .black, design: .monospaced))
                            .foregroundStyle(d.accent)
                            .tracking(2.5)
                            .shadow(color: d.accent.opacity(0.5), radius: normalize(5))
                        // Reign Ledger — statik doktrin satırını GERÇEK-VERİ
                        // birikimine yükseltir: lifetimePoints (all-time) snapshot
                        // diff'i "sen yokken taht durdu, +N taşa oyuldu" anlatısı.
                        // Büyüme yok / ilk ziyaret / aynı gün → doctrineLine'a düşer.
                        ThroneReignLedger(
                            lifetimePoints: s.lifetimePoints ?? 0,
                            tierName: s.tierName,
                            doctrineLine: d.doctrineLine,
                            accent: d.accent
                        )
                        // Court standing — bireysel VIP-puanının üstüne kolektif
                        // içindeki GERÇEK yeri bindirir (Core 5: aidiyet +
                        // aspirasyon). Order karanlık / me yok / worn≠me.order /
                        // rank yoksa hiç render edilmez (taht birebir korunur).
                        throneCourtStanding(d)
                    }
                    .padding(.top, normalize(5))
                    .padding(.horizontal, normalizeWidth(24))
                    .allowsHitTesting(false)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6)) { frameIn = 1 }
        }
    }

    /// Taşa oyulmuş metin — alt-ofset koyu gölge + üst ana katman (inset hissi).
    private func engravedText(_ text: String, size: CGFloat) -> some View {
        ZStack {
            Text(text)
                .foregroundStyle(Color.black.opacity(0.55))
                .offset(y: 1)
            Text(text)
                .foregroundStyle(.colorTextDark)
        }
        .font(.inter(normalize(size), weight: .bold))
    }

    /// Court standing — taht bireysel VIP-puanını gösterir; bu satır onun üstüne
    /// KOLEKTİF içindeki gerçek yerini bindirir (Core 5: aidiyet + aspirasyon).
    /// Tüm veri OrdersViewModel server-gerçeğinden (me.rank / members /
    /// vanguard.isMe). Order karanlık, me yok, kuşanılan doktrin me.order'a
    /// eşleşmiyor ya da rank yoksa HİÇ render edilmez → mevcut taht birebir
    /// korunur. Worn==me.order gate'i taht başlığı ile rank-Order'ının
    /// çelişmesini de önler. Statik, leaf-izole; parent'ın
    /// allowsHitTesting(false)'ı miras alınır (tap-zone'a temassız).
    @ViewBuilder
    private func throneCourtStanding(_ d: IdentitySet) -> some View {
        if let s = ordersVM.standings, s.available,
           let me = s.me, me.order.lowercased() == d.rawValue,
           let rank = me.rank,
           let members = s.orders?.first(where: { $0.order == me.order })?.members,
           members > 0 {
            let vanguard = s.vanguard ?? []
            ThroneCourtStanding(
                rank: rank,
                members: members,
                peopleTitle: d.title,
                inVanguard: vanguard.contains(where: { $0.isMe }),
                hasVanguard: !vanguard.isEmpty,
                accent: d.accent
            )
        }
    }

    private func lifetimeCard(_ s: VipStatusData, accent: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("vip.card.carvedLifetime"))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                // ZERO LAW (Doktrin 2. Kural) — tahtın "CARVED · LIFETIME"
                // anıtı yeni oyuncuda kocaman bir "0" oyuyordu. Sayaç
                // kımıldamadıysa kelime kazınır; sahte puan uydurulmaz.
                // (VIP puanı bir efor/birikim sayacıdır, para bakiyesi DEĞİL.)
                let lifetime = s.lifetimePoints ?? 0
                Text(lifetime > 0 ? formatToShortNumber("\(lifetime)") : ZeroLaw.notYet)
                    .font(.system(size: normalize(lifetime > 0 ? 22 : 14), weight: .black, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.countVoice(lifetime, label: AppLocale.t("a11y.noun.lifetimeVipPoints")))
                    .foregroundStyle(accent)
                    // Prestige — lifetime points digit-roll (kalıcı statü canlı sayar).
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.4), value: s.lifetimePoints)
                    .shadow(color: accent.opacity(0.45), radius: normalize(8))
            }
            Spacer()
            Image(systemName: "crown.fill")
                .font(.system(size: normalize(22), weight: .bold))
                .foregroundStyle(accent.opacity(0.8))
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(accent.opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    /// İÇ-A10 — 5/5 KADEME MERDİVENİ (2026-09-04).
    ///
    /// Ölçüm: ekran yalnız "şu an + sonraki"yi gösteriyordu; oyuncu merdivenin
    /// kaç basamağı olduğunu, hangi çerçevenin hangi kademede geldiğini ve
    /// puanın NEREDEN geldiğini hiçbir yerde okuyamıyordu.
    ///
    /// ⚠ TEK KAYNAK SUNUCU: ad · eşik · motif · renk `s.tiers`ten gelir; bu
    /// dosyada eşik literali YAŞAMAZ (uydurma oran yasağı — nöbet
    /// `vip_vitrin_guard.py`). `tiers` nil (eski sunucu) ⇒ merdiven HİÇ
    /// çizilmez; mevcut `ladderBar` tek başına kalır (geriye uyumlu).
    /// ⚠ SATIŞ YÜZEYİ DEĞİL: basamakta CTA yok. VIP puanı P1X/skor değildir,
    /// harcanamaz; `vip.howPoints` bunu oyuncuya söyler (abonelik ücretinin
    /// puan VERMEDİĞİ gizlenmez).
    /// ⚠ Kilitli basamak SOLUK — kazanılmamışa hâle verilmez (sıfırda
    /// kazanılmış-görünüm yasağı). Karanlık vaat yok: sunucu yalnız aktif
    /// kademeyi yollar; kapalı kademe için "yakında" basılmaz, tarih/ödül
    /// vaat edilmez.
    @ViewBuilder
    private func tierLadder(_ s: VipStatusData, accent: Color) -> some View {
        if let tiers = s.tiers, !tiers.isEmpty {
            let current = s.tier ?? 0
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(AppLocale.t("vip.ladder.title"))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)

                ForEach(tiers, id: \.tier) { t in
                    tierRung(t, current: current, accent: accent)
                }

                // Dürüst cümle — puan NEREDEN gelir, neye DÖNÜŞMEZ.
                Text(AppLocale.t("vip.howPoints"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, normalizeHeight(2))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.deepNavy.opacity(0.44))
                    .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.25), lineWidth: 1))
            )
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    /// Tek basamak: çerçeve (sunucu motifi) · ad (sunucudan, çevrilmez) ·
    /// eşik (kısa sayı) · durum. `t.tier < current` kazanıldı ✓ · `==` buradasın
    /// (accent vurgu) · `>` kilitli (soluk, kilit).
    private func tierRung(_ t: VipTierDTO, current: Int, accent: Color) -> some View {
        let earned = t.tier < current
        let here = t.tier == current
        let lit = earned || here
        let rungColor: Color = {
            if let hex = t.color, !hex.isEmpty { return Color(hex: hex) }
            return .brandPurple
        }()
        return HStack(spacing: normalizeWidth(10)) {
            TierFrameView(tier: frameTier(t.frameMotif), size: .small) {
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(12), weight: .black))
                    .foregroundStyle(lit ? rungColor : Color.colorTextMutedDark2)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: t.name.uppercased())
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(here ? accent : (lit ? Color.colorTextDark : Color.colorTextMutedDark2))
                // ZERO LAW — giriş kademesinin eşiği 0'dır; "0 puan" basılmaz.
                Text(t.minPoints > 0
                     ? AppLocale.t("vip.ladder.threshold", formatToShortNumber(t.minPoints))
                     : AppLocale.t("vip.ladder.entry"))
                    .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                // 🔴 BASAMAK NE VERDİĞİNİ SÖYLER (2026-09-13).
                //    Merdiven yalnız EŞİĞİ yazıyordu: oyuncu 5K/20K/60K/150K
                //    puanlık PARALI bir merdiven görüyor ve hiçbir basamağın
                //    karşılığını öğrenemiyordu. Sunucu veriyi ZATEN her kademe
                //    için gönderiyor; istemci çözümlemede düşürüyordu.
                //    ⚠ YENİ VAAT ÜRETİLMEDİ: sayı sunucudan gelir, cümle
                //      `vip.perk.stipend` (zaten çevrili) ile kurulur.
                //    ⚠ Ödeneksiz basamak SUSAR — "0 Gold" yazmak boş bir vaattir.
                //    ⚠ ALTIN RENK KULLANILMAZ: `brandGold` "KAZANILDI" der ve VIP
                //      ödeneği SATIN ALINIR. Nöbet bunu yakaladı
                //      (`altin_yasasi_guard --strict`) ve haklıydı. Renk
                //      basamağın kendi kimlik rengidir.
                //    ⚠ PUNTO SEMANTİK: sabit punto mandalı (`dinamik_tip_guard`)
                //      yeni sabit-punto sitesini reddetti; `.caption2`
                //      Dynamic Type ile büyür.
                if let odenek = t.monthlyStipendGold, odenek > 0 {
                    Text(AppLocale.t("vip.perk.stipend", TrueScale.exact(odenek)))
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(lit ? rungColor.opacity(0.85)
                                             : Color.colorTextMutedDark2.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            Spacer(minLength: 0)
            if earned {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: normalize(13), weight: .bold))
                    .foregroundStyle(Color.brandGreen)
            } else if here {
                Text(AppLocale.t("vip.ladder.here"))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(accent)
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(.colorTextMutedDark2)
            }
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(here ? accent.opacity(0.12) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .strokeBorder(here ? accent.opacity(0.45) : Color.clear, lineWidth: 1)
                )
        )
        .opacity(lit ? 1 : 0.5)
        .accessibilityElement(children: .combine)
    }

    private func ladderBar(_ s: VipStatusData, next: VipNextTierDTO, accent: Color) -> some View {
        let into = Double(s.pointsIntoTier ?? 0)
        let band = Double(max(1, s.pointsForNextTier ?? 1))
        return VStack(spacing: normalizeHeight(5)) {
            HStack {
                Text(AppLocale.t("vip.next", next.name.uppercased()))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                Spacer()
                // ZERO LAW — eşikteyken "0 pts to go" değil, varış bildirimi.
                Text(next.pointsNeeded > 0
                     ? AppLocale.t("vip.ptsToGo", formatToShortNumber("\(next.pointsNeeded)"))
                     : AppLocale.t("vip.tierReady"))
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            ProgressView(value: min(1.0, into / band))
                .progressViewStyle(SpacedLinearProgressStyle(
                    height: normalizeHeight(5),
                    filledColor: accent,
                    backgroundColor: Color.colorSurfaceDark
                ))
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func maxTierBanner(accent: Color) -> some View {
        Text(AppLocale.t("vip.card.maxTier"))
            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            .foregroundStyle(accent)
            .tracking(2)
            .padding(.vertical, normalizeHeight(8))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(accent.opacity(0.1))
                    .overlay(RoundedRectangle(cornerRadius: normalize(12)).strokeBorder(accent.opacity(0.3), lineWidth: 1))
            )
            .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func perksCard(_ s: VipStatusData, accent: Color) -> some View {
        let active = s.activePerksEnabled ?? false
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: 6) {
                Image(systemName: active ? "checkmark.seal.fill" : "lock.fill")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(active ? Color.brandGreen : .colorTextMutedDark2)
                Text(active ? AppLocale.t("vip.perksActive") : AppLocale.t("vip.perksInactive"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(active ? Color.brandGreen : .colorTextMutedDark2)
                    .tracking(1.5)
            }

            if let stipend = s.monthlyStipendGold, stipend > 0 {
                // GEREK-0084 · aylık Gold maaşı para yüzeyidir — tam yazılır.
                perkRow(icon: "gift.fill", text: AppLocale.t("vip.perk.stipend", TrueScale.exact(stipend)), accent: accent, on: active)
            }
            perkRow(icon: "seal.fill", text: AppLocale.t("vip.perk.frame"), accent: accent, on: active)

            if !active {
                GradientButton(
                    title: AppLocale.t("vip.activateCta"),
                    gradientColors: [accent, accent.opacity(0.6)]
                ) {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(ActionSound.select)
                    router.pushPurchase(tab: .subscriptions)
                }
                .padding(.top, normalizeHeight(4))
                Text(AppLocale.t("vip.permanentNote"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color.deepNavy.opacity(0.44))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .strokeBorder(accent.opacity(active ? 0.55 : 0.25), lineWidth: active ? 1.4 : 1)
                )
                // Perkler aktifken kenar tier-accent ile YANAR (statik glow).
                .shadow(color: accent.opacity(active ? 0.3 : 0), radius: normalize(10))
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    private func perkRow(icon: String, text: String, accent: Color, on: Bool) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: icon)
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(on ? accent : .colorTextMutedDark2)
            Text(text)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(on ? .colorTextDark : .colorTextMutedDark2)
            Spacer()
        }
        .opacity(on ? 1 : 0.6)
    }

    private var guardrailNote: some View {
        Text(AppLocale.t("vip.guardrail"))
            .font(.inter(normalize(10), weight: .medium))
            .foregroundStyle(.colorTextMutedDark2.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.horizontal, normalizeWidth(28))
            .padding(.top, normalizeHeight(4))
    }

    private var unavailableState: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "crown")
                .font(.system(size: normalize(34), weight: .bold))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.5))
            Text("Sealed.")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Text(AppLocale.t("vip.sealed.body"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(40))
        }
    }
}

/// Reign Ledger — tahtın statik doktrin satırını GERÇEK-VERİ birikimine
/// yükseltir. lifetimePoints (server-authoritative, monoton all-time) her
/// ziyarette UserDefaults'a snapshot'lanır; dönüşte önceki tabana karşı diff
/// alınıp "sen yokken taht durdu, +N taşa oyuldu" anlatısı örülür — kanonik
/// OrderHomecomingBanner disipliniyle birebir. İlk ziyaret / aynı gün / büyüme
/// yoksa doktrin satırına düşer (uydurma yok). Leaf-izole; repeatForever YOK
/// (tek-atış reveal → onDisappear cleanup gerekmez); tap-zone'a temassız.
private struct ThroneReignLedger: View {
    let lifetimePoints: Int
    let tierName: String?
    let doctrineLine: String
    let accent: Color

    @State private var reignLine: String?
    @State private var appeared = false
    @State private var reveal = false

    private let kSeen = "vipReignLastSeen"
    private let kPoints = "vipReignLifetimePoints"

    var body: some View {
        Group {
            if let reignLine {
                // Dönüş anlatısı — taht senin süregelen hikayeni kaydetti.
                Text(reignLine)
                    .font(.inter(normalize(9), weight: .semibold))
                    .foregroundStyle(accent.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .shadow(color: accent.opacity(0.35), radius: normalize(4))
                    .opacity(reveal ? 1 : 0)
            } else {
                // Yerleşik hükümdar / ilk ziyaret — doktrin sözü (statik flavor korunur).
                Text(doctrineLine)
                    .font(.inter(normalize(9), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear(perform: computeOnce)
    }

    /// Snapshot diff — önceki ziyaretten bu yana lifetimePoints büyümesini
    /// anlatıya çevir, sonra snapshot'ı bir sonraki dönüş için tazele. Tek kez.
    private func computeOnce() {
        guard !appeared else { return }
        appeared = true
        let d = UserDefaults.standard
        let prevSeen = d.object(forKey: kSeen) as? Double

        // Snapshot'ı her ziyarette güncelle (gelecekteki dönüşler için taban).
        defer {
            d.set(Date().timeIntervalSince1970, forKey: kSeen)
            d.set(lifetimePoints, forKey: kPoints)
        }

        guard let prevSeen else { return }               // ilk ziyaret → yalnız tohumla
        let away = Calendar.current.dateComponents(
            [.day], from: Date(timeIntervalSince1970: prevSeen), to: Date()
        ).day ?? 0
        guard away >= 1 else { return }                  // aynı gün → dönüş anlatısı yok
        let delta = lifetimePoints - d.integer(forKey: kPoints)
        guard delta > 0 else { return }                  // büyüme yoksa uydurma yok → doktrin satırı

        let throne = (tierName?.isEmpty == false) ? AppLocale.t("vip.reign.throneNamed", tierName!) : AppLocale.t("vip.reign.throne")
        reignLine = AppLocale.t("vip.reign.line", throne, formatToShortNumber("\(delta)"))
        withAnimation(.easeOut(duration: 0.5).delay(0.1)) { reveal = true }
    }
}

/// Court standing — VIP tahtının bireysel VIP-puanı çerçevesine KOLEKTİF içindeki
/// gerçek yeri ekler (Core 5 aspirasyon/imrenme): kuşanılan doktrinin Order'ındaki
/// server-authoritative rank + kaç kişinin ayakta olduğu + Vanguard tanınması.
/// Vanguard'daysan kazanılmış statü rozeti; değilsen GERÇEK vanguard listesinden
/// türeyen dürüst aspirasyon satırı (uydurma "N izliyor" yok; sahte kıtlık yok).
/// Tümüyle statik (animasyon/ses/repeatForever YOK → cleanup gerekmez); d.accent
/// tonunda (brandGold DEĞİL — o yalnız kazanılmış 5/5). Parent allowsHitTesting(false).
private struct ThroneCourtStanding: View {
    let rank: Int
    let members: Int
    let peopleTitle: String
    let inVanguard: Bool
    let hasVanguard: Bool
    let accent: Color

    var body: some View {
        VStack(spacing: normalizeHeight(3)) {
            // Kolektif içindeki yerin — GERÇEK server rank'ı (me.rank / members).
            Text(String(format: AppLocale.t("vip.court.rank"), rank, formatToShortNumber("\(members)"), peopleTitle))
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .foregroundStyle(accent.opacity(0.85))
                .tracking(1.5)
            if inVanguard {
                // Kazanılmış tanınma — bu hafta o puanı gerçekten sen kazandın.
                HStack(spacing: normalizeWidth(4)) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: normalize(7), weight: .black))
                    Text(AppLocale.t("vip.vanguard.inBadge"))
                        .font(.system(size: normalize(7.5), weight: .black, design: .monospaced))
                        .tracking(1.2)
                }
                .foregroundStyle(accent)
                .padding(.vertical, normalize(2))
                .padding(.horizontal, normalizeWidth(7))
                .brandChipBackground(accent: accent)
            } else if hasVanguard {
                // Dürüst aspirasyon — Vanguard'daki isimler o statüyü kazandı.
                Text(AppLocale.t("vip.vanguard.risesAbove"))
                    .font(.inter(normalize(8.5), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .italic()
            }
        }
        .padding(.top, normalize(2))
    }
}

/// Taht kaidesi — üst kenar dar, alt kenar geniş, köşeleri yumuşatılmış taş
/// trapez. Avatar frame'in altına oturur → "tahta çıkmış" anıt hissi.
struct ThronePlinth: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset = rect.width * 0.16
        let r = min(rect.width, rect.height) * 0.16
        p.move(to: CGPoint(x: rect.minX + inset, y: rect.minY + r))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX + inset + r, y: rect.minY),
            control: CGPoint(x: rect.minX + inset, y: rect.minY)
        )
        p.addLine(to: CGPoint(x: rect.maxX - inset - r, y: rect.minY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - inset, y: rect.minY + r),
            control: CGPoint(x: rect.maxX - inset, y: rect.minY)
        )
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX - r, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        p.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - r),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        p.closeSubpath()
        return p
    }
}
