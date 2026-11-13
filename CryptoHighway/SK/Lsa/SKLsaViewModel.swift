//
//  SKLsaViewModel.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA odak seansının durumu (I5-b)
//
//  ═══ ÜÇ AN (prototip `FocusSession.tsx`) ══════════════════════════════════
//  HAZIRLIK (coin · süre · bankrol · batarya · LOCK ON) → SEANS (halka saat,
//  canlı fiyat, SESSION · FOCUS COMBO · POINTS, grafik, ↑ LONG · CLOSE ·
//  ↓ SHORT, eşya güçleri, kapanış defteri) → SONUÇ (not, PnL, puan, gold,
//  düşüş — SUNUCUNUN `result`ı). Açık seans varsa ekran doğrudan SEANS'ta
//  açılır (`GET /sk/lfk/me` → `openFocus`).
//
//  ═══ PARA SUNUCUDA, KOMBO ÖNİZLEMEDE (M4 notu §4.6) ══════════════════════
//  Pozisyon açılışı, kapanışı, ödemesi ve nakit sunucunun (`sk-terminal`
//  maç dalı). Seans içindeki FOCUS COMBO ve POINTS, sunucunun kapanış
//  karnelerinden (`pnlNetUsd`) SAF çekirdekle (`SKLfk.lsaKapanisi`) çizilen
//  ÖNİZLEMEDİR — Server `focusResult` aynı kuralla seans sonunda defterden
//  hesaplar ve sonuç kartı YALNIZ onu yazar.
//
//  ═══ SAAT ═════════════════════════════════════════════════════════════════
//  Bitiş anı yerelde `remainingMs`ten kurulur (sunucu saatiyle cihaz saati
//  farkı taşınmaz). Vade gelince seans REST'ten okunur (`GET` sunucuda
//  bitirir); fiyat yoksa sunucu 60 s bekler — okuma o süre boyunca 2 s
//  arayla tekrarlanır, sonra durur (WS `sk:lfk ended` gelirse hemen).
//

import Combine
import Foundation
import Observation
import SwiftUI

/// Seans içi kapanış defterinin bir satırı (prototip `focus.log`).
struct SKLsaDefterSatiri: Identifiable, Equatable {
    let id: String
    let long: Bool
    let pnlNet: Double
    let kazanc: Bool
    let kombo: Int
    let puan: Int
    let korundu: Bool
}

/// Grafiğin üstündeki kısa afiş (prototip `banner`, 1,8 s).
struct SKLsaAfis: Equatable {
    let id: Int
    let metin: String
    let renk: Color
}

enum SKLsaEylem: Equatable { case long, short, kapat }

@MainActor
@Observable
final class SKLsaViewModel {
    static let ortak = SKLsaViewModel()

