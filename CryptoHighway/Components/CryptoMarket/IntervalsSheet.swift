//
//  IntervalsSheet.swift · CryptoHighway
//
//  ✅ CANLI (2026-09-14) — `Market` ekranı rota kazandı, bu sayfa da onunla
//  birlikte oyuncuya ulaşır oldu. Giriş: Market → zaman şeridi → "…".
//
//  ⓘ TARİHÇE: 2026-09-08'de bir ders buradan çıkmıştı ve hâlâ geçerli —
//    CANLILIK GEÇİŞLİ DEĞİLDİR. Bir tip, kendisi oyuncuya ulaşmayan bir
//    ebeveynden çağrıldığı için canlı sayılamaz; `#Preview` de kullanım
//    sayılmaz (derleyiciye görünür, OYUNCUYA görünmez).
//    Ayrıntı: DURUM.md 21.124.
//
import SwiftUI

struct IntervalsSheet: View {
    // 🔴 ESKİ HAVUZ 12 ARALIK SUNUYORDU, SUNUCU 3'ÜNÜ TANIYORDU.
    //    `3m` `5m` `30m` `2h` `6h` `8h` `12h` `3d` `1w` → karşılıksız; üstelik
    //    `3m` `8h` `3d` çubuğun sıra listesinde de yoktu, yani seçilse bile
    //    EKRANDA HİÇ GÖRÜNMÜYORDU ("seçtin" der, çıkmaz). Tek kaynak aşağıda.
    let times = MarketIntervals.bilinen
    @Binding var selected: Set<String>
    let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16)),
        GridItem(.flexible(), spacing: normalizeWidth(16))
    ]
//    var goToIntervals: () -> Void = {}
    /// K163 (a): çipin dikey hücre taşması — çizilen boy `normalizeWidth(40)`, hücre en az `RDLOlcu.dokunmaTabani`.
    @MainActor private static var hucreTasmasi: CGFloat { max(0, (RDLOlcu.dokunmaTabani - normalizeWidth(40)) / 2) }
    var body: some View {
        ZStack{
            Color.rdlGirdi
                .ignoresSafeArea()
            
            VStack{
                Text("Intervals")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(24))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                LazyVGrid(columns: columns, spacing: normalizeHeight(16)) {
                    ForEach(times, id: \.self){time in
                        let isSelected = selected.contains(time)
                        Text(time)
                            .font(.inter(normalize(16), weight: .regular))
                            .foregroundStyle(Color.rdlMetin)
                            .frame(minWidth: normalizeWidth(72), minHeight: normalizeWidth(40))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .stroke(lineWidth: normalize(1))
                                    .foregroundStyle(isSelected ? Color.rdlAmberCH : Color.rdlMetin)
                            )
                            // X305 (TF 2017, aynı rol: aralık çipi): zemin yalnız çerçeve çizgisi — içi dokunulmazdı.
                            .contentShape(RoundedRectangle(cornerRadius: normalize(8)))
                            // K163 (a): çizilen çip aynı (72 × 40 ölçekli; 375 genişlikte 40 pt); dokunma hücresi ≥ 44 × 44
                            // ölçeksiz — dikey taşma satır aralığının (16) içinde kalır, yerleşim oynamaz.
                            .padding(.vertical, Self.hucreTasmasi)
                            .contentShape(Rectangle())
                            .padding(.vertical, -Self.hucreTasmasi)
                            .onTapGesture {
                                hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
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
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.horizontal, -normalizeWidth(30))
                    .padding(.top, normalizeHeight(32))
                
//                Button {
//                    //MARK: Navigation Intervals
//                    goToIntervals()
//                } label: {
//                    HStack {
//                        Text("Select preferred intervals")
//                            .font(.inter(normalize(16), weight: .regular))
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
            .padding(.horizontal, normalizeWidth(32))
        }
        .presentationDetents([.height(normalizeHeight(363))])
    }
}

#Preview {
    @Previewable @State var show = true
    @Previewable @State var selected: Set<String> = []
    ZStack{
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        IntervalsSheet(selected: $selected)
            .presentationDragIndicator(.visible)
    }
    
}
