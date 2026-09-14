//
//  SimulatedChartWatermark.swift
//  CryptoHighway
//
//  Apple 3.1.5(a) — SİMÜLE TİCARET KANITI, TEK REÇETE (2026-08-16).
//
//  Bulgu: filigran yalnız `CryptoView`'un grafiğinde vardı; `CoinDetailView`
//  ve `ProView` de AYNI canlı Binance verisini çiziyor ve İKİSİNDE DE YOKTU.
//  CoinDetail bu hafta Yüzey-14 ile erişilebilir hâle geldi (fiyata dokun →
//  grafik), yani boşluk CANLI bir maruziyetti: reviewer'ın gördüğü ekranda
//  "gerçek borsa değil" sinyali eksikti.
//
//  Kalıcı çözüm yama değil REÇETE: filigranın gövdesi buraya taşındı ve üç
//  yüzeye tek modifier ile uygulanır. Yeni bir grafik yüzeyi eklendiğinde
//  `.simulatedChartWatermark()` yazmak tek satırdır — unutmak artık bilinçli
//  bir tercih olur, kaza değil.
//
//  Değerler `CryptoView`'un kanıtlanmış hâlinden BİREBİR taşındı (40pt/12pt/
//  10pt · %8 opaklık · -16° eğim · hit-test kapalı) — piksel farkı SIFIR.
//

import SwiftUI

extension View {
    /// Grafiğin üzerine kalıcı "SIMULATED" filigranı bindirir.
    /// Metinler [K]/[Ç] yasasına uygun: "SIMULATED" kanonik EN,
    /// alt satırlar anahtarlı (`pro.sim.*`).
    func simulatedChartWatermark() -> some View {
        overlay(alignment: .center) {
            // İşlem SİMÜLE; veri CANLI/gerçek (Binance real-time).
            // "SIMULATED FROM LIVE MARKET DATA" — gerçek borsa değil
            // (ban-proof) ama fiyatlar anlık/gerçek (otantik deneyim).
            VStack(spacing: normalizeHeight(2)) {
                Text("SIMULATED")
                    .font(.system(size: normalize(40), weight: .black, design: .rounded))
                    .tracking(3)
                Text(AppLocale.t("pro.sim.fromLiveData"))
                    .font(.system(size: normalize(12), weight: .bold, design: .rounded))
                    .tracking(2)
                // Z-08 — Aşama-5 konum cümlesi filigranın üçüncü satırı.
                Text(AppLocale.t("pro.sim.positioning"))
                    .font(.system(size: normalize(10), weight: .bold, design: .rounded))
                    .tracking(1.5)
            }
            .foregroundStyle(.colorTextDark.opacity(0.08))
            .rotationEffect(.degrees(-16))
            .allowsHitTesting(false)
        }
    }
}
