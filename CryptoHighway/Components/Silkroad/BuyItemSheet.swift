import Kingfisher
import SwiftUI

struct BuyItemModal: View {
    @EnvironmentObject var itemsVM: ItemsViewModel

    var itemId: String
    @Binding var bidAskText: String
    var imageUrl: String
    var itemText: String
    var itemPrice: String
    var itemCurrency: String
    var description: String
    @Binding var note: String
    var action: () -> Void

    @State private var isFailed: Bool = false
    @State private var showDetail: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.colorSurfaceDark
                    .ignoresSafeArea()
                VStack {
                    VStack {
                        HStack {
                            Spacer()
                            Button {
                                itemsVM.getItemsById(id: itemId) {
                                    showDetail = true
                                }
                            } label: {
                                Image("Info")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(
                                        width: normalizeWidth(20),
                                        height: normalizeWidth(20)
                                    )
                                    .foregroundStyle(.colorTextMutedDark2)
                            }

                        }
                        .padding(normalize(16))

                        if isFailed {
                            Image("joystick")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(108),
                                    height: normalizeHeight(116)
                                )
                                .padding(.top, normalizeHeight(12))
                        } else {
                            KFImage(URL(string: imageUrl))
                                .placeholder {
                                    ProgressView()
                                        .tint(.colorTextDark)
                                        .frame(
                                            width: normalizeWidth(108),
                                            height: normalizeHeight(116)
                                        )
                                }
                                .onFailure { _ in
                                    isFailed = true
                                }
                                .cacheMemoryOnly()
                                .resizable()
                                .frame(
                                    width: normalizeWidth(108),
                                    height: normalizeHeight(116)
                                )
                                .padding(.top, normalizeHeight(12))
                        }

                        HStack {
                            Text(itemText)
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)

                            Text(
                                "\(formatToShortNumber(itemPrice))"
                                    + " \(itemCurrency)"
                            )
                            .font(.dmSans(normalize(14), weight: .regular))
                            .foregroundStyle(.colorTextDark)

                        }
                        .padding(.top, normalizeHeight(8))

                        Text(description)
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(50))
                            .padding(.top, normalizeHeight(16))

                        TextField(
                            "",
                            text: $note,
                            prompt:
                                Text(
                                    "Add a short note for the seller (optional)."
                                )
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
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .center
                )
            }
            .navigationDestination(isPresented: $showDetail) {
                if let item = itemsVM.item {
                    ItemDetailView(
                        imageUrl: item.imageUrl,
                        itemName: item.name,
                        game: item.game ?? "",
                        category: item.category ?? "",
                        description: item.description
                    )
                } else {
                    // FIX (audit HIGH): prod'da Türkçe kırmızı debug placeholder gösteriliyordu.
                    // Temiz, kullanıcı-dostu boş-durum mesajı.
                    Text("Item unavailable. Please try again.")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(normalize(16))
                }
            }
            .presentationDetents([.height(normalizeHeight(454))])
            .presentationDragIndicator(.visible)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                HStack {
                    BidAskButton(bidAskText: $bidAskText)

                    Spacer()

                    Button {
                        hapticFeedback()
                        action()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(8))
                                .frame(
                                    width: normalizeWidth(148),
                                    height: normalizeHeight(42)
                                )
                                .foregroundStyle(.colorPrimary1)

                            let actionTitle: String =
                                bidAskText
                                    .trimmingCharacters(
                                        in: .whitespacesAndNewlines
                                    )
                                    .isEmpty ? "BUY" : "BID/ASK"

                            Text(LocalizedStringKey(actionTitle))
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(30))
                .padding(.vertical, normalizeHeight(10))
            }
        }
    }
}
