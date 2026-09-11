import SwiftUI

struct LeaderBoardListView: View {
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    /// THE WITNESS (F21.6) — yaprağa açıkça geçilir (sheet ortamı miras
    /// almaz; `Avatar` bunu ister). Zaten ağaçta var: satırdaki `Avatar` onu
    /// bugün de okuyor.
    @EnvironmentObject var userVM: UserViewModel
    let module: LBModule

    // Görsel tur 2026-08 — 3 satırlık listede panel tüm ekran boyu koyu boşluk
    // olarak uzuyordu. ScrollView içeriğinin gerçek yüksekliği ölçülür; panel
    // içeriğe sarılır (içerik ekranı aşarsa maxHeight zaten parent'ta kırpılır
    // ve scroll aynen çalışır). Uydurma dolgu/sayı YOK — salt layout.
    @State private var listContentHeight: CGFloat = 0

    /// THE WITNESS (F21.6, 2026-09-10) — dokunulan satırın vitrini. TEK modal
    /// yuvası (`sheet_zinciri_guard`: bir tip, bir yuva); `nil` = kapalı.
    /// Çapa `username` — ham `userId` yaprağa hiç girmez.
    @State private var seyirciHedefi: WitnessTarget? = nil

    /// leaderboard-identity — bu satır oyuncunun kendisi mi? id ya da username
    /// (case-insensitive) eşleşir. Yalnız kendi satırını vurgulamak için.
    private func isSelf(_ row: LeaderBoardData) -> Bool {
        guard let me = authVM.user else { return false }
        if row.id == me.id { return true }
        return row.username.caseInsensitiveCompare(me.username) == .orderedSame
    }

    /// 📍 KENDİ SATIRIN — "listede olmasan bile buradasın".
    ///
    /// ═══ NEDEN ══════════════════════════════════════════════════════════
    /// Referans derinlik ölçümünün 11. yapı ilkesi birebir şuydu: *"her
    /// tablonun altında kendi satırın SABİT — listede olmasa bile
    /// 'Unlisted / 0' olarak."* Bizde `isSelf` YALNIZ listedeki satırı
    /// vurguluyordu; ilk sayfaya girememiş oyuncu tahtayı açıp **kendini
    /// hiç görmüyordu.** Sıralama bir yarıştır ve yarışta olmadığını
    /// söylemeyen tahta, oyuncuyu yarışın dışında bırakır.
    ///
    /// ⚠ UYDURMA SAYI YASAK: sayı yalnız sunucu zarfı `me` verdiyse basılır
    /// (İÇ-A4, 2026-09-04 — `leaderBoardVM.me`: sıra + skor, listeyle AYNI
    /// sıralama anahtarı ve aynı bot/misafir dışlaması). `me` yoksa satır bir
    /// SAYI değil bir KONUM söyler ("henüz tahtada değilsin"). Eskiden skor bu
    /// uçtan hiç gelmiyordu; artık `me` var ama her tahtada değil — olmayan
    /// tahtada eski konum cümlesi kalır. Sayı uydurmak, eksik bilgiden kötüdür.
    ///
    /// ⚠ Oyuncu listede İÇİNDEYSE çizilmez: `isCurrentUser` vurgusu zaten var
    /// (çifte-sayım olurdu). Konum cümlesi ayrıca liste TAM yüklenmeden
    /// basılmaz (sonraki sayfada olabilirsin); `me` ile sıra kesin olduğundan
    /// o beklemez. Liste boşsa `leaderboardEmptyState` konuşuyor.
    @ViewBuilder
    private var kendiSatirin: some View {
        if let me = leaderBoardVM.me, !leaderBoardVM.items.contains(where: isSelf) {
            kendiSatirGovdesi(
                baslik: String(format: AppLocale.t("leaderboard.self.row"),
                               me.rank, Self.skorMetni(me.gosterilenSkor, module: module)),
                govde: nil
            )
        } else if !leaderBoardVM.items.isEmpty,
                  !leaderBoardVM.isLoadingMore,
                  !leaderBoardVM.canLoadMore,
                  !leaderBoardVM.items.contains(where: isSelf) {
            kendiSatirGovdesi(
                baslik: AppLocale.t("leaderboard.self.unlisted"),
                govde: AppLocale.t("leaderboard.self.unlisted.body")
            )
        }
    }

