//
//  UnderlineSegmentedPicker.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct UnderlineSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = Color.rdlAmberCH

    // X416 · 41. denetim Ş2 (KARAR ✗1 = B, Onay 292 k5 «sığmazsa alt alta»): AX1'de etiket dar eşit hücrede SÖZCÜK
    // ORTASINDAN kırılıyordu («Pozisyo/nlar», `son-tarama-bb93d7ef` Piyasa). Etiketler tek satır; üçü ORTAK oranla şerit
    // merdiveninde küçülür (`SKSigmaMerdiveni` 1 · 0,92 · 0,84 · 0,76); eşit hücre kararı EN GENİŞ etiketle verilir
    // (`SKEsitIkiliDuzen`, X369 emsali — çıplak `HStack` ideali toplamı ölçer, dar hücrede yine keserdi). Tabanda da
    // sığmazsa sekmeler ALT ALTA (emsal X417 `DoctrineSegmentedControl`). L'de ölçek 1, eşit hücre → bugünkü yerleşim.
    var body: some View {
        SKSigmaMerdiveni {
            SKEsitIkiliDuzen(aralik: 0) { sekmeler }
        } tasarsa: {
            VStack(spacing: 0) { sekmeler }
        }
    }

    private var sekmeler: some View {
        ForEach(items.indices, id: \.self) { i in
            Button {
                // His: seçim değişimi. Bu dosyadaki ALTI picker'ın
                // İKİSİ (`FilterChipsView`, `StrokeImageTextPicker`)
                // zaten `hapticFeedback()` taşıyordu; dördü sessizdi —
                // aynı işi yapan bileşenler farklı davranıyordu
                // ([[feedback-ikiz-ekran]]). Emsalin deseni AYNEN.
                hapticFeedback()
                selection = i
            } label: {
                ZStack(alignment: .bottom) {
                    UnderlineSekmeEtiketi(anahtar: items[i])
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(6))

                    if selection == i {
                        Rectangle()
                            .fill(color)
                            .frame(height: normalizeHeight(2))
                    }
                }
            }
        }
    }
}

/// X416 — sekme etiketi: punto şerit ölçeğini (`skYaziOlcegi`) okur (ortak oran merdivenden gelir), TEK satır; kendi
/// `minimumScaleFactor`ı YOK (Onay 294 1.d «tek tek küçültme yok»).
private struct UnderlineSekmeEtiketi: View {
    let anahtar: String
    @Environment(\.skYaziOlcegi) private var olcek

    var body: some View {
        Text(LocalizedStringKey(anahtar))
            .font(.inter(normalize(12) * olcek, weight: .medium))
            .foregroundStyle(Color.rdlMetin)
            .lineLimit(1)
    }
}

struct UnderlineSegmentedImagePicker: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = Color.rdlKazancCH
    var width: CGFloat?
    private var iconSize: CGFloat { normalizeWidth(16) }
    private var underlineW: CGFloat { normalizeWidth(width ?? 16) }

    var body: some View {
        HStack(spacing: normalizeWidth(64)) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.none)) { selection = i }
                } label: {
                    Image(items[i])
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: iconSize, height: iconSize)
                        .padding(.bottom, normalizeHeight(8))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(color)
                                .frame(
                                    width: underlineW,
                                    height: normalizeHeight(1)
                                )
                                .opacity(selection == i ? 1 : 0)
                                .animation(nil, value: selection)
                        }
                        .frame(
                            width: max(iconSize, underlineW),
                            height: iconSize,
                            alignment: .bottom
                        )
                }
            }
        }
        .animation(nil, value: selection)
    }
}

struct UnderlineSegmentedPickerWithoutFrame: View {
    @Binding var selection: Int
    let items: [String]
    var color: Color = Color.rdlAmberCH

