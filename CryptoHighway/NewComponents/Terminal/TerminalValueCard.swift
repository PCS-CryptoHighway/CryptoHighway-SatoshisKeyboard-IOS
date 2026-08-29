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
    // K23 — İLK VAY'A DÖNÜŞ: sarsıntı/süpürme/çatlak state'leri söküldü
    // (kakofoni yasası — HUKUM K23). Vuruş dili K18 çekirdeğidir.
    // K16-b — spawn-yerinde kıvılcım için kart genişliği (birim-x hesabı).
    @State private var cardWidth: CGFloat = 0
    // K21 — AİM DÜZELTMESİ (yönetmen buldu: "basamak arttıkça aim kayıyor"):
    // spawn-x tahmini (0.60em × karakter) virgüllerde şaşıyor ve hata
    // basamakla birikiyordu. Artık sayı metninin GERÇEK piksel genişliği
    // ölçülür; tahmin yalnız tek-karakter payında yaşar.
    @State private var valueTextWidth: CGFloat = 0
    // K25 — YÖN (yönetmen: "eksiltirken eksilme yönünde, artırırken artırma
    // yönünde"): sayının yuvarlanması yönsüzdü; canlıdaki uPnlBar kanonu
    // (numericText countsDown) Terminal sayısına uygulanır.
    @State private var rollsDown = false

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
                    // K25 — canlı uPnlBar kanonu: artışta YUKARI, silmede
                    // AŞAĞI yuvarlanır (yön hüküm gereği; canlı davranışı
                    // yok edilmedi, yön EKLENDİ).
                    .contentTransition(.numericText(countsDown: rollsDown))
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
        // K25 — YÖN önce atanır (guard'dan önce: eşit/sıfır geçişlerde bile
        // son bilinen yön doğru kalır); contentTransition bu turda okur.
        rollsDown = (Double(new) ?? 0) < (Double(old) ?? 0)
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

        // K23 — sarsıntı + sayı-üstü olay sürücüleri SÖKÜLDÜ (kakofoni
        // yasası): vuruşun tüm cevabı yukarıdaki canlanma + aşağıdaki
        // uçan rakamlar + tıktır. Az öğe, okunur an.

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
        // K24 — flaş + şok çizgileri geri (hüküm sözlüğü dersi); basamak
        // çizgi boyunu sürer (K21 yönetmen fikri).
        sparks.burst(
            at: CGPoint(x: unitX, y: 0.40),
            tone: hit.tone, magnitude: hit.magnitude,
            digits: max(new.count, 1),
            glyph: glyph)
        // Akış tıkı — throttle PulseHaptics'te (80ms), yazan parmak boğulmaz.
        PulseHaptics.shared.tick(magnitude: hit.magnitude)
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
