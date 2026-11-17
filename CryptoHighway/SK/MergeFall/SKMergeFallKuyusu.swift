//
//  SKMergeFallKuyusu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL oyun alanı (I5-c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  6×9 kuyu: TEK `TimelineView` + TEK `Canvas` (notu §2.2 · §6). Saat satır
//  adımında çizer (`minimumInterval` = BTC'nin belirlediği satır süresi,
//  160–760 ms) ve oyun akmıyorsa (bekliyor · PAL töreni · OFFLINE · bitti)
//  `paused:` ile DURUR — 120 Hz'de boşa kare yok. Dokunuş kuyuya düşer:
//  prototip `onPointerDown` → parmağın değdiği AN sütun seçilir ve kapak
//  bırakılır (`DragGesture(minimumDistance: 0)`, kalkış beklenmez).
//
//  ═══ KAPAK ════════════════════════════════════════════════════════════════
//  Prototip `Keycap`: kademenin malzemesi (`SKKlavyeMalzemesi`, klavyeyle
//  AYNI tablo — hex burada değil), çanak, efsane çizgisi (Legendary ·
//  Ancient Legendary), Primal'in nabız çizgisi, PAL'in köz çerçevesi, üstte
//  merdivendeki sırası. Gölge filtresi YOK (notu §6: `.shadow` yok);
//  parlama tabanı yumuşak bir dış çizgidir.
//

import SwiftUI

// MARK: - Kapak çizimi

enum SKMfKapakCizimi {
    struct Boya {
        let kasaUst: Color
        let kapak: Color
        let kapakKenar: Color
        let canak: Color
        let harf: Color
        let parlama: Color
        let parlamaTabani: Double
        let kademe: SKKademe
    }

    /// Yedi kademenin boyası — `SKKlavyeMalzemesi` (klavyenin kendi tablosu).
    static let boyalar: [Boya] = SKMergeFall.kademeler.map { k in
        let g = SKKlavyeMalzemesi.gorunum(SKKlavyeKademesi(rawValue: k.rawValue) ?? .standard)
        return Boya(kasaUst: Color(hex: g.kasaUst), kapak: Color(hex: g.kapak),
                    kapakKenar: Color(hex: g.kapakKenar), canak: Color(hex: g.canak),
                    harf: Color(hex: g.harf), parlama: Color(hex: g.parlama),
                    parlamaTabani: g.parlamaTabani, kademe: k)
    }

    /// Primal'in nabız çizgisi (prototip SVG `M8 33 L16 23 L20 26 L27 13 L32 17`, 40'lık kutu).
    private static let nabiz: [CGPoint] = [
        CGPoint(x: 8, y: 33), CGPoint(x: 16, y: 23), CGPoint(x: 20, y: 26),
        CGPoint(x: 27, y: 13), CGPoint(x: 32, y: 17),
    ]

    /// Merdivendeki sıra (1…7) — kademe başına bir kez çözülür.
    static func harf(_ kademe: Int, boy: CGFloat) -> Text {
        Text(verbatim: "\(kademe + 1)")
            .font(.rdlAile(RDLYaziRolu.tus.aile, max(11, min(18, boy * 0.3)), relativeTo: .body, weight: .bold))
            .foregroundColor(boyalar[kademe].harf)
    }

