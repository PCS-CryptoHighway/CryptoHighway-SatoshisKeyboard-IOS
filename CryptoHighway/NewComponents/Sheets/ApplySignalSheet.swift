import SwiftUI

struct ApplySignalSheet: View {
    @EnvironmentObject var signalVM: SignalViewModel

    let onExecute: () -> Void
    let onCancel: () -> Void

    @State private var cycleShowMTPI: Bool = true

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark.circle")
                .resizable()
                .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .padding(.top, normalizeHeight(38))

            Text("True Position:")
                .font(.inter(normalize(40), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .padding(.top, normalizeHeight(16))

            Text(
                "If you didn't implement signals yet, you can still execute;\nsince MTPI hasn't change yet."
            )
            .font(.inter(normalize(13), weight: .regular))
            .foregroundStyle(.colorTextDark)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, normalizeHeight(8))
            .padding(.horizontal)
            .multilineTextAlignment(.center)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(signalVM.signalData?.assets ?? [], id: \.id) { asset in
                        let label = asset.symbol.uppercased() == "USDT"
                            ? "$ CASH"
                            : "Spot \(asset.symbol)"
                        Text(label)
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(6))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(35))
                                    .foregroundStyle(.colorTextDark.opacity(0.2))
                            )
                    }
                }
                .frame(minWidth: UIScreen.main.bounds.width, alignment: .center)
            }
            .padding(.top, normalizeHeight(20))

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.1))
                .padding(.vertical, normalizeHeight(10))
                .padding(.horizontal)

            if signalVM.isExecuteLoading {
                ProgressView()
                    .tint(.colorPrimary1)
                    .scaleEffect(1.5)
                    .padding(.top, normalizeHeight(163))
            } else {
                CustomButton(
                    title: "Execute Now",
                    bgColor: .colorPrimary1,
                    textColor: .colorBlack,
                    cornerRadius: 12
                ) {
                    onExecute()
                }
                .padding(.top, normalizeHeight(163))
                .padding(.horizontal)
            }

            HStack {
                let mtpi = signalVM.signalData?.mtpiValue ?? 0
                let ltpi = signalVM.signalData?.ltpiValue ?? 0

                ForEach([
                    ("MTPI", mtpi),
                    ("LTPI", ltpi),
                    ("Macro", mtpi)
                ], id: \.0) { label, value in
                    VStack(spacing: normalizeHeight(8)) {
                        Text(label)
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                        Text(String(format: "%.2f", value))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(
                                value > 0 ? .colorPrimary1 : value < 0 ? .colorError : .colorTextDark
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .foregroundStyle(.colorTextDark.opacity(0.05))
                    )
                }
            }
            .padding(.top, normalizeHeight(24))
            .padding(.horizontal)

            HStack {
                let cycleVal = cycleShowMTPI
                    ? (signalVM.signalData?.mtpiValue ?? 0)
                    : (signalVM.signalData?.ltpiValue ?? 0)
                let cycleLabel = cycleShowMTPI ? "MTPI" : "LTPI"
                let cycleColor: Color = cycleVal > 0 ? .colorPrimary1 : .colorError

                Circle()
                    .foregroundStyle(cycleColor)
                    .frame(width: normalizeWidth(5), height: normalizeWidth(5))

                Text(cycleLabel)
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .animation(.default, value: cycleShowMTPI)

                Spacer()

                Text(String(format: "%.2f", cycleVal))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())

                ZStack {
                    Circle()
                        .stroke(.colorTextDark.opacity(0.1), lineWidth: normalizeWidth(2))
                    Circle()
                        .trim(from: 0, to: CGFloat(min(abs(cycleVal), 1.0)))
                        .stroke(cycleColor, style: StrokeStyle(lineWidth: normalizeWidth(2), lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .animation(.easeInOut(duration: 0.4), value: cycleVal)
            }
            .padding(.vertical, normalizeHeight(18))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorTextDark.opacity(0.05))
            )
            .padding(.top, normalizeHeight(16))
            .padding(.horizontal)
            .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { _ in
                withAnimation(.easeInOut(duration: 0.4)) {
                    cycleShowMTPI.toggle()
                }
            }

            HStack {
                Image(systemName: "exclamationmark.circle.fill")
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorError.opacity(0.2))

                VStack(alignment: .leading) {
                    Text("Extreme Risk")
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color(hex: "FF6467"))
                    Text("BTC Data = Leverage Impermissible X")
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Text("Cash Data = Gold Only")
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
                Spacer()
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorError.opacity(0.2))
            )
            .padding(.top, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))

            Button {
                onCancel()
            } label: {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                        .resizable()
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Text("Cancel Position")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            }
            .padding(.top, normalizeHeight(20))

            Spacer()
        }
        .background(Image("applySignalBG"))
        .presentationDetents([.height(normalizeHeight(754))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    Color.colorTabBar.ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            ApplySignalSheet(onExecute: {}, onCancel: {})
                .environmentObject(SignalViewModel())
        }
}
