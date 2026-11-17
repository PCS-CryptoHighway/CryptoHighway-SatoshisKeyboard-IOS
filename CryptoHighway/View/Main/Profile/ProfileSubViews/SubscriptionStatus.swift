//
//  SubscriptionStatus.swift
//  CryptoHighway
//

import SwiftUI

struct SubscriptionStatus: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var subscriptionVM = SubscriptionStatusViewModel()

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    Text("Subscription")
                        .padding(.top, normalizeHeight(20))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

                    if subscriptionVM.isLoading {
                        ProgressView()
                            .tint(Color.rdlVurgu)
                            .padding(.top, normalizeHeight(40))
                    } else if let sub = subscriptionVM.subscription, sub.isActive {
                        activeSubscriptionCard(sub)
                            .padding(.horizontal, normalizeWidth(16))
                    } else {
                        noSubscriptionCard
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    if let error = subscriptionVM.errorMessage {
                        Text(error)
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(Color.rdlZararCH)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    Spacer()
                        .frame(height: normalizeHeight(32))
                }
            }
        }
        .onAppear {
            subscriptionVM.fetchActiveSubscription()
        }
        .pageTitle(AppLocale.t("page.subscription"))
    }

    // MARK: - Active Subscription Card

    private func activeSubscriptionCard(_ sub: ActiveSubscription) -> some View {
        let isEarlyAdopter = sub.isEarlyAdopterGrant
        return VStack(spacing: normalizeHeight(16)) {
            // Tier badge
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(Color.rdlAltinMetin)

                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(sub.tierName)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    Text(isEarlyAdopter ? AppLocale.t("subs.activeEarly") : AppLocale.t("subs.active"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlVurgu)
                }

                Spacer()
            }

            Divider().background(Color.rdlMetin.opacity(0.1))

            // Patron aidiyeti + SÜRE — worn Order kuşanılmışsa gerçek-veri tenure defteri.
            if let order = wornOrder {
                PatronTenureBadge(order: order, startsAt: sub.startsAt)
            }

            if isEarlyAdopter {
                // Early adopter grant has no Apple transaction, no expiry,
                // and no auto-renew. Replace expiry/auto-renew rows with a
                // clear lifetime explanation so the user (and Apple
                // reviewer) does not get confused by an empty Manage path.
                // Ryu Etkisi — erken-destekçi ömür-boyu hediyesi bir RELIC
                // gibi konuşur. brandGold BURADA meşru: launch-only, sahiplikten
                // türeyen kazanım (satın-alınabilir değil) — kanona uygun.
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    Text(AppLocale.t("subs.foundingSupporter"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlAltinMetin)

                    HStack(alignment: .top, spacing: normalizeWidth(8)) {
                        Image(systemName: "infinity")
                            .font(.system(size: normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .shadow(color: Color.brandGold.opacity(0.4), radius: 4)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(AppLocale.t("subs.lifetime.title"))
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            Text(AppLocale.t("subs.lifetime.body"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlSoluk)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.brandGold.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .strokeBorder(Color.brandGold.opacity(0.2), lineWidth: 1)
                        )
                )
            } else {
                // Paid IAP subscription — show expiry + auto-renew + Apple
                // subscription management deep-link.
                // 🔴 AYNI KARTTA İKİ ÇELİŞİK CÜMLE (2026-08-20).
                //
                // Eski hâl bu iki satırı YAN YANA basıyordu:
                //     Expires      18 Sep 2026
                //     Auto-Renew   On
                // Oyuncu için bu bir çelişkidir: biri "biter" diyor, öteki
                // "kendini yeniler". Otomatik yenileme AÇIKKEN o tarih bir
                // BİTİŞ değil, bir SONRAKİ TAHSİLAT tarihidir.
                //
                // Bedeli para yüzeyinde: ödemiş abone "aboneliğim bitiyor"
                // sanıp ya iptal eder ya ikinci kez satın alır. Ve bu, oyunun
                // "ekrandaki her sayı doğruyu söyler" sözünün geçerli olduğu
                // en hassas yer — abonenin kendi kartı.
                //
                // Etiket artık DURUMU okuyor: yenileme açıksa "Renews",
                // kapalıysa "Expires". Aynı tarih, doğru ad.
                if let expiryDate = sub.expiryDate {
                    HStack {
                        Text(sub.isAutoRenewing
                             ? AppLocale.t("subs.renewsOn")
                             : AppLocale.t("subs.expiresOn"))
                            .font(.inter(normalize(14), weight: .medium))
                            .foregroundStyle(Color.rdlMetin.opacity(0.6))
                        Spacer()
                        Text(expiryDate, style: .date)
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                }

                HStack {
                    Text(AppLocale.t("subs.autoRenew"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    Text(sub.isAutoRenewing
                         ? AppLocale.t("subs.autoRenew.on")
                         : AppLocale.t("subs.autoRenew.off"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(sub.isAutoRenewing ? Color.rdlVurgu : Color.rdlMetin.opacity(0.5))
                }

                // A · SONUÇLU — abonelik yönetimi (iptal/restore) kapısı.
                Button {
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    openSubscriptionManagement()
                } label: {
                    HStack {
                        Image(systemName: "gearshape")
                            .font(.system(size: normalize(14), weight: .medium))
                        Text(AppLocale.t("subs.manage"))
                            .font(.inter(normalize(14), weight: .semibold))
                    }
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlVurgu.opacity(0.15))
                    )
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · aboneliği yönet — ikincil satır
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlVurgu.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Patron Standing (aidiyet, işlem değil)

    /// Kuşanılan doktrin — aidiyet marker'ının kimliği. Kuşanma yoksa marker
    /// HİÇ render olmaz: bir Order'a ait olmak, önce o yolda durmayı gerektirir.
    private var wornOrder: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }

    // MARK: - Patron Tenure Ledger (Season Tenure Ledger)

    /// Destek = işlem değil, AİDİYET + SÜRE. Bu marker iki BAĞIMSIZ gerçek sinyali
    /// birleştirir: kuşanılan doktrin (worn Order) + üyelik başlangıcı (sub.startsAt).
    /// Oturumlar arası hafıza taşır — all-time en uzun duruş (yüksek-su-işareti) ve
    /// yeni geçilen tenure kilometre taşının TEK SEFERLİK tanınması. Uydurma sayı YOK:
    /// startsAt parse edilemezse tenure hiç gösterilmez (koşullu render → kimlik
    /// cümlesine düşer). Güç YOK; VIP lifetime-rank ile ÇAKIŞMAZ — bu rank değil,
    /// "Order senin yerini NE KADARDIR tutuyor" hafızası. Renk = doktrin accent'i
    /// (brandGold DEĞİL). Salt okuma/kozmetik; LFA mekaniğine sıfır dokunuş.
    private struct PatronTenureBadge: View {
        /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
        @Environment(\.dynamicTypeSize) private var dinamikTip
        let order: IdentitySet
        let startsAt: String?

        // Oturumlar arası hafıza — cihaz-global (mevcut lfaPeakCombo/identityAmbienceLine deseni).
        private let kPeak = "patronTenurePeakDays"
        private let kMilestone = "patronTenureMilestoneShown"

        @State private var snapshot: Snapshot?

        struct Snapshot {
            let tenureDays: Int
            let sinceLabel: String       // "May 2026"
            let recognition: String?     // yeni geçilen kilometre taşı (oturumlar arası diff)
            let longestStand: Int?       // lapse sonrası all-time yüksek-su-işareti
        }

        var body: some View {
            let glow = EffectsSettings.glowOn
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text("[\(order.title)]")
                        .foregroundStyle(order.accent)
                        .rdlYazi(.bolum)
                    Text(AppLocale.t("etiket.patron"))
                        .foregroundStyle(Color.rdlMetin)
                        .rdlYazi(.bolum)
                }

                if let snap = snapshot {
                    // Gerçek-veri tenure: server-authoritative startsAt'ten türetilmiş.
                    // ZERO LAW (Doktrin 2. Kural) — abone olunan GÜN "0 days"
                    // diyordu. Gün sayacı henüz dolmadıysa eşik dili konuşur.
                    Text(snap.tenureDays > 0
                         // ÇOĞUL KURALI VERİDE (PK-dil-22) — bkz. Localizable.stringsdict.
                         ? AppLocale.plural("subs.tenure",
                                            order.title.capitalized, snap.tenureDays, snap.sinceLabel)
                         : AppLocale.t("subs.tenure.dayOne", order.title.capitalized, snap.sinceLabel))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)

                    if let rec = snap.recognition {
                        // Yeni kilometre taşı tanınması — non-blocking, izole ses YOK.
                        Text(rec)
                            .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(order.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    // ZERO LAW — "longest stand reached 0 days" basılmaz.
                    } else if let peak = snap.longestStand, peak > 0 {
                        // Üyelik kesilip döndüyse: all-time en uzun duruşu hafıza hatırlar.
                        Text(AppLocale.plural("subs.longestStand", peak))
                            .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .semibold))
                            .foregroundStyle(order.accent.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    // startsAt yok/parse edilemedi → gerçek-veri yok → kimlik cümlesi (fallback).
                    Text(AppLocale.t("subs.placeHolds", order.title.capitalized))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text(order.doctrineLine)
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(order.accent.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(order.accent.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(order.accent.opacity(0.28), lineWidth: 1)
                    )
                    // Aidiyet aksanı — statik (repeatForever yok); glow ayarına tabi.
                    .shadow(color: order.accent.opacity(glow ? 0.22 : 0), radius: glow ? normalize(8) : 0)
            )
            .onAppear(perform: resolve)
        }

        /// Saf OKUMA + tek seferlik commit. snapshot @State'e alınır: body tekrar
        /// render olsa da milestone tanınması aynı oturumda sabit kalır (flicker yok).
        private func resolve() {
            guard let start = Self.parseISO(startsAt) else {
                snapshot = nil
                return
            }
            let d = UserDefaults.standard
            let tenureDays = max(0, Calendar.current.dateComponents([.day], from: start, to: Date()).day ?? 0)

            // Same-day abone (tenureDays==0): "kept your place 0 days" garip durur —
            // evergreen kimlik cümlesine düş (gerçek-veri henüz anlamlı değil). Bu
            // noktada peak/milestone yazımı zaten no-op (max(peak,0), reached=0).
            guard tenureDays >= 1 else { snapshot = nil; return }

            // All-time yüksek-su-işareti: mevcut duruş < kayıtlı zirve ise lapse olmuş.
            let priorPeak = d.integer(forKey: kPeak)
            let longestStand = priorPeak > tenureDays ? priorPeak : nil
            d.set(max(priorPeak, tenureDays), forKey: kPeak)

            // Yeni geçilen tenure kilometre taşı — oturumlar arası snapshot diff.
            let milestones = [7, 30, 90, 180, 365, 730]
            let reached = milestones.last(where: { $0 <= tenureDays }) ?? 0
            let priorShown = d.integer(forKey: kMilestone)
            var recognition: String? = nil
            if reached > priorShown {
                recognition = "◇  " + Self.milestoneLine(reached, order: order)
                d.set(reached, forKey: kMilestone)
            }

            snapshot = Snapshot(
                tenureDays: tenureDays,
                sinceLabel: Self.monthYear(start),
                recognition: recognition,
                longestStand: longestStand
            )
        }

        /// startsAt ISO8601 — fractional-second'lı ve düz format ikisini de dener.
        private static func parseISO(_ raw: String?) -> Date? {
            guard let raw, !raw.isEmpty else { return nil }
            let withFrac = ISO8601DateFormatter()
            withFrac.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = withFrac.date(from: raw) { return date }
            let plain = ISO8601DateFormatter()
            plain.formatOptions = [.withInternetDateTime]
            return plain.date(from: raw)
        }

        private static func monthYear(_ date: Date) -> String {
            let f = DateFormatter()
            // `en_US_POSIX` PARSE için doğrudur, GÖSTERİM için değil: ay adını
            // dile bağımsız sabitler ve TR oyuncuya "May 2026" yazar.
            // Bu dize ekranda okunuyor ("… — May 2026'den beri"), o yüzden
            // oyuncunun diline döner.
            f.locale = Locale(identifier: AppLocale.code)
            f.dateFormat = "MMM yyyy"
            return f.string(from: date)
        }

        /// Kilometre taşı tanınma cümlesi — integrity/care tonu, agresif dil yok.
        private static func milestoneLine(_ days: Int, order: IdentitySet) -> String {
            let name = order.title.capitalized
            switch days {
            case 7:   return AppLocale.t("subs.ms.week", name)
            case 30:  return AppLocale.t("subs.ms.month", name)
            case 90:  return AppLocale.t("subs.ms.season", name)
            case 180: return AppLocale.t("subs.ms.halfYear", name)
            case 365: return AppLocale.t("subs.ms.year", name)
            default:  return AppLocale.t("subs.ms.twoYears", name)
            }
        }
    }

    // MARK: - No Subscription Card

    private var noSubscriptionCard: some View {
        // Kuşanılan doktrin — worn ise hero çemberi + eyebrow o Order'ın
        // kimliğinde konuşur. worn=nil → accent tierAncient'e düşer, kart
        // BİREBİR nötr hal. brandGold taç + compliance satırı değişmez.
        let worn = wornOrder
        let accent = worn?.accent ?? Color.tierAncient
        return VStack(spacing: normalizeHeight(20)) {
            // Hero — sci-fi crown with orbital rings (worn ise doktrin aksanı)
            VStack(spacing: normalizeHeight(8)) {
                ZStack {
                    Circle()
                        .stroke(accent.accentBorder(), lineWidth: 0.8)
                        .frame(width: normalize(120), height: normalize(120))
                    Circle()
                        .stroke(accent.opacity(0.3), lineWidth: 1)
                        .frame(width: normalize(86), height: normalize(86))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accent.opacity(0.4), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(40)
                            )
                        )
                        .frame(width: normalize(80), height: normalize(80))
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(32), weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.brandGold, Color.tierAncient],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: Color.tierAncient.opacity(0.6), radius: 8)
                }

                // Eyebrow — worn ise doktrin çerçevesi ([STORMBORN] gibi), değilse
                // jenerik etiket. Renk accent (worn=nil → tierAncient, birebir nötr).
                Text(worn.map { "[\($0.title)]" } ?? AppLocale.t("subs.upgrade.eyebrow"))
                    .foregroundStyle(accent)
                    .rdlYazi(.bolum)

                Text(AppLocale.t("subs.upgrade.title"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("subs.upgrade.body"))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))

                // worn.doctrineLine subline — Order kuşanılmışsa hero'yu doktrin
                // mührüyle kapatır (statik, repeatForever yok). worn=nil → hiç
                // render olmaz, nötr hal birebir korunur.
                if let worn {
                    Text(worn.doctrineLine)
                        .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(worn.accent.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(12))
                }
            }

            // Tier preview row
            HStack(spacing: normalizeWidth(8)) {
                tierPreview(name: "Basic", color: Color.brandMutedHex)
                tierPreview(name: "Premium", color: Color.brandBlueHex)
                tierPreview(name: "Pro", color: Color.tierAncientHex)
                tierPreview(name: "Ultimate", color: Color.brandRedHex)
            }

            // Compliance footnote — Apple review transparency
            HStack(spacing: 6) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: normalize(11)))
                    .foregroundStyle(Color.brandCyan)
                Text(AppLocale.t("subs.p1xRule"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }

            VStack(spacing: normalizeHeight(8)) {
                Button {
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    router.pushPurchase(tab: .subscriptions)
                } label: {
                    Text(AppLocale.t("subs.viewPlans"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.inkOnGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(
                                    LinearGradient(
                                        colors: [Color.tierAncient, Color.brandGold],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                }
                .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL CTA — dolu zemin, satın alma ekranına götürür

                // B · KÖPRÜ — rehberlere.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    router.pushTutorials()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: normalize(11), weight: .semibold))
                        Text(AppLocale.t("subs.compare"))
                            .font(.inter(normalize(12), weight: .semibold))
                    }
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · planları karşılaştır — ikincil bağlantı
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func tierPreview(name: String, color: String) -> some View {
        VStack(spacing: 4) {
            Circle()
                .fill(Color(hex: color).opacity(0.2))
                .frame(width: normalize(28), height: normalize(28))
                .overlay(
                    Text(name.prefix(1))
                        .font(.inter(normalize(13), weight: .black))
                        .foregroundStyle(Color(hex: color))
                )
            Text(name)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(Color(hex: color))
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    /// Abonelik yönetimi (iptal · plan değişimi · geri yükleme) — Apple'ın
    /// kendi sayfası. Apple 3.1.2: oyuncu aboneliğini uygulamadan
    /// yönetebilmelidir; kapı ASLA zorlaştırılmaz.
    ///
    /// 🔴 İKİ KUSUR KAPANDI (18.3, 2026-09-07):
    /// 1. `UIApplication.shared.open(url)` sonucu OKUNMUYORDU. Açılış
    ///    düşerse oyuncu dokunur ve HİÇBİR ŞEY OLMAZ — üstelik tam da
    ///    İPTAL yolunda. "Sessizce hiçbir şey olmadı" bir davranış değil bir
    ///    ARIZADIR ve sayılması gerekir (non-fatal her dalı AYRI sayar).
    /// 2. Dokunuşun kendisi hiçbir yere yazılmıyordu ⇒ "kimse iptale
    ///    kalkmadı" ile "herkes kalktı" aynı şekle sahipti. Ölçüm iptali
    ///    engellemek için değil SEBEBİNİ sorabilmek için var; dokunuşun
    ///    ARDINDAN gelir, önüne geçmez.
    private func openSubscriptionManagement() {
        guard let url = URL(string: "https://apps.apple.com/account/subscriptions") else {
            // URL sabit; buraya düşmek imkânsıza yakındır ama sessiz kalmaz.
            FunnelTelemetry.shared.emit(.manageSubscriptionTap, props: ["opened": "false"])
            return
        }
        UIApplication.shared.open(url) { basarili in
            FunnelTelemetry.shared.emit(
                .manageSubscriptionTap,
                props: ["opened": basarili ? "true" : "false"]
            )
        }
    }
}

#Preview {
    SubscriptionStatus()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
