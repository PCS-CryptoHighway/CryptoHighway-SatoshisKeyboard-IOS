//
//  IntervalsSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.10.2025.
//

import SwiftUI

struct IntervalsSheet: View {
    let times = ["1s", "1m", "3m", "5m", "30m", "2h", "6h", "8h", "12h", "3d", "1w", "1M"]
    @Binding var selected: Set<String>
    let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16))
    ]
//    var goToIntervals: () -> Void = {}
    var body: some View {
        ZStack{
            Color.colorSurfaceDark
                .ignoresSafeArea()
            
            VStack{
                Text("Intervals")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(24))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                LazyVGrid(columns: columns, spacing: normalizeHeight(16)) {
                    ForEach(times, id: \.self){time in
                        let isSelected = selected.contains(time)
                        Text(time)
                            .font(.dmSans(normalize(16), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                            .frame(minWidth: normalizeWidth(72), minHeight: normalizeWidth(40))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .stroke(lineWidth: normalize(1))
                                    .foregroundStyle(isSelected ? .colorPrimary2 : .colorTextDark)
                            )
                            .onTapGesture {
                                if isSelected {
                                    selected.remove(time)
                                } else {
                                    selected.insert(time)
                                }
                            }
                    }
                }
                .padding(.top, normalizeHeight(24))
               
                
                Rectangle()
                    .frame(height: normalizeHeight(1))
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.horizontal, -normalizeWidth(30))
                    .padding(.top, normalizeHeight(32))
                
//                Button {
//                    //MARK: Navigation Intervals
//                    goToIntervals()
//                } label: {
//                    HStack {
//                        Text("Select preferred intervals")
//                            .font(.dmSans(normalize(16), weight: .regular))
//                            .foregroundStyle(.colorTextDark)
//                        Spacer()
//                        
//                        Image("CaretRight")
//                            .resizable()
//                            .renderingMode(.template)
//                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
//                            .foregroundStyle(.colorTextDark)
//                    }
//                }
//                .padding(.top, normalizeHeight(20))

                
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(30))
        }
        .presentationDetents([.height(normalizeHeight(363))])
    }
}

#Preview {
    @Previewable @State var show = true
    @Previewable @State var selected: Set<String> = []
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        IntervalsSheet(selected: $selected)
            .presentationDragIndicator(.visible)
    }
    
}
