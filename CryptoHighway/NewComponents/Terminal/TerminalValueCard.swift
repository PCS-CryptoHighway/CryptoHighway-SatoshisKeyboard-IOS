//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalValueCard: View {
    var valueText: String
    var baseImageUrl: String?
    var baseItemCode: String? = nil
    var estimatedText: String?
    var quoteUnit: String
    var isLoading: Bool = false

    // PULSE — SAYININ KENDİSİ YAŞAR (Görsel Devrim Yama 1 · VIZYON-GORSEL §1).
    // RealizePop OLAY anlarını konuşturur; burası AKIŞI: numpad'e her dokunuş
    // sayıya kan pompalar — artış ısıtır (amber→köz), azalış soğutur (buz).
    // Tek-atış disiplini: her vuruş kendi sönümünü taşır, repeatForever YOK.
    @StateObject private var sparks = SparkField()
    @State private var pulseTint: Color? = nil
    @State private var pulseGlow: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0
    // K20 — VURUŞ SARSINTISI: sert vuruşta sayının KENDİSİ sarsılır (juice
    // yasasının atom silahı; "olaylar rakam ucunda küçük kalıyor" dersinin
    // cevabı — şiddet artık sahneye çarpar).
    @State private var shakeTravel: CGFloat = 0
    @State private var shakeAmp: CGFloat = 0
    // K22 — SAYININ ÜSTÜNDE OLAY: ısıda harflerin üzerinden geçen kor
    // süpürmesi (-1 sol dışı → +1 sağ dışı), buzda beliren çatlak izi.
    // Ana-öğede-olay ilkesi: efekt sayının YANINDA değil ÜSTÜNDE yaşar.
    @State private var sweepTravel: CGFloat = -1
    @State private var crackOpacity: Double = 0
    // K16-b — spawn-yerinde kıvılcım için kart genişliği (birim-x hesabı).
    @State private var cardWidth: CGFloat = 0
    // K21 — AİM DÜZELTMESİ (yönetmen buldu: "basamak arttıkça aim kayıyor"):
    // spawn-x tahmini (0.60em × karakter) virgüllerde şaşıyor ve hata
    // basamakla birikiyordu. Artık sayı metninin GERÇEK piksel genişliği
    // ölçülür; tahmin yalnız tek-karakter payında yaşar.
    @State private var valueTextWidth: CGFloat = 0

    var body: some View {
        ZStack {
            Group {
                if baseItemCode != nil || !(baseImageUrl ?? "").isEmpty {
                    // Yerel pixel-art öncelikli — arka plan watermark'ı da
                    // item kimliğiyle tutarlı olsun.
                    ItemIcon(
                        itemCode: baseItemCode,
                        imageUrl: baseImageUrl,
                        contentMode: .fit
                    )
                } else {
                    Image("gold_icon")
                        .resizable()
                        .scaledToFit()
                        .padding(normalize(16))
                }
            }
            .frame(width: normalizeWidth(136), height: normalizeWidth(136))
            .opacity(0.12)
            .padding(.vertical, normalizeHeight(30))

            VStack {
                // Canlı binlik ayraç — bakiye/kur satırıyla AYNI en_US lehçesi
                // (formattedQuantity); vm'deki ham değer değişmez, yalnız gösterim.
                Text(formattedQuantity(valueText))
                    .font(.inter(28, weight: .bold))
                    .monospacedDigit()
                    // PULSE tint — vuruş anında ısı/buz, 0.45s'te öz renge döner.
                    .foregroundStyle(pulseTint ?? .colorTextDark)
                    .shadow(
                        color: (pulseTint ?? .clear).opacity(pulseGlow > 0 ? 0.55 : 0),
                        radius: pulseGlow)
                    .scaleEffect(pulseScale)
                    .modifier(PulseShake(travel: shakeTravel, amplitude: shakeAmp))
                    .contentTransition(.numericText())
                    // Ölü fitil ateşlendi — contentTransition animasyonsuz
                    // değişimde ÇALIŞMAZ (MerchantsCard'daki kanıt); numpad'e
                    // her dokunuş artık yuvarlanarak cevap verir.
                    .animation(.easeOut(duration: 0.25), value: valueText)
                    // K21 — gerçek genişlik ölçümü (aim düzeltmesinin gözü).
                    .background(GeometryReader { g in
                        Color.clear
                            .onAppear { valueTextWidth = g.size.width }
                            .onChange(of: g.size.width) { _, w in
                                valueTextWidth = w
                            }
                    })
                    // K22 — KOR SÜPÜRMESİ: vuruşta soldan sağa geçen dar
                    // parlak dalga. plusLighter koyu zeminde sönük, parlak
                    // HARF piksellerinde güçlü yanar → dalga harflerin
                    // gövdesinde akar (mask'sız yol: offscreen_census dostu).
                    .overlay(GeometryReader { g in
                        LinearGradient(
                            colors: [
                                .clear,
                                Color.white.opacity(0.85),
                                Color.pulseEmber.opacity(0.6),
                                .clear,
                            ],
                            startPoint: .leading, endPoint: .trailing)
                            .frame(width: g.size.width * 0.5)
                            .offset(x: sweepTravel * g.size.width * 1.1
                                + g.size.width * 0.25)
                            .blendMode(.plusLighter)
                            .allowsHitTesting(false)
                    }
                    .clipped())
                    // K22 — BUZ ÇATLAĞI: silmede sayının üstünde beliren
                    // köşeli kırık izler (shadow yok; salt stroke + alpha).
                    .overlay(CrackOverlay(opacity: crackOpacity)
                        .allowsHitTesting(false))

                // GERÇEK fix (görsel tur 2) — input doluyken önizleme asla boş
                // kalmaz / 0 basmaz: quote henüz yoksa (ilk istek, düşen cevap,
                // bayat pair) skeleton gösterilir; değer gelince gerçek sayı.
                // Eskiden "yükleme bitti ama quote yok" hali satırı tamamen
                // gizliyordu — Buy aktifken boş önizleme.
                let hasEstimate = !(estimatedText ?? "").isEmpty
                let awaitingQuote = (Int(valueText) ?? 0) > 0 && !hasEstimate
                if isLoading || awaitingQuote || hasEstimate {
                    // Boşluk eksikti — "12,340.00P1X" birimi rakama yapıştırıyordu
                    // (placeholder dalı zaten boşlukluydu).
                    let text = hasEstimate ? "\(formattedPrice(estimatedText)) \(quoteUnit)" : "0000.00 \(quoteUnit)"
                    let showSkeleton = isLoading || awaitingQuote

                    Text(text)
                        .font(.inter(12, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.25), value: text)
                        .redacted(reason: showSkeleton ? .placeholder : [])
                        .shimmering(active: showSkeleton)
                }

                // Apple 3.1.5(a) — simüle değer işareti.
                // Apple 3.1.5(a) etiketi — metin BİREBİR korunur; duruşu
                // dövülmüş künye mührüne çekildi (hairline kapsül + tracking).
                Text("SIMULATED")
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .overlay(
                        Capsule()
                            .strokeBorder(.colorTextDark.opacity(0.18), lineWidth: 0.5)
                    )
                    .padding(.top, normalizeHeight(4))
            }
            .padding(.vertical, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)
        // 2026-05-04 — Pro/LFA pair-card pattern parite (4 kart standalone).
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.colorBlack.opacity(0.2))
        )
        // PULSE kıvılcımları — kartın üstünde, dokunuşa görünmez, yerleşimsiz.
        .overlay(SparkCanvas(field: sparks))
        // Kart genişliği — spawn-yerinde hesap için (layout'a etkisiz).
        .background(GeometryReader { g in
            Color.clear
                .onAppear { cardWidth = g.size.width }
                .onChange(of: g.size.width) { _, w in cardWidth = w }
        })
        .onChange(of: valueText) { oldValue, newValue in
            pulse(from: oldValue, to: newValue)
        }
    }

    /// PULSE vuruşu — tek atış: tint + glow + mikro ölçek yükselir, söner.
    /// Gate'ler: glow → EffectsSettings.glowOn, kıvılcım → flashesOn +
    /// reduceMotion (SparkField içinde), ölçek → reduceMotion. SIMULATED
    /// etiketi ve estimate satırı ETKİLENMEZ (Apple 3.1.5a dokunulmaz).
    private func pulse(from old: String, to new: String) {
        guard let hit = ValueHeat.measure(
            old: Double(old) ?? 0, new: Double(new) ?? 0)
        else { return }
        let tint = hit.tone.color(magnitude: hit.magnitude)
        let reduceMotion = UIAccessibility.isReduceMotionEnabled

        // RDLMotion sözlüğünden (ham süre İCAT ETME yasası): vuruş = tapIn
        // (parmak-iner hissi), sönüm = arrive. akici() 120 Hz talebini ve
        // Reduce Motion dürüstlüğünü tek kapıdan verir (FrameRatePump).
        RDLMotion.akici(RDLMotion.tapIn) {
            pulseTint = tint
            pulseGlow = EffectsSettings.glowOn
                ? normalize(4 + 10 * hit.magnitude) * CGFloat(EffectsSettings.intensity)
                : 0
            if !reduceMotion { pulseScale = 1.0 + 0.03 * hit.magnitude }
        }
        RDLMotion.akici(RDLMotion.arrive.delay(0.12)) {
            pulseTint = nil
            pulseGlow = 0
            pulseScale = 1.0
        }

        // K20 — sert vuruş sayıyı SARSAR (m>0.3; yumuşak dokunuş sarsmaz —
        // yazan parmağın temposu bozulmaz). travel animasyonsuz sıfırlanır,
        // reveal (0.22s) ile 1'e koşar; PulseShake sönümlü salınımı üretir.
        // K22 — oyunun screenShakeOn ayarına saygı (keşif bulgusu: RealizePop
        // bu ayarı sayıyordu, PulseShake saymıyordu — uyum borcu ödendi).
        if hit.magnitude > 0.3, !reduceMotion, EffectsSettings.screenShakeOn {
            shakeAmp = normalize(2.0 + 4.5 * hit.magnitude)
            shakeTravel = 0
            RDLMotion.akici(RDLMotion.reveal) { shakeTravel = 1 }
        }

        // K22 — SAYININ ÜSTÜNDE OLAY sürücüleri. Süpürme travel'ı önce
        // animasyonsuz sola park eder (RealizePop finisher'ın snap-back
        // deseni: Transaction.disablesAnimations), sonra reveal ile geçer.
        if !reduceMotion {
            if hit.tone == .heat {
                var park = Transaction()
                park.disablesAnimations = true
                withTransaction(park) { sweepTravel = -1 }
                RDLMotion.akici(RDLMotion.reveal) { sweepTravel = 1 }
            } else {
                crackOpacity = 1.0
                RDLMotion.akici(RDLMotion.arrive.delay(0.2)) { crackOpacity = 0 }
            }
        }

        // K16-b (yönetmen fikri) — kıvılcım DEĞİŞİMİN OLDUĞU YERDEN doğar:
        // sayı merkezli dizildiği için değişen uç = metnin SAĞ KENARI.
        // K21 AİM DÜZELTMESİ: genişlik artık GERÇEK ölçümden (valueTextWidth
        // — pulse anında henüz ESKİ metnin ölçüsüdür); tek-karakter payı
        // tahminle eklenir. Isıda yeni rakam sağa eklendi (+1 karakter),
        // silmede kopan rakam eski metnin sağ ucudur (ölçüm zaten o).
        let charW = normalize(28) * 0.60
        let olculenW: CGFloat = valueTextWidth > 0
            ? valueTextWidth + (hit.tone == .heat ? charW : 0)
            : CGFloat(max(formattedQuantity(new).count, 1)) * charW
        // Hedef: SON RAKAMIN MERKEZİ (ucu değil) — yarım karakter içeri.
        let unitX: CGFloat = cardWidth > 0
            ? min(0.94, 0.5 + (olculenW / 2 - charW * 0.5) / cardWidth)
            : 0.62
        // Uçan rakam glifi — bastığın/sildiğin rakamın kendisi kopar.
        let glyph = hit.tone == .heat ? new.last.map(String.init)
                                      : old.last.map(String.init)
        // K21 (yönetmen fikirleri): basamak sayısı çizgi BOYUNU, basılan
        // rakamın değeri çizgi SAYISINI sürer — efekt sayının kimliğini taşır.
        // K22 — SAYI HAYALETİ: ısıda YENİ değerin kopyası göğe süzülür
        // (değerin doğumu), silmede ÖLEN eski değer düşer.
        let ghost = formattedQuantity(hit.tone == .heat ? new : old)
        sparks.burst(
            at: CGPoint(x: unitX, y: 0.40),
            tone: hit.tone, magnitude: hit.magnitude,
            digits: max(new.count, 1),
            ghost: ghost.isEmpty ? nil : ghost,
            glyph: glyph)
        // Akış tıkı — throttle PulseHaptics'te (80ms), yazan parmak boğulmaz.
        PulseHaptics.shared.tick(magnitude: hit.magnitude)
        // Vuruş DÜNYAYA yayılır (K18-c): zemin de ısınır/donar — vizyon §1'in
        // aslı ("EKRAN ısınır"). LivingGlass bunu kendi karesinde okur.
        PulseWorld.hit(tone: hit.tone, magnitude: hit.magnitude)
    }
}

