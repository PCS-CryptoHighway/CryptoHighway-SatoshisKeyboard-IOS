// i18n:[ÖLÜ] — 2026-09-09 ölçümü, 2026-09-15'te GÜNCELLENDİ.
//
// `CryptoHighwayHome` deponun hiçbir yerinden çağrılmıyor (tanımı dışında
// 0 atıf). 2025-09-03'te doğmuş, hiç bağlanmamış bir yüzey.
//
// 🔴 SAHTE VERİ KALDIRILDI (2026-09-15). Liste `ForEach(0..<15)` ile
//    BİRBİRİNİN AYNI 15 satır basıyordu (sabit bir "1:1 kur" cümlesi;
//    o cümle-anahtar 2026-10-03'te tablolardan da silindi, dalga-8).
//    Bu bir liste değil, liste TAKLİDİYDİ; ekran canlansaydı oyuncu onu
//    piyasa verisi sanardı. Artık `marketplaceVM.pairs` — sunucunun
//    gerçek çiftleri — ve liste boşken ZERO LAW cümlesi var.
//    (`sahte_veri_guard` bu ekranı adıyla sayıyordu; mandal 1 → 0.)
//
// 🔶 EKRAN HÂLÂ DİRİLTİLMEDİ ve sebebi ÖLÇÜLDÜ, kusur değil: bu yüzeyin
//    CANLI KARŞILIĞI VAR — Terminal kervanı ve `SelectPairSheet` aynı
//    `PairData` listesini zaten çiziyor. Diriltmek İKİNCİ bir mağaza
//    yüzeyi üretirdi ve bu deponun bütün oturumu iki defterin ayrışmasını
//    avlamakla geçti. Karar Reader'ın; SİLİNMİYOR (hüküm 21.137).
//
// ⚠ İki boş `Button` (takas oku · yüzen artı) OLDUĞU GİBİ duruyor:
//   ölü tuşa his eklemek onu CANLI hissettirir, sayıyı düşürür ve
//   oyuncuya hiçbir şey vermez ([[feedback_var_olmak_anlamli_degil]]).
//   `olu_tus_guard` ikisini de sayıyor ve mandal onları saklamıyor.
//
//  CryptoHighwayHome.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoHighwayHome: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    var pageName: String = "CryptoHighway"
    @State private var selection: Int = 0
    
    var body: some View {
        GeometryReader{ geo in
            ZStack(alignment: .bottomTrailing){
                Color.rdlZemin
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: pageName){
                        router.pushProfile(context: .cryptoMarket)
                    }
                    
                    ScoreHeading()
                    
                    VStack {
                        
                        PageTitle(title: "HighwayStores", colors: [Color.rdlMetin])
                            .padding(.top, normalizeHeight(12))
                          
                        HStack{
                            Avatar(imageName: "human_1", frame: 25)
                                .background(
                                    Circle()
                                        .frame(width: normalizeWidth(35), height: normalizeWidth(35))
                                        .foregroundStyle(Color.rdlGirdi)
                                )
                            
                            UnderlineSegmentedPicker(selection: $selection, items: ["USD", "PCS"])
                                .padding(.horizontal, normalizeWidth(12))
                            
                            Button {
                                //
                            } label: {
                                Image("ArrowsDownUp")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                    .foregroundStyle(Color.rdlMetin)
                                    .padding(normalize(2))
                                    .background(
                                        RoundedRectangle(cornerRadius: normalize(4))
                                            .foregroundStyle(Color.rdlGirdi)
                                    )
                            }
                            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                        }
                        .padding(.horizontal, normalizeWidth(16))
                        
                        ScrollView {
                            LazyVStack(spacing: normalizeHeight(12)) {
                                ForEach(marketplaceVM.pairs) { pair in
                                    PairRowItem(pair: pair)
                                }
                                // ZERO LAW — liste boşsa "hiç yok" ile
                                // "daha okumadık" ayrı cümlelerdir; sahte
                                // satırla doldurmak ikisini de yalanlardı.
                                if marketplaceVM.pairs.isEmpty {
                                    Text(AppLocale.t("chart.empty.noData"))
                                        .font(.inter(normalize(12), weight: .medium))
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.vertical, normalizeHeight(24))
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                        }
                    }
                    .padding(.top, normalizeHeight(24))
                    
                    Spacer()
                }
                
                FloatingPlusButton(color: Color.rdlAmberCH) {
                    //MARK: Plus Action
                }
                .padding()
            }
        }
        .onAppear {
            // Liste artık UYDURULMUYOR, SORULUYOR.
            if marketplaceVM.pairs.isEmpty { marketplaceVM.getPairs() }
        }
    }
}

#Preview {
    CryptoHighwayHome()
        .environmentObject(UserViewModel())
        .environmentObject(MarketPlaceViewModel())
        .environmentObject(MainFlowRouter())
}
