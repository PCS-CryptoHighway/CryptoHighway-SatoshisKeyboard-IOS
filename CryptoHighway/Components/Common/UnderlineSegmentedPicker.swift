//
//  UnderlineSegmentedPicker.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct UnderlineSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = Color.colorPrimary2
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    selection = i
                } label: {
                    ZStack(alignment: .bottom) {
                        Text(items[i])
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(6))

                        if selection == i {
                            Rectangle()
                                .fill(color)
                                .frame(height: normalizeHeight(2))
                        }
                    }
                }
            }
        }
    }
}

struct UnderlineSegmentedImagePicker: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = .colorPrimary1
    var width: CGFloat?
    private var iconSize: CGFloat { normalizeWidth(16) }
    private var underlineW: CGFloat { normalizeWidth(width ?? 16) }

    var body: some View {
        HStack(spacing: normalizeWidth(120)) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    withAnimation(.none) { selection = i }
                } label: {
                    Image(items[i])
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: iconSize, height: iconSize)
                        .padding(.bottom, normalizeHeight(10))
                        .foregroundStyle(.colorTextMutedDark2)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(color)
                                .frame(width: underlineW, height: normalizeHeight(1))
                                .opacity(selection == i ? 1 : 0)
                                .animation(nil, value: selection)
                        }
                        .frame(width: max(iconSize, underlineW), height: iconSize, alignment: .bottom)
                }
            }
        }
        .animation(nil, value: selection) 
    }
}


struct UnderlineSegmentedPickerWithoutFrame: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = .colorPrimary2

    var body: some View {
        HStack(spacing: normalizeWidth(16)) { // ihtiyaca göre spacing
            ForEach(items.indices, id: \.self) { i in
                Button {
                    withAnimation(.none) { selection = i }
                } label: {
                    Text(items[i])
                        .font(.dmSans(normalize(16), weight: selection == i ? .bold : .regular))
                        .foregroundStyle(selection == i ? .colorTextDark : .colorTextMutedDark)
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(6))
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(color)
                                .frame(height: normalizeHeight(2))
                                .opacity(selection == i ? 1 : 0)
                                .animation(nil, value: selection)
                        }
                }
            }
        }
        // İstersen tüm alanı kaplasın ama içerik solda kalsın:
        // .frame(maxWidth: .infinity, alignment: .leading)
    }
}
