//
//  Probabilities.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct Probabilities: View {
    @EnvironmentObject var signalVM: SignalViewModel

    /// Makro hükmü — kartın kendi ölçek çizgilerinden türer, sabit değil.
    static func macroVerdictKey(_ mtpi: Double) -> String {
        if mtpi >= 0.5 { return "signal.macro.positive" }
        if mtpi > 0 { return "signal.macro.moderatelyPositive" }
        if mtpi == 0 { return "signal.macro.neutral" }
        if mtpi > -0.5 { return "signal.macro.moderatelyNegative" }
        return "signal.macro.negative"
    }

    /// X251 · veri yokken sayı/hüküm UYDURULMAZ: değer `nil` ise «—».
    static let veriYok = "—"
    static func makroHukmu(_ mtpi: Double?) -> String {
        guard let mtpi else { return veriYok }
        return AppLocale.t(macroVerdictKey(mtpi))
    }
    static func endeksMetni(_ deger: Double?) -> String {
        guard let deger else { return veriYok }
        return SKSayi.sayi(deger, hane: 2, dil: AppLocale.paraDili)   // B43 · X289: endeks ±1,00, fiyat değil
    }
    // UFUK-DIZILIM:BAS
    /// Onay 294 · 1.g (A) — üç ufuk kartı (Makro · Orta · Uzun) aynı roldeki yan yana kardeş kutulardır. Onay 292
    /// kalem 5 kalıbı (emsal `LongShortSheet.tutarVeLimitKutulari`): yan yana, eşit üçte bir, başlıklar ORTAK oranla
    /// var olan şerit merdiveninde (1 · 0,92 · 0,84 · 0,76); 0,76'da da sığmazsa alt alta (tam genişlik) aynı merdiven;
    /// son çare alt alta + `asgariOlcek`. Tetik ölçümdür, boy adı değil: `ViewThatFits` adayın İDEAL genişliğini ölçer
    /// (yan yana = üç kartın ideal toplamı + aralık; başlık ve en uzun etiket sözcüğü sığmazsa yan yana elenir).
    /// Makro başlığın kendi `minimumScaleFactor(0.6)`sı kalktı: üç başlık her dizilimde aynı oran.
    /// Adaylar AÇIK yazılır (aynı kimlikli `ForEach` `ViewThatFits`te çöküyordu, `LongShortSheet` notu).
    var body: some View {
        let b = SKMetinSozlesmesi.seritBasamaklari
        ViewThatFits(in: .horizontal) {
            yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])
            altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])
            altAlta(1, olcekli: true)
        }
    }

    /// Yan yana — bugünkü dağılım (`HStack`, aralık 8): halka kartları halkayı (sabit 88 pt) taşıyacak kadar, makro kart
    /// kalanı. Ölçüldü (cihaz, EN · L · 402 pt): eşit üçte bir (`SKEsitIkiliDuzen`) halka kartını 117,7 pt'ye sıkıştırdı,
    /// halka + pay 122,8 pt'ye taştı, son kart ekranın sağından kesildi (`ara/en-L-signal-esit-ucte-bir-tasma.png`).
    /// Karar ideali = kartların ideal toplamı + aralık (halka ideale girmez, etiketler en uzun sözcükle).
    private func yanYana(_ oran: CGFloat) -> some View {
        HStack(spacing: 8) {
            makroKarti(oran)
            ortaKarti(oran)
            uzunKarti(oran)
        }
    }

    /// Alt alta, tam genişlik, üç kart aynı oranla; `olcekli` yalnız son çarede (kart metinleri `asgariOlcek`e dek).
    private func altAlta(_ oran: CGFloat, olcekli: Bool = false) -> some View {
        VStack(spacing: 8) {
            makroKarti(oran).minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)
            ortaKarti(oran).minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)
            uzunKarti(oran).minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)
        }
    }
    // UFUK-DIZILIM:SON

    /// Makro Ortam kartı (MTPI çubuğu).
    private func makroKarti(_ baslikOlcegi: CGFloat) -> some View {
            VStack {
                Text("Macro\nEnvironment")
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity)
                    
                
                // 🔴 SABİT KODLU PİYASA HÜKMÜ (2026-08-12).
                // Bu satır HER ZAMAN "Moderately Positive" basıyordu; hemen
                // altındaki bar ise gerçek veriden türüyor (`mtpiValue`,
                // renk `clamped >= 0 ? .colorPrimary1 : .colorError`).
                // mtpi negatifken oyuncu KIRMIZI bir barla "Moderately
                // Positive" yazısını yan yana görüyordu — aynı kartın iki
                // duyusu birbirini yalanlıyordu. Bu bir piyasa hükmüdür ve
                // karşılığı kodda yoktu (Authenticity yasa-1).
                //
                // Eşikler UYDURULMADI: kartın KENDİ ekranda yazdığı ölçek
                // çizgileri kullanıldı (1.0 / 0.5 / 0 / -0.5 / -1.0) ve işaret
                // barın renk kuralıyla birebir aynı.
                // X251: veri yokken hüküm YOK — «Nötr» 0'dan türeyen bir iddiaydı; «—».
                Text(verbatim: Self.makroHukmu(signalVM.signalData?.mtpiValue))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .skSozcukIdeali(Self.makroHukmu(signalVM.signalData?.mtpiValue))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
                    .padding(.vertical, normalizeHeight(16))

                ZStack {
                    // FIX (audit MEDIUM): kullanılmayan iki 'let _ =' map01ToRing hesabı
                    // (ölü kod) kaldırıldı. Bu panelin barı aşağıda mtpi'den türetiliyor.
                    let mtpi = signalVM.signalData?.mtpiValue ?? 0
                    HStack {
                        VStack(spacing: normalizeHeight(12)){
                            Text(verbatim: SKSayi.sayi(1.0, hane: 1, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).skTekSatir()
                            Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).skTekSatir()
                            Text("0")
                                .rdlYazi(.satirMetni).skTekSatir()
                            Text(verbatim: SKSayi.sayi(-0.5, hane: 1, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).skTekSatir()
                            Text(verbatim: SKSayi.sayi(-1.0, hane: 1, dil: AppLocale.paraDili))
                                .rdlYazi(.satirMetni).skTekSatir()
                        }
                        
                        Spacer()

                        GeometryReader { geo in
                            let h = geo.size.height
                            let clamped = max(-1.0, min(1.0, mtpi))
                            let fillH = max(CGFloat(abs(clamped)) * (h / 2), 0)
                            let fillColor: Color = clamped >= 0 ? Color.rdlKazancCH : Color.rdlZararCH
                            let yOffset: CGFloat = clamped >= 0 ? (h / 2 - fillH) : (h / 2)

                            ZStack(alignment: .top) {
                                // 🔴 AYNI ÇUBUĞUN OLUĞU İLE DOLGUSU AYRI
                                // YARIÇAP TAŞIYORDU (2026-09-14, G6 ölçümü):
                                // oluk 3, dolgu 6. Dolgu oluğun İÇİNDE oturur;
                                // iki farklı yuvarlama, dolgunun köşelerinin
                                // oluktan TAŞMASI demektir. Oluk dolguya
                                // eşitlendi — kap dilinin en küçük birimi bile
                                // kendi içinde tutarlı olmalı.
                                //
                                // ⚠ VE BU, KUYRUĞUN TAMAMININ KUSUR OLMADIĞINI
                                //   GÖSTEREN ÖLÇÜMDE BULUNDU: `3` başka iki
                                //   yerde DOĞRU (6pt çubuğun tam kapsülü ·
                                //   11pt karenin yuvarlaması). Az kullanılan
                                //   bir değer "sürüklenme" değildir; küçük
                                //   kaplar küçük yarıçap ister.
                                RoundedRectangle(cornerRadius: normalize(6))
                                    .fill(Color.rdlMetin.opacity(0.05))
                                RoundedRectangle(cornerRadius: normalize(6))
                                    .fill(fillColor)
                                    .frame(height: fillH)
                                    .padding(.horizontal, normalizeWidth(2))
                                    .offset(y: yOffset)
                                    .animation(.easeInOut(duration: 0.5), value: fillH)
                            }
                        }
                        .frame(width: normalizeWidth(24))
                        
                        Spacer()
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlKart)
            )
    }

    /// Orta ufuk kartı (MTPI halkası).
    private func ortaKarti(_ baslikOlcegi: CGFloat) -> some View {
            VStack {
                Text("Medium")
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("signal.trendProbability"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .skSozcukIdeali(AppLocale.t("signal.trendProbability"))
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
                    .padding(.vertical, normalizeHeight(16))

                ZStack {
                    // Visual ring
                    let mtpi = signalVM.signalData?.mtpiValue ?? 0
                    let mtpiRight =
                        mtpi > 0 ? map01ToRing(abs(mtpi)) : 0.0
                    let mtpiLeft =
                        mtpi < 0 ? map01ToRing(abs(mtpi)) : 0.0
                    RingChart(
                        rightProgress: mtpiRight,
                        leftProgress: mtpiLeft
                    )
                    .skIdealEnsiz()   // 1.g: dizilim kararı yazıyla verilir; halka (sabit 88 pt çizim) ölçüye girmez
                    VStack {
                        Text("MTPI")
                            .rdlYazi(.kartBasligi)
                            .foregroundStyle(Color.rdlMetin)
                        Text(verbatim: Self.endeksMetni(signalVM.signalData?.mtpiValue))
                            .rdlYazi(.satirMetni).bold().skTekSatir()
                            .foregroundStyle(
                                mtpi > 0
                                    ? Color.rdlKazancCH
                                    : mtpi < 0
                                        ? Color.rdlZararCH
                                        : Color.rdlSoluk
                            )
                            .contentTransition(.numericText())
                            .animation(.snappy, value: mtpi)
                            .padding(.top, normalizeHeight(4))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlKart)
            )
    }

    /// Uzun ufuk kartı (LTPI halkası).
    private func uzunKarti(_ baslikOlcegi: CGFloat) -> some View {
            VStack {
                Text(AppLocale.t("signal.horizon.long"))   // LTPI ufku; işlem yönü "Long" değil
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("signal.trendProbability"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .skSozcukIdeali(AppLocale.t("signal.trendProbability"))
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
                    .padding(.vertical, normalizeHeight(16))

                ZStack(alignment: .center) {
                    // Visual ring
                    let ltpi = signalVM.signalData?.ltpiValue ?? 0.0
                    let ltpiRight =
                        ltpi > 0 ? map01ToRing(abs(ltpi)) : 0.0
                    let ltpiLeft =
                        ltpi < 0 ? map01ToRing(abs(ltpi)) : 0.0
                    RingChart(
                        rightProgress: ltpiRight,
                        leftProgress: ltpiLeft
                    )
                    .skIdealEnsiz()   // 1.g: dizilim kararı yazıyla verilir; halka (sabit 88 pt çizim) ölçüye girmez
                    VStack {
                        Text("LTPI")
                            .rdlYazi(.kartBasligi)
                            .foregroundStyle(Color.rdlMetin)
                        Text(verbatim: Self.endeksMetni(signalVM.signalData?.ltpiValue))
                            .rdlYazi(.satirMetni).bold().skTekSatir()
                            .foregroundStyle(
                                ltpi > 0
                                    ? Color.rdlKazancCH
                                    : ltpi < 0
                                        ? Color.rdlZararCH
                                        : Color.rdlSoluk
                            )
                            .contentTransition(.numericText())
                            .animation(.snappy, value: ltpi)
                            .padding(.top, normalizeHeight(4))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlKart)
            )
    }

    // 0...1  -->  0...0.4
    @inline(__always)
    func map01ToRing(_ v: Double, cap: Double = 0.4) -> CGFloat {
        let clamped = Swift.max(0.0, Swift.min(1.0, v))
        return CGFloat(clamped * cap)
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik
            .ignoresSafeArea()
        VStack {
            Probabilities()
        }
    }
    .environmentObject(SignalViewModel())
}

// SOZCUK-IDEALI:BAS
/// Onay 294 · 1.g — yan yana dizilimin ölçüsü SÖZCÜK ortasından kırılmadır, satır sığması değil: kart etiketleri
/// («Trend Probability / Indicator», makro hüküm) dar kartta sözcük sınırından alt satıra iner (bugünkü hâl). Bu yüzden
/// etiketin İDEAL eni (ViewThatFits'in ölçtüğü) en uzun SÖZCÜĞÜNÜN enidir; somut öneride metin aynen çizilir. Ölçüldü
/// (cihaz, EN · L · 402 pt): satır enini ideal sayınca yan yana dizilim gereksiz yere alt altaya düşüyordu
/// (`TF-2017-kanit/x403-metin-boyu/ara/en-L-signal-alt-alta-BEKLENMEDIK.png`).
private struct SKSozcukIdealDuzeni: Layout {
    /// SwiftUI `tracking` son harften SONRA da aralık bırakır (`RDLYazi.rdlTusIcBoslugu` notu); çizimde görünmeyen bu
    /// pay ideale katılmaz. Ölçüldü (cihaz, EN · L · 402 pt): «PROBABILITY» 83,5 pt kart içi 84,9 pt'ye sığarken +2,2 pt
    /// son aralıkla yan yana dizilim düşüyordu (`ara/en-L-signal-alt-alta-3.png` ↔ X384 `sonra-402/en-L-402.png`).
    let sonAralik: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let ana = subviews.first else { return .zero }
        guard proposal.width == nil else { return ana.sizeThatFits(proposal) }
        let en = max(0, (subviews.dropFirst().first?.sizeThatFits(.unspecified).width ?? 0) - sonAralik)
        let boy = ana.sizeThatFits(ProposedViewSize(width: en, height: nil)).height
        return CGSize(width: en, height: boy)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center,
                              proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
        for s in subviews.dropFirst() {
            s.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: .zero)
        }
    }
}

/// Çizim (halka) yan yana kararına girmez: ideal eni 0 bildirir, somut öneride kendi ölçüsü (bugünkü çizim aynen).
/// Ölçüldü (cihaz, EN · L · 402 pt): halka 90 pt + kart payı 32 → 3 × 122 > 370; yazılar sığarken dizilim alt altaya
/// düşüyordu (`ara/en-L-signal-alt-alta-halka-ideali.png`). Bugün de dar kartta halka payın içine taşar; değişmedi.
private struct SKIdealEnsizDuzen: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let s = subviews.first else { return .zero }
        let b = s.sizeThatFits(proposal)
        return proposal.width == nil ? CGSize(width: 0, height: b.height) : b
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: proposal)
    }
}

private extension View {
    func skIdealEnsiz() -> some View { SKIdealEnsizDuzen { self } }

    /// Etiketin ideal eni = en uzun sözcüğün eni (aynı rol, ölçü kopyaları çizilmez).
    func skSozcukIdeali(_ metin: String) -> some View {
        SKSozcukIdealDuzeni(sonAralik: RDLYaziRolu.etiket.araliki) {
            self
            // Ölçü kopyası: her sözcük kendi satırında → ideal eni en uzun sözcüğün eni. `ForEach` YOK: aday
            // görünümlerde aynı kimlikli `ForEach` `ViewThatFits`i düşürüyordu (`LongShortSheet` notu).
            Text(verbatim: metin.split(whereSeparator: { $0 == " " || $0 == "\n" }).joined(separator: "\n"))
                .rdlYazi(.etiket)
                .fixedSize()
                .hidden()
        }
    }
}
// SOZCUK-IDEALI:SON
