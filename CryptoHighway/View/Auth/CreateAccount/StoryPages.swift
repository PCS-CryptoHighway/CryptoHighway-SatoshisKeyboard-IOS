//
//  AvatarSelection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.09.2025.
//

import SwiftUI

struct AvatarSelection: View {
    @State private var selectedIndex = 0
    @State private var selectedImage = "animal_1"
    @State private var selectedName = "animal"
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack{
                    
                    HStack{
                        RoundedRectangle(cornerRadius: normalize(2))
                            .fill(selectedIndex == 0 ? Color.colorPrimary1 : Color.colorTextDark)
                            .frame(width: normalizeWidth(182), height: normalizeHeight(4))
                        
                        RoundedRectangle(cornerRadius: normalize(2))
                            .fill(selectedIndex == 1 ? Color.colorPrimary1 : Color.colorTextDark)
                            .frame(width: normalizeWidth(182), height: normalizeHeight(4))
                        
                    }
                    
                    
                    
                    CustomButton(title: "Continue", bgColor: .colorPrimary1, textColor: .colorSurfaceDark) {
                        //
                    }
                    .padding(.top, normalizeHeight(22))
                    
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
            }
        }
    }
}

#Preview {
    AvatarSelection()
}
