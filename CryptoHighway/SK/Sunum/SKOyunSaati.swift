//
//  SKOyunSaati.swift
//  CryptoHighway · Satoshi's Keyboard (M5 · I6-b)
//
//  OYUN SAATİ — `SKSaat` + `SKSistemZamani` + `GET /sk/time`, tek örnek
//  ====================================================================
//
//  `SKSaat` (saf, `SK/Cekirdek`) sunucu farkını tutar; bu dosya onu gerçek
//  kaynağa bağlar: sistem saati `SKSistemZamani`, sunucu anı `GET /sk/time`
//  (kimlik öncesi uç, `security: []`). Gidiş-dönüş monoton saatle ölçülür ve
//  yarısı sunucu anına eklenir (`SKSaat.hizala` başlığı).
//
//  Presenter `saat` gücüyle sunucunun `/sk/time` ofsetini kaydırırsa
//  (yalnız üretim dışı + kum havuzu, Server `sunum.saat.ts`), yeniden hizalama
//  kaymış anı okur — panelin "game" satırı sunucunun gördüğü saattir.
//  #500 (#436 yol 1): Train bu kaymayı OKUMAZ — Server Train'i duvar saatinde
//  tutar; `trainSaat` aynı cevabın `epochMs − saatOfsetMs` anıyla hizalanır.
//
//  ⚠ HİZALANMADIYSA SÖYLER: `durum == .hizalanmadi/.ulasilamadi` iken ekran
//    "not aligned" basar; cihaz saatini sunucu saati gibi göstermez.
//  ⚠ İLK OKUYUCU SUNUM PANELİ. Geri sayım yazan M3/M4 ekranları `Date()`dan
//    buna sonra geçer (M5 notu §7.4) — bu taşta değil.
//

import Combine
import Foundation
import Observation

@MainActor
@Observable
final class SKOyunSaati {
    static let ortak = SKOyunSaati()

    enum Durum: Equatable { case hizalanmadi, hizalaniyor, hizalandi, ulasilamadi }

    private(set) var saat = SKSaat()
    /// #500 · Train saati: aynı `/sk/time` cevabının DUVAR anıyla (`epochMs − saatOfsetMs`) hizalanır. Sunum ofseti
    /// ≠ 0 iken Train kartı sunucunun 409 verdiği ms'de kapanır; ofset 0 (üretim) iken `saat` ile aynıdır.
    private(set) var trainSaat = SKSaat()
    private(set) var durum: Durum = .hizalanmadi
    /// Son hizalamanın gidiş-dönüşü (ms); ölçülmediyse `nil`.
    private(set) var gidisDonusMs: Int64?

    @ObservationIgnored let kaynak = SKSistemZamani()
    @ObservationIgnored private let client = APIClient()

    private init() {}

    /// Sunucu hizalı şimdiki an (hizalanmadıysa cihaz saati — `durum` söyler).
    var simdiEpochMs: Int64 { saat.simdiEpochMs(kaynak) }

    /// `GET /sk/time` ile hizalar. Adres yoksa ağa çıkmaz.
    func hizala() async {
        guard durum != .hizalaniyor else { return }
        guard APIConfig.adres != nil else {
            durum = .ulasilamadi
            return
        }
        durum = .hizalaniyor
        let gidis = kaynak.monotonMs
        do {
            let cevap: SKSunucuZamaniDTO = try await Self.ilkDeger(
                client.send(Endpoint(path: "/sk/time", method: .GET), body: Optional<EmptyRequestBody>.none))
            let rtt = kaynak.monotonMs - gidis
            let cihaz = kaynak.cihazEpochMs
            saat.hizala(sunucuEpochMs: cevap.epochMs, cihazEpochMs: cihaz, gidisDonusMs: rtt)
            trainSaat.hizala(sunucuEpochMs: cevap.duvarEpochMs, cihazEpochMs: cihaz, gidisDonusMs: rtt)
            gidisDonusMs = rtt
            durum = .hizalandi
        } catch {
            // Görünür kanal: panelin "game" satırı `durum`u okur ("not aligned").
            durum = .ulasilamadi
        }
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}
