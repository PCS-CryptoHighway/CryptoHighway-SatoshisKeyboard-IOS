//
//  TpSlPosition.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.11.2025.
//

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

struct TpSlPosition: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @Binding var selectedPosition: Position?
    @Binding var takeProfit: String
    @FocusState private var takeProfitFocused: Bool
    @Binding var stopLoss: String
    @FocusState private var stopLossFocused: Bool
    var cancelAction: () -> Void = {}
    var saveAction: () -> Void = {}

    /// Sunucunun gönderdiği geçerli aralık. Eski backend göndermez → nil →
    /// bant satırı gösterilmez, doğrulama yine sunucuda kalır.
    private var band: TpSlBand? { selectedPosition?.tpSlBand }

    // MARK: - İstemci tarafı ön-doğrulama
    //
    // İstemci yalnız TALEP eder; sunucu son otoritedir. Buradaki kontrol
    // sunucu doğrulamasının yerine geçmez, 400 almayı KURAL olmaktan çıkarıp
    // İSTİSNA hâline getirir.
    //
    // Kritik ayrım: BOŞ kutu ile PARSE EDİLEMEYEN kutu aynı şey DEĞİLDİR.
    // Boş = "bu seviyeyi kaldır" (meşru). Parse edilemeyen = yazım hatası;
    // gövdeye girmezse TAM DEĞİŞTİRME semantiği onu "kaldır" diye okur ve
    // oyuncunun mevcut stop'unu SESSİZCE SİLER. O yüzden Save engellenir.

    private enum FieldState {
        case empty
        case valid(String)
        case unparsable
        case outOfBand(String)
    }

    private func evaluate(_ text: String, isStopLoss: Bool) -> FieldState {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .empty }
        guard let payload = canonicalLevelPayload(from: trimmed),
              let value = canonicalLevelDecimal(from: trimmed)
        else { return .unparsable }

        // Bant YOKSA (eski backend) istemci sınır uydurmaz — sunucu karar verir.
        guard let band else { return .valid(payload) }

        if isStopLoss {
            guard band.slAvailable, let min = band.slMin, let max = band.slMax else {
                return .outOfBand("At this leverage there is no room for a stop.")
            }
            if value < min || value > max {
                return .outOfBand(
                    "Must be between \(canonicalLevelText(band.stopLossMin)) and \(canonicalLevelText(band.stopLossMax))."
                )
            }
        } else {
            if let min = band.tpMin, value < min {
                return .outOfBand("Must be above \(canonicalLevelText(band.takeProfitMin)).")
            }
            if let max = band.tpMax, value > max {
                return .outOfBand("Must be below \(canonicalLevelText(band.takeProfitMax)).")
            }
        }
        return .valid(payload)
    }

    private var tpState: FieldState { evaluate(takeProfit, isStopLoss: false) }
    private var slState: FieldState { evaluate(stopLoss, isStopLoss: true) }

    private func problem(_ state: FieldState, isStopLoss: Bool) -> String? {
        switch state {
        case .empty, .valid:
            return nil
        case .unparsable:
            return AppLocale.t("market.tpsl.hint")
        case .outOfBand(let message):
            return message
        }
    }

    private var canSave: Bool {
        if positionsVM.isAddingPosition { return false }
        for state in [tpState, slState] {
            if case .empty = state { continue }
            if case .valid = state { continue }
            return false
        }
        return true
    }

    private var stopLossDisabled: Bool {
        guard let band else { return false }
        return !band.slAvailable
    }

    // MARK: - Bant yardım satırı (üç durum)

    @ViewBuilder
    private func stopLossHint() -> some View {
        if let band {
            if !band.slAvailable {
                // 3) Bant boş — alan kilitli. (3 coin kapsamında pratikte
                // erişilemez; kapı yine de dürüstlük için duruyor.)
                hint(
                    String(format: AppLocale.t("tpsl.hint.noRoom"), roomText(band)),
                    warning: true
                )
            } else if band.isNarrow {
                // 2) Dar bant — mümkün ama tek tick atlayabilir.
                hint(
                    String(format: AppLocale.t("tpsl.hint.narrow"), canonicalLevelText(band.stopLossMin), canonicalLevelText(band.stopLossMax), roomText(band))
                )
            } else {
                // 1) Normal.
                hint(
                    "Between \(canonicalLevelText(band.stopLossMin)) and \(canonicalLevelText(band.stopLossMax)) · Liquidation: \(canonicalLevelText(band.liquidationPrice))"
                )
            }
        }
    }

    @ViewBuilder
    private func takeProfitHint() -> some View {
        if let band {
            if let max = band.takeProfitMax, !max.isEmpty {
                hint("Below \(canonicalLevelText(max))")
            } else {
                hint("Above \(canonicalLevelText(band.takeProfitMin))")
            }
        }
    }

    private func roomText(_ band: TpSlBand) -> String {
        let pct = band.stopLossRoomPct ?? 0
        // K6 (I-K6-9): işaretsiz oda yüzdesi, dilli — EN `0.25%` · TR `%0,25`.
        let govde = SKSayi.sayi(pct, hane: pct < 0.01 ? 4 : 2, dil: AppLocale.paraDili)
        return AppLocale.paraDili == .tr ? "%" + govde : govde + "%"
    }

    @ViewBuilder
    private func hint(_ text: String, warning: Bool = false) -> some View {
        Text(text)
            .font(.inter(normalize(9), weight: .regular))
            .foregroundStyle(warning ? Color.colorError : Color.rdlSolukIkincil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, normalizeHeight(4))
    }

    @ViewBuilder
    private func problemLine(_ text: String?) -> some View {
        if let text {
            Text(text)
                .font(.inter(normalize(9), weight: .medium))
                .foregroundStyle(.colorError)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, normalizeHeight(2))
        }
    }

    var body: some View {
        ZStack {
            Color.rdlGirdi
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Text(AppLocale.t("etiket.tpsl"))
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalizeHeight(24))

                HStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        Text(AppLocale.t("Take Profit"))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        CustomRoundedTextField(
                            value: $takeProfit,
                            placeholder: AppLocale.t("tpsl.price.placeholder"),
                            isFocused: $takeProfitFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            height: 32
                        )

                        takeProfitHint()
                        problemLine(problem(tpState, isStopLoss: false))
                    }

                    Spacer(minLength: normalizeWidth(40))

                    VStack(alignment: .leading) {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(AppLocale.t("Stop Loss"))
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextMutedDark)
                            // KAYNAK İZİ — SL bandı, likidasyon ipucu ve dar bant
                            // eşiği. Kod etiketin yanında; bant satırı sarılır.
                            SKIzKodu("EKZ5NPQ1")
                        }

                        CustomRoundedTextField(
                            value: $stopLoss,
                            placeholder: AppLocale.t("tpsl.price.placeholder"),
                            isFocused: $stopLossFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            width: 152,
                            height: 32
                        )
                        .disabled(stopLossDisabled)
                        .opacity(stopLossDisabled ? 0.4 : 1)

                        stopLossHint()
                        problemLine(problem(slState, isStopLoss: true))
                    }
                }
                .padding(.top, normalizeHeight(20))

                HStack {
                    // his:[YOK]
                    Button {
                        cancelAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.clear)

                            Text(AppLocale.t("Cancel"))
                                .font(.inter(normalize(16), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                    Spacer(minLength: normalizeWidth(40))

                    // A · SONUÇLU — ikizi `TpSlSheet` ile AYNI his ([[feedback_ikiz_ekran]]).
                    Button {
                        guard let position = selectedPosition else {
                            return
                        }
                        SFXManager.shared.playEnhanced(.action, haptic: .heavy)
                        // Yalnız GEÇERLİ metin gövdeye girer. `.unparsable`
                        // durumunda Save zaten kilitli — hatalı bir metin
                        // "alanı boşalt" gibi okunup stop'u SİLEMEZ.
                        var tpPayload: String? = nil
                        if case .valid(let v) = tpState { tpPayload = v }
                        var slPayload: String? = nil
                        if case .valid(let v) = slState { slPayload = v }

                        positionsVM.updateTpSl(
                            id: position.id,
                            takeProfitPrice: tpPayload,
                            stopLossPrice: slPayload
                        ) {
                            selectedPosition = nil
                            takeProfit = ""
                            stopLoss = ""
                            positionsVM.refreshPositions(
                                targetStatus: "OPEN",
                                forceRefresh: true
                            )
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorPrimary1)

                            Text(AppLocale.t("Save"))
                                .font(.inter(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    // Çift-submit kapısı — istek uçarken Save kilitli (rollback
                    // penceresi kapanır); server yine son otorite. Ayrıca
                    // geçersiz/bant dışı metin varken de kilitli.
                    .disabled(!canSave)
                    .opacity(canSave ? 1 : 0.5)

                }
                .padding(.top, normalizeHeight(32))

                // DOLUM DÜRÜSTLÜĞÜ — seviye bir EŞİKTİR, garanti değildir.
                // Slippage'ı gizleyen bir simülasyon gerçek piyasaya yanlış
                // hazırlar; bu ürünün varlık sebebine aykırıdır.
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("trade.tpsl.triggersNote"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    // KAYNAK İZİ — tetik, seviyeyi geçen tick'ten dolar.
                    SKIzKodu("EKY78QTP")
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, normalizeHeight(12))

                Text(
                    "When the market crosses your level, the position closes at the price of the tick that crossed it — which can be past your level, for better or worse."
                )
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(2))

                // Apple 3.1.5(a) — simüle ticaret işareti (TpSlSheet paritesi;
                // pozisyon TP/SL formunda sim işareti eksikti).
                Text(AppLocale.t("trade.tpsl.simNote"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(8))

                Spacer(minLength: normalizeHeight(12))
            }
            .padding(.horizontal, normalizeWidth(24))
            }
        }
        .onAppear(perform: {
            // Prefill HAM sunucu değerinden: yuvarlama yok, binlik ayırıcı yok,
            // locale bağımlılığı yok. `formattedPriceOrEmpty` bu alanlarda
            // KULLANILMAZ (precision kaybı + tr_TR parse kırılması).
            takeProfit = canonicalLevelText(selectedPosition?.takeProfitPrice)
            stopLoss = canonicalLevelText(selectedPosition?.stopLossPrice)
        })
        // Bant + dürüstlük satırları için yükseltilmiş detent.
        .presentationDetents([.height(normalizeHeight(392))])
        .presentationDragIndicator(.visible)
        // KAYNAK İZİ — sheet'in kendi balon katmanı (yalnız SK kabuğunda).
        .skIzAltSahnesi("tpsl")
    }
}
