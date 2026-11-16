//
//  WalletService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import Foundation
import Combine

// MARK: - Strategy Mode
struct StrategyModeRequest: Encodable {
    let mode: String
}

/// Minimal model matching the raw Wallet object the backend returns (no poolBalances/usdBalance).
struct StrategyModeWallet: Decodable {
    let id: String
    let strategyMode: String?
    /// X294 · Server `89f90e60` (MISSION_FOLLOW cevabı, EKLEME): kaç satır kapandı ve hangileri AÇIK kaldı.
    /// İkisi de İSTEĞE BAĞLI: eski Server göndermez → `nil` → bugünkü davranış (bildirim istenen moddan).
    let closedCount: Int?
    let stillOpen: [StillOpenRow]?

    /// Açık kalan satır; yalnız sayısı kullanılır (`id` türüne bağlanmamak için çözülmez).
    struct StillOpenRow: Decodable {
        let symbol: String?
    }

    /// Kapatma istendi ama satır açık kaldı (sunucu modu BARBELL'de tuttu). Alan yoksa 0.
    var acikKalanSayisi: Int { stillOpen?.count ?? 0 }
}

/// X294 · Onay 289 (2): Barbell bildiriminin metni CEVAPTAN seçilir, istenen moddan değil.
/// `userInfo`: `activated` (istenen mod BARBELL mi) + isteğe bağlı `stillOpen` (açık kalan satır sayısı).
enum BarbellBildirimi {
    /// (metin, açık mı) — açık kalan satır varsa anahtar AÇIK kalır ve kısmi bildirim basılır.
    static func cozumle(_ info: [AnyHashable: Any]?) -> (metin: String, acik: Bool)? {
        guard let istenen = info?["activated"] as? Bool else { return nil }
        if istenen { return (AppLocale.t("signal.barbell.toast.on"), true) }
        let kalan = (info?["stillOpen"] as? Int) ?? 0
        if kalan > 0 {
            // NOT-8: iki satır ayrı çözülür, BİÇİMLENMİŞ metinler tek LF ile birleşir (stringsdict'te `\n` kaçış değil).
            return (AppLocale.t("signal.barbell.toast.held") + "\n"
                    + AppLocale.plural("signal.barbell.toast.heldReason", kalan), true)
        }
        return (AppLocale.t("signal.barbell.toast.off"), false)
    }
}

struct StrategyModeResponse: Decodable {
    let data: StrategyModeWallet
}

final class WalletService {
    static let shared = WalletService()
    private let client = APIClient()
    private init() {}

    func updateStrategyMode(mode: String, bearerToken: String) -> AnyPublisher<StrategyModeResponse, APIError> {
        let endpoint = Endpoint(path: "/memory-cores/strategy-mode", method: .PATCH)
        let body = StrategyModeRequest(mode: mode)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
