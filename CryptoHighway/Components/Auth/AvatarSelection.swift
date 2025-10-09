//
//  AvatarSelection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.09.2025.
//

import SwiftUI

struct AvatarSelection: View {
    @State private var selectedImage = "animal_1"
    @State private var selectedName = "animal"
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false
    var action: () -> Void = {}
    
    var body: some View {
        HStack{
            Text("choose an avatar*")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
        }
        .padding(.top, normalizeHeight(16))
        
        Image(selectedImage)
            .resizable()
            .frame(width: normalizeWidth(120), height: normalizeWidth(120))
            .padding(.top, normalizeHeight(8))
        
        HStack {
            Text("Cryptohighway")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Button {
                //MARK: Edit Username
            } label: {
                Image("PencilSimpleLine")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .foregroundStyle(.colorTextDark)
            }
        }
        .padding(.top, normalizeHeight(8))
        
        HStack(spacing: normalizeWidth(12)){
            AvatarCategory(name: "Animal", selected: $animalSelected){
                //MARK: Animal
                selectedName = "animal"
                animalSelected = true
                humanSelected = false
                aiSelected = false
            }
            AvatarCategory(name: "AI", selected: $aiSelected){
                //MARK: AI
                selectedName = "ai"
                aiSelected = true
                animalSelected = false
                humanSelected = false
            }
            AvatarCategory(name: "Human", selected: $humanSelected){
                //MARK: Human
                selectedName = "human"
                humanSelected = true
                animalSelected = false
                aiSelected = false
            }
        }
        .padding(.top, normalizeHeight(40))
        
        
        ImageGridView(imageName: $selectedName, selectedImage: $selectedImage)
            .padding(.top, normalizeHeight(22))
        
        CustomButton(title: "Continue", bgColor: .colorPrimary1, textColor: .colorSurfaceDark) {
            action()
        }
        .padding(.top, normalizeHeight(22))
    }
}

#Preview {
    AvatarSelection()
}
