//
//  SKP07Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `likidite` (P07)
//
//  P07-PLAN §2 · §3 I-P07a (Dalga 1) · pilot `P07-A017-likidite.html` kare 2 (tanıma turu).
//    · `SKDefterMerdiveni` — mini merdiven: orta fiyatın altındaki alışlar, log-x. DERİNLİK çizimi, fiyat grafiği
//      değil: SwiftUI `Canvas`, LWC yok (§4 S2 · KARAR 142 yazılı istisnası «likidite merdiveni derinlik çizimi»).
//      Noktalar (x = orta fiyattan % mesafe, y = kümülatif alış VIRTUAL $) ve eksen SUNUCUNUN (S-P07 önizlemesi);
//      bileşen toplamaz, ölçek seçmez (T1) — yalnız sunucunun eksenine yerleştirir. Kesik çizgi = `TUTAR`.
//    · `SKTahminSutunu`   — bir parite sütunu (pilot `.kol`): ad · 24 saat hacmi · merdiven · ▲ TAHMİN ▼ · GERÇEK.
//      Tahmin YALNIZ `MERDIVEN` basamaklarından (▲▼ ya da grafiğe dokunuş en yakın basamağa).
//    · `SKP07SayacOrtusu` — kilitten sonra «SELLING INTO THE BOOK IN 3 → 0», 0'da ve sonuç gelmeden «READING THE
//      BOOK…» (§4 S5).
//

import SwiftUI

// MARK: - Saf çekirdek (yalnız Foundation; nöbet swiftc ile tek başına keser)

// P07-SAF:BAS
enum SKP07Saf {
    /// Kilit düğmesinin neden beklediği. Sıra pilotla aynı: OFFLINE (KARAR 97) önce, eksik tahmin sonra.
    enum Bekleme: Equatable {
        case cevrimdisi
        case eksikTahmin
    }

    /// Sayaç evresi: kilitten `dolumEnErkenMs`'e saniye sayar; 0'a varınca sonuç gelene dek «okunuyor» (P06 D1 dersi).
    enum SayacEvresi: Equatable {
        case sayiyor(Int)
        case okunuyor
    }

    /// Kilitten sonra `GET /sefer` yoklaması: 1 sn aralık, en çok bu kadar (dolum ≈ 3–5 sn); sonra oynatıcının ritmi.
    static let dolumYoklamaSiniri = 15

    /// Sunucunun log-x ekseninde `d` (%) → 0…1. Eksenin altı tabana yapışır (pilot `lx`: `max(d, 1e-3)`).
    static func xOrani(_ d: Double, xMin: Double, xMax: Double) -> Double {
        guard xMin > 0, xMax > xMin, d.isFinite else { return 0 }
        return min(1, max(0, (log10(max(d, xMin)) - log10(xMin)) / (log10(xMax) - log10(xMin))))
    }

    /// `xOrani`nın tersi: dokunuşun 0…1 konumu → % (pilot `pointerdown`).
    static func yuzdeAt(_ oran: Double, xMin: Double, xMax: Double) -> Double? {
        guard xMin > 0, xMax > xMin, oran.isFinite else { return nil }
        let o = min(1, max(0, oran))
        return pow(10, log10(xMin) + o * (log10(xMax) - log10(xMin)))
    }

    /// Kümülatif $ → 0…1 (yMax üstü tavana yapışır, pilot `Math.min(v, YMAX)`).
    static func yOrani(_ v: Double, yMax: Double) -> Double {
        guard yMax > 0, v.isFinite else { return 0 }
        return min(1, max(0, v / yMax))
    }

    /// Eksen içindeki onluk ızgara çizgileri (uçlar hariç): 0,001–10 → 0,01 · 0,1 · 1 (pilot `.01 · .1 · 1%`).
    static func izgara(xMin: Double, xMax: Double) -> [Double] {
        guard xMin > 0, xMax > xMin else { return [] }
        let a = Int(log10(xMin).rounded(.up)), b = Int(log10(xMax).rounded(.down))
        guard a <= b else { return [] }
        return (a...b).map { pow(10, Double($0)) }.filter { $0 > xMin * (1 + 1e-9) && $0 < xMax * (1 - 1e-9) }
    }

