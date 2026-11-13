//
//  SKArenaViewModel.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA düellosunun durumu (I5-d)
//
//  ═══ DÖRT AN (prototip `ArenaDuel.tsx`) ═══════════════════════════════════
//  HAZIRLIK (süre 1/3/5 dk · bankrol · batarya · FIND AN OPPONENT) → KUYRUK
//  (gerçek bekleme, gerçek ELO penceresi, aynı süreyi bekleyen GERÇEK oyuncu
//  sayısı, LEAVE; 10 dk'da sunucu düşürür) → DÜELLO (halka saat, iki PnL
//  çubuğu, ↑ LONG · CLOSE · ↓ SHORT, pes et 2,5 s kurma) → SONUÇ (VICTORY ·
//  DRAW · DEFEAT · FORFEIT; ELO Δ, gold, puan — SUNUCUNUN `result`ı; VOID =
//  iade satırı).
//
//  ═══ BOT YOK (M4 notu §9 D6) ═════════════════════════════════════════════
//  Rakip yalnız sunucunun eşleştirdiği gerçek oyuncudur. Kuyruk boşsa ekran
//  gerçek sayıyı ve gerçek bekleme süresini yazar; sahte rakip üretilmez.
//
//  ═══ WS (§4.3 · §6) ═══════════════════════════════════════════════════════
//  Görünürken `sk` konusu (kuyruk karesi kişiye gelir) + maç odası
//  `sk:match:<id>`; kaybolurken çıkılır. Kare veri TAŞIMAZ (`{matchId, kind}`):
//  `tick` gelince düello REST'ten okunur — TEK UÇUŞTA, birleştirilmiş (uçuş
//  sürerken gelen tikler tek bir ek okumaya iner) → en çok 1 okuma/s.
//  Kuyrukta oyuncu sayısı yalnız kendi karemizle değişmez (başkası girer):
//  sırada beklerken 5 s'de bir `GET /queue` (REST, WS değil).
//

import Combine
import Foundation
import Observation
import SwiftUI

/// Grafiğin üstündeki kısa afiş (prototip toast/banner, 1,8 s).
struct SKArenaAfis: Equatable {
    let id: Int
    let metin: String
    let renk: Color
}

enum SKArenaEylem: Equatable { case long, short, kapat }

@MainActor
@Observable
final class SKArenaViewModel {
    static let ortak = SKArenaViewModel()

