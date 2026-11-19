//
//  PriceStore.swift
//  CryptoHighway
//
//  Fiyat verisi backend WebSocket'ten gelir (market:price_update)
//  iOS hiçbir dış API'ye direkt bağlanmaz (Dumb Client)
//

import Combine
import QuartzCore  // CACurrentMediaTime — takılma anıyla AYNI saat
import Foundation
import SwiftUI

struct TickerData: Equatable {
    var price: Double
    /// X338 (2026-11-16): 24 sa yüzdesi BİLİNMİYORSA `nil` — eskiden `?? 0` ile 0 yazılıyordu ve arama satırı «%0,00»
    /// basıyordu (aynı anda Piyasa başlığı ETH «+%2,29»). Bilinmeyen sayı 0 diye yazılmaz; gösteren «—» basar.
    var changePercent: Double?
    var direction: PriceDirection = .neutral
}

enum PriceDirection {
    case up, down, neutral
}

extension PriceDirection {
    var color: Color {
        switch self {
        case .up: return Color.rdlKazancCH
        case .down: return Color.rdlZararCH
        case .neutral: return Color.rdlMetin
        }
    }
}

@MainActor
final class PriceStore: ObservableObject {
    static let shared = PriceStore()

    @Published var tickers: [String: TickerData] = [:]
    /// X157: sembolün son WS tiki (yayın üretmez). Yanıt fiyatı (`applyBatch` · `manualUpdate`) yalnız bu
    /// bayatsa yazar (`CanliOncelik`); WS tazeyken yoklama yalnız 24 sa yüzdesini tazeler.
    private(set) var canliAn: [String: TimeInterval] = [:]
    /// X227: sembolün depodaki son GERÇEK fiyatının anı (WS: geliş anı · yedek: Server `olcum.asOf`). Rozet tazeliği
    /// buradan (`taze`); yayın üretmez.
    private(set) var fiyatAn: [String: TimeInterval] = [:]
    /// X227: coin başına tazelik eşiği (Server `olcum.tazeMs`; bilinmiyorsa terminalin 5 sn'si).
    private(set) var esikMs: [String: Int] = [:]
    /// K163 (c): sembolün Binance 24 sa açılışı (`/market/tickers` `open24h` + `open24hAt`). Varken listedeki yüzde canlı
    /// fiyattan türer (`SK24SaatDegisim.yuzde` — Pro başlığıyla aynı formül); yokken CoinGecko yüzdesi aynen (d).
    /// X350: defter (`SK24SaatAcilisDefteri`, saf) — alansız okuma kaydı SİLMEZ, ama kayıt YAŞLANIR: sunucunun bir tazeleme
    /// turundan (60 sn) eskiyse alansız yanıt yeniden okutur, iki turdan (120 sn) eskiyse bırakılır (`acilisYasiniDenetle`).
    /// Yayın üretmez.
    private(set) var acilisDefteri = SK24SaatAcilisDefteri()
    /// Sembol → açılış fiyatı (yalnız yaş sınırını aşmamış kayıtlar). Sözlük defterin kendi alanıdır: kopya üretmez.
    var gun24Acilis: [String: Double] { acilisDefteri.fiyatlar }
    /// X350: sembolün son GELEN (CoinGecko) 24 sa yüzdesi — açılış bırakılınca listenin döneceği sayı. Yayın üretmez.
    private var sonGelenYuzde: [String: Double] = [:]
    /// X227: tazelik denetim saati (`SKTerminalTazelik.denetimMs`, 1 sn) — ağsız; tazelik yeni yazım gelmese de düşer,
    /// rozet bunu bu tikte görür. Dinleyen bayrağını yalnız değişince yazar (kare başına yayın yok).
    let tazelikTiki = Timer.publish(every: Double(SKTerminalTazelik.denetimMs) / 1000, on: .main, in: .common)
        .autoconnect()
        .share()