/// K22 — BUZ ÇATLAĞI: silme vuruşunda sayının üstünde beliren köşeli kırık
/// izler. Deterministik desen (her silmede aynı üç kırık — v1 sadeliği);
/// shadow/blur YOK (offscreen_census), salt stroke + dışarıdan sürülen alpha.
private struct CrackOverlay: View {
    var opacity: Double

    var body: some View {
        Canvas(rendersAsynchronously: false) { ctx, size in
            guard opacity > 0.01 else { return }
            let w = size.width, h = size.height
            var cracks = Path()
            // Üç kırık iz — cam çatlağının köşeli dili (yuvarlak yasağı).
            cracks.move(to: CGPoint(x: w * 0.22, y: h * 0.18))
            cracks.addLine(to: CGPoint(x: w * 0.34, y: h * 0.52))
            cracks.addLine(to: CGPoint(x: w * 0.28, y: h * 0.86))
            cracks.move(to: CGPoint(x: w * 0.58, y: h * 0.10))
            cracks.addLine(to: CGPoint(x: w * 0.52, y: h * 0.48))
            cracks.addLine(to: CGPoint(x: w * 0.64, y: h * 0.62))
            cracks.addLine(to: CGPoint(x: w * 0.60, y: h * 0.92))
            cracks.move(to: CGPoint(x: w * 0.80, y: h * 0.26))
            cracks.addLine(to: CGPoint(x: w * 0.74, y: h * 0.58))
            // İlk vitrin karesi dersi: 1.1px açık-mavi, parlak rakam
            // üzerinde GÖRÜNMEZ kaldı — kalınlık + koyu kontur çifti.
            ctx.stroke(
                cracks,
                with: .color(Color.readerInk.opacity(opacity * 0.9)),
                style: StrokeStyle(lineWidth: 2.8, lineCap: .square))
            ctx.stroke(
                cracks,
                with: .color(Color.pulseIceLight.opacity(opacity)),
                style: StrokeStyle(lineWidth: 1.4, lineCap: .square))
            // Kırık kavşaklarında minik beyaz parıltılar.
            for p in [CGPoint(x: w * 0.34, y: h * 0.52),
                      CGPoint(x: w * 0.52, y: h * 0.48)] {
                let s: CGFloat = 2.4
                var spark = Path()
                spark.move(to: CGPoint(x: p.x, y: p.y - s))
                spark.addLine(to: CGPoint(x: p.x + s, y: p.y))
                spark.addLine(to: CGPoint(x: p.x, y: p.y + s))
                spark.addLine(to: CGPoint(x: p.x - s, y: p.y))
                spark.closeSubpath()
                ctx.fill(spark, with: .color(.white.opacity(opacity * 0.9)))
            }
        }
    }
}

/// K20 — vuruş sarsıntısı: sönümlü çift-eksen salınım (x baskın). travel
/// 0→1 akarken sin dalgası üretir; GeometryEffect olduğu için yerleşimi
/// bozmaz, yalnız çizimi öteler. Ham withAnimation YOK — tetik RDLMotion
/// sözlüğünden (reveal) gelir.
struct PulseShake: GeometryEffect {
    var travel: CGFloat
    var amplitude: CGFloat

    var animatableData: CGFloat {
        get { travel }
        set { travel = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let decay = 1 - travel
        let dx = sin(travel * .pi * 6) * amplitude * decay
        let dy = cos(travel * .pi * 5) * amplitude * 0.35 * decay
        return ProjectionTransform(
            CGAffineTransform(translationX: dx, y: dy))
    }
}

#Preview {
    TerminalValueCard(
        valueText: "123",
        baseImageUrl: "",
        estimatedText: "123",
        quoteUnit: "P1X"
    )
}
