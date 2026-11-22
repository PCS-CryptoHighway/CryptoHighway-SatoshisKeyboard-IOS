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
//  YOUR FIRST STEPS (GET /sk/path `all`) → DAILY GOLD (GET /sk/streak + claim) →
//  LAST 28 DAYS (GET /sk/streak `days`) → MILESTONES → QUESTS (`QuestStripView`,
//  Activity ile aynı bileşen) → THE FIRST WEEK (GET /sk/path `week`) → NOTIFICATIONS.
//  2. dilim (sk-streak-2): 28 gün ve ilk hafta YALNIZ sunucu alanından; istemci
//  gün türetmez (`sk_streak_gunler_guard`). `kept`/`done` nil = ölçülemedi → "—" /
//  "not counted"; "kaçırıldı" diye çizilmez. Alan gelmezse (eski sunucu) blok yok.
//
//  ═══ SAYI ═════════════════════════════════════════════════════════════════
//  Her sayı sunucunun: `currentStreak` · `todayCounted` · `goldToday` ·
//  `claimedToday` · `milestones` · `progress`. Okunmadıysa "—", bayrak kapalıysa
//  "CLOSED RIGHT NOW", ağ yoksa OFFLINE. Gold kutuları `SKSeriGold`
//  (sunucunun `streakGold`u ile aynı kaynak) — görünümde formül yok.
//

import SwiftUI
import UserNotifications

