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
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 32))
                .foregroundColor(.red)
            
            Text("Couldn't load chart")
                .font(.dmSans(normalize(20), weight: .bold))
                .foregroundColor(.colorTextDark)
            
            Text(message)
                .font(.dmSans(normalize(20), weight: .bold))
                .foregroundColor(.colorTextMutedDark)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text("Tekrar Dene")
                    .font(.dmSans(normalize(20), weight: .bold))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Color.colorPrimary1.opacity(0.2))
                    .foregroundColor(.colorPrimary1)
                    .cornerRadius(8)
            }
        }
        .frame(height: normalizeHeight(250))
        .frame(maxWidth: .infinity)
        .background(Color.colorBackgroundDark.opacity(0.5))
        .cornerRadius(normalize(12))
        .overlay(
            RoundedRectangle(cornerRadius: normalize(12))
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}
#Preview {
    ChartErrorView()
}
