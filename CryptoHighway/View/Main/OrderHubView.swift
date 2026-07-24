//
//  OrderHubView.swift
//  CryptoHighway
//
//  Community — Doctrine Orders "aidiyet salonu". Kuşandığın doktrin = ait
//  olduğun Order. Binlerce Stormborn tek nefes gibi. Haftalık Convergence: 3
//  Order per-capita yarışır (azınlık doktrin cezalanmaz). Senin katkın kolektife
//  akar. Bağ: kendi doktrin accent'in/dilin. Karanlık: available:false → boş.
//

import SwiftUI

struct OrderHubView: View {
    @ObservedObject private var vm = OrdersViewModel.shared

    /// Order string → IdentitySet (accent/title/doctrineLine/sting).
    private func set(_ order: String) -> IdentitySet? {
        IdentitySet(rawValue: order.lowercased())
    }
    private func accent(_ order: String) -> Color { set(order)?.accent ?? .brandCyan }
    /// "the Stormborn" gibi halk adı (title'dan).
    private func people(_ order: String) -> String {
        switch set(order) {
        case .bushido: return "the Still Hand"
        case .tempest: return "the Stormborn"
        case .tetsu: return "the Unbroken"
        case .none: return "the Nameless"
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
        .pageTitle("Orders")
        .onAppear { vm.fetchIfStale() }
    }

    @ViewBuilder
    private func content(_ s: OrderStandingsData, orders: [OrderStandingDTO]) -> some View {
        let myOrder = s.me?.order
        let heroAccent = myOrder.map(accent) ?? .brandPurple
        // Kendi Order'ının GERÇEK üye sayısı (server-authoritative) — aidiyet sayıya döner.
        let myMembers = myOrder.flatMap { mo in orders.first(where: { $0.order == mo })?.members }
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(18)) {
                OrderHeroBanner(
                    myOrder: myOrder,
                    accent: heroAccent,
                    crests: s.crests ?? 0,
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
                convergence(orders: orders, myOrder: myOrder, weekKey: s.weekKey)
                if let me = s.me {
                    myStanding(me, accent: accent(me.order))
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
                Text("THE CONVERGENCE")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandGold.opacity(0.85))
                    .tracking(2)
                Spacer()
                Text("This week")
                    .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(Array(orders.enumerated()), id: \.element.order) { index, o in
                    convergenceRow(o, rank: index + 1, isMine: o.order == myOrder, maxPer: maxPer)
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            Text("Ranked by per-capita discipline — every Order can win, no matter its size.")
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.7))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(2))
        }
    }

    private func convergenceRow(_ o: OrderStandingDTO, rank: Int, isMine: Bool, maxPer: Int) -> some View {
        let acc = accent(o.order)
        let frac = min(1.0, Double(o.perCapita) / Double(maxPer))
        return VStack(spacing: normalizeHeight(5)) {
            HStack(spacing: normalizeWidth(8)) {
                Text("\(rank)")
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(rank == 1 ? Color.brandGold : .colorTextMutedDark2)
                    .frame(width: normalizeWidth(16))
                Text(people(o.order).uppercased())
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(isMine ? acc : .colorTextDark)
                    .tracking(0.5)
                if isMine {
                    Text("YOU")
                        .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                        .foregroundStyle(acc)
                        .tracking(0.8)
                        .padding(.vertical, 1).padding(.horizontal, normalizeWidth(5))
                        .brandChipBackground(accent: acc)
                }
                Spacer()
                Text("\(formatToShortNumber("\(o.perCapita)")) / member")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            // per-capita bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: normalize(3))
                        .fill(Color.colorSurfaceDark)
                        .frame(height: normalizeHeight(6))
                    RoundedRectangle(cornerRadius: normalize(3))
                        .fill(acc.opacity(isMine ? 1 : 0.7))
                        .frame(width: max(normalizeWidth(6), geo.size.width * frac), height: normalizeHeight(6))
                }
            }
            .frame(height: normalizeHeight(6))
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(isMine ? acc.opacity(0.1) : Color.deepNavy.opacity(0.42))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(acc.opacity(isMine ? 0.4 : 0.15), lineWidth: isMine ? 1 : 0.5)
                )
                .shadow(color: isMine ? acc.glowShadow() : .clear, radius: isMine ? normalize(6) : 0)
        )
    }

    // MARK: - Senin standing'in

    private func myStanding(_ me: OrderMeDTO, accent: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("YOUR CONTRIBUTION")
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                Text(formatToShortNumber("\(me.points)"))
                    .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("YOUR RANK")
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                Text(me.rank.map { "#\($0)" } ?? "—")
                    .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(accent.opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
        .overlay(alignment: .bottom) {
            Text("Every chain, every trade feeds \(people(me.order)). You are not alone.")
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.7))
                .padding(.top, normalizeHeight(4))
                .offset(y: normalizeHeight(20))
        }
        .padding(.bottom, normalizeHeight(20))
    }

    // MARK: - Vanguard (grup içi tanınma)

    private func vanguardSection(_ vanguard: [OrderVanguardItemDTO], accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text("VANGUARD · THIS WEEK")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(accent.opacity(0.85))
                .tracking(2)
                .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(4)) {
                ForEach(vanguard) { v in
                    HStack(spacing: normalizeWidth(10)) {
                        Image(systemName: v.rank == 1 ? "crown.fill" : "shield.fill")
                            .font(.system(size: normalize(11), weight: .bold))
                            .foregroundStyle(v.rank == 1 ? Color.brandGold : accent.opacity(0.7))
                            .frame(width: normalizeWidth(18))
                        Text(v.name)
                            .font(.inter(normalize(12), weight: .semibold))
                            .foregroundStyle(v.isMe ? accent : .colorTextDark)
                            .lineLimit(1)
                        if v.isMe {
                            Text("YOU")
                                .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                                .foregroundStyle(accent).tracking(0.8)
                        }
                        Spacer()
                        Text(formatToShortNumber("\(v.points)"))
                            .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                            .foregroundStyle(.colorTextDark)
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(7))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(v.isMe ? accent.opacity(0.1) : Color.deepNavy.opacity(0.4))
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Order Feed (sosyal-kanıt — "yalnız değilsin")

    private func feedSection(_ feed: [OrderFeedItemDTO], order: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: 5) {
                Circle().fill(Color.brandGreen).frame(width: normalize(6), height: normalize(6))
                Text("\(people(order).uppercased()) · LIVE")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(accent.opacity(0.85))
                    .tracking(1.5)
            }
            .padding(.horizontal, normalizeWidth(16))

            VStack(spacing: normalizeHeight(4)) {
                ForEach(feed) { f in
                    HStack(spacing: normalizeWidth(10)) {
                        Image(systemName: f.kind == "JOIN" ? "person.badge.plus" : (f.kind == "DROP" ? "sparkles" : "bolt.fill"))
                            .font(.system(size: normalize(11), weight: .bold))
                            .foregroundStyle(accent)
                            .frame(width: normalizeWidth(18))
                        Text(f.username)
                            .font(.inter(normalize(11), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .lineLimit(1)
                        Text(f.label)
                            .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                            .foregroundStyle(accent.opacity(0.9))
                            .lineLimit(1)
                        Spacer()
                        Text(relativeShort(f.at))
                            .font(.system(size: normalize(8), weight: .medium, design: .monospaced))
                            .foregroundStyle(.colorTextMutedDark2)
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(7))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.deepNavy.opacity(0.4))
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    private func relativeShort(_ iso: String) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        guard let date = f.date(from: iso) ?? plain.date(from: iso) else { return "" }
        let secs = Int(-date.timeIntervalSinceNow)
        if secs < 60 { return "now" }
        if secs < 3600 { return "\(secs / 60)m" }
        if secs < 86400 { return "\(secs / 3600)h" }
        return "\(secs / 86400)d"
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
    let accent: Color
    let peopleName: String
    let collectivePoints: Int
    let members: Int
    let weekKey: String
    let crests: Int
    let myRank: Int?

    @State private var lines: [String] = []
    @State private var daysAway: Int = 0
    @State private var appeared = false
    @State private var reveal = false

    private let kSeen = "ordersHomecomingLastSeen"
    private let kPoints = "ordersHomecomingCollectivePoints"
    private let kMembers = "ordersHomecomingMembers"
    private let kWeek = "ordersHomecomingWeekKey"
    private let kCrests = "ordersHomecomingCrests"
    private let kRank = "ordersHomecomingMyRank"

    var body: some View {
        // Homecoming yokken else-Color.clear DEĞİL optional-nil view döndür:
        // parent VStack explicit spacing'i (18pt) boş bir sıfır-yükseklik
        // slot'una da uygulayıp hero→convergence boşluğunu 2 katına çıkarıyordu
        // (üye ziyaretlerinin çoğu banner'sız). Investiture deseniyle tutarlı.
        Group {
            if !lines.isEmpty {
                banner
            }
        }
        .onAppear(perform: computeOnce)
    }

    private var banner: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "flame.circle.fill")
                    .font(.system(size: normalize(18), weight: .bold))
                    .foregroundStyle(accent)
                    .shadow(color: accent.glowShadow(), radius: normalize(5))
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(peopleName.uppercased()) RETURN")
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                        .tracking(1.2)
                    Text("Away \(daysAway) day\(daysAway == 1 ? "" : "s") \u{00B7} your Order stood without you")
                        .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                        .foregroundStyle(.colorTextMutedDark2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .top, spacing: normalizeWidth(7)) {
                        Circle().fill(accent.opacity(0.7))
                            .frame(width: normalize(4), height: normalize(4))
                            .padding(.top, normalize(5))
                        Text(line)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Text("Welcome back. Take your place.")
                .font(.inter(normalize(9), weight: .semibold))
                .foregroundStyle(accent.opacity(0.85))
                .italic()
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(accent.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: accent.glowShadow(), radius: normalize(6))
        )
        .padding(.horizontal, normalizeWidth(16))
        .opacity(reveal ? 1 : 0)
        .offset(y: reveal ? 0 : normalizeHeight(10))
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) { reveal = true }
        }
    }

    /// Snapshot diff — önceki ziyaretten bu yana gerçek deltaları anlatıya çevir,
    /// sonra snapshot'ı bir sonraki dönüş için güncelle. Oturumda tek kez.
    private func computeOnce() {
        guard !appeared else { return }
        appeared = true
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

        guard let prevSeen else { return } // ilk ziyaret → sadece tohumla, banner yok
        let last = Date(timeIntervalSince1970: prevSeen)
        let away = Calendar.current.dateComponents([.day], from: last, to: Date()).day ?? 0
        guard away >= 1 else { return } // aynı gün → dönüş anlatısı yok

        var out: [String] = []
        let prevWeek = d.string(forKey: kWeek)
        if let prevWeek, !prevWeek.isEmpty, prevWeek != weekKey {
            out.append("A new Convergence began while you were away.")
        }
        let dp = collectivePoints - d.integer(forKey: kPoints)
        if dp > 0 {
            out.append("The collective pressed on \u{2014} +\(formatToShortNumber("\(dp)")) discipline earned without you.")
        }
        let dm = members - d.integer(forKey: kMembers)
        if dm > 0 {
            out.append("+\(dm) more took the doctrine while you were gone.")
        }
        let dc = crests - d.integer(forKey: kCrests)
        if dc > 0 {
            out.append("Your Order won \(dc) Crest\(dc == 1 ? "" : "s") in your absence.")
        }
        if let myRank, let prevRank = d.object(forKey: kRank) as? Int, myRank > prevRank {
            out.append("Others pressed on \u{2014} you slipped to #\(myRank). Reclaim your standing.")
        }

        guard !out.isEmpty else { return } // gerçek değişim yoksa uydurma yok → gizli
        daysAway = away
        lines = Array(out.prefix(3))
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
    let crests: Int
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
                    .font(.system(size: normalize(22), weight: .bold))
                    .foregroundStyle(accent)
                    .scaleEffect(iconScale)
                    .shadow(color: accent.glowShadow(), radius: normalize(10))
                if let peopleName {
                    Text("YOU ARE ONE OF")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextMutedDark2)
                        .tracking(2.5)
                    Text(peopleName.uppercased())
                        .font(.dmSans(normalize(22), weight: .bold))
                        .foregroundStyle(accent)
                    if let doctrineLine {
                        Text(doctrineLine)
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .italic()
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(28))
                    }
                    if let members, members > 0 {
                        Text("\(formatToShortNumber("\(members)")) STAND THIS WEEK")
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(accent.opacity(0.9))
                            .tracking(1.5)
                            .padding(.top, normalizeHeight(1))
                    }
                    if crests > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: normalize(9), weight: .bold))
                            Text("\(crests) CREST\(crests == 1 ? "" : "S") WON")
                                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                                .tracking(1)
                        }
                        .foregroundStyle(accent)
                        .padding(.vertical, normalizeHeight(3))
                        .padding(.horizontal, normalizeWidth(8))
                        .brandChipBackground(accent: accent)
                        .padding(.top, normalizeHeight(2))
                    }
                } else {
                    Text("THE THREE ORDERS")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(16))
        }
        .onAppear { entrance() }
    }

    private func entrance() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { iconScale = 1 }
        withAnimation(.easeOut(duration: 0.9)) { bloom = 1 }
        withAnimation(.easeOut(duration: 0.4).delay(0.12)) { textIn = true }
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
    @State private var bloom: CGFloat = 0
    @State private var orbsIn = false
    @State private var textIn = false

    var body: some View {
        VStack(spacing: normalizeHeight(10)) {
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
                HStack(spacing: normalizeWidth(14)) {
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
                Text("Earn a doctrine to join an Order.")
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                Text("Own BUSHIDŌ, TEMPEST or TETSU pieces and you belong — your play feeds the collective.")
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(32))
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(6))
        }
        .padding(.vertical, normalizeHeight(16))
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) { bloom = 1 }
            withAnimation(.easeOut(duration: 0.4).delay(0.08)) { orbsIn = true }
            withAnimation(.easeOut(duration: 0.4).delay(0.2)) { textIn = true }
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
        VStack(spacing: normalizeHeight(10)) {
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
                    .font(.system(size: normalize(34), weight: .bold))
                    .foregroundStyle(accent.opacity(0.8))
                    .shadow(color: accent.glowShadow(), radius: normalize(7))
            }
            VStack(spacing: normalizeHeight(10)) {
                Text("Orders coming soon")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text("Belong to your doctrine. Rise together.")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(6))
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) { bloom = 1 }
            withAnimation(.easeOut(duration: 0.4).delay(0.1)) { textIn = true }
        }
    }
}