    /// Dokunulan % → log uzaklığı en küçük basamak (pilot: eşitlikte ilk basamak kalır).
    static func enYakinBasamak(_ d: Double, _ merdiven: [Double]) -> Double? {
        guard d > 0, d.isFinite, var enIyi = merdiven.first else { return nil }
        for m in merdiven where abs(log10(m / d)) < abs(log10(enIyi / d)) { enIyi = m }
        return enIyi
    }

    /// ▲ (`yon` +1) / ▼ (−1): basamaklar arasında bir adım, uçlarda durur. Tahmin yokken ilk basma ORTA basamağa
    /// iner (pilot: `MERDIVEN.indexOf(0.1)`; 13 basamakta orta = 0,1 — değer gömülmez, sunucunun dizisinin ortası).
    static func adim(_ tahmin: Double?, yon: Int, _ merdiven: [Double]) -> Double? {
        guard !merdiven.isEmpty, yon == 1 || yon == -1 else { return nil }
        let orta = merdiven.count / 2
        let i: Int
        if let t = tahmin {
            guard let j = merdiven.firstIndex(of: t) else { return merdiven[orta] }
            i = j + yon
        } else {
            i = orta
        }
        return merdiven[min(merdiven.count - 1, max(0, i))]
    }

    /// Tahmin metninin hanesi (pilot `gstr`): <0,01 → 3 · <0,1 → 2 · <1 → 1 · gerisi 0.
    static func tahminHanesi(_ g: Double) -> Int {
        g < 0.01 ? 3 : g < 0.1 ? 2 : g < 1 ? 1 : 0
    }

    /// LOCK açık mı; değilse neden. Sütunlar `sira`dan; bir paritenin defteri yoksa OFFLINE (KARAR 97).
    static func bekleme(sira: [String], tahminler: [String: Double], defterVar: Set<String>,
                        merdiven: [Double]) -> Bekleme? {
        if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }
        if sira.contains(where: { s in tahminler[s].map { !merdiven.contains($0) } ?? true }) { return .eksikTahmin }
        return nil
    }

    /// Kilit gövdesi `{tahminler: {SEMBOL: basamak}}` (Server `OyuncuKilitGovdesiSemasi`): yalnız `sira`daki
    /// pariteler, yalnız basamak değerleri; biri eksikse `nil` (gövde eksik gitmez).
    static func kilitGovdesi(sira: [String], tahminler: [String: Double], merdiven: [Double]) -> [String: Double]? {
        var g: [String: Double] = [:]
        for s in sira {
            guard let t = tahminler[s], merdiven.contains(t) else { return nil }
            g[s] = t
        }
        return g.isEmpty ? nil : g
    }

    /// Kalan ms (SUNUCU saatiyle) → sayaç evresi. Kalan > 0 → yukarı yuvarlanmış saniye (3 · 2 · 1); ≤ 0 → okunuyor.
    static func sayacEvresi(kalanMs: Double) -> SayacEvresi {
        guard kalanMs.isFinite, kalanMs > 0 else { return .okunuyor }
        return .sayiyor(Int((kalanMs / 1_000).rounded(.up)))
    }
}
// P07-SAF:SON

// MARK: - Mini merdiven

/// Pilot `mini(cv, sym)`: log-x, kümülatif alış merdiveni (`rdlVeri`), kesik `TUTAR` çizgisi ve tahmin çizgisi
/// (`rdlAmber`). `noktalar == nil` → sunucu defter vermedi: «OFFLINE» (eski defter çizilmez). Dokunuş → `dokun(%)`.
struct SKDefterMerdiveni: View {
    let noktalar: [SKTrainLikiditeOnizlemeDTO.Nokta]?
    let eksen: SKTrainLikiditeOnizlemeDTO.Eksen?
    let tutar: Double
    var tahmin: Double? = nil
    var dokun: ((Double) -> Void)? = nil

