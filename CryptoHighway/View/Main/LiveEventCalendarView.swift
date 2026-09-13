//
//  LiveEventCalendarView.swift
//  CryptoHighway
//
//  FAZ-4 — Live Events canlı takvim (§125). Üç bölüm: LIVE NOW / STARTING SOON
//  / RECENT. Her event bir tema-afişli kart; gerçek geri-sayım (server
//  startsAt/endsAt — sahte timer yok). Tap → detay+leaderboard. Karanlık:
//  available:false → boş ekran (çift karanlık).
//

import SwiftUI

/// Event tip → RDL accent + ikon eşlemesi (tek kaynak).
enum EventVisual {
    static func accent(_ type: String) -> Color {
        switch type {
        case "LFA_TOURNAMENT": return .brandCyan
        case "TRADING_COMPETITION": return .brandGold
        case "DOUBLE_YIELD": return .brandPurple
        case "SIGNAL_EVENT": return .brandBlue
        case "COMMUNITY_GOAL": return .brandGreen
        default: return .brandAmber
        }
    }
    static func icon(_ type: String) -> String {
        switch type {
        case "LFA_TOURNAMENT": return "bolt.fill"
        case "TRADING_COMPETITION": return "chart.line.uptrend.xyaxis"
        case "DOUBLE_YIELD": return "sparkles"
        case "SIGNAL_EVENT": return "dot.radiowaves.left.and.right"
        case "COMMUNITY_GOAL": return "person.3.fill"
        default: return "star.fill"
        }
    }
}

