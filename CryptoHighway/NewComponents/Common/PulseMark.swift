//
//  PulseMark.swift
//  CryptoHighway
//
//  PULSE gorsel dili — RDL minimalist "toplanacak sey" isareti.
//  Ekonomi-guard disiplinleri:
//   • STATIK — repeatForever YOK; yalniz tek-atis varis olcegi (0.25s).
//   • Renk: claim-hazir (kazanilmis) = brandGold + statik glowShadow;
//     bilgi/katilim (kazanilmamis) = brandRed nokta, parilti yok
//     ("altin yalniz kazanilana" — TimeWindowLabel kanonu; amber pencere
//     diline dokunulmaz).
//   • Satis yuzeyine KONMAZ; sayi 9'da doyar (9pt mono mikro-etiket).
//

import SwiftUI

struct PulseMark: View {
    enum Kind {
        /// Kazanilmis, toplanmayi bekleyen sey — brandGold + statik glow.
        case claim
        /// Bilgi/katilim isareti (kazanilmamis) — brandRed, glow yok.
        case notice
    }

    /// 1 → nokta; 2+ → mono sayi cipi. 0 cagiran tarafta gizlenir.
    var count: Int = 1
    var kind: Kind = .claim

    @State private var arrived = false

    private var accent: Color { kind == .claim ? Color.brandGold : Color.brandRed }

    var body: some View {
        Group {
            if count > 1 {
                Text("\(min(count, 9))")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(kind == .claim ? Color.inkOnGold : Color.inkOnAccent)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Capsule().fill(accent))
                    .skTekSatir()
            } else {
                Circle()
                    .fill(accent)
                    .frame(width: normalize(6), height: normalize(6))
            }
        }
        // Claim-hazir statik glow (QuestStripView deseni; EffectsSettings gate).
        .shadow(
            color: (kind == .claim && EffectsSettings.glowOn) ? accent.glowShadow() : .clear,
            radius: kind == .claim ? normalize(3) : 0
        )
        // Tek-atis varis (SOON sweep emsali: onAppear + withAnimation).
        .scaleEffect(arrived ? 1.0 : 0.6)
        .opacity(arrived ? 1.0 : 0.0)
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { arrived = true }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
