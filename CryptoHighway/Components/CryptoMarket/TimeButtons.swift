//
//  TimeButtons.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

// GRAFIK-ARALIGI-ETIKETI-SAF:BAS
/// Grafik aralık tuşunun ETİKETİ (sunucuya giden aralık değişmez). EN kasa konvansiyonu: gün altı küçük
/// (`1m` · `1h`), gün ve üstü BÜYÜK (`1D` · `1W`). TR (KARAR 58 d · Brif KUYRUK-549): süre birimi
/// SN · DK · SA · GÜN, tek harf yok; Train emsali `SKTrainZaman.aralik` (`15DK` · `1SA`). `7D` → TR `7GÜN`
/// (sunucunun gerçeği), ay `AY`. Tanınmayan biçim olduğu gibi kalır (uydurma çeviri yok). TR Onay 215 ✅.
/// Nöbet: `tools/i18n/tr_zaman_birimi_guard.py`.
enum GrafikAraligiEtiketi {
    static func displayLabel(for interval: String, tr: Bool) -> String {
        if !tr {
            switch interval {
            case "7D": return "1W"
            default: return interval
            }
        }
        if interval == "7D" { return "7GÜN" }
        guard let birim = interval.last, let n = Int(interval.dropLast()) else { return interval }
        switch birim {
        case "m": return "\(n)DK"
        case "h": return "\(n)SA"
        case "D": return "\(n)GÜN"
        case "M": return "\(n)AY"
        default: return interval
        }
    }
}
// GRAFIK-ARALIGI-ETIKETI-SAF:SON

/// K163 (a)+(b) · çipin ÇEVRESİNDEKİ BOŞ alan (pt), çağıran ekran kendi yerleşiminden yazar (üstteki ve alttaki komşuya
/// kadar olan aralık). Görünmez dokunma hücresi (44 × 44) yalnız bu boşluğa taşar, komşunun dokunuşunu çalmaz; boşluk
/// yetmezse o ekranda satır yükselir (en az `dokunmaTabani − ust − alt`). Çevresi bilinmeyen yer (`.yok`): taşma yok,
/// satır hücrenin boyunu alır.
struct AralikKomsuPayi: Equatable {
    var ust: CGFloat
    var alt: CGFloat
    static let yok = AralikKomsuPayi(ust: 0, alt: 0)
}

/// X417 — aralık çip satırının doğal eni (`TimeButtons` yazar, `TimeSelect` okur).
struct AralikSatiriDogalEni: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

struct TimeButtons: View {
    @Binding var intervals: Set<String>
    @Binding var selectedTime: String
    var moreAction: (() -> Void)? = nil
    var onAnyTap: () -> Void = {}
    /// K163 (b): çipin üstündeki / altındaki boş alan — hücre oraya taşar, ötesine geçmez.
    var komsuPayi: AralikKomsuPayi = .yok

    // Doktrin-accent: seçili zaman chip'i kuşanılan doktrinin rengine bürünür.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandTunes500 }

    // 🔴 ELLE YAZILMIŞ SIRA KALDIRILDI (2026-09-15, zincir sınaması).
    //    Eski dizi 15 aralık sayıyordu; sunucu bunların yalnız 7'sini
    //    tanıyor. `5m` · `15m` · `30m` · `2h` · `4h` · `6h` · `12h` · `1W`
    //    sunucuda KARŞILIKSIZ ve sessizce 1 günlük grafiğe düşüyordu.
    //    Tek kaynak: `MarketIntervals.bilinen`.
    private let order = MarketIntervals.bilinen

    /// Display labels: 1s → "Time", ALL → "All", aralıklar `GrafikAraligiEtiketi` (EN 7D → "1W"; TR 1DK · 1SA · 1GÜN).
    /// Görsel tur 2 — kasa konvansiyonu: intraday küçük (1m), gün ve üstü
    /// BÜYÜK (1D, 1W); "1w" ailedeki tek küçük-kasa jetondu. Server hâlâ "7D"
    /// alır, yalnız kullanıcı yüzü değişir. "Time"/"All" String parametreli
    /// Text'te lokalize olmuyordu → NSLocalizedString (anahtarlar mevcut:
    /// "Time"="Süre", "All"="Tümü").
    private func displayLabel(for interval: String) -> String {
        switch interval {
        case "1s": return AppLocale.t("Time")
        case "ALL": return AppLocale.t("All")
        default: return GrafikAraligiEtiketi.displayLabel(for: interval, tr: AppLocale.paraDili == .tr)
        }
    }

    private var visible: [String] {
        // ⚠ Eski varsayılan `4h` içeriyordu — sunucunun BİLMEDİĞİ bir aralık.
        //   Yani hiçbir ekran bir şey seçmese bile beş düğmeden biri yalandı.
        let chosen = intervals.isEmpty ? MarketIntervals.varsayilan : intervals
        return order.filter { chosen.contains($0) }
    }

