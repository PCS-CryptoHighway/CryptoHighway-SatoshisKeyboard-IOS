//
//  MineRiftFirstPage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

import SwiftUI

struct MineRiftFirstPage: View {
    var gearAction: () -> Void = { }
    var body: some View {
        VStack{
            HStack(alignment: .top) {
                Image("minerift")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(221), height: normalizeHeight(280))
                    .foregroundStyle(.colorSurfaceDark)
                
                
                CircularButton(imageName: "GearSix"){
                    //MARK: Settings
                    gearAction()
                }
                .padding(.leading, normalizeWidth(30))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, normalizeWidth(30))
            .padding(.top, normalizeHeight(87))
            
            ImageButton(imageName: "cekic_icon", action: {
                //MARK: Cekic Button
            })
            .padding(.top, normalizeHeight(50))
            
            StrokeText(text: "24 USD / 24 h.")
                .padding(.top, normalizeHeight(50))
            
            Spacer()
        }
    }
}

#Preview {
    MineRiftFirstPage()
}
