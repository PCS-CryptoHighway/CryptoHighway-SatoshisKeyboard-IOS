//
//  SKDokunmaHucresi.swift
//  CryptoHighway · X401 ek 6 (orkestra 1116a9d7, A'2b gözlemi, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Emir sayfasının Market / Limit seçicisi (`LongShortSheet.orderTypeCoinRow` › `Menu`) yalnız ok bölgesine dokununca
//  açılıyordu; «Market» yazısına iki dokunuş açmadı. Çizilen çip ≈ 30 pt boyunda ve dokunma alanı onunla sınırlıydı (≥ 44
//  pt hücre yok). Aynı rol Piyasa'nın Limit / Market seçicisi (`LimitMarketPicker`): seçili olmayan çipin zemini
//  `Color.clear` (SwiftUI saydam şekli dokunuşa saymaz, X305'in kökü) ve çip ≈ 13 pt — yalnız yazının kutusu dokunulurdu.
//  Aralık seçicileri X305 / K163 ile zaten 44 × 44 (`TimeButtons` · `IntervalsSheet`); kaldıraç kendi seçicisi olmayan
//  bir göstergedir (klavyeden gelir), kaydırıcının dokunma alanı ayrı kural.
//
//  ═══ KURAL (DERSLER KARAR 163) ═══════════════════════════════════════════════
//  (a) Dokunma hücresi ≥ 44 × 44, ölçeksiz; çizilen çip AYNI kalır. (b) Hücre yalnız çağıranın yazdığı komşu boşluğuna
//  taşar; boşluk yetmezse kalan pay satırı büyütür (alta). Bu dosya taşmaları hesaplar (saf); görünüm çipi ölçer, hücreyi
//  `padding + contentShape(Rectangle())` ile kurar ve yerleşimi aynı payların eksisiyle geri alır (emsal `IntervalsSheet`).
//
//  Saf blok: CoreGraphics dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import CoreGraphics

enum SKDokunmaHucresi {
    /// `RDLOlcu.dokunmaTabani`ın aynası (nöbet ikisini eşit tutar; bu dosya UIKit / SwiftUI almaz).
    static let taban: CGFloat = 44

    struct Tasma: Equatable {
        /// Hücrenin çipin üstüne taşan kısmı (yerleşimde geri alınır).
        let ust: CGFloat
        /// Hücrenin çipin altına taşan kısmı (yerleşimde geri alınır).
        let alt: CGFloat
        /// Komşu boşluğu yetmeyince satırın büyüdüğü pay (yerleşimde KALIR, alta).
        let buyume: CGFloat
    }

    /// Çizilen boy (`cizilen`) ve komşu payları → taşmalar. Ölçü henüz yoksa (`cizilen` ≤ 0) taşma yok: ilk karede
    /// yerleşim zıplamaz, ölçü gelince hücre kurulur.
    static func tasma(cizilen: CGFloat, ustPay: CGFloat, altPay: CGFloat, hucre: CGFloat = taban) -> Tasma {
        guard cizilen > 0, cizilen.isFinite else { return Tasma(ust: 0, alt: 0, buyume: 0) }
        let gerek = max(0, hucre - cizilen)
        let ust = min(max(0, ustPay), gerek / 2)
        let alt = min(max(0, altPay), gerek - ust)
        return Tasma(ust: ust, alt: alt, buyume: gerek - ust - alt)
    }
}
