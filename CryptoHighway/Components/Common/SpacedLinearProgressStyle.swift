//
//  SpacedLinearProgressStyle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct SpacedLinearProgressStyle: ProgressViewStyle {
    var height: CGFloat = normalizeHeight(4)
    var spacing: CGFloat = 4
    var filledColor: Color = .colorPrimary1
    var backgroundColor: Color = .colorSurfaceDark
    
    func makeBody(configuration: Configuration) -> some View {
        GeometryReader { geo in
            let progress = configuration.fractionCompleted ?? 0
            let totalWidth = geo.size.width
            let filledWidth = totalWidth * progress
            let remainingWidth = totalWidth - filledWidth
            
            HStack(spacing: spacing) {
                RoundedRectangle(cornerRadius: normalize(2))
                    .fill(filledColor)
                    .frame(width: filledWidth, height: height)
                RoundedRectangle(cornerRadius: normalize(2))
                    .fill(backgroundColor)
                    .frame(width: remainingWidth, height: height)
            }
        }
        .frame(height: height)
    }
}
