//
//  LeverageLimitMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.11.2025.
//

import SwiftUI

struct LeverageLimitMarket: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    /// X413 — SK yığınında mı (itilen ekran `SKItilenKabuk`): «Tamam» yığının çubuğunda, sistem çubuğu çizilmez.
    @Environment(\.skKabukIcinde) private var skKabukIcinde

    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double
    
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    // Frame-mog entry: top hairline scan-sweep (one-shot, 0.45s easeOut).
    @State private var topStripScaleX: CGFloat = 0

    var onSliderTouch: () -> Void = {}

    /// X358 (denetim tur 11 § 4) — yuva hâli BİLİNİYOR mu. Önbellek boşken (istek uçuyor ya da düştü) klavyenin var mı
    /// yok mu olduğu bilinmez: «KLAVYE YOK · İŞLEM İÇİN KUŞAN» bilinmeyeni «yok» diye gösteriyordu. Aynı kural emir
    /// sayfasında (`LongShortSheet.keyboardMissing`) ve kaynak satırında (`MarketProvenanceLine`): önbellek boşken «yok» yok.
    private var klavyeHaliBilinen: Bool { !lfaVM.badgeSlots.isEmpty }

    /// X358 — bilinmeyen hâlin sözü: isteğin nedeni (`badgeSlotsHali`: OFFLINE · kapalı · hesap …) ya da yoldaysa
    /// «BAĞLANIYOR…» (`SKM3KokDurumu.soruluyor`). Yuva kartı ve anahtar şeridiyle aynı kalıp (`SKYuzeyDurumu`); yeni söz yok.
    private var klavyeBilinmeyenMetni: String { (lfaVM.badgeSlotsHali ?? .soruluyor).metin }

    private var keyboardAccent: Color {
        guard klavyeHaliBilinen else { return Color.rdlSoluk }   // X358: bilinmeyen hâl yön rengi almaz
        return lfaVM.isKeyboardEquipped ? Color.brandCyan : Color.rdlZararCH
    }

    var body: some View {
        VStack{
            keyboardStatusRow
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

            HStack(alignment: .top) {
                VStack {
                    CustomRoundedTextField(
                        value: $limitInput,
                        placeholder:
                            // X352: fiyat henüz yoksa yer tutucu «—» (eskiden «0.00»).
                            marketVM.lastPrice > 0 ? formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili) : "—",
                        isFocused: $isLimitFocused,
                        sistemTamami: !skKabukIcinde   // X413: SK'de «Tamam» yığının çubuğunda (tek)
                    )
                    .disabled(selection == 0 ? false : true)

                    LimitMarketPicker(
                        items: ["Limit", "Market"],
                        selection: $selection,
                        // X401 ek 6 · K163 (b): üstte metin kutusuyla VStack'in varsayılan aralığı (8), altta kartın alt
                        // boşluğu (`MarketBottomControls` `.padding(.bottom, normalizeHeight(20))`, ≥ 20). Çip ≈ 13 pt:
                        // 13 + 8 + 20 = 41 → kalan ≈ 3 pt satırı büyütür (cihaz: 6 / 16 payla grafik 10 pt kısalmıştı).
                        ustPay: 8,
                        altPay: 20
                    )
                    .onChange(of: selection) {
                        _,
                        newValue in
                        if newValue == 0 {
                            DispatchQueue.main.async {
                                isLimitFocused = true
                            }
                        } else {
                            isLimitFocused = false
                        }
                    }
                }

                Spacer()

                VStack {
                    CustomRoundedTextField(
                        value: $marginUsdInput,
                        // 33-delta ŞE1: çıplak `Int(Double)` 9,22e18 üstünde / NaN'da tuzak; kesin sınır dışı → «—».
                        placeholder: SKTusTakimiGirdisi.kesinTam(coinValue).map { String($0) } ?? "—",
                        isFocused: $isCoinFocused,
                        // dalga-8 (h.34): girilen teminat SANAL $'dır
                        // (gönderimde ×100 P1X; slider max = P1X bakiye ÷100).
                        prefix: P1XSymbol.isaret,
                        sistemTamami: !skKabukIcinde   // X413: SK'de «Tamam» yığının çubuğunda (tek)
                    )
                    .onChange(of: marginUsdInput) {
                        _,
                        newValue in
                        // X401 (ek 5 + 33. denetim Ş1): virgül de nokta da okunur — sistem decimalPad'inin ayracı cihaz
                        // bölgesinden gelir. Eskiden `Double(newValue)` «5,5»i okuyamıyor, kaydırıcı ve giden tutar eski
                        // değerde kalıyordu.
                        // 33-delta ŞE1: kesin sınırı (2^53 P1X) aşan sayı `coinValue`ya yazılmaz (20 hane → `Int` çökmesi);
                        // aşan metin belirsizle aynı rolde: Short / Long kapalı, söz Onay 296 (`teminatOkunamaz`).
                        if let num = SKTutarGirdisi.teminat(newValue),
                            num != coinValue
                        {
                            coinValue = num
                        }
                    }

                    LinearDotsSlider(
                        value: $coinValue,
                        mode: .coin(
                            min: 1,
                            // X401 (orkestra): tavan SERBEST market bakiyesi (sunucunun sınırı; emsal emir sayfası MAX'ı).
                            // Eskiden toplam bakiye (`usdBalance`) — kaydırıcı sunucunun reddedeceği tutarı seçtiriyordu.
                            max: SKEmirTusuGorunumu.kaydiriciTavani(serbestP1x: userVM.wallet?.marketAvailableBalance)
                        ),
                        tickCount: 5,
                        trackHeight: 1,
                        thumbSize: 6,
                        dotSize: 4,
                        snapToTicks: true,
                        accessibilityLabelKey: "a11y.slider.margin"
                    )
                    .frame(width: normalizeWidth(140))
                    .onChange(of: coinValue) {
                        _,
                        newValue in
                        // 33-delta ŞE1: `Int(newValue)` dev / NaN değerde çöküyordu; kesin sınır dışı → metne dokunulmaz.
                        guard let tam = SKTusTakimiGirdisi.kesinTam(newValue) else { return }
                        let textValue = String(tam)
                        if textValue != marginUsdInput {
                            marginUsdInput = textValue
                        }
                    }
                }
            }
            .padding(.top, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
        }
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) {
                topStripScaleX = 1
            }
        }
    }

    // MARK: - Keyboard status row (frame-mog dili)

    /// Equipped state:  ◆ KEYBOARD              +N · Nx
    /// Unequipped state: ◆ NO KEYBOARD     EQUIP TO TRADE
    /// Geometri ikisinde aynı; renk + içerik state'e göre değişir.
    /// Üstte tier-color hairline scan-sweep (one-shot entry).
    private var keyboardStatusRow: some View {
        VStack(spacing: normalizeHeight(6)) {
            // Top hairline scan-sweep — frame-mog signature
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [keyboardAccent.opacity(0.0), keyboardAccent, keyboardAccent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: normalizeWidth(60), height: 1)
                .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, normalizeWidth(2))

            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(keyboardAccent)
                    .frame(width: normalize(5), height: normalize(5))

                if klavyeHaliBilinen {
                    Text(AppLocale.t(lfaVM.isKeyboardEquipped ? "market.leverage.keyboard" : "market.leverage.noKeyboard"))
                        .foregroundStyle(keyboardAccent)
                        .rdlYazi(.bolum)
                } else {
                    // X358: bilinmeyen hâl «yok» değil — nedeni ya da «BAĞLANIYOR…» (yuva kartının kalıbı).
                    SKYuzeyDurumu(metin: klavyeBilinmeyenMetni)
                }

                Spacer()

                if !klavyeHaliBilinen {
                    // X358: kaldıraç da kuşan çağrısı da bilinmiyor — sağ uç boş.
                    EmptyView()
                } else if lfaVM.isKeyboardEquipped, let level = lfaVM.cryptoKeyboardLevel {
                    HStack(spacing: normalizeWidth(8)) {
                        Text("+\(level)")
                            .foregroundStyle(keyboardAccent.opacity(0.85))
                            .rdlYazi(.bolum)

                        Rectangle()
                            .fill(keyboardAccent.opacity(0.30))
                            .frame(width: 0.5, height: normalize(10))

                        Text("\(lfaVM.keyboardLeverage)x")
                            .font(.monoOlcekli(normalize(14), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Color.rdlMetin)
                            .tracking(0.5)
                            .contentTransition(.numericText())
                    }
                } else {
                    Text(AppLocale.t("trade.leverage.equipToTrade"))
                        .foregroundStyle(keyboardAccent.opacity(0.6))
                        .rdlYazi(.satir)
                }
            }
        }
    }
}
