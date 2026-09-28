//
//  SKKotasyonSatiri.swift
//  CryptoHighway · Satoshi's Keyboard · dt/dd satırı (M1-D I-b)
//
//  Taslağın `<dl>` satırı (mimari notu §5): etiket solda, değer sağda, tek
//  satır, 12 px (`.satirMetni`). İsteğe bağlı ⓘ (etiketin yanında) ve kaynak
//  izi kodu (değerin yanında — ücret satırı UCGHJ635 taşır). Açıklama yuvası
//  YOKTUR (iki katman kuralı).
//

import SwiftUI

struct SKKotasyonSatiri<Ek: View>: View {
    let etiket: String
    let deger: String
    var bilgi: String? = nil
    var degerRengi: Color = .rdlMetin
    /// Değerin solundaki yuva — kaynak izi kodu ÇAĞIRAN yerde yazılır
    /// (`kaynak_izi_guard` Y3: kod, çizildiği dosyada harf harf durur).
    @ViewBuilder var ek: () -> Ek

    init(etiket: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin,
         @ViewBuilder ek: @escaping () -> Ek) {
        self.etiket = etiket
        self.deger = deger
        self.bilgi = bilgi
        self.degerRengi = degerRengi
        self.ek = ek
    }

    var body: some View {
        HStack(spacing: normalize(6)) {
            Text(verbatim: etiket)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi)
                    .frame(height: RDLOlcu.bilgiCapi)
            }
            Spacer(minLength: normalize(8))
            ek()
            Text(verbatim: deger)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(degerRengi)
                .skTekSatir()
        }
    }
}

extension SKKotasyonSatiri where Ek == EmptyView {
    init(etiket: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin) {
        self.init(etiket: etiket, deger: deger, bilgi: bilgi, degerRengi: degerRengi) { EmptyView() }
    }
}
