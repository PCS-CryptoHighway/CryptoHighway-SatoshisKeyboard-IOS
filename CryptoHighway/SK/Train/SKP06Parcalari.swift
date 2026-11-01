//
//  SKP06Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06 · P14 ortak payı)
//
//  P06-PLAN §2 · §3 I-P06a. Bileşen adları P06'ya gömülmez (§3 «P14 ortak kalıp payı»): plan adları
//  sunucunun anahtarıdır (`now` · `spread`).
//    · `SKSegmentSecici`  — kurulumun segment grupları (pilot `.seg`); değerler sunucu sabitinden.
//    · `SKIkiPlanTablosu` — iki planın yan yana tablosu (pilot `.kg`); kare 3 canlı, kare 4 karne satırları.
//      Hücreler ÇAĞIRANIN biçimlediği dizelerdir; bileşen hesap yapmaz (KARAR 61).
//    · `SKIkiPlanKosuGrafigi` — koşu grafiği: fiyat yolu çizgi (`SKTrainGrafigi.seri = .cizgi`, KARAR 142
//      yazılı istisnası) + iki ortalama çizgisi + parça noktaları. Aralık ve başlangıç sunucudan (S1).
//  Renk rolü (P06-PLAN §4 S3): karşılaştırma planı «HEPSİ ŞİMDİ» `rdlMenekse`, parçalı `rdlVeri`.
//

import SwiftUI

// MARK: - Plan rolü

/// Sunucunun plan anahtarı → ad ve rol rengi. Başka yerde kullanılmaz (yalnız iki planlı dersler).
enum SKIkiPlan: String, CaseIterable, Identifiable {
    case now
    case spread

    var id: String { rawValue }

    var ad: String {
        switch self {
        case .now: return AppLocale.t("sk.train.ikiplan.simdi", value: "ALL NOW")
        case .spread: return AppLocale.t("sk.train.ikiplan.parcali", value: "SPREAD")
        }
    }

    /// «Karşılaştırma planı» rolü (§4 S3): tema jetonu `rdlMenekse` (= brandPurple, Keyboard kimliğiyle ortak);
    /// rol defteri temiz kalsın diye adlandırılmış takma ad — tema değişmez.
    static var karsilastirmaRengi: Color { .rdlMenekse }

    var renk: Color {
        switch self {
        case .now: return Self.karsilastirmaRengi
        case .spread: return .rdlVeri
        }
    }
}

// MARK: - Segment seçici

/// Pilot `.seg`: eşit genişlikte seçim çipleri; seçili = vurgu kenarı. `alt` = küçük ikinci satır (canlı fiyat).
struct SKSegmentSecici<Deger: Hashable>: View {
    /// Pilot `.seg button:disabled{opacity:.55}` (P06-Y012:17): kilitli grup görünür biçimde kilitli.
    static var kilitliOpaklik: Double { 0.55 }

    struct Oge: Identifiable {
        let deger: Deger
        let ad: String
        var alt: String? = nil
        var id: Deger { deger }
    }

