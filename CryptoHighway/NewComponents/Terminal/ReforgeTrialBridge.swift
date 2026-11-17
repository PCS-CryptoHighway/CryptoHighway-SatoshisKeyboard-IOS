//
//  ReforgeTrialBridge.swift
//  CryptoHighway
//
//  REFORGE TRIAL — trial-sonrası SAHİPLİK YOLU köprüsü.
//  Kanonik emsal: ItemDropPopup "OWNED · TRADE AT TERMINAL" — buton yok,
//  baskı yok, tek satır bilgi (9pt mono, %35 opacity). Kayıp-korkusu dili
//  YASAK; sahiplik dili: tadılan güç KAZANILABİLİR, yolu forge.
//  pathOpen server hesabı: completed && bestKeyboardLevel < tierLevel —
//  kullanıcı tier'ı gerçekten kazandığında satır kendiliğinden söner.
//  LEAF: CryptoView gövdesi trial VM observe ETMEZ; yalnız bu satır eder.
//

import SwiftUI

struct ReforgeTrialBridgeLine: View {
    @ObservedObject private var trialVM = ReforgeTrialViewModel.shared

    var body: some View {
        if let s = trialVM.status, s.available, s.pathOpen {
            // X416 (aynı tür: Pro panelinin fısıltı satırı, `MarketProvenanceLine` kardeşi): tek başına `minimumScaleFactor(0.7)`
            // AX1'de sığmayınca «…» ile keserdi. Şerit merdiveni (`SKSigmaMerdiveni`); tabanda da sığmazsa satır TAM sarar.
            SKSigmaMerdiveni {
                fisilti(bolunmez: false).lineLimit(1)
            } tasarsa: {
                // 41. denetim Ş1: sarılan satırda « · » satır başında kalmaz (U+00A0, emsal X415).
                fisilti(bolunmez: true).fixedSize(horizontal: false, vertical: true)
            }
                // X60: Pro panelinin fısıltı satırları SOLA hizalı (MarketProvenanceLine ile aynı) — ortalı kısa/uzun satırlar dengesiz kırılıyordu.
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(8))
                .allowsHitTesting(false)
        }
    }

    private func fisilti(bolunmez: Bool) -> some View {
        let soz = AppLocale.t("trial.complete.forgePath")
        return Text(bolunmez ? soz.replacingOccurrences(of: " · ", with: TallySeridi.basamakAyraci) : soz)
            .foregroundStyle(Color.rdlSolukIkincil)
            .rdlYazi(.mantra)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