    static var yukseklik: CGFloat { normalizeHeight(86) }
    /// Alt pay: ızgara etiketleri bu şeritte (pilot `pad = 12`).
    static var altPay: CGFloat { normalizeHeight(12) }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = max(0, geo.size.height - Self.altPay)
            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    guard let e = eksen else { return }
                    for d in SKP07Saf.izgara(xMin: e.xMin, xMax: e.xMax) {
                        let x = SKP07Saf.xOrani(d, xMin: e.xMin, xMax: e.xMax) * w
                        ctx.stroke(Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: h)) },
                                   with: .color(.rdlCizgi), lineWidth: 1)
                    }
                    let yT = h - SKP07Saf.yOrani(tutar, yMax: e.yMax) * (h - 4)
                    ctx.stroke(Path { $0.move(to: CGPoint(x: 0, y: yT)); $0.addLine(to: CGPoint(x: w, y: yT)) },
                               with: .color(.rdlAmber), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    if let noktalar {
                        var p = Path()
                        p.move(to: CGPoint(x: 0, y: h))
                        var onceki = h
                        for n in noktalar {
                            let x = SKP07Saf.xOrani(n.x, xMin: e.xMin, xMax: e.xMax) * w
                            let y = h - SKP07Saf.yOrani(n.y, yMax: e.yMax) * (h - 4)
                            p.addLine(to: CGPoint(x: x, y: onceki))
                            p.addLine(to: CGPoint(x: x, y: y))
                            onceki = y
                        }
                        ctx.stroke(p, with: .color(.rdlVeri), lineWidth: 1.5)
                    }
                    if let t = tahmin {
                        let x = SKP07Saf.xOrani(t, xMin: e.xMin, xMax: e.xMax) * w
                        ctx.stroke(Path { $0.move(to: CGPoint(x: x, y: 0)); $0.addLine(to: CGPoint(x: x, y: h)) },
                                   with: .color(.rdlAmber), lineWidth: 2)
                    }
                }
                if noktalar == nil {
                    Text(verbatim: AppLocale.t("sk.train.p07.cevrimdisiKisa", value: "OFFLINE"))
                        .rdlYazi(.rozet).foregroundStyle(Color.rdlAmber).skTekSatir()
                        .padding(normalize(4))
                }
                if let e = eksen {
                    ForEach(SKP07Saf.izgara(xMin: e.xMin, xMax: e.xMax), id: \.self) { d in
                        Text(verbatim: SKSayi.yuzde(d, dil: AppLocale.paraDili, hane: SKP07Saf.tahminHanesi(d)))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            .fixedSize()
                            .position(x: SKP07Saf.xOrani(d, xMin: e.xMin, xMax: e.xMax) * w, y: h + Self.altPay / 2)
                    }
                }
            }
            .contentShape(Rectangle())
            // Konum dokunuşu (düğme değil): x → % → en yakın basamak. VoiceOver yolu sütunun ▲▼ düğmeleri; çizim gizli.
            .gesture(SpatialTapGesture(coordinateSpace: .local).onEnded { v in
                guard let dokun, let e = eksen, noktalar != nil, w > 0,
                      let d = SKP07Saf.yuzdeAt(v.location.x / w, xMin: e.xMin, xMax: e.xMax) else { return }
                SFXManager.shared.haptic(.light)
                dokun(d)
            })
        }
        .frame(height: Self.yukseklik)
        .accessibilityHidden(true)
    }
}

// MARK: - Tahmin sütunu

/// Pilot `.kol`: bir parite. `parite == nil` ya da defteri yok → merdiven OFFLINE, ▲▼ ve dokunuş kapalı.
/// `acik == false` (kilit sonrası) → tahmin görünür kalır, değişmez.
struct SKTahminSutunu: View {
    let sembol: String
    let parite: SKTrainLikiditeOnizlemeDTO.Parite?
    let eksen: SKTrainLikiditeOnizlemeDTO.Eksen?
    let tutar: Double
    let merdiven: [Double]
    let tahmin: Double?
    let acik: Bool
    let sec: (Double) -> Void

    private var defterVar: Bool { parite?.defter != nil }
    private var degisebilir: Bool { acik && defterVar }

