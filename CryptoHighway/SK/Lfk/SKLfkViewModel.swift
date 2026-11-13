//
//  SKLfkViewModel.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK sayfası + LASER koşusunun durumu (I5-a)
//
//  ═══ LASER'IN ANLARI (prototip `ReflexGame.tsx`) ═════════════════════════
//  HAZIR → (sunucu tohumu) GERİ SAYIM 3·2·1 (600 ms adım) → CANLI 45 s →
//  GÖNDERİLİYOR (defter) → SONUÇ (sunucunun sayıları) · ya da DOĞRULANAMADI
//  (422, tek satır) · ya da GÖNDERİLEMEDİ (ağ — defter bellekte, TEKRAR
//  GÖNDER; sunucu `finish`i idempotenttir).
//
//  ═══ SKOR SUNUCUDA, ÖNİZLEME MOTORDA (M4 notu §4.6 · §9 D2) ═════════════
//  Koşu içindeki puan, kombo, drop afişi `SKLaserMotoru`nun önizlemesidir
//  (sunucunun replay kuralıyla birebir — `sk_laser_esligi_guard`). Sonuç
//  kartı YALNIZ sunucunun `finish` cevabını yazar.
//
//  ═══ SAAT ═════════════════════════════════════════════════════════════════
//  Koşu saati monoton `CACurrentMediaTime`; koşu başı geri sayımın bittiği
//  an. Dokunuş anı dokunuşun KENDİ zaman damgasıdır (`UITouch.timestamp`,
//  aynı saat), kare anı değil — oyuncu kare gecikmesi kadar geç sayılmaz.
//  Kare (`tik`) yalnız "şu ana kadar olanları işle" der; çizelge motorda.
//

import Foundation
import Observation
import QuartzCore
import SwiftUI

/// Hedefin üstünde süzülen kısa yazı (prototip `Pop`, 700 ms).
struct SKLaserPop: Identifiable, Equatable {
    enum Ton: Equatable { case vurus, dusus, kotu }
    let id: Int
    let kod: String
    let metin: String
    let ton: Ton
    let an: CFTimeInterval
}

/// Klavyenin üstündeki afiş (prototip `banner`, 1,6 s).
struct SKLaserAfis: Equatable {
    let id: Int
    let metin: String
    let renk: Color
}

enum SKLaserFaz: Equatable {
    case hazir
    case geriSayim(Int)
    case canli
    case gonderiliyor
    case sonuc
    /// 422 LASER_REPLAY_MISMATCH — koşu VOID.
    case dogrulanamadi
    /// Defter yollanamadı ya da sunucu başka bir sebeple kabul etmedi.
    case gonderilemedi(SKLfkHatasi)
}

@MainActor
@Observable
final class SKLfkViewModel {
    static let ortak = SKLfkViewModel()

    /// Prototip: geri sayım 600 ms adım, koşu 1 800 ms'de başlar.
    static let geriSayimAdimi: Double = 0.6
    /// Prototip HUD'u 50 ms'de bir yazar.
    static let hudAraligi: CFTimeInterval = 0.05
    static let popSuresi: CFTimeInterval = 0.7
    static let isinSuresi: CFTimeInterval = 0.26
    static let afisSuresi: Double = 1.6
    /// Açık koşunun kalan ömrü bundan kısaysa 45 s'lik koşu bitmeden düşer (Server 10 dk TTL).
    static let asgariKalanSn: Double = 50

    private let servis = SKLfkService.ortak

