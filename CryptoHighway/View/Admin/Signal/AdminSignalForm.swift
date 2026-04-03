import SwiftUI

enum AdminSignalFormMode {
    case create
    case update
}

struct AdminSignalForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @StateObject private var vm = AdminSignalViewModel()
    let mode: AdminSignalFormMode

    @State private var newAssetSymbol = ""
    @State private var newAssetPercentage = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: mode == .create ? "Create Signal" : "Update Signal") {
                    adminRouter.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Signal Info") {
                            AdminFormField(label: "Position Label", text: $vm.truePositionLabel, placeholder: "e.g. Bull")
                            AdminFormField(label: "Current Market", text: $vm.currentMarket, placeholder: "e.g. Mean Reverting")
                            AdminFormField(label: "Market Trend", text: $vm.marketTrend, placeholder: "e.g. NO TREND")
                            AdminFormField(label: "Trend Value", text: $vm.trendValue, placeholder: "0", keyboardType: .decimalPad)
                        }

                        AdminFormSection(title: "Probabilities") {
                            AdminFormField(label: "Medium Term Probability", text: $vm.mediumTermProbability, placeholder: "e.g. Positive & +ROC")
                            AdminFormField(label: "MTPI Value", text: $vm.mtpiValue, placeholder: "0", keyboardType: .decimalPad)
                            AdminFormField(label: "Long Term Probability", text: $vm.longTermProbability, placeholder: "e.g. Positive & Normal")
                            AdminFormField(label: "LTPI Value", text: $vm.ltpiValue, placeholder: "0", keyboardType: .decimalPad)
                        }

                        AdminFormSection(title: "Description") {
                            AdminFormField(label: "Description", text: $vm.descriptionText, placeholder: "Signal description")
                        }

                        AdminFormSection(title: "Assets") {
                            ForEach(Array(vm.assets.enumerated()), id: \.offset) { index, asset in
                                HStack {
                                    Text("\(asset.symbol): \(String(format: "%.0f", asset.percentage))%")
                                        .font(.inter(normalize(14), weight: .medium))
                                        .foregroundStyle(.colorTextDark)
                                    Spacer()
                                    Button {
                                        vm.assets.remove(at: index)
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundStyle(.red)
                                    }
                                }
                            }

                            HStack(spacing: normalizeWidth(8)) {
                                AdminFormField(label: "Symbol", text: $newAssetSymbol, placeholder: "BTC")
                                AdminFormField(label: "%", text: $newAssetPercentage, placeholder: "50", keyboardType: .decimalPad)
                                Button {
                                    if !newAssetSymbol.isEmpty, let pct = Double(newAssetPercentage) {
                                        vm.assets.append(AdminSignalAssetInput(symbol: newAssetSymbol.uppercased(), percentage: pct))
                                        newAssetSymbol = ""
                                        newAssetPercentage = ""
                                    }
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: normalize(24)))
                                        .foregroundStyle(.brandTunes500)
                                }
                                .padding(.top, normalizeHeight(18))
                            }
                        }

                        if let error = vm.errorMessage {
                            Text(error)
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.red)
                        }

                        if vm.isSaving {
                            ProgressView().tint(.white)
                        } else {
                            CustomButton(
                                title: mode == .create ? "Create Signal" : "Update Signal",
                                bgColor: .brandTunes500
                            ) {
                                if mode == .create {
                                    vm.createSignal { showSuccess = true }
                                } else {
                                    vm.updateSignal { showSuccess = true }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(16))
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .onAppear {
            if mode == .update {
                vm.loadCurrentSignal()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    vm.populateFormFromCurrent()
                }
            }
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK") { adminRouter.pop() }
        } message: {
            Text(mode == .create ? "Signal created successfully." : "Signal updated successfully.")
        }
    }
}
