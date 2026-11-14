//
//  SKTikIsiltisi.swift
//  CryptoHighway · X256 (TF 2017 öncesi, 2026-11-14)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Pro'da fiyat tikinin «ışıltısı» `.shadow(color: renk.opacity(k · tickFlash), radius:)` ile
//  yazılıyordu. `tickFlash` 0,45 sn'lik bir animasyon; tik ≤ 4 Hz gelince ışıltı pratikte hiç
//  sönmüyor ve gölgenin RENGİ her karede değiştiği için SwiftUI katmanı yazılımla yeniden
//  çiziyordu: kart zemini (gradyan, `argb32_shade_axial`), metin görüntüsü ve bulanıklık
//  (`vSepConvolve`) her karede — Pro açıkken ana thread ≈ 330–390 ms/s, bunun ≈ 7/9'u çizim
//  (`X256-kare/once/once-tr-*.trace`).
//
//  ═══ NE ══════════════════════════════════════════════════════════════════════
//  Aynı görüntü, başka mekanizma: gölge SABİTTİR (renk · k, yarıçap aynen) ve içeriğin
//  arkasındaki bir kopyada durur; sönme o kopyanın `.opacity(flash)`ıyla olur. Opaklık Core
//  Animation'da birleşir — içerik yeniden rasterize edilmez. Alfa çarpımı özdeştir:
//  eski gölge alfası k·flash, yeni (k) × flash. Kopyanın kendi glifleri özgün içeriğin
//  altında, aynı renk ve yerde kalır (görünmez). Görsel eksiltme yok.
//

import SwiftUI

struct SKTikIsiltisi: ViewModifier {
    let renk: Color
    let guc: CGFloat
    let yaricap: CGFloat
    let flash: CGFloat

    func body(content: Content) -> some View {
        content.background(
            content
                .shadow(color: renk.opacity(guc), radius: yaricap)
                .opacity(flash)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        )
    }
}

extension View {
    /// Tek atış tik ışıltısı (bkz. dosya başı). `flash` 1 → tam ışıltı, 0 → yok.
    func skTikIsiltisi(_ renk: Color, guc: CGFloat, yaricap: CGFloat, flash: CGFloat) -> some View {
        modifier(SKTikIsiltisi(renk: renk, guc: guc, yaricap: yaricap, flash: flash))
    }
}
