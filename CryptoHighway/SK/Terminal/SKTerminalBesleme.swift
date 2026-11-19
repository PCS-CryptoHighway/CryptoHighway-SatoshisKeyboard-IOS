//
//  SKTerminalBesleme.swift
//  CryptoHighway · Satoshi's Keyboard · terminalin canlı fiyat okuması (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Terminalin YAPRAKLARI fiyatı buradan okur (`SKTerminalBeslemeOkuyucu`):
//  piyasa kartı, grafik başlığı, kotasyon listesi, pozisyon kartı. Kök
//  (`SKTerminalKoku`) `PriceStore`u OKUMAZ — kök yaprak kuralı (not §6,
//  `sk_terminal_yaprak_guard`).
//
//  ═══ DÖRT HÂL, TEK SAYI (§4.5 · `SKTerminalTazelik` · X135) ═══════════════
//  · OFFLINE     adres yok · soket kopuk · sunucunun bütün fiyat akışı > 5 s
//                sessiz (son tik > 5 s ya da bağlanma > 8 s İLE birlikte)
//  · LAST TRADE  soket bağlı + akış canlı, ama bu sembolün son işlemi > 5 s
//                (ya da 8 s'de bu sembolden hiç işlem yok) — `.sonIslem`
//  · CONNECTING  soket bağlanıyor / bağlı ama bu sembolden henüz tik yok (≤ 8 s)
//  · LIVE        soket bağlı + bu sembolden ≤ 5 s'lik tik
//  OFFLINE'da son görülen fiyat "son görülen · N s" etiketiyle DURUR (§4.5);
//  uydurma yok, yedek fiyat yok (kaynak izi FK6JTC1W'nin iOS yarısı).
//
//  ═══ NEDEN `PriceStore`A DOKUNMAZ ════════════════════════════════════════
//  `PriceStore` Classic'in ortak deposu (mesaj başına tek yayın). Tik SAATİ
//  sembol başına burada tutulur; okuma 1 s'lik `.periodic` kadansında
//  (`surekli_kare_guard` S1 dışı: kare değil saniye).
//

import Combine
import OSLog
import QuartzCore
import SwiftUI

/// Sembol başına son tik anı. Uyanışın `SKBeslemeSaati`si yalnız BTC'yi
/// tutar; terminal dört piyasayı (BTC · ETH · SOL · JUP) tutar.
@MainActor
final class SKTerminalBeslemeSaati {
    static let ortak = SKTerminalBeslemeSaati()

    private var sonTik: [String: CFTimeInterval] = [:]
    /// Akış nabzı (X135): HERHANGİ bir sembolden son fiyat mesajının anı. Sunucu
    /// her 500 ms'lik flush'ta yalnız işlem olan sembolleri yollar; BTC'de işlem
    /// saniyede defalarca akar ⇒ bu saat susarsa sunucunun akışı susmuştur.
    private var sonAkisMesaji: CFTimeInterval?
    /// Sembol başına son 5 dk'nın tikleri (SK·AI okuması: "5 min +0.12%").
    /// Kaynak yalnız canlı WS; geçmiş uydurulmaz, pencere dolmadan sayı yok.
    private var gecmis: [String: [(atMs: Int, fiyat: Double)]] = [:]
    /// Soketin bağlanmaya başladığı an (CONNECTING süresi buradan).
    private var baglanmaBaslangici: CFTimeInterval?
    private var abonelik = Set<AnyCancellable>()

