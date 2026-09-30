//
//  SideFormatter.swift
//  CryptoHighway
//
//  YÖN SÖZLÜĞÜ — istemci tarafındaki TEK karar noktası.
//
//  ── Matematik (backend `src/utils/p1xelScore.ts:5-16`, paranın hesaplandığı
//     tek yer; DEĞİŞMEZ):
//        ATTACK    → pnl = (entry − current) ⇒ fiyat DÜŞERSE kazanır ⇒ SHORT
//        REINFORCE → pnl = (current − entry) ⇒ fiyat YÜKSELİRSE kazanır ⇒ LONG
//
//  ── Telin durumu: yanıtlardaki `side` alanı 2026-04-27'den beri MATEMATİĞİN
//     TERSİ kelimeyi taşıyor (ATTACK → "LONG"). Bu alan artık KALICI OLARAK
//     DONDURULDU: değiştirilseydi sahadaki her kurulumda uPNL işareti dönerdi.
//     Doğru yön YENİ ve ADDITIVE bir alanla iniyor: `direction`
//     (ATTACK → "SHORT", REINFORCE → "LONG").
//
//  ── Bu uygulamanın kuralı:
//        1. `direction` alanı VARSA yön odur.
//        2. YOKSA (eski backend / bu alanı taşımayan uç) `side` alanından
//           BUGÜNKÜ (donuk) eşlemeyle türetilir.
//     Böylece uygulama HEM eski HEM yeni backend'de doğru çalışır — App Review
//     penceresi dahil.
//
//  ── Gönderimde HAM ENUM kullanılır ("ATTACK"/"REINFORCE"). Tek sebebi:
//     "LONG"/"SHORT" kelimeleri eski ve yeni backend'de ZIT satır üretir
//     (eski: LONG→ATTACK, yeni: LONG→REINFORCE), ham enum ise her iki sürümde
//     de aynı satırı üretir. Ayrıca eski backend'in close-all uç noktası
//     yalnız ham enum kabul eder ("LONG" gönderilse 400 dönerdi) — App Review
//     tam bu kombinasyonu çalıştırıyor.
//

import Foundation

// MARK: - Yön

/// Bir pozisyonun/emrin gerçek yönü. Kelimelerden bağımsız tek doğruluk birimi.
enum TradeDirection {
    /// Fiyat yükselince kazanır (DB: REINFORCE).
    case long
    /// Fiyat düşünce kazanır (DB: ATTACK).
    case short

    var isShort: Bool { self == .short }

    /// Ekranda görünen kelime.
    var displayName: String { self == .short ? "Short" : "Long" }

    /// Emir gönderiminde kullanılacak HAM ENUM. Her backend sürümünde aynı
    /// satırı üretir; ayrıca eski close-all yalnız bunu kabul eder.
    var wireValue: String { self == .short ? "ATTACK" : "REINFORCE" }

    var flipped: TradeDirection { self == .short ? .long : .short }

    static func from(isShort: Bool) -> TradeDirection { isShort ? .short : .long }
}

// MARK: - Çözümleme

/// DONMUŞ `side` alanının çözümü. İki kelime ailesi de SHORT anlamına gelir:
///  • "ATTACK"  — ham DB enum'u (signal `truePositionLabel`, daily offer)
///  • "LONG"    — `side` alanının donmuş çıktısı; bir ATTACK satırını temsil eder
/// Simetrik olarak "REINFORCE" ve "SHORT" LONG anlamına gelir.
private func legacySideIsShort(_ raw: String) -> Bool {
    switch raw.buyukHarf(.kod) {
    case "ATTACK", "LONG":
        return true
    default:
        return false
    }
}

/// Tek karar noktası: additive `direction` varsa o, yoksa donmuş `side`.
func resolveDirection(direction: String?, side: String?) -> TradeDirection {
    if let direction, !direction.isEmpty {
        switch direction.buyukHarf(.kod) {
        case "SHORT": return .short
        case "LONG":  return .long
        default:      break // tanınmayan değer → `side` fallback'ine düş
        }
    }
    return legacySideIsShort(side ?? "") ? .short : .long
}

// MARK: - Görünen kelime

/// Yalnız `side` alanı olan (additive alan taşımayan) yüzeyler için.
/// Örn. signal `truePositionLabel` — backend orada ham enum yolluyor.
func formatSide(_ raw: String) -> String {
    guard !raw.isEmpty else { return raw }
    return resolveDirection(direction: nil, side: raw).displayName
}

/// `direction` + `side` taşıyan yüzeyler için görünen kelime.
func formatSide(direction: String?, side: String?) -> String {
    resolveDirection(direction: direction, side: side).displayName
}

// MARK: - Renk / karşılaştırma yardımcıları

/// Fiyat yükselince kazanan taraf mı? (yeşil)
func isLongSide(_ raw: String) -> Bool {
    !legacySideIsShort(raw)
}

/// Fiyat düşünce kazanan taraf mı? (kırmızı)
func isShortSide(_ raw: String) -> Bool {
    legacySideIsShort(raw)
}
