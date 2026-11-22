//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI
import UIKit

struct TerminalValueCard: View {
    var valueText: String
    var baseImageUrl: String?
    var baseItemCode: String? = nil
    var estimatedText: String?
    var quoteUnit: String
    /// dalga-8 (h.34): kota yumuşak para → tahmini toplam sanal $ (÷100).
    var kotaDolar: Bool = false
    var isLoading: Bool = false

    // KADEME 1 — SAYININ CANLANMASI (Taze Plan v2, K26 sonrası kürasyon):
    // yalnız sayının kendisi yaşar — artış ısıtır (amber→köz), silme buz
    // tutar; yuvarlanma YÖNLÜ (K25 canlı-uPnlBar kanonu: artışta yukarı,
    // silmede aşağı); hafif ışıma + mikro kabarma + parmak tıkları.
    // PARÇACIK YOK (kademe 2'nin işi; kakofoni yasası HUKUM K23).
    @State private var pulseTint: Color? = nil
    @State private var pulseGlow: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var rollsDown = false
    // K28 — BİRLEŞİK PLAN: kademe 2+3+4 tek bağla geri (motor K24 dilinde
    // rafta bekliyordu): uçan rakamlar + KOPMA FLAŞI (yokluk-testi kanıtlı;
    // "gidince üzüldüm") + şok çizgileri. Kıvılcım alanı + aim ölçümü:
    @StateObject private var sparks = SparkField()
    // K16-b — spawn-yerinde kıvılcım için kart genişliği (birim-x hesabı).
    @State private var cardWidth: CGFloat = 0
    // K21 — AİM: sayı metninin GERÇEK piksel genişliği (virgül hatasız).
    @State private var valueTextWidth: CGFloat = 0

    /// X60b (orkestra: "SE'de klavye açılışta tam görünmeli") — KISA EKRAN SIKLAŞMASI.
    /// SE sınıfında (güvenli yükseklik ölçeği < 0,8; SE 667 pt = 0,76) kart 178 pt idi: soluk eşya resmi GENİŞLİK
    /// ölçeğiyle (0,95) büyüyor, sayfa ise yükseklik ölçeğiyle (0,76) küçülüyordu. Numpad'in son satırı (CLEAR · 0 · ⌫)
    /// açılışta yüzen çubuğun 61 pt altında kalıyordu (kare X60-549-kare/sonra/SE-en-terminal). Kısa ekranda resim ve
    /// boşluklar MİN ölçekle kurulur; içerik (sayı · tahmin · künye) ve büyük ekranlar aynen.
    private var kisaEkran: Bool { normalizeHeight(1) < 0.8 }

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
            .frame(width: kisaEkran ? normalize(96) : normalizeWidth(136),
                   height: kisaEkran ? normalize(96) : normalizeWidth(136))
            .opacity(0.12)
            .padding(.vertical, kisaEkran ? normalizeHeight(12) : normalizeHeight(32))

