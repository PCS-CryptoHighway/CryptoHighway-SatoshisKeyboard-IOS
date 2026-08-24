//
//  DoctrineAtmosphere.swift
//  CryptoHighway
//
//  Doktrin DÜNYASININ hafif, tüm-sayfa versiyonu (kullanıcı: "LFA sayfasındaki
//  görsel+renk dönüşümünü tüm sayfalarda aktifleştir"). Her sayfanın ZEMİNİ
//  kuşandığın doktrinin renk-dünyasına döner — chrome/UI authentic cyan kalır
//  (okunur), ama ATMOSFER senin doktrinin: Still Dōjō altın / Storm cyan /
//  Forge turuncu. Doktrin değişince tüm oyunun havası dönüşür.
//
//  Perf: FocusChamberEnvironment'ın aksine STATİK — repeatForever/particle/motif
//  YOK (StarfieldBackdrop dersi: çok yüzey × animasyon = donma). Yalnız doktrin
//  renk-derecelendirmesi + ölçülü accent glow + vinyet. Tam yaşayan dünya LFA
//  KALBİNDE kalır. Kuşanılmamışsa nötr colorTabBar (mevcut görünüm birebir).
//  allowsHitTesting(false) — içerik/scroll'a temassız.
//

import SwiftUI

struct DoctrineAtmosphere: View {
    /// Geriye-uyumluluk için kabul edilir ama KULLANILMAZ — atmosfer artık
    /// identityAmbienceLine'ı REAKTİF okur (@AppStorage). Böylece doktrin
    /// değişince/TEMİZLENİNCE tüm ekranların atmosferi ANINDA güncellenir
    /// (kullanıcı: item çıkarınca eski doktrin teması takılı kalıyordu —
    /// imperatif okuma re-render'a kadar güncellenmiyordu).
    var worn: IdentitySet? = nil
    /// Atmosfer yoğunluğu — data-yoğun sayfalarda daha sakin (0.6), hero
    /// sayfalarda tam (1.0). Okunabilirlik için ayarlanabilir.
    ///
    /// ⚠️ ÖLÇÜLDÜ 2026-08-24 — **PARAMETRE PRATİKTE ÖLÜ.**
    /// `DoctrineAtmosphere(` çağrısı: **87** · `intensity:` geçiren: **2**
    /// (`ThresholdBackdrop` 0.85 · `Market` 0.6 — ve `Market.swift` zaten
    /// mühürlü ölü yüzey). Yani %97,7 çağrı varsayılan `1.0`'da; "atmosfer
    /// şiddeti" diye bir eksen kodda **var görünüyor, yok**.
    ///
    /// 🔴 BU TURDA DAVRANIŞ DEĞİŞTİRİLMEDİ, YALNIZ ÖLÇÜLDÜ. Sebebi:
    /// bir "mastery → intensity" ekseni açmak (Ryu #12 `PathMastery`) **85
    /// çağrı yerine dokunmak** demektir ve o ayrı bir dalgadır. Kapsamı
    /// ölçmeden bir eksen açmak, ölçmek değildir.
    ///
    /// 🔓 EKSEN AÇILIRSA ÖN KOŞUL: önce hangi yüzeyin hangi şiddeti hak
    /// ettiği YAZILI olmalı (hero/oda/şerit ↔ 1.0/0.7/0.4 gibi), sonra 85
    /// çağrı yeri tek turda hizalanmalı. Parça parça geçiş, aynı ekranda iki
    /// farklı şiddet üretir — bu, kaldırmaktan kötüdür.
    var intensity: CGFloat = 1.0
    /// Kenar vinyeti — full-screen zeminde derinlik verir AMA ince şerit/panel
    /// (sticky sekme başlığı gibi) zeminlerinde kararan köşeler "yamalı kutu"
    /// gibi görünür. Bounded şeritlerde false geç: gradyan + accent glow (görünür
    /// tema) kalır, vinyet-kutusu gitmez.
    var showVignette: Bool = true

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var activeWorn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let worn = activeWorn {
                    let c = Self.palette(worn)
                    // 1) Doktrin renk-derecelendirmesi (dünyanın rengi — doygun).
                    LinearGradient(
                        colors: [c.top, c.mid, c.bottom],
                        startPoint: .top, endPoint: .bottom
                    )
                    // 2) BASKIN accent glow — üstten güçlü (dünyanın ışığı).
                    RadialGradient(
                        colors: [c.accent.opacity(0.22 * intensity), c.accent.opacity(0.07 * intensity), .clear],
                        center: .top,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height) * 0.8
                    )
                    // 3) Tam-ekran accent WASH — doktrin rengi HER YERDE hissedilir
                    //    (kullanıcı: "atmosfer her yerde baskın olsun").
                    c.accent.opacity(0.07 * intensity)
                        .blendMode(.plusLighter)
                    // 4) İkinci glow — alt köşe (derinlik + doktrin baskınlığı).
                    RadialGradient(
                        colors: [c.accent.opacity(0.10 * intensity), .clear],
                        center: .bottomTrailing,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height) * 0.6
                    )
                    // 5) Kenar vinyet — içeriği merkeze toplar. Bounded şeritlerde
                    //    (showVignette=false) atlanır: kararan köşeler kutu yapar.
                    if showVignette {
                        RadialGradient(
                            colors: [.clear, .clear, Color.black.opacity(0.38 * intensity)],
                            center: .center,
                            startRadius: min(geo.size.width, geo.size.height) * 0.3,
                            endRadius: max(geo.size.width, geo.size.height) * 0.85
                        )
                    }
                } else {
                    Color.colorTabBar
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // Doktrin dünya renkleri (FocusChamberEnvironment WorldConfig ile aynı damar).
    static func palette(_ set: IdentitySet) -> (top: Color, mid: Color, bottom: Color, accent: Color) {
        switch set {
        case .bushido: // Still Dōjō — sıcak altın
            return (Color(hex: "0C0800"), Color(hex: "1E1305"), Color(hex: "060400"), set.accent)
        case .tempest: // Storm — yüklü cyan
            return (Color(hex: "00070C"), Color(hex: "05141F"), Color(hex: "00050C"), set.accent)
        case .tetsu: // Forge — molten turuncu
            return (Color(hex: "0C0400"), Color(hex: "1E0C06"), Color(hex: "160600"), set.accent)
        }
    }
}

/// Sticky bar/şerit zemini — doktrin dünyasının DÜZ orta tonu (gradyan/glow/
/// vignette YOK). İnce sticky şeritte tam-atmosfer accent-glow'u ortada leke
/// yapıyor, `.ultraThinMaterial` ise koyu temada açık-gri "ucuz" bant oluyor.
/// Bu düz koyu doktrin tonu, sayfanın atmosfer zemininin o bölgedeki tonuyla
/// KAYNAŞIR → şerit görünmez olur, yalnız pill + seçili chip premium eleman
/// olarak kalır (merchant filtresi hissi). Opak → sticky scroll-altını gizler.
/// Worn yoksa nötr colorTabBar. Reaktif (@AppStorage) — doktrin değişince döner.
struct DoctrineBarTint: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    var body: some View {
        if let worn = IdentitySet(rawValue: wornRaw) {
            let c = DoctrineAtmosphere.palette(worn)
            ZStack {
                // Tab şeridi sayfada mid↔bottom arası bölgede → ikisinin ortalaması
                // en iyi kaynaşmayı verir (leke/band olmadan görünmez).
                c.bottom
                c.mid.opacity(0.5)
                c.accent.opacity(0.05).blendMode(.plusLighter)  // atmosfer wash'i eşle
            }
        } else {
            Color.colorTabBar
        }
    }
}