    // ═══ K163 (a)+(b) · DOKUNMA HÜCRESİ (DERSLER KARAR 163, 2026-11-16) ═══════════════════════════════════════
    // Çizilen çip AYNI (yazı, iç boşluk, zemin, renk; X305 şekli); her çipin dokunma hücresi ≥ 44 × 44 pt, ölçeksiz
    // (`RDLOlcu.dokunmaTabani`; emsal X60-550 `ProfileHeader.swift`: görünüm aynı, alan büyür). Yerleşim çizilen çipin
    // boyunu korur (gizli ölçü satırı); hücre satırı onun üstüne biner ve `komsuPayi` boşluğuna taşar. Yatay kaydırma
    // (`ScrollView`) kendi sınırı dışındaki dokunuşu almadığı için kaydırmanın KENDİSİ 44 pt boydadır. İlk çipin
    // hücresi sola taşar (`ilkTasma`): çizilen ilk çip eski yerinde kalır.
    private var hucre: CGFloat { RDLOlcu.dokunmaTabani }
    /// Çizilen çipin ölçülen boyu (gizli ölçü satırından; ölçülene dek 0).
    @State private var cipBoyu: CGFloat = 0
    /// İlk çipin hücresinin çizilen çipin solundaki taşması.
    @State private var ilkTasma: CGFloat = 0
    /// Satırın yerleşim boyu: çip boyu, boşluk yetmezse hücreye yetecek kadar yüksek.
    private var satirBoyu: CGFloat { max(cipBoyu, hucre - komsuPayi.ust - komsuPayi.alt) }
    /// Hücre merkezinin çip merkezine göre dikey kayması (+ aşağı): en az kayma, üst ve alt boşluk içinde.
    private var kayma: CGFloat {
        let h = satirBoyu
        let enAz = hucre / 2 - h / 2 - komsuPayi.ust
        let enCok = h / 2 + komsuPayi.alt - hucre / 2
        return min(max(0, enAz), enCok)
    }

    /// Çip yazısı — çizilen çip ve gizli ölçü satırı AYNI yazıyı kullanır (ölçü = çizim).
    private static func cipYazisi(_ yazi: Text, secili: Bool) -> Text {
        yazi.font(.inter(normalize(11), weight: secili ? .semibold : .regular))
    }

    var body: some View {
        // Ölçü satırı (görünmez, erişilebilirlikte yok): yerleşimin boyu çizilen çipin boyudur.
        Self.cipYazisi(Text(verbatim: "1D"), secili: true)
            .padding(.vertical, normalizeHeight(2))
            .hidden()
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cipBoyu = $0 }
            .frame(maxWidth: .infinity, minHeight: satirBoyu)
            .overlay {
                HStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 0) {
                            ForEach(Array(visible.enumerated()), id: \.element) { sira, time in
                                // B · SEÇİM — zaman aralığı.
                                Button {
                                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                    selectedTime = time
                                    onAnyTap()
                                } label: {
                                    Self.cipYazisi(Text(displayLabel(for: time)), secili: selectedTime == time)
                                        .padding(.vertical, normalizeHeight(2))
                                        .padding(.horizontal, normalizeWidth(6))
                                        .background(
                                            RoundedRectangle(cornerRadius: normalize(6))
                                                .foregroundStyle(selectedTime == time ? accent.opacity(0.14) : .clear)
                                        )
                                        // X305 (TF 2017): seçili olmayan çipin zemini `.clear` — dokunulamaz; dokunma alanı yalnız
                                        // yazının kutusuydu (EN «All» 11,7 × 12,3 pt, XCUITest ağacı). Çizilen çipin tamamı dokunulur.
                                        .contentShape(RoundedRectangle(cornerRadius: normalize(6)))
                                        .foregroundStyle(selectedTime == time ? accent : Color.rdlSolukIkincil)
                                        .onGeometryChange(for: CGFloat.self) { max(0, (RDLOlcu.dokunmaTabani - $0.size.width) / 2) } action: {
                                            if sira == 0 { ilkTasma = $0 }
                                        }
                                        // K163: çizilen çip satırın ortasında kalır; hücre (44 × 44) onun çevresinde.
                                        .offset(y: -kayma)
                                        .frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                                // K163 kanıtı: seçili çip VoiceOver'da «seçili» duyurulur; XCUITest kenar dokunuşunu bundan okur.
                                .accessibilityAddTraits(selectedTime == time ? .isSelected : [])
                            }
                        }
                        // X417: çip satırının DOĞAL eni (kaydırmanın içinde kısıtsız) — `TimeSelect` iz kodunu yanına mı altına
                        // mı koyacağını bununla ölçer. Çizim aynı.
                        .background(GeometryReader { g in
                            Color.clear.preference(key: AralikSatiriDogalEni.self, value: g.size.width)
                        })
                    }
                    .frame(height: RDLOlcu.dokunmaTabani)
                    .padding(.leading, -ilkTasma)

                    Spacer()
                }
                .padding(kayma > 0 ? .top : .bottom, 2 * abs(kayma))
            }
    }
}

#Preview {
    @Previewable @State var intervals: Set<String> = ["1m","1h","4h","1D"]
    @Previewable @State var selectedTime: String = "1s"
    ZStack{
        Color.rdlDerinlik.ignoresSafeArea()
        TimeButtons(intervals: $intervals, selectedTime: $selectedTime)
            .padding(.leading, normalizeWidth(16))
            .padding(.trailing, normalizeWidth(64))
            .padding(.top, normalizeHeight(32))
    }
}