struct LiveEventCalendarView: View {
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var vm = LiveEventsViewModel.shared
    // 🔴 Boş durumun "ilerleten aksiyonu" BAŞKA BİR FAZIN bayrağına
    // sabitlenmişti (bkz. `noRunningEventBlock`). O fazın gerçek durumu
    // burada okunur — emsal `DailyReturnSceneHost:251`.
    @ObservedObject private var passVM = HighwayPassViewModel.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            if let cal = vm.calendar, cal.available {
                content(cal)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandPurple)
            } else {
                unavailableState
            }
        }
        .pageTitle(AppLocale.t("page.liveEvents"))
        .onAppear {
            vm.fetchIfStale()
            // Boş durumun ilerleten aksiyonu SEASON'ın gerçek durumuna bağlı —
            // o değer okunmadan çizilirse buton yine varsayıma dayanır.
            passVM.fetchIfStale()
        }
    }

    @ViewBuilder
    private func content(_ cal: EventCalendarData) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(18)) {
                header

                section(title: AppLocale.t("events.cal.liveNow"), accent: .brandGreen,
                        events: cal.now ?? [], emptyKey: "events.cal.now.empty")
                section(title: AppLocale.t("events.cal.startingSoon"), accent: .brandAmber,
                        events: cal.soon ?? [], emptyKey: "events.cal.soon.empty")
                section(title: AppLocale.t("events.cal.recent"), accent: .colorTextMutedDark2,
                        events: cal.past ?? [], emptyKey: "events.cal.recent.empty")

                // KOŞUL DÜZELTİLDİ (2026-08-12): eskiden bu satır ancak
                // now+soon+past ÜÇÜ birden boşken çıkıyordu. Prod'daki gerçek
                // hâl ise başkaydı — `EVENTS_ENABLED` %100 açık, canlı etkinlik
                // SIFIR, ama `past` penceresi 14 gün olduğu için RECENT bölümü
                // 3 süresi dolmuş etkinlikle doluydu. Sonuç: oyuncu "Compete.
                // Climb. Claim." başlığının altında yalnız BİTMİŞ etkinliklerin
                // listesini görüyor ve hiçbir yerde bunun neden böyle olduğu
                // yazmıyordu — terk edilmiş bir özellik gibi okunuyor.
                // Doğru koşul: OYNANABİLİR bir şey (now/soon) var mı.
                if (cal.now?.isEmpty ?? true) && (cal.soon?.isEmpty ?? true) {
                    noRunningEventBlock
                        .padding(.top, normalizeHeight(28))
                }
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
    }

    private var header: some View {
        ZStack {
            StarfieldBackdrop(starCount: 46, height: normalizeHeight(150), accent: Color.brandPurple)
            VStack(spacing: normalizeHeight(6)) {
                HStack(spacing: 6) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color.brandPurple)
                    Text(AppLocale.t("event.calendar.title"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandPurple)
                        .tracking(2.5)
                }
                Text(AppLocale.t("event.calendar.tagline"))
                    .font(.inter(normalize(18), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }
        }
    }

    /// İÇ-A7 (2026-09-04) — RAF BAŞLIĞI DAİMA BASILIR.
    ///
    /// Eskiden `if !events.isEmpty` sarmalı bölümü başlığıyla birlikte YOK
    /// ediyordu: prod'da canlı etkinlik 0 iken oyuncu "LIVE NOW / STARTING
    /// SOON / RECENT" raflarının var olduğunu bile görmüyordu — ekran üç raflı
    /// bir takvim değil, boş bir sayfa gibi okunuyordu. Şimdi raf durur, boşsa
    /// altına TEK satır düşer (`rafBosSatiri`): glif + cümle, buton YOK —
    /// ilerleten kapı zaten `noRunningEventBlock`ta, ikinci kapı gürültüdür.
    /// Boş satır tarih/ödül/"yakında" VAAT ETMEZ (karanlık vaat yasağı);
    /// sunucunun 14 gün penceresi metne yazılmaz (sayı çürür).
    /// Nöbet: tools/numbers/raf_basligi_guard.py
    @ViewBuilder
    private func section(title: String, accent: Color, events: [EventSummaryDTO], emptyKey: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(title)
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(accent.opacity(0.8))
                .tracking(2)
                .padding(.horizontal, normalizeWidth(16))

            ForEach(events) { event in
                eventCard(event)
            }
            // Boş raf bir "boş durum kaidesi" DEĞİL (glif+başlık+sebep+kapı
            // şablonu `noRunningEventBlock`ta yaşar); bu yalnız rafın "henüz
            // bir şey yok" satırıdır — bilinçle `emptyState` adı SEÇİLMEDİ.
            if events.isEmpty {
                rafBosSatiri(emptyKey, accent: accent)
            }
        }
    }

    /// Boş rafın tek satırı: takvim glifi + kısa cümle. Buton yok, sayı yok.
    private func rafBosSatiri(_ emptyKey: String, accent: Color) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "calendar")
                .font(.system(size: normalize(11), weight: .semibold))
            Text(AppLocale.t(emptyKey))
                .font(.inter(normalize(11), weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(.colorTextDark)
        .opacity(0.45)
        .padding(.horizontal, normalizeWidth(16))
    }

    private func eventCard(_ event: EventSummaryDTO) -> some View {
        let accent = EventVisual.accent(event.type)
        return Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(ActionSound.select)
            // Sentetik "convergence" girişi → Order Hub (event detay değil).
            if event.code == "convergence" {
                router.pushOrderHub()
            } else {
                router.pushLiveEventDetail(code: event.code)
            }
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.14))
                        .frame(width: normalize(42), height: normalize(42))
                    Image(systemName: EventVisual.icon(event.type))
                        .font(.system(size: normalize(18), weight: .bold))
                        .foregroundStyle(accent)
                }

                VStack(alignment: .leading, spacing: normalizeHeight(3)) {
                    Text(event.title)
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark)
                        .tracking(0.5)
                        .lineLimit(1)
                    Text(countdownText(event))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(.colorTextMutedDark2)
                    if event.enrolled {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: normalize(8), weight: .bold))
                            // ZERO LAW (Doktrin 2. Kural) — "ENTERED · 0 pts"
                            // basılmaz; puan henüz yoksa çip sade kalır.
                            Text("ENTERED\(event.hasScore && event.score > 0 ? " · \(formatToShortNumber("\(event.score)")) pts" : "")")
                                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                                .tracking(0.5)
                        }
                        .foregroundStyle(accent)
                    }
                }

                Spacer()

                statusPill(event, accent: accent)
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.deepNavy.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .strokeBorder(accent.opacity(0.3), lineWidth: 1)
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private func statusPill(_ event: EventSummaryDTO, accent: Color) -> some View {
        let (text, color): (String, Color) = {
            switch event.status {
            case "ACTIVE": return ("LIVE", .brandGreen)
            case "SCHEDULED": return ("SOON", .brandAmber)
            default: return ("ENDED", .colorTextMutedDark2)
            }
        }()
        return Text(text)
            .font(.system(size: normalize(8), weight: .black, design: .monospaced))
            .tracking(0.8)
            .foregroundStyle(color)
            .padding(.vertical, normalizeHeight(4))
            .padding(.horizontal, normalizeWidth(8))
            .brandChipBackground(accent: color)
    }

    /// Etkinlik hattı KAPALI (flag). "on the way" ZIMNİ VAATTİ — planın
    /// `"Not open yet." → "Sealed."` kararının aynı sınıfı: söylenmemiş bir
    /// geleceğe söz vermek. Mühürlü olduğunu söyler, tarih vermez.
    private var unavailableState: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: normalize(34), weight: .bold))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.5))
            Text(LocalizedStringKey("events.sealed.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Text(LocalizedStringKey("events.sealed.body"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(40))
        }
    }

    /// Highway Pass (SEASON fazı) ŞU AN gerçekten açık mı.
    ///
    /// 🔴 Bu kontrol YOKTU (2026-08-22). Boş durumun ilerleten aksiyonu
    /// koşulsuz `pushHighwayPass()` idi ve gövde metni *"the season keeps
    /// running"* diyordu — ikisi de SEASON'ın canlı olduğunu VARSAYIYORDU.
    /// EVENTS açık + SEASON kapalı kombinasyonunda oyuncu boş bir ekrandan
    /// çıkmak için basıyor ve BAŞKA bir boş ekrana düşüyordu; üstelik metin
    /// ona olmayan bir sezonu vaat ediyordu. İki bayrak birbirinden bağımsız
    /// çevrilebilir — bir fazın yüzeyi başka bir fazın açık olduğunu
    /// varsayamaz.
    private var sezonCanli: Bool { passVM.home?.available == true }

    /// Hat AÇIK ama şu an koşan etkinlik YOK.
    ///
    /// Boş durum şablonu (AN-5 / E-01): glif → başlık → SEBEP → İLERLETEN
    /// buton. Sebep uydurulmaz: etkinlikler takvimle açılır. İlerleten aksiyon
    /// da uydurulmaz — SEASON açıksa Highway Pass, kapalıysa LFA (her koşulda
    /// canlı olan tek yüzey). Metin de o dala göre seçilir.
    private var noRunningEventBlock: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: normalize(30), weight: .bold))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.5))
            Text(LocalizedStringKey("events.none.title"))
                .font(.inter(normalize(15), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Text(LocalizedStringKey(sezonCanli ? "events.none.body" : "events.none.bodyNoSeason"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(36))

            Button {
                hapticFeedback()
                if sezonCanli {
                    router.pushHighwayPass()
                } else {
                    router.pushLFA()
                }
            } label: {
                Text(LocalizedStringKey(sezonCanli ? "events.none.cta" : "events.none.ctaAlt"))
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.brandPurple)
                    .padding(.vertical, normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(18))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .stroke(Color.brandPurple.opacity(0.35), lineWidth: 1)
                    )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(4))
        }
    }

    /// 🔴 BU CÜMLELER HAM İNGİLİZCEYDİ (2026-09-13, `karne/probe/events.png`).
    ///    Ekranın geri kalanı `AppLocale.t` kullanıyor; yalnız zaman satırı
    ///    kodun içinde "Ends " + "in 5d 15h" diye kuruluyordu. TR oyuncu
    ///    başlıkları Türkçe, zamanı İngilizce okuyordu.
    ///    ⚠ Cümle PARÇA PARÇA birleştirilmiyor: "Ends" + "in …" iki dilde
    ///      aynı sıraya gelmez (TR'de "… sonra biter"). Kalıp TEK anahtarda.
    private func countdownText(_ event: EventSummaryDTO) -> String {
        if event.status == "ACTIVE" {
            guard let kalan = TimeWindow.secondsRemaining(iso: event.endsAt) else {
                return AppLocale.t("events.cal.ended")
            }
            return kalan <= 0
                ? AppLocale.t("events.cal.endsNow")
                : AppLocale.t("events.cal.endsIn", TimeWindow.ledger(kalan))
        }
        if event.status == "SCHEDULED" {
            guard let kalan = TimeWindow.secondsRemaining(iso: event.startsAt) else {
                return AppLocale.t("events.cal.ended")
            }
            return kalan <= 0
                ? AppLocale.t("events.cal.startsNow")
                : AppLocale.t("events.cal.startsIn", TimeWindow.ledger(kalan))
        }
        // 🔴 "Ended" TEK BAŞINA AYIRT ETMİYORDU: RECENT rafında üç satır da
        //    aynı adı ve aynı tek kelimeyi taşıyordu (haftalık tekrar eden
        //    etkinlikler). Tarih ZATEN elimizde (`endsAt`); söylenmiyordu.
        //    Tarih çözülemezse tek kelimeye düşülür — uydurma tarih yazılmaz.
        if let gun = bitisGunu(event.endsAt) {
            return AppLocale.t("events.cal.endedOn", gun)
        }
        return AppLocale.t("events.cal.ended")
    }

    /// ISO-8601 → yüzeyin dilinde kısa tarih ("Sep 6" / "6 Eyl").
    private func bitisGunu(_ iso: String) -> String? {
        let kesirli = ISO8601DateFormatter()
        kesirli.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let tarih = kesirli.date(from: iso)
                ?? ISO8601DateFormatter().date(from: iso) else { return nil }
        let bicim = DateFormatter()
        bicim.locale = LanguageManager.shared.locale
        bicim.setLocalizedDateFormatFromTemplate("MMMd")
        return bicim.string(from: tarih)
    }
}
