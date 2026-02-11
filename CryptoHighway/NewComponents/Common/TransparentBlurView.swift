//
//  TransparentBlurView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//

import SwiftUI

struct TransparentBlurView: UIViewRepresentable {
    var removeAllFilters: Bool = false
    
    func makeUIView(context: Context) -> CustomVisualEffectView {
        // Standart UIVisualEffectView yerine kendi Custom sınıfımızı kullanıyoruz
        let view = CustomVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        return view
    }
    
    func updateUIView(_ uiView: CustomVisualEffectView, context: Context) {
        // Parametre değişirse view'a bildiriyoruz
        uiView.removeAllFilters = removeAllFilters
        uiView.updateFilters() // Veri değiştiğinde manuel tetik
    }
}

// MARK: - Custom Visual Effect View Class
// Bu sınıf, view ekrana her çizildiğinde veya pencereye eklendiğinde filtreleri kontrol eder.
final class CustomVisualEffectView: UIVisualEffectView {
    var removeAllFilters: Bool = false {
        didSet {
            updateFilters()
        }
    }
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        // View hiyerarşisine tekrar eklendiğinde (internet gelince) çalışır
        updateFilters()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // Boyut değiştiğinde veya ekran yenilendiğinde çalışır
        updateFilters()
    }
    
    func updateFilters() {
        // UI işlemlerini ana thread'de ve view hazır olduğunda yap
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Backdrop layer'a erişim (UIVisualEffectView'ın arkasındaki blur katmanı)
            if let backdropLayer = self.layer.sublayers?.first {
                if self.removeAllFilters {
                    backdropLayer.filters = []
                } else {
                    // Sadece GaussianBlur kalsın, diğer (tint, saturation vb.) filtreleri sil
                    backdropLayer.filters?.removeAll { filter in
                        let filterName = String(describing: filter)
                        return filterName != "gaussianBlur"
                    }
                }
            }
        }
    }
}
