//
//  DoctrineSegmentedControl.swift
//  CryptoHighway
//
//  AAA "Ryu etkisi" segmented control — tüm Pro/Terminal içi sekme seçicilerinin
//  ortak premium dili. Cam container + hairline doktrin-accent kenarlık, kayan
//  (matchedGeometry) accent-glow'lu seçili pill, opsiyonel per-tab ikon, spring
//  geçiş. Seçili eleman KUŞANILAN DOKTRİNİN rengine bürünür (tetsu turuncu /
//  tempest cyan / bushido altın; kuşanmamışsa brand teal) — doktrin değişince
//  kontrol de dönüşür. Content-width; sol-hizalamak için çağıran tarafta Spacer.
//

import SwiftUI

struct DoctrineSegmentedControl: View {
    struct Item: Identifiable {
        let title: String
        let icon: String?
        var id: String { title }
        init(_ title: String, icon: String? = nil) {
            self.title = title
            self.icon = icon
        }
    }

    let items: [Item]
    @Binding var selection: String
    var onSelect: (String) -> Void = { _ in }

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @Namespace private var pillNS

    // Kuşanılan doktrinin accent'i — kontrolün "Ryu" dönüşümü. Yoksa brand teal.
    private var accent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? Color.rdlVurgu
    }

    // SEGMENT-ORTAK-ORAN:BAS
    /// X417 (TF 2017 son tarama 3 ✗3, `son-tarama-bb93d7ef/tr/w5-AX1-pro-asagi.png` · `en/w6-AX1-pro-down.png`): AX1'de
    /// dilim adları kesiliyordu («Pozisy…», «Açık Em…», «Open O…»), «Geçmiş» tam — aynı rolde iki görünüm. Onay 294 · 1.d
    /// kalıbı (`TerminalNumpad.eylemOlcegi` · X412 alt sekme çubuğu): dilim adları TEK oranla şerit merdiveninde küçülür
    /// (`SKMetinSozlesmesi.ortakOran`, 1 · 0,92 · 0,84 · 0,76); oran EN GENİŞ adın (ikon + yazı, kalın) ölçek 1'deki doğal
    /// eninden ve dilimin iç eninden. Tek tek `minimumScaleFactor` YOK. Tabanda da sığmazsa Onay 292 kalem 5 «sığmazsa alt
    /// alta»: dilimler alt alta (tam genişlik, aynı sıra, aynı seçili hap), oran tam genişliğe göre. Kontrolün eni iki
    /// dizilimde aynı (ölçü dizilime bağlı değil, salınım yok).
    static let dilimIcPayi: CGFloat = 12
    static let dilimAraligi: CGFloat = 2
    static func dizilim(dogal: CGFloat, kontrol: CGFloat, adet: Int, icPay: CGFloat, aralik: CGFloat, kapPayi: CGFloat)
        -> (oran: CGFloat, altAlta: Bool) {
        guard dogal > 0, kontrol > 0, adet > 0 else { return (1, false) }
        let ic = kontrol - 2 * kapPayi
        let yanYana = (ic - aralik * CGFloat(adet - 1)) / CGFloat(adet) - 2 * icPay
        if dogal * SKMetinSozlesmesi.asgariOlcek <= yanYana {
            return (SKMetinSozlesmesi.ortakOran(dogal: dogal, yuva: yanYana), false)
        }
        return (SKMetinSozlesmesi.ortakOran(dogal: dogal, yuva: ic - 2 * icPay), true)
    }
    // SEGMENT-ORTAK-ORAN:SON
    @State private var adDogal: CGFloat = 0
    @State private var kontrolEni: CGFloat = 0
    private var duzen: (oran: CGFloat, altAlta: Bool) {
        Self.dizilim(dogal: adDogal, kontrol: kontrolEni, adet: items.count, icPay: normalizeWidth(Self.dilimIcPayi),
                     aralik: normalizeWidth(Self.dilimAraligi), kapPayi: RDLOlcu.seritKapPayi)
    }

    /// Dilim adı (ikon + yazı) — çizim ve ölçü kopyası AYNI yazıyı kullanır; `oran` ikisini birden çarpar.
    @ViewBuilder
    private func dilimAdi(_ item: Item, secili: Bool, oran: CGFloat) -> some View {
                    HStack(spacing: normalizeWidth(4)) {
                        if let icon = item.icon {
                            Image(systemName: icon)
                                .font(.system(size: normalize(10) * oran, weight: .semibold))
                        }
                        // Görsel tur 2 — String parametreli Text lokalize ETMEZ:
                        // sekmeler EN kalırken altındaki boş-durum TR konuşuyordu.
                        // Gösterim NSLocalizedString'ten geçer; seçim DEĞERİ ham
                        // title kalır (switch case'leri "Positions"/"Open Orders"/
                        // "History" ile eşleşmeye devam eder). Anahtar yoksa
                        // fallback = aynı string (CoinDetailView sekmeleri güvende).
                        Text(AppLocale.t(item.title))
                            .font(.inter(normalize(12) * oran, weight: secili ? .bold : .medium))
                            .lineLimit(1)
                    }
    }

    var body: some View {
        let d = duzen
        let yerlesim = d.altAlta ? AnyLayout(VStackLayout(spacing: normalizeWidth(Self.dilimAraligi)))
                                 : AnyLayout(HStackLayout(spacing: normalizeWidth(Self.dilimAraligi)))
        yerlesim {
            ForEach(items) { item in
                let isSelected = selection == item.title
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(RDLMotion.panel)) {
                        selection = item.title
                    }
                    onSelect(item.title)
                } label: {
                    dilimAdi(item, secili: isSelected, oran: d.oran)
                    // X417 ölçü kopyası: ölçek 1, kalın (en geniş hâl; seçim değişince oran oynamaz), kısıtsız, çizilmez.
                    .background {
                        dilimAdi(item, secili: true, oran: 1)
                            .fixedSize()
                            .hidden()
                            .background(GeometryReader { g in
                                Color.clear.preference(key: DilimAdiDogalEni.self, value: g.size.width)
                            })
                    }
                    .foregroundStyle(isSelected ? accent : Color.rdlMetin.opacity(0.5))
                    .padding(.horizontal, normalizeWidth(Self.dilimIcPayi))
                    // X60 (Reader 2026-11-08 · "Long/Short ile altındaki butonlar dengesiz"):
                    // şerit sola yapışık duruyordu (sağ kenarı üstündeki panelle hizasızdı)
                    // ve dilim 32 pt'ydi (dokunma alanı 44 altı). Dilimler kalan genişliği
                    // EŞİT paylaşır.
                    // X60-C (548 çapraz #2): dilim 40'tı, dokunulan alan 44 altıydı. Dilim artık
                    // dokunma tabanı (44, ölçeksiz); kap payıyla şerit `RDLOlcu.seritBoyu` (48) —
                    // üstündeki aksiyon şeridiyle aynı dış boy.
                    .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                    .background {
                        if isSelected {
                            ZStack {
                                RoundedRectangle(cornerRadius: normalize(8), style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [accent.opacity(0.26), accent.opacity(0.11)],
                                            startPoint: .top, endPoint: .bottom
                                        )
                                    )
                                RoundedRectangle(cornerRadius: normalize(8), style: .continuous)
                                    .strokeBorder(accent.opacity(0.55), lineWidth: 1)
                            }
                            .shadow(color: accent.opacity(0.30), radius: normalize(6), y: 0)
                            .matchedGeometryEffect(id: "selectedPill", in: pillNS)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(RDLOlcu.seritKapPayi)   // X60-C · ölçeksiz: şerit boyu her ekranda 48
        .background(
            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                .fill(Color.rdlCukur(0.30))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .strokeBorder(accent.opacity(0.16), lineWidth: 1)
                )
        )
        .onPreferenceChange(DilimAdiDogalEni.self) { adDogal = $0 }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { kontrolEni = $0 }
    }
}

/// X417 — dilim adlarının en genişinin doğal eni (ölçek 1).
struct DilimAdiDogalEni: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}