    /// 🔴 YAYIN SAYACI (2026-08-24, FIX'TEN SONRA anlam değişti) —
    /// Şimdi **`self.tickers = next` atamasının fiili sayısı** — yani gerçek
    /// `objectWillChange` yayın adedini yansıtır.
    ///
    /// GEÇMİŞ (fix öncesi): her `updatePrice` çağrısı sözlüğe **tek satırlık
    /// atama** yapardı ve o atama `@Published`ın `willSet`ini tetiklerdi.
    /// `listenToBackendPrices` gelen her mesajda `for` döngüsünde HER coin
    /// için 2 çağrı yapıyordu — N coin = **2N yayın**. Ölçüm bunu doğruladı:
    /// prod `kok·orta` fazda PS pub 186-234/30sn (~6-8/sn).
    ///
    /// ŞİMDİ (fix sonrası): `applyBatch` sözlüğün TAMAMINI tek atamayla
    /// yenileyip sayacı **bir kez** artırıyor. N coin taşıyan bir mesaj
    /// artık **tek yayın** üretir. Beklenen düşüş: ~6-8/sn → ~0.5-1/sn.
    ///
    /// Alan `FpsTracker` tarafından okunur ve `perf_sample.priceStorePub`
    /// olarak gönderilir; sonraki ölçüm turu fix'in etkisini otomatik gösterir
    /// — sayı düştüyse Terminal `uzun` faz hitch'inin de düşmesi beklenir.
    /// ⚠ SAYAÇ, DAVRANIŞ DEĞİL: `Int`, `@Published` değil, yayın üretmez.
    private(set) var yayinSayaci: Int = 0

    /// 🔴 SON YAYININ ANI — `CACurrentMediaTime()` ölçeğinde (2026-09-14).
    ///
    /// NİYE VAR: `yayinSayaci` bir PENCERE toplamıdır ve *"bu 30 sn'de 56
    /// yayın oldu"* der. Ama takılma bir ANDA olur; pencere toplamı o anı
    /// gösteremez. İlk gerçek cihaz ölçümü bunu somut olarak kanıtladı:
    /// `acilis` penceresinde yayın 54 · takılma 33.6, `orta` penceresinde
    /// yayın 56 · takılma 72.6 — **yayın aynı, takılma iki katı.** Yani
    /// pencere sayısı hipotezi ne doğrular ne çürütür.
    ///
    /// Bu alan takılma KARESİNDE okunur: son yayın bir kare önce olduysa
    /// takılma "fiyat" adresine, olmadıysa "diger" adresine yazılır. Hipotez
    /// böylece ölçülebilir hâle gelir.
    ///
    /// ⚠ SAYAÇ GİBİ: `@Published` DEĞİL, yayın ÜRETMEZ.
    private(set) var sonYayinAt: CFTimeInterval = 0

    private var cancellables = Set<AnyCancellable>()

    private init() {
        listenToBackendPrices()
    }

