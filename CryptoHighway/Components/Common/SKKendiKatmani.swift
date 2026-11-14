//
//  SKKendiKatmani.swift
//  CryptoHighway · X256 (TF 2017 öncesi, 2026-11-14)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Pro açıkken ana thread ≈ 330–420 ms/s ve bunun ≈ 7/9'u YAZILIMLA çizim (`argb32_shade_axial`
//  gradyan · `argb32_image_mark` · `vSepConvolve` bulanıklık; `X256-kare/{once,sonra}/*.trace`).
//  Yuvarlanan rakam (`.contentTransition(.numericText())`, 0,3 sn) ≤ 4 Hz tikte hiç bitmez; SwiftUI
//  o metni kartın geri kalanıyla (gradyan zemin, bizote, gölge, ikon) AYNI CG katmanında tuttuğu için
//  her karede kartın tamamı yeniden çiziliyordu.
//
//  ═══ NE ══════════════════════════════════════════════════════════════════════
//  `.drawingGroup()`: yalnız yuvarlanan metin kendi (Metal) katmanına alınır; kart statik kalır,
//  kare başına yalnız rakam yeniden rasterize edilir. Görünüm aynı (aynı yazı tipi, renk, geçiş).
//  Ad bir rol: «tik başına değişen rakam kendi katmanında».
//

import SwiftUI

extension View {
    /// Yuvarlanan rakam metni kendi katmanında (bkz. dosya başı). `.contentTransition(.numericText())`
    /// + `.animation(_:value:)` çiftinin hemen ardına uygulanır.
    func skKendiKatmani() -> some View {
        drawingGroup()
    }
}
