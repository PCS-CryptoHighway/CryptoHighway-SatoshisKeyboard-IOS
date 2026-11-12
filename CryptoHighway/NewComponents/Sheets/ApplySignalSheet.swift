// 🔴 UYGULAMA İÇİ DİL SEÇİMİ BU EKRANA ULAŞMIYORDU (2026-09-13).
//
// `AppLocale.t` seçilen dile göre AYRI bundle açar; `Text("literal")` ise
// `Bundle.main` üzerinden CİHAZIN dilini okur. Telefonu İngilizce, oyunu
// Türkçe seçmiş oyuncu burada yarım Türkçe görüyordu — ve çeviriler tabloda
// ZATEN VARDI. Eksik olan çeviri değil, ona giden YOLDU.
//
// ⚠ Anahtarlar DEĞİŞMEDİ (cümle-anahtar borcu C4'ün konusu, ayrı kalem);
//   yalnız çözümleme `AppLocale.t`ye alındı.
import SwiftUI

struct ApplySignalSheet: View {
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var userVM: UserViewModel

    /// OYUNCU DAĞITIMI (2026-09-10): kaydırıcıların son hâli (sembol → yüzde) sunucuya
    /// gitmek üzere yüzeyden çıkar. Eskiden `() -> Void` idi ve yüzdeler burada ölüyordu.
    let onExecute: ([String: Double]) -> Void
    let onCancel: () -> Void

    @State private var allocations: [String: Double] = [:]

    private var assets: [SignalData.SignalAsset] {
        signalVM.signalData?.assets ?? []
    }

    private var totalAllocation: Double {
        allocations.values.reduce(0, +)
    }

    /// Sunucuya giden dağıtım: her varlık için kaydırılan değer, kaydırılmamışsa sinyal
    /// varsayılanı. (Sunucu anılmayan sembolü %0 sayar; varsayılanı SİLMEMEK için tamamlanır.)
    private var dagitim: [String: Double] {
        var d: [String: Double] = [:]
        for asset in assets {
            d[asset.symbol] = allocations[asset.symbol] ?? asset.percentage
        }
        return d
    }

