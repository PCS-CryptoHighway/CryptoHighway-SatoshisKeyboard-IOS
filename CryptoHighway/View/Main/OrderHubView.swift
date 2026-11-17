//
//  OrderHubView.swift
//  CryptoHighway
//
//  Community — Doctrine Orders "aidiyet salonu". Kuşandığın doktrin = ait
//  olduğun Order. Binlerce Stormborn tek nefes gibi. Haftalık Convergence: 3
//  Order per-capita yarışır (azınlık doktrin cezalanmaz). Senin katkın kolektife
//  akar. Bağ: kendi doktrin accent'in/dilin. Karanlık: available:false → boş.
//

import Combine
import SwiftUI

struct OrderHubView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    /// SALUTE (Tanıklık) — akışın TEK oyuncu fiili. Ayrı uçtan beslenir
    /// (`GET /orders/feed`) çünkü satırın KİMLİĞİ (`id`) sunucudan gelmeli:
    /// istemcide `username-at-label` gibi türetilmiş bir anahtar kurmak,
    /// aynı kuralı iki dilde iki kez yazmak olurdu.
    @StateObject private var salutes = SaluteStore()

    /// B7 KANIT NÖBETİ — `joinState` yalnız **hiç doktrin parçası olmayana**
    /// görünüyor; sim hesabının 20 parçası var, yani kapı kare ile
    /// kanıtlanamıyordu. `-uiProbe orderjoin` bu dalı zorlar.
    /// **Release'de sabit `false`** (derleyici katlar) → sıfır sürüm etkisi.
    private var b7ForceJoinState: Bool {
        #if DEBUG
        return b7DebugForceJoin
        #else
        return false
        #endif
    }
    #if DEBUG
    @State private var b7DebugForceJoin = false
    #endif

    @ObservedObject private var vm = OrdersViewModel.shared

    /// Order string → IdentitySet (accent/title/doctrineLine/sting).
    private func set(_ order: String) -> IdentitySet? {
        IdentitySet(rawValue: order.lowercased())
    }
    private func accent(_ order: String) -> Color { set(order)?.accent ?? .brandCyan }
    /// "the Stormborn" gibi halk adı (title'dan).
    private func people(_ order: String) -> String {
        switch set(order) {
        // Ad kanonik (Still Hand · Stormborn · Unbroken iki dilde aynı); EN
        // cümle içi "the" TR'ye taşınmaz → tablodan gelir.
        case .bushido: return AppLocale.t("purchase.orders.people.bushido")
        case .tempest: return AppLocale.t("purchase.orders.people.tempest")
        case .tetsu: return AppLocale.t("purchase.orders.people.tetsu")
        case .none: return AppLocale.t("orderhub.people.none")
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
            if let s = vm.standings, s.available, let orders = s.orders {
                content(s, orders: orders)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandCyan)
            } else {
                unavailableState
            }
        }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .debugForceOrderJoinState)) { _ in
            b7DebugForceJoin = true
        }
        #endif
        .pageTitle(AppLocale.t("page.orders"))
        .onAppear {
            vm.fetchIfStale()
            salutes.loadIfStale()
        }
    }

    @ViewBuilder
    private func content(_ s: OrderStandingsData, orders: [OrderStandingDTO]) -> some View {
        // B7 nöbeti KAYNAKTA gate'lenir: `me` bu ekrandaki her şeyin türediği
        // tek değer (`myOrder`, hero aksanı, üye sayısı, arma salonu, standing).
        // Aşağıdaki `me` yerine `s.me` kullanmak nöbeti MELEZ bir sayfa üretir
        // (üyeye ait hero + üye-olmayan boş durumu) — yani kanıtladığı şey
        // hiçbir oyuncunun görmediği bir ekran olurdu.
        let me = b7ForceJoinState ? nil : s.me
        let myOrder = me?.order
        let heroAccent = myOrder.map(accent) ?? .brandPurple
        // Kendi Order'ının GERÇEK üye sayısı (server-authoritative) — aidiyet sayıya döner.
        let myMembers = myOrder.flatMap { mo in orders.first(where: { $0.order == mo })?.members }
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(16)) {
                OrderHeroBanner(
                    myOrder: myOrder,
                    accent: heroAccent,
                    members: myMembers,
                    doctrineLine: myOrder.flatMap { set($0)?.doctrineLine },
                    peopleName: myOrder.map(people)
                )
                if let me = s.me, let mine = orders.first(where: { $0.order == me.order }) {
                    OrderHomecomingBanner(
                        accent: accent(me.order),
                        peopleName: people(me.order),
                        collectivePoints: mine.points,
                        members: mine.members,
                        weekKey: s.weekKey ?? "",
                        crests: s.crests ?? 0,
                        myRank: me.rank
                    )
                }
                if s.me != nil {
                    CrestHall(
                        crests: s.crests ?? 0,
                        accent: heroAccent,
                        latestWeekKey: s.lastWin?.weekKey
                    )
                }
                if let me = s.me,
                   let settlementAt = s.settlementAt,
                   let closesIn = convergenceClosingWindow(settlementAt),
                   let race = convergenceRace(orders: orders, myOrder: me.order) {
                    OrderConvergenceUrgencyCard(
                        accent: accent(me.order),
                        behind: race.behind,
                        gapPct: race.gapPct,
                        myPeople: people(me.order),
                        rivalPeople: people(race.rivalOrder),
                        closesIn: closesIn
                    )
                }
                convergence(orders: orders, myOrder: myOrder, weekKey: s.weekKey)
                if let me {
                    myStanding(me, accent: accent(me.order), members: myMembers)
                    if let vanguard = s.vanguard, !vanguard.isEmpty {
                        vanguardSection(vanguard, accent: accent(me.order))
                    }
                    if let feed = s.feed, !feed.isEmpty {
                        feedSection(feed, order: me.order, accent: accent(me.order))
                    }
                } else {
                    joinState
                }
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
    }

    // MARK: - The Convergence (haftalık, per-capita)

    private func convergence(orders: [OrderStandingDTO], myOrder: String?, weekKey: String?) -> some View {
        let maxPer = max(1, orders.map(\.perCapita).max() ?? 1)
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text(AppLocale.t("orders.convergence.title"))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
                    .rdlYazi(.bolum)
                Spacer()
                if let closes = convergenceCloseText(weekKey: weekKey) {
                    HStack(spacing: normalizeWidth(2)) {
                        Image(systemName: "hourglass")
                            .font(.system(size: normalize(7), weight: .bold))
                        Text(closes)
                            .rdlYazi(.satir)
                            .lineLimit(1)
                            .accessibilityLabel(convergenceCloseText(weekKey: weekKey, bicim: { TimeWindow.sesli($0, duragan: true) }) ?? closes)   // X347
                    }
                    .foregroundStyle(Color.brandAmber)
                } else {
                    Text(AppLocale.t("orders.convergence.thisWeek"))
                        .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(Array(orders.enumerated()), id: \.element.order) { index, o in
                    convergenceRow(o, rank: index + 1, isMine: o.order == myOrder, maxPer: maxPer)
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            convergenceObligation(orders: orders, myOrder: myOrder)

            Text(LocalizedStringKey("orderhub.percapita.explain"))
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil.opacity(0.7))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(2))
        }
    }

    private func convergenceRow(_ o: OrderStandingDTO, rank: Int, isMine: Bool, maxPer: Int) -> some View {
        let acc = accent(o.order)
        let frac = min(1.0, Double(o.perCapita) / Double(maxPer))
        return VStack(spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text("\(rank)")
                    .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(rank == 1 ? Color.brandGold : Color.rdlSolukIkincil)
                    .frame(width: normalizeWidth(16))
                Text(people(o.order))
                    .foregroundStyle(isMine ? acc : Color.rdlMetin)
                    .rdlYazi(.bolum)
                if isMine {
                    Text(AppLocale.t("etiket.you"))
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                        .foregroundStyle(acc)
                        .tracking(1)
                        .padding(.vertical, 0).padding(.horizontal, normalizeWidth(4))
                        .brandChipBackground(accent: acc)
                }
                Spacer()
                // ZERO LAW (Doktrin 2. Kural) — henüz puan üretmemiş Order
                // "0 / member" basmaz; disiplin sayacı kelimeyle konuşur.
                Text(AppLocale.t("orderhub.perMember", o.perCapita > 0 ? formatToShortNumber(o.perCapita, dil: AppLocale.paraDili) : ZeroLaw.notYet))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            // per-capita bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: normalize(2))
                        .fill(Color.rdlGirdi)
                        .frame(height: normalizeHeight(6))
                    RoundedRectangle(cornerRadius: normalize(2))
                        .fill(acc.opacity(isMine ? 1 : 0.7))
                        .frame(width: max(normalizeWidth(6), geo.size.width * frac), height: normalizeHeight(6))
                }
            }
            .frame(height: normalizeHeight(6))
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(isMine ? acc.opacity(0.1) : Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(acc.opacity(isMine ? 0.4 : 0.15), lineWidth: isMine ? 1 : 0.5)
                )
                .shadow(color: isMine ? acc.glowShadow() : .clear, radius: isMine ? normalize(6) : 0)
        )
    }

    // MARK: - Convergence obligation (Core 5 — server-truth per-capita margin)

    /// Pasif sıralamayı "sen olmazsan Order bu hafta kaybeder" yükümlülüğüne çeviren
    /// TEK satır. orders array-order = görünen rank (backend computeOrderTotals
    /// perCapita-desc sort'u); aynı diziden türetilir → tablonun rank'leriyle asla
    /// çelişmez. Fark = komşu-rank perCapita basit çıkarması (server-authoritative,
    /// uydurma yok). myOrder nil / bulunamaz / margin 0 → nil (satır GİZLİ).
    private func obligationLine(orders: [OrderStandingDTO], myOrder: String?) -> (text: String, leading: Bool)? {
        guard let myOrder, let idx = orders.firstIndex(where: { $0.order == myOrder }) else { return nil }
        let mine = orders[idx]
        if idx == 0 {
            guard orders.count > 1 else { return nil }
            let margin = mine.perCapita - orders[1].perCapita
            guard margin > 0 else { return nil }
            return (AppLocale.t("orderhub.obligation.leading", formatToShortNumber(margin, dil: AppLocale.paraDili)), true)
        } else {
            let ahead = orders[idx - 1]
            let margin = ahead.perCapita - mine.perCapita
            guard margin > 0 else { return nil }
            return (AppLocale.t("orderhub.obligation.behind", peopleTitle(myOrder), idx + 1,
                                formatToShortNumber(margin, dil: AppLocale.paraDili), people(ahead.order)), false)
        }
    }

    /// people() "the Stormborn" → cümle başı "The Stormborn".
    private func peopleTitle(_ order: String) -> String {
        let p = people(order)
        return p.prefix(1).buyukHarf(.kod) + p.dropFirst()
    }

    /// Convergence obligation strip — doktrin aksanı (kazanılmış kimlik rengi;
    /// brandGold DEĞİL). Veri yoksa hiç render olmaz (sıfır regresyon).
    @ViewBuilder
    private func convergenceObligation(orders: [OrderStandingDTO], myOrder: String?) -> some View {
        if let ob = obligationLine(orders: orders, myOrder: myOrder), let mo = myOrder {
            let acc = accent(mo)
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                Image(systemName: ob.leading ? "shield.lefthalf.filled" : "flame.fill")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(acc)
                    .padding(.top, normalize(0))
                Text(ob.text)
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(acc.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(acc.opacity(0.32), lineWidth: 1)
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(2))
        }
    }

    /// weekKey = haftanın Pazartesi-UTC ISO tarihi "YYYY-MM-DD" (backend utcWeekKey,
    /// orders.service.ts). Convergence bir sonraki Pazartesi 00:00 UTC'de kapanır
    /// (hafta Pzt→Pzt, UTC — settlement rollover'ı bu sınırda). "CLOSES IN 2d 6h".
    /// Parse edilemez / geçmiş sınır → nil (statik "This week" fallback, uydurma
    /// deadline yok). Render-anında hesaplanır (gün-uzaklıkta 1Hz timer israfı yok).
    private func convergenceCloseText(weekKey: String?, bicim: (Int) -> String = TimeWindow.uzak) -> String? {
        guard let weekKey, let close = convergenceCloseDate(weekKey: weekKey) else { return nil }
        let secs = Int(close.timeIntervalSinceNow)
        guard secs > 0 else { return nil }
        return AppLocale.t("orders.hub.closesIn", bicim(secs))
    }

    /// "YYYY-MM-DD" (Pazartesi-UTC) → bir sonraki Pazartesi 00:00 UTC (kapanış anı).
    private func convergenceCloseDate(weekKey: String) -> Date? {
        let parts = weekKey.split(separator: "-")
        guard parts.count == 3,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]),
              let utc = TimeZone(identifier: "UTC") else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = utc
        var c = DateComponents()
        c.year = y; c.month = m; c.day = d
        c.hour = 0; c.minute = 0; c.second = 0
        guard let monday = cal.date(from: c) else { return nil }
        return cal.date(byAdding: .day, value: 7, to: monday)
    }

    // MARK: - Forward urgency helpers (server-truth close-window + close race)

    /// Human "closes in Nh" label from the server's REAL settlement deadline —
    /// only within the closing window (future, <=48h). Nil otherwise, so the
    /// forward-urgency card never shows a fabricated or stale countdown.
    private func convergenceClosingWindow(_ settlementAt: String) -> String? {
        guard let secs = TimeWindow.secondsRemaining(iso: settlementAt),
              secs > 0, secs <= TimeWindow.liveThreshold else { return nil }
        let hours = Double(secs) / 3600
        // KARAR 58 (d): EN `4H` · TR `4 SA`
        return hours < 1 ? AppLocale.t("orderhub.window.underHour")
                         : SureBirimi.saat(Int(hours.rounded())).buyukHarf(.dil)
    }

    /// Real per-capita race summary for the forward-urgency card. Returns a
    /// value ONLY when my Order is within striking distance (<=15% per-capita)
    /// of the Crest — chasing the leader, or defending a thin lead. Pure server
    /// truth: no fabricated closeness. Nil when the race isn't genuinely close.
    private func convergenceRace(orders: [OrderStandingDTO], myOrder: String) -> ConvergenceRace? {
        guard orders.count >= 2,
              let mine = orders.first(where: { $0.order == myOrder }) else { return nil }
        let sorted = orders.sorted { $0.perCapita > $1.perCapita }
        guard let leader = sorted.first else { return nil }
        let strikingFraction = 0.15
        if leader.order == myOrder {
            // I lead — is a rival within striking distance behind me?
            let rival = sorted[1]
            let lead = mine.perCapita - rival.perCapita
            guard lead >= 0 else { return nil }
            let frac = Double(lead) / Double(max(1, mine.perCapita))
            guard frac <= strikingFraction else { return nil }
            return ConvergenceRace(behind: false, gapPct: max(1, Int((frac * 100).rounded())), rivalOrder: rival.order)
        } else {
            // I chase — am I within striking distance of the lead?
            let gap = leader.perCapita - mine.perCapita
            guard gap > 0 else { return nil }
            let frac = Double(gap) / Double(max(1, leader.perCapita))
            guard frac <= strikingFraction else { return nil }
            return ConvergenceRace(behind: true, gapPct: max(1, Int((frac * 100).rounded())), rivalOrder: leader.order)
        }
    }

    // MARK: - Senin standing'in

    /// `members`: kuşanılan Order'ın SUNUCU sayacı (`orders.first(where:)?.members`).
    /// Alt satırdaki nüfus iddiasının TEK kanıtı budur — bkz. overlay yorumu.
    private func myStanding(_ me: OrderMeDTO, accent: Color, members: Int?) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("orders.yourContribution"))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)
                // ZERO LAW (Doktrin 2. Kural) — haftalık Convergence reset'inden
                // sonra katkı "0" basıyordu; sıralanmamış üye "—" görüyordu.
                Text(me.points > 0 ? formatToShortNumber(me.points, dil: AppLocale.paraDili) : ZeroLaw.notYet)
                    .font(.monoOlcekli(normalize(me.points > 0 ? 20 : 13), relativeTo: me.points > 0 ? .title2 : .footnote, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.countVoice(me.points, label: AppLocale.t("a11y.noun.contributionPoints")))
                    .foregroundStyle(accent)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(AppLocale.t("orders.yourRank"))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)
                let rankText = ZeroLaw.rank(me.rank)
                Text(rankText)
                    .font(.monoOlcekli(normalize(ZeroLaw.isWord(rankText) ? 13 : 20), relativeTo: ZeroLaw.isWord(rankText) ? .footnote : .title2, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.rankVoice(me.rank))
                    .foregroundStyle(Color.rdlMetin)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(accent.opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: normalize(12)).strokeBorder(accent.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
        .overlay(alignment: .bottom) {
            // ═══ AUTHENTICITY — "You are not alone" BİR NÜFUS İDDİASIDIR ═══
            //
            // Bu satır KOŞULSUZ basılıyordu. Tek üyeli bir Order'da cümle
            // düpedüz YALANDI; ve yalan söyleyen bir aidiyet cümlesi, aidiyeti
            // kurmak yerine bitirir. Aynı kusur bu ekranda BİR KEZ daha
            // görülmüştü: hero'daki "1 STAND THIS WEEK" (yukarıdaki
            // `members >= 3` kapısı). Orada bir SAYI ifşa ediyordu, burada bir
            // İDDİA — kanıtı ikisinde de aynı alan.
            //
            // KANIT NEDİR: `members`, sunucunun BU HAFTA katkı üretmiş DISTINCT
            // kullanıcı sayacıdır (`orders.service.ts computeOrderTotals` →
            // `groupBy(order)._count.userId`) — üyelik değil, haftalık emek.
            //
            // EŞİK NEDEN 2 (hero'nun 3'ü DEĞİL): hero'daki 3, bir SAYIYI
            // gösterip küçük dünyayı ifşa etmemek içindi. Burada sayı yok,
            // yalnız iddia var; ve `members >= 2` iken sayılanlardan en az
            // BİRİ ben olamam (ben en fazla bir kişiyim) → cümle KANITLI doğru.
            //
            // 0/1/nil NİYE "yalnızsın" DEĞİL: tersi de kanıtlı değildir.
            // `me` sahiplikten türer (`resolveUserOrder`), `members` ise
            // katkıdan; bu hafta hiç katkı üretmediysem satırım hiç doğmamış
            // olabilir — o hâlde `members == 1` olan kişi BEN DEĞİL, bir
            // BAŞKASI olabilir. Kanıtsız iki cümleden hiçbiri kurulmaz:
            // yalnız her hâlde doğru olan yarısı (katkın kolektife akar)
            // konuşur, iddia susar.
            let nufusKanitli = (members ?? 0) >= 2
            Text(AppLocale.t(nufusKanitli ? "orderhub.feeds.line" : "orderhub.feeds.quiet", people(me.order)))
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil.opacity(0.7))
                .padding(.top, normalizeHeight(4))
                .offset(y: normalizeHeight(20))
        }
        .padding(.bottom, normalizeHeight(20))
    }

    // MARK: - Vanguard (grup içi tanınma)

    private func vanguardSection(_ vanguard: [OrderVanguardItemDTO], accent: Color) -> some View {
        // Authenticity D1 (yasa 1,2) — tek-girişli hal (yalnız ben): boş yarışta
        // kendine taç takma utancı yerine tekil nöbet dili; taç yalnız gerçek
        // çok-kişili yarışta görünür.
        let solo = vanguard.count == 1 && vanguard.first?.isMe == true
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t(solo ? "orderHub.week.solo" : "orderHub.week.vanguard"))
                .foregroundStyle(accent.opacity(0.85))
                .rdlYazi(.bolum)
                .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(4)) {
                ForEach(vanguard) { v in
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        HStack(spacing: normalizeWidth(8)) {
                            Image(systemName: (v.rank == 1 && !solo) ? "crown.fill" : "shield.fill")
                                .font(.system(size: normalize(11), weight: .bold))
                                .foregroundStyle((v.rank == 1 && !solo) ? Color.brandGold : accent.opacity(0.7))
                                .frame(width: normalizeWidth(18))
                            Text(v.name)
                                .font(.inter(normalize(12), weight: .semibold))
                                .foregroundStyle(v.isMe ? accent : Color.rdlMetin)
                                .lineLimit(1)
                            if v.isMe {
                                Text(AppLocale.t("etiket.you"))
                                    .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                                    .foregroundStyle(accent).tracking(1)
                            }
                            Spacer()
                            // ZERO LAW — Vanguard satırı "0" basmaz.
                            Text(v.points > 0 ? formatToShortNumber(v.points, dil: AppLocale.paraDili) : ZeroLaw.notYet)
                                .font(.monoOlcekli(normalize(v.points > 0 ? 11 : 9), relativeTo: .caption2, weight: .black))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(Color.rdlMetin)
                        }
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(6))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(v.isMe ? accent.opacity(0.1) : Color.rdlKart)
                        )
                        if v.isMe {
                            vanguardRivalCallout(vanguard, accent: accent)
                        }
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Vanguard komşu rakip (isMe satırının hemen altı — çift yönlü bağ)

    /// isMe satırının hemen altında: GERÇEK vanguard puan farkından TÜRETİLMİŞ,
    /// isimli komşu rakip(ler). Bir üstteki koltuk (rank-1) → imrenme→eylem; bir
    /// alttaki takipçi (rank+1) → kayıp-kaçınma (koltuğunu savun). Sadece server-
    /// truth çıkarma; isMe vanguard'da yoksa ya da pozitif komşu farkı yoksa satır
    /// YOK (uydurma sosyal-kanıt yok). Chat'siz görünür karşılıklı-bağ (ban-proof).
    /// Yeni veri/host/animasyon yok — düz koşullu copy.
    @ViewBuilder
    private func vanguardRivalCallout(_ vanguard: [OrderVanguardItemDTO], accent: Color) -> some View {
        if let me = vanguard.first(where: { $0.isMe }) {
            let above = vanguard.first(where: { $0.rank == me.rank - 1 })
            let below = vanguard.first(where: { $0.rank == me.rank + 1 })
            let aheadGap = above.map { $0.points - me.points } ?? 0
            let behindGap = below.map { me.points - $0.points } ?? 0
            if (above != nil && aheadGap > 0) || (below != nil && behindGap > 0) {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    if let above, aheadGap > 0 {
                        vanguardRivalRow(
                            icon: "arrow.up.forward",
                            // Denetim fix — "one more chain takes their seat" koşulsuz
                            // VAADDİ (gap>chain-değeriyse yanlış); server-truth-only copy.
                            text: AppLocale.t("orderhub.rival.ahead", above.name, formatToShortNumber(aheadGap, dil: AppLocale.paraDili)),
                            accent: accent
                        )
                    }
                    if let below, behindGap > 0 {
                        vanguardRivalRow(
                            icon: "shield.fill",
                            text: AppLocale.t("orderhub.rival.behind", below.name, formatToShortNumber(behindGap, dil: AppLocale.paraDili)),
                            accent: accent
                        )
                    }
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.top, normalizeHeight(0))
            }
        }
    }

    private func vanguardRivalRow(icon: String, text: String, accent: Color) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(6)) {
            Image(systemName: icon)
                .font(.system(size: normalize(9), weight: .bold))
                .foregroundStyle(accent.opacity(0.85))
                .frame(width: normalizeWidth(14))
            Text(text)
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
    }

    // MARK: - Order Feed (sosyal-kanıt — "yalnız değilsin")
    //
    // 🔴 2026-09-10 — BU AKIŞ SALT-OKURDU. Ölçüm: bu dosyada
    // `reaction|Reaction|SALUTE|salute|onTapGesture` = **0 isabet**, `/orders`
    // router'ında **tek uç** (GET /standings). Oyunun fiilleri vardı, oyuncunun
    // SÖZÜ yoktu: topluluk akışında yapılabilecek TEK bir jest bile yoktu.
    //
    // SALUTE o boşluğu kapatır ve hakkı KAZANDIRIR, SATMAZ: günlük tanıklık
    // kotası o günkü biyolojik LFA koşusundan doğar (0 koşu = 0 tanıklık),
    // altınla/IAP'la artırılamaz. Ödül TANIK OLUNANA gider ve bir MUSLUK
    // DEĞİLDİR — hiçbir para/puan üretmez, yalnız tanınma.

    private func feedSection(_ feed: [OrderFeedItemDTO], order: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: 4) {
                Circle().fill(Color.brandGreen).frame(width: normalize(6), height: normalize(6))
                Text(String(format: AppLocale.t("orders.hub.live"), people(order)))
                    .foregroundStyle(accent.opacity(0.85))
                    .rdlYazi(.bolum)
                Spacer(minLength: 0)
                witnessBadge(accent: accent)
            }
            .padding(.horizontal, normalizeWidth(16))

            // ② ÖDÜL TANIK OLUNANA GİDER — "seni gören biri vardı".
            // ZERO LAW: kimse görmediyse satır BASILMAZ (sıfır glifi yok).
            if salutes.witnessed > 0 {
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(accent.opacity(0.9))
                    Text(AppLocale.plural("orderhub.witnessed", salutes.witnessed))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, normalizeWidth(16))
            }

            // Kota bittiğinde SEBEBİ söylenir — sessiz ölü buton yok.
            if let refusal = salutes.refusal {
                Text(refusal)
                    .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(2)
                    .padding(.horizontal, normalizeWidth(16))
            }

            VStack(spacing: normalizeHeight(4)) {
                // Canlı uç yüklenene kadar standings feed'i AYNEN görünür
                // (boş ekran flaşı yok); tanıklık jesti yalnız server-truth
                // kimlikli satırlarda açılır — uydurma anahtarla salute YOK.
                if salutes.loaded, !salutes.items.isEmpty {
                    ForEach(salutes.items) { item in
                        feedRow(
                            kind: item.kind,
                            username: item.username,
                            label: item.label,
                            at: item.at,
                            accent: accent,
                            salute: item
                        )
                    }
                } else {
                    ForEach(feed) { f in
                        feedRow(
                            kind: f.kind,
                            username: f.username,
                            label: f.label,
                            at: f.at,
                            accent: accent,
                            salute: nil
                        )
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    /// Kalan tanıklık hakkı. Hak LFA'da kazanılır — 0 ise SEBEBİ yazılır,
    /// rozet sessizce kaybolmaz (ölü yüzey ≠ yok olan yüzey).
    @ViewBuilder
    private func witnessBadge(accent: Color) -> some View {
        if salutes.loaded {
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: normalize(8), weight: .bold))
                Text(salutes.remaining > 0
                     ? AppLocale.plural("orderhub.salutes.left", salutes.remaining)
                     : AppLocale.t("orderhub.salutes.earn"))
                    .rdlYazi(.satir)
                    .skTekSatir()
            }
            .foregroundStyle(salutes.remaining > 0 ? accent.opacity(0.9) : Color.rdlSolukIkincil)
            .padding(.horizontal, normalizeWidth(6))
            .padding(.vertical, normalizeHeight(2))
            .background(
                Capsule().fill((salutes.remaining > 0 ? accent : Color.rdlSolukIkincil).opacity(0.12))
            )
        }
    }

    private func feedRow(
        kind: String,
        username: String,
        label: String,
        at: String,
        accent: Color,
        salute: OrderSaluteItemDTO?
    ) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: kind == "JOIN" ? "person.badge.plus" : (kind == "DROP" ? "sparkles" : "bolt.fill"))
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(accent)
                .frame(width: normalizeWidth(18))
            Text(username)
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .lineLimit(1)
            Text(label)
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(accent.opacity(0.9))
                .lineLimit(1)
            Spacer()
            Text(relativeShort(at))
                .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
            if let salute {
                saluteControl(salute, accent: accent)
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(6))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlKart)
        )
    }

    /// Tek jest. Kendi anın SALUTE ALMAZ — orada sayı bir ÖDÜLDÜR, buton değil.
    @ViewBuilder
    private func saluteControl(_ item: OrderSaluteItemDTO, accent: Color) -> some View {
        if item.mine {
            HStack(spacing: normalizeWidth(2)) {
                Image(systemName: "eye.fill")
                    .font(.system(size: normalize(9), weight: .bold))
                // ZERO LAW — kimse görmediyse sayı basılmaz.
                if item.salutes > 0 {
                    Text("\(item.salutes)")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                }
            }
            .foregroundStyle(item.salutes > 0 ? accent.opacity(0.9) : Color.rdlSolukIkincil)
            .frame(minWidth: normalizeWidth(26), alignment: .trailing)
        } else {
            Button {
                salutes.salute(item.id)
            } label: {
                HStack(spacing: normalizeWidth(2)) {
                    Image(systemName: item.saluted ? "hand.raised.fill" : "hand.raised")
                        .font(.system(size: normalize(10), weight: .bold))
                    if item.salutes > 0 {
                        Text("\(item.salutes)")
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    }
                }
                .foregroundStyle(item.saluted ? accent : (salutes.remaining > 0 ? accent.opacity(0.55) : Color.rdlSolukIkincil))
                .frame(minWidth: normalizeWidth(26), alignment: .trailing)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(item.saluted || salutes.remaining <= 0 || salutes.pending.contains(item.id))
        }
    }

    private func relativeShort(_ iso: String) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        guard let date = f.date(from: iso) ?? plain.date(from: iso) else { return "" }
        let secs = Int(-date.timeIntervalSinceNow)
        // KARAR 58 (d): EN 5m · 4h · 3d · TR 5 dk · 4 sa · 3 gün
        if secs < 60 { return AppLocale.t("sk.zaman.simdi") }
        if secs < 3600 { return SureBirimi.dakika(secs / 60) }
        if secs < 86400 { return SureBirimi.saat(secs / 3600) }
        return SureBirimi.gun(secs / 86400)
    }

    private var joinState: some View {
        OrderJoinPromise()
    }

    private var unavailableState: some View {
        OrderDarkPromise()
    }
}