    /// Afişin ekranda kalma süresi (prototip 1 800 ms).
    static let afisSuresi: Double = 1.8
    /// Vade sonrası okuma aralığı ve tavanı (Server `FOCUS_OFFLINE_VOID_MS` 60 s + pay).
    static let vadeOkumaAraligi: Double = 2
    static let vadeOkumaTavani = 40

    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    /// 404 — modül bu sunucuda açık değil (bayrak kapalı).
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED`) ⇒
    /// ekran OFFLINE değil onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    private(set) var pazarlar: [SKPazarDTO] = []
    private(set) var esyalar: [SKLsaEsyaDTO] = []
    private(set) var kurul: SKLsaKurulDTO?
    var coin = "BTC"
    var sureS = SKLsaService.sureler[1]

    /// Açık seans (SEANS anı).
    private(set) var seans: SKLsaSeansDTO?
    /// Seansın yerel bitiş anı.
    private(set) var bitis: Date?
    private(set) var pozisyon: SKPozisyonDTO?
    private(set) var defter: [SKLsaDefterSatiri] = []
    private(set) var kombo = 0
    private(set) var puan = 0
    /// Vade geçti, sunucunun sonucu bekleniyor.
    private(set) var kapaniyor = false
    /// Oyuncu "End session"a bastı, sunucunun cevabı bekleniyor.
    private(set) var bitiyor = false
    /// Erken bitiş düşmedi (409 `MARKET_OFFLINE` · ağ): seans AÇIK kalır, tek satır + yeniden dene.
    private(set) var bitisHatasi: SKLsaHatasi?
    /// Biten seans (SONUÇ anı) — sunucunun `result`ı.
    private(set) var sonuc: SKLsaSeansDTO?
    private(set) var mesgul = false
    private(set) var uyari: SKLsaHatasi?
    private(set) var afis: SKLsaAfis?
    /// Parçacık/afiş için eylem satırının ekrandaki yeri (global).
    var eylemAlani: CGRect = .zero

    @ObservationIgnored private let servis = SKLsaService.ortak
    @ObservationIgnored private var abonelikler = Set<AnyCancellable>()
    @ObservationIgnored private var acik = false
    @ObservationIgnored private var afisSayaci = 0
    @ObservationIgnored private var vadeIsi: Task<Void, Never>?
    /// X162: «ben» · «seans» · «pazarlar» yalnız EN SON çıkan okumanın yanıtıyla
    /// yazılır. `ac`'ın tam okuması `openFocus` açıkken çıkıp `bitir`den SONRA
    /// dönünce biten seansı geri kuruyordu (çift sonuç + ses). `bitir` ve POST
    /// cevapları (`baslat`, `guc`) önceki seans okumalarını geçersiz kılar.
    @ObservationIgnored private var sira = SKYanitSirasi()
    /// Önizleme bakiyesi (Server `focusResult` `balance`: stake + Σ pnlNet).
    @ObservationIgnored private var onizlemeBakiye: Double = SKLsaSabitleri.stake
    private var sansli = false
    @ObservationIgnored private var kalpAtisi = -1

    private init() {}

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

    func ac() {
        guard !acik else { return }
        acik = true
        let merkez = RealTimeCenter.shared
        merkez.subscribeSk()
        merkez.skUpdates
            .filter { $0.tur == "sk:lfk" }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] kare in
                MainActor.assumeIsolated { self?.kareGeldi(kare) }
            }
            .store(in: &abonelikler)
        merkez.service.skPositionClosedUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] veri in
                MainActor.assumeIsolated { self?.wsKapanis(veri) }
            }
            .store(in: &abonelikler)
        Task { await yenile() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        abonelikler.removeAll()
        RealTimeCenter.shared.unsubscribeSk()
    }

    /// Tam okuma: takılı eşyalar + açık seans + coin listesi.
    func yenile() async {
        guard servis.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        let n = sira.basla("ben")
        let ns = sira.basla("seans")
        do {
            let ben = try await servis.ben()
            guard sira.yazar("ben", n) else { return }   // X162: arada yeni tam okuma çıktı — o yazar
            esyalar = ben.loadout
            kurul = ben.board
            kapali = false
            hesap = false
            baglanti = .hazir
            if let s = ben.openFocus, s.acik, sira.yazar("seans", ns) {
                seansiKur(s, yeni: seans?.sessionId != s.sessionId)
            }
        } catch {
            guard sira.yazar("ben", n) else { return }
            let h = SKLsaHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            baglanti = .offline
            return
        }
        // Coin listesi terminalin kendi ucundan; düşerse sunucunun dört piyasası
        // (`odakBaslatSchema` enum'u) yerine boş liste değil, eldeki liste kalır.
        let np = sira.basla("pazarlar")
        if let p = try? await servis.pazarlar(), !p.isEmpty, sira.yazar("pazarlar", np) { pazarlar = p }
        #if DEBUG
        probuKur()
        #endif
    }

    // ── HAZIRLIK ──────────────────────────────────────────────────────────

    func baslat() {
        guard seans == nil, !mesgul else { return }
        mesgul = true
        uyari = nil
        let secilen = coin
        Task {
            defer { mesgul = false }
            do {
                let s = try await servis.baslat(sureS: sureS, pazar: secilen, anahtar: UUID().uuidString)
                sira.basla("seans")   // X162: POST cevabı, ondan önce çıkmış her seans okumasından yenidir
                sonuc = nil
                seansiKur(s, yeni: true)
                SKSesCalar.ortak.cal(.wake, kazanc: 0.6)
                soyle(SKLsaMetin.f("lsa.banner.locked", secilen), renk: .rdlVurgu)
            } catch {
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = SKLsaHatasi.sinifla(error)
                baglantiyiDenetle()
            }
        }
    }

    private func seansiKur(_ s: SKLsaSeansDTO, yeni: Bool) {
        seans = s
        bitis = Date().addingTimeInterval(s.remainingMs / 1_000)
        if !s.loadout.isEmpty || esyalar.isEmpty { esyalar = s.loadout }
        coin = s.market
        if yeni {
            pozisyon = nil
            defter = []
            kombo = 0
            puan = 0
            onizlemeBakiye = SKLsaSabitleri.stake
            kalpAtisi = -1
        }
        // Açık odak pozisyonu sunucudan (Server `OdakSeansi.position`): uygulama
        // yeniden açılınca pozisyon kaybolmaz, kapanış aynı `id` ile terminal
        // yolundan gider. Alan yoksa (eski sunucu) ya da null ise eldeki kalır —
        // seans içi kapanışı gözcü/WS (`wsKapanis`) ve `kapandi` işler.
        if let p = s.position, p.status == "OPEN" { pozisyon = p }
        // Yeniden açılışta: Lucky Strike ateşlendiyse ve defter boşsa kurulu sayılır.
        if yeni || defter.isEmpty {
            sansli = s.powers.contains { g in s.loadout.contains { $0.id == g.itemId && $0.active.id == "lucky-strike" } }
        }
        kapaniyor = false
        bitisHatasi = nil
        vadeyiKur()
    }

    // ── SEANS ─────────────────────────────────────────────────────────────

    /// Basış = aksiyon (M1-D §2.6). Açık pozisyon varsa ÖNCE kapanır (prototip
    /// `focusTrade`: yön değişimi ve aynı yöne ikinci basış kapanışla başlar).
    func eylem(_ e: SKLsaEylem) {
        guard let s = seans, !mesgul else { return }
        guard let bitis, bitis > Date() else {
            soyle(SKLsaMetin.t("lsa.banner.timeUp"), renk: .rdlZarar)
            return
        }
        if e == .kapat && pozisyon == nil { return }
        mesgul = true
        uyari = nil
        Task {
            defer { mesgul = false }
            do {
                if let p = pozisyon {
                    let k = try await servis.kapat(p.id)
                    kapandi(k, pozisyonId: p.id)
                    let n1 = sira.basla("seans")
                    if let taze = try? await servis.seans(s.sessionId), taze.acik, sira.yazar("seans", n1) { seans = taze }
                }
                guard e != .kapat, let guncel = seans else { return }
                let nakit = (guncel.bankrollP1x / 100).rounded(.down)
                guard nakit >= 1 else { return }
                let p = try await servis.ac(seans: guncel.sessionId, pazar: guncel.market,
                                            taraf: e == .long ? "long" : "short", teminat: nakit)
                pozisyon = p
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                let n2 = sira.basla("seans")
                if let taze = try? await servis.seans(guncel.sessionId), taze.acik, sira.yazar("seans", n2) { seans = taze }
            } catch {
                let h = SKLsaHatasi.sinifla(error)
                if h == .durumDegisti { pozisyon = nil }
                if h == .seansBitti { soyle(SKLsaMetin.t("lsa.banner.timeUp"), renk: .rdlZarar) }
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = h
                baglantiyiDenetle()
            }
        }
    }

    /// Kapanış karnesi → önizleme kombo/puan + defter satırı + afiş + ses.
    private func kapandi(_ k: SKKapaliIslemDTO, pozisyonId: String) {
        guard pozisyon?.id == pozisyonId else { return }
        pozisyon = nil
        let etki = SKLfk.donanimEtkileri(esyalar.compactMap(\.cekirdek))
        let an = SKM3Istemci.an(k.closedAt) ?? Date()
        let c = SKLfk.lsaKapanisi(kombo: kombo, pnlNet: k.pnlNetUsd, oncekiBakiye: onizlemeBakiye,
                                  kayipKorumaYuzde: etki.kayipKorumaYuzde, kilitli: kilitliMi(an),
                                  puanYuzde: etki.puanYuzde)
        onizlemeBakiye += k.pnlNetUsd
        kombo = c.komboSonra
        puan += c.puan
        defter.insert(SKLsaDefterSatiri(id: k.id, long: k.side == "long", pnlNet: k.pnlNetUsd, kazanc: c.kazanc,
                                        kombo: c.komboSonra, puan: c.puan, korundu: !c.kazanc && !c.kirildi),
                      at: 0)
        if defter.count > 30 { defter.removeLast(defter.count - 30) }
        let nokta = CGPoint(x: eylemAlani.midX, y: eylemAlani.midY)
        if c.kazanc {
            SKSesCalar.ortak.cal(.zap, kazanc: 0.5, perde: 1 + Double(min(c.komboSonra, 10)) / 20)
            SKParcacikHavuzu.ortak.yay(.spark, nokta: nokta, sayi: 16 + c.komboSonra * 4, guc: 1)
            soyle(SKLsaMetin.f("lsa.banner.win", SKLsaMetin.tam(c.puan, dil: AppLocale.paraDili), c.komboSonra), renk: .rdlVurgu)
            if c.komboSonra >= 2 { sansli = false }
        } else if c.kirildi {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.45)
            SKParcacikHavuzu.ortak.yay(.steam, nokta: nokta, sayi: 16, guc: 1)
            soyle(SKLsaMetin.f("lsa.banner.broken", SKSanalDolar.pnl(k.pnlNetUsd, dil: AppLocale.paraDili)), renk: .rdlZarar)
        } else {
            SKSesCalar.ortak.cal(.stamp, kazanc: 0.5)
            soyle(SKLsaMetin.f("lsa.banner.kept", SKSanalDolar.pnl(k.pnlNetUsd, dil: AppLocale.paraDili)), renk: .rdlVeri)
        }
    }

    /// Lock-on güç anından itibaren süresi kadar (Server `focusResult`).
    private func kilitliMi(_ an: Date) -> Bool {
        guard let s = seans else { return false }
        return s.powers.contains { g in
            guard let e = s.loadout.first(where: { $0.id == g.itemId }), e.active.id == "lock-on" else { return false }
            let bas = g.at / 1_000
            return an.timeIntervalSince1970 >= bas && an.timeIntervalSince1970 < bas + e.active.durationMs / 1_000
        }
    }

    /// Lock-on şu an açık mı (rozet).
    func kilitAcik(_ simdi: Date) -> Bool { kilitliMi(simdi) }

    /// Lucky Strike kurulu mu (bir sonraki düşüş zarı; ×2+ kazançta harcanır — Server `focusResult`).
    var sansKurulu: Bool { sansli }

    /// Bir sonraki kazançlı kapanışın düşüş şansı (prototip `nextChance`, ×2'den).
    var siradakiDususSansi: Double {
        let etki = SKLfk.donanimEtkileri(esyalar.compactMap(\.cekirdek))
        let k = SKLfk.odakDusmeKombosu(max(2, kombo + 1))
        return SKLfk.dusmeSansi(kombo: Double(k), bonusYuzde: etki.dusmeYuzde + (sansKurulu ? 100 : 0))
    }

    func gucKullan(_ esya: SKLsaEsyaDTO) {
        guard let s = seans, !mesgul else { return }
        guard esya.odakGucu else {
            soyle(SKLsaMetin.f("lsa.banner.reflexOnly", SKLsaMetin.gucAdi(esya)), renk: .rdlAmber)
            return
        }
        guard !s.powers.contains(where: { $0.itemId == esya.id }) else { return }
        mesgul = true
        Task {
            defer { mesgul = false }
            do {
                let yeni = try await servis.guc(s.sessionId, esya: esya.id)
                sira.basla("seans")   // X162: POST cevabı önceki seans okumalarından yenidir
                seans = yeni
                if esya.active.id == "lucky-strike" { sansli = true }
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.55)
                soyle(SKLsaMetin.gucAdi(esya), renk: .rdlVeri)
            } catch {
                uyari = SKLsaHatasi.sinifla(error)
                baglantiyiDenetle()
            }
        }
    }

    /// Son 10 saniyenin kalp atışı (prototip `heartbeat`, hızlanarak).
    func saniye(_ kalan: Int) {
        guard seans != nil, kalan <= 10, kalan > 0, kalan != kalpAtisi else { return }
        kalpAtisi = kalan
        SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.5, perde: 1 + Double(10 - kalan) * 0.03)
    }

    // ── Erken bitiş (prototip "End session" → `finishFocus`) ───────────────

    /// `POST /sk/lfk/focus/:id/end`: açık pozisyon terminalin kapanış yolundan
    /// canlı fiyatla kapanır, sonuç vade bitişinin AYNI hesabıdır (Server
    /// `odakBitir`). Cevap SONUÇ anına vadeyle aynı yoldan (`bitir`) geçer.
    /// Uç idempotent: vade araya girdiyse de biten seans döner. Fiyat yoksa
    /// (409 `MARKET_OFFLINE`) seans AÇIK kalır — tek satır + yeniden dene.
    /// Onay sorulmaz (prototip tek basışla bitirir).
    func erkenBitir() {
        guard let s = seans, !mesgul, !bitiyor else { return }
        mesgul = true
        bitiyor = true
        uyari = nil
        bitisHatasi = nil
        Task {
            defer {
                mesgul = false
                bitiyor = false
            }
            do {
                let biten = try await servis.bitir(s.sessionId)
                baglanti = .hazir
                if biten.acik {
                    // Sözleşme dışı (sunucu açık seansı 409'la döner) — seans sürer, uydurma sonuç yok.
                    bitisHatasi = .ulasilamadi
                    return
                }
                bitir(biten)
            } catch {
                let h = SKLsaHatasi.sinifla(error)
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                if h == .modulKapali || h == .hesapGerekli {
                    uyari = h
                    baglantiyiDenetle()
                } else {
                    bitisHatasi = h
                }
            }
        }
    }

    // ── Vade · sonuç ─────────────────────────────────────────────────────

    private func vadeyiKur() {
        vadeIsi?.cancel()
        guard let s = seans, let bitis else { return }
        let id = s.sessionId
        vadeIsi = Task { [weak self] in
            let bekle = max(0, bitis.timeIntervalSinceNow) + 0.5
            try? await Task.sleep(for: .seconds(bekle))
            guard !Task.isCancelled else { return }
            self?.kapaniyor = true
            for _ in 0..<Self.vadeOkumaTavani {
                guard !Task.isCancelled, let self else { return }
                if await self.sonucuOku(id) { return }
                try? await Task.sleep(for: .seconds(Self.vadeOkumaAraligi))
            }
        }
    }

    /// Seansı okur; bittiyse SONUÇ'a geçer. Dönüş: bitti mi.
    @discardableResult
    private func sonucuOku(_ id: String) async -> Bool {
        let n = sira.basla("seans")
        do {
            let s = try await servis.seans(id)
            // Sunucu cevap verdi: araya giren bir ağ düşüşü OFFLINE'ı kalıcı bırakmaz.
            baglanti = .hazir
            kapali = false
            hesap = false
            guard !s.acik else {
                if seans?.sessionId == id, sira.yazar("seans", n) { seans = s }
                return false
            }
            bitir(s)
            return true
        } catch {
            // 571 (X133 deseni): vade döngüsü yeniden kurulunca uçuştaki okuma iptal olur — OFFLINE yanıp sönmez.
            if Task.isCancelled { return false }
            uyari = SKLsaHatasi.sinifla(error)
            baglantiyiDenetle()
            return false
        }
    }

    private func bitir(_ s: SKLsaSeansDTO) {
        guard seans?.sessionId == s.sessionId else { return }
        vadeIsi?.cancel()
        sira.basla("seans")   // X162: uçuştaki seans okuması biten seansı geri getirmez
        seans = nil
        bitis = nil
        pozisyon = nil
        kapaniyor = false
        bitisHatasi = nil
        sonuc = s
        Task { await yenile() }   // kurul bu seansla değişti
        if let r = s.result, r.grade == "S" || r.grade == "A", r.voidReason == nil {
            SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
            SKParcacikHavuzu.ortak.yay(.keycap, nokta: CGPoint(x: eylemAlani.midX, y: eylemAlani.midY), sayi: 60, guc: 1.3)
        } else {
            SKSesCalar.ortak.cal(.thock, kazanc: 0.6)
        }
    }

    func sonucuKapat() { sonuc = nil }

    // ── Yayın ─────────────────────────────────────────────────────────────

    /// `sk:lfk {matchId, kind: ended}` — kare bildirimdir; seans REST'ten okunur.
    private func kareGeldi(_ kare: SKYayinKaresi) {
        guard acik, let s = seans, kare.metin("matchId") == s.sessionId, kare.metin("kind") == "ended" else { return }
        Task { await sonucuOku(s.sessionId) }
    }

    /// Gözcü (TP/SL/likidasyon) açık seans pozisyonunu kapattıysa: aynı karne yolu.
    private func wsKapanis(_ veri: Data) {
        guard let p = pozisyon, let k = try? JSONDecoder().decode(SKKapaliIslemDTO.self, from: veri), k.id == p.id else { return }
        kapandi(k, pozisyonId: p.id)
        guard let s = seans else { return }
        let n = sira.basla("seans")
        Task { if let taze = try? await servis.seans(s.sessionId), taze.acik, sira.yazar("seans", n) { seans = taze } }
    }

    // ── Yardımcılar ──────────────────────────────────────────────────────

    /// Uyarı bir BAĞLANTI hatasıysa (adres · oturum · bayrak · ağ) tek satır
    /// değil kökün hâlidir: ekran OFFLINE / "bu sunucuda açık değil" yazar.
    private func baglantiyiDenetle() {
        guard let h = uyari, h.baglantiHatasi else { return }
        kapali = h == .modulKapali
        hesap = h == .hesapGerekli
        baglanti = .offline
        uyari = nil
    }

    private func soyle(_ metin: String, renk: Color) {
        afisSayaci += 1
        let id = afisSayaci
        afis = SKLsaAfis(id: id, metin: metin, renk: renk)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.afisSuresi))
            if self?.afis?.id == id { self?.afis = nil }
        }
    }

    // MARK: - 🔴 SEANS ARGÜMANI (DEBUG-ONLY) — `-sk_lsa_probe oto`
    //
    // Uçtan uca 60 s seansın kanıtı art arda BASIŞLAR ister; bu Mac'te
    // simülatör panelinin dokunuş izni yok ve `xcrun simctl` dokunamaz
    // (emsal `-sk_tekrar_probe`, `-sk_cift_probe`). Argüman oyuncunun
    // basışının koştuğu kodun TA KENDİSİNİ çağırır — `baslat()` · `eylem(_:)`
    // — sunucuya gerçek istek, gerçek fiyat, gerçek sonuç; sahte veri YOK.
    // Takvim (seans başından): +6 s ↑ LONG · +24 s CLOSE · +30 s ↓ SHORT;
    // SHORT açık kalır, vadede sunucu kapatır. Başlangıç, hazırlık karesi
    // için 8 s bekler. ⚠ RELEASE'te bu kod DERLENMEZ.
    //   `erken`          5 dk seans · +6 s ↑ LONG · +20 s END SESSION (açık
    //                    LONG sunucuda canlı fiyatla kapanır → SONUÇ).
    //   `erken-offline`  5 dk seans · +6 s ↑ LONG · +75 s END SESSION (bu
    //                    arada sunucunun fiyat beslemesi kesilir → 409 satırı)
    //                    · +60 s YENİDEN DENE (besleme geri geldi → SONUÇ).
    #if DEBUG
    @ObservationIgnored private var probeKuruldu = false

    func probuKur() {
        let a = ProcessInfo.processInfo.arguments
        guard !probeKuruldu, let ix = a.firstIndex(of: "-sk_lsa_probe"), ix + 1 < a.count else { return }
        let kip = a[ix + 1]
        guard ["oto", "erken", "erken-offline"].contains(kip) else { return }
        probeKuruldu = true
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(8))
            guard let self, self.baglanti == .hazir, self.seans == nil else { return }
            self.coin = "BTC"
            if kip == "oto" {
                self.sureS = SKLsaService.sureler[0]
                self.baslat()
                for (an, e) in [(6.0, SKLsaEylem.long), (18, .kapat), (6, .short)] {
                    try? await Task.sleep(for: .seconds(an))
                    self.eylem(e)
                }
                return
            }
            self.sureS = SKLsaService.sureler[2]
            self.baslat()
            try? await Task.sleep(for: .seconds(6))
            self.eylem(.long)
            let bitisler: [Double] = kip == "erken" ? [20] : [75, 60]
            for an in bitisler {
                try? await Task.sleep(for: .seconds(an))
                guard self.seans != nil else { return }
                self.erkenBitir()
            }
        }
    }
    #endif

    /// Seansın canlı öz sermayesi: maç nakdi + açık pozisyonun kapanış değeri
    /// (`ozSermaye` önizleme, `SKPerpsKotasyon`). Fiyat yoksa nakit + teminat.
    func ozSermaye(isaret: SKPozisyonIsareti?) -> Double? {
        guard let s = seans else { return nil }
        let nakit = s.bankrollP1x / 100
        guard let p = pozisyon else { return nakit }
        return nakit + (isaret?.ozSermaye ?? p.collateralUsd)
    }
}
