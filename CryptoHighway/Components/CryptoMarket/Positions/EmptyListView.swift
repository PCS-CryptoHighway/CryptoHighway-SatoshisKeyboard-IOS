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
                            ? Color.rdlZararCH.opacity(0.9)
                            : (worn?.accent.opacity(0.9) ?? Color.rdlMetin)
                    )
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                // X276: boş hâl yazısı rolden (kardeş `SKYuzeyDurumu`); Signal «Henüz sinyal yok» bu bileşenden.
                Text(title)
                    .rdlYazi(.kartBasligi)
                    .foregroundStyle(Color.rdlMetin)
            }

            Text(subtitle)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))

            // RE-READ — dökme-tuş kenarı grameri (TerminalNumpad hairline dili).
            // Yalnız retry verilmişse çizilir; statik, tek atış.
            if let retry {
                Button {
                    hapticFeedback()
                    retry()
                } label: {
                    // X60 · ikincil eylem rolü (`rdlTus(.ikincil)`): elle çizilmiş 8 köşe
                    // + 30 pt kutu, birincil kapsülün yanında üçüncü bir tuş dili yapıyordu.
                    Text("RE-READ")
                        .rdlTus(.ikincil)
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(12))
            }

            // Yönlendiren buton — Inventory altın-standart kapsülü birebir
            // (brandCyan kapsül + koyu mürekkep + LFAPressStyle).
            if let actionTitle, let action {
                Button {
                    hapticFeedback()
                    action()
                } label: {
                    // X60 · birincil eylem rolü (`rdlTus(.birincil)`) — kapsül, vurgu dolgu,
                    // `.eylem` yazı rolü, 44 pt. Elle çizilmiş kopya (Inter 13 black) rol
                    // dışıydı; aynı ekrandaki öteki tuşlarla punto/ağırlık uyuşmuyordu.
                    Text(actionTitle)
                        .skTekSatir()
                        .rdlTus(.birincil)
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(12))
            }

            // Boş an ustanın sesiyle dolar ("usta seni bekliyor"). Statik.
            if let worn {
                VStack(spacing: normalizeHeight(2)) {
                    Text(worn.title)
                        .rdlYazi(.satir)
                        .foregroundStyle(worn.accent.opacity(0.85))
                    Text(worn.doctrineLine)
                        .rdlYazi(.mantra)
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
