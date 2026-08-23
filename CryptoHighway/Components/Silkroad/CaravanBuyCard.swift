//
//  CaravanBuyCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import SwiftUI

struct CaravanBuyCard: View {
    let type: CurrencyType
    let amount: String
    let price: String
    let currency: String

    enum CurrencyType {
        case gold, usd

        var icon: String {
            switch self {
            // 🔴 `gold-coin` DEĞİL — o varlığın gömülü PNG'si BOZUK (2026-08-23).
            //
            // `Images/gold-coin.imageset/gold-icon.svg` bir SVG değil, SVG
            // kılığında 160×160 bir PNG: `<image href="data:image/png;base64,…">`.
            // Ve o base64 KESİK — `IDAT` chunk'ı 18.953 bayt bildiriyor, dosyada
            // 17.903 bayt var, `IEND` hiç yok (~1 KB eksik). Yani zlib akışı
            // yarıda bitiyor; çözücü ya kısmi çiziyor ya hiç çizmiyor.
            //
            // Kusur `AssetCatalogSimulatorAgent`in build çıktısında
            // *"The file couldn't be opened"* diye görünüyordu — ama build
            // **SUCCEEDED** diyordu, yani kimse durmuyordu. Varlık bir kez
            // 0 bayt eklenmiş (`9ac89a1`), sonra EKSİK doldurulmuştu (`db65943`).
            //
            // Yerine konan `gold_icon` UYDURULMUŞ bir seçim değil: SAF VEKTÖR
            // (1 KB, 9 düğüm, gömülü raster yok) ve zaten CANLI kullanımda
            // (`TerminalValueCard`, `CustomAsyncImage`). Yani bu kart artık
            // oyunun geri kalanıyla AYNI Gold glifini gösteriyor — bozuk
            // ikizini değil ([[feedback-ikiz-ekran]]).
            //
            // 🔬 VE KENDİ İDDİAMI DÜZELTİYORUM (aynı tur, ölçümle):
            // Bunu ilk yazarken *"ALTIN SATIN ALMA KARTININ İKONU"* dedim ve
            // bu ÇERÇEVELEME ABARTILIYDI. `CaravanBuyCard`ın tüm repoda tek
            // çağrısı `CaravanCardBase.swift`teki **`#Preview`** bloğudur —
            // yani bu görünüm ÜRETİMDE ÇİZİLMİYOR. Bozuk varlık gerçekti,
            // build hatası gerçekti, kapı gerçek değer; ama **oyuncu o glifi
            // hiç görmüyordu.**
            //
            // Ayrım önemli çünkü bu deponun ağırlık sırasında 1. sıra
            // *sessiz para kaybı*, 2. sıra *bir iddianın doğruluğu*. Kusuru
            // olduğundan büyük anlatmak, ikincisini ihlal eder — ve düzeltme
            // sırasını bozar. Doğru cümle: *ölü bir yüzeyde bozuk bir varlık
            // vardı; asıl kazanç, aynı sınıfı CANLI yüzeylerde de yakalayacak
            // olan `asset_butunlugu_guard`tır.*
            case .gold: return "gold_icon"
            case .usd: return "dolarLayer"
            }
        }
    }
    var body: some View {
        CaravanCardBase(
            price: price,
            currency: currency,
            height: normalizeHeight(105),
            backgroundLayer: {
                Image(type.icon)
                    .resizable()
                    .frame(
                        width: normalizeWidth(type == .gold ? 79 : 57),
                        height: normalizeHeight(type == .gold ? 93 : 94)
                    )
                    .opacity(type == .gold ? 0.2 : 1.0)
            },
            content: {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(
                            width: normalizeWidth(54),
                            height: normalizeHeight(36)
                        )
                        .foregroundStyle(.colorBackgroundDark)

                    Text(amount)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
            }
        )
    }
}