// MARK: - The Return (dönüş anlatısı — sen yokken dünya hareket etti)

/// Aidiyet salonuna DÖNÜŞTE dünyanın SEN YOKKEN hareket ettiğini anlatır. En son
/// ne zaman geldiğin (UserDefaults snapshot) ile şu anki server-authoritative Order
/// durumu karşılaştırılır; fark, oyuncunun kendi yokluğu üzerinden örülür:
/// "THE STORMBORN RETURN · away 3 days · your Order stood without you" + kolektif
/// puan/üye/Convergence/Crest/rank deltaları. Her ziyarette snapshot yenilenir
/// (birikim). >=1 gün ayrılık VE en az bir gerçek delta yoksa SIFIR iz (uydurma yok).
/// Leaf-izole; repeatForever yok (tek-atış reveal).
private struct OrderHomecomingBanner: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let accent: Color
    let peopleName: String
    let collectivePoints: Int
    let members: Int
    let weekKey: String
    let crests: Int
    let myRank: Int?

    /// Denetim fix (HIGH, build 207) — ÖLÜ onAppear: build 205'te else-Color.clear
    /// kaldırılınca (spacing fix'i doğruydu) Group boş kaldığında EmptyView üretir
    /// ve .onAppear HİÇ ateşlenmez → computeOnce hiç koşmaz → banner HİÇBİR ZAMAN
    /// çıkamaz + snapshot hiç tazelenmezdi. Hesap artık INIT'te, oturum-tekil
    /// session-cache ile (idempotent UserDefaults yazımı bir kez/oturum; render-safe).
    private let result: (lines: [String], daysAway: Int)

    @State private var reveal = false

    init(accent: Color, peopleName: String, collectivePoints: Int,
         members: Int, weekKey: String, crests: Int, myRank: Int?) {
        self.accent = accent
        self.peopleName = peopleName
        self.collectivePoints = collectivePoints
        self.members = members
        self.weekKey = weekKey
        self.crests = crests
        self.myRank = myRank
        self.result = Self.sessionResult(
            collectivePoints: collectivePoints, members: members,
            weekKey: weekKey, crests: crests, myRank: myRank
        )
    }

    private var lines: [String] { result.lines }
    private var daysAway: Int { result.daysAway }

    var body: some View {
        // Homecoming yokken optional-nil view (slot yok — build 205 spacing fix'i
        // korunur); banner render edildiğinde kendi onAppear'ı reveal'i sürer.
        Group {
            if !lines.isEmpty {
                banner
            }
        }
    }

    // MARK: - Oturum-tekil hesap (statik cache; parent her render'da init etse
    // de diff/snapshot BİR kez koşar — bayrak süreç-ömürlü).

    private static var sessionComputed = false
    private static var sessionCache: (lines: [String], daysAway: Int) = ([], 0)

    private static func sessionResult(
        collectivePoints: Int, members: Int, weekKey: String,
        crests: Int, myRank: Int?
    ) -> (lines: [String], daysAway: Int) {
        guard !sessionComputed else { return sessionCache }
        sessionComputed = true
        sessionCache = computeDiff(
            collectivePoints: collectivePoints, members: members,
            weekKey: weekKey, crests: crests, myRank: myRank
        )
        return sessionCache
    }

    private var banner: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "flame.circle.fill")
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(accent)
                    .shadow(color: accent.glowShadow(), radius: normalize(5))
                VStack(alignment: .leading, spacing: 0) {
                    Text(String(format: AppLocale.t("orders.hub.return"), peopleName))
                        .foregroundStyle(accent)
                        .rdlYazi(.bolum)
                    Text(daysAway == 1
                        ? AppLocale.t("orderhub.away.one")
                        : AppLocale.t("orderhub.away.many", daysAway))
                        .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .top, spacing: normalizeWidth(6)) {
                        Circle().fill(accent.opacity(0.7))
                            .frame(width: normalize(4), height: normalize(4))
                            .padding(.top, normalize(4))
                        Text(line)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlMetin)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Text(AppLocale.t("orders.welcomeBack"))
                .font(.inter(normalize(9), weight: .semibold))
                .foregroundStyle(accent.opacity(0.85))
                .italic()
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(accent.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: accent.glowShadow(), radius: normalize(6))
        )
        .padding(.horizontal, normalizeWidth(16))
        .opacity(reveal ? 1 : 0)
        .offset(y: reveal ? 0 : normalizeHeight(10))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.1)) { reveal = true }
        }
    }

    /// Snapshot diff — önceki ziyaretten bu yana gerçek deltaları anlatıya çevir,
    /// sonra snapshot'ı bir sonraki dönüş için güncelle. Oturumda tek kez
    /// (sessionResult çağırır; init-time — dead-onAppear fix'i).
    private static func computeDiff(
        collectivePoints: Int, members: Int, weekKey: String,
        crests: Int, myRank: Int?
    ) -> (lines: [String], daysAway: Int) {
        let kSeen = "ordersHomecomingLastSeen"
        let kPoints = "ordersHomecomingCollectivePoints"
        let kMembers = "ordersHomecomingMembers"
        let kWeek = "ordersHomecomingWeekKey"
        let kCrests = "ordersHomecomingCrests"
        let kRank = "ordersHomecomingMyRank"
        let d = UserDefaults.standard
        let prevSeen = d.object(forKey: kSeen) as? Double

        // Snapshot'ı her ziyarette güncelle (gelecekteki dönüşler için taban).
        defer {
            d.set(Date().timeIntervalSince1970, forKey: kSeen)
            d.set(collectivePoints, forKey: kPoints)
            d.set(members, forKey: kMembers)
            d.set(weekKey, forKey: kWeek)
            d.set(crests, forKey: kCrests)
            if let myRank { d.set(myRank, forKey: kRank) } else { d.removeObject(forKey: kRank) }
        }

        guard let prevSeen else { return ([], 0) } // ilk ziyaret → tohumla, banner yok
        let last = Date(timeIntervalSince1970: prevSeen)
        // 🔒 SEALED-by-referent (2026-08-17): `Calendar.current` (cihaz-yerel)
        // BURADA DOĞRUDUR ve UTC'ye çevrilmeyecek. Gerekçe, K1'in söktüğü
        // `Calendar.current.isDateInToday` ile ARADAKİ FARK:
        //
        //   · K1'in kapattığı yerlerde referans SUNUCUNUN puanladığı şeydi
        //     (chain/streak, `Date.UTC` ile kesiliyor) → cihaz saati yanlış
        //     cevap veriyordu ve seri sessizce kırılıyordu.
        //   · BURADA referans `ordersHomecomingLastSeen`: oyuncunun BU EKRANA
        //     en son ne zaman baktığı. Tamamen yerel bir olgu, sunucu
        //     karşılığı YOK, ve anlatı "sen yokken şunlar oldu" — yani
        //     oyuncunun KENDİ günleri. Bunu UTC'ye çevirmek cümleyi daha
        //     doğru değil daha SOĞUK yapardı (00:00 UTC = TR 03:00; gece
        //     bakan oyuncuya "1 gün önce" yerine "2 gün önce" denirdi).
        //
        // KURAL (tek cümle, `DojoReturnCardHost.daysAway` başlığında da yazılı):
        // **gün sayısı, REFERANSININ saatinde ölçülür.** Denetim burayı UTC'ye
        // çevirmek isterse: REJECTED — referans yerel.
        let away = Calendar.current.dateComponents([.day], from: last, to: Date()).day ?? 0
        guard away >= 1 else { return ([], 0) } // aynı gün → dönüş anlatısı yok

        var out: [String] = []
        let prevWeek = d.string(forKey: kWeek)
        // Denetim fix — weekKey "" sentineli (server nil) yanlış "new Convergence"
        // tetiklemesin: iki taraf da DOLU ve farklıysa gerçek hafta değişimi.
        if let prevWeek, !prevWeek.isEmpty, !weekKey.isEmpty, prevWeek != weekKey {
            out.append(AppLocale.t("orderhub.home.newWeek"))
        }
        let dp = collectivePoints - d.integer(forKey: kPoints)
        if dp > 0 {
            out.append(AppLocale.t("orderhub.home.points", formatToShortNumber(dp, dil: AppLocale.paraDili)))
        }
        let dm = members - d.integer(forKey: kMembers)
        if dm > 0 {
            out.append(String(format: AppLocale.t("orderhub.away.joined"), "\(dm)"))
        }
        let dc = crests - d.integer(forKey: kCrests)
        if dc > 0 {
            out.append(AppLocale.plural("orderhub.home.crests", dc))
        }
        if let myRank, let prevRank = d.object(forKey: kRank) as? Int, myRank > prevRank {
            out.append(AppLocale.t("orderhub.home.slipped", myRank))
        }

        guard !out.isEmpty else { return ([], 0) } // gerçek değişim yoksa uydurma yok → gizli
        return (Array(out.prefix(3)), away)
    }
}

