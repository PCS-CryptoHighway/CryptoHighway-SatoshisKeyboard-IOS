//
//  SKArcadeSalonServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 ARCADE ekranının sunucu köprüsü (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Fun rayındaki ARCADE ekranı: 16 yayın havuzu (22 config'te; `SIM:`
//  sembolleri hiç listelenmez — S4-A D2), tur masası, kendi turların, günün
//  arcade board'u. Sayılar SUNUCUDAN; istemci çizer, para matematiği yapmaz.
//
//  ═══ UYANIŞTAKİ SERVİS TAŞINMAZ (M3 notu §5.2) ═══════════════════════════
//  `SKUyanisArcadeServisi` (sınıf adı `SKArcadeServisi`) uyanış beat'inin
//  köprüsüdür ve eski yollarla (`/sk/onboarding/arcade/*`) çalışmaya devam
//  eder. Bu servis M3 uçlarını (`/sk/arcade/*`) okur; iki yol tek DTO
//  ailesini paylaşır: `SKArcadeHavuzDTO` · `SKArcadeTurDTO` ·
//  `SKArcadeGirisDTO` · `SKArcadeHatasi` oradan, geniş gövdeler burada.
//  ⚠ Notun yazdığı ad `SKArcadeServisi` uyanışta ZATEN alınmış (ölçüldü:
//    `SKUyanisArcadeServisi.swift:117`); uyanış dosyasına dokunulmadığı için
//    bu servis `SKArcadeSalonServisi` adını taşır — sapma DURUM'da yazılı.
//
//  ═══ SÖZLEŞME (Server-m3-arcade/DURUM.md › "S4-A sözleşme", birebir) ═══
//    GET  /sk/arcade/pools                → { pools:[HavuzKarti], entryGold,
//                                             stakes, defaultStake, callLeadMs }
//    GET  /sk/arcade/round?pool=          → SKArcadeTurDTO (+poolId)
//    POST /sk/arcade/entry {poolId,side,stake} → 201 SKArcadeGirisDTO
//    GET  /sk/arcade/entry/:id            → SKArcadeGirisDurumuDTO
//    GET  /sk/arcade/entries?limit=       → { entries, nextCursor, winsInARow }
//    GET  /sk/arcade/results?pool=&limit= → { poolId, results, streak }
//    GET  /sk/arcade/board?window=today   → { window, windowStart, rows, me, players }
//    WS   konu `sk` · kare `sk:update` · payload.tur `sk:arcade`
//         {poolId, roundId, status} ⇒ REST'ten yeniden okunur; YOKLAMA YOK
//         (uyanıştaki 500 ms yoklama bu ekrana taşınmaz — notu §6).
//
//  ═══ SONUÇ OKUMA KURALI (S4-A) ════════════════════════════════════════════
//  `outcome:'refund'` + `winningSide:nil` = beraberlik · `refund` +
//  `winningSide` dolu = TEK TARAFLI TUR (D1: bahis kurulmadı, stake iade,
//  gold KALIR) · `status:'VOID'` = fiyat ölçülemedi (stake + gold iade,
//  `refundedGold:true`). Gold yalnız VOID'de döner.
//

import Combine
import Foundation
import Observation

// MARK: - Sözleşme

struct SKArcadeTurOzetiDTO: Decodable, Equatable {
    let id: String
    let openAt: String
    let lockAt: String
    let closeAt: String
}

struct SKArcadeHavuzKartiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let market: String
    let name: String
    let symbol: String
    let source: String
    let roundMs: Int
    let stock: Bool
    let live: Bool
    let round: SKArcadeTurOzetiDTO
    let pools: SKArcadeHavuzDTO
    let entries: Int
    let myEntryId: String?
}

struct SKArcadeHavuzListesiDTO: Decodable, Equatable {
    let pools: [SKArcadeHavuzKartiDTO]
    let entryGold: Int
    let stakes: [Double]
    let defaultStake: Double
    let callLeadMs: Int
}