    private init() {
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] fiyatlar in
                MainActor.assumeIsolated { self?.isle(fiyatlar.keys.map { $0 }) }
            }
            .store(in: &abonelik)
        // X381 · #400: soketin açılış anlık görüntüsü (ve bu saat kurulmadan gelen tikler) defterdedir; ilk okumadan önce al.
        isle(Array(SKSonFiyatDefteri.ortak.hepsi().keys))
        RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] durum in
                MainActor.assumeIsolated {
                    switch durum {
                    case .connecting, .connected:
                        if self?.baglanmaBaslangici == nil { self?.baglanmaBaslangici = CACurrentMediaTime() }
                    default:
                        self?.baglanmaBaslangici = nil
                    }
                }
            }
            .store(in: &abonelik)
    }

    /// Gelen çerçevenin sembollerini işler. Fiyat ve GERÇEK an defterden (`SKSonFiyatDefteri`: damgasız çerçevede geliş anı,
    /// anlık görüntüde sunucunun `asOf` damgası) — bayat anlık görüntü tik saatine yaşıyla yazılır, «şimdi» diye değil.
    /// Akış nabzı da aynı andan: yalnız bayat fiyat taşıyan çerçeve canlı akış kanıtı değildir.
    private func isle(_ semboller: [String]) {
        let simdi = CACurrentMediaTime()
        let simdiMs = Int((simdi * 1000).rounded())
        let duvarMs = Date().timeIntervalSince1970 * 1000
        for sembol in semboller {
            let s = Self.temizle(sembol)
            guard let k = SKSonFiyatDefteri.ortak.oku(s), k.fiyat > 0 else { continue }
            let yas = SKSonFiyatDefteri.yasMs(anMs: k.anMs, simdiMs: duvarMs)
            let an = simdi - min(Double(yas) / 1000, 86_400)     // damgasız kayıt (Int.max) = bir gün eski: taşma yok, taze değil
            sonTik[s] = max(sonTik[s] ?? an, an)
            sonAkisMesaji = max(sonAkisMesaji ?? an, an)
            guard yas <= SKAjan.izlemePenceresiMs, (gecmis[s]?.last?.atMs ?? Int.min) <= simdiMs - yas else { continue }
            gecmis[s, default: []].append((simdiMs - yas, k.fiyat))
            gecmis[s]?.removeAll { simdiMs - $0.atMs > SKAjan.izlemePenceresiMs }
        }
    }

    /// `BTCUSDT` → `BTC` (`SKBeslemeSaati` ile aynı temizleme).
    nonisolated static func temizle(_ sembol: String) -> String {
        sembol.buyukHarf(.kod)
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")
    }

    func yasMs(_ sembol: String, simdi: CFTimeInterval) -> Int? {
        sonTik[Self.temizle(sembol)].map { Int(((simdi - $0) * 1000).rounded()) }
    }

    /// WS'ten bu sembol için gelen SON fiyat (C4 ölçümü; `PriceStore`dan bağımsız).
    func sonFiyat(_ sembol: String) -> Double? {
        gecmis[Self.temizle(sembol)]?.last?.fiyat
    }

    /// Son 5 dk hareketi (`SKAjan.hareketPct`); pencere ≥ 60 s dolmadan `nil`.
    func hareketPct(_ sembol: String) -> Double? {
        SKAjan.hareketPct(gecmis: gecmis[Self.temizle(sembol)] ?? [],
                          simdiMs: Int((CACurrentMediaTime() * 1000).rounded()))
    }

    /// Herhangi bir sembolden son fiyat mesajının yaşı (`nil` = bu oturumda hiç).
    func akisYasiMs(simdi: CFTimeInterval) -> Int? {
        sonAkisMesaji.map { Int(((simdi - $0) * 1000).rounded()) }
    }

    func baglanmaSuresiMs(simdi: CFTimeInterval) -> Int? {
        baglanmaBaslangici.map { Int(((simdi - $0) * 1000).rounded()) }
    }
}

enum SKTerminalBesleme {
    /// X381 (ölçüm `TF-2017-kanit/x381-ilk-acilis/`): soket açılışın ≈ 2. saniyesinde tik almaya başlar, ama fiyat deposu
    /// (`PriceStore`) ve tik saati ilk okunduklarında — Terminal kurulunca, ≈ 6,5. sn — dinlemeye başlıyordu; aradaki tikler
    /// düşüyor, ilk karede BTC «—» + «Canlı fiyata bağlanıyor» görünüyordu (ETH dolu: o saniyede yalnız o işlem gördü).
    /// Açılış ön yüklemesi ikisini video sürerken kurar: Terminal ilk karesinde son gerçek tiki ve yaşını bilir.
    /// Veri uydurulmaz — tik gelmediyse hâl bugünkü gibi BAĞLANIYOR.
    @MainActor static func erkenDinle() {
        _ = PriceStore.shared
        _ = SKTerminalBeslemeSaati.ortak
    }

    /// Saf hâl hesabı (§4.5 · X135). Karar `SKTerminalTazelik.hal`de (çekirdek,
    /// çalışan sınavı `tools/numbers/sk_besleme_son_islem_guard.py`); burada eşleme.
    static func durum(adresVar: Bool, soket: RealTimeService.State, tikVar: Bool,
                      sonTikYasiMs: Int?, akisYasiMs: Int?, baglanmaSuresiMs: Int?) -> SKBeslemeDurumu {
        let h = SKTerminalTazelik.hal(adresVar: adresVar,
                                      soketBagli: soket == .connected,
                                      soketBaglaniyor: soket == .connecting,
                                      sonTikYasiMs: tikVar ? sonTikYasiMs : nil,
                                      akisYasiMs: akisYasiMs,
                                      baglanmaSuresiMs: baglanmaSuresiMs)
        switch h {
        case .canli: return .canli
        case .baglaniyor: return .baglaniyor
        case .sonIslem: return .sonIslem
        case .cevrimdisi: return .cevrimdisi
        }
    }
}

/// Terminal yapraklarının ortak okuması: `(durum, tik, sonTikYasiMs)`.
struct SKTerminalBeslemeOkuyucu<Icerik: View>: View {
    let sembol: String
    let icerik: (SKBeslemeDurumu, TickerData?, Int?) -> Icerik

    @ObservedObject private var fiyatlar = PriceStore.shared
    @State private var soket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value

