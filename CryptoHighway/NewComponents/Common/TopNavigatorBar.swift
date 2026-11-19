//
//  TopNavigatorBar.swift
//  CryptoHighway
//
//  Yeni Top-Navigator (eski HeaderView'in yerine).
//  Live sync indicator + 3 metric (chains/streak/effort) + tap action:
//   • Leaderboard'a push (LFA module pre-selected)
//   • Side-Navigator (sidebar) açılır
//
//  Tasarım: hairline border, monospaced numerics, pulsing live dot.
//  Refresh: 15s timer + WS combo update + pull/onAppear.
//

import SwiftUI

struct TopNavigatorBar: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @Environment(\.openSidebar) var openSidebar

    @State private var lastSyncDate: Date = Date()
    @State private var nowTick: Date = Date()
    /// triggerSync'in leaf dot'a pulse sinyali (rawCombo pulse'ı leaf'in kendi işi).
    @State private var syncToken: Int = 0
    /// X60-C (C2) — para bloğunun alt kenarı ve başlık satırının üstü (adlı koordinat alanında).
    @State private var paraAlti: CGFloat = 0
    @State private var baslikUstu: CGFloat = 0
    private static let olcuAlani = "topNavigatorBar.x60c"

    // X419 — iki tik de `@State`: `private let` iken üst görünüm bu struct'ı her
    // yeniden kurduğunda yeni yayıncı doğuyor, `.onReceive` yeniden abone oluyor ve
    // sayaç baştan başlıyordu. Ölçüldü (Classic Activity, 100 sn): struct 42 kez
    // kuruldu; 15 sn tiki yalnız KENDİ tetiklediği yeniden kurulumla ayakta
    // kalıyordu (6 tik), 30 sn «x dk önce» tiki 0 kez ateşledi — istek düşse
    // etiket «az önce»de donardı (hüküm 8). Emsal `TerminalCaravanView` (Blok 529).
    /// Auto-refresh 15s — drift'i engeller.
    @State private var refreshTimer = Timer.publish(every: 15, on: .main, in: .common).autoconnect()
    /// Time-ago label tick — label dakika hassasiyetli (aşağıda), 30s yeter.
    /// Perf: eski 1s tick, 33+ ekranda paylaşılan header'ı her saniye
    /// re-render ediyordu.
    @State private var nowTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        // ══ PARA HÜCRELERİ (GOLD + P1X) — İKİNCİ DAL ════════════════════════
        // `HeaderView`ın İKİ ayrı yüzeyi var: kompakt tek satır (`compactBody`,
        // ~36 ekran) ve bu tam bar (`compact: false`, Activity). GOLD/P1X
        // hücreleri yalnız birine eklenirse ekranların bir kısmında para
        // görünür, bir kısmında görünmez — tek yerde kapatılan kusur İKİZİNDE
        // yaşar. Bu yüzden aynı iki hücre burada da doğar; AYNI tipler, ayrı
        // kopya değil (tek doğruluk kaynağı).
        //
        // ⚠ Hücreler `handleTap` butonunun DIŞINDA, ZStack kardeşi olarak
        //   duruyor. Butonun etiketi içine konsalardı GOLD → Purchase ve
        //   P1X → Wallet tap'leri barın `openSidebar()` jestiyle yarışırdı;
        //   sonucu SwiftUI'ın çözümleme sırası belirlerdi. Kardeş olarak
        //   sonradan çizilen katman dokunuşu ÖNCE alır — belirsizlik yok.
        // ⚠ Yuva sağ-üstte: başlık satırı sola hizalı, sağı boş. `content`
        //   içindeki başlık dalına boş-başlık için AYRILMIŞ yükseklik eklendi
        //   (aşağıya bak) — yoksa başlık boşken hücreler kartın chevron'una
        //   binerdi. "Bugün olmuyor" bir yerleşim garantisi değildir.
        ZStack(alignment: .topTrailing) {
            Button(action: handleTap) {
                content
            }
            .buttonStyle(LFAPressStyle())

            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                HeaderGoldCoin()
                moneyDivider
                HeaderP1XCoin()
            }
            .padding(.trailing, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            // X60-C (C2) — para bloğunun alt kenarı (kapsül dahil); başlık satırı buna göre yer tutar.
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(Self.olcuAlani)).maxY } action: { paraAlti = $0 }
        }
        .coordinateSpace(.named(Self.olcuAlani))
        .onAppear {
            triggerSync()
        }
        .onReceive(refreshTimer) { _ in
            triggerSync()
        }
        .onReceive(nowTimer) { date in
            // Sadece "synced X ago" label re-render — fetch yok.
            nowTick = date
        }
        // NOT (perf, 2026-07-07): lfaStore observation'ı bu view'dan çıkarıldı.
        // rawCombo LFA Play'de tap başına mutasyona uğruyor ve @EnvironmentObject
        // aboneliği TÜM navigator content'ini tap frekansında re-render ediyordu
        // (8.33ms bütçe ihlali). Combo pulse artık yalnız 6pt'lik SyncPulseDot
        // leaf'inde yaşıyor.
    }

    // MARK: - Content

    private var content: some View {
        let p = signalVM.signalProgress
        // 🔴 KIRIK SERİ ŞERİTTE DE SAYI GÖSTERMEZ (2026-09-13). Burası ham
        //   `currentStreak`i okuyordu ve seri fiilen ölmüşken "STREAK 1d"
        //   yazıyordu (karne/probe/streak.png). Kural tek yerde: `DurustSeri`.
        let streak = DurustSeri.gosterilecek(
            sayac: p?.currentStreak ?? 0, sonAktifISO: p?.lastActiveDate)
        let online = realTimeVM.onlineCount

        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Plan §59 PASS 4 (2026-04-27) — User feedback: "top-navigatoru
            // tekrar en üste al, bazı sayfalarda cut oluyor, muhteşem görünüm".
            // Page title sol-üst, sayfa-aware. Status bar altında nefes alacak
            // padding (.top 12), font 18pt mono caps (kompakt + brand-aligned).
            Group {
            if !router.pageTitle.isEmpty {
                PageTitleView(title: router.pageTitle)
            } else {
                // 🔴 PARA YUVASI AYRILIR. Bu dal eskiden HİÇBİR ŞEY çizmiyordu
                // ve satır çöküyordu. Sağ-üstteki GOLD/P1X hücreleri (body,
                // ZStack) o zaman kartın kendi sağ-üstüne — NavPulseSlot ve
                // chevron'un üstüne — binerdi. Başlık bugün Activity'de hep
                // dolu; ama yerleşimi bir koşulun bugünkü değerine dayamak,
                // koşul değiştiği gün sessizce bozulan bir tasarımdır.
                // Yükseklik hücreninkiyle aynı sınıf: HeaderCoin ~24pt + üst
                // boşluk. Çizim yok, yalnız yer.
                Color.clear
                    .frame(height: normalizeHeight(30))
                    .allowsHitTesting(false)
            }
            }
            // X60-C (547 çapraz C2): düşük-Gold kapsülü para bloğunu uzatınca blok durum kartının
            // üst kenarına biniyordu (SE). Başlık satırı en az para bloğunun alt kenarına kadar yer
            // tutar; kapsül yokken satır zaten daha uzunsa hiçbir şey oynamaz. Ölçüler ZStack'in adlı
            // alanında ve döngüsüz: satırın üstü kendi boyuna, para bloğu bu içeriğe bağlı değil.
            .frame(maxWidth: .infinity, minHeight: max(0, paraAlti - baslikUstu), alignment: .topLeading)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(Self.olcuAlani)).minY } action: { baslikUstu = $0 }

            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                // Live sync header strip — Plan §59: online count başa
                HStack(spacing: normalizeWidth(6)) {
                    SyncPulseDot(syncToken: syncToken)
                    // 2026-07-20 degraded-mod — socket kopuksa dürüst sinyal:
                    // "LIVE" yalanı yerine OFFLINE • RECONNECTING (amber).
                    // Durum connect/disconnect frekanslı — churn düşük.
                    if realTimeVM.isSocketConnected {
                        // C-04 — "LIVE" düştü: solundaki SyncPulseDot aynı iddiayı zaten
                        // taşıyor; 9pt monoda üç iddia okunmuyordu (tekrar = gürültü).
                        Text(String(format: AppLocale.t("nav.onlineSynced"), online, syncedAgo()))
                            .foregroundStyle(Color.rdlMetin.opacity(0.65))
                            .rdlYazi(.satir)
                            .contentTransition(.numericText())
                    } else if realTimeVM.oturumDevredildi {
                        // X67 — oturum başka cihazda: "BAĞLANIYOR" yalan olurdu (yeniden bağlanmıyor).
                        // Barın dokunuşu bu hâlde devralır (`handleTap`).
                        Text(AppLocale.t("nav.offline.elsewhere"))
                            .foregroundStyle(Color.brandAmber.opacity(0.85))
                            .rdlYazi(.satir)
                    } else {
                        Text(AppLocale.t("nav.offline.reconnecting"))
                            .foregroundStyle(Color.brandAmber.opacity(0.85))
                            .rdlYazi(.satir)
                    }

                    Spacer()

                    // SİNYAL AĞI adım 5 — tam barın kök sinyali: chevron'un
                    // yanında tek PulseMark, TÜM defter tek işarete katlanır
                    // (9'da doyar). Yaprak-izole (NavPulseSlot) — bar'ın kendisi
                    // defteri observe ETMEZ (SyncPulseDot ile aynı sebep).
                    NavPulseSlot()

                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }

                // Plan §59 — Metric strip horizontal scrollable. Daha çok
                // metric eklenirse (bestPeakAps, daily challenge progress vs.)
                // kaydırma ile sığar. Snap behavior viewAligned.
                // 2026-05-03 — User direktifi: chains ve effort metric'leri
                // kaldırıldı. Sadece streak ve online metric'leri kaldı —
                // minimalist görsel akış. Horizontal scroll kalkmadı, ileride
                // metric eklenirse kayar.
                ScrollView(.horizontal, showsIndicators: false) {
                    // 2026-07-21 fix — yatay scroll'da metricCol maxWidth:.infinity
                    // içerik-genişliğine çöküyordu → "STREAK" ve "ONLINE" etiketleri
                    // bitişik ("STREAKONLINE"). HStack spacing + divider boşluğu ekle.
                    HStack(spacing: normalizeWidth(16)) {
                        // DALGA 3 — ZERO LAW tam barda da: "STREAK 0d"
                        // vazgeçmenin glifidir; sayaç başlamadıysa KELİME.
                        // streak>0 → 16pt rozet (halo'suz — üst barda ambient
                        // YASAK) + artışta tek-atış arrive (StreakMetricCol).
                        StreakMetricCol(streak: streak)
                        divider
                        // C-03 — bağlı-ama-0 hâlinde "0" basılıyordu (bayat/oturmamış sayı);
                        // sayı ancak GERÇEKTEN varsa basılır.
                        metricCol(label: AppLocale.t("nav.metric.online"), value: realTimeVM.isSocketConnected && online > 0 ? "\(online)" : "—")
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .frame(maxWidth: .infinity, alignment: .leading)
            // Plan §60 PASS 32 — TopNavigator transparency.
            // User: "sayfa isimlerinin altında saydam olmalı". Mevcut dark overlay
            // (0A1128 opacity 0.55) opaque blok yapıyordu; kaldırıldı. UltraThinMaterial
            // blur korunur (frosted glass), border + shadow ayrımı sürer. Scroll
            // content metric strip'in arkasından yarı saydam akar (iOS Music app stili).
            .background(
                RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                            // DALGA 3 — doktrin aksanı: worn'da border kimlik
                            // rengine döner (STATİK opacity — sıfır kare);
                            // nötr oyuncuda birebir eski görünüm.
                            .strokeBorder(wornAccent.opacity(0.16), lineWidth: 0.5)
                    )
                    .shadow(color: Color.rdlGolge(0.25), radius: 8, y: 2)
            )
            .padding(.horizontal, normalizeWidth(12))
        }
        .padding(.bottom, normalizeHeight(6))
    }

    private func metricCol(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label)
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)
            Text(value)
                .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .contentTransition(.numericText())
        }
        // DALGA 3 OKUNABİLİRLİK SÖZLEŞMESİ — üst barda GENİŞLİK değişmez:
        // 9→10 online / 0d→DAY ONE geçişi komşuyu KAYDIRMAZ (mono + sabit
        // asgari genişlik; sayı yalnız .numericText ile değişir).
        .frame(minWidth: normalizeWidth(58), maxWidth: .infinity, alignment: .leading)
    }

    /// DALGA 3 — STREAK sütunu: ZeroLaw (0 → DAY ONE, rozet YOK) + streak>0
    /// iken 16pt StreakBadgeView (halo'suz) + ARTIŞTA tek-atış arrive pop
    /// (leaf @State; günde en fazla bir artış doğal sınırdır). Üst barda
    /// ambient loop ASLA — canlılığın tamamı bu tek atış.
    private struct StreakMetricCol: View {
        let streak: Int
        @State private var pop: CGFloat = 1

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Text(AppLocale.t("etiket.streak"))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.satir)
                HStack(spacing: normalizeWidth(4)) {
                    if streak > 0 {
                        StreakBadgeView(streak: streak, size: normalize(16), showHalo: false)
                            .scaleEffect(pop)
                    }
                    Text(streak > 0 ? SureBirimi.gun(streak) : ZeroLaw.dayOne)   // EN 3d · TR 3 gün
                        .font(.system(size: normalize(12), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                }
            }
            .frame(minWidth: normalizeWidth(58), maxWidth: .infinity, alignment: .leading)
            .onChange(of: streak) { old, new in
                guard new > old else { return }
                pop = 1
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { pop = 1.25 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(RDLMotion.honest(RDLMotion.state)) { pop = 1 }
                }
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(wornAccent.opacity(0.12))
            .frame(width: 0.5, height: normalize(20))
    }

    /// GOLD ile P1X arasındaki ayıraç. `divider`dan AYRI: o metric strip'in
    /// içinde ve doktrin aksanını taşır; bu para yuvasında ve `HeaderView`ın
    /// `headerDivider`ıyla birebir aynı ölçü/renkte olmalı — iki dalda aynı
    /// hücre grubu iki farklı ayıraçla çizilirse "aynı yüzey" iddiası çürür.
    private var moneyDivider: some View {
        Rectangle()
            .fill(Color.rdlSolukIkincil.opacity(0.3))
            .frame(width: 1, height: normalizeHeight(22))
    }

    /// DALGA 3 — kuşanılan doktrin aksanı (statik UserDefaults okuması;
    /// bar zaten düşük frekans render). Worn yoksa nötr brandCyan.
    private var wornAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent
            ?? Color.brandCyan
    }

    // MARK: - Tap action

    private func handleTap() {
        SFXManager.shared.haptic(.light)
        // X67 — oturum başka cihazdaysa şerit "dokun, burada oyna" der: dokunuş devralır.
        if realTimeVM.oturumDevredildi && !realTimeVM.isSocketConnected {
            RealTimeCenter.shared.connect(devral: true)
            return
        }
        // N-09 (2026-08-11): gizli leaderboard push'u SÖKÜLDÜ. Eski yorum
        // kırığı tarif ediyordu ama düzeltmiyordu: "kullanıcı sidebar'ı
        // kapatınca leaderboard'a düşer". Bu bir özellik değil — çekmeceyi
        // kapatmak bir İPTAL jestidir ve iptal, onaya çevrilemez.
        // `dismissNavLoading()` de gitti: bastırılacak bir perde kalmadı.
        openSidebar()
    }

    // MARK: - Sync helpers

    private func triggerSync() {
        // SYNCED damgası yalnız BAŞARIDA basılır — istek düşerse
        // 'SYNCED just now' yalan olurdu (hüküm 8).
        signalVM.fetchSignalProgress(onSuccess: { lastSyncDate = Date() })
        syncToken += 1
    }

    private func syncedAgo() -> String {
        // Minimalizm + perf: saniye hassasiyeti bilgi değeri taşımıyordu ve
        // header'ı saniyede bir re-render ettiriyordu. Dakika hassasiyeti yeter
        // (refreshTimer 15s'te bir sync ettiği için label çoğunlukla "just now").
        // dil-rol (orkestra 10-07): TR şeritte "EŞİTLENDİ JUST NOW" yazıyordu.
        // Süre tek kapıdan (`SKGecenSure`), "az önce"/"önce" katalogdan.
        let secs = nowTick.timeIntervalSince(lastSyncDate)
        if secs < 60 { return AppLocale.t("nav.sync.now") }
        let dakikaya = (secs / 60).rounded(.down) * 60   // dakika hassasiyeti (perf notu yukarıda)
        return String(format: AppLocale.t("nav.sync.ago"), SKGecenSure.kisa(dakikaya, dil: AppLocale.paraDili))
    }
}