    static func ciz(_ ctx: inout GraphicsContext, _ r: CGRect, kademe: Int, hayalet: Bool = false,
                    harf: GraphicsContext.ResolvedText? = nil, pal: Color) {
        let b = boyalar[max(0, min(boyalar.count - 1, kademe))]
        var c = ctx
        if hayalet { c.opacity = 0.25 }
        let kose = r.width * 0.18
        let govde = Path(roundedRect: r, cornerRadius: kose)
        if b.parlamaTabani > 0 && !hayalet {
            let dis = r.insetBy(dx: -1.5, dy: -1.5)
            c.stroke(Path(roundedRect: dis, cornerRadius: kose + 1.5),
                     with: .color(b.parlama.opacity(0.25 + b.parlamaTabani * 0.5)),
                     lineWidth: 1 + b.parlamaTabani * 3)
        }
        c.fill(govde, with: .linearGradient(Gradient(colors: [b.kasaUst, b.kapak]),
                                             startPoint: CGPoint(x: r.midX, y: r.minY),
                                             endPoint: CGPoint(x: r.midX, y: r.maxY)))
        // Alt kenarın gömük gölgesi (prototip `inset 0 -4px 0 rgba(0,0,0,.35)`).
        var alt = c
        alt.clip(to: govde)
        alt.fill(Path(CGRect(x: r.minX, y: r.maxY - 4, width: r.width, height: 4)),
                 with: .color(.black.opacity(0.35)))
        c.stroke(Path(roundedRect: r.insetBy(dx: 1, dy: 1), cornerRadius: kose - 1),
                 with: .color(b.kapakKenar), lineWidth: 2)
        let canak = r.insetBy(dx: r.width * 0.17, dy: r.height * 0.17)
        c.fill(Path(roundedRect: canak, cornerRadius: canak.width * 0.16), with: .color(b.canak))
        switch b.kademe {
        case .legendary, .ancientLegendary:
            let cizgi = CGRect(x: r.minX + r.width * 0.22, y: r.maxY - r.height * 0.25 - 2,
                               width: r.width * 0.56, height: 2)
            c.fill(Path(roundedRect: cizgi, cornerRadius: cizgi.height / 2),
                   with: .color(b.parlama.opacity(b.kademe == .ancientLegendary ? 1 : 0.75)))
        case .primal:
            var yol = Path()
            let olcek = r.width / 40
            for (i, p) in nabiz.enumerated() {
                let q = CGPoint(x: r.minX + p.x * olcek, y: r.minY + p.y * olcek)
                if i == 0 { yol.move(to: q) } else { yol.addLine(to: q) }
            }
            c.stroke(yol, with: .color(b.parlama), style: StrokeStyle(lineWidth: 2.2 * olcek, lineJoin: .round))
        case .pal:
            c.stroke(Path(roundedRect: r.insetBy(dx: -2, dy: -2), cornerRadius: kose + 2),
                     with: .color(pal), lineWidth: 2)
        default:
            break
        }
        if let harf {
            c.draw(harf, at: CGPoint(x: r.midX, y: r.midY), anchor: .center)
        }
    }
}

/// Tek kapak — HUD'daki NEXT/HIGHEST, merdiven ve sonuç kartı için.
struct SKMfKapak: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let kademe: Int
    var boy: CGFloat = 30

    var body: some View {
        Canvas { ctx, alan in
            let harf = ctx.resolve(SKMfKapakCizimi.harf(kademe, boy: alan.width))
            SKMfKapakCizimi.ciz(&ctx, CGRect(origin: .zero, size: alan).insetBy(dx: 2, dy: 2),
                                kademe: kademe, harf: harf, pal: .rdlVurgu)
        }
        .frame(width: normalize(boy), height: normalize(boy))
        .accessibilityLabel(Text(verbatim: SKMergeFallBicim.kademeAdi(kademe)))
    }
}

// MARK: - Kuyu