    let ogeler: [Oge]
    let secili: Deger?
    var acik: Bool = true
    let sec: (Deger) -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(ogeler) { o in
                let s = o.deger == secili
                let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                Button {
                    SFXManager.shared.haptic(.light)
                    sec(o.deger)
                } label: {
                    VStack(spacing: normalizeHeight(4)) {
                        Text(verbatim: o.ad)
                            .rdlYazi(.dugme)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(s ? Color.rdlVurgu : Color.rdlMetin)
                        if let alt = o.alt {
                            Text(verbatim: alt)
                                .rdlYazi(.etiket)
                                .monospacedDigit()
                                .skTekSatir()
                                .foregroundStyle(Color.rdlSoluk)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(s ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
                    .overlay(kose.stroke(s ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: s ? 2 : 1))
                    .contentShape(kose)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(acik)
                .opacity(acik ? 1 : Self.kilitliOpaklik)
                .accessibilityAddTraits(s ? .isSelected : [])
            }
        }
    }
}

// MARK: - İki plan tablosu

/// Pilot `.kg` ızgarası: etiket | HEPSİ ŞİMDİ | PARÇALI. Hücreler hazır dizedir (DTO'dan biçimlenmiş);
/// boş değer «—». `secim` = oyuncunun işaretlediği plan (PICK rozeti o sütunda).
struct SKIkiPlanTablosu: View {
    struct Satir: Identifiable, Equatable {
        let etiket: String
        let simdi: String
        let parcali: String
        var simdiRengi: Color = .rdlMetin
        var parcaliRengi: Color = .rdlMetin
        var id: String { etiket }
    }

    let satirlar: [Satir]
    var secim: SKIkiPlan? = nil

    var body: some View {
        Grid(alignment: .trailing, horizontalSpacing: normalizeWidth(10), verticalSpacing: normalizeHeight(6)) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                ForEach(SKIkiPlan.allCases) { p in
                    Text(verbatim: p.ad).rdlYazi(.rozet).foregroundStyle(p.renk).skTekSatir()
                }
            }
            if let secim {
                GridRow {
                    Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                    ForEach(SKIkiPlan.allCases) { p in
                        if p == secim {
                            SKRozet(metin: AppLocale.t("sk.train.ikiplan.secimin", value: "YOUR PICK"), renk: .rdlVurgu)
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
            ForEach(satirlar) { s in
                GridRow {
                    Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)
                        .gridColumnAlignment(.leading).skTekSatir()
                    Text(verbatim: s.simdi).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(s.simdiRengi).skTekSatir()
                    Text(verbatim: s.parcali).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(s.parcaliRengi).skTekSatir()
                }
            }
        }
    }
}

// MARK: - Koşu grafiği

/// Pilot «BAŞTAN BERİ»: fiyat yolu (çizgi) + iki planın ortalama çizgisi + parça noktaları. Ortalamalar ve
/// noktalar sunucunun görünür durumundan (S-P06); aralık sunucunun seçtiği yol aralığı (S1) — istemci seçmez.
struct SKIkiPlanKosuGrafigi: View {
    let sembol: String
    /// Sunucunun yol aralığı (`1m` · `5m` · `15m` · `1h`); `nil` = kaynak yok, grafik çizilmez.
    let aralik: String?
    var simdiOrtalama: Double? = nil
    var parcaliOrtalama: Double? = nil
    var parcalar: [SKTrainNoktasi] = []

    var body: some View {
        SKTrainGrafigi(sembol: sembol, aralik: aralik, cizgiler: cizgiler, noktalar: parcalar, seri: .cizgi)
    }

    private var cizgiler: [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        if let f = simdiOrtalama {
            c.append(SKFiyatCizgisi(id: "ikiplan.simdi", fiyat: f, renkHex: Self.menekseHex, stil: .duz, baslik: SKIkiPlan.now.ad))
        }
        if let f = parcaliOrtalama {
            c.append(SKFiyatCizgisi(id: "ikiplan.parcali", fiyat: f, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.ikiplan.parcaliOrt", value: "SPREAD AVG")))
        }
        return c
    }

    /// `rdlMenekse`nin hex'i (fiyat çizgisi köprüsü hex ister; `SKTemaHex` biçimiyle `#` önekli).
    @MainActor private static var menekseHex: String {
        let h = TemaYonetici.palet.menekse
        return h.hasPrefix("#") ? h : "#" + h
    }
}

#if DEBUG
// MÜHÜR 2026-11-01 — `SKIkiPlanTablosu` ve `SKIkiPlanKosuGrafigi` P06-PLAN Dalga 1 iskeletidir: kare 3 (canlı sefer)
// ve kare 4 (karne) Dalga 2'de sunucunun `gorunurDurum`u (S-P06) inince bağlanır; o güne dek yalnız bu önizlemeden doğar.
/// Önizleme verisi (yalnız Xcode önizlemesi; ürün yolu çizmez). Dalga 2'de satırlar `gorunurDurum`dan.
#Preview("İki plan tablosu") {
    let dil = AppLocale.paraDili
    SKIkiPlanTablosu(satirlar: [
        .init(etiket: "AVG + FEE", simdi: SKSanalDolar.metin(64_264.20, dil: dil), parcali: SKSanalDolar.metin(62_903.77, dil: dil)),
        .init(etiket: "BTC", simdi: "0.077803", parcali: "0.079489"),
        .init(etiket: "NET P/L", simdi: SKSanalDolar.pnl(-163.95, dil: dil), parcali: SKSanalDolar.pnl(-54.92, dil: dil),
              simdiRengi: .rdlZarar, parcaliRengi: .rdlZarar),
    ], secim: .spread)
    .padding()
    .background(Color.rdlZemin)
}

#Preview("Koşu grafiği") {
    SKIkiPlanKosuGrafigi(sembol: "BTC", aralik: nil)
}
#endif
