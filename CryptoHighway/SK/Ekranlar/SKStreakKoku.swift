//
//  SKStreakKoku.swift
//  CryptoHighway · Satoshi's Keyboard · SK › STREAK sayfası (sk-streak-anatomi, 2026-10-08)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  M0 `streak` rotası (SK › Streak & Quests; `m0/sk.js`, prototip `Streak.tsx`):
//  SK dünyasında üst çubuk 🔥 ve çekmece STREAK buraya gelir. CH'nin Streak
//  Protocol ekranı (`StreakHubView`, M0 `ch-streak`) Pro rayı STREAK çipinde
//  AYNEN kalır — iki ekran, iki kapı (`sk_streak_kapisi_guard`).
//
//  ═══ SIRA (M0, telefona dizilmiş; `sk_streak_anatomi_guard` A1) ═══════════
//  alev → DAILY STREAK ⓘ → Day N → tutma cümlesi → council satırı →
//  YOUR FIRST STEPS (GET /sk/path) → DAILY GOLD (GET /sk/streak + claim) →
//  MILESTONES → QUESTS (`QuestStripView`, Activity ile aynı bileşen) → NOTIFICATIONS.
//  LAST 28 DAYS ve THE FIRST WEEK ÇİZİLMEZ: sunucu gün gün kayıt vermiyor,
//  türetilmiş kutu "her şey gerçek"i bozar (plan K5; Server dilimi gerek).
//
//  ═══ SAYI ═════════════════════════════════════════════════════════════════
//  Her sayı sunucunun: `currentStreak` · `todayCounted` · `goldToday` ·
//  `claimedToday` · `milestones` · `progress`. Okunmadıysa "—", bayrak kapalıysa
//  "NOT OPEN ON THIS SERVER", ağ yoksa OFFLINE. Gold kutuları `SKSeriGold`
//  (sunucunun `streakGold`u ile aynı kaynak) — görünümde formül yok.
//

import SwiftUI
import UserNotifications

