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
//  ═══ 2026-09-15 · hüküm 21.237 — ÖLÇÜLDÜ VE BİLEREK DEĞİŞTİRİLMEDİ ═══════
//  Filigranın kontrastı TÜRETİLDİ (karede fiyat çizgisiyle çakıştığı için
//  doğrudan ölçülemiyor; zemin çizgisiz bir yamadan ölçüldü, tam güç renk
//  `colorTextDark` = #FFFFFF varlık kataloğundan okundu):
//
//      α = 0.08   →   1.23 : 1        (WCAG İRİ metin eşiği 3.0)
//      3.0 için gereken α ≈ 0.333     — yani DÖRT KATI
//
//  ⇒ DEĞİŞTİRİLMEDİ, ÇÜNKÜ: 40pt siyah ağırlıkta bir kelimeyi %33 opaklıkla
//    grafiğin üstüne basmak, bir okunabilirlik sorununu ötekiyle DEĞİŞ TOKUŞ
//    eder — filigran okunur olurken ALTINDAKİ FİYAT GRAFİĞİ okunmaz olur.
//    Sayfanın bilgi çekirdeği grafiktir.
//
//  ⇒ BUNUN YERİNE BİLDİRİMİN GERÇEK TAŞIYICILARI GÜÇLENDİRİLDİ (aynı turda):
//      `CoinValue` rozeti        0.45 → 0.58   (8pt · hedef 4.5)
//      `TradingDisclaimerFooter` 0.28 → 0.46   (hukuki metin · hedef 4.5)
//
//  ⚠ VE KAYIT DÜRÜST OLSUN: bu filigran artık bir TAŞIYICI değil bir DOKU
//    olarak sayılır. Apple 3.1.5(a) iddiası rozet + dip uyarı üstünden
//    kurulur; filigran onları PEKİŞTİRİR, yerine GEÇMEZ. Filigranı bir
//    kanıt diye göstermek, 1.23:1'lik bir şeyi kanıt saymak olurdu.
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
                Text(AppLocale.t("sim.badge"))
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