            VStack {
                // Canlı binlik ayraç — bakiye/kur satırıyla AYNI en_US lehçesi
                // (formattedQuantity); vm'deki ham değer değişmez, yalnız gösterim.
                Text(formattedQuantity(valueText, dil: AppLocale.paraDili))
                    .font(.inter(normalize(24), weight: .bold))
                    .monospacedDigit()
                    // KADEME 1 — vuruş anında ısı/buz, sonra öz renge döner
                    // (vuruş dışında canlıyla AYNI koyu ton — K25 güvencesi).
                    .foregroundStyle(pulseTint ?? .rdlMetin)
                    .shadow(
                        color: (pulseTint ?? .clear).opacity(pulseGlow > 0 ? 0.55 : 0),
                        radius: pulseGlow)
                    .scaleEffect(pulseScale)
                    // KADEME 1 — YÖN (K25): artışta yukarı, silmede AŞAĞI
                    // yuvarlanır; canlıdaki uPnlBar countsDown kanonu.
                    .contentTransition(.numericText(countsDown: rollsDown))
                    // Ölü fitil ateşlendi — contentTransition animasyonsuz
                    // değişimde ÇALIŞMAZ (MerchantsCard'daki kanıt); numpad'e
                    // her dokunuş artık yuvarlanarak cevap verir.
                    .animation(RDLMotion.honest(RDLMotion.reveal), value: valueText)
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
                    let text = kotaDolar
                        ? P1XSymbol.dolar(hasEstimate ? estimatedText : "000000", dil: AppLocale.paraDili)
                        : (hasEstimate ? "\(formattedPrice(estimatedText, dil: AppLocale.paraDili)) \(quoteUnit)" : "0000.00 \(quoteUnit)")
                    let showSkeleton = isLoading || awaitingQuote

                    Text(text)
                        .font(.inter(normalize(12), weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .contentTransition(.numericText())
                        .animation(RDLMotion.honest(RDLMotion.reveal), value: text)
                        .redacted(reason: showSkeleton ? .placeholder : [])
                        .shimmering(active: showSkeleton)
                }

                // Apple 3.1.5(a) — simüle değer işareti.
                // Apple 3.1.5(a) etiketi — metin BİREBİR korunur; duruşu
                // dövülmüş künye mührüne çekildi (hairline kapsül + tracking).
                // dil-rol K9: kota Gold/ITEM iken tutar SANAL $ değildir —
                // künye ödeme biriminin adını taşır (Gold ödemeli teklif "GOLD").
                // Yumuşak parada Apple 3.1.5(a) ibaresi aynen (`simulated_kapsam`).
                Group {
                    if kotaDolar {
                        Text(AppLocale.t("sim.badge"))
                    } else {
                        Text(quoteUnit.buyukHarf(.kod))
                    }
                }
                    // X60: künye bir ROZETtir (rol tablosu `.rozet`) — ham 7 pt SE ölçeğinde 5,3 pt'ye iniyordu.
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)   // #469: künye küçülmez, sözcük bölünmez
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.rdlMetin.opacity(0.18), lineWidth: 0.5)
                    )
                    .padding(.top, normalizeHeight(4))
            }
            .padding(.vertical, kisaEkran ? normalizeHeight(28) : normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)
        // 2026-05-04 — Pro/LFA pair-card pattern parite (4 kart standalone).
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap numunesi ③ · hüküm 21.222)
        //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
        //    diye ELLE yazılmış hâli. Yorumun kendi sözü zaten "4 kart
        //    standalone parite" diyor: parite ELLE TAŞINIYORDU, kanonla
        //    değil. Şimdi tek kaynaktan geliyor — dövülmüş bizote dahil.
        .cardStyle()   // X60: dört Terminal kartı tek köşe — belirteç `RDLOlcu.kartKosesi`, ölçeksiz (547 B3 kuralı)
        // K28 — kart genişliği ölçümü (spawn birim-x'i için) + kıvılcım
        // tuvali: uçan rakamlar, kopma flaşı ve şok çizgileri bu katmanda.
        .background(GeometryReader { g in
            Color.clear.onAppear { cardWidth = g.size.width }
        })
        .overlay(SparkCanvas(field: sparks))
        // KADEME 1 — vuruş kancası: numpad'in her dokunuşu sayıya kan
        // pompalar (görsel + parmak tıkı; ses yok — K22 kararı).
        .onChange(of: valueText) { old, new in
            pulse(from: old, to: new)
        }
    }

    /// KADEME 1 vuruşu — tek atış: tint + glow + mikro ölçek yükselir,
    /// RDL sözlüğüyle söner (ham withAnimation YASAK — rdl_benimseme).
    /// Gate'ler: glow → EffectsSettings.glowOn, ölçek → reduceMotion.
    /// SIMULATED etiketi ve estimate satırı ETKİLENMEZ (Apple 3.1.5a).
    private func pulse(from old: String, to new: String) {
        // K25 — YÖN guard'dan önce atanır (eşit/sıfır geçişte son yön kalır).
        rollsDown = (Double(new) ?? 0) < (Double(old) ?? 0)
        guard let hit = ValueHeat.measure(
            old: Double(old) ?? 0, new: Double(new) ?? 0)
        else { return }
        let tint = hit.tone.color(magnitude: hit.magnitude)
        let reduceMotion = UIAccessibility.isReduceMotionEnabled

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

        // K16-b/K21/K28 — kıvılcım DEĞİŞİMİN OLDUĞU YERDEN doğar: genişlik
        // GERÇEK ölçümden (pulse anında henüz ESKİ metnin ölçüsü; ısıda +1
        // karakter payı), hedef son rakamın MERKEZİ. Motor tek burst'te
        // uçan rakamları + KOPMA FLAŞINI + şok çizgilerini üretir.
        let charW = normalize(28) * 0.60
        let olculenW: CGFloat = valueTextWidth > 0
            ? valueTextWidth + (hit.tone == .heat ? charW : 0)
            : CGFloat(max(formattedQuantity(new, dil: AppLocale.paraDili).count, 1)) * charW
        let unitX: CGFloat = cardWidth > 0
            ? min(0.94, 0.5 + (olculenW / 2 - charW * 0.5) / cardWidth)
            : 0.62
        // Uçan rakam glifi — bastığın/sildiğin rakamın kendisi kopar.
        let glyph = hit.tone == .heat ? new.last.map(String.init)
                                      : old.last.map(String.init)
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
        quoteUnit: P1XSymbol.isaret,
        kotaDolar: true
    )
}