    private var isValid: Bool {
        abs(totalAllocation - 100.0) < 0.01 && !assets.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            Text(AppLocale.t("Review Signal"))
                .font(.inter(normalize(24), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(24))

            Text(AppLocale.t("Adjust allocations. Total must equal 100%."))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
                .padding(.top, normalizeHeight(8))

            // Total allocation indicator
            HStack {
                Text(AppLocale.t("Total:"))
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                Spacer()
                Text(verbatim: SKSayi.bps(Double(Int(totalAllocation)) * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN 100% · TR %100
                    .font(.inter(normalize(16), weight: .black))
                    .foregroundStyle(isValid ? Color.rdlVurgu : Color.rdlZararCH)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(20))

            // Asset allocation list
            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(12)) {
                    ForEach(assets) { asset in
                        AssetAllocationRow(
                            symbol: asset.symbol,
                            defaultPercentage: asset.percentage,
                            allocation: Binding(
                                get: { allocations[asset.symbol] ?? asset.percentage },
                                set: { allocations[asset.symbol] = $0 }
                            )
                        )
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .padding(.top, normalizeHeight(16))

            // Signal info
            HStack {
                let mtpi = signalVM.signalData?.mtpiValue ?? 0
                let ltpi = signalVM.signalData?.ltpiValue ?? 0

                ForEach([
                    ("MTPI", mtpi),
                    ("LTPI", ltpi),
                ], id: \.0) { label, value in
                    VStack(spacing: normalizeHeight(4)) {
                        Text(label)
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                        Text(String(format: "%.2f", value))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(
                                value > 0 ? Color.rdlVurgu : value < 0 ? Color.brandRed : Color.rdlMetin
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlMetin.opacity(0.05))
                    )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))

            Spacer()

            // Apple 3.1.5(a) — simüle ticaret işareti (signal execute pozisyon açar).
            Text(AppLocale.t("sim.notice.positions"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
                .padding(.bottom, normalizeHeight(8))

            // Action buttons
            VStack(spacing: normalizeHeight(8)) {
                if signalVM.isExecuteLoading {
                    ProgressView()
                        .tint(Color.rdlVurgu)
                        .scaleEffect(1.2)
                        .padding(.vertical, normalizeHeight(12))
                } else {
                    // Confirm & Execute
                    CustomButton(
                        title: isValid ? AppLocale.t("signal.apply.confirm") : AppLocale.t("signal.apply.mustTotal", SKSayi.bps(10_000, dil: AppLocale.paraDili)),   // TR "Toplam %100 olmalı"
                        bgColor: Color.rdlVurgu,
                        textColor: .rdlVurguUstu,   // M1-E K7: vurgu dolgusunun mürekkebi
                        cornerRadius: 12
                    ) {
                        guard isValid else { return }
                        onExecute(dagitim)
                    }
                    .disabled(!isValid)
                    .padding(.horizontal, normalizeWidth(16))

                    // Reset to default
                    Button {
                        SFXManager.shared.haptic(.selectionChange)
                        resetAllocations()
                    } label: {
                        Text(AppLocale.t("Reset to Signal Default"))
                            .font(.inter(normalize(12), weight: .semibold))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }

                // Cancel
                // his:[YOK] — iptal; sheet kapanır ve kapanışın kendisi geri bildirimdir.
                Button {
                    onCancel()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Text(AppLocale.t("Cancel"))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
            .padding(.bottom, normalizeHeight(24))
        }
        .background { DoctrineAtmosphere() }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear {
            resetAllocations()
        }
    }

    private func resetAllocations() {
        allocations = [:]
        for asset in assets {
            allocations[asset.symbol] = asset.percentage
        }
    }
}

// MARK: - Asset Allocation Row

private struct AssetAllocationRow: View {
    let symbol: String
    let defaultPercentage: Double
    @Binding var allocation: Double

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack {
                // Coin icon + name
                HStack(spacing: normalizeWidth(8)) {
                    CoinIcon(symbol: symbol, size: 28)
                    Text(symbol.buyukHarf(.kod))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }

                Spacer()

                // Percentage display
                Text(verbatim: SKSayi.bps(Double(Int(allocation)) * 100, dil: AppLocale.paraDili, hane: 0...0))
                    .font(.inter(normalize(16), weight: .black))
                    .foregroundStyle(Color.rdlVurgu)
                    .frame(width: normalizeWidth(50), alignment: .trailing)
            }

            // Slider
            Slider(
                value: $allocation,
                in: 0...100,
                step: 1
            )
            .tint(Color.rdlVurgu)

            // Default indicator
            if Int(allocation) != Int(defaultPercentage) {
                HStack {
                    Text(String(format: AppLocale.t("signal.streakDefault"), Int(defaultPercentage)))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    Spacer()
                    Button {
                        SFXManager.shared.haptic(.selectionChange)
                        allocation = defaultPercentage
                    } label: {
                        Text(AppLocale.t("Reset"))
                            .font(.inter(normalize(10), weight: .bold))
                            .foregroundStyle(Color.rdlVurgu.opacity(0.6))
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }
            }
        }
        .padding(normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlMetin.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

// MARK: - Coin Icon Helper

private struct CoinIcon: View {
    let symbol: String
    let size: CGFloat

    var body: some View {
        AsyncImage(
            url: CoinIconService.url(for: symbol.lowercased())
        ) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Circle()
                .fill(Color.rdlMetin.opacity(0.1))
                .overlay(
                    Text(String(symbol.prefix(1)).buyukHarf(.kod))
                        .font(.inter(normalize(size * 0.5), weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                )
        }
        .frame(width: normalizeWidth(size), height: normalizeWidth(size))
        .clipShape(Circle())
    }
}

#Preview {
    Color.rdlDerinlik.ignoresSafeArea()   // M1-E: derinlik rolü
        .sheet(isPresented: .constant(true)) {
            ApplySignalSheet(onExecute: { _ in }, onCancel: {})
                .environmentObject(SignalViewModel())
                .environmentObject(UserViewModel())
        }
}
