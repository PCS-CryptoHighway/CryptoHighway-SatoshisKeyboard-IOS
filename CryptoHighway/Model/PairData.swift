//
//  PairData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Foundation

struct PairData: Decodable, Identifiable, Equatable {
    let id: String
    let baseItemId: String
    let baseItemName: String
    let baseItemImageUrl: String
    /// Backend 2026-07-16'dan beri döner — ItemIcon yerel pixel-art eşlemesi.
    let baseItemCode: String?
    let quoteAsset: String
    let quoteItemId: String?
    let quoteItemName: String?
    let quoteItemImageUrl: String?
    let quoteItemCode: String?
    let status: String
    let minQuantity: Int
    let lastPrice: String?
    let volume24h: String
    let priceChange24h: String
    let high24h: String?
    let low24h: String?
    /// 🔴 `lastPrice` TAZE Mİ? (2026-08-21, envanter [54])
    ///
    /// Sunucu 24 saatte işlem görmeyen çiftte `lastPrice`ı KORUYOR ama
    /// `high24h`ı nullıyor. Prod ölçümü: 42 aktif çiftin 40'ı ıssız,
    /// **26'sı 38-626 SAATLİK** bir fiyatı "son fiyat" diye taşıyordu.
    ///
    /// ⚠ OPSİYONEL ve `?? false` YOK: alan gelmiyorsa (eski sunucu) `nil`
    /// kalır ve yüzeyler "bilinmiyor" diye davranır — bilinmeyeni "taze"
    /// saymak bu turda kapatılan yalanı geri getirirdi.
    let lastPriceStale: Bool?
    /// E-3/COINS — coin ağının sembolü ('BTC' … 'PAXG'); genel ağda `nil`. Coin
    /// ağında adetler METİN gelir (KARAR 25) ⇒ bu çift OFFERS'ın tamsayı akışına
    /// girmez, COINS (`SKCoinServisi`) kendi listesini okur. `var` + varsayılan:
    /// üye-bazlı kurucu (önizleme) değişmez; `Decodable` alanı yine okur.
    var coinSymbol: String? = nil
}
