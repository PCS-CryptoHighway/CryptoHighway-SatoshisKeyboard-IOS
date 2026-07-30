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
            Text("TRIAL COMPLETE · THE FORGE PATH: REFINE MASTER → KEYBOARD")
                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.35))
                .tracking(2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(8))
                .allowsHitTesting(false)
        }
    }
}