/// `GET /sk/arcade/entry/:id` — uyanışın `SKArcadeDurumDTO`su + S4-A'nın
/// eklediği `poolId · market · refundedGold`.
struct SKArcadeGirisDurumuDTO: Decodable, Equatable {
    let status: String
    let poolId: String
    let market: String
    let side: String
    let stake: Double
    let lockAt: String
    let closeAt: String
    let remainingMs: Int
    let live: Bool
    let lockPrice: Double?
    let price: Double?
    let finalPools: SKArcadeHavuzDTO?
    let multiple: Double?
    let outcome: String?
    let winningSide: String?
    let payout: Double?
    let profit: Double?
    let jackpot: Bool?
    let closePrice: Double?
    let refundedGold: Bool?
    let streakDays: Int?

    var kilitli: Bool { status == "LOCKED" }
    var bitti: Bool { status == "SETTLED" || status == "VOID" }
    var void: Bool { status == "VOID" }
    /// D1: kazanan taraf dolu ama sonuç iade ⇒ tek taraflı tur.
    var tekTarafli: Bool { outcome == "refund" && winningSide != nil && !void }
    var beraberlik: Bool { outcome == "refund" && winningSide == nil && !void }
}

struct SKArcadeGirisOzetiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let roundId: String
    let poolId: String
    let market: String
    let side: String
    let stake: Double
    let status: String
    let lockAt: String
    let closeAt: String
    let outcome: String?
    let payout: Double?
    let profit: Double?
    let jackpot: Bool?
    let createdAt: String
}

struct SKArcadeGirisListesiDTO: Decodable, Equatable {
    let entries: [SKArcadeGirisOzetiDTO]
    let nextCursor: String?
    let winsInARow: Int
}

struct SKArcadeTurSonucuDTO: Decodable, Equatable {
    let roundId: String
    let lockAt: String
    let closeAt: String
    let lockPrice: Double?
    let closePrice: Double?
    let result: String   // up · down · flat · void
    let pools: SKArcadeHavuzDTO
    let entries: Int
}

struct SKArcadeSeriDTO: Decodable, Equatable {
    let side: String
    let count: Int
}

struct SKArcadeSonuclarDTO: Decodable, Equatable {
    let poolId: String
    let results: [SKArcadeTurSonucuDTO]
    let streak: SKArcadeSeriDTO?
}

struct SKArcadeTahtaSatiriDTO: Decodable, Equatable, Identifiable {
    let rank: Int
    let userId: String
    let handle: String
    let profit: Double
    let rounds: Int
    let you: Bool

    var id: String { userId }
}

struct SKArcadeTahtaDTO: Decodable, Equatable {
    let window: String
    let windowStart: String
    let rows: [SKArcadeTahtaSatiriDTO]
    let me: SKArcadeTahtaSatiriDTO?
    let players: Int
}

private struct SKArcadeHavuzGirisiGovdesi: Encodable {
    let poolId: String
    let side: String
    let stake: Double
}

// MARK: - Servis

@MainActor
@Observable
final class SKArcadeSalonServisi {
    static let ortak = SKArcadeSalonServisi()

