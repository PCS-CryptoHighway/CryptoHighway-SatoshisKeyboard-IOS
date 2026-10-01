//
//  BrandGateMark.swift
//  CryptoHighway
//
//  GİRİŞ KAPISI — KİMLİK İŞARETİ
//
//  NEDEN VAR: 2026-08-05'e kadar kayıt ekranının üst yarısında ÜÇ stok görsel
//  duruyordu (authoptions1/2/3). İçerikleri bize ait değildi ve bizi anlatmıyordu:
//    · 1: "Pro / Ultra / DRiP / Studio / Portfolio / Lend / Stake / Perps" —
//         bu ürünlerin HİÇBİRİ CryptoHighway'de yok.
//    · 3: başka bir borsanın (Jupiter) pazarlama görseli — GERÇEK token'lar,
//         GERÇEK dolar fiyatları, "New Proposal: DAO Resolution / Vote Now".
//  Yani uygulamanın gördüğü İLK yüzey, hem sahip olmadığımız finansal ürünleri
//  vaat ediyor hem de "burada gerçek para yok, hepsi simülasyon" çerçevesini
//  daha kapıda yalanlıyordu. Üçüncü tarafın markası da izinsiz taşınıyordu.
//
//  Yerine kendi işaretimiz geçti. Logo.svg'nin yörünge geometrisi burada
//  ÇİZİLİR (raster değil): her boyutta keskin, tek dosya, ek varlık yok.
//
//  PERFORMANS: TimelineView 60 Hz'e sabitlenir — dönüş bir turu ~24 saniyede
//  tamamladığı için 120 Hz gözle ayırt edilmez, enerjinin yarısı boşa gitmez.
//  Konfigürasyon HER KAREDE zamandan türetilir; onAppear→@State zinciri yok
//  (Canvas-stateless kuralı), bu yüzden ekrandan çıkınca temizlenecek kalıcı
//  animasyon da yok.
//

import SwiftUI

struct BrandGateMark: View {
    /// İşaretin kenar uzunluğu (kare).
    var size: CGFloat

    // Logo.svg'deki oranlar (viewBox 32×32 → normalize edilmiş yarıçaplar).
    // Dış yarıçap logodakinden biraz açıldı: simülatörde iki yay çifti
    // birbirine giriyor ve tek kalın parantez gibi okunuyordu — yörünge
    // hissi kayboluyordu. Aradaki boşluk çizgi kalınlığından geniş olmalı.
    private let innerRadiusRatio: CGFloat = 0.246   // 7.87 / 32
    private let midRadiusRatio: CGFloat = 0.352
    private let outerRadiusRatio: CGFloat = 0.478

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
            Canvas { context, canvasSize in
                let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
                let unit = min(canvasSize.width, canvasSize.height)
                let stroke = max(1.2, unit * 0.048)

                // Tek zaman kaynağı — dönüş buradan türetilir, saklanan durum yok.
                let t = timeline.date.timeIntervalSinceReferenceDate
                let outerAngle = Angle.degrees((t * 15).truncatingRemainder(dividingBy: 360))
                let midAngle = Angle.degrees(-(t * 9).truncatingRemainder(dividingBy: 360))

                // Çekirdek halka — SABİT. Kimlik dönmez; etrafındaki yol döner.
                let innerR = unit * innerRadiusRatio
                context.stroke(
                    Path(
                        ellipseIn: CGRect(
                            x: center.x - innerR, y: center.y - innerR,
                            width: innerR * 2, height: innerR * 2)
                    ),
                    with: .color(.white.opacity(0.82)),
                    lineWidth: stroke * 1.05
                )

                // Orta yay çifti — ters yönde, daha ince ve daha kısa:
                // dış yörüngeyle yarışmaz, ona derinlik verir.
                drawArcPair(
                    in: &context, center: center,
                    radius: unit * midRadiusRatio,
                    sweep: 62, rotation: midAngle,
                    stroke: stroke * 0.72,
                    shading: .color(Color.brandTunes500.opacity(0.7))
                )

                // Dış yay çifti — yörüngenin kendisi, baskın olan bu.
                drawArcPair(
                    in: &context, center: center,
                    radius: unit * outerRadiusRatio,
                    sweep: 88, rotation: outerAngle,
                    stroke: stroke,
                    shading: .color(Color.brandCyan)
                )
            }
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
        .accessibilityLabel(AppLocale.t("a11y.brand.mark"))
    }

    /// Merkeze göre simetrik iki yay — logonun karşılıklı yörünge dilimleri.
    private func drawArcPair(
        in context: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        sweep: Double,
        rotation: Angle,
        stroke: CGFloat,
        shading: GraphicsContext.Shading
    ) {
        for half in 0..<2 {
            let start = rotation.degrees + Double(half) * 180 - sweep / 2
            var path = Path()
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(start),
                endAngle: .degrees(start + sweep),
                clockwise: false
            )
            context.stroke(
                path,
                with: shading,
                style: StrokeStyle(lineWidth: stroke, lineCap: .round)
            )
        }
    }
}