// MARK: - The Crest Hall (kalıcı zafer rafı — Convergence Crest'leri biriker)

/// Order sisteminin TACI: haftalık Convergence zaferinin TEK kalıcı ödülü olan
/// Crest'ler, görünmez bir INTEGER yerine biriken bir trophy rafı olarak durur
/// (Monopoly Go "görünür dünya inşa et" biriktirme çengeli + Core 4 sahiplik +
/// Core 6 boş-plinth aspirasyonu). Dönüşte (ve ileride ENTER THE HALL tap'inde)
/// ilk bakılan yer — "inşa ettiğim dünya".
///
/// DÜRÜST: yalnız server-truth render edilir — `crests` COUNT + kuşanılan Order
/// accent'i. Sahip olmadığımız per-hafta history UYDURULMAZ: N özdeş kazanılmış
/// Crest dizilir, yalnız EN YENİ token server `latestWeekKey` (lastWin.weekKey)
/// ile işaretlenir; o da yoksa tümü özdeş kalır. brandGold KULLANILMAZ (token
/// accent'te — kazanılmamış altın ihlali yok). En yeni token'a, o hafta daha önce
/// görülmediyse (orderWinCelebrated deseni: UserDefaults weekKey key'i) ilk görüşte
/// TEK-ATIŞ ember bloom (0->1 genişleyip söner, opacity 1-bloom — bu dosyadaki
/// OrderHeroBanner.bloom precedent'i; repeatForever YOK → onDisappear snap GEREKMEZ).
/// crests==0 → gravür boş plinth. Leaf-izole; full-screen host DEĞİL (exclusion
/// gate gerekmez); ses YOK (zafer sting'i checkVictory achievement host'unun).
private struct CrestHall: View {
    let crests: Int
    let accent: Color
    /// En yeni kazanılmış Crest'in hafta anahtarı (server lastWin.weekKey) —
    /// YALNIZ bu token işaretlenir/ember alır; nil/boş ise tümü özdeş kalır.
    let latestWeekKey: String?