    /// Backend WebSocket'ten gelen market:price_update mesajlarını dinle.
    /// 2026-05-02 — Hem `BTC` hem `BTCUSDT` formuna yaz: PositionsViewModel
    /// "BTC" lookup yapar, MarketViewModel.listenToPriceStore self.symbol
    /// "BTC" formatında, eski USDT-formatted leaf'ler "BTCUSDT" formatında
    /// — her iki path da match eder.
    private func listenToBackendPrices() {
        // X381 · #400: fiyatın GERÇEK anı defterden (`SKSonFiyatDefteri`) — sıradan çerçevede geliş anı, soket açılışındaki
        // anlık görüntüde sunucunun `asOf` damgası. Bayat anlık görüntü `canliAn` / `fiyatAn`a «şimdi» diye yazılmaz.
        let isle: ([String: Double]) -> Void = { [weak self] prices in
                guard let self else { return }
                // 🔴 BATCH — mesaj başına TEK yayın. Fix öncesi bu blok N coin
                // için 2N `updatePrice` çağrısı yapıyor, her biri `tickers`e
                // ayrı ayrı atama yapıp `@Published` `willSet`ini tetikliyordu.
                // Şimdi tüm hesaplar geçici `next` üzerinde birikir; **son
                // satır** sözlüğü tek atamayla yeniler ⇒ SwiftUI için 1 yayın.
                var next = self.tickers  // COW: yalnız gerçekten değiştirilirse ayrılır
                let gelis = Date().timeIntervalSince1970
                for (symbol, price) in prices {
                    let upper = symbol.buyukHarf(.kod)
                    let base = upper
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "")
                    guard !base.isEmpty, price > 0 else { continue }
                    // Denetim 2 Ş1: fiyat DA an da AYNI defter kaydından. Defter eski damgalı anlık görüntüyle yeni kaydı
                    // ezmez; çerçevenin fiyatı yazılsaydı 60 sn'lik fiyat yeni kaydın anıyla (1 sn yaşında) görünürdü.
                    let kayit = SKSonFiyatDefteri.ortak.oku(base)
                    let price = kayit?.fiyat ?? price   // çerçevenin fiyatını gölgeler: aşağısı yalnız kaydın fiyatını görür
                    let simdi = min(gelis, kayit.map { $0.anMs / 1000 } ?? gelis)
                    for sym in [base, base + "USDT"] {
                        self.putInto(&next, symbol: sym, price: price, pct: self.yuzde24(sym, fiyat: price, eski: next[sym]?.changePercent))
                    }
                    self.canliAn[base] = simdi
                    self.canliAn[base + "USDT"] = simdi
                    self.fiyatAn[base] = simdi
                    self.fiyatAn[base + "USDT"] = simdi
                }
                self.tickers = next        // TEK yayın
                self.yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()     // gerçek yayın adedi
            }
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink(receiveValue: isle)
            .store(in: &cancellables)
        // Depo kurulmadan gelen çerçeveler (anlık görüntü bağlantı başına bir kez gelir) defterden tohumlanır.
        let tohum = SKSonFiyatDefteri.ortak.hepsi().mapValues(\.fiyat)
        if !tohum.isEmpty { isle(tohum) }
    }

    /// Sözlüğün YEREL kopyasına yön hesabıyla atama yapan yardımcı.
    /// `@Published` yayını ÜRETMEZ — çağıran sözlüğün tamamını atamalıdır.
    /// Ayıklandı ki hem `listenToBackendPrices` hem `updateWithTickers`
    /// aynı yön mantığını paylaşsın (drift yasağı).
    private func putInto(
        _ dict: inout [String: TickerData],
        symbol: String, price: Double, pct: Double?
    ) {
        let old = dict[symbol]
        var newDirection: PriceDirection = .neutral
        if let oldPrice = old?.price {
            if price > oldPrice {
                newDirection = .up
            } else if price < oldPrice {
                newDirection = .down
            } else {
                newDirection = old?.direction ?? .neutral
            }
        }
        dict[symbol] = TickerData(
            price: price,
            changePercent: pct,
            direction: newDirection
        )
    }

    /// 🔴 TOPLU GÜNCELLEME — N girdi, TEK yayın (2026-08-24).
    ///
    /// NEDEN: `listenToBackendPrices` 2026-08-24'te batch'e çevrildi ama
    /// **gerçek toplu yazıcı `PriceTickService` dokunulmadan kaldı** — orada
    /// döngü içinde `updatePrice` iki kez (base + baseUSDT) çağrılıyordu.
    /// Ölçüm: dosyanın kendi yorumuna göre 10-15 coin ⇒ **tek tick'te 20-30
    /// `objectWillChange` yayını**, her biri tam sözlük kopyasıyla, ve hepsi
    /// TEK SENKRON BLOKTA. Her yayın `PositionsViewModel`in sink'ini
    /// tetikliyor, o da her seferinde O(N) sözlük yeniden kuruyor ⇒ tick
    /// başına **O(N²)**. Hitch için en kötü şekil: yayılmış değil, patlama.
    ///
    /// Çağıran base/USDT ikizlerini KENDİSİ verir (dönüşüm kuralı ona ait);
    /// burada yalnız tek atama ve tek yayın olur.
    ///
    /// X227 (X163-S2): yedek kaynak artık Server `/market/prices.olcum` (Binance tiki, coin başına an + eşik);
    /// CoinGecko `/market/tickers` fiyatı depoya yazılmaz. Ölçüm yalnız `YedekFiyat.yazar` iken yazılır: WS bayat,
    /// ölçüm kendi eşiği içinde, depodakinden yeni. Yazılmayan coin depoda eski anıyla kalır → rozet LIVE değil.
    func applyYedek(_ olcum: [String: YedekFiyat.Olcum], simdi: TimeInterval = Date().timeIntervalSince1970) {
        guard !olcum.isEmpty else { return }
        var next = tickers
        var yazildi = false
        for (coin, o) in olcum {
            let base = coin.buyukHarf(.kod)
            for sym in [base, base + "USDT"] {
                esikMs[sym] = o.tazeMs
                guard YedekFiyat.yazar(o, sonCanliAn: canliAn[sym], sonFiyatAn: fiyatAn[sym], simdi: simdi) else { continue }
                putInto(&next, symbol: sym, price: o.price, pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent))
                fiyatAn[sym] = o.asOf / 1000
                yazildi = true
            }
        }
        guard yazildi else { return }
        tickers = next
        yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()
    }

    /// K163 (c): 24 sa yüzdesi — Binance açılışı varsa canlı fiyattan (`SK24SaatDegisim.yuzde`), yoksa gelen yüzde aynen.
    /// X338: yüzde hiç bilinmiyorsa (`eski == nil`) yalnız Binance açılışından türer; açılış da yoksa `nil` kalır (0 değil).
    private func yuzde24(_ sym: String, fiyat: Double, eski: Double?) -> Double? {
        guard let eski else {
            let turetilen = SK24SaatDegisim.yuzde(referans: gun24Acilis[sym], canli: fiyat, gelenYuzde: .nan)
            return turetilen.isFinite ? turetilen : nil
        }
        return SK24SaatDegisim.yuzde(referans: gun24Acilis[sym], canli: fiyat, gelenYuzde: eski)
    }

    /// X227: 24 sa yüzdesi (`/market/tickers`) — YALNIZ yüzde; fiyat yazılmaz, olmayan sembol açılmaz.
    /// K163 (c)+(d): Binance açılışı (`acilis` + `acilisAn` = `open24h` + `open24hAt`) her okumada tazelenir; varsa yüzde
    /// depodaki canlı fiyattan türer. Açılış değişince de yayın (Pro başlığı referansı buradan okur).
    /// X350: okumada açılış YOKSA bilinen kayıt KALIR (silinmez) — Server Binance'i en çok 1,5 sn bekler, geç kalan okumada
    /// alanı koymaz (`acilis24.ts`; 11-16 yakalandı: 2,03 sn'lik yanıtta 0 / 4, sonrakinde 4 / 4). Eskiden o tek okuma
    /// açılışı siliyor, arama satırı CoinGecko yüzdesine dönüyor, başlık Binance referansında kalıyordu (satır «+0.42%»,
    /// başlık «+0.56%»). Ama kayıt SÜRESİZ tutulmaz: yaşı defterde sayılır, sınırı aşan kayıt her okumada ve
    /// `acilisYasiniDenetle`de bırakılır (denetim tur 10 § 1). Hiç açılışı olmayan coin bugünkü hâlde: CoinGecko yüzdesi (d).
    func applyYuzdeler(_ girdiler: [(symbol: String, pct: Double, acilis: Double?, acilisAn: Double?)],
                       simdi: TimeInterval = Date().timeIntervalSince1970) {
        var next = tickers
        var degisti = yaslananlariBirak(simdi: simdi, next: &next)
        for g in girdiler {
            sonGelenYuzde[g.symbol] = g.pct
            if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }
            guard let eski = next[g.symbol] else { continue }
            let pct = SK24SaatDegisim.yuzde(referans: gun24Acilis[g.symbol], canli: eski.price, gelenYuzde: g.pct)
            if eski.changePercent != pct {
                next[g.symbol]?.changePercent = pct
                degisti = true
            }
        }
        guard degisti else { return }
        tickers = next
        yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()
    }

    /// X350 — yaşı sınırı aşan açılışları bırakır; o sembollerin yüzdesi son gelen CoinGecko yüzdesine döner (K163 d).
    /// Bir şey bırakıldıysa `true` (çağıran yayınlar: başlık referansı depodan okur, açılışın gittiğini görmeli).
    private func yaslananlariBirak(simdi: TimeInterval, next: inout [String: TickerData]) -> Bool {
        let giden = acilisDefteri.yaslananlariBirak(simdi: simdi)
        for sembol in giden where next[sembol] != nil { next[sembol]?.changePercent = sonGelenYuzde[sembol] }
        return !giden.isEmpty
    }

    /// X350 — açılışların yaş denetimi. 1 sn kadansında, yalnız bir piyasa ekranı açıkken çağrılır (`PriceTickService
    /// .acilislariYokla`); fiyat tikinde DEĞİL. Yalnız bir kayıt bırakıldıysa yayınlar. Dönen: defter okuma istiyor mu
    /// (bir tazeleme turundan eski kayıt ya da bırakılıp dönmemiş sembol).
    func acilisYasiniDenetle(simdi: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        var next = tickers
        if yaslananlariBirak(simdi: simdi, next: &next) {
            tickers = next
            yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()
        }
        return acilisDefteri.okumaIster(simdi: simdi)
    }

    /// X350 — alansız yanıt bu sembol için yeniden okutur mu (açılış hiç yok ya da bir tazeleme turundan eski).
    func acilisTazelenmeli(_ symbol: String, simdi: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        acilisDefteri.tazelenmeli(symbol, simdi: simdi)
    }

    /// X227: sembolün depodaki fiyatı coin eşiği içinde mi (rozet LIVE'ın tek kapısı).
    func taze(_ symbol: String, simdi: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        YedekFiyat.taze(sonFiyatAn: fiyatAn[symbol], esikMs: esikMs[symbol] ?? SKTerminalTazelik.tazeMs, simdi: simdi)
    }

    /// X227: depoda eşik içinde en az bir sembol var mı (Server fiyat akışı yaşıyor; X135 LAST TRADE ayrımı).
    func akisCanli(simdi: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        fiyatAn.keys.contains { taze($0, simdi: simdi) }
    }

    /// Dış API — TEK atama + TEK yayın (backward-compat).
    func updatePrice(symbol: String, price: Double, pct: Double?) {
        var next = tickers
        putInto(&next, symbol: symbol, price: price, pct: pct)
        tickers = next
        yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()
    }

    func manualUpdate(symbol: String, price: Double) {
        // X157: yanıt fiyatı (24 sa ticker) WS tazeyken yazılmaz.
        guard yanitYazar(symbol) else { return }
        let currentPct = tickers[symbol]?.changePercent   // X338: bilinmiyorsa nil kalır
        updatePrice(symbol: symbol, price: price, pct: currentPct)
    }

    /// X157: REST/yoklama fiyatı bu sembole yazabilir mi (son WS tiki bayat ya da yok).
    func yanitYazar(_ symbol: String, simdi: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        CanliOncelik.yanitYazar(sonCanliAn: canliAn[symbol], simdi: simdi)
    }

    /// 24h ticker listesini toplu uygular — TEK yayın.
    func updateWithTickers(_ list: [Ticker24h]) {
        var next = tickers
        for item in list {
            if let price = Double(item.lastPrice),
               let pct = Double(item.priceChangePercent) {
                putInto(&next, symbol: item.symbol, price: price, pct: pct)
            }
        }
        tickers = next
        yayinSayaci &+= 1; sonYayinAt = CACurrentMediaTime()
    }
}
