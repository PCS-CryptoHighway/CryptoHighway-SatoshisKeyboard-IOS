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
//  ═══ ÜÇ HÂL, TEK SAYI (§4.5 · `SKTerminalTazelik`) ════════════════════════
//  · OFFLINE     adres yok · soket kopuk · son tik > 5 s · bağlanma > 8 s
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
                let simdi = CACurrentMediaTime()
                let simdiMs = Int((simdi * 1000).rounded())
                for (sembol, fiyat) in fiyatlar where fiyat > 0 {
                    MainActor.assumeIsolated {
                        let s = Self.temizle(sembol)
                        self?.sonTik[s] = simdi
                        self?.gecmis[s, default: []].append((simdiMs, fiyat))
                        self?.gecmis[s]?.removeAll { simdiMs - $0.atMs > SKAjan.izlemePenceresiMs }
                    }
                }
            }
            .store(in: &abonelik)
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

    func baglanmaSuresiMs(simdi: CFTimeInterval) -> Int? {
        baglanmaBaslangici.map { Int(((simdi - $0) * 1000).rounded()) }
    }
}

enum SKTerminalBesleme {
    /// Saf hâl hesabı (§4.5). Girdiler dışarıdan, yan etki yok.
    static func durum(adresVar: Bool, soket: RealTimeService.State, tikVar: Bool,
                      sonTikYasiMs: Int?, baglanmaSuresiMs: Int?) -> SKBeslemeDurumu {
        guard adresVar else { return .cevrimdisi }
        switch soket {
        case .connected, .connecting:
            if tikVar, let yas = sonTikYasiMs {
                return SKTerminalTazelik.bayat(yasMs: yas) ? .cevrimdisi : .canli
            }
            if let g = baglanmaSuresiMs, SKTerminalTazelik.baglanmaDoldu(gecenMs: g) { return .cevrimdisi }
            return .baglaniyor
        case .disconnected, .closing, .failed:
            return .cevrimdisi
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
                baglanmaSuresiMs: SKTerminalBeslemeSaati.ortak.baglanmaSuresiMs(simdi: simdi))
            icerik(durum, tik, yas)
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