/// SİNYAL AĞI adım 5 — tam barın kök sinyal yuvası. Yaprak-izole: defter
/// aboneliği yalnız bu 12pt'lik leaf'i invalidate eder, bar'ı asla
/// (SyncPulseDot'un var oluş sebebiyle aynı). Tüm defter TEK işarete
/// katlanır; tür rengi taşır (altın=ganimet, kırmızı=haber). 9'da doyar —
/// PulseMark kendi biçimini seçer (1=nokta, 2+=sayılı kapsül). Yeni gesture
/// YOK: barın mevcut tap'i zaten çekmece/varış rotasıdır.
private struct NavPulseSlot: View {
    @ObservedObject private var pulse = PulseLedger.shared
    var body: some View {
        if let kind = pulse.rootKind {
            PulseMark(count: pulse.total, kind: kind)   // X300: «9+» PulseMark'ta; min(…, 9) 59'a «9» diyordu
        }
    }
}

/// Perf (2026-07-07): combo-pulse izolasyonu. lfaStore.rawCombo LFA Play'de tap
/// başına değişir; @EnvironmentObject aboneliği hangi view'daysa ONU re-render
/// eder. Bu leaf yalnız 6pt'lik dot olduğundan tap frekansındaki invalidation
/// maliyeti ~sıfıra iner (eskiden tüm TopNavigatorBar content'i idi).
private struct SyncPulseDot: View {
    @EnvironmentObject var lfaStore: LFAStore
    /// Parent'ın triggerSync pulse sinyali.
    let syncToken: Int

