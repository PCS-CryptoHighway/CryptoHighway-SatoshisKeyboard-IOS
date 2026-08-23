//
//  NameColorSheet.swift
//  CryptoHighway
//
//  [52] — İSİM RENGİ (500 Gold, Reader kararı 2026-08-23).
//
//  🔴 PALET SUNUCUDAN GELİR, BURADA LİSTE YOK. Sunucu `NAME_COLOR_PALETTE`
//  anahtarlarını gönderir; bu ekran yalnız her anahtarı bir RDL rengine
//  çevirir. Serbest hex bilerek YOK — üç şeyi birden kırardı: RDL
//  tutarlılığı, okunabilirlik (koyu zeminde siyah isim) ve kötüye kullanım
//  (arka planla aynı rengi seçip GÖRÜNMEZ olmak).
//
//  Fiyat da sunucudan: istemci sabit yazsaydı iki yerde yaşar ve biri
//  değişince öteki yalan söylerdi.
//

import SwiftUI

struct NameColorSheet: View {
    @ObservedObject private var vm = CosmeticViewModel.shared
    @Environment(\.dismiss) private var dismiss

    /// Palet anahtarı → RDL rengi. Anahtar bilinmiyorsa çizilmez —
    /// uydurma bir renk göstermek, sunucunun söylemediği bir şeyi
    /// söylemek olurdu.
    private func renk(_ anahtar: String) -> Color? {
        switch anahtar {
        case "cyan":    return .brandCyan
        case "amber":   return .brandAmber
        case "crimson": return .colorError
        case "jade":    return .brandTunes400
        case "violet":  return Color(red: 0.60, green: 0.40, blue: 0.95)
        case "steel":   return .colorTextDark
        default:        return nil
        }
    }

    var body: some View {
        ZStack {
            Color.colorBackgroundDark.ignoresSafeArea()

            VStack(spacing: normalizeHeight(18)) {
                HStack {
                    Text(LocalizedStringKey("namecolor.title"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark)
                        .tracking(2.5)
                    Spacer()
                    // his:[YOK] — sheet kapatma; kapanış hareketi geri bildirimdir.
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                    }
                }
                .padding(.horizontal, normalizeWidth(18))
                .padding(.top, normalizeHeight(18))

                Text(LocalizedStringKey("namecolor.body"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(28))

                if let katalog = vm.catalog {
                    let secili = katalog.nameColor.current
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(12)), count: 3),
                              spacing: normalizeHeight(12)) {
                        ForEach(katalog.nameColor.palette, id: \.self) { anahtar in
                            if let c = renk(anahtar) {
                                Button {
                                    // Zaten seçili olana ödeme YAPTIRILMAZ —
                                    // sunucu da 409 döner; istemci o hatayı
                                    // beklemeden susar.
                                    guard anahtar != secili else { return }
                                    hapticFeedback()
                                    vm.buyNameColor(anahtar) { ok in
                                        if ok { dismiss() }
                                    }
                                } label: {
                                    VStack(spacing: normalizeHeight(6)) {
                                        Circle()
                                            .fill(c)
                                            .frame(width: normalize(34), height: normalize(34))
                                            .overlay(
                                                Circle().stroke(
                                                    anahtar == secili ? Color.brandAmber : .clear,
                                                    lineWidth: 2)
                                            )
                                        Text(verbatim: anahtar.uppercased())
                                            .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                                            .foregroundStyle(.colorTextDark.opacity(anahtar == secili ? 0.9 : 0.5))
                                            .tracking(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, normalizeHeight(10))
                                }
                                .buttonStyle(LFAPressStyle())
                                .disabled(vm.isPurchasing || anahtar == secili)
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(18))

                    HStack(spacing: normalizeWidth(6)) {
                        // Fiyat SUNUCUDAN — sabit yazılmaz.
                        Text(verbatim: "\(katalog.nameColor.priceGold)")
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandAmber)
                            .monospacedDigit()
                        Image("gold_icon")
                            .resizable()
                            .frame(width: normalize(14), height: normalize(14))
                        Text(LocalizedStringKey("namecolor.priceNote"))
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }
                } else if vm.isLoading {
                    ProgressView().tint(Color.brandAmber)
                }

                if let hata = vm.errorMessage {
                    Text(hata)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorError)
                        .padding(.horizontal, normalizeWidth(18))
                }

                Spacer(minLength: 0)
            }
        }
        .onAppear { vm.fetchIfStale() }
    }
}
