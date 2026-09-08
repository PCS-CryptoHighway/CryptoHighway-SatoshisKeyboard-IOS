//
//  OrderContributionToastHost.swift
//  CryptoHighway
//
//  Community — Doctrine Orders katkı toast'u. "Emeğim kolektifi besliyor" mikro
//  geri-bildirimi. LFA'ya SIFIR temas: client'ın ZATEN aldığı lfaOmegatsuResults
//  WS event'i GÖZLEMLENİR, katkı client-side hesaplanır (server ORDER_POINTS
//  aynası: omegatsu +1, drop +2). DEBOUNCE'lu momentum chip'i (per-action spam
//  DEĞİL — hızlı omegatsu'lar tek "ORDER +N" birikimi). Self-gating: Order yoksa
//  / ORDERS kapalıysa hiç görünmez. repeatForever YOK.
//

import SwiftUI
import Combine

struct OrderContributionToastHost: View {
    @ObservedObject private var ordersVM = OrdersViewModel.shared

    @State private var pending = 0
    @State private var visible = false
    @State private var dismissTask: DispatchWorkItem?

    // Client'ın zaten aldığı omegatsu sonucu (main'e taşınır).
    private let omegatsu = RealTimeCenter.shared.service.lfaOmegatsuResults
        .receive(on: DispatchQueue.main)

    private var myAccent: Color? {
        guard ordersVM.available, let order = ordersVM.standings?.me?.order else { return nil }
        return IdentitySet(rawValue: order.lowercased())?.accent ?? .brandCyan
    }

    var body: some View {
        VStack {
            Spacer()
            if visible, pending > 0, let accent = myAccent {
                HStack(spacing: normalizeWidth(5)) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: normalize(10), weight: .bold))
                    // i18n:[K] — `Order` kanonik ad + sayı; nesir yok.
                        Text("ORDER +\(pending)")
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .tracking(0.8)
                }
                .foregroundStyle(accent)
                .padding(.vertical, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(12))
                .brandChipBackground(accent: accent)
                .shadow(color: accent.glowShadow(), radius: normalize(5))
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, normalizeHeight(96)) // tab bar üstü
            }
        }
        .allowsHitTesting(false)
        .onReceive(omegatsu) { result in handle(result) }
    }

    private func handle(_ result: LFAOmegatsuResult) {
        guard ordersVM.available, ordersVM.standings?.me != nil else { return }
        // Server aynası: OMEGATSU_COMPLETE +1, LFA_DROP +2 (drop varsa).
        let pts = 1 + (result.drop != nil ? 2 : 0)
        pending += pts
        // EXCLUSION (PK-gorsel-15, 2026-09-08): puan ANINDA birikir, sunum
        // SESSİZLİĞİ bekler. Düz bir `guard quietForAutoPresent` burada
        // YANLIŞ olurdu — tetikleyici Omegatsu'nun KENDİSİ, yani o anda
        // `omegatsuActive == true` ve toast HİÇ görünmezdi (kapıyı kurarken
        // özelliği öldürmek). `CelebrationExclusion`ın kendi kuralı:
        // "tören kaybolmaz … SIRAYA giriyor."
        sunumuDene()
    }

    /// Sessizlik gelene kadar yeniden dener; puan zaten `pending`de duruyor.
    private func sunumuDene() {
        guard pending > 0 else { return }
        guard CelebrationExclusion.quietForAutoPresent else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { sunumuDene() }
            return
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { visible = true }

        dismissTask?.cancel()
        let task = DispatchWorkItem {
            withAnimation(.easeOut(duration: 0.4)) { visible = false }
            // fade sonrası biriktirmeyi sıfırla (görsel snap yok)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { pending = 0 }
        }
        dismissTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: task)
    }
}
