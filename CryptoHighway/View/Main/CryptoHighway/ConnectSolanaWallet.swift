//
//  ConnectSolanaWallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import SwiftUI

struct ConnectSolanaWallet: View {
    @Environment(\.openURL) var openURL
    @StateObject private var walletVM = WalletViewModel()
    var body: some View {
        GeometryReader{geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack{
                    Spacer()
                    Image("ConnectWallet")
                        .resizable()
                        .frame(width: normalizeWidth(126), height: normalizeHeight(124))
                    
                    Text("Connect your Solana wallet")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(82))
                    
                    Text("Securely link a wallet to trade and\n manage your assets.")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(22))
                    
                    Spacer()
                    
                    Button {
                        //Deep Linking
                        if let url = PhantomLinkManager.shared.buildConnectURL() {
                            openURL(url)
                        }
                    } label: {
                        Text("Connect Solana Wallet")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.vertical, normalizeHeight(20))
                            .padding(.horizontal, normalizeWidth(74))
                            .background(Color.colorSurfaceDark4)
                            .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                        
                    }
                }
            }
            .preference(key: TabBarHiddenKey.self, value: true)
        }
        .onReceive(PhantomLinkManager.shared.publicKeySubject) { publicKey in
                print(publicKey)
            }
    }
    
}

#Preview {
    ConnectSolanaWallet()
}
