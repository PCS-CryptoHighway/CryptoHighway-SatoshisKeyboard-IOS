//
//  SKX470ActivityOlcumu.swift
//  CryptoHighway · #470 Classic › Activity PNL satırı + kart alt satırı sığma ölçümü (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  #470 (TF 2017 son tarama 11, e738a53b TR AX1 402 pt): PNL satırında «24sa» harf ortasından bölündü («24s / a»),
//  Piyasa Operasyonları çipi «AÇIK · HENÜZ D…» kesildi. Canlı yolda PNL satırı yalnız işlem geçmişi olan hesapta
//  görünür (hasSignal); bu kök `-sk_x470_activity_olcum` ile oturumsuz açılır ve GERÇEK bileşenleri (ActivityPnl ·
//  CryptoMarketActivityCard · LFAActivityCard) Activity'nin kendi yatay payıyla (16 pt) pencerede çizer — kare
//  `simctl io screenshot` ile alınır, yazı boyu simin `content_size`ı. PnL sayıları kanıt karesinin sayıları
//  ($20,00 · $78,94 = 2000 · 7894 P1X); açık pozisyon yok («AÇIK · HENÜZ DEĞİL» dalı). Ağ yok, yazım yok, hesap yok.
//  Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKX470ActivityOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x470_activity_olcum") }

    @StateObject private var router = MainFlowRouter()
    @StateObject private var pozisyonlar = PositionsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(24)) {
                ActivityPnl(pnl24h: 2000, pnl7d: 7894, isLoading: false)
                    .padding(.horizontal, normalizeWidth(16))
                CryptoMarketActivityCard()
                    .padding(.horizontal, normalizeWidth(16))
                LFAActivityCard(onEnter: {})
                    .padding(.horizontal, normalizeWidth(16))
            }
            .padding(.vertical, normalizeHeight(24))
        }
        .background(Color.rdlZemin)
        .environmentObject(router)
        .environmentObject(pozisyonlar)
        .preferredColorScheme(.dark)
    }
}
#endif
