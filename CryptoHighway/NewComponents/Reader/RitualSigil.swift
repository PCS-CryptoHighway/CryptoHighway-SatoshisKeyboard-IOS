//
//  RitualSigil.swift
//  CryptoHighway
//
//  RITUAL — kişisel mühür (Görsel Devrim · Yama 2 · VIZYON §4).
//  ------------------------------------------------------------------
//  "Her tamamlanan gün kişisel sigil'e bir çizgi işlenir — taşınabilen acı
//  kapasitesi göze görünür bir servete döner." Veri İCAT EDİLMEDİ:
//  TrueMind zincirinin (streakDays) görsel taçlandırmasıdır; karanlık
//  sistem kapısı (available) ARKASINDA yaşar.
//
//  Dil: KÖŞELİ mühür (sekizgen çerçeve — yuvarlak-yasağı akrabalığı) +
//  çevresine RADYAL ÇENTİKLER: her gün bir çentik, her 7. gün UZUN ve
//  parlak (haftanın mührü). Merkezde zincirin sayısı. Shadow/blur YOK;
//  statik çizim (tören animasyonu sonraki halka — zarf açılışı).
//

import SwiftUI

struct RitualSigil: View {
    /// TrueMind zinciri — kaç gündür kırılmadı.
    var streak: Int
    /// Doktrin rengi (kuşanılmamışta nötr cyan).
    var accent: Color = .brandCyan
    /// K33 — ZARF TÖRENİ: 0→1 açılış oranı. Günün ilk girişinde mühür
    /// kırılır, çentikler SIRAYLA yanar, sayı belirir. Default 1 = tören
    /// bitmiş hal (önceki davranış birebir). Kart yasası (§4.10.D.1: kartta
    /// ceremony yok) gereği tören ODA öğesinde yaşar — dürüst sapma defterde.
    var reveal: CGFloat = 1

    /// Halkada gösterilen çentik yuvası — son 28 gün (4 hafta mührü);
    /// zincir daha uzunsa sayı zaten anlatır, halka dolu döner.
    private let yuva = 28

    var body: some View {
        ZStack {
            Canvas(rendersAsynchronously: false) { ctx, size in
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                let R = min(size.width, size.height) * 0.42

                // Sekizgen çerçeve — kişisel mührün gövdesi.
                var cerceve = Path()
                for k in 0..<8 {
                    let a = CGFloat(k) * .pi / 4 - .pi / 8
                    let p = CGPoint(
                        x: c.x + cos(a) * R, y: c.y + sin(a) * R)
                    if k == 0 { cerceve.move(to: p) }
                    else { cerceve.addLine(to: p) }
                }
                cerceve.closeSubpath()
                ctx.stroke(
                    cerceve, with: .color(accent.opacity(0.55)),
                    lineWidth: 1.3)

                // Gün çentikleri — dolu yuvalar parlak, boşlar fısıltı.
                let dolu = min(streak, yuva)
                for k in 0..<yuva {
                    let a = CGFloat(k) / CGFloat(yuva) * 2 * .pi - .pi / 2
                    let hafta = (k + 1) % 7 == 0
                    let ic = R * (hafta ? 1.10 : 1.14)
                    let dis = R * (hafta ? 1.30 : 1.24)
                    var cizgi = Path()
                    cizgi.move(to: CGPoint(
                        x: c.x + cos(a) * ic, y: c.y + sin(a) * ic))
                    cizgi.addLine(to: CGPoint(
                        x: c.x + cos(a) * dis, y: c.y + sin(a) * dis))
                    // K33 — tören ilerledikçe çentikler SIRAYLA yanar.
                    let yakildi = k < dolu
                        && CGFloat(k) < reveal * CGFloat(yuva)
                    ctx.stroke(
                        cizgi,
                        with: .color(
                            yakildi
                                ? accent.opacity(hafta ? 0.95 : 0.75)
                                : accent.opacity(0.14)),
                        lineWidth: hafta ? 2.2 : 1.2)
                }
            }

            // Zincirin sayısı — mührün kalbi.
            Text(String(streak))
                .font(.system(
                    size: normalize(22), weight: .black,
                    design: .monospaced))
                .foregroundStyle(accent.opacity(0.92))
                .contentTransition(.numericText())
                // K33 — sayı törenin sonunda belirir (mühür kırıldıktan sonra).
                .opacity(Double(min(1, max(0, (reveal - 0.55) / 0.45))))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