struct SKStreakKoku: View {
    @State private var servis = SKIlerlemeServisi.ortak
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    @Environment(\.scenePhase) private var scenePhase
    /// Sistem bildirim izni — `nil` = henüz okunmadı.
    @State private var bildirimIzni: UNAuthorizationStatus?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                SKYuzeyKarti(aksan: .brandAmber) {
                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        alevKarti
                        etiketSatiri
                        gunBasligi
                        tutmaCumlesi
                        councilSatiri
                    }
                }
                ilkAdimlar
                gunlukGold
                kilometreTaslari
                QuestStripView()
                bildirimSatiri
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .skM3KokZemini()
        .pageTitle(AppLocale.t("sk.cekmece.streak"))
        .refreshable { await servis.yenile() }
        .task {
            bildirimIzni = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
            await servis.yenile()
        }
        .onChange(of: scenePhase) { _, yeni in
            if yeni == .active { Task { await servis.yenile() } }
        }
    }

    // MARK: - Okunan seri (tek okuma noktası)

    private var seri: SKSeriDurumuDTO? { servis.seri.veri }

    /// Serinin hâli yalnız sunucunun iki alanından (`SKSeriCumlesi`).
    private var hal: SKSeriCumlesi.Hal {
        SKSeriCumlesi.hal(currentStreak: seri?.currentStreak, todayCounted: seri?.todayCounted)
    }

    /// Hâl dışı tek satır: okunmadı / offline / kapalı. Hazırsa `nil`.
    private func durumSatiri<T: Equatable>(_ h: SKIlerlemeHali<T>) -> SKM3KokDurumu? {
        switch h {
        case .soruluyor: return .soruluyor
        case .offline: return .offline
        case .kapali: return .kapali
        case .hazir: return nil
        }
    }

    // MARK: - Alev

    /// Prototip `Streak.tsx:32`: alev gün sayısıyla büyür (log10). Hareket kanon
    /// `RDLMotion.panel`; okunmamış/sıfır seride soluk ve küçük.
    private var alevKarti: some View {
        // Okunmadı (`nil`) ile sıfır AYRI: ikisi de soluk ve küçük çizilir ama
        // okunmayan seri sayıya çevrilmez (`sk_seri_cumlesi_guard` C3).
        let okunan = seri?.currentStreak
        let canli = (okunan ?? 0) > 0
        let olcek = okunan.map { 1 + min(1.6, log10(Double(1 + $0)) * 0.9) } ?? 1
        let gun = okunan ?? -1
        return HStack {
            Spacer(minLength: 0)
            Image(systemName: "flame.fill")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(canli ? Color.brandRed : Color.rdlSoluk)
                .scaleEffect(canli ? olcek : 1)
                .shadow(color: Color.brandAmber.opacity(canli ? 0.35 : 0), radius: normalize(18))
                .animation(RDLMotion.honest(RDLMotion.panel), value: gun)
                .frame(height: normalize(120))
                .accessibilityHidden(true)
            Spacer(minLength: 0)
        }
    }

    // MARK: - Etiket · gün · cümle

    private var etiketSatiri: some View {
        HStack(spacing: normalizeWidth(4)) {
            Text(verbatim: SKIlerlemeMetin.t("ilerleme.streak.etiket"))
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
            SKBilgiDugmesi(kimlik: "streak.page")
        }
    }

    private var gunBasligi: some View {
        Group {
            if let s = seri {
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.streak.gun", s.currentStreak))
                    .contentTransition(.numericText())
            } else {
                // Okunmadı — sayı da sıfır sözü de yok.
                Text(verbatim: ZeroLaw.unknownTight)
            }
        }
        .rdlYazi(.sonucDegeri)
        .foregroundStyle(Color.brandAmber)
        .skTekSatir()
    }

    /// Üç hâl, tek satır; geri sayım yalnız `koru` hâlinde tikler (tek saat).
    private var tutmaCumlesi: some View {
        Group {
            switch hal {
            case .okunmadi:
                if let d = durumSatiri(servis.seri) {
                    SKYuzeyDurumu(metin: d.metin)
                }
            case .tutuldu(let yarinGold):
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.cumle.tutuldu", yarinGold))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlVeri)
            case .basla:
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.cumle.basla"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.brandAmber)
            case .koru:
                TimelineView(.countdown(deadline: DayClock.nextResetUTC())) { baglam in
                    Text(verbatim: SKIlerlemeMetin.t(
                        "ilerleme.cumle.koru",
                        DayClock.localResetClock(now: baglam.date),
                        DayClock.countdownText(from: baglam.date)))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.brandAmber)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var councilSatiri: some View {
        Button {
            hapticFeedback()
            router.pushSkCouncil()
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(4)) {
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.cumle.council"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.rdlSoluk)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - İlk adımlar (GET /sk/path)

    private var ilkAdimlar: some View {
        let y = servis.yol.veri
        let rozet: SKRozet? = y.map {
            SKRozet(metin: SKIlerlemeMetin.t("ilerleme.adimlar.ilerleme", $0.progress.done, $0.progress.total),
                    renk: .rdlVeri, bicim: .ciplak)
        }
        return SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.adimlar.baslik"), bilgi: "trial.path", rozet: rozet) {
            if let d = durumSatiri(servis.yol) {
                SKYuzeyDurumu(metin: d.metin)
            } else if let y {
                if y.steps.isEmpty {
                    adimlarEmptyState
                } else {
                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        ForEach(y.steps) { adim in
                            adimSatiri(adim)
                        }
                        if let h = servis.tekrarHatasi {
                            SKYuzeyDurumu(metin: hataMetni(h), renk: .brandAmber)
                        }
                    }
                }
            }
        }
    }

    /// Rehber bitti — tek boş-durum reçetesi (B: sembole devir) ve altın
    /// standart: glif · başlık + sebep · kapı (DAILY QUESTS çıpası).
    private var adimlarEmptyState: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "checkmark.circle")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.rdlVeri)
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.adimlar.bitti"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
            }
            Text(verbatim: SKIlerlemeMetin.t("ilerleme.adimlar.bitti.sebep"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                hapticFeedback()
                SKYol.dailyQuests.yurut(router)
            } label: {
                HStack(spacing: normalizeWidth(4)) {
                    Text(verbatim: SKIlerlemeMetin.t("ilerleme.adimlar.bitti.kapi"))
                        .rdlYazi(.rozet)
                        .skTekSatir()
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                }
                .foregroundStyle(Color.rdlVurgu)
                .frame(minHeight: normalize(44))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func adimSatiri(_ adim: SKYolAdimiDTO) -> some View {
        let hedef = Self.yol(adim.route)
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Image(systemName: adim.current ? "arrow.right" : "circle")
                .font(.caption2.weight(.bold))
                .foregroundStyle(adim.current ? Color.rdlVurgu : Color.rdlSolukIkincil)
                .frame(width: normalize(12))
                .padding(.top, normalize(4))
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                // Başlık ve gövde SUNUCUNUN (Accept-Language) — veri, çevrilecek nesir değil.
                Text(verbatim: adim.title)
                    .rdlYazi(.dugme)
                    .skTekSatir()
                    .foregroundStyle(adim.current ? Color.rdlMetin : Color.rdlSoluk)
                Text(verbatim: adim.body)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if let kademe = adim.replay {
                Button {
                    hapticFeedback(style: .light)
                    Task { await servis.tekrarla(kademe: kademe) }
                } label: {
                    Text(verbatim: SKIlerlemeMetin.t("ilerleme.adimlar.dene"))
                        .rdlYazi(.rozet)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .rdlTusIcBoslugu(.rozet, 8)
                        .overlay(RoundedRectangle(cornerRadius: normalize(6)).strokeBorder(Color.rdlVurgu.opacity(0.6), lineWidth: 1))
                }
                .buttonStyle(.plain)
            } else if let hedef {
                Button {
                    hapticFeedback(style: .light)
                    hedef.yurut(router)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: normalize(44), height: normalize(44))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Sunucunun web rotası → bugün var olan SK yolu. Eşleşmeyen rota (terminal
    /// kökü, Legend kökü, bitiş satırı) kapı taşımaz — satır yine çizilir.
    private static func yol(_ rota: String?) -> SKYol? {
        guard let r = rota else { return nil }
        if r.hasPrefix("/arcade") { return .arcade }
        if r.hasPrefix("/forge") { return .quantumForge }
        if r.hasPrefix("/packs") { return .skPacks }
        if r.hasPrefix("/merge-fall") { return .mergeFall }
        if r.hasPrefix("/arena/duel") { return .arenaDuel }
        if r.hasPrefix("/arena/royale") { return .arenaRoyale }
        if r.hasPrefix("/lfa") { return .lfa }
        if r.hasPrefix("/manipulation") { return .manipulation }
        if r.hasPrefix("/leaderboards") { return .skBoards }
        return nil
    }

    // MARK: - Günlük gold (GET /sk/streak · POST /sk/streak/claim)

    private var gunlukGold: some View {
        SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.gold.baslik"), bilgi: "streak.gold") {
            if let d = durumSatiri(servis.seri) {
                SKYuzeyDurumu(metin: d.metin)
            } else if let s = seri {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    goldKutulari(s)
                    claimSatiri(s)
                    Text(verbatim: SKIlerlemeMetin.t("ilerleme.gold.dipnot"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Prototip `Streak.tsx:75-77`: yedi kutu; bugün sayılmadıysa pencere bir gün geriden başlar.
    private func goldKutulari(_ s: SKSeriDurumuDTO) -> some View {
        let ilk = max(1, s.currentStreak) - (s.todayCounted ? 0 : 1)
        return HStack(spacing: normalizeWidth(4)) {
            ForEach(0..<7, id: \.self) { i in
                let gun = ilk + i
                let dolu = gun <= s.currentStreak && s.todayCounted
                VStack(spacing: normalizeHeight(2)) {
                    Text(verbatim: SKIlerlemeMetin.t("ilerleme.gold.gun", gun))
                        .rdlYazi(.satir)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                    Text(verbatim: TrueScale.exact(SKSeriGold.gold(gun: gun), dil: AppLocale.paraDili))
                        .rdlYazi(.buyukDeger)
                        .skTekSatir()
                        .foregroundStyle(Color.brandAmber)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(6))
                .background(
                    RoundedRectangle(cornerRadius: normalize(6))
                        .fill(Color.rdlGirdi)
                        .opacity(dolu ? 1 : 0)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(6))
                        .strokeBorder(dolu ? Color.brandAmber : Color.rdlCizgi, lineWidth: 1)
                )
            }
        }
    }

    @ViewBuilder
    private func claimSatiri(_ s: SKSeriDurumuDTO) -> some View {
        if s.claimedToday {
            SKRozet(metin: SKIlerlemeMetin.t("ilerleme.gold.alindi"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
        } else if !s.todayCounted {
            Text(verbatim: SKIlerlemeMetin.t("ilerleme.gold.oyna"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
        } else {
            SKAksiyonTusu(etiket: SKIlerlemeMetin.t("ilerleme.gold.al", s.goldToday),
                          renk: .brandAmber,
                          bicim: .birincil,
                          boy: .esnek(asgariYukseklik: 44),
                          acik: !servis.talepSuruyor) {
                Task { await talepEt() }
            }
        }
        if let h = servis.talepHatasi {
            if h == .hesapGerekli {
                // KARAR 53 (d/e): şart emekten önce, tek satır; seri yine sayar.
                SKOdulDuvari(kaynak: "streak")
            } else {
                SKYuzeyDurumu(metin: hataMetni(h), renk: .brandAmber)
            }
        }
    }

    private func talepEt() async {
        guard await servis.talepEt() else { return }
        // Gold ve seri yüzeyleri aynı anda tazelenir: üst çubuk gold'u (tek
        // kaynak `goldBakiyesi`) · CH ilerlemesi (🔥 sayacı) · StreakHub.
        SFXManager.shared.play(.success, haptic: .medium)
        userVM.fetchGoldItem(forceRefresh: true)
        signalVM.fetchSignalProgress()
        NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
    }

    private func hataMetni(_ h: SKSeriTalepHatasi) -> String {
        switch h {
        case .gunKapandi: return SKIlerlemeMetin.t("ilerleme.hata.gunKapandi")
        case .oynanmadi: return SKIlerlemeMetin.t("ilerleme.hata.oynanmadi")
        case .zatenAlindi: return SKIlerlemeMetin.t("ilerleme.hata.zatenAlindi")
        case .kapali: return SKM3KokDurumu.kapali.metin
        case .hesapGerekli: return AppLocale.t("sk.terminal.hata.hesapBagla")
        case .ulasilamadi: return SKIlerlemeMetin.t("ilerleme.hata.ulasilamadi")
        }
    }

    // MARK: - Kilometre taşları (sunucunun `milestones`)

    private var kilometreTaslari: some View {
        SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.taslar.baslik"), bilgi: "streak.milestones") {
            if let d = durumSatiri(servis.seri) {
                SKYuzeyDurumu(metin: d.metin)
            } else if let s = seri {
                VStack(spacing: normalizeHeight(8)) {
                    ForEach(s.milestones) { tas in
                        tasSatiri(tas, seri: s.currentStreak)
                    }
                }
            }
        }
    }

    private func tasSatiri(_ tas: SKSeriTasiDTO, seri: Int) -> some View {
        let alindi = tas.reachedAt != nil
        let oran = tas.day > 0 ? min(1, Double(seri) / Double(tas.day)) : 0
        let kalan = max(0, tas.day - seri)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.taslar.gun", tas.day))
                    .rdlYazi(.buyukDeger)
                    .skTekSatir()
                    .foregroundStyle(alindi ? Color.brandAmber : Color.rdlMetin)
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.taslar.odul"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSoluk)
                Spacer(minLength: 0)
                Text(verbatim: alindi
                     ? SKIlerlemeMetin.t("ilerleme.taslar.envanterde")
                     : SKIlerlemeMetin.t("ilerleme.taslar.kaldi", kalan))
                    .rdlYazi(.satir)
                    .foregroundStyle(alindi ? Color.rdlVeri : Color.rdlSoluk)
                    .skTekSatir()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.rdlGirdi)
                    Capsule().fill(Color.brandAmber).frame(width: max(0, geo.size.width * oran))
                }
            }
            .frame(height: normalize(4))
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Bildirim satırı (sistem izni; ayar değiştirmez, Ayarlar'a götürür)

    private var bildirimSatiri: some View {
        SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.bildirim.baslik")) {
            Button {
                hapticFeedback()
                router.pushNotificationsSettings()
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: bildirimMetni)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlMetin)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.rdlSoluk)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var bildirimMetni: String {
        switch bildirimIzni {
        case .authorized, .provisional, .ephemeral: return SKIlerlemeMetin.t("ilerleme.bildirim.acik")
        case .denied: return SKIlerlemeMetin.t("ilerleme.bildirim.kapali")
        case .notDetermined: return SKIlerlemeMetin.t("ilerleme.bildirim.sorulmadi")
        default: return ZeroLaw.unknownTight
        }
    }
}