    var body: some View {
        HStack(spacing: normalizeWidth(16)) {  // ihtiyaca göre spacing
            ForEach(items.indices, id: \.self) { i in
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.none)) { selection = i }
                } label: {
                    Text(LocalizedStringKey(items[i]))
                        .font(
                            .inter(
                                normalize(16),
                                weight: selection == i ? .bold : .regular
                            )
                        )
                        .foregroundStyle(
                            selection == i
                                ? Color.rdlMetin : Color.rdlSolukAcik
                        )
                        .padding(.horizontal, normalizeWidth(8))
                        .padding(.vertical, normalizeHeight(6))
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(color)
                                .frame(height: normalizeHeight(2))
                                .opacity(selection == i ? 1 : 0)
                                .animation(nil, value: selection)
                        }
                }
            }
        }
        // İstersen tüm alanı kaplasın ama içerik solda kalsın:
        // .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ScrollableUnderlinePicker: View {
    // MARK: - Properties

    @Binding var selection: Int
    let items: [String]

    // Dışarıdan ayarlanabilir özellikler
    var spacing: CGFloat = normalizeWidth(16)
    var color: Color = Color.rdlAmberCH  // Örnek renk

    // Animasyon için gerekli namespace
    @Namespace private var underlineNamespace

    // MARK: - Body

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(items.indices, id: \.self) { index in
                    Button {
                        hapticFeedback()
                        withAnimation(
                            .spring(response: 0.3, dampingFraction: 0.7)
                        ) {
                            selection = index
                        }
                    } label: {
                        VStack(spacing: normalizeWidth(6)) {
                            Text(LocalizedStringKey(items[index]))
                                .font(
                                    .inter(
                                        normalize(16),
                                        weight: selection == index
                                            ? .bold : .medium
                                    )
                                )
                                .foregroundStyle(Color.rdlMetin)

                            // Alt Çizgi
                            if selection == index {
                                Rectangle()
                                    .fill(color)
                                    .frame(height: normalizeHeight(1))
                                    .matchedGeometryEffect(
                                        id: "underline",
                                        in: underlineNamespace
                                    )
                            } else {
                                // Seçili olmayan elemanların altında görünmez bir boşluk bırakarak
                                // zıplama yapmasını engelliyoruz.
                                Rectangle()
                                    .fill(Color.clear)
                                    .frame(height: normalizeHeight(1))
                            }
                        }
                    }
                    .buttonStyle(LFAPressStyle())
                }
            }
            .padding(.leading, normalizeWidth(16))
        }
        .frame(height: normalizeHeight(25))
        .frame(maxWidth: .infinity)
    }
}

struct FilterChipsView: View {
    @Binding var selection: Int
    let items: [String]

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    hapticFeedback()
                    withAnimation {
                        selection = i
                    }
                } label: {
                    Text(items[i])
                        .font(.inter(normalize(13), weight: .medium))
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(8))
                        .foregroundStyle(
                            selection == i
                                ? Color.rdlZemin : Color.rdlMetin
                        )
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .foregroundStyle(
                                    selection == i
                                        ? Color.rdlVurgu
                                        : Color.rdlMetin.opacity(0.05)
                                )
                        )
                }

            }
        }
    }
}

struct StrokeImageTextPicker: View {
    @Binding var selection: Int
    let items: [(icon: String, title: String)]
    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                Button {
                    hapticFeedback()
                    withAnimation {
                        selection = index
                    }
                } label: {
                    HStack {
                        if !item.icon.isEmpty {
                            Image(item.icon)
                                .resizable()
                                .renderingMode(.template)
                                .frame(
                                    width: normalizeWidth(12),
                                    height: normalizeWidth(12)
                                )
                                .foregroundStyle(
                                    selection == index
                                        ? Color.rdlVurgu
                                        : Color.rdlMetin.opacity(0.6)
                                )
                        }

                        Text(item.title)
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(
                                selection == index
                                    ? Color.rdlVurgu
                                    : Color.rdlMetin.opacity(0.6)
                            )
                    }
                    .padding(.vertical, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(24))
                            .foregroundStyle(Color.rdlMetin.opacity(0.05))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(24))
                            .stroke(
                                selection == index
                                    ? Color.rdlVurgu.opacity(0.2)
                                    : Color.clear,
                                lineWidth: 0.5
                            )
                    )
                }
            }
        }
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        StrokeImageTextPicker(
            selection: .constant(1),
            items: [("flash", "Swap"), ("notification", "Limit")]
        )
    }
}
