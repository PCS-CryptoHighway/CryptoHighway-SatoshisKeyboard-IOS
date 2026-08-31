//
//  ReaderFigure.swift
//  CryptoHighway
//
//  THE READER — ustanın gövdesi (Görsel Devrim · Yama 2 · VIZYON §2).
//  ------------------------------------------------------------------
//  Doktrinin yazarı görünür olur: yüzü ASLA tam görünmeyen usta.
//  Üç varyant tek DNA'dan türedi — ReaderLoadingView'ın sevilen silüeti
//  (K15'te yönetmenin övdüğü "The Reader on The Keyboard"): baş + tek göz
//  parıltısı + omuz trapezi + okuma ışını + doktrin rengi (accent).
//
//  Varyantlar vitrin turunda yönetmene sunulur; seçilen büyür, kalanlar
//  budanır. Çizim sözleşmesi (K17 dersleri):
//   • stateless Canvas — `time` DIŞARIDAN gelir (her figür kendi saatini
//     kurmaz; tek TimelineView bütün sahneyi sürer)
//   • shadow/blur YOK (offscreen_census) — parlama radyal gradyanla çizilir
//   • renkler kanondan: accent (doktrin) + readerInk + brandBlue ışını
//

import SwiftUI

/// Ustanın üç aday bedeni.
enum ReaderVariant {
    /// Kanonun evladı: yükleme perdesindeki silüetin büyümüş hali.
    case siluet
    /// Yüzü olmayan usta: kapüşon, karanlık yüz kuyusu, tek göz.
    case kapuson
    /// Saf sembol: dönen mühür halkası içinde göz.
    case muhurGoz
}

struct ReaderFigure: View {
    var variant: ReaderVariant
    /// Sahne saati — dışarıdan (tek TimelineView, K17 yasası).
    var time: TimeInterval
    /// Doktrin rengi — Doctrine threads the chrome (yoksa nötr cyan).
    var accent: Color = .brandCyan
    /// K29 — BAKIŞ (yönetmen fikri, MLBB kostüm-kartı paralaksı): telefonun
    /// eğimi [-1,1]² olarak gelir; gözbebeği kuyunun içinde takip eder.
    /// Default .zero → önceki çizim BİT-FOR-BİT (mevcut bozulmaz — K29).
    var gaze: CGVector = .zero
    /// K38 — YUVADAN ÇIKMA izni: doğru açıda göz kuyudan DIŞARI taşar
    /// ("uzay zihin" tribi). Omegatsu'da ReaderPresence false geçer —
    /// göz yerine girer (emir aynen). Default true.
    var eyeFree: Bool = true

