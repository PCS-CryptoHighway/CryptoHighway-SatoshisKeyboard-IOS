//
//  DisclaimerService.swift
//  CryptoHighway
//

import Combine
import Foundation

struct DisclaimerResponse: Decodable {
    let data: DisclaimerData
}

struct DisclaimerData: Decodable {
    struct FirstLaunch: Decodable {
        let title: String
        let body: String
        let acceptLabel: String
    }

    struct TradingFooter: Decodable {
        let text: String
    }

    let firstLaunch: FirstLaunch
    let tradingFooter: TradingFooter
    let priceTag: String
    let currencySymbol: String
    let currencyName: String
    /// SUNUCUNUN SERVİS ETTİĞİ DİL — sözleşme alanı (2026-08-17).
    ///
    /// `Optional` olması ZORUNLU ve alanın bütün amacı budur: TR desteği
    /// OLMAYAN eski bir sunucu bunu göndermez → `nil` → istemci yerel Türkçe
    /// yedeğinde KALIR. `"tr"` gelirse gövdenin gerçekten Türkçe olduğunu
    /// SUNUCU beyan etmiştir ve backend kazanır.
    ///
    /// Onsuz TR dalını backend'e açmak REGRESYON olurdu: eski sunucu İngilizce
    /// döner, istemci "backend var" diye onu basar ve Türk oyuncu compliance
    /// metnini İngilizce okur. Tahmin etmiyoruz, SORUYORUZ.
    let locale: String?

    /// 🔴 POLİTİKA SÜRÜMÜ (2026-08-21, envanter [94]).
    ///
    /// Gizlilik Politikası §11 ve Kullanım Şartları §14 şunu taahhüt ediyor:
    /// *"When we make material changes … we will notify you within the App."*
    /// Ama istemcinin "değişti mi" sorusunu soracak bir alanı YOKTU —
    /// `policyVersion` iki repoda da 0 isabet veriyordu, yani taahhüt
    /// KARŞILIKSIZDI.
    ///
    /// ⚠ OPSİYONEL ve `?? 0` YOK: alan gelmiyorsa (eski sunucu) `nil`dir ve
    /// `nil` "bilinmiyor"dur. Bilinmeyeni 0 saymak, sürüm 1 karşısında
    /// "artış" üretir ve HERKESE sahte bir "politika değişti" bildirimi
    /// gönderirdi.
    let policyVersion: Int?
    let policyLastUpdated: String?
}

final class DisclaimerService {
    static let shared = DisclaimerService()
    private let client = APIClient()
    private init() {}

    func getDisclaimer() -> AnyPublisher<DisclaimerResponse, APIError> {
        let endpoint = Endpoint(path: "/app-disclaimer", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none
        )
    }
}
