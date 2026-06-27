//
//  ArrowUserHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.10.2025.
//

import SwiftUI

struct ArrowUserHeader: View {
    @EnvironmentObject private var router: MainFlowRouter
    var title: String
    var imageName:String = "human_1"
    var action: () -> Void = {}
    var body: some View {
        HStack{
            Button {
                //MARK: Router pop
                router.pop()
            } label: {
                Image("ArrowLeft")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorTextDark)
            }
            
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Button {
                //MARK: User Circle Gear
                action()
            } label: {
                Image(imageName)
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }
            
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
        .overlay(alignment: .bottom){
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorSurfaceDark)
        }
        .padding(.top, normalizeHeight(12))
    }
}

#Preview {
    ArrowUserHeader(title: "Intervals", imageName: "human_1")
}
