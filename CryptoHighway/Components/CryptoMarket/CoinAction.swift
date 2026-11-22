//
//  CoinAction.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinAction: View {
    let text: String
    let pnl: String
    /// X346: bilinmeyen yüzde «—» soluk (`FavoritesRow` · `ProCoinCard` kalıbı); yeşil / kırmızı yön almaz.
    private var pnlRengi: Color {
        // X364: «—» ve sıfıra yuvarlanan «%0,00» (işaretsiz) nötr (`skYonRengi` · `skMetinYonu`).
        pnl == "—" ? Color.rdlSoluk : skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)
    }
    // PIYASA-FIYAT-SATIRI:BAS
    /// X420 Ş1 (alfa denetimi 11-19, kare `x420-ax1/sart/once-en-AX1-btc-satiri`): EN AX1'de satır sığmıyor, yerleşim sıkışmayı
    /// fiyata yazıyordu → «$63,350....». Kök bu satırdı: ad + yüzde + fiyat + mühür tek `HStack`te, sığma ölçümü yok; hangi
    /// rakamın basıldığı eni değiştirdiği için kesilme tick'ten tick'e gelip gidiyordu (tarama 4'te «$64,044.31» tamdı).
    /// Kural (Onay 292 kalem 5 · DERSLER KARAR ek (j) «sığmazsa alt alta»; emsal `CoinValue.altAlta`): tetik ÖLÇÜMDÜR —
    /// satırın DOĞAL eni (gizli, kısıtsız kopya; rakamlar temsilî «0», eş genişlikli) satırın enine sığmıyorsa fiyat ve
    /// mühür adın ALTINA iner. Ölçü canlı rakama bağlı değil: tick'te yeniden ölçülmez, eşikte gidip gelmez.
    static func altAlta(dogal: CGFloat, en: CGFloat) -> Bool {
        guard dogal > 0, en > 0 else { return false }
        return dogal > en
    }
    // PIYASA-FIYAT-SATIRI:SON
    @State private var dogalEn: CGFloat = 0
    @State private var satirEni: CGFloat = 0
    private var altAltaDizilim: Bool { Self.altAlta(dogal: dogalEn, en: satirEni) }

    var body: some View {
        VStack {
            if altAltaDizilim {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    HStack {
                        adVeYuzde(olcu: false)
                        Spacer()
                    }
                    HStack {
                        fiyat(olcu: false)
                        Spacer()
                        muhur
                    }
                }
            } else {
                // Bugünkü dizilim aynen (L'de piksel aynı).
                tekSatir(olcu: false)
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { satirEni = $0 }
        // Ölçü kopyası: aynı satır, kısıtsız, çizilmez; rakamlar temsilî (`CoinValue.olcuDizgesi`) ve eş genişlikli.
        .background {
            tekSatir(olcu: true)
                .monospacedDigit()
                .fixedSize()
                .hidden()
                .accessibilityHidden(true)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { dogalEn = $0 }
        }
    }

    private func tekSatir(olcu: Bool) -> some View {
        HStack{
            adVeYuzde(olcu: olcu)

            Spacer()

            fiyat(olcu: olcu)
            muhur
        }
    }

    @ViewBuilder private func adVeYuzde(olcu: Bool) -> some View {
                Text(text)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.trailing, normalizeWidth(8))
                
                Text(olcu ? CoinValue.olcuDizgesi(pnl) : pnl)
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(pnlRengi)
                    .contentTransition(.numericText())
                    .sk24SaatSesi(pnl, bekleniyor: pnl == "—")   // Onay 291 kalem 2: Piyasa başlığı, geçici «—»
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(pnlRengi.opacity(0.15))
                    )
    }

    private func fiyat(olcu: Bool) -> some View {
                LivePriceText(symbol: text, font: .inter(normalize(16), weight: .regular), olcu: olcu)
    }

    private var muhur: some View {
                // 🔴 SIMULATED İŞARETİ (2026-09-14, Apple 3.1.5(a)).
                //    Market dirilince `simulated_kapsam_guard` bu satırı
                //    yakaladı: CANLI fiyat basan bir yüzey, işlemin SİMÜLE
                //    olduğunu söylemeden gösterilemez. Emsal `CoinValue`:
                //    "nokta (canlı nabız) + dolar işareti + SIMULATED".
                // ⚠ Kanonik EN, çevrilmez (F3.1 [K]) — marka gibi okunur ve
                //    Apple incelemesi bu kelimeyi arar.
                Text(AppLocale.t("sim.badge"))
                    .rdlYazi(.rozet)   // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard`)
                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.leading, normalizeWidth(4))
                    .accessibilityLabel(AppLocale.t("a11y.simulated"))
    }
}
