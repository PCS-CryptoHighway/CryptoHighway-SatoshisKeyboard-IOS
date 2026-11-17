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
//   • Satis yuzeyine KONMAZ; sayi 9'da doyar, «9+» (9pt mono mikro-etiket; X261 `RozetSayisi`).
//

import SwiftUI

/// Rozet sayısının tavanı (X261, TF 2017 elle deneme: zil «62», çekmecenin BİLDİRİMLER satırı «9» — ikisi AYNI sayıyı
/// okuyordu, işaret 9'da «+» olmadan doyduğu için 62'ye «9» diyordu: uydurma sayı). Tavanı aşan sayı «9+» / «99+»
/// yazılır; tavan rozetin boyuna bağlı kalır (mikro işaret 9, zil / DM 99). Bütün sayaç rozetleri bu tek yoldan.
enum RozetSayisi {
    /// X300 · B62 (TF 2017 son doğrulama: zil «59», çekmecenin BİLDİRİMLER satırı «9+» — aynı sayı iki metin): okunmamış
    /// bildirim sayısını taşıyan HER rozet (zil · çekmece işareti · Classic avatar / profil satırı) bu tavanla yazar.
    static let bildirimTavani = 9
    static func metin(_ n: Int, tavan: Int) -> String { n > tavan ? "\(tavan)+" : "\(n)" }
}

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
                // X412: zil rozetiyle aynı tür — işaret glifin OVERLAY'inde, overlay glif enini önerir; kapsül
                // «9+»yı kesmesin diye kendi doğal eninde çizilir (`.fixedSize()`).
                Text(verbatim: RozetSayisi.metin(count, tavan: RozetSayisi.bildirimTavani))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .fixedSize()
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
