//
//  SKAjanDunyasi.swift
//  CryptoHighway · Satoshi's Keyboard · Signal › SK·AI kökü (M1-D I-d)
//
//  ═══ NE (mimari notu §2.10) ═══════════════════════════════════════════════
//  *"`SKAjanDunyasi` (Signal › SK·AI kökü) = aynı panel tam ekran + LIVE
//   FLOW + TOKEN REPORT çipleri."* Signal pilinin SK·AI değeri bu kökü açar
//  (`SKDunyaKoku`: `(.signal, "ai")`). Ray çipleri LIVE FLOW ve TOKEN
//  REPORT bu kökün gövdesindeki iki paneldir — kökün kendisi (`.kok`).
//
//  Kök disiplini terminal köküyle aynı: `PriceStore` yaprakta; bu gövde
//  yalnız ajan durumunu ve servisi gözler. `skTepeye` tepeye,
//  `skTekrarBasis` akışı yeniler.
//

import SwiftUI

struct SKAjanDunyasi: View {
    @Environment(\.skTepeye) private var tepeye
    @Environment(\.skTekrarBasis) private var tekrarBasis
    private var servis = SKTerminalServisi.ortak

    private static let tepe = "sk.ajan.tepe"

    init() {}

    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                LazyVStack(spacing: normalize(8)) {
                    Color.clear.frame(height: 1).id(Self.tepe)
                    SKAjanDunyaPaneli()
                    SKAkisPaneli()
                    SKJetonKarti()
                }
                .padding(.horizontal, normalize(16))
                .padding(.bottom, normalize(16))
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.rdlZemin)
            .onChange(of: tepeye) { _, _ in
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(Self.tepe, anchor: .top) }
            }
            .onChange(of: tekrarBasis) { _, _ in
                Task { await servis.yenile(); await servis.akisYukle() }
            }
            .task { await servis.yukle() }
        }
    }
}

/// #526 · Kökün ajan paneli modu KENDİ diliminden gözler (`SKKabukDilimi.mod`, yalnız `$mod`). Bütün
/// `SKKabukDurumu` gözlenmez (#476 dar gözlem); gözlem bu yaprakta — mod değişince akış ve jeton kartı koşmaz.
private struct SKAjanDunyaPaneli: View {
    @ObservedObject private var dilim = SKKabukDilimi.mod

    var body: some View {
        SKAjanPaneli(mod: dilim.mod, tamEkran: true, acik: .constant(true))
    }
}
