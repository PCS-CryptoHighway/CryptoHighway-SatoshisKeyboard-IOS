//
//  PnlAnalysisView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.02.2026.
//

import SwiftUI

struct PnlAnalysisView: View {
    @EnvironmentObject var router: MainFlowRouter

    @State private var selectedPeriod: Int = 0
    var periodOptions = [("", "All Time"), ("", "Open"), ("", "Closed")]
    @State private var selectedPositionOption: Int = 0
    var positionOptions = [("", "All"), ("", "Open"), ("", "Closed")]
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Arrow_Header(title: "PnL Analysis") {
                    router.pop()
                }

                StrokeImageTextPicker(
                    selection: $selectedPeriod,
                    items: periodOptions
                )
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(22))

                LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
                    PnlInfoCard(
                        title: "Balance",
                        value: "$0.00",
                        description: "0 Sol"
                    )
                    PnlInfoCard(
                        title: "Balance",
                        value: "$0.00",
                        description: "0 Sol"
                    )
                    PnlInfoCard(
                        title: "Balance",
                        value: "$0.00",
                        description: "0 Sol"
                    )
                    PnlInfoCard(
                        title: "Balance",
                        value: "$0.00",
                        description: "0 Sol"
                    )
                }

                StrokeImageTextPicker(
                    selection: $selectedPositionOption,
                    items: positionOptions
                )
                .padding(.top, normalizeHeight(34))
                .padding(.bottom, normalizeHeight(26))

                HStack(spacing: normalizeWidth(32)) {
                    Text("Tokens")
                        .font(.inter(normalize(11), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Spacer()

                    Text("Balance")
                        .font(.inter(normalize(11), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Text("Total PnL")
                        .font(.inter(normalize(11), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
                .padding(.horizontal, normalizeWidth(16))

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)){
                        ForEach(1..<10){_ in
                            PositionInfoCard()
                        }
                    }
                }
                .padding(.top, normalizeHeight(12))

                Spacer()
            }
            .safeAreaInset(edge: .bottom, content: {
                CustomButton(title: "Share", bgColor: Color(hex: "#00FFE6"), textColor: Color(hex: "#002420"), cornerRadius: normalize(12)) {
                    //Share Action
                }
            })
            .padding(.horizontal, normalizeWidth(16))
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }
}

#Preview {
    PnlAnalysisView()
}

struct PnlInfoCard: View {
    var title: String
    var value: String
    var description: String
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))

            Text(value)
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(12))

            Text(description)
                .font(.inter(normalize(11), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .padding(.top, normalizeHeight(8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorTextDark.opacity(0.05))
                
        )
    }
}

struct PositionInfoCard: View {
    var body: some View {
        HStack{
            Circle()
                .frame(
                    width: normalizeWidth(28),
                    height: normalizeWidth(28)
                )

            HStack {
                Text("SOL")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                Image("check-badge")
            }
            .padding(.leading, normalizeWidth(12))
            
            Spacer()
            
            VStack(alignment: .trailing){
                Text("$23,09")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Text("23,09")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            .padding(.trailing, normalizeWidth(32))
            
            VStack(alignment: .trailing){
                Text("$0,00")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Text("%0")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }

        }
        .padding(.vertical, normalizeHeight(14))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .foregroundStyle(Color(hex: "#031D2B"))
        )
    }
}
