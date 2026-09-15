//
//  ExpandablePicker.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct PickerOption: Identifiable {
    let id = UUID()
    let title: String
    let action: () -> Void
}

struct ExpandablePicker: View {
    let title: String
    let options: [PickerOption]

    @State private var isExpanded: Bool = false
    @State private var selectedOptionId: UUID? = nil
    @State private var buttonMaxY: CGFloat = 0

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {

            // Görsel tur 2026-08 — "Laser Focus Again" iki satıra sarıp kutuyu
            // uzatıyor, yan yana iki picker'ın yükseklikleri eşitsiz kalıyordu.
            // Tek satır + minimumScaleFactor: uzun başlık daralır, iki kutu
            // aynı yükseklikte kalır.
            Text(title)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            Button {
                hapticFeedback()
                withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                    isExpanded.toggle()
                }
            } label: {
                Image("CaretDown")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .foregroundColor(.colorTextDark.opacity(0.4))
                    .rotationEffect(.degrees(isExpanded ? -180 : 0))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            .background(
                GeometryReader { geo in
                    Color.clear.onAppear {
                        buttonMaxY =
                            geo.frame(in: .named("expandablePickerCoord")).maxY
                    }
                }
            )
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .frame(maxWidth: normalizeWidth(170))
        .background(Color.colorTextDark.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                isExpanded.toggle()
            }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .shadow(
            color: .black.opacity(0.35),
            radius: isExpanded ? 4 : 0,
            x: 0,
            y: isExpanded ? 4 : 0
        )
        .coordinateSpace(name: "expandablePickerCoord")
        .overlay(alignment: .topTrailing) {
            if isExpanded {
                pickerListView
                    .padding(.top, buttonMaxY + 4)
                    .transition(
                        .opacity.combined(
                            with: .scale(scale: 0.95, anchor: .topTrailing)
                        )
                    )
            }
        }
    }

    @ViewBuilder
    private var pickerListView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element.id) {
                index,
                option in
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                        selectedOptionId = option.id
                        option.action()
                        isExpanded = false
                    }
                } label: {
                    Text(option.title)
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(
                            selectedOptionId == option.id
                                ? .brand
                                : .colorTextDark
                        )
                        .padding(.vertical, normalizeHeight(12))
                        .padding(.horizontal, normalizeWidth(16))
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                if index < options.count - 1 {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
            }
        }
        .fixedSize()
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color(hex: "#072736"))
        )
    }
}

#Preview {
    var pickerOptions: [PickerOption] {
        [
            .init(
                title: "Daily",
                action: {
                    // Daily selected
                }
            ),
            .init(
                title: "Weekly",
                action: {
                    // Weekly selected
                }
            ),
            .init(
                title: "Monthly",
                action: {
                    // Monthly selected
                }
            ),
        ]
    }
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        ExpandablePicker(title: "Select Range", options: pickerOptions)
    }
}