    init(sembol: String, @ViewBuilder icerik: @escaping (SKBeslemeDurumu, TickerData?, Int?) -> Icerik) {
        self.sembol = sembol
        self.icerik = icerik
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: Double(SKTerminalTazelik.denetimMs) / 1000)) { _ in
            let temiz = SKTerminalBeslemeSaati.temizle(sembol)
            let tik = fiyatlar.tickers[temiz] ?? fiyatlar.tickers[temiz + "USDT"]
            #if DEBUG
            let _ = SKBeslemeSapmaOlcumu.olc(sembol: temiz, gosterilen: tik?.price,
                                     ciplak: fiyatlar.tickers[temiz]?.price,
                                     usdt: fiyatlar.tickers[temiz + "USDT"]?.price,
                                     wsSon: SKTerminalBeslemeSaati.ortak.sonFiyat(temiz))
            #endif
            let simdi = CACurrentMediaTime()
            let yas = SKTerminalBeslemeSaati.ortak.yasMs(temiz, simdi: simdi)
            let durum = SKTerminalBesleme.durum(
                adresVar: APIConfig.adres != nil, soket: soket, tikVar: tik != nil,
                sonTikYasiMs: yas,
                akisYasiMs: SKTerminalBeslemeSaati.ortak.akisYasiMs(simdi: simdi),
                baglanmaSuresiMs: SKTerminalBeslemeSaati.ortak.baglanmaSuresiMs(simdi: simdi))
            icerik(durum, tik, yas)
        }
        .onReceive(RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)) { soket = $0 }
    }
}

/// X287 (KARAR 161 c · X253): birden çok sembolün hâli tek okumada — `SKTerminalBeslemeOkuyucu` ile AYNI girdiler
/// (`SKTerminalBesleme.durum`: adres · soket · tik · son tik yaşı · akış yaşı · bağlanma süresi) ve AYNI kadans
/// (`SKTerminalTazelik.denetimMs`). PİYASALAR şerit rozeti okur; eski seçili-coin okuyucusunun yerini alır.
struct SKTerminalSeritOkuyucu<Icerik: View>: View {
    let semboller: [String]
    let icerik: ([SKBeslemeDurumu]) -> Icerik

    @ObservedObject private var fiyatlar = PriceStore.shared
    @State private var soket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value

    init(semboller: [String], @ViewBuilder icerik: @escaping ([SKBeslemeDurumu]) -> Icerik) {
        self.semboller = semboller
        self.icerik = icerik
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: Double(SKTerminalTazelik.denetimMs) / 1000)) { _ in
            let simdi = CACurrentMediaTime()
            let saat = SKTerminalBeslemeSaati.ortak
            let durumlar = semboller.map { s -> SKBeslemeDurumu in
                let temiz = SKTerminalBeslemeSaati.temizle(s)
                let tik = fiyatlar.tickers[temiz] ?? fiyatlar.tickers[temiz + "USDT"]
                return SKTerminalBesleme.durum(
                    adresVar: APIConfig.adres != nil, soket: soket, tikVar: tik != nil,
                    sonTikYasiMs: saat.yasMs(temiz, simdi: simdi),
                    akisYasiMs: saat.akisYasiMs(simdi: simdi),
                    baglanmaSuresiMs: saat.baglanmaSuresiMs(simdi: simdi))
            }
            icerik(durumlar)
        }
        .onReceive(RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)) { soket = $0 }
    }
}

#if DEBUG
/// E2E 09-28 **C4 — yalnız ölçüm, düzeltme yok.** Denetimde kart bir kez $84,304.00
/// gösterdi; sunucu tikleri o aralıkta 84.390'ın altına inmemişti. Yeniden
/// üretilemedi. Bu ölçüm, kartın okuduğu `PriceStore` fiyatı ile bu dosyanın
/// WS'ten kaydettiği son tik arasındaki sapmayı (> 2 bps) ve iki anahtarın
/// (`BTC` · `BTCUSDT`) ayrı fiyat taşıyıp taşımadığını `os_log`a yazar:
/// `log show --predicate 'subsystem == "sk.terminal"'`. Aynı sapma bir kez yazılır.
@MainActor
enum SKBeslemeSapmaOlcumu {
    private static let gunluk = Logger(subsystem: "sk.terminal", category: "besleme")
    private static var yazilan: Set<String> = []
    static let esikBps = 2.0

    static func olc(sembol: String, gosterilen: Double?, ciplak: Double?, usdt: Double?, wsSon: Double?) {
        guard let g = gosterilen, g > 0 else { return }
        var notlar: [String] = []
        if let w = wsSon, w > 0, abs(g - w) / w * 10_000 > esikBps {
            notlar.append("gosterilen=\(g) wsSon=\(w) sapmaBps=\(String(format: "%.1f", abs(g - w) / w * 10_000))")
        }
        if let c = ciplak, let u = usdt, c != u {
            notlar.append("ikiAnahtar ciplak=\(c) usdt=\(u)")
        }
        guard !notlar.isEmpty else { return }
        let anahtar = sembol + "|" + notlar.joined(separator: ";")
        guard yazilan.insert(anahtar).inserted else { return }
        gunluk.notice("C4 SAPMA \(sembol, privacy: .public) \(notlar.joined(separator: " · "), privacy: .public)")
    }
}
#endif
