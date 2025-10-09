struct BuyItemModal: View {
    @Binding var bidAskText: String
    var itemText: String
    var itemPrice: String
    var itemCurrency: String
    var description: String
    @Binding var note: String
    var action: () -> Void
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()
            VStack{
                VStack{
                    HStack{
                        Spacer()
                        Image("Info")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(normalize(8))
                    }
                    
                    Image("joystick")
                        .resizable()
                        .frame(width: normalizeWidth(108), height: normalizeHeight(116))
                        .padding(.top, normalizeHeight(12))
                    
                    HStack {
                        Text(itemText)
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        
                        Text("\(itemPrice)" + " \(itemCurrency)")
                            .font(.dmSans(normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                        
                    }
                    .padding(.top, normalizeHeight(8))
                    
                    Text(description)
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.top, normalizeHeight(16))
                    
                    TextField(
                        "",
                        text: $note,
                        prompt:
                            Text("Add a short note for the seller (optional).")
                            .italic()
                            .foregroundStyle(.colorTextMutedDark2)
                    )
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .textFieldStyle(.plain)
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(20))
                    .padding(.leading, normalizeWidth(10))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(2))
                            .foregroundStyle(.colorSurfaceDark2)
                    )
                    .padding(.top, normalizeHeight(27))
                    .padding(.horizontal, normalizeWidth(27))
                    
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .presentationDetents([.height(normalizeHeight(454))])
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(8))
                                .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                                .foregroundStyle(.colorSurfaceDark3)
                            TextField(
                                "",
                                text: $bidAskText,
                                prompt: Text("BID/ASK")
                                    .font(.dmSans(normalize(14), weight: .bold))
                                    .foregroundStyle(.colorTextDark)
                            )
                            .font(.dmSans(normalize(14), weight: .bold))
                            .keyboardType(.numberPad)
                            .foregroundStyle(.colorTextDark)
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.center)
                            .frame(width: normalizeWidth(110), height: normalizeHeight(36))
                        }
                        
                        Spacer()

                        Button {
                            //MARK: BUY Button
                            action()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                                    .foregroundStyle(.colorPrimary1)

                                let actionTitle: String = bidAskText
                                    .trimmingCharacters(in: .whitespacesAndNewlines)
                                    .isEmpty ? "BUY" : "BID/ASK"

                                Text(actionTitle)
                                    .font(.dmSans(normalize(14), weight: .bold))
                                    .foregroundStyle(.colorTextDark)
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(30))
                    .padding(.vertical, normalizeHeight(10))
                    .background(Color.colorSurfaceDark.opacity(0.95))
                }
    }
}

#if DEBUG
import SwiftUI

private struct BuyItemSheetPreviewWrapper: View {
    @State private var bidAskText: String = ""
    @State private var note: String = ""
    @State private var show: Bool = true

    var body: some View {
        ZStack {
            Color.colorBackgroundDark.ignoresSafeArea()

//            BuyItemModal(
//                bidAskText: $bidAskText,
//                itemText: "Ancient Relic",
//                itemPrice: "24.99",
//                itemCurrency: "USD",
//                description: "A rare artifact from the old empire. Perfectly balanced, as all things should be.",
//                note: $note,
//                action: {
//                    // preview action
//                }
//            )
        }
        .sheet(isPresented: $show, content: {
            
            BuyItemModal(
                bidAskText: $bidAskText,
                itemText: "Ancient Relic",
                itemPrice: "24.99",
                itemCurrency: "USD",
                description: "A rare artifact from the old empire. Perfectly balanced, as all things should be.",
                note: $note,
                action: {
                    // preview action
                }
            )
        })
        .preferredColorScheme(.dark)
    }
}

#Preview("BuyItemSheet – Dark") {
    BuyItemSheetPreviewWrapper()
}

#endif