    var body: some View {
        Canvas(rendersAsynchronously: false) { ctx, size in
            switch variant {
            case .siluet: drawSiluet(ctx, size)
            case .kapuson: drawKapuson(ctx, size)
            case .muhurGoz: drawMuhurGoz(ctx, size)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // Ortak nabızlar — usta acele etmez: nefes yavaş, parıltı sakin.
    private var breathe: CGFloat { 1.0 + 0.02 * sin(time * 2.0) }
    private var bob: CGFloat { CGFloat(sin(time * 2.5) * 2.0) }
    private var gazePulse: Double { 0.55 + 0.45 * (0.5 + 0.5 * sin(time * 1.3)) }

    // MARK: - V1 · SİLÜET (kanonun evladı)

    private func drawSiluet(_ ctx: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        let cx = w * 0.5
        let headR = min(w, h) * 0.115 * breathe
        let headC = CGPoint(x: cx, y: h * 0.27 + bob)

        // Okuma ışını — GÖVDENİN ALTINDAN süzülür (2. vitrin karesi dersi:
        // omuzla çakışan huzme yarı saydam katmanda koyu şerit bırakıyordu).
        let sTop = h * 0.40 + bob * 0.5, sBot = h * 0.62
        let beamAlpha = 0.10 + 0.06 * (0.5 + 0.5 * sin(time * 3.0))
        var beam = Path()
        beam.move(to: CGPoint(x: cx - w * 0.055, y: sBot - h * 0.01))
        beam.addLine(to: CGPoint(x: cx + w * 0.055, y: sBot - h * 0.01))
        beam.addLine(to: CGPoint(x: cx + w * 0.11, y: h * 0.92))
        beam.addLine(to: CGPoint(x: cx - w * 0.11, y: h * 0.92))
        beam.closeSubpath()
        ctx.fill(beam, with: .color(Color.brandBlue.opacity(beamAlpha)))

        // Omuz trapezi — başın hemen altından başlar (kopukluk yok).
        var shoulders = Path()
        shoulders.move(to: CGPoint(x: cx - w * 0.10, y: sTop))
        shoulders.addLine(to: CGPoint(x: cx + w * 0.10, y: sTop))
        shoulders.addLine(to: CGPoint(x: cx + w * 0.26, y: sBot))
        shoulders.addLine(to: CGPoint(x: cx - w * 0.26, y: sBot))
        shoulders.closeSubpath()
        ctx.fill(shoulders, with: .linearGradient(
            Gradient(colors: [accent.opacity(0.6), Color.readerInk.opacity(0.4)]),
            startPoint: CGPoint(x: cx, y: sTop),
            endPoint: CGPoint(x: cx, y: sBot)))

        // Baş — kanonun radyal dolgusu (accent → mürekkep); omuzdan sonra
        // çizilir ki huzme başın arkasından süzülsün.
        let head = Path(ellipseIn: CGRect(
            x: headC.x - headR, y: headC.y - headR,
            width: headR * 2, height: headR * 2))
        ctx.fill(head, with: .radialGradient(
            Gradient(colors: [accent.opacity(0.9), Color.readerInk.opacity(0.6)]),
            center: headC, startRadius: 0, endRadius: headR))

        // Tek göz parıltısı — ustanın canlı yeri.
        let eyeW = headR * 0.30, eyeH = headR * 0.22
        let eye = Path(ellipseIn: CGRect(
            x: headC.x - eyeW / 2, y: headC.y - eyeH / 2,
            width: eyeW, height: eyeH))
        ctx.fill(eye, with: .color(.white.opacity(0.85 * gazePulse)))
    }

    // MARK: - V2 · KAPÜŞON (yüzü olmayan usta)

    private func drawKapuson(_ ctx: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        let cx = w * 0.5
        let top = CGPoint(x: cx, y: h * 0.14 + bob)

        // Kapüşon gövdesi — sivri tepe, yanlara süzülen eğriler.
        let hoodBot = h * 0.54
        var hood = Path()
        hood.move(to: top)
        hood.addQuadCurve(
            to: CGPoint(x: cx - w * 0.21 * breathe, y: hoodBot),
            control: CGPoint(x: cx - w * 0.26, y: h * 0.24))
        hood.addQuadCurve(
            to: CGPoint(x: cx + w * 0.21 * breathe, y: hoodBot),
            control: CGPoint(x: cx, y: hoodBot + h * 0.05))
        hood.addQuadCurve(
            to: top,
            control: CGPoint(x: cx + w * 0.26, y: h * 0.24))
        hood.closeSubpath()
        ctx.fill(hood, with: .linearGradient(
            Gradient(colors: [Color.readerInk.opacity(0.9), Color.black.opacity(0.92)]),
            startPoint: CGPoint(x: cx, y: top.y),
            endPoint: CGPoint(x: cx, y: hoodBot)))
        // Kenar ışığı — doktrin rengi ustayı karanlıktan ayırır.
        ctx.stroke(hood, with: .color(accent.opacity(0.7)), lineWidth: 1.4)

        // Yüz kuyusu — kapüşonun içi: yüz YOK, karanlık var. (İlk karede
        // kapüşonu tamamen yutuyordu — küçüldü, çerçeve nefes aldı.)
        let faceC = CGPoint(x: cx, y: h * 0.37 + bob)
        let face = Path(ellipseIn: CGRect(
            x: faceC.x - w * 0.11, y: faceC.y - h * 0.09,
            width: w * 0.22, height: h * 0.18))
        ctx.fill(face, with: .color(Color.black.opacity(0.95)))

        // Tek göz — hafif sağda (simetri POZ verir, asimetri BAKAR).
        // K37-a — "HAREKETİNİ GÖRDÜM": sen kımıldadıkça (|gaze| büyür)
        // göz KESKİNLEŞİR — halo daralır (odak), çekirdek sertleşir.
        // K38 — ÇOK YAMULANA ÇOK: takip non-lineer (1 + 1.2·dikkat²) —
        // nazik başlar, abartıya abartıyla cevap ("peşimi bırakmayacak").
        let dikkat = min(1, max(abs(gaze.dx), abs(gaze.dy)))
        let takipCarpan = 1 + 1.2 * dikkat * dikkat
        let bakisC = CGPoint(
            x: cx + w * 0.035 + gaze.dx * w * 0.022 * takipCarpan,
            y: faceC.y + gaze.dy * h * 0.014 * takipCarpan)
        // K38 — YUVADAN ÇIKMA ("uzay zihin"): doğru açıda (dikkat>0.5,
        // eyeFree) göz kuyudan DIŞARI taşar; smoothstep harmanı — ani
        // zıplama yok. Omegatsu'da eyeFree=false → çıkıklık 0, yerine girer.
        let ham = (dikkat - 0.5) / 0.3
        let s = min(1, max(0, ham))
        let cikiklik: CGFloat = eyeFree ? s * s * (3 - 2 * s) : 0
        let gozC = CGPoint(
            x: bakisC.x + gaze.dx * w * 0.06 * cikiklik,
            y: bakisC.y + gaze.dy * h * 0.045 * cikiklik)

        // Normal dil (kuyu içi): halo + çekirdek — çıkıklıkla söner.
        let haloR = w * 0.045 * (1 - 0.35 * dikkat)
        let halo = Path(ellipseIn: CGRect(
            x: gozC.x - haloR, y: gozC.y - haloR,
            width: haloR * 2, height: haloR * 2))
        ctx.fill(halo, with: .radialGradient(
            Gradient(colors: [
                accent.opacity((0.5 + 0.35 * dikkat) * gazePulse
                    * Double(1 - cikiklik)),
                accent.opacity(0),
            ]),
            center: gozC, startRadius: 0, endRadius: haloR))
        let coreW = w * 0.036 * (1 + 1.0 * cikiklik)
        let coreH = w * 0.014 * (1 + 2.2 * cikiklik)
        let core = Path(ellipseIn: CGRect(
            x: gozC.x - coreW / 2, y: gozC.y - coreH / 2,
            width: coreW, height: coreH))
        ctx.fill(core, with: .color(.white.opacity(
            min(1, (0.9 + 0.25 * dikkat) * max(gazePulse, Double(dikkat))))))
        // Çıkık modda göz KÜRE olur: ince accent iris konturu + koyu pupil
        // (serbest göz seni izliyor — yazılım değil, uzay zihin).
        if cikiklik > 0.01 {
            ctx.stroke(
                core, with: .color(accent.opacity(0.85 * Double(cikiklik))),
                lineWidth: 1.1)
            let pr = coreH * 0.34
            let pupil = Path(ellipseIn: CGRect(
                x: gozC.x - pr + gaze.dx * coreW * 0.18,
                y: gozC.y - pr + gaze.dy * coreH * 0.22,
                width: pr * 2, height: pr * 2))
            ctx.fill(pupil, with: .color(
                Color.readerInk.opacity(Double(cikiklik))))
        }

        // Omuzlar — kapüşonun altına BİTİŞİK (ilk karede havada asılıydı) ve
        // siyah zeminde GÖRÜNÜR (siyaha inen gradyan omuzu yutuyordu; artık
        // mürekkep içinde kalır). Yan kenarlarda rim-light gövdeyi çizer.
        let sTop = hoodBot - h * 0.01 + bob * 0.5, sBot = h * 0.80
        var shoulders = Path()
        shoulders.move(to: CGPoint(x: cx - w * 0.15, y: sTop))
        shoulders.addLine(to: CGPoint(x: cx + w * 0.15, y: sTop))
        shoulders.addLine(to: CGPoint(x: cx + w * 0.34, y: sBot))
        shoulders.addLine(to: CGPoint(x: cx - w * 0.34, y: sBot))
        shoulders.closeSubpath()
        ctx.fill(shoulders, with: .linearGradient(
            Gradient(colors: [Color.readerInk.opacity(0.85), Color.readerInk.opacity(0.35)]),
            startPoint: CGPoint(x: cx, y: sTop),
            endPoint: CGPoint(x: cx, y: sBot)))
        var rim = Path()
        rim.move(to: CGPoint(x: cx - w * 0.15, y: sTop))
        rim.addLine(to: CGPoint(x: cx - w * 0.34, y: sBot))
        rim.move(to: CGPoint(x: cx + w * 0.15, y: sTop))
        rim.addLine(to: CGPoint(x: cx + w * 0.34, y: sBot))
        ctx.stroke(rim, with: .color(accent.opacity(0.4)), lineWidth: 1.1)
    }

    // MARK: - V3 · MÜHÜR GÖZ (saf sembol)

    private func drawMuhurGoz(_ ctx: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        let c = CGPoint(x: w * 0.5, y: h * 0.40)
        let R = min(w, h) * 0.30 * breathe

        // Ensō — ucu açık mühür halkası, yavaş döner (mühür mühürlenmemiş:
        // eğitim hiç bitmez).
        let spin = Angle(radians: time * 0.25)
        var enso = Path()
        enso.addArc(center: c, radius: R,
                    startAngle: spin, endAngle: spin + .degrees(300),
                    clockwise: false)
        ctx.stroke(enso, with: .color(accent.opacity(0.85)),
                   style: StrokeStyle(lineWidth: 3 + 1.2 * sin(time * 2.0),
                                      lineCap: .round))
        // (İlk karedeki soluk iç halka ÇÖPE — dengesiz sarkıyordu; mühür
        // tek ve net durur.)

        // Badem göz — iki eğri; dolgusu mürekkep, kenarı doktrin.
        let ew = R * 1.18, eh = R * 0.52
        var eye = Path()
        eye.move(to: CGPoint(x: c.x - ew / 2, y: c.y))
        eye.addQuadCurve(to: CGPoint(x: c.x + ew / 2, y: c.y),
                         control: CGPoint(x: c.x, y: c.y - eh))
        eye.addQuadCurve(to: CGPoint(x: c.x - ew / 2, y: c.y),
                         control: CGPoint(x: c.x, y: c.y + eh))
        eye.closeSubpath()
        ctx.fill(eye, with: .color(Color.readerInk.opacity(0.9)))
        ctx.stroke(eye, with: .color(accent.opacity(0.8)), lineWidth: 1.2)

        // Pupil — doktrin ateşi; içinde beyaz kıvılcım.
        let pr = R * 0.16
        let pupil = Path(ellipseIn: CGRect(
            x: c.x - pr, y: c.y - pr, width: pr * 2, height: pr * 2))
        ctx.fill(pupil, with: .radialGradient(
            Gradient(colors: [accent.opacity(0.95), Color.readerInk.opacity(0.8)]),
            center: c, startRadius: 0, endRadius: pr))
        let spark = Path(ellipseIn: CGRect(
            x: c.x - pr * 0.28 + pr * 0.2, y: c.y - pr * 0.42,
            width: pr * 0.56, height: pr * 0.5))
        ctx.fill(spark, with: .color(.white.opacity(0.9 * gazePulse)))

        // Işın — mühürden dünyaya: İNCE ve halkayı taşmayan bir süzülme
        // (ilk karede kocaman mavi etekti; sembolün altını eziyordu).
        let beamAlpha = 0.10 + 0.06 * (0.5 + 0.5 * sin(time * 3.0))
        var beam = Path()
        beam.move(to: CGPoint(x: c.x - R * 0.16, y: c.y + eh * 0.55))
        beam.addLine(to: CGPoint(x: c.x + R * 0.16, y: c.y + eh * 0.55))
        beam.addLine(to: CGPoint(x: c.x + R * 0.38, y: h * 0.93))
        beam.addLine(to: CGPoint(x: c.x - R * 0.38, y: h * 0.93))
        beam.closeSubpath()
        ctx.fill(beam, with: .color(Color.brandBlue.opacity(beamAlpha)))
    }
}