    var body: some View {
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: 0) {
                Text(verbatim: SKIkiPlanSaf.tabanSembol(sembol)).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
                Text(verbatim: "/USDT").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            .skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p07.hacim", value: "24H VOL"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: parite?.hacim24.map { SKSanalDolar.kisa($0.usd, dil: dil) } ?? "—")
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            SKDefterMerdiveni(noktalar: parite?.defter?.merdiven, eksen: eksen, tutar: tutar, tahmin: tahmin,
                              dokun: degisebilir ? { d in
                                  if let b = SKP07Saf.enYakinBasamak(d, merdiven) { sec(b) }
                              } : nil)
            Text(verbatim: AppLocale.t("sk.train.p07.tahmin", value: "GUESS"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            adimTusu("▲", yon: 1)
            Text(verbatim: tahmin.map { SKSayi.yuzde(-$0, dil: dil, hane: SKP07Saf.tahminHanesi($0)) } ?? "?")
                .rdlYazi(.buyukDeger).monospacedDigit()
                .foregroundStyle(tahmin == nil ? Color.rdlSoluk : Color.rdlAmber)
                .frame(maxWidth: .infinity).skTekSatir()
            adimTusu("▼", yon: -1)
            Text(verbatim: AppLocale.t("sk.train.p07.gercek", value: "FILL"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity).skTekSatir()
        }
        .padding(normalize(6))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .accessibilityElement(children: .contain)
    }

    private func adimTusu(_ isaret: String, yon: Int) -> some View {
        let kose = RoundedRectangle(cornerRadius: normalize(4))
        return Button {
            SFXManager.shared.haptic(.light)
            if let b = SKP07Saf.adim(tahmin, yon: yon, merdiven) { sec(b) }
        } label: {
            Text(verbatim: isaret).rdlYazi(.rozet).foregroundStyle(Color.rdlVeri).skTekSatir()
                .rdlTusIcBoslugu(.rozet, 6)
                .frame(maxWidth: .infinity, minHeight: 32)
                .overlay(kose.stroke(Color.rdlCizgi, lineWidth: 1))
                .contentShape(kose)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(degisebilir)
        .opacity(degisebilir ? 1 : SKSegmentSecici<Int>.kilitliOpaklik)
        .accessibilityLabel(Text(verbatim: yon > 0 ? AppLocale.t("sk.train.p07.daha", value: "more")
                                                   : AppLocale.t("sk.train.p07.dahaAz", value: "less")))
    }
}

// MARK: - Sayaç örtüsü

/// Pilot `#t-sayac`: kilitten sonra satış sayacı. Hedef an sunucunun (`dolumEnErkenMs`), «şimdi» SUNUCU saati
/// (`SKTrainZaman.simdi`). 0'da sonuç gelmediyse «READING THE BOOK…» (§4 S5); sayaç 0'da donmaz.
struct SKP07SayacOrtusu: View {
    let hedefMs: Double

    var body: some View {
        // d1 D1 (P06 D1 dersi): `CountdownSchedule` bitişi CİHAZ saatinde ister, `hedefMs` sunucu anı → bitiş verilmez,
        // saniyelik kadans (P01 emsali; örtü birkaç sn yaşar). Gösterilen değer sunucu saatiyle.
        TimelineView(CountdownSchedule(deadline: nil)) { an in
            let evre = SKP07Saf.sayacEvresi(kalanMs: hedefMs - SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000)
            VStack(spacing: normalizeHeight(6)) {
                Text(verbatim: AppLocale.t("sk.train.p07.sayac", value: "SELLING INTO THE BOOK IN"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                switch evre {
                case .sayiyor(let n):
                    Text(verbatim: String(n)).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                case .okunuyor:
                    Text(verbatim: AppLocale.t("sk.train.p07.okunuyor", value: "READING THE BOOK…"))
                        .rdlYazi(.buyukDeger).foregroundStyle(Color.rdlMetin).skTekSatir()
                }
                Text(verbatim: AppLocale.t("sk.train.p07.sayacNotu", value: "The fill uses the book after your lock."))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).multilineTextAlignment(.center)
            }
            .padding(normalize(12))
            .frame(maxWidth: normalizeWidth(300))
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.opacity(0.85))
    }
}
