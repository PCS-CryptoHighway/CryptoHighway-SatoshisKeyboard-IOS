//
//  ImageGridView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.09.2025.
//

import SwiftUI

struct ImageGridView: View {
    @Binding var imageName: String
    @Binding var selectedImage: String
    
    var images: [String] {
        Array(1...9).map { "\(imageName)_\($0)" }
    }
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeWidth(18)){
            ForEach(images, id: \.self){ img in
                Button {
                    selectedImage = img
                } label: {
                    ZStack{
                        Circle()
                            .frame(width: normalizeWidth(105), height: normalizeWidth(105))
                            .foregroundStyle(.colorSurfaceDark)
                        
                        Image(img)
                            .resizable()
                            .scaledToFit()
                            .frame(width: normalizeWidth(105), height: normalizeWidth(105))
                            .clipShape(Circle())
                            .overlay {
                                if selectedImage == img {
                                    Circle().stroke(
                                        LinearGradient(
                                            colors: [.colorPrimary1, .colorTextDark],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: normalize(3)
                                    )
                                }
                            }
                    }
                  
                }
                .buttonStyle(.plain)
            }
        }
    }
}
