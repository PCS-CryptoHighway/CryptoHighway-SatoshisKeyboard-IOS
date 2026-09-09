//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (IntervalsSheet, 2026-09-08 · PK-surec-15 turu) — bu sheet
//  yalnız `Market.swift`ten ve kendi `#Preview`ından doğuyor. `Market.swift`
//  2026-08-14'te ÖLÜ ilan edildi (üretimde sıfır çağrı, rota yok), yani
//  `IntervalsSheet` bugüne kadar **ölü bir ebeveyn sayesinde CANLI sayılıyordu**.
//
//  🔴 KUSUR NÖBETTEYDİ, KODDA DEĞİL: `muhur_envanter_guard` "bir dış dosyada
//  geçiyorsa CANLI" diyordu ve o dış dosyanın kendisinin ölü olup olmadığına
//  bakmıyordu. Canlılık GEÇİŞLİ DEĞİLDİR ([[feedback_var_olmak_anlamli_degil]]).
//  Aynı turda `#Preview` de kullanım sayılmaz oldu — önizleme derleyiciye
//  görünür, OYUNCUYA görünmez; zaten `Market.swift`i ölü ilan eden ÖLÇÜT
//  buydu (PK-surec-15: *"yalnız kendi #Preview'larından doğuyor"*).
//
//  SİLİNMEDİ: Market ekranı bir gün rota kazanırsa bu sheet'ler onunla
//  birlikte döner. DİRİLME ŞARTI: `MainFlowRouter`a `case market` rotası
//  eklenmesi — o gün bu mühür kaldırılır ve yüzey kendi dil/uyum nöbetlerine
//  girer.
//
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
                            .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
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
