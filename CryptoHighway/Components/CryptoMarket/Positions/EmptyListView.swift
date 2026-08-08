//
//  EmptyListView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct EmptyListView: View {
    var title: String
    var subtitle: String
    /// Dürüst "ulaşılamıyor" modu — network hatasında yalancı boş-durum yerine
    /// hata durumu (glyph kırmızı) + RE-READ retry. Additive default'lar mevcut
    /// call-site'ları aynen korur.
    var isError: Bool = false
    var retry: (() -> Void)? = nil
    /// Adım 6 (build 232) — YÖNLENDİREN BUTON: boş durum artık çıkmaz değil
    /// kapıdır (altın standart: glif → başlık → sebep → buton; Inventory
    /// "Open Laser Focus Again" emsali). Additive-opsiyonel: verilmezse tüm
    /// mevcut call-site'lar birebir aynı derlenir ve görünür.
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    // Ryu Etkisi — kuşanılan doktrin boş listede sessizce bekler (kanonik okuma
    // deseni). Semantik Info glyph'i worn accent'te yanar; alt-satırda kazanılmış
    // unvan + felsefe satırı. Kuşanılmamışsa nötr — sıfır ek iz. Statik metin/tint,
    // yeni efekt/animasyon/gate YOK (brandGold değil — kazanılmamış nötr yüzey).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        VStack {
            HStack {
                Image("Info")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(
                        isError
                            ? Color.colorError.opacity(0.9)
                            : (worn?.accent.opacity(0.9) ?? Color.colorTextDark)
                    )
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                Text(title)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }

            Text(subtitle)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))

            // RE-READ — dökme-tuş kenarı grameri (TerminalNumpad hairline dili).
            // Yalnız retry verilmişse çizilir; statik, tek atış.
            if let retry {
                Button {
                    hapticFeedback()
                    retry()
                } label: {
                    Text("RE-READ")
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(Color.brand)
                        .padding(.vertical, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(18))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(Color.brand.opacity(0.05))
                                .stroke(Color.brand.opacity(0.12), lineWidth: 0.5)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(14))
            }

            // Yönlendiren buton — Inventory altın-standart kapsülü birebir
            // (brandCyan kapsül + koyu mürekkep + LFAPressStyle).
            if let actionTitle, let action {
                Button {
                    hapticFeedback()
                    action()
                } label: {
                    Text(actionTitle)
                        .font(.inter(normalize(13), weight: .black))
                        .foregroundStyle(Color.colorBackgroundDark)
                        .padding(.horizontal, normalizeWidth(18))
                        .padding(.vertical, normalizeHeight(12))
                        .background(Capsule().fill(Color.brandCyan))
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(14))
            }

            // Boş an ustanın sesiyle dolar ("usta seni bekliyor"). Statik.
            if let worn {
                VStack(spacing: normalizeHeight(3)) {
                    Text(worn.title)
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(worn.accent.opacity(0.85))
                    Text(worn.doctrineLine)
                        .font(.inter(normalize(11), weight: .regular))
                        .italic()
                        .foregroundStyle(worn.accent.opacity(0.45))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        .padding(.vertical, normalizeHeight(40))
    }
}
