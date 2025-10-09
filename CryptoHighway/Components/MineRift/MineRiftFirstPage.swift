//
//  MineRiftFirstPage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

import SwiftUI

struct MineRiftFirstPage: View {
    var selectedBodyImageName: String? = nil
    var selectedAvatarImageName: String? = nil
    var robotAction: () -> Void = { }
    var gearAction: () -> Void = { }
    var imageAction: () ->  Void = { }
    var body: some View {
        VStack{
            HStack(alignment: .top) {
                
                ZStack(alignment: .top) {
                    Image(selectedBodyImageName ?? "minerift")
                        .resizable()
                        .frame(width: normalizeWidth(221), height: normalizeHeight(280))
                        .onTapGesture {
                            withAnimation {
                                robotAction()
                            }
                        }
                    
                    Image(selectedAvatarImageName ?? "circle")
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorSurfaceDark3)
                        .padding(.top, normalizeHeight(26))
                }
                
                
                CircularButton(imageName: "GearSix"){
                    //MARK: Settings
                    withAnimation {
                        gearAction()
                    }
                }
                .padding(.leading, normalizeWidth(30))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, normalizeWidth(30))
            .padding(.top, normalizeHeight(87))
            
            ImageButton(imageName: "cekic_icon", action: {
                //MARK: Cekic Button
                withAnimation{
                    imageAction()
                }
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
