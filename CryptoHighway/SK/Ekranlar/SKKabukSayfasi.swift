//
//  SKKabukSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · kabuk 2 sayfalarının ortak PARÇALARI (I4-K2)
//
//  LIVE FLOW · TOKEN REPORT · SIGNAL BOARD — M0'da üçü KENDİ sayfası
//  (`sig-flow` · `sig-token` · `sig-board`). Sayfa = başlık kartı (çipin adı
//  + TEK satır açıklama; `SKArcadeKoku` başlık kartı rolü) + panelin kendisi.
//  Panel yeniden yazılmaz: `SKAkisPaneli` · `SKJetonKarti` · `SKTahtaPaneli`
//  SK·AI ve terminal köklerinde nasılsa burada da o (kendi ⓘ'si, kendi
//  yenilemesi). Dünya İÇİNDE açılınca başlığı ray taşır; çekmeceden
//  itilince kendi sayfa başlığını yazar (`SKM3KokIskeleti` kuralı).
//
//  ⚠ Kaydırma bağlamı HER SAYFANIN KENDİ dosyasında (`kaydirma_baglami_guard`
//    itilen hedefi dosyasında ölçer); burada yalnız içerik ve davranış.
//

import SwiftUI

/// Sayfanın kaydırılan içeriği: tepe çapası + başlık kartı + panel.
struct SKKabukSayfaIcerigi<Panel: View>: View {
    let dilAnahtari: String
    let baslik: String
    let aciklama: String
    @ViewBuilder let panel: () -> Panel

    static var tepe: String { "sk.kabuk.sayfa.tepe" }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Color.clear.frame(height: 1).id(Self.tepe)
            SKYuzeyKarti(baslik: baslik, dilAnahtari: dilAnahtari) {
                SKYuzeyDurumu(metin: aciklama)
            }
            panel()
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
    }
}

extension View {
    /// Sayfanın davranışı: zemin · kendi tuşu (tepeye / yenile) · ilk yükleme ·
    /// itilince sayfa başlığı. `okuyucu` sayfanın kendi `ScrollViewReader`ı.
    func skKabukSayfasi(okuyucu: ScrollViewProxy, dilAnahtari: String, baslik: String) -> some View {
        modifier(SKKabukSayfaDavranisi(okuyucu: okuyucu, dilAnahtari: dilAnahtari, baslik: baslik))
    }
}

private struct SKKabukSayfaDavranisi: ViewModifier {
    let okuyucu: ScrollViewProxy
    let dilAnahtari: String
    let baslik: String

    @Environment(\.skKabukIcinde) private var kabukIcinde
    @Environment(\.skTepeye) private var tepeye
    @Environment(\.skTekrarBasis) private var tekrarBasis

    func body(content: Content) -> some View {
        let govde = content
            .skM3KokZemini()
            .onChange(of: tepeye) { _, _ in
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(SKKabukSayfaIcerigi<EmptyView>.tepe, anchor: .top) }
            }
            .onChange(of: tekrarBasis) { _, _ in
                Task { await SKTerminalServisi.ortak.yenile() }
            }
            .task { await SKTerminalServisi.ortak.yukle() }
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t(dilAnahtari, value: baslik))
        }
    }
}