    @State private var reveal = false
    @State private var emberBloom: CGFloat = 0
    @State private var appeared = false

    /// Ember'ı gören son hafta — yeni zafer başına TEK-ATIŞ (orderWinCelebrated deseni).
    private let kEmberSeen = "crestHallEmberWeekKey"

    private var hasLatest: Bool { !(latestWeekKey ?? "").isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            header
            if crests > 0 {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: normalize(46), maximum: normalize(60)), spacing: normalizeWidth(8))],
                    spacing: normalizeHeight(8)
                ) {
                    ForEach(0..<crests, id: \.self) { i in
                        token(isNewest: hasLatest && i == crests - 1)
                    }
                }
            } else {
                emptyPlinth
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(accent.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.horizontal, normalizeWidth(16))
        .opacity(reveal ? 1 : 0)
        .offset(y: reveal ? 0 : normalizeHeight(8))
        .onAppear(perform: computeOnce)
    }

    private var header: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: normalize(13), weight: .bold))
                .foregroundStyle(accent)
            VStack(alignment: .leading, spacing: 0) {
                Text(AppLocale.t("orders.crestHall"))
                    .foregroundStyle(accent.opacity(0.9))
                    .rdlYazi(.bolum)
                Text(crests > 0
                     ? AppLocale.plural("orderhub.crestHall.won", crests)
                     : AppLocale.t("orderhub.crestHall.record"))
                    .font(.inter(normalize(9), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
            if crests > 0 {
                Text("\(crests)")
                    .font(.system(size: normalize(16), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
            }
        }
    }

    /// Tek Crest token'ı — kuşanılan Order accent'inde shield sigil. En yeni
    /// (isNewest) olan hafif vurgulu + arkasında ilk-görüş ember bloom'u.
    private func token(isNewest: Bool) -> some View {
        ZStack {
            if isNewest {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.5), accent.opacity(0.12), .clear],
                            center: .center, startRadius: 0, endRadius: normalize(26)
                        )
                    )
                    .frame(width: normalize(52), height: normalize(52))
                    .scaleEffect(0.5 + emberBloom)
                    .opacity(Double(1 - emberBloom))
                    .allowsHitTesting(false)
            }
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: normalize(20), weight: .bold))
                .foregroundStyle(accent)
                .shadow(color: accent.glowShadow(), radius: normalize(isNewest ? 6 : 3))
        }
        .frame(width: normalize(44), height: normalize(44))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(accent.opacity(isNewest ? 0.14 : 0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(accent.opacity(isNewest ? 0.45 : 0.2), lineWidth: isNewest ? 1 : 0.5)
                )
        )
    }

    /// crests==0 — gravür boş plinth (Core 6 aspirasyon, sahte kıtlık DEĞİL).
    private var emptyPlinth: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "shield")
                .font(.system(size: normalize(32), weight: .light))
                .foregroundStyle(accent.opacity(0.3))
            Text(AppLocale.t("orders.crest.empty"))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(0.22), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                )
        )
    }

    /// Oturumda tek kez: reveal + (yeni zafer ise) newest token ember bloom'u.
    /// Ember 0->1 giderken söner (opacity 1-bloom) — tek-atış, repeatForever yok.
    private func computeOnce() {
        guard !appeared else { return }
        appeared = true
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) { reveal = true }

        guard crests > 0, let latestWeekKey, !latestWeekKey.isEmpty else { return }
        let d = UserDefaults.standard
        guard d.string(forKey: kEmberSeen) != latestWeekKey else { return }
        d.set(latestWeekKey, forKey: kEmberSeen)
        withAnimation(RDLMotion.honest(.easeOut(duration: 1.1).delay(0.35))) { emberBloom = 1 }
    }
}