    /// Kendi satırının tek gövdesi — sayılı ve sayısız hâl AYNI kalıptan
    /// (ikiz ekran: iki gövde zamanla ayrışır).
    private func kendiSatirGovdesi(baslik: String, govde: String?) -> some View {
        HStack(spacing: normalizeWidth(10)) {
            Image(systemName: "location.circle")
                .font(.system(size: normalize(13), weight: .bold))
                .foregroundStyle(Color.brandCyan.opacity(0.7))
            VStack(alignment: .leading, spacing: 1) {
                Text(baslik)
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(.colorTextDark.opacity(0.75))
                if let govde {
                    Text(govde)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.brandCyan.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .strokeBorder(Color.brandCyan.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(8))
    }

    /// ZERO LAW (Doktrin 2. Kural) — EFOR modüllerinde sıfır skor "0" basmaz.
    /// .market PARA yüzeyidir: oradaki 0 gerçek bir değerdir ve olduğu gibi
    /// kalır (PnL asla kelimeyle örtülmez). (2026-09-04 İÇ-A3: `.wallet` ölü
    /// üçlüyle birlikte söküldü.)
    private func formatScore(_ scoreText: String) -> String {
        Self.skorMetni(scoreText, module: module)
    }

    /// Modül-bazlı skor biçimi — liste satırı, kendi satırın ve üst şerit
    /// AYNI kaynaktan okur (ikiz ekran kuralı: iki biçimleyici ayrışır).
    static func skorMetni(_ scoreText: String, module: LBModule) -> String {
        switch module {
        case .market:
            return formatMarketScore(scoreText)
        case .mindLeague:
            // 🔴 `mindScore` bir DURUŞ sayısıdır — `ZeroLaw` DEĞİL `floor1`.
            // İkisi zıt yönde çalışır: ZeroLaw 0'ı bir GLİFE çevirir
            // ("henüz yok"), TrueMind ise 0'ı hiç kabul etmez ("0 vazgeçmektir",
            // taban 1). Aynı sayıya iki farklı yasa uygulamak, tahtayı
            // doktrinle çelişir hâle getirirdi.
            return TrueMind.floor1(Int(scoreText.filter(\.isNumber)) ?? 1)
        case .lfa, .streak:
            return ZeroLaw.count(formatted: formatToShortNumber(scoreText))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                // Görsel tur 2026-08 — mono eyebrow konvansiyonu EN-kanonik;
                // Text("RANK")/("SCORE") LocalizedStringKey'e düşüp TR cihazda
                // "SIRA · USERNAME · PUAN" karışımı basıyordu → verbatim EN.
                Text(verbatim: "RANK")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.colorTextDark.opacity(0.4))

                Text(verbatim: "USERNAME")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.leading, normalizeWidth(44))
                Spacer()
                Text(verbatim: "SCORE")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            .padding(.top, normalizeHeight(20))
            .padding(.bottom, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(36))

            ZStack {
                if leaderBoardVM.items.isEmpty && !leaderBoardVM.isLoadingMore {
                    leaderboardEmptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(
                                Array(leaderBoardVM.items.enumerated()),
                                id: \.element.id
                            ) { index, row in
                                let rank = index + 1
                                // THE WITNESS (F21.6, 2026-09-10) — satır artık bir
                                // KAPI: dokunuş o oyuncunun vitrinini açar
                                // (`GET /showcases/:username`). Yeni kolon YOK, yeni
                                // ikon YOK, LFA'ya temas YOK; satırın görünümü
                                // `RankUserScore` olarak birebir aynı kalır.
                                // `Button` → VoiceOver "düğme" der; etiket satırın kendi
                                // metinlerinden birleşir (sıra · ad · skor), ipucu eklenir.
                                Button {
                                    hapticFeedback()
                                    seyirciHedefi = WitnessTarget(username: row.username)
                                } label: {
                                    RankUserScore(
                                        rank: rank,
                                        name: row.name,
                                        username: row.username,
                                        avatarUrl: row.avatarUrl,
                                        score: formatScore(row.score),
                                        identityBadges: row.identityBadges,
                                        identityTitle: row.identityTitle,
                                        // 21.6 — kökeni SUNUCU söyler; alan
                                        // gelmezse `false` (kanıt uydurulmaz).
                                        identityTitleEarned: row.identityTitleEarned == true,
                                        vipTier: row.vipTier,
                                        vipColor: row.vipColor,
                                        vipFrameMotif: row.vipFrameMotif,
                                        orderCrests: row.orderCrests,
                                        isCurrentUser: isSelf(row)
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint(AppLocale.t("witness.a11y.hint"))
                                .onAppear {
                                    if index == leaderBoardVM.items.count - 1 {
                                        leaderBoardVM.loadMore()
                                    }
                                }
                            }

                            if leaderBoardVM.isLoadingMore {
                                ProgressView().padding()
                            }

                            kendiSatirin
                        }
                        .background(
                            GeometryReader { geo in
                                Color.clear.preference(
                                    key: LeaderBoardListHeightKey.self,
                                    value: geo.size.height
                                )
                            }
                        )
                    }
                    .onPreferenceChange(LeaderBoardListHeightKey.self) { listContentHeight = $0 }
                    // İçerik azken panel içeriğe sarılır; içerik taşarsa parent
                    // yüksekliği sınırlar, scroll davranışı birebir korunur.
                    .frame(maxHeight: listContentHeight > 0 ? listContentHeight : nil, alignment: .top)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
            .padding(.bottom, normalizeHeight(35))
            .padding(.horizontal, normalizeWidth(16))
        }
        // THE WITNESS — bu tipin TEK modal yuvası (sheet_zinciri_guard).
        // ⚠ Sheet ortamı MİRAS ALMAZ — `Avatar` için userVM, kapılar için
        // router açıkça geçilir (Friends.swift'teki emsalle aynı).
        .sheet(item: $seyirciHedefi) { hedef in
            WitnessSheet(username: hedef.username)
                .environmentObject(userVM)
                .environmentObject(router)
        }
    }

    // Plan §29 launch-day fresh-server scenario: leaderboard tablosu boş
    // başlar (henüz hiç user oynamadı). Silent blank ScrollView yerine
    // friendly açıklama + ana gameplay'e CTA. New user için non-dead-end.
    private var leaderboardEmptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: normalize(36), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))

            Text(LocalizedStringKey("lfa.rank.empty.title"))
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.75))

            Text(LocalizedStringKey(emptyStateMessageKey))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))

            Button {
                hapticFeedback()
                // Plan §51 — Plan §44 defect fix. BottomTab.lfa tab bar'dan
                // kaldırıldı; LFAPlayView push destination olarak kayıtlı.
                router.pushLFA()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "scope")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text("Play Laser Focus Again")
                        .font(.inter(normalize(11), weight: .black))
                        .tracking(1)
                }
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule().fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(2))
        }
        .padding(.vertical, normalizeHeight(40))
        .frame(maxWidth: .infinity)
    }

    /// K-A — bu satır `Text(String)` olarak basılıyordu, yani hiçbir zaman
    /// çevrilmiyordu (boş durumun SEBEP satırı: oyuncunun en çok cevap
    /// beklediği yer). Artık anahtar döner; `Text(LocalizedStringKey(...))`
    /// dil değişimine aynı karede cevap verir (F3.3).
    private var emptyStateMessageKey: String {
        switch module {
        case .lfa:            return "lfa.rank.empty.reason.lfa"
        case .market:         return "rank.empty.reason.market"
        case .streak:         return "rank.empty.reason.streak"
        case .mindLeague:     return "rank.empty.reason.mindLeague"
        }
    }

    //MARK: Format Market Score
    static func formatMarketScore(_ scoreText: String) -> String {
        let normalized = scoreText.replacingOccurrences(of: ",", with: ".")

        guard let value = Double(normalized) else {
            return scoreText
        }

        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let text = formatter.string(from: NSNumber(value: value)) ?? normalized
        return text + "%"
    }
}

/// Görsel tur 2026-08 — liste içeriğinin gerçek yüksekliği (panel-sarma için).
private struct LeaderBoardListHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
