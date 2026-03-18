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
        guard let backdropLayer = self.layer.sublayers?.first else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if self.removeAllFilters {
            guard !(backdropLayer.filters?.isEmpty ?? true) else {
                CATransaction.commit()
                return
            }
            backdropLayer.filters = []
        } else {
            let hasNonGaussian = backdropLayer.filters?.contains {
                String(describing: $0) != "gaussianBlur"
            } ?? false
            guard hasNonGaussian else {
                CATransaction.commit()
                return
            }
            backdropLayer.filters = backdropLayer.filters?.filter {
                String(describing: $0) == "gaussianBlur"
            }
        }
        CATransaction.commit()
    }
}
