//
//  HarvestSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.12.2025.
//

import SwiftUI

/// ⚰️ ÇAĞRISIZ — MÜHÜRLÜ (2026-08-12, §4.10.C.8/2 borcunun kapanışı)
///
/// Bu sheet'in depoda TEK referansı aşağıdaki kendi `#Preview`'ıdır; hiçbir
/// ekran onu sunmuyor (repo taraması: 0 gerçek çağrı yeri). Dosya adı da
/// geçmişini ele veriyor — başlık `HarvestSheet.swift`, içerik "Harvest
/// Profits" / "No profits available to harvest right now."; yani bu, pasif
/// kazanç (harvest) akışının boş-durum yüzeyiydi ve o akış bugün
/// `PassiveHarvestSheet` üzerinden yürüyor.
///
/// SİLİNMEDİ, MÜHÜRLENDİ ([[feedback-transform-dont-delete]]): korunan şey
/// render yolu değil BİLGİ — "harvest boş durumu ayrı bir sheet olarak
/// tasarlanmıştı" kaydı. Yeniden hayata dönerse iki şey ZORUNLU:
///   1. metinler anahtarlanır (bugün ham EN, F3.2 sözleşmesi),
///   2. boş durum şablonuna uyar (glif → başlık → SEBEP → İLERLETEN buton) —
///      bugünkü tek aksiyonu "Close", yani bir çıkmaz (alert/boş-durum
///      sözleşmesi ihlali).
struct InfoCloseSheet: View {
    var action: () -> Void = { }
    var body: some View {
        ZStack{
            Color.colorBackgroundDark
                .ignoresSafeArea()
            
                VStack(spacing: 0){
                    Text("Harvest Profits")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(32))
                    
                    Text("No profits available to harvest right now.")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(32))
                    
                    CustomButton(title: "Close", bgColor: .colorPrimary1, textColor: .colorBackgroundDark) {
                        action()
                    }
                    .padding(.top, normalizeHeight(30))
                    
                    Spacer()
                }
        }
        .presentationDetents([.height(normalizeHeight(200))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    @Previewable @State var show = true
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        InfoCloseSheet()
    }
}
