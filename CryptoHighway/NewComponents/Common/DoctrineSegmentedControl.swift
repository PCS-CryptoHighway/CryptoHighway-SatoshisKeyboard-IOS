//
//  DoctrineSegmentedControl.swift
//  CryptoHighway
//
//  AAA "Ryu etkisi" segmented control — tüm Pro/Terminal içi sekme seçicilerinin
//  ortak premium dili. Cam container + hairline doktrin-accent kenarlık, kayan
//  (matchedGeometry) accent-glow'lu seçili pill, opsiyonel per-tab ikon, spring
//  geçiş. Seçili eleman KUŞANILAN DOKTRİNİN rengine bürünür (tetsu turuncu /
//  tempest cyan / bushido altın; kuşanmamışsa brand teal) — doktrin değişince
//  kontrol de dönüşür. Content-width; sol-hizalamak için çağıran tarafta Spacer.
//

import SwiftUI

struct DoctrineSegmentedControl: View {
    struct Item: Identifiable {
        let title: String
        let icon: String?
        var id: String { title }
        init(_ title: String, icon: String? = nil) {
            self.title = title
            self.icon = icon
        }
    }

    let items: [Item]
    @Binding var selection: String
    var onSelect: (String) -> Void = { _ in }

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @Namespace private var pillNS

    // Kuşanılan doktrinin accent'i — kontrolün "Ryu" dönüşümü. Yoksa brand teal.
    private var accent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? .brand
    }

    var body: some View {
        HStack(spacing: normalizeWidth(2)) {
            ForEach(items) { item in
                let isSelected = selection == item.title
                Button {
                    hapticFeedback()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                        selection = item.title
                    }
                    onSelect(item.title)
                } label: {
                    HStack(spacing: normalizeWidth(5)) {
                        if let icon = item.icon {
                            Image(systemName: icon)
                                .font(.system(size: normalize(10.5), weight: .semibold))
                        }
                        // Görsel tur 2 — String parametreli Text lokalize ETMEZ:
                        // sekmeler EN kalırken altındaki boş-durum TR konuşuyordu.
                        // Gösterim NSLocalizedString'ten geçer; seçim DEĞERİ ham
                        // title kalır (switch case'leri "Positions"/"Open Orders"/
                        // "History" ile eşleşmeye devam eder). Anahtar yoksa
                        // fallback = aynı string (CoinDetailView sekmeleri güvende).
                        Text(NSLocalizedString(item.title, comment: ""))
                            .font(.inter(normalize(12), weight: isSelected ? .bold : .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? accent : Color.colorTextDark.opacity(0.5))
                    .padding(.vertical, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(12))
                    .background {
                        if isSelected {
                            ZStack {
                                RoundedRectangle(cornerRadius: normalize(10), style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [accent.opacity(0.26), accent.opacity(0.11)],
                                            startPoint: .top, endPoint: .bottom
                                        )
                                    )
                                RoundedRectangle(cornerRadius: normalize(10), style: .continuous)
                                    .strokeBorder(accent.opacity(0.55), lineWidth: 1)
                            }
                            .shadow(color: accent.opacity(0.30), radius: normalize(6), y: 0)
                            .matchedGeometryEffect(id: "selectedPill", in: pillNS)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(normalizeWidth(3))
        .background(
            RoundedRectangle(cornerRadius: normalize(13), style: .continuous)
                .fill(Color.colorBlack.opacity(0.30))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(13), style: .continuous)
                        .strokeBorder(accent.opacity(0.16), lineWidth: 1)
                )
        )
    }
}
