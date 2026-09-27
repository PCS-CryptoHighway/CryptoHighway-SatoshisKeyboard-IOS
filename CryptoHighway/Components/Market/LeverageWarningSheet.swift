//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (LeverageWarningSheet, 2026-09-08 · PK-surec-15 turu) — bu sheet
//  yalnız `Market.swift`ten ve kendi `#Preview`ından doğuyor. `Market.swift`
//  2026-08-14'te ÖLÜ ilan edildi (üretimde sıfır çağrı, rota yok), yani
//  `LeverageWarningSheet` bugüne kadar **ölü bir ebeveyn sayesinde CANLI sayılıyordu**.
//
//  🔴 KUSUR NÖBETTEYDİ, KODDA DEĞİL: `muhur_envanter_guard` "bir dış dosyada
//  geçiyorsa CANLI" diyordu ve o dış dosyanın kendisinin ölü olup olmadığına
//  bakmıyordu. Canlılık GEÇİŞLİ DEĞİLDİR ([[feedback_var_olmak_anlamli_degil]]).
//  Aynı turda `#Preview` de kullanım sayılmaz oldu — önizleme derleyiciye
//  görünür, OYUNCUYA görünmez; zaten `Market.swift`i ölü ilan eden ÖLÇÜT
//  buydu (PK-surec-15: *"yalnız kendi #Preview'larından doğuyor"*).
//
//  SİLİNMEDİ: Market ekranı bir gün rota kazanırsa bu sheet'ler onunla
//  birlikte döner. DİRİLME ŞARTI: `MainFlowRouter`a `case market` rotası
//  eklenmesi — o gün bu mühür kaldırılır ve yüzey kendi dil/uyum nöbetlerine
//  girer.
//
//
//  LeverageWarningSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.01.2026.
//

import SwiftUI

struct LeverageWarningSheet: View {
    var onDismiss: () -> Void = {}
    @State private var dontShowFor30Days: Bool = false

    var body: some View {
        ZStack {
            Color.colorBackgroundDark.ignoresSafeArea()

            VStack(alignment: .leading, spacing: normalizeHeight(24)) {

                Text("market.leverageWarning.title")
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(16))

                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    warningRow(
                        text:
                            "You are acting outside the analysis on the Streak page"
                    )
                    warningRow(
                        text:
                            "This is a game on live market data with virtual money"
                    )
                    warningRow(
                        text: AppLocale.t("market.leverage.simulatedStats")
                    )
                }
                .padding(.horizontal, normalizeWidth(8))

                Spacer().frame(height: normalizeHeight(10))

                Button(action: {
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                        dontShowFor30Days.toggle()
                    }
                }) {
                    HStack(spacing: normalizeWidth(12)) {
                        // Checkbox Box
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(
                                    dontShowFor30Days
                                        ? Color.clear : Color.colorPrimary1,
                                    lineWidth: 2
                                )
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(
                                            dontShowFor30Days
                                                ? Color.colorPrimary1
                                                : Color.clear
                                        )
                                )
                                .frame(width: 24, height: 24)

                            if dontShowFor30Days {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }

                        // Label
                        Text("Don't show again for 30 days")
                            .font(.inter(normalize(14), weight: .medium))
                            .foregroundStyle(Color.colorTextMutedDark)
                    }
                }
                .buttonStyle(LFAPressStyle())

                Button(action: {
                    handleConfirm()
                }) {
                    Text("Okay")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: normalizeHeight(50))
                        .background(Color.colorPrimary1)
                        .cornerRadius(12)
                }
                .padding(.top, normalizeHeight(16))
            }
            .padding(normalizeWidth(24))
        }
        .presentationDetents([.height(normalizeHeight(400))])
        .presentationCornerRadius(normalize(24))
        .presentationDragIndicator(.visible)
    }

    private func warningRow(text: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            Text("•")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.colorTextMutedDark2)

            Text(text)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.colorTextMutedDark2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func handleConfirm() {
        if dontShowFor30Days {
            // Şu anki zamanı kaydet
            UserDefaults.standard.set(
                Date().timeIntervalSince1970,
                forKey: "LeverageWarningLastShown"
            )
        }
        onDismiss()
    }
}

#Preview {
    LeverageWarningSheet()
}
