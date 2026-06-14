import SwiftUI

// MARK: - Leverage Sheet
struct LeverageSheet: View {
    @Binding var leverageValue: Int
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            Text("Leverage")
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(26))

            Text("\(leverageValue)x")
                .font(.inter(normalize(20), weight: .semibold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .animation(.none, value: leverageValue)

            HStack {
                Button {
                    leverageValue = 1
                } label: {
                    Text("Min")
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.brand, Color(hex: "B5E3A3")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(.vertical, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(35))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.brand.opacity(0.05))
                        )
                }

                Spacer()

                Button {
                    leverageValue = 1000
                } label: {
                    Text("Max")
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.brand, Color(hex: "B5E3A3")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(.vertical, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(35))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.brand.opacity(0.05))
                        )
                }
            }

            LeverageRulerPicker(value: $leverageValue)
                .padding(.top, normalizeHeight(20))

            CustomButton(title: "Confirm", bgColor: Color.brand, textColor: .colorBlack, cornerRadius: normalize(12), action: {
                isPresented = false
            })
            .padding(.top, normalizeHeight(20))

            // Apple 3.1.5(a) — simüle ticaret işareti.
            Text("Simulated leverage — no real trading or money.")
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(12))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(22))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colorTabBar.ignoresSafeArea())
        .presentationDetents([.height(normalizeHeight(284))])
        .presentationDragIndicator(.visible)
    }
}
