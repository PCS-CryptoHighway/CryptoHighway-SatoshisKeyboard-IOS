//
//  FriendsDetailItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct FriendsDetailItem: View {
    var username: String
    var deleteAction: () -> Void = {}
    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image("human_1")
                .resizable()
                .frame(width: normalizeWidth(48), height: normalizeWidth(48))

            Text(LocalizedStringKey("@\(username)"))
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()

            Button {
                //Delete Friend
                deleteAction()
            } label: {
                Image("XThin")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )
                    .foregroundStyle(.colorTextMutedDark)
            }

        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(Color.colorSurfaceDark2)
        .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
        .padding(.horizontal, normalizeWidth(16))
    }
}

struct FriendsRequestDetailItem: View {
    var username: String
    var acceptAction: () -> Void = {}
    var rejectAction: () -> Void = {}
    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image("human_1")
                .resizable()
                .frame(width: normalizeWidth(48), height: normalizeWidth(48))

            Text(LocalizedStringKey("@\(username)"))
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()
            
            Button {
                //Reject Action
                rejectAction()
            } label: {
                Image("rejectButton")
            }
            
            Button {
                //Accept Action
                acceptAction()
            } label: {
                Image("acceptButton")
            }



        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(Color.colorSurfaceDark2)
        .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    FriendsRequestDetailItem(username: "mahmutozkan")
}
