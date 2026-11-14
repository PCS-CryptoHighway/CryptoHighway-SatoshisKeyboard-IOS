//
//  YedekFiyat.swift
//  CryptoHighway · iOS yedek fiyat kipi (X227 · X163-S2)
//
//  WS sustuğunda fiyatın yedeği artık Server `/market/prices.olcum`: Binance tikinden, coin başına
//  ölçüm anı (`asOf`, ms) ve tazelik eşiği (`tazeMs`) ile (Server X226). Eskiden yedek CoinGecko
//  `/market/tickers` idi: sunucuda 30 sn önbellek, zaman damgası yok (X163 ölçümü: sakin piyasada BTC
//  ortalama $69, en çok $88,72 geride). Server tik yoksa ya da eşikten eskiyse coini `olcum`a koymaz —
//  yedek fiyat uydurulmaz, rozet dürüstçe LIVE değildir (plan §0.3 «Her şey gerçek»).
//
//  Rozet kuralı (X163 bulgusu): soket bağlı olmak tek başına LIVE değildir. Eskiden Pro rozeti
//  `lastPrice > 0 && soket bağlı` ise LIVE diyordu — Server akışı durunca CoinGecko yedeği ya da
//  grafiğin son noktası LIVE görünüyordu. Artık LIVE = depodaki fiyatın anı coin eşiği içinde.
//
//  Yalnız Foundation (`x227_yedek_fiyat_guard` swiftc'de `CanliOncelik` + `SKTerminalTazelik` ile derler).
//

import Foundation

enum YedekFiyat {
    /// Server `/market/prices` › `olcum[coin]`.
    struct Olcum: Decodable, Equatable {
        let price: Double
        /// Ölçüm anı, epoch ms (son Binance tiki).
        let asOf: Double
        /// Coin başına tazelik eşiği, ms (Server `COIN_TAZE_MS`).
        let tazeMs: Int
    }

    /// Ölçüm kendi eşiği içinde mi (sınır dahil taze). Saat kayması: gelecekteki an yaş 0 sayılır.
    static func olcumTaze(_ o: Olcum, simdi: TimeInterval) -> Bool {
        guard o.price > 0, o.tazeMs > 0 else { return false }
        return max(0, simdi * 1000 - o.asOf) <= Double(o.tazeMs)
    }

    /// Yedek ölçüm depoya yazabilir mi: sembolün WS tiki bayat ya da yok (`CanliOncelik.yanitYazar`),
    /// ölçüm taze ve depodaki son gerçek fiyattan yeni (eski ölçüm geri sarmaz).
    static func yazar(_ o: Olcum, sonCanliAn: TimeInterval?, sonFiyatAn: TimeInterval?, simdi: TimeInterval) -> Bool {
        guard CanliOncelik.yanitYazar(sonCanliAn: sonCanliAn, simdi: simdi) else { return false }
        guard olcumTaze(o, simdi: simdi) else { return false }
        if let an = sonFiyatAn, o.asOf / 1000 <= an { return false }
        return true
    }

    /// Depodaki fiyat taze mi: son gerçek fiyatın anı (WS: geliş anı · yedek: `asOf`) eşik içinde.
    static func taze(sonFiyatAn: TimeInterval?, esikMs: Int, simdi: TimeInterval) -> Bool {
        guard let an = sonFiyatAn else { return false }
        return max(0, simdi - an) * 1000 <= Double(esikMs)
    }

    enum Rozet: Equatable { case canli, baglaniyor, sonIslem, cevrimdisi }

    /// Pro besleme rozeti. `fiyatTaze`: bu sembolün depodaki fiyatı eşik içinde. `akisCanli`: depoda eşik içinde
    /// en az bir sembol var (Server akışı yaşıyor) — sembol sessizse LAST TRADE (X135), akış ölüyse OFFLINE.
    static func rozet(adresVar: Bool, keyPiyasasi: Bool, lastPrice: Double, fiyatTaze: Bool,
                      yukleniyor: Bool, akisCanli: Bool) -> Rozet {
        guard !keyPiyasasi, adresVar else { return .cevrimdisi }
        if lastPrice > 0 && fiyatTaze { return .canli }
        if yukleniyor { return .baglaniyor }
        if lastPrice > 0 && akisCanli { return .sonIslem }
        return .cevrimdisi
    }
}
