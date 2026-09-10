//
//  HalkaBar.swift
//  CryptoHighway
//
//  MÜHÜR 2026-08-30 — MATRUŞKANIN ÜST BARI.
//  Kaynak: anatomi-tuvali/LFAOdasi.dc.html · Terminal.dc.html · CryptoMarket.dc.html
//
//  Tuval her odanın tepesine AYNI iskeleti çiziyor:
//      ◂ <bir üst halka>      <segmentler>      <bir alt halka> ▸
//  ODA      → ◂ EV        · MINI/CLASSIC/LASER · TERMINAL ▸
//  TERMİNAL → ◂ ODA       · CARAVAN/SIGNAL/ITEM · (aşağı kapı ALTTA: CRYPTOMARKET)
//  MARKET   → ◂ TERMINAL  · pair                · PRO ▸
//
//  NİYE ODALARIN İÇİNE DEĞİL DE ÜSTÜNE: odaların kendi gövdeleri (LFAPlayView,
//  NewTerminalView, CryptoView) canlı oyunun malı ve dokunulmadan kalıyor.
//  Matruşka onların ÜSTÜNE takılan ince bir şerit; oda içeriği bit-for-bit aynı.
//  Böylece anatomi denenirken oyunun kendisi risk altına girmez.
//

import SwiftUI

struct HalkaBar: View {
    /// Bir üst halkanın adı (geri hedefi). nil → geri yok.
    let ustHalka: String?
    /// Bir alt halkanın adı (ileri kapısı). nil → ileri yok.
    let altHalka: String?
    /// Ortadaki başlık.
    let baslik: String

    let onGeri: () -> Void
    let onIleri: () -> Void

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            if let ust = ustHalka {
                Button {
                    SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
                    onGeri()
                } label: {
                    HStack(spacing: normalizeWidth(4)) {
                        Image(systemName: "chevron.left")
                            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                        Text(verbatim: ust)
                            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                            .kerning(1.2)
                    }
                    .foregroundStyle(Color.colorTextDark.opacity(0.75))
                    .contentShape(Rectangle())
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityIdentifier("halka.geri")
            }

            Spacer(minLength: 0)

            Text(verbatim: baslik)
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                .kerning(2.0)
                .foregroundStyle(accent)

            Spacer(minLength: 0)

            if let alt = altHalka {
                Button {
                    SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
                    onIleri()
                } label: {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(verbatim: alt)
                            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                            .kerning(1.2)
                        Image(systemName: "chevron.right")
                            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .bold))
                    }
                    .foregroundStyle(Color.brand)
                    .contentShape(Rectangle())
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityIdentifier("halka.ileri")
            } else {
                // Denge: ileri kapısı yoksa başlık ortada kalsın.
                Color.clear.frame(width: normalizeWidth(48), height: 1)
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(8))
        .background(Color.deepNavy.opacity(0.92))
    }
}

/// MARKET'İN TEK KAPISI — tuvalde TERMİNAL'in EN ALTINDA duran bar.
/// SPEC §1: "MARKET'e YALNIZ Terminal'den girilir."
struct MarketKapisi: View {
    let onGir: () -> Void
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        Button {
            SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
            onGir()
        } label: {
            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.interOlcekli(normalize(15), relativeTo: .subheadline, weight: .semibold))
                    .foregroundStyle(accent)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: "CRYPTOMARKET")
                        .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                        .kerning(1.8)
                        .foregroundStyle(Color.colorTextDark)
                    Text(AppLocale.t("market.door.sub"))
                        .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.55))
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                    .foregroundStyle(accent)
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.colorBlack.opacity(0.28))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .stroke(accent.opacity(0.30), lineWidth: 1)
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityIdentifier("market.kapisi")
    }
}
