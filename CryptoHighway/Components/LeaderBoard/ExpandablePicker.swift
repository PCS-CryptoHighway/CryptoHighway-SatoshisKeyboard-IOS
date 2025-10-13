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
    // --- DIŞARIDAN ALINACAK DEĞERLER ---
    let title: String
    let iconName: String
    @Binding var iconVisibility: Bool
    let options: [PickerOption]
    
    // --- İÇ STATE ---
    // Genişleme durumunu component kendi içinde tutuyor
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack {
            
            HStack(spacing: normalizeWidth(8)) {
                if iconVisibility {
                    Image(iconName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                        .foregroundColor(.colorTextMutedDark2)
                }
                
                Text(title)
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Spacer(minLength: 0)
                
                Button {
                    withAnimation(.linear) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                        .foregroundColor(.colorTextMutedDark2)
                        .rotationEffect(.degrees(isExpanded ? -180 : 0))
                }
            }
            
            if isExpanded {
                
                ForEach(options) { option in
                    Button {
                        
                        option.action()
                        withAnimation { isExpanded = false }
                    } label: {
                        HStack {
                            Text(option.title)
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, normalizeHeight(2))
                        .overlay(alignment: .bottom){
                            Rectangle()
                                .frame(height: 1)
                                .foregroundStyle(.colorSurfaceDark)
                        }
                    }
                    .padding(.horizontal, normalizeHeight(8))
                }
            }
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeHeight(8))
        .frame(maxWidth: normalizeWidth(153))
        .background(Color.colorSurfaceDark2)
        .clipShape(RoundedRectangle(cornerRadius: normalize(6)))
        .shadow(
            color: .black.opacity(0.35),
            radius: isExpanded ? 4 : 0,
            x: 0, y: isExpanded ? 4 : 0
        )
    }
}

#Preview {
    @Previewable @State var iconVisibility = false
    var pickerOptions: [PickerOption] {
        [
            .init(title: "Daily", action: {
                print("Daily seçildi!")
                // Buraya Daily için yapılacak işlemi yazın
            }),
            .init(title: "Weekly", action: {
                print("Weekly seçildi!")
                // Buraya Weekly için yapılacak işlemi yazın
            }),
            .init(title: "Monthly", action: {
                print("Monthly seçildi!")
                // Buraya Monthly için yapılacak işlemi yazın
            })
        ]
    }
    ExpandablePicker(title: "Select Range", iconName: "Calendar", iconVisibility: $iconVisibility, options: pickerOptions)
}
