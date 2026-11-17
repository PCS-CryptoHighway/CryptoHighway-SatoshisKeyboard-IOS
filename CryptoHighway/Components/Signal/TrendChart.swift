//
//  TrendChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct TrendChart: View {
    /// `nil` = veri yok (X251): dolgu çizilmez, 0 değeri uydurulmaz.
    var trendValue: Double? = 0.5
    /// Eksenin ORTAK ölçeği için iki ölçü (denetim tur 20 şart 1): kartın eni ve uç sayıların
    /// (`-1,0` · `1,0`) tam boydaki doğal eni (gizli kopya).
    @State private var kartGenisligi: CGFloat = 0
    @State private var ucDogal: CGFloat = 0
    @Environment(\.displayScale) private var ekranOlcegi
    // X384-OLCEK:BAS
    /// `signalArrow.svg` çentik aralığı (pt; görsel 323 pt, normalize edilmez). Nöbet: `x384_signal_rol_guard` E.
    static let eksenAdimi: CGFloat = 80
    /// X384 · denetim tur 20 şart 1: `fixedSize` sayılar artık sıkışmıyor; uç sayı (çentik ±160 pt + yarı eni)
    /// 375 pt kartta kenarı aşabiliyordu (SF Mono varsayılan −0,5 pt, XL −2,5 pt). Beş sayı ORTAK oranla, var olan
    /// şerit merdiveniyle (`SKMetinSozlesmesi.seritBasamaklari` 1 · 0,92 · 0,84 · 0,76; Onay 292 kalem 5 kalıbı)
    /// küçülür: uç sayının dış kenarı kartın içinde kalan İLK basamak. Çentik aralığı görselden gelir (görsel
    /// sabit 323 pt), karttan türetilmez. Tabanda da sığmazsa taban (çok büyük metin boyu — kuyruk X382).
    /// `piksel`: bir fiziksel piksel (1 / displayScale). Yazı çerçevesi piksele YUKARI yuvarlanır; SE XL'de
    /// hesap sığar derken uç sayı kenarı 0,1 pt aşıyordu (XCUITest `X384EksenKare`, 11-17).
    static func eksenOlcegi(ucDogal: CGFloat, kart: CGFloat, piksel: CGFloat) -> CGFloat {
        guard ucDogal > 0, kart > 0 else { return 1 }
        return SKMetinSozlesmesi.seritBasamaklari.first { 2 * eksenAdimi + ucDogal * $0 / 2 + piksel <= kart / 2 }
            ?? SKMetinSozlesmesi.asgariOlcek
    }
    // X384-OLCEK:SON
    private var eksenOlcegi: CGFloat { Self.eksenOlcegi(ucDogal: ucDogal, kart: kartGenisligi, piksel: 1 / max(ekranOlcegi, 1)) }
    var body: some View {
        ZStack(alignment: .center) {
            Image("signalArrow")
            if let trendValue {
                CenterZeroBar(
                    width: normalizeWidth(321),
                    height: normalizeHeight(3),
                    amount: abs(trendValue),
                    direction: trendValue >= 0 ? .right : .left
                )
            }
            // X384 · eksen sayıları iki boydaydı (V3 Parça S Y1): `skTekSatir` kaba
            // verilince HER Text kendi `minimumScaleFactor`ıyla küçülüyordu; 64 pt
            // aralıklı satır (≈ 400 pt) karta sığmayınca HStack eksi işaretli iki
            // sayıyı ve dolgulu «0    »ı ayrı ayrı sıkıştırdı, «0,5 · 1,0» tam boyda
            // kaldı. Şimdi her sayı okun KENDİ çentiğinin altında (`signalArrow.svg`
            // çentikleri x = 81 · 161 · 241, uçlar 1 · 322 → adım 80 pt, görsel
            // normalize edilmez) ve hepsi rolün tam boyunda — aynı rolün onaylı
            // ekseni `Probabilities.swift` dikey ölçeği gibi (satirMetni, ölçeksiz).
            // `offset` yerleşimi değiştirmez: satır kartı genişletmez, sıkıştırılmaz.
            ZStack {
                // Eksen sayıları oyuncunun diliyle (EN `0.5` · TR `0,5`); sabit
                // TR literali EN'de de virgül basıyordu. Probabilities ile tek biçim.
                // Nöbet: `sunucu_tr_alani_guard` S3. Uçlar kısa biçim «-1» / «1» (36. denetim 1.h KARARI; emsal «0»):
                // 375 pt'de XXL–AX1'de 0,76'da da taşıyordu, kısa biçim ölçek 1'de sığar (+1,0 pt en dar). Nöbet x384 E7.
                Text(verbatim: SKSayi.sayi(-1.0, hane: 0, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: -2 * Self.eksenAdimi)
                Text(verbatim: SKSayi.sayi(-0.5, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: -1 * Self.eksenAdimi)
                Text(verbatim: "0")
                    .fixedSize()
                Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: 1 * Self.eksenAdimi)
                Text(verbatim: SKSayi.sayi(1.0, hane: 0, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: 2 * Self.eksenAdimi)
            }
            // X276: sayılar GÖVDE ailesindedir (§0.3); etiket rolünün 2,2 pt aralığı «-1.0»ı iki satıra kırıyordu.
            // X384: tek satır `fixedSize` ile; kendi başına küçülen sayı yok.
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetin.opacity(0.6))
            .environment(\.skYaziOlcegi, eksenOlcegi)   // beşine tek oran (tek tek küçülme yok)
            .background {
                // Ölçü kopyası: uç sayılar tam boy (ölçek 1), kısıtsız; çizilmez, yerleşimi etkilemez.
                VStack {
                    Text(verbatim: SKSayi.sayi(-1.0, hane: 0, dil: AppLocale.paraDili))
                    Text(verbatim: SKSayi.sayi(1.0, hane: 0, dil: AppLocale.paraDili))
                }
                .rdlYazi(.satirMetni)
                .environment(\.skYaziOlcegi, 1)
                .fixedSize()
                .hidden()
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { ucDogal = $0 }
            }
            .padding(.top, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)   // kartın eni (kartın yatay iç payı yok, `Signal.swift`)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { kartGenisligi = $0 }
    }
}

#Preview {
    ZStack{
        Color.rdlDerinlik.ignoresSafeArea()
        TrendChart()
    }
    
}
