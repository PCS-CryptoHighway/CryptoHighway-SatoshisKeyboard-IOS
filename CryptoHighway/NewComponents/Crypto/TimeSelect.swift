//
//  TimeSelect.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TimeSelect: View {
    @Binding var selectedTime: String
    /// 2026-05-03 — User direktifi: 5 sekmeli set.
    ///   Time(1s) — Redis tick history (son 10 dk, her 30s tick)
    ///   1m       — Redis tick history (son 2 saat, her 30s tick)
    ///   1D       — CoinGecko 1 day
    ///   1w (7D)  — CoinGecko 7 day
    ///   All      — CoinGecko max
    /// Display label "7D" → "1w" TimeButtons.displayLabel'da map'lenir.
    /// ⚠ BU BEŞLİ ÖLÇÜLDÜ VE DOĞRUYDU — beşi de sunucunun bildiği aralık.
    ///   (Terminal/Pro yolu bu yüzden kusursuzdu; kusur yalnız Piyasa
    ///   ekranındaydı. Ölçüm beni "dört saat yalan söylüyor" diye YANLIŞ bir
    ///   iddiadan döndürdü.) Yine de elle yazılı bırakılmadı: tek kaynak
    ///   `MarketIntervals`, yoksa sunucu kümesi değişince liste bayatlar.
    ///   Reader'ın 2026-05-03 direktifi olan BEŞ SEKMELİ set korunuyor.
    @State private var selectedIntervals: Set<String> =
        Set(MarketIntervals.bilinen.filter { ["1s", "1m", "1D", "7D", "ALL"].contains($0) })
    /// K163 (b): satırın üstündeki / altındaki boş alan (çağıran ekranın yerleşimi) — dokunma hücresi oraya taşar.
    var komsuPayi: AralikKomsuPayi = .yok
    // ARALIK-IZ-DIZILIM:BAS
    /// X417 (TF 2017 son tarama 3 ✗2, `son-tarama-bb93d7ef/tr/w3-AX1-pro.png`): AX1'de beş çip iz koduyla aynı satırda
    /// sığmıyordu — «Tümü» «Tü» diye kesildi ve koda değdi. Onay 292 kalem 5 «sığmazsa alt alta» (X414 Fun başlığı emsali:
    /// asıl satır kendi satırında TAM, iz altında aynı sırayla): tetik ÖLÇÜMDÜR — çip satırının doğal eni + aralık + kodun
    /// eni satırın enini aşıyorsa kod çiplerin ALTINA, sağa yaslı iner. Satır eni iki dizilimde aynı (salınım yok).
    static let aralik: CGFloat = 8
    static func altAlta(cipler: CGFloat, kod: CGFloat, satir: CGFloat) -> Bool {
        guard cipler > 0, kod > 0, satir > 0 else { return false }
        return cipler + aralik + kod > satir
    }
    // ARALIK-IZ-DIZILIM:SON
    @State private var ciplerDogal: CGFloat = 0
    @State private var kodEni: CGFloat = 0
    @State private var satirEni: CGFloat = 0
    private var altAltaDizilim: Bool { Self.altAlta(cipler: ciplerDogal, kod: kodEni, satir: satirEni) }

    // KAYNAK İZİ — beş aralık ve "1s"in gerçek dilimi (30 sn).
    // ⚠ Satır TEK kod taşır: üç kodla "All" → "Al", TR "Tümü" → "Tü"
    //   kesildi (karede ölçüldü, 2026-09-25) — tek satır sözleşmesi.
    private var izKodu: some View {
        SKIzKodu("MAG4JXT2")
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { kodEni = $0 }
    }

    var body: some View {
        Group {
            if altAltaDizilim {
                // K163 (b): çip hücresi alta taşmaz (altında kod var); kodun hücresi yalnız alttaki komşu boşluğuna
                // taşar, üstte 0 (çiplere binmez) — yetmeyen pay satırı büyütür (`skIzKomsuPayi`, X414 emsali).
                VStack(alignment: .trailing, spacing: 0) {
                    TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime,
                                komsuPayi: AralikKomsuPayi(ust: komsuPayi.ust, alt: 0))
                    izKodu
                        .environment(\.skIzKomsuPayi, AralikKomsuPayi(ust: 0, alt: komsuPayi.alt))
                }
            } else {
                HStack {
                    TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime, komsuPayi: komsuPayi)
                    Spacer()
                    izKodu
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { satirEni = $0 }
        .onPreferenceChange(AralikSatiriDogalEni.self) { ciplerDogal = $0 }
    }
}
