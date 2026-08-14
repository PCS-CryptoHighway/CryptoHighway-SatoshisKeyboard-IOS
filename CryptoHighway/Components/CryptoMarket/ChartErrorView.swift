//
//  ChartErrorView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.12.2025.
//

import SwiftUI

struct ChartErrorView: View {
    var message: String = "Connection Error"
    var onRetry: () -> Void = {}
    
    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Sahne karardığında panik değil sakin terminal sesi: SIGNAL LOST.
            Text(AppLocale.t("chart.error.signalLost"))
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .tracking(2)
                .foregroundStyle(Color.colorError.opacity(0.85))
            
            Text("The chart feed dropped. Your balance and positions are untouched — re-read when ready.")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
            
            Text(message)
                .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text(AppLocale.t("chart.error.retry"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(Color.brand)
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.vertical, normalizeHeight(9))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.brand.opacity(0.05))
                            .stroke(Color.brand.opacity(0.12), lineWidth: 0.5)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
        .frame(height: normalizeHeight(250))
        .frame(maxWidth: .infinity)
        .background(Color(hex: "020E14"))
        .cornerRadius(normalize(12))
        .overlay(
            RoundedRectangle(cornerRadius: normalize(12))
                .stroke(Color.colorError.opacity(0.14), lineWidth: 1)
        )
    }
}
#Preview {
    ChartErrorView()
}