// MARK: - Forward urgency card (the week is closing — one-shot, server-truth)

/// Descriptor for a genuinely close Convergence race (per-capita). `behind`:
/// I chase the leader; else I defend a thin lead. `gapPct`: whole-percent
/// per-capita gap. `rivalOrder`: the Order on the other side of that gap.
private struct ConvergenceRace {
    let behind: Bool
    let gapPct: Int
    let rivalOrder: String
}

/// The Convergence's FORWARD pull (Core 5 belonging + Core 6 scarcity + Core 8
/// loss): when the server hands in a REAL, near settlement deadline AND a
/// genuinely close per-capita race, this card frames what THIS week still
/// decides — "you are 4% from the Crest, the week closes in 9h." Pure server
/// truth (the caller renders it only when both real signals are present; never
/// fabricated). Worn accent, one-shot reveal, no repeatForever. Leaf-isolated;
/// an inline card (not a full-screen host) so it needs no celebration-exclusion.
private struct OrderConvergenceUrgencyCard: View {
    let accent: Color
    let behind: Bool
    let gapPct: Int
    let myPeople: String
    let rivalPeople: String
    let closesIn: String

    @State private var reveal = false

    private var headline: String {
        behind ? AppLocale.t("orderhub.urgency.behind", myPeople.buyukHarf(.kod))
               : AppLocale.t("orderhub.urgency.ahead")
    }
    /// KARAR 52 (i): yüzde oyuncunun dilinde — EN `12%` · TR `%12`.
    private var gap: String { SKSayi.bps(Double(gapPct * 100), dil: AppLocale.paraDili, hane: 0...0) }
    private var detail: String {
        behind
            ? String(format: AppLocale.t("orderhub.gap.behind"), gap)
            : String(format: AppLocale.t("orderhub.gap.ahead"), rivalPeople, gap)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "hourglass")
                    .font(.system(size: normalize(14), weight: .bold))
                    .foregroundStyle(accent)
                    .shadow(color: accent.glowShadow(), radius: normalize(5))
                Text(headline)
                    .foregroundStyle(accent)
                    .rdlYazi(.bolum)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: normalizeWidth(6))
                Text(String(format: AppLocale.t("orders.hub.closesIn"), closesIn))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)
                    .fixedSize()
            }
            Text(detail)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(accent.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: accent.glowShadow(), radius: normalize(6))
        )
        .padding(.horizontal, normalizeWidth(16))
        .opacity(reveal ? 1 : 0)
        .offset(y: reveal ? 0 : normalizeHeight(10))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.1)) { reveal = true }
        }
    }
}

