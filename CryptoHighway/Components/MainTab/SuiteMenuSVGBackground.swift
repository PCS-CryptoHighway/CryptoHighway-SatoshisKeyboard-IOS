//
//  SuiteMenuSVGBackground.swift
//  CryptoHighway
//
//  MÜHÜR (Chrome Dalga 6, 2026-08-09) — ÇAĞRISIZ, SİLİNMEZ (transform-don't-
//  delete). Çekmecenin eski SVG zemin denemesi; bugünkü zemin LFALaser bgDeep
//  gradyanı. Ağır Canvas/SVG zemine dönmek isteyen önce 120Hz bütçesine karşı
//  ölçmek zorundadır. Korunan şey render yolu değil BİLGİ.
//
import SwiftUI

struct SuiteMenuSVGBackground: Shape {
    var depthFactor: CGFloat = 1.0
    
    func path(in rect: CGRect) -> Path {
        // Orijinal SVG referans boyutları
        let w: CGFloat = 253
        let h: CGFloat = 107
        
        // Yatayda (X ekseni) orantılı büyümeye devam etsin (genişlik değişkense)
        func sx(_ x: CGFloat) -> CGFloat { rect.minX + (x / w) * rect.width }
        
        // Dikeyde (Y ekseni) AKILLI ÖLÇEKLEME (Smart Scaling / Anchoring)
        // Eğer nokta üst yarıdaysa (y < h/2) tepeye sabitle.
        // Eğer nokta alt yarıdaysa (y > h/2) dibe sabitle.
        func sy(_ y: CGFloat) -> CGFloat {
            let threshold = h / 2 // Yaklaşık 53.5
            
            if y < threshold {
                // Üst kısımdaki noktalar (köşe yarıçapları vs.) tepeye yapışık kalır
                return rect.minY + y
            } else {
                // Alt kısımdaki noktalar (kıvrım, dip) rect'in en altına yapışır
                // Orijinal 'h' (107) ile 'y' arasındaki farkı koruyarak rect.maxY'den çıkarıyoruz.
                let distanceFromBottom = h - y
                return rect.maxY - distanceFromBottom
            }
        }
        
        // Derinlik enterpolasyonu (Orijinal mantık korunuyor)
        // Bu fonksiyon hala 0-107 aralığında bir Y değeri döndürür.
        // sy() fonksiyonu bunu ekran koordinatına çevirir.
        func interpolateDepth(_ y: CGFloat) -> CGFloat {
            let baseY: CGFloat = 107
            let clamped = max(0, min(1, depthFactor))
            return baseY - (baseY - y) * clamped
        }
        
        var p = Path()
        
        // M253 95 -> Alt Sağ düzlük başlangıcı
        p.move(to: CGPoint(x: sx(253), y: sy(95)))
        
        // C253 101.627 247.627 107 241 107 -> Sağ alt köşe
        p.addCurve(
            to: CGPoint(x: sx(241), y: sy(107)),
            control1: CGPoint(x: sx(253), y: sy(101.627)),
            control2: CGPoint(x: sx(247.627), y: sy(107))
        )
        
        // H183 -> Dibe giden düz çizgi
        p.addLine(to: CGPoint(x: sx(183), y: sy(107)))
        
        // DİP KIVRIMI
        // Control noktaları ve hedef noktalar interpolateDepth ile hesaplanıp sy'ye veriliyor.
        // C146 107 160.115 80.4912 126 80.4912
        p.addCurve(
            to: CGPoint(x: sx(126), y: sy(interpolateDepth(80.4912))),
            control1: CGPoint(x: sx(146), y: sy(107)),
            control2: CGPoint(x: sx(160.115), y: sy(interpolateDepth(80.4912)))
        )
        
        // C91.885 80.4912 105.999 107 66.5 107
        p.addCurve(
            to: CGPoint(x: sx(66.5), y: sy(107)),
            control1: CGPoint(x: sx(91.885), y: sy(interpolateDepth(80.4912))),
            control2: CGPoint(x: sx(105.999), y: sy(107))
        )
        
        // H12 -> Sol alt köşe öncesi düzlük
        p.addLine(to: CGPoint(x: sx(12), y: sy(107)))
        
        // C5.37258 107 0 101.627 0 95 -> Sol alt köşe
        p.addCurve(
            to: CGPoint(x: sx(0), y: sy(95)),
            control1: CGPoint(x: sx(5.37258), y: sy(107)),
            control2: CGPoint(x: sx(0), y: sy(101.627))
        )
        
        // V12 -> SOL DİKEY ÇİZGİ (Burası dinamik uzayan kısım)
        // sy(95)'ten sy(12)'ye çizgi çeker. sy(95) dibe bağlı, sy(12) tepeye bağlı olduğu için
        // rect.height arttıkça bu çizgi otomatik uzar.
        p.addLine(to: CGPoint(x: sx(0), y: sy(12)))
        
        // C0 5.37258 5.37258 0 12 0 -> Sol üst köşe
        p.addCurve(
            to: CGPoint(x: sx(12), y: sy(0)),
            control1: CGPoint(x: sx(0), y: sy(0)),
            control2: CGPoint(x: sx(5.37258), y: sy(0))
        )
        
        // H241 -> Üst düz çizgi
        p.addLine(to: CGPoint(x: sx(241), y: sy(0)))
        
        // C247.627 0 253 5.37258 253 12 -> Sağ üst köşe
        p.addCurve(
            to: CGPoint(x: sx(253), y: sy(12)),
            control1: CGPoint(x: sx(247.627), y: sy(0)),
            control2: CGPoint(x: sx(253), y: sy(5.37258))
        )
        
        // V95 -> SAĞ DİKEY ÇİZGİ (Burası da dinamik uzar)
        p.addLine(to: CGPoint(x: sx(253), y: sy(95)))
        
        p.closeSubpath()
        
        return p
    }
}
