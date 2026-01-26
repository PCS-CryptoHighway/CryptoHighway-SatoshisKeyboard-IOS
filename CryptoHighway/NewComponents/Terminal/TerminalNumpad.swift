//
//  TerminalNumpad.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

// Helper Model for Keypad
enum KeypadItem: Identifiable {
    case text(String)
    case icon(String)
    
    var id: String {
        switch self {
        case .text(let str): return str
        case .icon(let str): return str
        }
    }
}

struct TerminalNumpad: View {
    // Grid Columns
    private let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(12)),
        GridItem(.flexible(), spacing: normalizeWidth(12)),
        GridItem(.flexible(), spacing: normalizeWidth(12)),
        GridItem(.flexible(), spacing: normalizeWidth(12))
    ]
    
    // Data
    private let keypadData: [[KeypadItem]] = [
        [.text("MAX"), .text("1"), .text("2"), .text("3")],
        [.text("%75"), .text("4"), .text("5"), .text("6")],
        [.text("%50"), .text("7"), .text("8"), .text("9")],
        [.text("CLEAR"), .text(","), .text("0"), .icon("arrow.left")]
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
            ForEach(keypadData.flatMap { $0 }, id: \.id) { item in
                Button {
                    // Button Action
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(getItemRadius(item)))
                            .fill(Color(hex: "020E14"))
                            .stroke(
                                Color(hex: "FFFFFF").opacity(0.05),
                                lineWidth: 1
                            )
                            .frame(width: normalizeWidth(80), height: normalizeHeight(42))
                        
                        switch item {
                        case .text(let str):
                            Text(str)
                                .font(.inter(normalize(isActionBtn(str) ? 14 : 32), weight: .semibold))
                                .foregroundStyle(isActionBtn(str) ? Color(hex: "045A58") : Color(hex: "FFFFFF"))
                                
                        case .icon(let iconName):
                            Image(systemName: iconName)
                                .font(.system(size: normalize(18), weight: .semibold))
                                .foregroundStyle(Color(hex: "045A58"))
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func isActionBtn(_ str: String) -> Bool {
        return ["MAX", "%73", "%55", "CLEAR"].contains(str)
    }
    
    private func getItemRadius(_ item: KeypadItem) -> CGFloat {
        switch item {
        case .text(let str):
            return isActionBtn(str) ? 16 : 5
        case .icon:
            return 16
        }
    }
}