    /// Kıvılcım çizgisinin en çok noktası (prototip `points.slice(-179)`).
    static let izTavani = 180
    /// Kendi turların listesi (prototip `entries.slice(0, 12)`).
    static let turSayisi = 12

    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    /// `.offline` iken: sunucu 404 dedi (bayrak kapalı) ⇒ ekran "NOT OPEN ON
    /// THIS SERVER" yazar, OFFLINE değil (Blok 208 · LFK `kapali` emsali).
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED` · 403
    /// `ACCOUNT_LINK_REQUIRED`) ⇒ ekran onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    private(set) var havuzlar: [SKArcadeHavuzKartiDTO] = []
    private(set) var stakes: [Double] = []
    private(set) var defaultStake: Double = 0
    private(set) var entryGold = 0
    private(set) var callLeadMs = 0
    /// Seçili havuz (masa). Sunucunun ilk havuzu (BTC-1m) varsayılan.
    private(set) var seciliHavuzId: String?
    private(set) var girisler: [SKArcadeGirisOzetiDTO] = []
    private(set) var ustUsteKazanc = 0
    /// Havuz → son turlar (yalnız gerçek uzlaşmış/VOID turlar).
    private(set) var sonuclar: [String: SKArcadeSonuclarDTO] = [:]
    private(set) var tahta: SKArcadeTahtaDTO?
    /// Canlı fiyat (`market:price_update`, piyasa kodu → fiyat). Yoksa "—".
    private(set) var fiyatlar: [String: Double] = [:]
    /// Seçili piyasanın fiyat izi (kıvılcım çizgisi) — ekran açıkken toplanır.
    private(set) var iz: [Double] = []
    /// Seçili havuzdaki KENDİ girişin (çağrılan ya da koşan tur).
    private(set) var acikGiris: SKArcadeGirisDurumuDTO?
    /// Ekran açıkken uzlaşan son giriş — sonuç kartı + jackpot.
    private(set) var sonSonuc: SKArcadeGirisDurumuDTO?
    /// Oyuncuya söylenecek son 409 (kilit · içinde · gold · bakiye · fiyat).
    private(set) var uyari: SKArcadeHatasi?
    /// Seçili miktar; sunucunun `defaultStake`i ile doğar.
    var miktar: Double = 0

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var acikGirisId: String?
    @ObservationIgnored private var sonSonucId: String?
    @ObservationIgnored private var abonelikler = Set<AnyCancellable>()
    /// X162: yalnız EN SON çıkan isteğin yanıtı yazar (anahtar = alan ailesi).
    @ObservationIgnored private var sira = SKYanitSirasi()
    /// X162: uçuşta gelen `sk:arcade` karesi atılmaz, uçuş bitince bir tur daha.
    @ObservationIgnored private var kapi = SKYenilemeKapisi()
    @ObservationIgnored private var acik = false

    private init() {}

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

    /// Ekran göründü: bir kez oku, `sk` konusuna abone ol, fiyatı dinle.
    func ac() {
        guard !acik else { return }
        acik = true
        let merkez = RealTimeCenter.shared
        merkez.subscribeSk()
        merkez.skUpdates
            .filter { $0.tur == "sk:arcade" }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] kare in self?.kareGeldi(kare) }
            .store(in: &abonelikler)
        merkez.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] f in self?.fiyatGeldi(f) }
            .store(in: &abonelikler)
        Task { await yenile() }
    }

    /// Ekran gitti: abonelik düşer, iz sıfırlanır (veri kalır — geri gelince
    /// önce eski hâl görünür, sonra taze okuma).
    func kapat() {
        guard acik else { return }
        acik = false
        abonelikler.removeAll()
        kapi.sifirla()
        RealTimeCenter.shared.unsubscribeSk()
    }

    // ── Okuma ─────────────────────────────────────────────────────────────

    /// Tam okuma: havuzlar · kendi turların · board · seçili havuzun sonuçları
    /// ve açık girişi. Sunucu cevap vermezse OFFLINE; boşsa boş.
    func yenile() async {
        let n = sira.basla("liste")
        guard SKM3Istemci.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        do {
            let liste: SKArcadeHavuzListesiDTO = try await SKM3Istemci.al("/sk/arcade/pools", client: client)
            // X162: arada yeni okuma çıktıysa bu yanıt eskidir — yazmaz, alt okumaları da yenisi yapar.
            guard sira.yazar("liste", n) else { return }
            havuzlar = liste.pools
            stakes = liste.stakes
            defaultStake = liste.defaultStake
            entryGold = liste.entryGold
            callLeadMs = liste.callLeadMs
            if miktar == 0 || !stakes.contains(miktar) { miktar = defaultStake }
            if seciliHavuzId == nil || !havuzlar.contains(where: { $0.id == seciliHavuzId }) {
                seciliHavuzId = havuzlar.first?.id
            }
            kapali = false
            hesap = false
            baglanti = .hazir
        } catch {
            // Her düşüş oyuncuya söylenir (`yutan_dusus_guard`): liste
            // okunamadıysa sahte veri kalmaz. 404 (bayrak kapalı) OFFLINE
            // DEĞİLDİR — sunucu cevap verdi, modül bu sunucuda açık değil
            // (Blok 208); hesap isteyen cevap hesap cümlesini söyler (Blok
            // 210); ağ · 5xx OFFLINE kalır.
            guard sira.yazar("liste", n) else { return }   // X162: eski isteğin düşüşü yeni hâli ezmez
            kapali = SKArcadeHatasi.sinifla(error) == .modulKapali
            hesap = SKArcadeHatasi.sinifla(error) == .hesapGerekli
            baglanti = .offline
            return
        }
        async let girisIsi: Void = girisleriOku()
        async let tahtaIsi: Void = tahtayiOku()
        async let sonucIsi: Void = sonuclariOku(seciliHavuzId)
        async let acikIsi: Void = acikGirisiOku()
        _ = await (girisIsi, tahtaIsi, sonucIsi, acikIsi)
    }

    private func girisleriOku() async {
        let n = sira.basla("girisler")
        let l: SKArcadeGirisListesiDTO? = try? await SKM3Istemci.al(
            "/sk/arcade/entries", sorgu: [URLQueryItem(name: "limit", value: "\(Self.turSayisi)")], client: client)
        if let l, sira.yazar("girisler", n) {
            girisler = l.entries
            ustUsteKazanc = l.winsInARow
        }
    }

    private func tahtayiOku() async {
        let n = sira.basla("tahta")
        let t: SKArcadeTahtaDTO? = try? await SKM3Istemci.al(
            "/sk/arcade/board", sorgu: [URLQueryItem(name: "window", value: "today")], client: client)
        if let t, sira.yazar("tahta", n) { tahta = t }
    }

    private func sonuclariOku(_ poolId: String?) async {
        guard let poolId else { return }
        let n = sira.basla("sonuc:" + poolId)
        let s: SKArcadeSonuclarDTO? = try? await SKM3Istemci.al(
            "/sk/arcade/results",
            sorgu: [URLQueryItem(name: "pool", value: poolId), URLQueryItem(name: "limit", value: "6")],
            client: client)
        if let s, sira.yazar("sonuc:" + poolId, n) { sonuclar[poolId] = s }
    }

    /// Seçili havuzda kendi girişin varsa durumu; uzlaştıysa sonuç kartı.
    private func acikGirisiOku() async {
        // X162: numara her yoldan ÖNCE — erken dönen dal da uçuştaki eski durumu geçersiz kılar.
        let n = sira.basla("acik")
        guard let havuz = seciliHavuz else { acikGiris = nil; acikGirisId = nil; return }
        // Sunucu `myEntryId`yi yalnız ÇAĞRILAN tur için verir; koşan (kilitli)
        // turdaki girişin kimliği ya elimizde (`acikGirisId`) ya da kendi
        // turların listesinde (OPEN/LOCKED satırı).
        let id = havuz.myEntryId
            ?? (acikGiris?.poolId == havuz.id ? acikGirisId : nil)
            ?? girisler.first { $0.poolId == havuz.id && ($0.status == "OPEN" || $0.status == "LOCKED") }?.id
        guard let id else {
            acikGiris = nil
            acikGirisId = nil
            return
        }
        guard let d: SKArcadeGirisDurumuDTO = try? await SKM3Istemci.al("/sk/arcade/entry/\(id)", client: client),
              sira.yazar("acik", n) else { return }
        if d.bitti {
            if sonSonucId != id { sonucaGec(d, id: id) }
            acikGiris = nil
            acikGirisId = nil
        } else {
            acikGiris = d
            acikGirisId = id
        }
    }

    // ── Seçim · giriş ─────────────────────────────────────────────────────

    func sec(_ poolId: String) {
        guard poolId != seciliHavuzId, havuzlar.contains(where: { $0.id == poolId }) else { return }
        seciliHavuzId = poolId
        iz = []
        acikGiris = nil
        acikGirisId = nil
        // X162: önceki havuzun uçuştaki giriş okuması yeni masaya yazmasın.
        sira.basla("acik")
        uyari = nil
        Task {
            await sonuclariOku(poolId)
            await acikGirisiOku()
        }
    }

    func miktarSec(_ m: Double) {
        guard stakes.contains(m) else { return }
        miktar = m
        uyari = nil
    }

    /// Seçili havuzun ÇAĞRILAN turuna gir. Sunucu turu kendisi seçer
    /// (`poolId` gövdesi = havuzun şu an çağrılan turu).
    func gir(_ taraf: SKArcadeTaraf) {
        guard let havuz = seciliHavuz, acikGiris == nil, havuz.live else { return }
        uyari = nil
        let govde = SKArcadeHavuzGirisiGovdesi(poolId: havuz.id, side: taraf.rawValue, stake: miktar)
        Task {
            do {
                let g: SKArcadeGirisDTO = try await SKM3Istemci.gonder("/sk/arcade/entry", govde: govde, client: client)
                SKSesCalar.ortak.cal(.click)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                let n = sira.basla("acik")
                if let d: SKArcadeGirisDurumuDTO = try? await SKM3Istemci.al("/sk/arcade/entry/\(g.id)", client: client),
                   sira.yazar("acik", n) {
                    acikGiris = d
                    acikGirisId = g.id
                }
                await yenile()
            } catch {
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                let h = SKArcadeHatasi.sinifla(error)
                // Düşüş oyuncuya söylenir: bağlantı hâli ya da uyarı satırı (`yutan_dusus_guard`).
                let dustu = h == .modulKapali || h == .ulasilamadi
                if dustu { kapali = h == .modulKapali }
                baglanti = dustu ? .offline : baglanti
                uyari = dustu ? nil : h
            }
        }
    }

    // ── Yayın ─────────────────────────────────────────────────────────────

    /// `sk:arcade {poolId, roundId, status}` — kare bildirimdir; REST'ten
    /// yeniden okunur. Uçuşta gelen kareler ATILMAZ (X162): uçuş bitince tek
    /// tur daha — yoksa değişiklikten önce çıkmış yanıt son hâl olurdu.
    private func kareGeldi(_ kare: SKYayinKaresi) {
        guard acik, kapi.iste() else { return }
        Task {
            await yenile()
            while kapi.bitti() {
                guard acik else { kapi.sifirla(); return }
                await yenile()
            }
        }
    }

    private func fiyatGeldi(_ f: [String: Double]) {
        for (k, v) in f { fiyatlar[k] = v }
        if let m = seciliHavuz?.market, let p = f[m] {
            iz.append(p)
            if iz.count > Self.izTavani { iz.removeFirst(iz.count - Self.izTavani) }
        }
    }

    private func sonucaGec(_ d: SKArcadeGirisDurumuDTO, id: String) {
        sonSonuc = d
        sonSonucId = id
        if d.outcome == "win", d.jackpot == true {
            SKSesCalar.ortak.cal(.clang, kazanc: 0.6)
            SKSesCalar.ortak.cal(.chime)
        } else if d.outcome == "win" {
            SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
        } else if d.outcome == "loss" {
            SKSesCalar.ortak.cal(.hiss, kazanc: 0.5)
        }
    }

    func sonucuKapat() { sonSonuc = nil }

    // ── Türetimler (saf; para matematiği çekirdekte) ───────────────────────

    var seciliHavuz: SKArcadeHavuzKartiDTO? {
        havuzlar.first { $0.id == seciliHavuzId } ?? havuzlar.first
    }

    /// Seçili piyasanın canlı fiyatı — yoksa nil (uydurulmaz).
    var seciliFiyat: Double? {
        seciliHavuz.flatMap { fiyatlar[$0.market] }
    }

    /// Ekrandaki BÜTÜN geri sayım bitişleri — ekranın TEK takvimi bunu okur (`.countdown(deadlines:)`, X347):
    /// her havuzun kilit anı + kilitli kendi girişinin kapanışı («closes in»). Takvim adımını en yakın GELECEK
    /// bitişten alır; yalnız en yakın kilit verilince o kilit geçtiği an takvim dakikalık adıma düşüyordu.
    var sayacAnlari: [Date] {
        havuzlar.compactMap { SKM3Istemci.an($0.round.lockAt) } + [acikGiris.flatMap { SKM3Istemci.an($0.closeAt) }].compactMap { $0 }
    }

    /// Seçili miktarla o tarafa girilse ödeme katı; girildiyse sunucunun
    /// havuzuyla (prototip `payoutMultiple(withStake…)`; saf kural `SKArcade`).
    func kat(_ havuz: SKArcadeHavuzDTO, taraf: SKArcadeTaraf, girdi: Bool, miktar: Double) -> Double {
        let h = SKArcadeHavuzu(up: havuz.up, down: havuz.down)
        let hh = girdi ? h : SKArcade.katilimla(h, taraf: taraf, miktar: miktar)
        return SKArcade.odemeKati(hh, taraf: taraf)
    }
}
