//
//  ChartErrorView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.12.2025.
//

import SwiftUI

struct ChartErrorView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    var message: String = "Connection Error"
    var onRetry: () -> Void = {}
    
    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Sahne karardığında panik değil sakin terminal sesi: SIGNAL LOST.
            Text(AppLocale.t("chart.error.signalLost"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlZararCH.opacity(0.85))
            
            Text(AppLocale.t("chart.err.feedDropped"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
            
            Text(message)
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text(AppLocale.t("chart.error.retry"))
                    .rdlYazi(.eylem)
                    .foregroundStyle(Color.rdlVurgu)
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.rdlVurgu.opacity(0.05))
                            .stroke(Color.rdlVurgu.opacity(0.12), lineWidth: 0.5)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
        .frame(height: normalizeHeight(250))
        .frame(maxWidth: .infinity)
        .background(Color.rdlKart)
        .cornerRadius(normalize(12))
        .overlay(
            RoundedRectangle(cornerRadius: normalize(12))
                .stroke(Color.rdlZararCH.opacity(0.14), lineWidth: 1)
        )
    }
}
#Preview {
    ChartErrorView()
}
