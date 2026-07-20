//
//  BrandChip.swift
//  CryptoHighway
//
//  RDL mikro-çip TEK reçetesi (dalga 3 eliminasyonunun komponent hali):
//  fill accent.opacity(0.12) + strokeBorder accent.opacity(0.4) 0.5pt.
//  Codebase'de üç ayrı çip reçetesi gezmişti — değerler dalga 3'te
//  normalize edildi; yeni çipler BU komponenti kullanır, mevcutlar
//  fırsat buldukça geçirilir.
//
//  RDL KURALI: kart/modal başına en fazla 2 çip (süs envanteri şişmesin);
//  mikro-etiket tipografisi = mono (gövde Inter'de kalır); brandGold çip
//  YALNIZ kazanılmış şeyler için (dolu-gold unvan kapsülü ayrı kalıptır,
//  bu komponent değil).
//

import SwiftUI

struct BrandChip<Content: View>: View {
    enum Size {
        case small      // satır-içi rozet (9pt bağlamı)
        case regular    // footer pill (10-11pt bağlamı)
    }

    let accent: Color
    var size: Size = .small
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, normalizeWidth(size == .small ? 6 : 10))
            .padding(.vertical, normalizeHeight(size == .small ? 2 : 5))
            .background(
                Capsule()
                    .fill(accent.opacity(0.12))
                    .overlay(
                        Capsule()
                            .strokeBorder(accent.opacity(0.4), lineWidth: 0.5)
                    )
            )
    }
}

extension BrandChip where Content == Text {
    /// Standart metin çipi — mono/black/tracking reçetesi gömülü.
    init(_ text: String, accent: Color, size: Size = .small) {
        self.accent = accent
        self.size = size
        self.content = {
            Text(text)
                .font(.system(
                    size: normalize(size == .small ? 9 : 10),
                    weight: .black,
                    design: .monospaced
                ))
                .foregroundStyle(accent)
                .tracking(0.8)
        }
    }
}

extension View {
    /// RDL çip arka planı — fill accent 0.12 + strokeBorder accent 0.4 0.5pt.
    /// BrandChip komponentinin kullanılamadığı çip-benzeri yüzeyler için
    /// (çip-spesifik padding/içerik korunur — dinamik countdown, ikon+metin,
    /// bonus etiket vb.); yalnız reçete DEĞERLERİ tek kaynağa iner. Görsel
    /// çıktı birebir aynı, elle tekrarlanan Capsule().fill(0.12)+stroke(0.4)
    /// blokları tekilleşir.
    func brandChipBackground(accent: Color) -> some View {
        background(
            Capsule()
                .fill(accent.opacity(0.12))
                .overlay(Capsule().strokeBorder(accent.opacity(0.4), lineWidth: 0.5))
        )
    }
}