struct SKMergeFallKuyusu: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let oyun: SKMergeFallOyunu
    @State private var dokunusSurdu = false

    var body: some View {
        // Kutu oranı 6:9 (prototip `aspect-[6/9]`); genişlik satırı doldurur.
        Color.clear
            .aspectRatio(CGFloat(SKMergeFall.sutun) / CGFloat(SKMergeFall.satir), contentMode: .fit)
            .overlay { tuval }
            .overlay(alignment: .top) { bildiriKatmani }
            .overlay { SKMergeFallKatmanlari(oyun: oyun) }
            .clipShape(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
            .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                .stroke(Color.rdlSoluk, lineWidth: 2))
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { oyun.kuyuCercevesi = $0 }
            // Telefonda HUD + hız satırı + kuyu oyun sırasında AYNI ekranda
            // (ölçüldü: ray ile alt kapsül arası ≈ 626 pt ⇒ kuyu ≤ 320 pt;
            // prototip `max-w-[340px]`).
            .frame(maxWidth: normalize(320))
            .frame(maxWidth: .infinity)
    }

    /// TEK saat, TEK tuval. `paused:` kapısı: oyun akmıyorsa kare yok.
    private var tuval: some View {
        TimelineView(.animation(minimumInterval: Double(oyun.dususMs) / 1000, paused: !oyun.akiyor)) { baglam in
            let defter = oyun.defter
            Canvas { ctx, alan in
                ciz(&ctx, alan: alan, defter: defter)
            }
            .onChange(of: baglam.date) { _, an in oyun.adim(an: an) }
        }
        .background(Color.rdlDerinlik)
        .contentShape(Rectangle())
        .gesture(dokunus)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: SKMergeFallMetin.t("mf.well.a11y")))
        // VoiceOver: yukarı/aşağı kaydırma kapağı sütunlar arasında gezdirir,
        // çift dokunuş bırakır (prototipin ← → ve Space'i).
        .accessibilityValue(Text(verbatim: oyun.defter?.parca.map {
            String(format: SKMergeFallMetin.t("mf.well.a11y.column"), $0.sutun + 1)
        } ?? ""))
        .accessibilityAdjustableAction { yon in
            oyun.kaydir(yon == .increment ? 1 : -1)
        }
        .accessibilityAction { oyun.birak() }
    }

    /// Prototip `onPointerDown`: parmak DEĞDİĞİ an; sürükleme ikinci kapak bırakmaz.
    private var dokunus: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { d in
                guard !dokunusSurdu else { return }
                dokunusSurdu = true
                let genislik = max(1, oyun.kuyuCercevesi.width)
                oyun.sutunaDokun(Int((d.startLocation.x / genislik * CGFloat(SKMergeFall.sutun)).rounded(.down)))
            }
            .onEnded { _ in dokunusSurdu = false }
    }

    private func ciz(_ ctx: inout GraphicsContext, alan: CGSize, defter: SKMergeFallDefter?) {
        let hw = alan.width / CGFloat(SKMergeFall.sutun)
        let hh = alan.height / CGFloat(SKMergeFall.satir)
        let bosluk: CGFloat = 3
        func hucre(_ c: Int, _ r: Int) -> CGRect {
            CGRect(x: CGFloat(c) * hw, y: CGFloat(r) * hh, width: hw, height: hh).insetBy(dx: bosluk, dy: bosluk)
        }
        for c in 1..<SKMergeFall.sutun {
            ctx.fill(Path(CGRect(x: CGFloat(c) * hw, y: 0, width: 1, height: alan.height)),
                     with: .color(.rdlCizgi))
        }
        guard let d = defter else { return }
        let harfler = (0...SKMergeFall.palKademesi).map { ctx.resolve(SKMfKapakCizimi.harf($0, boy: hw)) }
        if let p = d.parca, d.inisSatiri >= 0 {
            SKMfKapakCizimi.ciz(&ctx, hucre(p.sutun, d.inisSatiri), kademe: p.kademe, hayalet: true, pal: .rdlVurgu)
        }
        for (i, tas) in d.hucreler.enumerated() {
            guard let tas else { continue }
            SKMfKapakCizimi.ciz(&ctx, hucre(i % SKMergeFall.sutun, i / SKMergeFall.sutun),
                                kademe: tas.kademe, harf: harfler[tas.kademe], pal: .rdlVurgu)
        }
        if let p = d.parca {
            if p.satir >= 0 {
                SKMfKapakCizimi.ciz(&ctx, hucre(p.sutun, p.satir), kademe: p.kademe,
                                    harf: harfler[p.kademe], pal: .rdlVurgu)
            } else {
                // Kutunun ağzı: düşecek sütunun işareti (prototip `h-1 bg-amber`).
                let agiz = CGRect(x: CGFloat(p.sutun) * hw, y: 0, width: hw, height: 4)
                ctx.fill(Path(roundedRect: agiz, cornerRadius: agiz.height / 2), with: .color(.rdlVurgu))
            }
        }
    }

    @ViewBuilder
    private var bildiriKatmani: some View {
        if let b = oyun.bildiri {
            RDLCarpanliMetin(b.metin)   // "ZİNCİR 3x": kasa x'i büyütmez
                .rdlYazi(.dugme)
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                .padding(.top, normalize(8))
                .padding(.horizontal, normalize(4))
                .id(b.id)
                .allowsHitTesting(false)
        }
    }
}
