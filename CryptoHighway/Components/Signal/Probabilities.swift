//
//  Probabilities.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct Probabilities: View {
    @EnvironmentObject var signalVM: SignalViewModel
    /// X385 · üç ufuk başlığının ORTAK ölçeği için iki ölçü: makro başlığın kartta aldığı yuva
    /// ve tam boydaki doğal genişliği (gizli kopya). Başlıklar bu ikisinden türeyen tek oranla çizilir.
    @State private var makroYuva: CGFloat = 0
    @State private var makroDogal: CGFloat = 0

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
    // X385-OLCEK:BAS
    /// X385 (V3 Parça S Y2) · aynı satırdaki üç kart başlığı (Makro Ortam · Orta · Uzun) aynı roldedir,
    /// aynı boyda çizilir. EN «Environment» makro kartına tam boyda sığmıyordu ve yalnız o başlık kendi
    /// `minimumScaleFactor`ıyla küçülüyordu («Medium» / «Long» tam boy). Onay 292 kalem 5 kalıbı: kardeşler
    /// ORTAK oranla, var olan şerit merdiveniyle (`SKMetinSozlesmesi.seritBasamaklari` 1 · 0,92 · 0,84 ·
    /// 0,76) küçülür; sığan ilk basamak üçüne birden verilir. Tabanda da sığmazsa taban basamak + başlığın
    /// kendi son çaresi (bugünkü `minimumScaleFactor`) — orkestraya açık karar olarak raporlandı.
    static func ortakBaslikOlcegi(dogal: CGFloat, yuva: CGFloat) -> CGFloat {
        guard dogal > 0, yuva > 0 else { return 1 }
        return SKMetinSozlesmesi.seritBasamaklari.first { dogal * $0 <= yuva } ?? SKMetinSozlesmesi.asgariOlcek
    }
    // X385-OLCEK:SON
    private var baslikOlcegi: CGFloat { Self.ortakBaslikOlcegi(dogal: makroDogal, yuva: makroYuva) }

    var body: some View {
        HStack {
            VStack {
                Text("Macro\nEnvironment")
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity)
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { makroYuva = $0 }
                    .background {
                        // Ölçü kopyası: tam boy (ölçek 1), kısıtsız; çizilmez, yerleşimi etkilemez.
                        Text("Macro\nEnvironment")
                            .rdlYazi(.kartBasligi)
                            .environment(\.skYaziOlcegi, 1)
                            .multilineTextAlignment(.center)
                            .fixedSize()
                            .hidden()
                            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { makroDogal = $0 }
                    }
                    
                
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
            VStack {
                Text("Medium")
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("signal.trendProbability"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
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

            VStack {
                Text(AppLocale.t("signal.horizon.long"))   // LTPI ufku; işlem yönü "Long" değil
                    .rdlYazi(.kartBasligi)
                    .environment(\.skYaziOlcegi, baslikOlcegi)
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("signal.trendProbability"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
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
