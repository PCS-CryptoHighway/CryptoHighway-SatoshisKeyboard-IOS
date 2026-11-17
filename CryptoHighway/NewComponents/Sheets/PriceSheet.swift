import Kingfisher
import SwiftUI

struct PriceSheet: View {
    @Environment(\.dismiss) private var dismiss

    let isBuyMode: Bool
    let triggerTitle: String
    let quoteAssetName: String
    /// dalga-8 (h.34): kota yumuşak para ise fiyat SANAL $'dır — çağıran
    /// `currentPrice/initialPrice`ı ÷100 verir, `onConfirm` fiyatını ×100
    /// geri çevirir (`NewTerminalView`). Burada yalnız biçim ve adım: `$`
    /// önde, cent hassasiyeti, aşağı yuvarlama.
    let kotaDolar: Bool
    let currentPrice: String
    let initialPrice: String
    let baseImageUrl: String?
    let quoteImageUrl: String?
    var baseItemCode: String? = nil
    var quoteItemCode: String? = nil
    let onConfirm: (String, String) -> Void

    @State private var priceText: String

    @State private var selectedExpiry: ExpiryType = .never
    @State private var selectedDays: Int = 0
    @State private var selectedHours: Int = 0
    @State private var selectedMinutes: Int = 0
    @State private var scrollDays: Int? = nil
    @State private var scrollHours: Int? = nil
    @State private var scrollMinutes: Int? = nil
    @State private var isNumpadVisible: Bool = false
    @State private var showExpiryActionSheet: Bool = false
    @State private var expiryPickerY: CGFloat = 0

    // Seçenekler için Enum (Yönetimi kolaylaştırır)
    //
    // 🔴 KUSUR NEYDİ (2026-08-22, ölçüldü): `rawValue` HEM sözleşme HEM görüntü
    //    olarak kullanılıyordu — `Text(selectedExpiry.rawValue)` ve
    //    `Text(option.rawValue)`. `Text(_ content: S) where S: StringProtocol`
    //    ÇEVİRMEYEN başlatıcıdır (yalnız STRING LİTERALİ `LocalizedStringKey`e
    //    dönüşür, DEĞİŞKEN dönüşmez). Yani uygulama dili Türkçe olan oyuncu
    //    "Never / 10 minutes / Custom" yazılarını İNGİLİZCE görüyordu — ve
    //    bunlar bu sheet'teki `Text(AppLocale.t("trade.priceSheet.expiry"))` gibi ÇALIŞAN literallerle AYNI
    //    ekranda duruyordu (AppLocale'in kayıtlı dersi: karışık dilli tek
    //    panel o yüzeyin bütün dürüstlük kredisini harcar).
    //    Aletin kendi nöbeti de ikisini adıyla sayıyordu:
    //    strings_doctor C14 (Text(<MODEL ÜYE ERİŞİMİ>)) → PriceSheet.swift ×2.
    //
    // ✅ ÇÖZÜM: `rawValue` SUNUCU SÖZLEŞMESİ olarak DOKUNULMADAN kalır
    //    (aşağıdaki `expiryISOString` süreleri ondan türetir, sunucu da
    //    `marketOrderExpiryInputSchema` ile bu pencereyi kabul eder —
    //    gate: CryptoHighwayServer/tests/marketplace/order-expiry-window.test.ts).
    //    Ekrana ise AYRI bir görüntü alanı basılır. Böylece çeviri sözleşmeyi,
    //    sözleşme de çeviriyi kilitlemez: biri değişince diğeri kaymaz.
    enum ExpiryType: String, CaseIterable {
        case never = "Never"
        case tenMin = "10 minutes"
        case oneHour = "1 hour"
        case oneDay = "1 day"
        case threeDays = "3 days"
        case sevenDays = "7 days"
        case custom = "Custom"

