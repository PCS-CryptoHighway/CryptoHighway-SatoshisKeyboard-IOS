//
//  SKArenaRoyaleViewModel.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA royale'sinin durumu (I5-d)
//
//  ═══ DÖRT AN (prototip `ArenaRoyale.tsx`) ═════════════════════════════════
//  LOBİ (saat hizalı 10 dk slotu; GERÇEK koltuk sayısı `seatCount/seatsMax`,
//  GERÇEK geri sayım `startsInMs`; JOIN · LEAVE) → CANLI (her 60 s en düşük
//  PnL çıkar; sıralı koltuklar, `nextOutAt`, kendi pozisyon, ↑ · CLOSE · ↓)
//  → SONUÇ (yer, gold, puan, kozmetik nadirlik — sunucunun satırı) ·
//  İPTAL (başlangıçta < 2 gerçek koltuk → CANCELLED, bankrol + batarya iade;
//  M4 notu §9 D6).
//
//  ═══ BOT YOK ══════════════════════════════════════════════════════════════
//  Prototipin `royaleBots`u taşınmadı: koltuklar yalnız sunucunun satırları.
//  Boş koltuk "open seat" olarak çizilir; sayı uydurulmaz.
//
//  ═══ WS + OKUMA ═══════════════════════════════════════════════════════════
//  Oturduysan maç odası `sk:match:<royaleId>` (görünürken; kaybolurken çık):
//  `tick` → tek uçuşta okuma (≤ 1/s), `royale_lobby` · `royale_out` ·
//  `ended` · `royale_cancelled` → okuma. Oturmadıysan oda yok — lobideki
//  gerçek koltuk sayısı 5 s'de bir `GET /royale` ile (REST).
//