// MARK: - Hero banner (girişte tek-atış bloom + karakter selamı)

/// Aidiyet salonuna GİRİŞTE doktrin seni KARŞILAR (DI ana-ekran karşılaması +
/// MLBB hero-select duruşu damarı): accent radial bloom bir kez açılıp söner,
/// flame spring ile ölçeklenir, başlık fade+rise ile gelir, ve kuşandığın
/// doktrinin leitmotif'i (davul/örs/fırtına) yumuşakça çalar — SignIn login-sting
/// precedent'i ("evine döndün"). Selam oturumda bir kez (spam yok); bloom her
/// girişte. repeatForever YOK.
private struct OrderHeroBanner: View {
    let myOrder: String?
    let accent: Color
    let members: Int?
    let doctrineLine: String?
    let peopleName: String?

    @State private var bloom: CGFloat = 0
    @State private var iconScale: CGFloat = 0.7
    @State private var textIn = false

    @MainActor private static var greetedThisSession = false

    var body: some View {
        ZStack {
            StarfieldBackdrop(starCount: 50, height: normalizeHeight(176), accent: accent)

            // Giriş bloom — accent radial, bir kez genişler+söner (tek atış).
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.opacity(0.45), accent.opacity(0.1), .clear],
                        center: .center, startRadius: 0, endRadius: normalize(85)
                    )
                )
                .frame(width: normalize(170), height: normalize(170))
                .scaleEffect(0.4 + bloom)
                .opacity(Double(1 - bloom) * 0.9)
                .offset(y: -normalizeHeight(26))
                .allowsHitTesting(false)

            VStack(spacing: normalizeHeight(6)) {
                Image(systemName: myOrder != nil ? "flame.fill" : "person.3.fill")
                    .font(.system(size: normalize(20), weight: .bold))
                    .foregroundStyle(accent)
                    .scaleEffect(iconScale)
                    .shadow(color: accent.glowShadow(), radius: normalize(10))
                if let peopleName {
                    Text(AppLocale.t("orders.youAreOneOf"))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)
                    Text(peopleName.buyukHarf(.kod))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(accent)
                    if let doctrineLine {
                        Text(doctrineLine)
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .italic()
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(24))
                    }
                    // Authenticity D1 (yasa 1,2) — az-nüfus hali: '1 STAND THIS
                    // WEEK' tek-kullanıcılı dünyayı ifşa ediyordu. members<3 iken
                    // sayaç yerine onurlu tekil copy; sayı asla uydurulmaz.
                    if let members, members >= 3 {
                        Text(AppLocale.t("orderhub.standThisWeek", formatToShortNumber(members, dil: AppLocale.paraDili)))
                            .foregroundStyle(accent.opacity(0.9))
                            .rdlYazi(.satir)
                            .padding(.top, normalizeHeight(0))
                    } else if let members, members > 0 {
                        Text(AppLocale.t("orders.firstToStand"))
                            .foregroundStyle(accent.opacity(0.9))
                            .rdlYazi(.mantra)
                            .padding(.top, normalizeHeight(0))
                    }
                    // Crest count elevated to THE CREST HALL (scroll section, member path).
                } else {
                    Text(AppLocale.t("orders.threeOrders"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            // Görsel tur 2026-08 — parlak starfield parçacığı doktrin sözünün
            // satır içine düşüyordu ("Don't·measure" izlenimi). Metin bloğunun
            // altına kenarsız yumuşak radial scrim: arkadaki yıldızları hafifçe
            // söndürür, starfield kimliği korunur (parçacık dışlama yok — minimal).
            .background(
                RadialGradient(
                    colors: [Color.rdlGolge(0.38), .clear],
                    center: .center, startRadius: 0, endRadius: normalize(130)
                )
                .allowsHitTesting(false)
            )
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(8))
        }
        .onAppear { entrance() }
    }

    private func entrance() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { iconScale = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { bloom = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.12)) { textIn = true }
        // Karakter selamı — oturumda bir kez (spam yok); worn doktrin leitmotif'i.
        if let myOrder, let sting = IdentitySet(rawValue: myOrder.lowercased())?.sting,
           !Self.greetedThisSession {
            Self.greetedThisSession = true
            SFXManager.shared.playEnhanced(sting, haptic: .light)
        }
    }
}