        /// EKRANA BASILAN ad — `rawValue` DEĞİL. Çağrı yerleri bunu
        /// `Text(LocalizedStringKey(...))` ile sarar; `AppLocale`in kuralı
        /// gereği view gövdesinde `LocalizedStringKey` kullanılır (o
        /// `.environment(\.locale)` okur, `NSLocalizedString` okumaz).
        var displayKey: String {
            switch self {
            case .never: return "pricesheet.expiry.never"
            case .tenMin: return "pricesheet.expiry.tenMin"
            case .oneHour: return "pricesheet.expiry.oneHour"
            case .oneDay: return "pricesheet.expiry.oneDay"
            case .threeDays: return "pricesheet.expiry.threeDays"
            case .sevenDays: return "pricesheet.expiry.sevenDays"
            case .custom: return "pricesheet.expiry.custom"
            }
        }
    }

    init(
        isBuyMode: Bool,
        triggerTitle: String,
        quoteAssetName: String,
        currentPrice: String,
        initialPrice: String,
        baseImageUrl: String?,
        quoteImageUrl: String?,
        baseItemCode: String? = nil,
        quoteItemCode: String? = nil,
        kotaDolar: Bool = false,
        onConfirm: @escaping (String, String) -> Void
    ) {
        self.kotaDolar = kotaDolar
        self.isBuyMode = isBuyMode
        self.triggerTitle = triggerTitle
        self.quoteAssetName = quoteAssetName
        self.currentPrice = currentPrice
        self.initialPrice = initialPrice
        self.baseImageUrl = baseImageUrl
        self.quoteImageUrl = quoteImageUrl
        self.baseItemCode = baseItemCode
        self.quoteItemCode = quoteItemCode
        self.onConfirm = onConfirm
        // X401 · 33-delta ŞD1: Sanal $ açılış fiyatı dolgusuz kanonik («0.00» → «0», «12.60» → «12.6») — tuş takımı
        // oyuncunun kesir sıfırını korur, dolguyu yalnız burada (ve +%'de) atarız.
        _priceText = State(initialValue: kotaDolar ? SKTusTakimiGirdisi.dolguSiz(SKTusTakimiGirdisi.kanonik(initialPrice)) : initialPrice)
    }

    var body: some View {

        VStack(spacing: 0) {

            Arrow_Header(title: AppLocale.t("market.editLimitOrder")) {
                dismiss()
            }
            .padding(.horizontal, normalizeWidth(16))

            HStack {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("trade.priceSheet.trigger"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Text(AppLocale.t("trade.priceSheet.useMarket"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                }

                Spacer()

                (Text(kotaDolar ? fiyatMetni : "\(formattedPrice(priceText, dil: AppLocale.paraDili)) ")
                    .font(.inter(normalize(14), weight: .semibold))
                    + Text(kotaDolar ? "" : "\(quoteAssetName)")
                    .font(.inter(normalize(11), weight: .regular)))
                    .foregroundStyle(Color.rdlMetin)
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(16))
                        .foregroundStyle(Color.rdlKart)
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(.brandTunes500, lineWidth: 1)

                }
            )

            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))