    @State private var syncPulse: Bool = false

    var body: some View {
        Circle()
            .fill(Color.brandCyan)
            .frame(width: normalize(6), height: normalize(6))
            .scaleEffect(syncPulse ? 1.5 : 1.0)
            .opacity(syncPulse ? 1.0 : 0.7)
            .animation(.easeOut(duration: 0.18), value: syncPulse)
            .onChange(of: lfaStore.rawCombo) { _, _ in firePulse() }
            .onChange(of: syncToken) { _, _ in firePulse() }
    }

    private func firePulse() {
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.18))) { syncPulse = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.4))) { syncPulse = false }
        }
    }
}

/// Panel-header sigil rule (Doctrine identity, 2026-07-21).
/// Sayfa başlığının altına kuşanılan doktrinin accent'iyle ince bir hairline
/// çizer; ekrana girişte tek-atış sweep-in (DI panel-header filigranı).
/// Kuşanılmamışsa nötr (rule hiç render edilmez). Perf: draw-in @State bu
/// leaf'te izole — parent content'i tap/tick frekansında invalidate etmez.
/// Başlık tipografisi/hizası birebir korunur; yalnız altına ince kural gelir.
private struct PageTitleView: View {
    let title: String
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var drawn: Bool = false

    /// Kuşanılan doktrin accent'i (sahiplikten türer). Kuşanılmamışta NÖTR
    /// yapısal chrome brandCyan (ActivitySectionLabel emsali: yapısal chrome
    /// doktrin değil APP rengidir) — sigil rule HER oyuncuda tek-atış çizilir,
    /// doktrin yalnız rengi + glow'u devralır. Giriş yaşamı ilk açılışta görünür.
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }
    private var isWorn: Bool { IdentitySet(rawValue: wornRaw) != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // `.uppercased()` YERELE DUYARSIZDI: Türkçe'de "Bildirimler" →
            // "BILDIRIMLER" (noktasız I). `.textCase(.uppercase)` duyarlıdır.
            Text(title)
                .appBuyukHarf()
                .font(.system(size: normalize(16), weight: .black, design: .monospaced))
                .foregroundStyle(Color.rdlMetin)
                .tracking(2)

            // ══ KAZANILMIŞ UNVAN — aksan kuralının YANINDA ══════════════════
            //
            // Ryu Etkisi: unvan gömülü bir çipte kalmaz, adının yanında HER
            // ekranda taşınır. Ölçüm bu barı en uygun yüzey buldu: başlık
            // sola hizalı ("TERMINAL" ≈102pt, "LEADERBOARD" ≈141pt) ve sağı
            // BOŞ — dosyanın kendi mührü de bunu söylüyor ("Yuva sağ-üstte:
            // başlık satırı sola hizalı, sağı boş"). SE'de bile ~295pt yer var.
            //
            // ⚠ Sağa hizalanmaz: sağ-üstte GOLD/P1X hücreleri ZStack kardeşi
            // olarak çiziliyor; sağa yaslamak onlarla çakışırdı. Aksan
            // kuralının YANINA, aynı satıra iner.
            //
            // ⚠ ÜST BAR YASASI ("genişlik değişmez", bu dosya L208-210):
            // üç unvanın genişliği farklı (STILL HAND ↔ UNBROKEN). Fark
            // STATİK — oyuncunun tek doktrini var ve oturum içinde değişmez —
            // ama komşuyu kaydırmasın diye dosyanın KENDİ reçetesi uygulanır:
            // `minWidth` yuvası (emsal `metricCol` 58pt / `StreakMetricCol`).
            //
            // `showRules: false` — aksan kuralı ZATEN bir hairline; ikinci bir
            // çizgi çifte-vurgu olurdu. `size: 9` başlığın (18pt) yarısı:
            // unvan başlığı bastırmaz, ona eşlik eder.
            HStack(alignment: .center, spacing: normalizeWidth(8)) {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(isWorn ? 1 : 0.55), accent.opacity(0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: normalizeWidth(46), height: normalizeHeight(2))
                    .shadow(color: isWorn ? accent.glowShadow() : .clear, radius: normalize(3))
                    .scaleEffect(x: drawn ? 1 : 0, anchor: .leading)
                    .opacity(drawn ? 1 : 0)

                IdentityTitleNameplate(size: 9, showRules: false)
                    .frame(minWidth: normalizeWidth(78), alignment: .leading)
                    .opacity(drawn ? 1 : 0)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear { fireDrawIn() }
        .onChange(of: title) { _, _ in
            drawn = false
            DispatchQueue.main.async { fireDrawIn() }
        }
    }

    /// Tek-atış (repeatForever YOK). Başlık oturur, sonra sigil sweep-in.
    private func fireDrawIn() {
        guard !drawn else { return }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.08)) { drawn = true }
    }
}