import Combine
import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class SKArenaRoyaleViewModel {
    static let ortak = SKArenaRoyaleViewModel()

    static let afisSuresi: Double = 1.8
    /// Lobi okuma aralığı (s) — oturmadıyken ya da başlangıç yaklaşırken.
    static let lobiOkumaAraligi: Double = 5

    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED`) ⇒
    /// ekran OFFLINE değil onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    /// Sonraki slot (LOBİ anı).
    private(set) var durum: SKArenaRoyaleDurumuDTO?
    private(set) var durumOkundu: Date?
    /// Oturduğun / izlediğin royale.
    private(set) var royale: SKArenaRoyaleDTO?
    private(set) var royaleOkundu: Date?
    private(set) var gecmis: [SKArenaRoyaleGecmisiDTO] = []
    private(set) var mesgul = false
    private(set) var uyari: SKArenaHatasi?
    private(set) var afis: SKArenaAfis?
    /// Son elenmede yanıp sönen koltuklar (prototip `flash`, 1,2 s).
    private(set) var parlayan: Set<String> = []
    var eylemAlani: CGRect = .zero

    @ObservationIgnored private let servis = SKArenaService.ortak
    @ObservationIgnored private var abonelikler = Set<AnyCancellable>()
    @ObservationIgnored private var acik = false
    @ObservationIgnored private var odadaki: String?
    @ObservationIgnored private var afisSayaci = 0
    @ObservationIgnored private var okumaUcusta = false
    @ObservationIgnored private var bekleyenOkuma = false
    /// X162: «royale» · «durum» · «gecmis» yalnız EN SON çıkan okumanın yanıtıyla
    /// yazılır. Tik, WS karesi, `eylem`, `katil` aynı royale'yi üst üste okur;
    /// DONE'dan sonra geç dönen LIVE tik okuması ekranı LIVE'da bırakıyordu
    /// (lobi döngüsü LIVE'da yoklamaz → takılı). `ayril`/`lobiyeDon` önceki
    /// okumaları geçersiz kılar: eski yoklama terk edilen koltuğu geri getirmez.
    @ObservationIgnored private var sira = SKYanitSirasi()
    @ObservationIgnored private var lobiIsi: Task<Void, Never>?
    @ObservationIgnored private var kalpAtisi = -1

    private init() {}

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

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
        if let r = royale, r.status == "LOBBY" || r.status == "LIVE" { odayaGir(r.id) }
        lobiyiKur()
        Task { await yenile() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        abonelikler.removeAll()
        odadanCik()
        lobiIsi?.cancel()
        lobiIsi = nil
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

    private func lobiyiKur() {
        lobiIsi?.cancel()
        lobiIsi = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Self.lobiOkumaAraligi))
                guard !Task.isCancelled, let self else { return }
                // Canlı royale tikle okunur; lobide (ya da başlangıç anında) yoklanır.
                if self.royale?.status != "LIVE" { await self.durumuOku() }
            }
        }
    }

    func yenile() async {
        guard servis.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        let n = sira.basla("gecmis")
        do {
            let ben = try await servis.ben()
            guard sira.yazar("gecmis", n) else { return }   // X162: arada yeni okuma çıktı — o yazar
            gecmis = ben.history.royales
        } catch {
            guard sira.yazar("gecmis", n) else { return }
            let h = SKArenaHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            baglanti = .offline
            return
        }
        await durumuOku()
        #if DEBUG
        probuKur()
        #endif
    }

    private func durumuOku() async {
        let n = sira.basla("durum")
        do {
            let d = try await servis.royaleDurumu()
            guard sira.yazar("durum", n) else { return }   // X162: eski yoklama koltuğu geri getirmez
            durum = d
            durumOkundu = Date()
            kapali = false
            hesap = false
            baglanti = .hazir
            if let id = d.current {
                if royale?.id != id || royale?.status == "LOBBY" { await royaleyiOku(id) }
            } else if let r = royale, r.status == "LOBBY" || r.status == "LIVE" {
                // Koltuk artık aktif değil: royale bitti/iptal oldu ya da elendik — son hâli oku.
                await royaleyiOku(r.id)
            }
        } catch {
            // 571 (X133 deseni): lobi döngüsü durdurulunca uçuştaki okuma iptal olur — bağlantı hâline dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("durum", n) else { return }
            let h = SKArenaHatasi.sinifla(error)
            if h.baglantiHatasi {
                kapali = h == .modulKapali
                hesap = h == .hesapGerekli
                baglanti = .offline
            }
        }
    }

    private func royaleyiOku(_ id: String) async {
        let n = sira.basla("royale")
        guard let r = try? await servis.royale(id), sira.yazar("royale", n) else { return }
        royaleyiKur(r)
    }

    private func royaleyiKur(_ r: SKArenaRoyaleDTO) {
        let onceki = royale?.id == r.id ? royale : nil
        royale = r
        royaleOkundu = Date()
        if r.status == "LOBBY" || r.status == "LIVE" {
            odayaGir(r.id)
        } else {
            odadanCik()
        }
        guard let onceki else { return }
        // Başlangıç, her elenme ve bitiş bir afiş + ses alır (prototip).
        if onceki.status == "LOBBY" && r.status == "LIVE" {
            SKSesCalar.ortak.cal(.clang, kazanc: 0.6, perde: 0.85)
            SKSesCalar.ortak.cal(.whoosh, kazanc: 0.6)
            soyle(SKArenaMetin.t("arena.royale.banner.live"), renk: .rdlVurgu)
            return
        }
        if r.status == "CANCELLED" && onceki.status != "CANCELLED" {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.5)
            Task { await yenile() }
            return
        }
        let eskiCikan = Set(onceki.seats.filter(\.out).map(\.userId))
        let yeniCikan = r.seats.filter { $0.out && !eskiCikan.contains($0.userId) }
        guard !yeniCikan.isEmpty else { return }
        parlayan = Set(yeniCikan.map(\.userId))
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(1.2))
            self?.parlayan = []
        }
        if let ben = yeniCikan.first(where: \.you) {
            SKSesCalar.ortak.cal(.clang, kazanc: 0.6, perde: 0.7)
            soyle(SKArenaMetin.f("arena.royale.banner.youOut", SKArenaMetin.sira(ben.place ?? r.seatCount)), renk: .rdlZarar)
        } else if let c = yeniCikan.last {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.3, perde: 1.4)
            soyle(SKArenaMetin.f("arena.royale.banner.out", c.handle, SKArenaMetin.sira(c.place ?? 0)), renk: .rdlVurgu)
        }
        if r.status == "DONE" {
            if r.you?.place == 1 {
                SKSesCalar.ortak.cal(.chime, kazanc: 0.9)
                SKParcacikHavuzu.ortak.yay(.keycap, nokta: CGPoint(x: eylemAlani.midX, y: eylemAlani.midY), sayi: 90, guc: 1.5)
            } else {
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.5)
            }
            Task { await yenile() }
        }
    }

    private func tikOku() {
        guard let r = royale else { return }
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
            let n = sira.basla("royale")
            guard let taze = try? await servis.royale(r.id), sira.yazar("royale", n), royale?.id == taze.id else { return }
            royaleyiKur(taze)
        }
    }

    // ── LOBİ ──────────────────────────────────────────────────────────────

    func katil() {
        guard !mesgul else { return }
        mesgul = true
        uyari = nil
        Task {
            defer { mesgul = false }
            do {
                let n = sira.basla("royale")
                let r = try await servis.royaleKatil()
                guard sira.yazar("royale", n) else { await durumuOku(); return }
                royale = nil
                royaleyiKur(r)
                SKSesCalar.ortak.cal(.stamp, kazanc: 0.6)
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.5)
                await durumuOku()
            } catch {
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = SKArenaHatasi.sinifla(error)
                baglantiyiDenetle()
            }
        }
    }

    func ayril() {
        guard !mesgul else { return }
        mesgul = true
        uyari = nil
        Task {
            defer { mesgul = false }
            do {
                _ = try await servis.royaleAyril()
                SKSesCalar.ortak.cal(.thock, kazanc: 0.5)
                odadanCik()
                royale = nil
                sira.basla("royale")   // X162: uçuştaki royale okuması terk edilen masayı geri getirmez
                await durumuOku()
                let n = sira.basla("gecmis")
                if let ben = try? await servis.ben(), sira.yazar("gecmis", n) { gecmis = ben.history.royales }
            } catch {
                uyari = SKArenaHatasi.sinifla(error)
                baglantiyiDenetle()
            }
        }
    }

    /// Biten/iptal royale'den lobiye dön (prototip "BACK TO THE LOBBY").
    func lobiyeDon() {
        odadanCik()
        royale = nil
        sira.basla("royale")   // X162: uçuştaki royale okuması lobiden sonra yazmaz
        Task { await durumuOku() }
    }

    // ── CANLI ─────────────────────────────────────────────────────────────

    func eylem(_ e: SKArenaEylem) {
        guard let r = royale, r.status == "LIVE", let ben = r.you, !ben.out, !mesgul else { return }
        let poz = ben.position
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
                let n1 = sira.basla("royale")
                var guncel = (try? await servis.royale(r.id)) ?? r
                if sira.yazar("royale", n1) { royaleyiKur(guncel) }
                guard e != .kapat, guncel.status == "LIVE", let gb = guncel.you, !gb.out else { return }
                let nakit = gb.cashUsd.rounded(.down)
                guard nakit >= 1 else { return }
                _ = try await servis.ac(mac: guncel.id, pazar: guncel.market,
                                        taraf: e == .long ? "long" : "short", teminat: nakit)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                let n2 = sira.basla("royale")
                guncel = (try? await servis.royale(r.id)) ?? guncel
                if sira.yazar("royale", n2) { royaleyiKur(guncel) }
            } catch {
                let h = SKArenaHatasi.sinifla(error)
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                uyari = h
                baglantiyiDenetle()
                if h == .macBitti || h == .durumDegisti { tikOku() }
            }
        }
    }

    private func kapandi(_ k: SKKapaliIslemDTO) {
        if k.pnlNetUsd >= 0 { SKSesCalar.ortak.cal(.zap, kazanc: 0.45) } else { SKSesCalar.ortak.cal(.hiss, kazanc: 0.45) }
        soyle(SKSanalDolar.pnl(k.pnlNetUsd, dil: AppLocale.paraDili), renk: skParaYonRengi(k.pnlNetUsd))
    }

    /// Sıradaki elenmenin yerel anı (sunucu `nextOutInMs` + okunduğu an).
    func sonrakiCikis(_ simdi: Date) -> TimeInterval? {
        guard let r = royale, let ms = r.nextOutInMs, let okundu = royaleOkundu else { return nil }
        return max(0, ms / 1_000 - simdi.timeIntervalSince(okundu))
    }

    /// Lobinin geri sayımı (oturduğun royale ya da sonraki slot).
    func baslangicaKalan(_ simdi: Date) -> TimeInterval? {
        if let r = royale, r.status == "LOBBY", let okundu = royaleOkundu {
            return max(0, r.startsInMs / 1_000 - simdi.timeIntervalSince(okundu))
        }
        guard let d = durum, let okundu = durumOkundu else { return nil }
        return max(0, d.next.startsInMs / 1_000 - simdi.timeIntervalSince(okundu))
    }

    /// Geri sayımın bittiği an (kadans takvimi için; bilinmiyorsa nil → takvim tek kare, bilinince `SKSayacTakvimi` yeniden kurar).
    var baslangicAni: Date? { baslangicaKalan(Date()).map { Date().addingTimeInterval($0) } }

    /// Son 10 saniyenin kalp atışı: başlangıçtan önce (oturduysan) ve tehlikedeyken elenmeden önce.
    func saniye(_ kalan: Int) {
        guard royale != nil, kalan <= 10, kalan > 0, kalan != kalpAtisi else { return }
        kalpAtisi = kalan
        SKSesCalar.ortak.cal(.heartbeat, kazanc: 0.5, perde: 1 + Double(10 - kalan) * 0.03)
    }

    // ── WS ────────────────────────────────────────────────────────────────

    private func kareGeldi(_ kare: SKYayinKaresi) {
        guard acik, let mac = kare.metin("matchId"), let tur = kare.metin("kind") else { return }
        guard let r = royale, mac == r.id else { return }
        if tur == "tick" {
            tikOku()
        } else {
            Task { await royaleyiOku(r.id) }
        }
    }

    private func wsKapanis(_ veri: Data) {
        guard let p = royale?.you?.position,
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

    private func soyle(_ metin: String, renk: Color) {
        afisSayaci += 1
        let id = afisSayaci
        afis = SKArenaAfis(id: id, metin: metin, renk: renk)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.afisSuresi))
            if self?.afis?.id == id { self?.afis = nil }
        }
    }

    // MARK: - 🔴 MAÇ ARGÜMANI (DEBUG-ONLY) — `-sk_arena_probe royale`

    #if DEBUG
    @ObservationIgnored private var probeKuruldu = false

    /// `-sk_arena_probe royale <long|short|bekle>`: gerçek `katil()` yolu;
    /// royale canlıya geçince o yönde açar (`bekle`: açmaz — tek koltuk iptal
    /// sınavı). Dokunuş yok (emsal `-sk_lsa_probe`).
    func probuKur() {
        let a = ProcessInfo.processInfo.arguments
        guard !probeKuruldu, let ix = a.firstIndex(of: "-sk_arena_probe"), ix + 1 < a.count,
              a[ix + 1] == "royale" else { return }
        probeKuruldu = true
        let kip = ix + 2 < a.count ? a[ix + 2] : "long"
        print("[skArenaProbe] royale kuruldu kip=\(kip)")
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard let self else { return }
            if self.durum?.next.seated != true && self.royale == nil { self.katil() }
            guard kip != "bekle" else { return }
            for _ in 0..<900 {
                try? await Task.sleep(for: .seconds(1))
                if let r = self.royale, r.status == "LIVE", let b = r.you, !b.out, b.position == nil, !self.mesgul {
                    print("[skArenaProbe] royale canlı mac=\(r.id) → \(kip)")
                    self.eylem(kip == "short" ? .short : .long)
                    return
                }
            }
        }
    }
    #endif
}