            VStack {
                HStack {
                    Text(AppLocale.t("trade.priceSheet.expiry"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))

                    Spacer()

                    Button {
                        SFXManager.shared.haptic(.selectionChange)
                        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                            showExpiryActionSheet.toggle()
                        }
                    } label: {
                        HStack {
                            // Sözleşme değil GÖRÜNTÜ basılır (bkz. ExpiryType).
                            Text(LocalizedStringKey(selectedExpiry.displayKey))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin)

                            Image("CaretDown")
                                .resizable()
                                .renderingMode(.template)
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                                .foregroundStyle(Color.rdlMetin)
                                .rotationEffect(
                                    .degrees(showExpiryActionSheet ? 180 : 0)
                                )
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    expiryPickerY =
                                        geo.frame(in: .named("sheetCoord")).maxY
                                }
                        }
                    )
                }

                if selectedExpiry == .custom {
                    expiryDatePickerView
                        .padding(.top, normalizeHeight(8))
                }
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlKart)
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(8))

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.2))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

            VStack {
                HStack {
                    Text(AppLocale.t("trade.priceSheet.summary"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))

                    Spacer()

                    let firstUrl = isBuyMode ? quoteImageUrl : baseImageUrl
                    let secondUrl = isBuyMode ? baseImageUrl : quoteImageUrl
                    let firstCode = isBuyMode ? quoteItemCode : baseItemCode
                    let secondCode = isBuyMode ? baseItemCode : quoteItemCode

                    buildImageView(code: firstCode, url: firstUrl)

                    Image(systemName: "arrow.right")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))

                    buildImageView(code: secondCode, url: secondUrl)
                }

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.2))
                    .padding(.top, normalizeHeight(16))

                HStack {
                    (Text("\(triggerTitle) ")
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        + Text(
                            kotaDolar ? fiyatMetni : "\(formattedPrice(priceText, dil: AppLocale.paraDili)) \(quoteAssetName)"
                        )
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(.brandTunes500))

                    Spacer()
                }
                .padding(.top, normalizeHeight(16))
            }
            .padding(normalize(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color.rdlKart)
            )
            .padding(.top, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(16))

            Spacer()

            // ÇIKMAZIN GÖRÜNÜR HÂLİ: `custom` seçiliyken 0/0/0 bir PENCERE
            // değildir. Uyarı butonun ÜSTÜNDE durur ki oyuncu "neden basamıyorum"
            // sorusunu sormadan cevabı görsün (sessiz disabled = sessiz ekran).
            if !isExpiryWindowValid {
                Text(LocalizedStringKey("pricesheet.expiry.customRequired"))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
            }

            HStack {
                NewActionButton(
                    // `Text(name)` içeride DEĞİŞKEN alır → çevrilmez; bu yüzden
                    // çeviri BURADA çözülür. Anahtar zaten iki tabloda var
                    // ("Save"/"Kaydet") — yeni ikiz anahtar doğurulmadı.
                    name: AppLocale.t("Save"),
                    backgroundColor: .brandTunes500
                ) {
                    // Limit-order commit — kararlı mekanik onay (feeling).
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    onConfirm(priceText, expiryISOString)
                    dismiss()
                }
                // 🔴 KUSUR NEYDİ: `custom` dalında 0/0/0 seçiliyken
                // `Calendar.date(byAdding:)` HİÇBİR ŞEY eklemez ve `now`u
                // döndürür. İstemci bunu "geçerli bir pencere" sanıp
                // gönderiyordu; sunucu `expiresAt must be in the future`
                // (market.deployment.schema.ts superRefine + service 400) ile
                // reddediyordu. Yani oyuncu emri kaydettiğini sanıp REDDEDİLMİŞ
                // oluyordu — istemci bir SÜRE UYDURMUŞ oluyordu.
                // ✅ Seçim artık ZORUNLU: pencere yoksa commit yolu kapalı.
                .disabled(!isExpiryWindowValid)
                .opacity(isExpiryWindowValid ? 1 : 0.5)

                Button {
                    SFXManager.shared.haptic(.selectionChange)
                    withAnimation {
                        isNumpadVisible.toggle()
                    }
                } label: {
                    Image("CaretUp")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeWidth(24)
                        )
                        .foregroundStyle(.brandTunes500)
                        .rotationEffect(.degrees(!isNumpadVisible ? 0 : 180))
                        .padding(normalize(12))
                        .background(
                            Circle()
                                .foregroundStyle(
                                    .brandTunes500.opacity(0.2)
                                )
                        )
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

            }
            .padding(.top, normalizeHeight(24))
            .padding(.bottom, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))

            if isNumpadVisible {
                TerminalNumpad(
                    input: $priceText,
                    maxValue: Int.max,
                    maxButton: TerminalNumpadAction(
                        title: SKSayi.yuzde(5, dil: AppLocale.paraDili, hane: 0),   // EN +5% · TR +%5 (KARAR 52 i)
                        action: {
                            applyPercent(5)
                        }
                    ),
                    percent75Button: TerminalNumpadAction(
                        title: SKSayi.yuzde(2, dil: AppLocale.paraDili, hane: 0),   // EN +2% · TR +%2 (KARAR 52 i)
                        action: {
                            applyPercent(2)
                        }
                    ),
                    percent50Button: TerminalNumpadAction(
                        title: SKSayi.yuzde(1, dil: AppLocale.paraDili, hane: 0),   // EN +1% · TR +%1 (KARAR 52 i)
                        action: {
                            applyPercent(1)
                        }
                    ),
                    // X401 KARAR (4) B: Sanal $ fiyatı cent'le yazılır (1.3'ün 1 P1X adımı; $1 altı eşya fiyatı kaybolmaz).
                    // Eşya kotası fiyatı tam sayı kalır. Görünen tutar `fiyatMetni` (`SKSanalDolar`), metin içte noktalı.
                    ondalikHane: kotaDolar ? 2 : 0
                )
                .padding(.horizontal, normalizeWidth(16))
                .safeAreaPadding(.bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .coordinateSpace(name: "sheetCoord")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Doktrin atmosferi — fiyat/numpad sheet'i de kuşanılan dünyaya döner.
        .background { DoctrineAtmosphere() }
        .overlay {
            if showExpiryActionSheet {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        SFXManager.shared.haptic(.selectionChange)
                        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                            showExpiryActionSheet = false
                        }
                    }
                    .ignoresSafeArea()
            }
        }
        .overlay(alignment: .topTrailing) {
            if showExpiryActionSheet {
                expiryPickerView
                    .padding(.top, expiryPickerY + 4)
                    .padding(.trailing, normalizeWidth(32))
                    // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
                    .accessibilityAction(.escape) { showExpiryActionSheet = false }
                    .transition(
                        .opacity.combined(
                            with: .scale(scale: 0.95, anchor: .topTrailing)
                        )
                    )
            }
        }
    }

    @ViewBuilder
    private var expiryDatePickerView: some View {
        let itemH = normalizeHeight(44)

        ZStack {
            HStack(spacing: normalizeWidth(8)) {
                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...30),
                        unit: "days",
                        selection: $selectedDays,
                        scrollPosition: $scrollDays
                    )
                    Text(drumLabel(value: selectedDays, unit: "days"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                }

                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...23),
                        unit: "hrs",
                        selection: $selectedHours,
                        scrollPosition: $scrollHours
                    )
                    Text(drumLabel(value: selectedHours, unit: "hours"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                }

                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...59),
                        unit: "min",
                        selection: $selectedMinutes,
                        scrollPosition: $scrollMinutes
                    )
                    Text(drumLabel(value: selectedMinutes, unit: "min"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                }
            }
        }
        .frame(height: itemH * 3 + normalizeHeight(30))
    }

    /// `expiryISOString` GERÇEK bir gelecek anı üretebiliyor mu?
    ///
    /// Kasıtlı olarak `expiryISOString`in HEMEN yanında duruyor: ikisi aynı
    /// `switch`in iki yüzüdür ve ayrı dosyalara/uzağa konursa biri değişip
    /// diğeri kalır. `custom` DIŞINDAKİ her seçenek sabit ve pozitif bir
    /// pencere taşır; tek kırılgan dal `custom`dur.
    private var isExpiryWindowValid: Bool {
        guard selectedExpiry == .custom else { return true }
        return selectedDays + selectedHours + selectedMinutes > 0
    }

    private var expiryISOString: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let now = Date()
        var components = DateComponents()
        switch selectedExpiry {
        case .never:
            return "2099-12-31T23:59:59Z"
        case .tenMin:
            components.minute = 10
        case .oneHour:
            components.hour = 1
        case .oneDay:
            components.day = 1
        case .threeDays:
            components.day = 3
        case .sevenDays:
            components.day = 7
        case .custom:
            components.day = selectedDays
            components.hour = selectedHours
            components.minute = selectedMinutes
        }
        let date = Calendar.current.date(byAdding: components, to: now) ?? now
        return formatter.string(from: date)
    }

    /// Tamburun ALTINDAKİ açıklama — seçili değerin okunur hâli.
    ///
    /// 🔴 İKİ KUSUR VARDI (2026-08-22, ölçüldü):
    ///  1. ÇEVİRİSİZ. Döndürdüğü `String` `Text(...)`e DEĞİŞKEN olarak
    ///     giriyordu; `Text` yalnız LİTERALİ `LocalizedStringKey`e çevirir,
    ///     değişkeni çevirmez → Türkçe oyuncu "3 days" görüyordu.
    ///     (Bu biçim aletin hiçbir sınıfına düşmüyordu: C12 `return "…"`
    ///     arıyor ama ≥4 KELİME şartı var — "0 day" iki kelime. Yani nöbetin
    ///     kör noktasıydı, "sayaç 0" olması yokluk kanıtı değildi.)
    ///  2. ÇIPLAK SIFIR. `value == 0` dalı "0 day" / "0 hour" basıyordu.
    ///     Depo kuralı: hiçbir yerde 0 / — / unranked yazmaz. Sıfır artık
    ///     SAYIYI DEĞİL yalnız birimi yazar ("days" / "gün") — seçili rakam
    ///     zaten tamburun kendisinde vurgulu duruyor, yani bilgi kaybı yok.
    ///
    /// Not: biçimli metin (`%d`) gerektiği için burada `AppLocale.t` kullanılır
    /// — `AppLocale`in kuralı: view gövdesinde `LocalizedStringKey`, String
    /// üreten yerde `AppLocale.t`.
    /// Not: Türkçede sayıdan sonra çokluk eki gelmez ("3 gün", "3 günler"
    /// değil) — bu yüzden TR tablosunda `.one` ve `.other` AYNI biçimdedir;
    /// kopyala-yapıştır değil, dilin kuralıdır.
    private func drumLabel(value: Int, unit: String) -> String {
        switch unit {
        case "days":
            if value == 0 { return AppLocale.t("pricesheet.duration.days.zero") }
            return value == 1
                ? AppLocale.t("pricesheet.duration.days.one")
                : AppLocale.t("pricesheet.duration.days.other", value)
        case "hours":
            if value == 0 { return AppLocale.t("pricesheet.duration.hours.zero") }
            return value == 1
                ? AppLocale.t("pricesheet.duration.hours.one")
                : AppLocale.t("pricesheet.duration.hours.other", value)
        default:
            if value == 0 { return AppLocale.t("pricesheet.duration.min.zero") }
            return AppLocale.t("pricesheet.duration.min.other", value)
        }
    }

    @ViewBuilder
    private func drumColumn(
        items: [Int],
        unit: String,
        selection: Binding<Int>,
        scrollPosition: Binding<Int?>
    ) -> some View {
        let itemH = normalizeHeight(44)
        let isSelected: (Int) -> Bool = { selection.wrappedValue == $0 }

        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                ForEach(items, id: \.self) { item in
                    HStack(spacing: normalizeWidth(4)) {
                        Text("\(item)")
                            .font(
                                .inter(
                                    normalize(14),
                                    weight: isSelected(item)
                                        ? .semibold : .medium
                                )
                            )
                            .foregroundStyle(
                                isSelected(item)
                                    ? Color.rdlMetin
                                    : Color.rdlMetin.opacity(0.35)
                            )
                    }
                    .frame(height: itemH)
                    .id(item)
                }
            }
            .scrollTargetLayout()
        }
        .safeAreaPadding(.vertical, itemH)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: scrollPosition)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .stroke(Color.rdlMetin.opacity(0.05))
        )
        .frame(height: itemH * 3 + normalizeHeight(24))
        .onChange(of: scrollPosition.wrappedValue) { _, newValue in
            if let v = newValue {
                selection.wrappedValue = v
            }
        }
        .onAppear {
            scrollPosition.wrappedValue = selection.wrappedValue
        }
    }

    @ViewBuilder
    var expiryPickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ExpiryType.allCases.enumerated()), id: \.element) {
                index,
                option in
                Button {
                    SFXManager.shared.haptic(.selectionChange)
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                        selectedExpiry = option
                        showExpiryActionSheet = false
                    }
                } label: {
                    // Açılır listede de sözleşme değil GÖRÜNTÜ basılır —
                    // seçili satır ile kapalı hâldeki etiket AYNI kaynaktan
                    // gelmezse ikisi ayrışır (ikiz ekran dersi).
                    Text(LocalizedStringKey(option.displayKey))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(
                            selectedExpiry == option
                            ? Color.rdlVurgu
                                : Color.rdlMetin
                        )
                        .padding(.vertical, normalizeHeight(12))
                        .padding(.horizontal, normalizeWidth(16))
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                if index < ExpiryType.allCases.count - 1 {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.rdlMetin.opacity(0.4))
                }
            }
        }
        .fixedSize()
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color.panelYuzeyi)
        )
    }

    @ViewBuilder
    private func buildImageView(code: String?, url: String?) -> some View {
        // Tek kaynak: ItemIcon (yerel pixel-art → URL → item-default).
        ItemIcon(itemCode: code, imageUrl: url, size: normalizeWidth(20))
            .clipShape(Circle())
    }

    // 🔴 AŞAĞI YUVARLA — GEREK-0864 (2026-08-23, nöbet buldu).
    //
    // İkisi de bir EMİR FİYATI üretiyor ve Swift'in `.rounded()` varsayılanı
    // `.toNearestOrAwayFromZero` — yarımı YUKARI atar. Bir fiyatın hangi yöne
    // yuvarlanacağı bir KARAR olmalı; varsayılana bırakılırsa yön oyuncunun
    // bilmediği bir yerde belirlenir. Kural tek yön söylüyor: aşağı.
    //
    // ⚠ Bu ikisini ELLE tarama KAÇIRMIŞTI; `asagi_yuvarlama_guard` buldu.
    // Aynı turda düzeltilen üç yer (rozet eşiği · P1X bakiyesi · APS
    // gösterimi) gözle bulunmuştu — dördüncüsünü kapı yakaladı.
    private func toIntStringFromAnyPrice(_ raw: String) -> String {
        let normalized = raw.replacingOccurrences(of: ",", with: ".")
        guard let dbl = Double(normalized) else { return "0" }
        return String(Int(dbl.rounded(.down)))
    }

    private func applyPercent(_ percent: Double) {
        if kotaDolar {
            // Sanal $: cent hassasiyeti, yön yine AŞAĞI (yukarıdaki kural).
            let current = Double(priceText.replacingOccurrences(of: ",", with: "."))
                ?? Double(currentPrice.replacingOccurrences(of: ",", with: ".")) ?? 0
            let sent = max(0, (current * (1.0 + percent / 100.0) * 100).rounded(.down))
            priceText = SKTusTakimiGirdisi.dolguSiz(String(format: "%.2f", sent / 100))   // 33-delta ŞD1: dolgusuz kanonik
            return
        }
        let current =
            Double(priceText) ?? Double(toIntStringFromAnyPrice(currentPrice))
            ?? 0
        let next = current * (1.0 + percent / 100.0)
        priceText = String(max(0, Int(next.rounded(.down))))
    }

    /// Sanal $ fiyat metni (`$12.34` / `$12,34`), KARAR 52 tek biçimleyici.
    private var fiyatMetni: String {
        SKSanalDolar.metin(Double(priceText.replacingOccurrences(of: ",", with: ".")) ?? 0,
                           dil: AppLocale.paraDili)
    }
}

#Preview {
    PriceSheet(
        isBuyMode: false,
        triggerTitle: "Buy when",
        quoteAssetName: P1XSymbol.isaret,
        currentPrice: "123",
        initialPrice: "123",
        baseImageUrl: nil,
        quoteImageUrl: nil,
        onConfirm: { newPrice, expiresAt in
            // confirmed
        }
    )
}