    static let afisSuresi: Double = 1.8
    /// Prototip `INTRO_MS` — VS perdesi.
    static let girisSuresi: Double = 2.4
    /// Prototip `FORFEIT_ARM_MS` — ilk basış kurar, 2,5 s içinde ikincisi pes eder.
    static let pesKurmaSuresi: Double = 2.5
    /// Sıradayken kuyruk sayısının okunma aralığı (s).
    static let kuyrukOkumaAraligi: Double = 5
    /// Vade sonrası okuma aralığı ve tavanı (Server kopuş VOID 60 s + pay).
    static let vadeOkumaAraligi: Double = 2
    static let vadeOkumaTavani = 40

    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    /// 404 — modül bu sunucuda açık değil (bayrak kapalı).
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED`) ⇒
    /// ekran OFFLINE değil onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    private(set) var derece: SKArenaDereceDTO?
    private(set) var gecmis: [SKArenaDuelloGecmisiDTO] = []
    private(set) var kurul: SKArenaKurulDTO?
    /// LEAGUE · AROUND YOU (sunucunun satırları; okunamadıysa nil → kart çizilmez).
    private(set) var ligCevresi: SKArenaLigCevresiDTO?
    /// Sıradaki düellonun piyasası (sunucu rotasyonu; oyuncu seçmez — S5-c G6).
    private(set) var piyasa = "BTC"
    var sureS = SKArenaService.sureler[1]

    /// KUYRUK anı.
    private(set) var kuyruk: SKArenaKuyrukDTO?
    /// Kuyruk okumasının yerel anı (bekleme saniyesi bundan ilerler).
    private(set) var kuyrukOkundu: Date?
    /// DÜELLO anı.
    private(set) var duello: SKArenaDuelloDTO?
    private(set) var bitis: Date?
    /// VS perdesinin bitişi.
    private(set) var girisBitis: Date?
    /// SONUÇ anı — biten düellonun son görünümü.
    private(set) var sonuc: SKArenaDuelloDTO?
    /// Vade geçti, sunucunun sonucu bekleniyor.
    private(set) var kapaniyor = false
    private(set) var mesgul = false
    private(set) var uyari: SKArenaHatasi?
    /// Pes etme düşmedi (`MATCH_BUSY` · fiyat yok · ağ): maç açık, tuş "yeniden dene".
    private(set) var pesHatasi: SKArenaHatasi?
    private(set) var pesKuruldu: Date?
    private(set) var afis: SKArenaAfis?
    var eylemAlani: CGRect = .zero

    @ObservationIgnored private let servis = SKArenaService.ortak
    @ObservationIgnored private var abonelikler = Set<AnyCancellable>()
    @ObservationIgnored private var acik = false
    @ObservationIgnored private var odadaki: String?
    @ObservationIgnored private var afisSayaci = 0
    @ObservationIgnored private var okumaUcusta = false
    @ObservationIgnored private var bekleyenOkuma = false
    /// X162: «ben» · «kuyruk» · «duello» · «kurul» · «lig» yalnız EN SON çıkan
    /// okumanın yanıtıyla yazılır. `ac`, `matched` karesi, `bitir`, kuyruk düşüşü
    /// tam okumayı üst üste çıkarır; eşleşmeden ÖNCE çıkmış geç yanıt (`inQueue`)
    /// canlı düello sürerken kuyruk yoklamasını yeniden kuruyordu. `bitir` düello
    /// okumalarını geçersiz kılar: `eylem`in geç okuması biten maçı geri getirmez.
    @ObservationIgnored private var sira = SKYanitSirasi()
    @ObservationIgnored private var vadeIsi: Task<Void, Never>?
    @ObservationIgnored private var kuyrukIsi: Task<Void, Never>?
    @ObservationIgnored private var kalpAtisi = -1

    private init() {}

    // ── Yaşam döngüsü (görünürken abone, kaybolurken çık — §4.3) ─────────

    func ac() {
        guard !acik else { return }
        acik = true
        let merkez = RealTimeCenter.shared
        merkez.subscribeSk()
        merkez.skUpdates
            .filter { $0.tur == "sk:arena" }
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
        if let d = duello, d.canli { odayaGir(d.id) }
        Task { await yenile() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        abonelikler.removeAll()
        odadanCik()
        // 571b: iptal edilen tutamaç `nil`e çekilir (Royale `lobiIsi` emsali) — dolu kalsaydı `kuyruguKur`daki
        // `guard kuyrukIsi == nil` ekrana dönüşte kuyruk yoklamasını bir daha hiç başlatmazdı.
        kuyrukIsi?.cancel()
        kuyrukIsi = nil
        vadeIsi?.cancel()
        vadeIsi = nil
        RealTimeCenter.shared.unsubscribeSk()
    }

    private func odayaGir(_ id: String) {
        guard acik, odadaki != id else { return }
        odadanCik()
        odadaki = id
        RealTimeCenter.shared.subscribeSkOda(id)
    }

    private func odadanCik() {
        guard let o = odadaki else { return }
        odadaki = nil
        RealTimeCenter.shared.unsubscribeSkOda(o)
    }

    /// Tam okuma: derece + kuyruk + canlı düello + geçmiş + kurul.
    func yenile() async {
        guard servis.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        let n = sira.basla("ben")
        let nk = sira.basla("kuyruk")
        do {
            let ben = try await servis.ben()
            guard sira.yazar("ben", n) else { return }   // X162: arada yeni tam okuma çıktı — o yazar
            derece = ben.rating
            gecmis = ben.history.duels
            piyasa = ben.queue.market
            kapali = false
            hesap = false
            baglanti = .hazir
            if let id = ben.duelId {
                kuyruguBirak()
                if duello?.id != id { await duelloyuOku(id, yeni: true) }
            } else if sira.yazar("kuyruk", nk) {
                kuyruguKur(ben.queue.inQueue ? ben.queue : nil)
            }
        } catch {
            // 571 (X133 deseni): iptal edilen görev bir düşüş değil — hâle ve son cevaba dokunmaz (OFFLINE yalan olur).
            if Task.isCancelled { return }
            guard sira.yazar("ben", n) else { return }
            let h = SKArenaHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            baglanti = .offline
            return
        }
        let nkr = sira.basla("kurul")
        if let k = try? await servis.kurul(), sira.yazar("kurul", nkr) { kurul = k }
        let nl = sira.basla("lig")
        if let l = try? await servis.lig(), sira.yazar("lig", nl) { ligCevresi = l }
        #if DEBUG
        probuKur()
        #endif
    }

    // ── HAZIRLIK → KUYRUK ─────────────────────────────────────────────────

    func rakipBul() {
        let sure = sureS
        kuyrugaGir { try await self.servis.kuyrugaGir(sureS: sure) }
    }

    /// REMATCH: biten düellonun piyasası + süresiyle aynı gerçek kuyruk (Server `rovans`).
    func rovans(_ duelId: String) {
        kuyrugaGir { try await self.servis.rovans(duelId) }
    }

    private func kuyrugaGir(_ istek: @escaping () async throws -> SKArenaKuyrukDTO) {
        guard duello == nil, kuyruk == nil, !mesgul else { return }
        mesgul = true
        uyari = nil
        Task {
            defer { mesgul = false }
            do {
                let nk = sira.basla("kuyruk")
                let q = try await istek()
                sonuc = nil
                if sira.yazar("kuyruk", nk) { kuyruguKur(q) }
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.6)
            } catch {
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = SKArenaHatasi.sinifla(error)
                baglantiyiDenetle()
                // ARENA_BUSY: süren bir maç var → onu aç.
                if uyari == .mesgul { await yenile() }
            }
        }
    }

    func kuyruktanCik() {
        guard kuyruk != nil, !mesgul else { return }
        mesgul = true
        Task {
            defer { mesgul = false }
            do {
                try await servis.kuyruktanCik()
                sira.basla("kuyruk")   // X162: uçuştaki kuyruk okuması çıkılan sırayı geri getirmez
                kuyruguKur(nil)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.5)
            } catch {
                uyari = SKArenaHatasi.sinifla(error)
                baglantiyiDenetle()
            }
        }
    }

    private func kuyruguKur(_ q: SKArenaKuyrukDTO?) {
        if let q { piyasa = q.market }
        guard let q, q.inQueue else {
            kuyruguBirak()
            return
        }
        kuyruk = q
        kuyrukOkundu = Date()
        if let s = q.durationS { sureS = s }
        guard kuyrukIsi == nil else { return }
        kuyrukIsi = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Self.kuyrukOkumaAraligi))
                guard !Task.isCancelled, let self, self.kuyruk != nil else { return }
                await self.kuyruguOku()
            }
        }
    }

    private func kuyruguBirak() {
        kuyruk = nil
        kuyrukOkundu = nil
        kuyrukIsi?.cancel()
        kuyrukIsi = nil
    }

    private func kuyruguOku() async {
        let n = sira.basla("kuyruk")
        do {
            let q = try await servis.kuyruk()
            // X162: arada yeni kuyruk okuması/kararı çıktıysa ya da düello başladıysa bu yanıt eskidir.
            guard sira.yazar("kuyruk", n), duello == nil else { return }
            if q.inQueue {
                kuyruguKur(q)
            } else {
                // Sıradan düştük: eşleşme (canlı maç) ya da 10 dk düşmesi.
                kuyruguBirak()
                // 571: `kuyruguBirak` bu döngünün KENDİ görevini iptal etti — tam okuma aynı görevde koşsaydı isteği
                // iptal edilir, eşleşen oyuncu düello yerine OFFLINE görürdü. Okuma kendi görevinde koşar.
                Task { await self.yenile() }
            }
        } catch {
            // 571 (X133 deseni): iptal edilen yoklama bir düşüş değil — uyarıya ve bağlantı hâline dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("kuyruk", n) else { return }
            uyari = SKArenaHatasi.sinifla(error)
            baglantiyiDenetle()
        }
    }

    /// Sırada geçen gerçek süre (sunucunun okuduğu + yerelde geçen).
    func beklenen(_ simdi: Date) -> Int {
        guard let q = kuyruk, let okundu = kuyrukOkundu else { return 0 }
        return (q.waitedSeconds ?? 0) + max(0, Int(simdi.timeIntervalSince(okundu)))
    }

    // ── DÜELLO ────────────────────────────────────────────────────────────

    private func duelloyuOku(_ id: String, yeni: Bool) async {
        let n = sira.basla("duello")
        do {
            let d = try await servis.duello(id)
            guard sira.yazar("duello", n) else { return }
            duelloyuKur(d, yeni: yeni)
        } catch {
            // 571 (X133 deseni): iptal edilen okuma bir düşüş değil — uyarıya ve bağlantı hâline dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("duello", n) else { return }
            uyari = SKArenaHatasi.sinifla(error)
            baglantiyiDenetle()
        }
    }

    private func duelloyuKur(_ d: SKArenaDuelloDTO, yeni: Bool) {
        guard d.canli else {
            bitir(d)
            return
        }
        let ilk = duello?.id != d.id
        duello = d
        bitis = Date().addingTimeInterval(d.remainingMs / 1_000)
        piyasa = d.market
        if ilk {
            sonuc = nil
            pesHatasi = nil
            pesKuruldu = nil
            kapaniyor = false
            kalpAtisi = -1
            if yeni {
                girisBitis = Date().addingTimeInterval(Self.girisSuresi)
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.7)
                SKSesCalar.ortak.cal(.clang, kazanc: 0.45, perde: 0.9)
            }
        }
        odayaGir(d.id)
        vadeyiKur()
    }

    /// `tick` → tek uçuşta okuma; uçuş sürerken gelenler tek ek okumaya iner.
    private func tikOku() {
        guard let d = duello else { return }
        if okumaUcusta {
            bekleyenOkuma = true
            return
        }
        okumaUcusta = true
        Task {
            defer {
                okumaUcusta = false
                if bekleyenOkuma {
                    bekleyenOkuma = false
                    tikOku()
                }
            }
            let n = sira.basla("duello")
            guard let taze = try? await servis.duello(d.id), sira.yazar("duello", n), duello?.id == taze.id else { return }
            duelloyuKur(taze, yeni: false)
        }
    }

    var girisSuruyor: Bool { (girisBitis ?? .distantPast) > Date() }

    /// Basış = aksiyon (M1-D §2.6). Açık pozisyon varsa ÖNCE kapanır
    /// (prototip `duelTrade`: yön değişimi kapanışla başlar).
    func eylem(_ e: SKArenaEylem) {
        guard let d = duello, !mesgul, !girisSuruyor else { return }
        guard let bitis, bitis > Date() else { return }
        let poz = d.you.position
        if e == .kapat && poz == nil { return }
        if e == .long && poz?.side == "long" { return }
        if e == .short && poz?.side == "short" { return }
        mesgul = true
        uyari = nil
        Task {
            defer { mesgul = false }
            do {
                if let p = poz {
                    let k = try await servis.kapat(p.id)
                    kapandi(k)
                }
                let n1 = sira.basla("duello")
                var guncel = (try? await servis.duello(d.id)) ?? d
                if guncel.canli, sira.yazar("duello", n1) { duelloyuKur(guncel, yeni: false) }
                guard e != .kapat, guncel.canli else { return }
                let nakit = guncel.you.cashUsd.rounded(.down)
                guard nakit >= 1 else { return }
                _ = try await servis.ac(mac: guncel.id, pazar: guncel.market,
                                        taraf: e == .long ? "long" : "short", teminat: nakit)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                let n2 = sira.basla("duello")
                guncel = (try? await servis.duello(d.id)) ?? guncel
                if sira.yazar("duello", n2) { duelloyuKur(guncel, yeni: false) }
            } catch {
                let h = SKArenaHatasi.sinifla(error)
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = h
                baglantiyiDenetle()
                // MATCH_OVER: maç bitti — sonucu oku (uydurma yok).
                if h == .macBitti || h == .durumDegisti { tikOku() }
            }
        }
    }

    private func kapandi(_ k: SKKapaliIslemDTO) {
        let nokta = CGPoint(x: eylemAlani.midX, y: eylemAlani.midY)
        if k.pnlNetUsd >= 0 {
            SKSesCalar.ortak.cal(.zap, kazanc: 0.45)
            SKParcacikHavuzu.ortak.yay(.spark, nokta: nokta, sayi: 14, guc: 0.8)
        } else {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.45)
            SKParcacikHavuzu.ortak.yay(.steam, nokta: nokta, sayi: 14, guc: 0.8)
        }
        soyle(SKSanalDolar.pnl(k.pnlNetUsd, dil: AppLocale.paraDili), renk: skParaYonRengi(k.pnlNetUsd))
    }

    /// İlk basış kurar, 2,5 s içinde ikincisi pes eder (prototip `forfeit`).
    /// `MATCH_BUSY`ta tuş "yeniden dene" olur: tek basış yeniden gönderir.
    func pesEt() {
        guard let d = duello, !mesgul else { return }
        let simdi = Date()
        if pesHatasi == nil {
            if pesKuruldu.map({ simdi.timeIntervalSince($0) >= Self.pesKurmaSuresi }) ?? true {
                pesKuruldu = simdi
                SKSesCalar.ortak.cal(.thock, kazanc: 0.35, perde: 0.8)
                return
            }
        }
        pesKuruldu = nil
        mesgul = true
        Task {
            defer { mesgul = false }
            do {
                let son = try await servis.pesEt(d.id)
                pesHatasi = nil
                bitir(son)
            } catch {
                let h = SKArenaHatasi.sinifla(error)
                if h == .macBitti {
                    pesHatasi = nil
                    tikOku()
                } else {
                    pesHatasi = h
                    baglantiyiDenetleHata(h)
                }
            }
        }
    }

    func pesKurulu(_ simdi: Date) -> Bool {
        pesKuruldu.map { simdi.timeIntervalSince($0) < Self.pesKurmaSuresi } ?? false
    }

    /// Son 10 saniyenin kalp atışı (prototip `heartbeat`, hızlanarak).
    func saniye(_ kalan: Int) {
        guard duello != nil, kalan <= 10, kalan > 0, kalan != kalpAtisi else { return }
        kalpAtisi = kalan
        SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.5, perde: 1 + Double(10 - kalan) * 0.03)
    }

    /// Vade gelince sunucu bitirir (worker 1 s tik); fiyat yoksa 60 s bekler.
    private func vadeyiKur() {
        vadeIsi?.cancel()
        guard let d = duello, let bitis else { return }
        let id = d.id
        vadeIsi = Task { [weak self] in
            let bekle = max(0, bitis.timeIntervalSinceNow) + 1
            try? await Task.sleep(for: .seconds(bekle))
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.kapaniyor = true }
            for _ in 0..<Self.vadeOkumaTavani {
                guard !Task.isCancelled, let self, self.duello?.id == id else { return }
                if let d = try? await self.servis.duello(id), !d.canli {
                    self.bitir(d)
                    return
                }
                try? await Task.sleep(for: .seconds(Self.vadeOkumaAraligi))
            }
        }
    }

    // ── SONUÇ ─────────────────────────────────────────────────────────────

    private func bitir(_ d: SKArenaDuelloDTO) {
        vadeIsi?.cancel()
        sira.basla("duello")   // X162: uçuştaki düello okuması biten maçı geri getirmez
        let oncekiAyni = sonuc?.id == d.id
        duello = nil
        bitis = nil
        girisBitis = nil
        kapaniyor = false
        pesKuruldu = nil
        pesHatasi = nil
        sonuc = d
        odadanCik()
        guard !oncekiAyni else { return }
        switch d.result?.outcome {
        case "win":
            SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
            SKParcacikHavuzu.ortak.yay(.keycap, nokta: CGPoint(x: eylemAlani.midX, y: eylemAlani.midY), sayi: 70, guc: 1.4)
        case "loss": SKSesCalar.ortak.cal(.hiss, kazanc: 0.6)
        default: SKSesCalar.ortak.cal(.thock, kazanc: 0.6)
        }
        Task { await yenile() }   // derece, geçmiş, kurul bu maçla değişti
    }

    func sonucuKapat() { sonuc = nil }

    // ── WS ────────────────────────────────────────────────────────────────

    private func kareGeldi(_ kare: SKYayinKaresi) {
        guard acik, let mac = kare.metin("matchId"), let tur = kare.metin("kind") else { return }
        if let d = duello, mac == d.id {
            switch tur {
            case "tick": tikOku()
            case "ended": Task { await duelloyuOku(d.id, yeni: false) }
            default: break
            }
            return
        }
        // Kuyruk karesi (`queue-<süre>`) ya da kişiye gelen `matched`.
        if mac.hasPrefix("queue-") {
            Task { await kuyruguOku() }
        } else if tur == "matched" {
            Task { await yenile() }
        }
    }

    /// Gözcü (TP/SL/likidasyon) maç pozisyonunu kapattıysa: görünüm yeniden okunur.
    private func wsKapanis(_ veri: Data) {
        guard let p = duello?.you.position,
              let k = try? JSONDecoder().decode(SKKapaliIslemDTO.self, from: veri), k.id == p.id else { return }
        kapandi(k)
        tikOku()
    }

    // ── Yardımcılar ──────────────────────────────────────────────────────

    private func baglantiyiDenetle() {
        guard let h = uyari, h.baglantiHatasi else { return }
        kapali = h == .modulKapali
        hesap = h == .hesapGerekli
        baglanti = .offline
        uyari = nil
    }

    private func baglantiyiDenetleHata(_ h: SKArenaHatasi) {
        guard h == .modulKapali || h == .hesapGerekli else { return }
        kapali = h == .modulKapali
        hesap = h == .hesapGerekli
        baglanti = .offline
    }

    private func soyle(_ metin: String, renk: Color) {
        afisSayaci += 1
        let id = afisSayaci
        afis = SKArenaAfis(id: id, metin: metin, renk: renk)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.afisSuresi))
            if self?.afis?.id == id { self?.afis = nil }
        }
    }

    // MARK: - 🔴 MAÇ ARGÜMANI (DEBUG-ONLY) — `-sk_arena_probe duel`

    #if DEBUG
    @ObservationIgnored private var probeKuruldu = false

    /// Simülatörde dokunuş yok (emsal `-sk_lsa_probe`): argüman gerçek
    /// `rakipBul()` / `eylem()` yolunu çağırır — sunucuya giden istek, oyuncunun
    /// basışıyla aynıdır. `-sk_arena_probe duel <long|short>` (varsayılan long):
    /// 60 s kuyruğa girer, eşleşince VS perdesinden sonra o yönde açar.
    func probuKur() {
        let a = ProcessInfo.processInfo.arguments
        guard !probeKuruldu, let ix = a.firstIndex(of: "-sk_arena_probe"), ix + 1 < a.count,
              a[ix + 1] == "duel" else { return }
        probeKuruldu = true
        let yon: SKArenaEylem = (ix + 2 < a.count && a[ix + 2] == "short") ? .short : .long
        print("[skArenaProbe] duel kuruldu yön=\(yon)")
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard let self else { return }
            if self.duello == nil && self.kuyruk == nil {
                self.sureS = 60
                self.rakipBul()
            }
            for _ in 0..<300 {
                try? await Task.sleep(for: .seconds(1))
                if let d = self.duello, !self.girisSuruyor, d.you.position == nil, !self.mesgul {
                    print("[skArenaProbe] eşleşti mac=\(d.id) → \(yon)")
                    self.eylem(yon)
                    return
                }
            }
        }
    }
    #endif
}
