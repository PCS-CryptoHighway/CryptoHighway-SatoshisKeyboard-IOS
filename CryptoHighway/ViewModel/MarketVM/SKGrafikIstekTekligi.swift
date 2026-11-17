//
//  SKGrafikIstekTekligi.swift
//  CryptoHighway
//
//  X372 (TF 2017 doğrulama 5cedb065 · RAPOR-AKIS-1 «TUR13 Delta 2 · çift /market/chart») — Piyasa'ya yanlış coinle
//  dönüşte aynı saniyede iki `GET /market/chart?symbol=ETH&interval=1s` gidiyordu. İki çağıran, ikisi de «piyasa»:
//    1. `Market.handleOnAppear` — dönüşte model başka coindeyse `start(sahip: "piyasa")` (X358 delta D1; grafik
//       bölümü tembel listede görünmüyorsa `.task`ı koşmaz, başlık yanlış coinde kalırdı);
//    2. `MarketChartSection.task(id:)` — bölüm görünürse her görünüşte `start(sahip: "piyasa")`.
//  İkinci istek ilkinin AYNISIYDI (sembol · aralık · sahip); ilkinin yanıtı `grafikIstekNo` ile düşüyordu (zararsız ama
//  boşa bir grafik + bir 24 sa isteği). Kural: aynı anahtarlı istek uçarken (ve `enCokSaniye` içinde) ikinci `start`
//  yeni istek atmaz. Uçuş bitince (yanıt / hata), kesilince (`stop`) ya da devirde (`grafigiDevret` numarayı ilerletir)
//  kural kendiliğinden düşer; süre sınırı, bitişi hiç gelmeyen istekte grafiğin kilitli kalmasını önler.
//  Saf: nöbet (`tools/numbers/x365_piyasa_liste_guard.py` G) bu dosyayı swiftc altında koşar.
//

import Foundation

struct SKGrafikUcusu: Equatable {
    let no: Int
    let anahtar: String
    let an: TimeInterval
}

enum SKGrafikIstekTekligi {
    /// Aynı istek bundan eskiyse (yanıt gelmemiş olsa da) yeniden atılır.
    static let enCokSaniye: TimeInterval = 2

    static func anahtar(sembol: String, aralik: String, sahip: String?) -> String {
        "\(sembol)|\(aralik)|\(sahip ?? "")"
    }

    /// `true` → bu `start` uçmakta olan isteğin aynısıdır, yeni istek atılmaz.
    static func ikinciMi(ucusta: SKGrafikUcusu?, sonNo: Int, anahtar: String, simdi: TimeInterval) -> Bool {
        guard let u = ucusta else { return false }
        return u.no == sonNo && u.anahtar == anahtar && simdi - u.an >= 0 && simdi - u.an < enCokSaniye
    }
}