struct SKStreakKoku: View {
    @State private var servis = SKIlerlemeServisi.ortak
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var signalVM: SignalViewModel
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false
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
                sonYirmiSekizGun
                kilometreTaslari
                QuestStripView()
                ilkHafta
                bildirimSatiri
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .skM3KokZemini()
        .pageTitle(AppLocale.t("sk.cekmece.streak"))
        .refreshable { await servis.yenile() }
        .task {
            // Kartlar izni BEKLEMEZ (2026-10-08, `sistem_izni_sirasi_guard`):
            // soğuk açılışta bildirim servisi 11–30 sn uyanmıyordu ve kartlar
            // o süre "BAĞLANIYOR" kalıyordu; istek + jeton ~20 ms.
            async let izin = UNUserNotificationCenter.current().notificationSettings()
            await servis.yenile()
            bildirimIzni = await izin.authorizationStatus
            // 429: bir dakika sonra TEK yeniden sorma (iki uçtan biri sınırlandıysa).
            await SKSinirliYenidenSorma.birKez({ servis.seri == .sinirli || servis.yol == .sinirli }) { await servis.yenile() }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            // İzin satırı da öne gelişte yeniden okunur (Blok 529-d1): Ayarlar'dan
            // bildirime izin verip dönen oyuncu eski «kapalı» satırını görmesin.
            if gorunur {
                Task {
                    async let izin = UNUserNotificationCenter.current().notificationSettings()
                    await servis.yenile()
                    bildirimIzni = await izin.authorizationStatus
                }
            }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            // İzin satırı da öne gelişte yeniden okunur (Blok 529-d1): Ayarlar'dan
            // bildirime izin verip dönen oyuncu eski «kapalı» satırını görmesin.
            if gorunur {
                Task {
                    async let izin = UNUserNotificationCenter.current().notificationSettings()
                    await servis.yenile()
                    bildirimIzni = await izin.authorizationStatus
                }
            }
        }
    }

    // MARK: - Okunan seri (tek okuma noktası)

    private var seri: SKSeriDurumuDTO? { servis.seri.veri }

    /// Serinin hâli yalnız sunucunun iki alanından (`SKSeriCumlesi`).
    private var hal: SKSeriCumlesi.Hal {
        SKSeriCumlesi.hal(currentStreak: seri?.currentStreak, todayCounted: seri?.todayCounted)
    }

    /// Hâl dışı tek satır: okunmadı / offline / kapalı / hesap. Hazırsa `nil`.
    private func durumSatiri<T: Equatable>(_ h: SKIlerlemeHali<T>) -> SKM3KokDurumu? {
        switch h {
        case .soruluyor: return .soruluyor
        case .offline: return .offline
        case .kapali: return .kapali
        case .hesap: return .hesap
        case .istekReddi: return .istekReddi
        case .sinirli: return .sinirli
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
                    if d == .kapali { SKKapaliYonDugmesi(kendi: .skStreak) }   // KARAR 167 (2) · #231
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
                SKSayacTakvimi(.countdown(deadline: DayClock.nextResetUTC())) { baglam in
                    Text(verbatim: SKIlerlemeMetin.t(
                        "ilerleme.cumle.koru",
                        DayClock.localResetClock(now: baglam.date),
                        DayClock.countdownText(from: baglam.date)))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.brandAmber)
                        .accessibilityLabel(SKIlerlemeMetin.t("ilerleme.cumle.koru", DayClock.localResetClock(now: baglam.date), DayClock.countdownSesli(from: baglam.date)))   // X347: VoiceOver kısaltmasız süre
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

    /// M0 YOUR FIRST STEPS: tam liste (`all`, numaralı, biten ✓). Eski sunucu
    /// `all` göndermez → pencere (`steps`, en çok 3). Sayı hep `progress`.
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
                let liste = y.all ?? y.steps
                if liste.isEmpty {
                    if y.progress.total > 0 {
                        adimlarEmptyState
                    } else {
                        SKYuzeyDurumu(metin: SKIlerlemeMetin.t("ilerleme.adimlar.yok"))
                    }
                } else {
                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        ForEach(Array(liste.enumerated()), id: \.element.id) { sira, adim in
                            adimSatiri(adim, sira: sira + 1)
                        }
                        if y.progress.total > 0, y.progress.done >= y.progress.total {
                            adimlarEmptyState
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
                        .skSatirSarar()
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

    /// M0 satırı: "N." · (✓) başlık · gövde · TRY 5 MIN / rota. Biten satır %70 (M0 `opacity-70`).
    private func adimSatiri(_ adim: SKYolAdimiDTO, sira: Int) -> some View {
        let hedef = Self.yol(adim.route)
        return HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Text(verbatim: "\(sira).")
                .rdlYazi(.satir)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(adim.current ? Color.rdlVurgu : Color.rdlSolukIkincil)
                .frame(minWidth: normalize(22), alignment: .leading)
                .padding(.top, normalize(2))
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                // Başlık ve gövde SUNUCUNUN (Accept-Language) — veri, çevrilecek nesir değil.
                HStack(spacing: normalizeWidth(4)) {
                    if adim.done {
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.bold))
                    }
                    Text(verbatim: adim.title)
                        .rdlYazi(.dugme)
                        .skTekSatir()
                }
                .foregroundStyle(adim.done ? Color.rdlVeri : adim.current ? Color.rdlMetin : Color.rdlSoluk)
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
                        .skSatirSarar()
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
        .opacity(adim.done ? 0.7 : 1)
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
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi: return SKIstekReddiSatiri.metin
        }
    }

    // MARK: - Son 28 gün (GET /sk/streak `days`)

    /// M0 LAST 28 DAYS: 7 sütun × 4 satır, eskiden yeniye, son kutu bugün.
    /// Kutu sunucunun `kept`i: true yanık · false sönük · nil "—" (ölçülemedi).
    @ViewBuilder
    private var sonYirmiSekizGun: some View {
        let durum = durumSatiri(servis.seri)
        let gunler = seri?.days.flatMap { $0.count == SKGunKaydiDTO.sayi ? $0 : nil }
        if durum != nil || gunler != nil {
            SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.takvim.baslik"), bilgi: "streak.page") {
                if let d = durum {
                    SKYuzeyDurumu(metin: d.metin)
                } else if let gunler {
                    takvim(gunler)
                }
            }
        }
    }

    private func takvim(_ gunler: [SKGunKaydiDTO]) -> some View {
        let sayim = Self.sayim(gunler)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            VStack(spacing: normalizeHeight(4)) {
                ForEach(Array(stride(from: 0, to: gunler.count, by: 7)), id: \.self) { bas in
                    HStack(spacing: normalizeWidth(4)) {
                        ForEach(gunler[bas..<min(bas + 7, gunler.count)]) { gun in
                            gunKutusu(gun, bugun: gun.id == gunler.last?.id)
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(SKIlerlemeMetin.t("ilerleme.takvim.baslik"))
            .accessibilityValue(SKIlerlemeMetin.t("ilerleme.takvim.ozet", sayim.tutuldu, sayim.tutulmadi, sayim.olculmedi))
            if sayim.olculmedi > 0, let bas = seri?.daysSince {
                Text(verbatim: SKIlerlemeMetin.t("ilerleme.takvim.kapsam", bas))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func gunKutusu(_ gun: SKGunKaydiDTO, bugun: Bool) -> some View {
        let sekil = RoundedRectangle(cornerRadius: normalize(2))
        let cerceve = bugun ? Color.brandAmber.opacity(0.5) : Color.rdlCizgi
        return ZStack {
            switch gun.kept {
            case true?:
                // M0 `bg-amber/60`: kanondaki amber malzeme, %60 (yeni malzeme açılmaz).
                sekil.fill(Color.brandAmber).opacity(0.6)
                sekil.strokeBorder(Color.brandAmber, lineWidth: 1)
            case false?:
                sekil.strokeBorder(cerceve, lineWidth: 1)
            case nil:
                sekil.strokeBorder(cerceve, lineWidth: 1)
                Text(verbatim: ZeroLaw.unknownTight)
                    .rdlYazi(.satir)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: normalize(24))
    }

    /// Erişilebilirlik özeti — üç hâl ayrı sayılır (nil "tutulmadı"ya katılmaz).
    private static func sayim(_ gunler: [SKGunKaydiDTO]) -> (tutuldu: Int, tutulmadi: Int, olculmedi: Int) {
        var s = (tutuldu: 0, tutulmadi: 0, olculmedi: 0)
        for gun in gunler {
            switch gun.kept {
            case true?: s.tutuldu += 1
            case false?: s.tutulmadi += 1
            case nil: s.olculmedi += 1
            }
        }
        return s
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
                     : SKIlerlemeMetin.cogul("ilerleme.taslar.kaldi", kalan))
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

    // MARK: - İlk hafta (GET /sk/path `week`)

    /// M0 THE FIRST WEEK: "DAY N" rozeti + başlık. `done` nil = bu sunucuda
    /// sayacı yok (Ranked) → başlık soluk + "not counted" satırı; ✓ uydurulmaz.
    @ViewBuilder
    private var ilkHafta: some View {
        let durum = durumSatiri(servis.yol)
        let hafta = servis.yol.veri?.week.flatMap { $0.isEmpty ? nil : $0 }
        if durum != nil || hafta != nil {
            SKYuzeyKarti(baslik: SKIlerlemeMetin.t("ilerleme.hafta.baslik"), bilgi: "week.page") {
                if let d = durum {
                    SKYuzeyDurumu(metin: d.metin)
                } else if let hafta {
                    VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                        ForEach(hafta) { satir in
                            haftaSatiri(satir)
                        }
                    }
                }
            }
        }
    }

    private func haftaSatiri(_ satir: SKHaftaSatiriDTO) -> some View {
        let bitti: Bool
        let olculmedi: Bool
        switch satir.done {
        case true?:
            bitti = true
            olculmedi = false
        case false?:
            bitti = false
            olculmedi = false
        case nil:
            bitti = false
            olculmedi = true
        }
        return HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Text(verbatim: SKIlerlemeMetin.t("ilerleme.hafta.gun", satir.day))
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
                .foregroundStyle(bitti ? Color.rdlVeri : Color.rdlSoluk)
                .rdlTusIcBoslugu(.rozet, 8)
                .frame(minWidth: normalize(52), minHeight: normalize(24))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(2))
                        .strokeBorder(bitti ? Color.rdlVeri : Color.rdlCizgi, lineWidth: 1)
                )
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                HStack(spacing: normalizeWidth(4)) {
                    if bitti {
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.bold))
                    }
                    // Başlık SUNUCUNUN (Accept-Language, TR `HAFTA_TR`).
                    Text(verbatim: satir.title)
                        .rdlYazi(.satirMetni)
                        .skTekSatir()
                }
                .foregroundStyle(bitti ? Color.rdlVeri : olculmedi ? Color.rdlSoluk : Color.brandAmber)
                if olculmedi {
                    Text(verbatim: SKIlerlemeMetin.t("ilerleme.hafta.sayilmiyor"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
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