// MARK: - Boş/kilitli aidiyet durumları (CR locked-card anticipation; one-shot)

/// "Doktrin kazan, Order'a katıl" anı = kilitli-ama-arzulanan. Üç Order rozeti
/// kendi gerçek aksanlarında sırayla belirir (kilidini açabileceğin üç kart),
/// arkada nötr mor bloom bir kez açılıp söner. Kopya korunur; repeatForever/ses YOK.
private struct OrderJoinPromise: View {
    /// B7 — bu boş durumun **yönlendiren butonu** için (AN-5 şablonu).
    @EnvironmentObject private var router: MainFlowRouter
    @State private var bloom: CGFloat = 0
    @State private var orbsIn = false
    @State private var textIn = false

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.brandPurple.opacity(0.3), .clear],
                            center: .center, startRadius: 0, endRadius: normalize(56)
                        )
                    )
                    .frame(width: normalize(112), height: normalize(112))
                    .scaleEffect(0.5 + bloom)
                    .opacity(Double(1 - bloom))
                    .allowsHitTesting(false)
                HStack(spacing: normalizeWidth(12)) {
                    ForEach(Array(IdentitySet.allCases.enumerated()), id: \.offset) { i, line in
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: normalize(20), weight: .bold))
                            .foregroundStyle(line.accent.opacity(0.85))
                            .shadow(color: line.accent.glowShadow(), radius: normalize(5))
                            .opacity(orbsIn ? 1 : 0)
                            .scaleEffect(orbsIn ? 1 : 0.6)
                            .animation(
                                .spring(response: 0.45, dampingFraction: 0.7).delay(Double(i) * 0.1),
                                value: orbsIn
                            )
                    }
                }
            }
            VStack(spacing: normalizeHeight(6)) {
                Text(AppLocale.t("orders.joinRequirement"))
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t("orders.hub.belongBody"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(32))

                // ═══ B7 — BAĞ ZİNCİRİ: "oyuncuların da bağ kurabileceği" ═══
                //
                // Bu ekran glif ✅ + başlık ✅ + SEBEP ✅ taşıyordu ama AN-5 boş
                // durum sözleşmesinin DÖRDÜNCÜ parçası — **yönlendiren buton** —
                // yoktu. Yani oyunun TEK oyuncu-oyuncu bağı olan Orders, üye
                // olmayana *"doktrin kazan"* diyor ve **nereden** kazanılacağını
                // söylemiyordu. `referans/24 §3.1`in yasakladığı hâlin kendisi:
                // *"sonraki adımı tetikleyen somut öğe ne?"*
                //
                // KOŞULSUZ, ve bu SUNUCUDAN doğrulandı (tahmin değil):
                // `orders.service.ts resolveUserOrder` üyeliği **SAHİPLİKTEN**
                // türetiyor (`userItem.quantity > 0`, BUSHIDO_/TEMPEST_/TETSU_
                // önekleri) — kuşanmadan değil. Yani bu dal (`me == nil`)
                // yalnız **hiç doktrin parçası olmayana** görünür; "önce
                // envanterine bak" demek yanlış olurdu. Ekrandaki metin de
                // aynı şeyi söylüyor ve DOĞRU söylüyor: *"Own BUSHIDŌ, TEMPEST
                // or TETSU pieces and you belong."*
                //
                // Metin YENİ ANAHTAR DEĞİL: `equip.empty.cta` birebir aynı
                // eylemi (LFA'ya git) ve aynı varışı anlatıyor; yeni bir dize
                // eklemek 58-mükerrer borcunun doğuş şeklidir (F3.2).
                Button {
                    hapticFeedback()
                    router.pushLFAPlay()
                } label: {
                    Text(AppLocale.t("equip.empty.cta"))
                        .font(.inter(normalize(13), weight: .black))
                        .foregroundStyle(Color.rdlVurguUstu)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(12))
                        .background(Capsule().fill(Color.brandCyan))
                        .skTekSatir()
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(12))
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(6))
        }
        .padding(.vertical, normalizeHeight(16))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { bloom = 1 }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.08)) { orbsIn = true }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.2)) { textIn = true }
        }
    }
}

