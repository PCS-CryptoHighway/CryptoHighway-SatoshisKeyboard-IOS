//
//  Avatar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Avatar: View {
    var imageName: String
    var width: CGFloat
    var height: CGFloat
    
    var body: some View {
        Image(imageName)
            .resizable()
            .frame(width: normalizeWidth(width), height: normalizeWidth(height))
            .clipShape(Circle())
    }
}
