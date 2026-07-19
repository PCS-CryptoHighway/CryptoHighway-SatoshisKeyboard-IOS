//
//  FounderCountdownLabel.swift
//  CryptoHighway
//
//  Dalga 8 (FAZ-1 Offers Rail) — dürüst geri-sayım LEAF'i. Dalga 7
//  denetiminin P7 bulgusu: 1Hz TimelineView founder kartlarının TAMAMINI
//  sarıyordu (RadialGradient crown + CTA dahil her saniye re-render).
//  Artık TimelineView yalnız bu satırı sarar; kart gövdeleri statik.
//
//  Geri-sayım server-authoritative (FounderOfferViewModel.serverOffset) —
//  cihaz saati oynatmak işe yaramaz. Süre dolunca onExpire BİR KEZ
//  ateşlenir; parent kartı gizler (sahte aciliyet yok: pencere gerçek).
//

import SwiftUI

struct FounderCountdownLabel: View {
    @ObservedObject var founderVM: FounderOfferViewModel
    /// Rail kompakt stili ("2h 11m LEFT") vs kart stili ("ENDS IN 2h 11m").
    var compact: Bool = true
    var onExpire: (() -> Void)? = nil

    @State private var expired = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            if let remaining = founderVM.remainingSeconds(now: ctx.date) {
                if remaining > 0 {
                    HStack(spacing: normalizeWidth(4)) {
                        Image(systemName: "hourglass")
                            .font(.system(size: normalize(compact ? 9 : 10), weight: .bold))
                        Text(
                            compact
                                ? "\(FounderOfferViewModel.countdownText(remaining)) LEFT"
                                : "ENDS IN \(FounderOfferViewModel.countdownText(remaining))"
                        )
                        .font(.system(size: normalize(compact ? 10 : 11), weight: .black, design: .monospaced))
                        .tracking(0.8)
                    }
                    .foregroundStyle(Color.brandAmber)
                } else {
                    Color.clear
                        .frame(width: 0, height: 0)
                        .onAppear {
                            guard !expired else { return }
                            expired = true
                            onExpire?()
                        }
                }
            }
        }
    }
}
