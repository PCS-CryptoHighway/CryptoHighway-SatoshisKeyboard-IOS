// x227_yedek_fiyat_probe — `x227_yedek_fiyat_guard`ın derlediği sınav (X227 · X163-S2). Nöbet değildir.
// Gerçek `YedekFiyat` + `CanliOncelik` + `SKTerminalTazelik` ile derlenir; vakaları koşar, JSON {ad: sonuç} basar.

import Foundation

@main
struct Probe {
    static func main() throws {
        let t: TimeInterval = 1_800_000_000          // «şimdi», sn
        let ms = t * 1000
        func o(_ yasMs: Double, _ esik: Int, _ fiyat: Double = 68_250) -> YedekFiyat.Olcum {
            YedekFiyat.Olcum(price: fiyat, asOf: ms - yasMs, tazeMs: esik)
        }
        func r(_ x: YedekFiyat.Rozet) -> String {
            switch x { case .canli: return "canli"; case .baglaniyor: return "baglaniyor"
            case .sonIslem: return "sonIslem"; case .cevrimdisi: return "cevrimdisi" }
        }
        var c: [String: Any] = [:]
        // yazar — yedek ölçüm depoya yazar mı
        c["yazar_ws_taze"] = YedekFiyat.yazar(o(500, 5000), sonCanliAn: t - 1, sonFiyatAn: t - 1, simdi: t)
        c["yazar_ws_yok_olcum_taze"] = YedekFiyat.yazar(o(500, 5000), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        c["yazar_ws_bayat_olcum_taze"] = YedekFiyat.yazar(o(500, 5000), sonCanliAn: t - 6, sonFiyatAn: t - 6, simdi: t)
        c["yazar_olcum_esik_disi"] = YedekFiyat.yazar(o(5001, 5000), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        c["yazar_olcum_sinir"] = YedekFiyat.yazar(o(5000, 5000), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        c["yazar_paxg_30sn"] = YedekFiyat.yazar(o(30_000, 33_000), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        c["yazar_eski_olcum_geri_sarmaz"] = YedekFiyat.yazar(o(3000, 5000), sonCanliAn: t - 10, sonFiyatAn: t - 1, simdi: t)
        c["yazar_fiyat_sifir"] = YedekFiyat.yazar(o(100, 5000, 0), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        c["yazar_gelecek_an"] = YedekFiyat.yazar(o(-2000, 5000), sonCanliAn: nil, sonFiyatAn: nil, simdi: t)
        // taze — depodaki fiyat eşik içinde mi
        c["taze_yok"] = YedekFiyat.taze(sonFiyatAn: nil, esikMs: 5000, simdi: t)
        c["taze_4sn"] = YedekFiyat.taze(sonFiyatAn: t - 4, esikMs: 5000, simdi: t)
        c["taze_sinir"] = YedekFiyat.taze(sonFiyatAn: t - 5, esikMs: 5000, simdi: t)
        c["taze_60sn"] = YedekFiyat.taze(sonFiyatAn: t - 60, esikMs: 5000, simdi: t)
        c["taze_paxg_30sn"] = YedekFiyat.taze(sonFiyatAn: t - 30, esikMs: 33_000, simdi: t)
        // rozet — X163 kusuru: soket bağlı + akış ölü + lastPrice (CoinGecko / grafik) → LIVE OLMAMALI
        c["rozet_akis_olu_fiyat_var"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: false, lastPrice: 68_996,
                                                          fiyatTaze: false, yukleniyor: false, akisCanli: false))
        c["rozet_taze"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: false, lastPrice: 68_250,
                                             fiyatTaze: true, yukleniyor: false, akisCanli: true))
        c["rozet_sembol_sessiz_akis_canli"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: false, lastPrice: 3878,
                                                                fiyatTaze: false, yukleniyor: false, akisCanli: true))
        c["rozet_yukleniyor"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: false, lastPrice: 0,
                                                   fiyatTaze: false, yukleniyor: true, akisCanli: false))
        c["rozet_fiyat_yok_taze_bayrak"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: false, lastPrice: 0,
                                                              fiyatTaze: true, yukleniyor: false, akisCanli: true))
        c["rozet_key"] = r(YedekFiyat.rozet(adresVar: true, keyPiyasasi: true, lastPrice: 68_250,
                                            fiyatTaze: true, yukleniyor: false, akisCanli: true))
        c["rozet_adres_yok"] = r(YedekFiyat.rozet(adresVar: false, keyPiyasasi: false, lastPrice: 68_250,
                                                  fiyatTaze: true, yukleniyor: false, akisCanli: true))
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