    // ── /me ──
    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED`) ⇒
    /// ekran OFFLINE değil onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    private(set) var esyalar: [SKLfkEsyaDTO] = []
    private(set) var donanim: [SKLfkEsyaDTO] = []
    private(set) var yuvaSayisi = 3
    private(set) var kosular: [SKLfkKosuOzetiDTO] = []
    private(set) var kurul: SKLfkKurulDTO?
    private(set) var forgeAcik = false
    /// Eşya işlemi (tak/çıkar) sürüyor.
    private(set) var esyaIsleniyor = false
    private(set) var esyaUyari: SKLfkHatasi?

    // ── DEMİRCİ (`+` · reforge · I-5) ──
    /// Sıradaki atışın taahhüdü (`/me.forge.seed.hash`; her denemeden sonra cevabın `seed.hash`i).
    private(set) var forgeTohumu: String?
    /// Deneme uçuşta — tuşlar kapalı (çift dokunuş yok).
    private(set) var forgeIsleniyor = false
    private(set) var forgeUyari: SKLfkHatasi?
    /// Son denemenin SUNUCU cevabı (sheet içi sonuç kartı, Ors damgası gibi).
    private(set) var forgeSonucu: SKLfkDemirciSonucuDTO?
    /// Tören tetiği: yalnız sunucu cevabıyla bir artar.
    private(set) var forgeTetik = 0
    /// Eşya başına forge-log (yeniden eskiye) · okunamadıysa hata.
    private(set) var forgeDefterleri: [String: [SKLfkDemirciSonucuDTO]] = [:]
    private(set) var forgeDefterHatasi: [String: SKLfkHatasi] = [:]
    /// Cevabı gelmeden ağ düşen deneme: aynı eşya + işlem yeniden denenirse AYNI kimlik gider
    /// (sunucu aynı cevabı verir, ikinci bedel yok). Başka her sonuçta bırakılır.
    @ObservationIgnored private var bekleyenDeneme: (anahtar: String, attemptId: String)?
    /// X162: tam okuma («ben») ve eşya/donanım («esya») yalnız EN SON çıkan
    /// okumanın yanıtıyla yazılır; `tak`/`demirci` POST cevabı ondan önce çıkmış
    /// tam okumanın eşya alanlarını geçersiz kılar (takmadan önceki donanım geri gelmez).
    @ObservationIgnored private var sira = SKYanitSirasi()

    // ── LASER ──
    private(set) var faz: SKLaserFaz = .hazir
    private(set) var mesgul = false
    private(set) var uyari: SKLfkHatasi?
    private(set) var hud = SKLaserHud()
    private(set) var sonuc: SKLaserSonucuDTO?
    /// Koşu başında donan donanım (sunucunun `start` cevabı) — güç yuvaları bunu okur.
    private(set) var kosuDonanimi: [SKLfkEsyaDTO] = []
    private(set) var kullanilanGucler: Set<String> = []
    private(set) var afis: SKLaserAfis?
    private(set) var poplar: [SKLaserPop] = []
    /// Yanan hedeflere çekilen ışınlar (kod → doğum anı).
    private(set) var isinlar: [(kod: String, an: CFTimeInterval)] = []
    /// Prototip `setHeat(min(1, combo / 25))`.
    private(set) var isi: Double = 0
    private(set) var nabizAni: Date?
    private(set) var disFlas: SKKlavyeDisFlas?
    /// Yanlış tuşta klavye sarsılır: son yanlışın anı (prototip `animate-shake`).
    @ObservationIgnored private var sarsintiAni: CFTimeInterval = 0
    /// O anki yatay sarsıntı (pt) — yalnız yanlıştan sonraki 300 ms'de değişir.
    private(set) var sarsinti: CGFloat = 0

    /// Çizim katmanının okuduğu motor (kare başına gözlenmez).
    @ObservationIgnored private(set) var motor: SKLaserMotoru?
    @ObservationIgnored private(set) var kosuBasi: CFTimeInterval = 0
    @ObservationIgnored private var baslangic: SKLaserBaslangicDTO?
    @ObservationIgnored private var defter: SKLaserDefter?
    @ObservationIgnored private var sonHud: CFTimeInterval = 0
    @ObservationIgnored private var sayac = 0
    @ObservationIgnored private var acik = false
    @ObservationIgnored private var geriSayimIsi: Task<Void, Never>?
    /// Klavyenin KÜRESEL çerçevesi (parçacıklar tuşun merkezinde doğsun).
    @ObservationIgnored var klavyeCercevesi: CGRect = .zero

    private init() {}

    var canli: Bool { faz == .canli }

    // ── Yaşam döngüsü ─────────────────────────────────────────────────────

    func ac() {
        guard !acik else { return }
        acik = true
        Task { await yenile() }
    }

    /// Ekran kaybolunca: canlı koşu sürmez (oyuncu yokken hedef sönmesin) —
    /// defter o ana kadarıyla kapanır ve sunucuya gider (prototip `finish`).
    func kapat() {
        guard acik else { return }
        acik = false
        geriSayimIsi?.cancel()
        if case .geriSayim = faz { faz = .hazir; mesgul = false }
        if canli { bitir() }
    }

    func yenile() async {
        guard servis.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        let n = sira.basla("ben")
        let ne = sira.basla("esya")
        do {
            let ben = try await servis.ben()
            guard sira.yazar("ben", n) else { return }   // X162: arada yeni tam okuma çıktı — o yazar
            if sira.yazar("esya", ne) {
                esyalar = ben.items ?? []
                donanim = ben.loadout
            }
            yuvaSayisi = ben.slots ?? 3
            kosular = ben.runs ?? []
            kurul = ben.board
            forgeAcik = ben.forge?.open ?? false
            forgeTohumu = ben.forge?.seed?.hash
            kapali = false
            hesap = false
            baglanti = .hazir
        } catch {
            guard sira.yazar("ben", n) else { return }
            let h = SKLfkHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            baglanti = .offline
        }
        #if DEBUG
        SKLaserProbu.kur(self)
        #endif
    }

    // ── HAZIR → GERİ SAYIM ────────────────────────────────────────────────

    func baslat() {
        switch faz {
        case .hazir, .sonuc, .dogrulanamadi: break
        default: return
        }
        guard !mesgul else { return }
        mesgul = true
        uyari = nil
        Task {
            do {
                let b = try await servis.laserBasla()
                let kalan = (SKM3Istemci.an(b.expiresAt)?.timeIntervalSinceNow ?? 0)
                guard kalan > Self.asgariKalanSn else {
                    // Önceki açık koşu (uygulama kapanmıştı) birazdan VOID olur; yenisi ondan sonra.
                    mesgul = false
                    uyari = .kosuSuresiDoldu
                    return
                }
                baslangic = b
                kosuDonanimi = b.loadout
                sonuc = nil
                geriSay()
            } catch {
                mesgul = false
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                let h = SKLfkHatasi.sinifla(error)
                if h.baglantiHatasi { baglanti = .offline; kapali = h == .modulKapali; hesap = h == .hesapGerekli } else { uyari = h }
            }
        }
    }

    private func geriSay() {
        faz = .geriSayim(3)
        hud = SKLaserHud()
        kullanilanGucler = []
        poplar = []
        isinlar = []
        afis = nil
        isi = 0
        SKSesCalar.ortak.cal(.tick, kazanc: 0.5)
        geriSayimIsi = Task {
            try? await Task.sleep(for: .seconds(Self.geriSayimAdimi))
            guard !Task.isCancelled else { return }
            faz = .geriSayim(2)
            SKSesCalar.ortak.cal(.tick, kazanc: 0.5)
            try? await Task.sleep(for: .seconds(Self.geriSayimAdimi))
            guard !Task.isCancelled else { return }
            faz = .geriSayim(1)
            SKSesCalar.ortak.cal(.tick, kazanc: 0.5, perde: 1.2)
            try? await Task.sleep(for: .seconds(Self.geriSayimAdimi))
            guard !Task.isCancelled else { return }
            kosuyuAc()
        }
    }

    private func kosuyuAc() {
        guard let b = baslangic else { return }
        let gercek = b.loadout.compactMap { e in e.cekirdek.map { SKLaserDonanim(id: e.id, esya: $0) } }
        motor = SKLaserMotoru(hedefTohumu: UInt32(b.targetSeed), tohum: b.seed, kosuId: b.runId,
                              donanim: gercek, ilkEsyaZorla: esyalar.isEmpty)
        defter = nil
        kosuBasi = CACurrentMediaTime()
        sonHud = 0
        mesgul = false
        faz = .canli
        SKSesCalar.ortak.cal(.wake, kazanc: 0.5)
    }

    // ── CANLI ─────────────────────────────────────────────────────────────

    /// Koşu başından ms.
    func kosuMs(_ an: CFTimeInterval) -> Double { (an - kosuBasi) * 1_000 }

    /// Kare: şu ana kadar olanları işle; süre dolduysa bitir.
    func tik(_ an: CFTimeInterval) {
        guard canli, let m = motor else { return }
        let t = kosuMs(an)
        m.ilerle(t)
        olaylariIsle(an)
        if t >= SKLaserSabitleri.kosuMs {
            bitir()
            return
        }
        // Yanlış tuşta 300 ms sönen yatay sarsıntı (prototip `animate-shake`);
        // dışında değer yazılmaz (gözlemci her kare uyanmasın).
        let g = an - sarsintiAni
        if g >= 0, g < 0.3 {
            sarsinti = CGFloat(sin(g * 60) * 4 * (1 - g / 0.3))
        } else if sarsinti != 0 {
            sarsinti = 0
        }
        if an - sonHud >= Self.hudAraligi {
            sonHud = an
            let yeni = m.hud(t)
            if yeni != hud { hud = yeni }
            if poplar.contains(where: { an - $0.an > Self.popSuresi }) { poplar.removeAll { an - $0.an > Self.popSuresi } }
            if isinlar.contains(where: { an - $0.an > Self.isinSuresi }) { isinlar.removeAll { an - $0.an > Self.isinSuresi } }
        }
    }

    /// Oyuncu klavyede `kod`a `an` anında dokundu (dokunuşun kendi zaman damgası).
    func dokun(_ kod: String, an: CFTimeInterval) {
        guard canli, let m = motor, SKLfk.hedefKodlari.contains(kod) else { return }
        disFlas = SKKlavyeDisFlas(kod: kod, an: Date())
        m.bas(kod, kosuMs(an))
        olaylariIsle(CACurrentMediaTime())
        hud = m.hud(kosuMs(CACurrentMediaTime()))
    }

    func gucAtes(_ esya: SKLfkEsyaDTO) {
        guard canli, let m = motor else { return }
        m.gucAtes(esya.id, kosuMs(CACurrentMediaTime()))
        kullanilanGucler = m.kullanilan
        olaylariIsle(CACurrentMediaTime())
    }

    private func olaylariIsle(_ an: CFTimeInterval) {
        guard let m = motor else { return }
        for o in m.olaylariAl() {
            switch o {
            case .dogdu(let h):
                SKSesCalar.ortak.cal(.target, kazanc: 0.2)
                isinlar = Array((isinlar + [(h.kod, an)]).suffix(4))
            case .sondu(let h):
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.1, perde: 1.7)
                pop(h.kod, SKLfkMetin.t("laser.pop.faded"), .kotu, an)
            case .komboKirildi(let kayip):
                isi = 0
                if kayip >= 5 {
                    soyle(SKLfkBicim.f("laser.banner.broken", kayip), renk: .rdlZarar)
                    SKSesCalar.ortak.cal(.hiss, kazanc: 0.35)
                }
            case .kalkanKurtardi:
                soyle(SKLfkMetin.t("laser.banner.saved"), renk: .rdlVeri)
                SKSesCalar.ortak.cal(.stamp, kazanc: 0.5)
            case .vuruldu(let h, let puan, let kombo):
                SKSesCalar.ortak.cal(.zap, kazanc: 0.45, perde: 1 + Double(min(kombo, 40)) / 80)
                isi = min(1, Double(kombo) / 25)
                if let p = merkez(h.kod) {
                    SKParcacikHavuzu.ortak.yay(.spark, nokta: p, sayi: 8 + min(30, kombo), guc: 0.7 + Double(min(kombo, 40)) / 60)
                }
                pop(h.kod, "+" + SKLfkBicim.tam(puan, dil: AppLocale.paraDili), .vurus, an)
            case .yanlis(let kod):
                pop(kod, SKLfkMetin.t("laser.pop.wrong"), .kotu, an)
                SKSesCalar.ortak.cal(.clang, kazanc: 0.2, perde: 1.9)
                hapticFeedback(style: .rigid)
                sarsintiAni = an
            case .komboKademesi(let kombo, let dusus):
                nabizAni = Date()
                if let d = dusus { dususuSoyle(d, kombo: kombo) } else { soyle(SKLfkBicim.f("laser.banner.combo", kombo)) }
            case .gucAtesi(_, let taban):
                SKSesCalar.ortak.cal(.whoosh, kazanc: 0.55)
                soyle(SKLfkMetin.t("lfk.base.\(taban.rawValue).active"), renk: .rdlVeri)
            case .kilitOdakta:
                soyle(SKLfkMetin.t("laser.banner.lockOn"), renk: .rdlAmber)
            }
        }
    }

    /// Drop afişi — ÖNİZLEME (sunucu aynı zarı atar; kesin drop sonuç kartında).
    private func dususuSoyle(_ d: SKLfkDusus, kombo: Int) {
        switch d {
        case .yok(let sans):
            soyle(SKLfkBicim.f("laser.banner.noDrop", kombo, Int((sans * 100).rounded())))
        case .gold(let g, _):
            SKSesCalar.ortak.cal(.chime, kazanc: 0.5)
            soyle(SKLfkBicim.f("laser.banner.gold", g))
        case .esya(_, let taban, let nadirlik, _, _, _):
            SKSesCalar.ortak.cal(.rarity, kazanc: 0.7, perde: nadirlik == .relic ? 1.35 : nadirlik == .epic ? 1.2 : 1)
            soyle(SKLfkBicim.f("laser.banner.item", SKLfkMetin.t("lfk.base.\(taban.rawValue).name"),
                               SKLfkBicim.nadirlikAdi(nadirlik.rawValue)),
                  renk: SKLfkBicim.nadirlikRengi(nadirlik.rawValue))
            if let p = klavyeMerkezi { SKParcacikHavuzu.ortak.yay(.keycap, nokta: p, sayi: 40, guc: 1.3) }
        }
    }

    private func pop(_ kod: String, _ metin: String, _ ton: SKLaserPop.Ton, _ an: CFTimeInterval) {
        sayac &+= 1
        poplar = Array((poplar + [SKLaserPop(id: sayac, kod: kod, metin: metin, ton: ton, an: an)]).suffix(6))
    }

    private func soyle(_ metin: String, renk: Color = .rdlAmber) {
        sayac &+= 1
        let id = sayac
        afis = SKLaserAfis(id: id, metin: metin, renk: renk)
        Task {
            try? await Task.sleep(for: .seconds(Self.afisSuresi))
            if afis?.id == id { afis = nil }
        }
    }

    private func merkez(_ kod: String) -> CGPoint? {
        guard klavyeCercevesi.width > 0, let t = SKKlavyeDuzeni.tusIndeksi[kod] else { return nil }
        let olcek = klavyeCercevesi.width / SKKlavyeDuzeni.genislik
        return CGPoint(x: klavyeCercevesi.minX + t.merkezX * olcek, y: klavyeCercevesi.minY + t.merkezY * olcek)
    }

    private var klavyeMerkezi: CGPoint? {
        klavyeCercevesi.width > 0 ? CGPoint(x: klavyeCercevesi.midX, y: klavyeCercevesi.midY) : nil
    }

    // ── BİTİŞ ─────────────────────────────────────────────────────────────

    private func bitir() {
        guard let m = motor else { return }
        defter = m.bitir()
        #if DEBUG
        if SKLaserProbu.defteriBoz { probDefteriBoz() }
        #endif
        olaylariIsle(CACurrentMediaTime())
        hud = m.hud(SKLaserSabitleri.kosuMs)
        isi = 0
        poplar = []
        isinlar = []
        faz = .gonderiliyor
        gonder()
    }

    /// Defteri yollar; ağ koparsa aynı defter yeniden yollanabilir (sunucu idempotent).
    func gonder() {
        guard let b = baslangic, let d = defter else { return }
        if case .gonderilemedi = faz { faz = .gonderiliyor }
        Task {
            do {
                let r = try await servis.laserBitir(kosu: b.runId, defter: d)
                sonuc = r
                faz = .sonuc
                if r.grade == "S" || r.grade == "A" {
                    SKSesCalar.ortak.cal(.chime, kazanc: 0.8)
                    if let p = klavyeMerkezi { SKParcacikHavuzu.ortak.yay(.keycap, nokta: p, sayi: 70, guc: 1.4) }
                } else {
                    SKSesCalar.ortak.cal(.thock, kazanc: 0.6)
                }
                await yenile()
            } catch {
                let h = SKLfkHatasi.sinifla(error)
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                hapticFeedback(style: .rigid)
                faz = h == .dogrulanamadi ? .dogrulanamadi : .gonderilemedi(h)
                if h == .dogrulanamadi || h == .kosuSuresiDoldu { await yenile() }
            }
        }
    }

    /// Önizleme (koşu sonunda motorun hesabı) — yalnız gönderilemediğinde
    /// "sunucu bunu sayacak" diye DEĞİL, "bu koşu yollanmadı" satırının yanında.
    var onizleme: SKLaserOnizleme? { motor?.onizleme }

    // ── EŞYALAR ───────────────────────────────────────────────────────────

    func tak(_ e: SKLfkEsyaDTO, _ tak: Bool) {
        guard !esyaIsleniyor else { return }
        esyaIsleniyor = true
        esyaUyari = nil
        Task {
            defer { esyaIsleniyor = false }
            do {
                let r = try await servis.esyaTak(e.id, tak: tak)
                sira.basla("esya")   // X162: POST cevabı önceki tam okumanın eşya alanlarından yenidir
                donanim = r.loadout
                esyalar = esyalar.map { $0.id == r.item.id ? r.item : $0 }
                SKSesCalar.ortak.cal(.click, kazanc: 0.5)
            } catch {
                esyaUyari = SKLfkHatasi.sinifla(error)
            }
        }
    }

    func takili(_ e: SKLfkEsyaDTO) -> Bool { donanim.contains { $0.id == e.id } }

    // ── DEMİRCİ ───────────────────────────────────────────────────────────

    enum DemirciIslemi: String { case arti = "plus", reforge }

    /// `+` ya da reforge. Sonuç (başarı, zar, yeni eşya) YALNIZ sunucunun cevabıdır.
    func demirci(_ e: SKLfkEsyaDTO, _ islem: DemirciIslemi) {
        guard !forgeIsleniyor, forgeAcik, !canli else { return }
        forgeIsleniyor = true
        forgeUyari = nil
        forgeSonucu = nil
        let anahtar = "\(e.id)|\(islem.rawValue)"
        let deneme = bekleyenDeneme?.anahtar == anahtar ? bekleyenDeneme!.attemptId : UUID().uuidString.lowercased()
        bekleyenDeneme = (anahtar, deneme)
        Task {
            defer { forgeIsleniyor = false }
            do {
                let s = islem == .arti
                    ? try await servis.arti(e.id, deneme: deneme)
                    : try await servis.reforge(e.id, deneme: deneme)
                bekleyenDeneme = nil
                sira.basla("esya")   // X162: POST cevabı önceki tam okumanın eşya alanlarından yenidir
                esyalar = esyalar.map { $0.id == s.item.id ? s.item : $0 }
                donanim = donanim.map { $0.id == s.item.id ? s.item : $0 }
                forgeTohumu = s.seed.hash
                forgeTetik += 1
                withAnimation(RDLMotion.honest(RDLMotion.state)) { forgeSonucu = s }
                if s.reforge {
                    SFXManager.shared.haptic(.successPop)
                    SKSesCalar.ortak.cal(.clang, kazanc: 0.6)
                } else if s.success {
                    SFXManager.shared.haptic(.successPop)
                    SKSesCalar.ortak.cal(.chime, kazanc: 0.6)
                } else {
                    SFXManager.shared.haptic(.warning)
                    SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                }
                await defteriOku(e.id)
            } catch {
                let h = SKLfkHatasi.sinifla(error)
                // Ağ düştüyse deneme sunucuda olmuş olabilir, 429'da işlenmedi → kimlik KALIR (aynı cevap, ikinci bedel yok).
                if h != .ulasilamadi, h != .sinirli { bekleyenDeneme = nil }
                SFXManager.shared.haptic(.warning)
                // «… · eşya tazelendi» ancak tazeleme bittikten sonra ekrana düşer (onay 118 K-1).
                if h.esyaTazelenir { await yenile() }
                forgeUyari = h
            }
        }
    }

    /// Eşyanın adalet kaydı (son 20; sheet son 5'ini çizer).
    func defteriOku(_ id: String) async {
        do {
            forgeDefterleri[id] = try await servis.demirciDefteri(id)
            forgeDefterHatasi[id] = nil
        } catch {
            // 571 (X133 deseni): sheet kapanınca `.task(id:)` iptal olur — iptal ağ satırı yazmaz (yeniden açılış yeniden sorar).
            if Task.isCancelled { return }
            forgeDefterHatasi[id] = SKLfkHatasi.sinifla(error)
        }
    }

    /// Sheet kapanınca son sonuç ve uyarı silinir (bir sonraki eşyada eski damga kalmaz).
    func demirciSifirla() {
        forgeSonucu = nil
        forgeUyari = nil
    }

    #if DEBUG
    /// Kare kapısı: koşunun deftere yazdığı vuruş zamanını kaydırır (sunucunun gerçek 422'si için).
    func probDefteriBoz() {
        guard var d = defter, let ilk = d.hits.first else { return }
        d.hits[0] = .init(i: ilk.i, tMs: min(44_000, ilk.tMs + 5_000))
        d.hits = [d.hits[0]] + d.hits.dropFirst().filter { $0.tMs > ilk.tMs + 5_000 }
        defter = d
    }
    #endif
}