/// Server-dark Orders ekranı — ölü gri değil, kuşanılan doktrin aksanında
/// (worn yoksa nötr brandCyan) tek-atış bloom + aksanlı ikon. Kopya korunur.
private struct OrderDarkPromise: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var bloom: CGFloat = 0
    @State private var textIn = false

    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.3), accent.opacity(0.06), .clear],
                            center: .center, startRadius: 0, endRadius: normalize(58)
                        )
                    )
                    .frame(width: normalize(116), height: normalize(116))
                    .scaleEffect(0.5 + bloom)
                    .opacity(Double(1 - bloom))
                    .allowsHitTesting(false)
                Image(systemName: "person.3")
                    .font(.system(size: normalize(32), weight: .bold))
                    .foregroundStyle(accent.opacity(0.8))
                    .shadow(color: accent.glowShadow(), radius: normalize(7))
            }
            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("orders.sealed.title"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t("orders.belong"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(6))
        }
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { bloom = 1 }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.1)) { textIn = true }
        }
    }
}

// MARK: - SALUTE (Tanıklık) — akışın TEK oyuncu fiili
//
// ═══ NEDEN AYRI BİR UÇ ═══════════════════════════════════════════════════
// Satırın KİMLİĞİ sunucudan gelmelidir. `OrderFeedItemDTO.id` istemcide
// `"\(username)-\(at)-\(label)"` olarak TÜRETİLİYOR; bir salute'ü o anahtara
// bağlamak, "hangi an" kuralını iki dilde iki kez yazmak olurdu (bu depoda
// aynı kuralın iki yerde durması bir kusur olarak yazılı). `GET /orders/feed`
// server-truth `id` taşır; jest ona bağlanır.
//
// ═══ SUNUCU GERÇEĞİ, İYİMSER YALAN YOK ═══════════════════════════════════
// Sayı ve kota YALNIZ sunucunun döndüğü değerden güncellenir. İyimser
// artırma yok: "dolu alan ≠ doğru değer".

struct OrderSaluteItemDTO: Decodable, Identifiable {
    let id: String
    let username: String
    let kind: String
    let label: String
    let at: String
    let salutes: Int
    let saluted: Bool
    /// Bu an BENİM anım mı — kendi anına tanıklık yasaktır (çiftlik kapısı).
    let mine: Bool
}

struct OrderSaluteAllowanceDTO: Decodable {
    let cap: Int
    let earned: Int
    let spent: Int
    let remaining: Int
    /// Bugünkü biyolojik LFA koşusu — kotanın TEK kaynağı ("0 koşu = 0 tanıklık").
    let lfaRunsToday: Int
}

struct OrderSaluteFeedDTO: Decodable {
    let items: [OrderSaluteItemDTO]
    let allowance: OrderSaluteAllowanceDTO
    /// Son 3 günde BENİM anlarıma gelen tanıklık — ödül tanık olunanındır.
    let witnessed: Int
}

struct OrderSaluteFeedData: Decodable {
    let available: Bool
    let feed: OrderSaluteFeedDTO?
}

struct OrderSaluteFeedResponse: Decodable { let data: OrderSaluteFeedData }

struct OrderSaluteActionData: Decodable {
    let feedEventId: String
    let salutes: Int
    let saluted: Bool
    /// `false` = zaten tanıklık edilmişti (idempotent); kota harcanmadı.
    let fresh: Bool
    let allowance: OrderSaluteAllowanceDTO
}

struct OrderSaluteActionResponse: Decodable { let data: OrderSaluteActionData }

@MainActor
final class SaluteStore: ObservableObject {
    @Published private(set) var items: [OrderSaluteItemDTO] = []
    @Published private(set) var remaining = 0
    @Published private(set) var cap = 0
    @Published private(set) var lfaRunsToday = 0
    @Published private(set) var witnessed = 0
    @Published private(set) var loaded = false
    @Published private(set) var pending: Set<String> = []
    /// Reddin SEBEBİ. Ölü buton bırakmak yerine neden kapalı olduğunu söyler.
    @Published private(set) var refusal: String?

    private let client = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    func loadIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 45 { return }
        load()
    }

    func load() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [client] token -> AnyPublisher<OrderSaluteFeedResponse, Error> in
                let endpoint = Endpoint(path: "/orders/feed", method: .GET)
                return client.send(
                    endpoint,
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düşüş: canlı uç gelmezse standings feed'i AYNEN kalır
                // (salt-okur ama görünür) — ekran boşalmaz.
            } receiveValue: { [weak self] response in
                guard let self, let feed = response.data.feed else { return }
                self.apply(feed)
            }
            .store(in: &cancellables)
    }

    private func apply(_ feed: OrderSaluteFeedDTO) {
        items = feed.items
        remaining = feed.allowance.remaining
        cap = feed.allowance.cap
        lfaRunsToday = feed.allowance.lfaRunsToday
        witnessed = feed.witnessed
        loaded = true
        refusal = remaining > 0 ? nil : quotaLine(lfaRunsToday: feed.allowance.lfaRunsToday)
    }

    /// Kota bittiğinde oyuncuya SEBEBİ söylenir — ve sebep hep aynı kapıya
    /// çıkar: tanıklık LFA'da kazanılır, satın alınmaz.
    private func quotaLine(lfaRunsToday: Int) -> String {
        lfaRunsToday == 0
            ? AppLocale.t("orderhub.witness.earn")
            : AppLocale.t("orderhub.witness.spent")
    }

    func salute(_ id: String) {
        guard !pending.contains(id) else { return }
        pending.insert(id)
        hapticFeedback()
        SFXManager.shared.playEnhanced(ActionSound.select)

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [client] token -> AnyPublisher<OrderSaluteActionResponse, Error> in
                let endpoint = Endpoint(path: "/orders/feed/\(id)/salute", method: .POST)
                return client.send(
                    endpoint,
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.pending.remove(id)
                guard case .failure(let error) = completion else { return }
                // Red dalları AYRI okunur: "kota yok" ile "sunucu düştü" aynı
                // sessizliğe girmez (non-fatal sayılmalı).
                let code = (error as? APIError)?.backendCode
                if code == "SALUTE_NO_QUOTA" {
                    self.remaining = 0
                    self.refusal = self.quotaLine(lfaRunsToday: self.lfaRunsToday)
                    self.load()
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.pending.remove(id)
                let d = response.data
                self.remaining = d.allowance.remaining
                self.cap = d.allowance.cap
                self.lfaRunsToday = d.allowance.lfaRunsToday
                self.refusal = d.allowance.remaining > 0
                    ? nil
                    : self.quotaLine(lfaRunsToday: d.allowance.lfaRunsToday)
                // Sunucunun döndüğü sayıyla değiştir — istemci sayı UYDURMAZ.
                self.items = self.items.map { item in
                    guard item.id == d.feedEventId else { return item }
                    return OrderSaluteItemDTO(
                        id: item.id,
                        username: item.username,
                        kind: item.kind,
                        label: item.label,
                        at: item.at,
                        salutes: d.salutes,
                        saluted: d.saluted,
                        mine: item.mine
                    )
                }
            }
            .store(in: &cancellables)
    }
}
