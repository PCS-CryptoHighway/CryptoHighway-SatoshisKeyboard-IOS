import SwiftUI

// MARK: - LongShortSheet
//
// DOĞRULANMIŞ SÖZLÜK. Kaynak: backend `src/utils/p1xelScore.ts:5-16`
// (paranın hesaplandığı tek yer)
//   ATTACK    = (entry − current) ⇒ düşüşten kazanır ⇒ SHORT
//   REINFORCE = (current − entry) ⇒ yükselişten kazanır ⇒ LONG
// Bu dosyanın eski başlık yorumu ("isShort=false → LONG → ATTACK") YANLIŞTI:
// yeşil/bullish buton, fiyat DÜŞERSE kazanan emri gönderiyordu.
//   isShort=false → LONG  pozisyon → payload "REINFORCE"
//   isShort=true  → SHORT pozisyon → payload "ATTACK"
// Payload HAM ENUM'dur: "LONG"/"SHORT" kelimeleri eski ve yeni backend'de ZIT
// satır üretir; ham enum her iki sürümde de aynıdır (bkz. SideFormatter.swift).
// Renk sözleşmesi korunur: LONG yeşil (colorPrimary1), SHORT kırmızı (colorError).
struct LongShortSheet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let coinName: String

    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    /// Klavye takılı değilken giyme ekranına yönlendirme (2026-07-05 UX).
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var orderVM = OrderViewModel()
    /// REFORGE TRIAL — server-driven durum (leaf observe; kök temiz).
    @ObservedObject private var trialVM = ReforgeTrialViewModel.shared
    @Environment(\.dismiss) var dismiss

    @State private var isShort: Bool

    init(coinName: String, isShort: Bool = false) {
        self.coinName = coinName
        self._isShort = State(initialValue: isShort)
    }
    @State private var usdAmountInput: String = "0"
    /// HATA YERİNDE — ön kontrol reddi (klavye yok · miktar 0) tuşun hemen
    /// üstünde. Eskiden toast'tı; bu yüzey `.large` sheet olduğundan toast
    /// kaplaması sheet'in ALTINDA kalıyordu (yalnız haptik duyuluyordu).
    @State private var onKontrolReddi: (baslik: String, govde: String)?
    @State private var limitPriceInput: String = "0"
    @State private var isLimitPriceActive: Bool = false
    /// 2026-05-04 — Pro pozisyon açarken oyuncu Market/Limit serbest seçer
    /// (Terminal'den farklı; orada side ↔ orderType kilit). Default Market.
    @State private var selectedOrderType: OrderType = .market
    /// X401 ek 6: Market / Limit seçicisinin çizilen çip boyu (dokunma hücresi taşması için ölçülür; 0 = henüz yok).
    @State private var turSeciciBoyu: CGFloat = 0
    private var turSeciciTasmasi: SKDokunmaHucresi.Tasma {
        SKDokunmaHucresi.tasma(cizilen: turSeciciBoyu, ustPay: 12, altPay: 12)
    }

    enum OrderType: String, CaseIterable {
        case market = "Market"
        case limit  = "Limit"
    }

    /// Leverage = klavye slot 3'teki equipped Keyboard item'ın level + 1.
    /// Tek source-of-truth: CryptoMarket sayfası ile aynı kaynak. badgeSlots
    /// cache'inden hesaplanan optional leverage. Cache boşsa nil → submit
    /// payload göndermeyiz (animation 1x default'una düşmesin). Display
    /// fallback 1 (display only — kullanıcı manipüle edemez).
    ///
    /// 2026-05-11 BUG FIX (TestFlight): Eski `Int` (default 1) cache boşken
    /// 1 dönüyordu; user Ancient +X keyboard takılı olsa bile Attack→Reinforce
    /// sırasında animation "1x" gösteriyordu. Optional + onAppear defensive
    /// fetchAllBadgeSlots ile race kapatıldı.
    private var leverageMultiplier: Int? {
        lfaVM.cryptoKeyboardLevel.map { $0 + 1 }
    }

    /// REFORGE TRIAL — server-authoritative geçici yüksek-tier etki.
    /// Display türetimi: max(gerçek klavye, trial). İstemci hiçbir leverage'ı
    /// FORGE EDEMEZ — server createOrder'da aynı max'i kendisi çözer; bu
    /// değerler yalnız gösterim + animasyon payload'u.
    private var trialLeverage: Int? {
        guard trialVM.status?.active == true else { return nil }
        return trialVM.status?.leverage
    }
    private var trialElevated: Bool {
        guard let t = trialLeverage else { return false }
        return t > (leverageMultiplier ?? 1)
    }
    private var effectiveLeverage: Int? {
        guard let t = trialLeverage else { return leverageMultiplier }
        return max(leverageMultiplier ?? 1, t)
    }

    /// 2026-07-05 — Klavye takılı değilse pozisyon açılamaz (backend 403
    /// KEYBOARD_REQUIRED). Kullanıcıyı 403'e çarptırmak yerine önden bilgilendir:
    /// kart + "Equip Keyboard" → CryptoEquipmentView. badgeSlots cache'i henüz
    /// yüklenmemişken (boş) yanlış-pozitif göstermemek için sadece cache dolu +
    /// klavye yok durumunda true döner.
    private var keyboardMissing: Bool {
        !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped
    }

    /// X358 (denetim tur 10 delta 4) — sayfanın gösterdiği piyasa fiyatı biliniyor mu. Fiyat «—» iken LONG / SHORT
    /// gönderilebiliyordu (market emri fiyatsız, limit alanı «0» ile doluyordu). Bilinmezken tuş kapalı (`CustomButton`un
    /// kendi kapalı hâli); nedeni aynı sayfanın coin satırındaki fiyat «—»su. Gerçek fiyat 0 olmaz (X352).
    private var fiyatBilinen: Bool { marketVM.lastPrice > 0 }
    /// X358 tur 13 § 4 — kapı yalnız MARKET emrinde: LIMIT'te oyuncu kendi fiyatını yazar (sunucu LIMIT fiyatının > 0
    /// olmasını ister, `deployment.schema.ts`), piyasa fiyatı gerekmez — eksiltme yok. Kapalıyken neden tuşun üstünde.
    private var marketFiyatBekleniyor: Bool { selectedOrderType == .market && !fiyatBilinen }

    /// Sheet'i kapatıp giyme ekranına it — push, sheet kapandıktan sonra
    /// tetiklenir ki NavigationStack geçişi sunum çakışmasına takılmasın.
    private func goToEquipScreen() {
        hapticFeedback()
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            router.pushCryptoEquipment()
        }
    }

    private var backendSymbol: String {
        let up = coinName.buyukHarf(.kod)
        return up.hasSuffix("USD") ? up : up + "USD"
    }

    var body: some View {
        // X60 · 375 pt'de (SE) sheet içeriği ekrandan uzun: klavye kapısı kartı açıkken üst kart
        // tutamacın altına, alt yasal not ekranın dışına taşıyordu (iki uçtan kesik). İçerik sığmazsa
        // kayar; sığdığı ekranda (`.basedOnSize`) kaydırma ve sekme yok — büyük ekran aynen.
        GeometryReader { kap in
        ScrollView(.vertical, showsIndicators: false) {
        VStack(spacing: 0) {

            // MARK: Keyboard gate (2026-07-05)
            // Klavye takılı değilse pozisyon açılamaz — 403'e çarpmadan önce
            // bilgilendir + giyme ekranına yönlendir. Copy: simulated çerçeve.
            if keyboardMissing {
                keyboardRequiredCard
                    .padding(.top, normalizeHeight(16))
            } else if !lfaVM.badgeSlots.isEmpty {
                // REFORGE TRIAL — klavye takılıyken (gate sağlam) tadım yüzeyi.
                // available/eligible/uses TAMAMEN server; istemci dumb-render.
                // Doğrulayıcı fix'i: badgeSlots cache'i boşken hiçbir kart
                // render edilmez (keyboardMissing'in defansif deseniyle simetrik).
                reforgeTrialCard
            }

            // MARK: Long / Short toggle
            // YÖN SÖZLÜĞÜ — kart/geçmiş/liste "Long"/"Short" gösterirken
            // emir açan yüzeyin RPG lehçesi (Reinforce/Attack) tek uygulamada
            // ikinci bir sözlük yaratıyordu; hatayı gizleyen şey buydu. Tek
            // kelime = tek hakikat. A/R kimliği ProActionPanel glifinde,
            // seslerde ve bull/bear patlamasında yaşamaya devam eder.
            // Long (green) sol = isShort=false; Short (red) sağ = isShort=true.
            HStack(spacing: normalizeWidth(6)) {
                ForEach(
                    [
                        (label: AppLocale.t("market.side.long"),  sideIsShort: false),
                        (label: AppLocale.t("market.side.short"), sideIsShort: true)
                    ],
                    id: \.label
                ) { entry in
                    let selected = entry.sideIsShort == isShort
                    let accentColor = entry.sideIsShort ? Color.rdlZararCH : Color.rdlKazancCH
                    Button {
                        // 12.0 · YÖN KARARI — sheet'in en sonuçlu tuşu
                        // dokunuşu onaylamıyordu. `.medium`: karar ağır.
                        hapticFeedback(style: .medium)
                        isShort = entry.sideIsShort
                    } label: {
                        Text(entry.label)
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(
                                selected
                                    ? accentColor
                                    : Color.rdlSolukIkincil
                            )
                            .padding(.horizontal, normalizeWidth(12))
                            // X60 · yön seçici sola yapışık 30 pt kapsüllerdi: iki yön satırı EŞİT
                            // paylaşır, dokunma alanı 44 pt (Pro sekme şeridiyle aynı ritim).
                            .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                            .background(
                                Group {
                                    if selected {
                                        RoundedRectangle(cornerRadius: normalize(32))
                                            .stroke(accentColor.opacity(0.1))
                                            .fill(accentColor.opacity(0.05))
                                    } else {
                                        RoundedRectangle(cornerRadius: normalize(32))
                                            .fill(Color.rdlMetin.opacity(0.05))
                                    }
                                }
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · yön seçici — ikincil: bir CTA değil bir segment
                }
            }
            .padding(.top, normalizeHeight(24))

            // MARK: Order Type + Coin Row
            orderTypeCoinRow
                .padding(.top, normalizeHeight(20))

            // MARK: USD Amount + Limit Price (yan yana, Limit modda)
            // 2026-05-04 — Limit modu seçildiğinde ayrı bir "Limit Price"
            // card görünür (usdAmountCard mirror, büyük puntoyla input).
            // Tap → isLimitPriceActive=true, numpad o değeri edit eder.
            tutarVeLimitKutulari
            // X60 · tutar kartının iç `Spacer`ı kartı sheet'in bütün artık yüksekliğine şişiriyordu
            // (büyük ekranda tutar ile bakiye arasında ~300 pt boş kutu; SE'de görünmüyordu). Satır
            // artık doğal boyunda: iki kart (Limit'te yan yana) en uzun olanın boyunu paylaşır.
            .fixedSize(horizontal: false, vertical: true)
            // X60 · hareket kapısı: Reduce Motion / oyuncunun hareket anahtarı (`RDLMotion.honest`).
            .animation(RDLMotion.honest(.spring(response: 0.32, dampingFraction: 0.78)), value: selectedOrderType)
            .padding(.top, normalizeHeight(24))

            // X60 · artan yükseklik iki öbeğin ARASINA gider: üstte yön · piyasa · tutar, altta bilgi ·
            // eylem · tuş takımı (başparmak hizası). Sığmayan ekranda (SE) pay 0, içerik kayar.
            Spacer(minLength: 0)

            // MARK: Order Info
            orderInfoPanel
                .padding(.top, normalizeHeight(20))

            if let red = onKontrolReddi {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(verbatim: red.baslik)
                        .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Text(verbatim: red.govde)
                        .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, normalizeHeight(12))
            }

            // X358 tur 13 § 4 — kapalı tuş konuşur (T16): MARKET emri fiyat gelene dek gönderilemez; söz var olan «istek
            // yolda» hâli (`sk.m3.durum.soruluyor`, `SKYuzeyDurumu` kalıbı — yeni söz yok).
            if marketFiyatBekleniyor {
                SKYuzeyDurumu(metin: AppLocale.t("sk.m3.durum.soruluyor", value: "CONNECTING…"))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(12))
            }

            // MARK: Action Button
            // YÖN SÖZLÜĞÜ — buton kelimesi pozisyon kartındaki kelimeyle
            // AYNI. Trading-standard renk korunur: LONG (green) / SHORT (red).
            CustomButton(
                title: orderVM.isLoadingCreate ? "..." : (isShort ? AppLocale.t("etiket.short") : AppLocale.t("etiket.long")),
                bgColor: isShort ? Color.brandRed : Color.brandGreen,
                textColor: .rdlMetin,
                cornerRadius: 12
            ) {
                // T16 — SESSİZ ÖLÜ TAP YOK. Buton hâlâ soluk görünür ama artık
                // konuşur: gate MANTIĞI temassız (goToEquipScreen / 403 alert /
                // tier renkleri aynen), reddin metni tuşun üstünde (toast
                // kaplaması bu sheet'in altında kalıyordu — 2026-10-02).
                onKontrolReddi = nil
                guard !keyboardMissing else {
                    HapticManager.fire(.warning)
                    onKontrolReddi = (AppLocale.t("trade.leverage.roadStarts"),
                                      AppLocale.t("trade.leverage.equipToOpen"))
                    return
                }
                // ADIM-6 [7] (teslimat ÖNCELİK #1) — miktar-0 sessiz ölü tap
                // değil: buton konuşur. Görünüm aynen soluk; mantık temassız.
                guard usdAmountInput != "0" else {
                    HapticManager.fire(.warning)
                    onKontrolReddi = (AppLocale.t("trade.amount.zeroTitle"),
                                      AppLocale.t("trade.amount.zeroBody"))
                    return
                }
                guard !orderVM.isLoadingCreate else {
                    return
                }
                let price = selectedOrderType == .limit
                    ? limitPriceInput.replacingOccurrences(of: ",", with: ".")
                    : nil
                // 🔴 GERÇEK GÖNDERİM ANI (2026-08-17). Bu yüzeyde
                // `trade_submit` BAŞARI KAPANIŞININ İÇİNDE ateşleniyordu —
                // yani AYNI OLAY ADI iki yüzeyde İKİ FARKLI ANI sayıyordu:
                //   terminal → dokunma (doğrulama öncesi, redler dahil)
                //   pro      → BAŞARI
                // ve `trade_filled` YALNIZ terminal'de vardı. Sonuç: huninin
                // `trade_filled / trade_submit` oranı üç şeyi birden karıştırıyor
                // ve Pro'nun doluluğu YAPISAL OLARAK cevapsız kalıyordu.
                // Artık sözleşme tek: SUBMIT = istek çıktı · FILLED = doldu.
                AnalyticsManager.shared.track(
                    "trade_submit",
                    props: ["surface": "pro", "kind": selectedOrderType == .limit ? "limit" : "market"]
                )
                orderVM.createOrder(
                    symbol: backendSymbol,
                    // HAM ENUM — her backend sürümünde aynı satırı üretir.
                    // Eski gönderim yeşil butonda "ATTACK" yolluyordu, yani
                    // Long butonu SHORT açıyordu; düzelen şey bu eşleme.
                    side: TradeDirection.from(isShort: isShort).wireValue,
                    type: selectedOrderType == .limit ? "LIMIT" : "MARKET",
                    mode: "MARKET",
                    // dalga-8 (h.34): oyuncu sanal $ yazar; sunucu `baseEnergy`
                    // P1X bekler (deployment.service: P1X havuzundan ayırır) → ×100.
                    // X401 · 33-delta ŞD5: kesin sınır (aynı sınıf `Int64(Double)` taşma çökmesi); tuş takımı zaten sınırlı.
                    marginUsd: String(SKTusTakimiGirdisi.kesinP1x(P1XSymbol.p1x(dolarGirdisi: Double(usdAmountInput.replacingOccurrences(of: ",", with: ".")) ?? 0)) ?? 0),
                    price: price
                ) {
                    SFXManager.shared.playEnhanced(ActionSound.tradeOpen, haptic: .successPop)
                    // Bu AN doluluktur, gönderim değil → `trade_filled`.
                    // (Eskiden burada `trade_submit` yazıyordu; Pro'nun huni
                    // PAYI bu yüzden hiç yoktu.)
                    AnalyticsManager.shared.track("trade_filled", props: ["surface": "pro"])
                    userVM.refreshAfterAction()
                    // RDL §lifecycle (2026-05-11) — Animation payload sadece
                    // badgeSlots cache hazırsa post edilir. Cache yoksa skip:
                    // pozisyon backend tarafında doğru leverage ile oluşur,
                    // anim atlanır (1x default'una düşmek yerine sessiz).
                    // REFORGE TRIAL — payload server'ın uyguladığı EFEKTİF
                    // değeri taşır (max(klavye, trial)): "bu his 11011x'ti"
                    // sarsıntı/overlay ölçeği otomatik doğru. Sayaç server'da
                    // düştü → status tazele (dumb-render).
                    let snapshotLeverage = effectiveLeverage
                    if trialElevated { trialVM.refresh() }
                    usdAmountInput = "0"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        dismiss()
                    }
                    if let leverage = snapshotLeverage {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                            NotificationCenter.default.post(
                                name: .tradeExecuted,
                                object: TradeExecutedPayload(
                                    isShort: isShort,
                                    leverage: leverage
                                )
                            )
                        }
                    }
                }
            }
            // X358: MARKET'te fiyat bilinmezken gönderim yok — tuşun kendi kapalı hâli (gri zemin, soluk yazı); LIMIT açık.
            .disabled(marketFiyatBekleniyor)
            .padding(.top, normalizeHeight(12))
            // T16 + ADIM-6 [7] — ne keyboardMissing ne miktar-0 .disabled'da:
            // ikisi de guard-toast ile KONUŞUR; opacity soluk görünümü korur.
            // X401 (G-A6): tutar serbest bakiyenin üstündeyken de aynı soluk görünüm (yalnız görünüm; basış istek atar,
            // sunucunun 409 `BARBELL_RISK_EXCEEDED` reddi sayfanın hata uyarısında). Bakiye bilinmezken soluk değil.
            .opacity(SKEmirTusuGorunumu.soluk(
                tutarSifir: usdAmountInput == "0",
                klavyeYok: keyboardMissing,
                tutarP1x: P1XSymbol.p1x(dolarGirdisi: Double(usdAmountInput.replacingOccurrences(of: ",", with: ".")) ?? 0),
                serbestP1x: userVM.wallet?.marketAvailableBalance
            ) ? 0.5 : 1)

            // MARK: Numpad
            // 2026-05-04 — Input + MAX referansı dinamik:
            //   • isLimitPriceActive → input limitPriceInput, MAX = market price
            //     (MAX/75%/50% butonları current market price'ın oranı; Limit
            //     için bakiye irrelevant — kullanıcı coin fiyatı giriyor)
            //   • değilse → input usdAmountInput, MAX = cüzdan bakiyesi
            TerminalNumpad(
                input: isLimitPriceActive ? $limitPriceInput : $usdAmountInput,
                maxValue: isLimitPriceActive
                    ? SKTusTakimiGirdisi.tavanliTam(marketVM.lastPrice)
                    // Girdi sanal $ → MAX da $: P1X bakiye ÷100, tam dolara AŞAĞI.
                    // 33-delta ŞE1: çıplak `Int(Double)` dev / NaN değerde tuzak; üst sınır kesin sınıra kırpılır.
                    : SKTusTakimiGirdisi.tavanliTam(((userVM.wallet?.marketAvailableBalance ?? 0) / P1XSymbol.p1xDolar).rounded(.down))
            )
            .padding(.top, normalizeHeight(16))

            // Apple 3.1.5(a) — simüle ticaret işareti (order-entry yüzeyi).
            Text(AppLocale.t("sim.notice.trade"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(8))
                .padding(.bottom, normalizeHeight(16))
        }
        .padding(.horizontal, normalizeWidth(16))
        .frame(minHeight: kap.size.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Doktrin atmosferi — trade/numpad yüzeyi de kuşanılan dünyaya döner
        // (kullanıcı: "doktrin geliyor ama numpad düz kalıyor, tema kırık").
        // Digit butonları/yapısal chrome cyan kalır; yalnız ZEMİN doktrini alır.
        .background { DoctrineAtmosphere() }
        .onAppear {
            if selectedOrderType == .limit {
                limitPriceInput = String(SKTusTakimiGirdisi.tavanliTam(marketVM.lastPrice))   // 33-delta ŞE1
            }
        }
        // Blok 263 — ağ çağrıları ilk kuruluş turundan sonraki tura (`.task`);
        // koşullar ve sıra aynen (LFAEquipmentSection ile aynı rol).
        .task {
            // 2026-05-04 — Leverage hesabı equipped items'a bağlı; sheet
            // ilk açıldığında refresh garanti et.
            // 2026-05-11 — keyboardLeverage gerçek kaynağı `badgeSlots`
            // (V3 endpoint), `cryptoEquippedItems` farklı bir endpoint. İkisi
            // de defansif fetch'lenir; eskiden sadece cryptoEquippedItems
            // çağrılıyordu → badgeSlots cache boştu → leverageMultiplier 1
            // dönüyordu → Attack→Reinforce sırasında "1x" anim bug'ı.
            if lfaVM.badgeSlots.isEmpty {
                lfaVM.fetchAllBadgeSlots()
            }
            if lfaVM.cryptoEquippedItems.isEmpty {
                lfaVM.fetchCryptoEquippedItems()
            }
            // REFORGE TRIAL — durum ısıtma (60s throttle; server-driven).
            trialVM.fetchIfStale()
        }
        .onChange(of: selectedOrderType) { _, newType in
            isLimitPriceActive = false
            if newType == .limit {
                limitPriceInput = String(SKTusTakimiGirdisi.tavanliTam(marketVM.lastPrice))   // 33-delta ŞE1
            }
        }
        .onChange(of: orderVM.createError != nil) { _, hasError in
            if hasError { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
        }
        .alert(
            orderVM.createError?.code == .keyboardRequired
                ? AppLocale.t("trade.keyboard.required.title") : AppLocale.t("Error"),
            isPresented: Binding(
                get: { orderVM.createError != nil },
                set: { if !$0 { orderVM.createError = nil } }
            )
        ) {
            // 2026-07-05 — KEYBOARD_REQUIRED artık çıkmaz sokak değil:
            // doğrudan giyme ekranına götüren CTA (Market.swift'teki
            // "Go to Activity"den daha direkt).
            if orderVM.createError?.code == .keyboardRequired {
                Button(AppLocale.t("trade.keyboard.equip.cta")) {
                    orderVM.createError = nil
                    goToEquipScreen()
                }
                Button(AppLocale.t("Cancel"), role: .cancel) {}
            } else {
                Button(AppLocale.t("OK"), role: .cancel) {}
            }
        } message: {
            Text(
                orderVM.createError?.code == .keyboardRequired
                    ? AppLocale.t("trade.leverage.contract.alert")
                    : (orderVM.createError?.localizedMessage ?? AppLocale.t("trade.error.unknown"))
            )
        }
        // KAYNAK İZİ — sheet'in kendi balon katmanı (yalnız SK kabuğunda).
        .skIzAltSahnesi("uzunKisa")
    }

    // MARK: - Subviews

    /// 2026-07-05 — Klavye takılı değilken gösterilen bilgi kartı.
    /// LeverageLimitMarket.keyboardStatusRow pattern'inin sheet uyarlaması:
    /// net açıklama + doğrudan giyme ekranına CTA.
    private var keyboardRequiredCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "keyboard")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(Color.brandCyan)

                // T16 — kartın altındaki THE ROAD OF THE KEYBOARD merdiveni
                // zaten YOLU çiziyordu; bürokratik başlık o yolu inkâr
                // ediyordu. Oyuncu "engellendim" değil "başlangıçtayım"
                // hissiyle çıkar. Alt satır (leverage + compliance) aynen kalır.
                Text(AppLocale.t("trade.leverage.roadStarts"))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                Spacer()
                // İki katman (M1-E notu §4): kaldıraç/klavye anlatısı ⓘ'de (Server `ch.*`).
                SKBilgiDugmesi(kimlik: "ch.pro.leverage")
            }

            Text(AppLocale.t("trade.leverage.contract"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)

            // TAT MERDİVENİ HARİTASI — kapı değil YOL: 4 durak, ItemTier renk
            // anayasasından (brandGold YOK — kazanılmamış). Statik, sıfır state,
            // flag'ten tamamen bağımsız.
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("trade.keyboard.roadTitle"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)

                HStack(spacing: normalizeWidth(6)) {
                    ForEach(Array([("1x", ItemTier.standard), ("11x", ItemTier.paragon), ("1011x", ItemTier.ancient), ("11011x", ItemTier.primalAncient)].enumerated()), id: \.offset) { idx, stop in
                        if idx > 0 {
                            Rectangle()
                                .fill(Color.rdlMetin.opacity(0.15))
                                .frame(width: normalizeWidth(10), height: 0.5)
                        }
                        Text(stop.0)
                            .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                            .foregroundStyle(stop.1.nameColor)
                    }
                    Spacer()
                    // KAYNAK İZİ — kaldıraç durakları (klavye seviyesi + 1).
                    SKIzKodu("KLMKM9Z6")
                }
            }
            .padding(.top, normalizeHeight(2))

            Button {
                hapticFeedback()
                goToEquipScreen()
            } label: {
                Text(AppLocale.t("trade.keyboard.equip"))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(Color.rdlDerinlik)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.brandCyan)
                    )
            }
            .buttonStyle(LFAPressStyle())   // 12.1 · birincil CTA — dolu cyan zemin, kartın ana eylemi
            .padding(.top, normalizeHeight(2))
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.brandCyan.opacity(0.06))
                .stroke(Color.brandCyan.opacity(0.25), lineWidth: 1)
        )
    }

    /// REFORGE TRIAL — "TASTE THE FORGE" giriş kartı + aktif sayaç satırı.
    /// Server-driven (eligible/active/uses hepsi status'tan); LOOT BOX değil:
    /// içerik önceden görünür (Nx, M kullanım), şans yok. Amber = geçici
    /// pencere dili (altın yalnız kazanılana). Statik — repeatForever YOK.
    @ViewBuilder
    private var reforgeTrialCard: some View {
        if let s = trialVM.status, s.available {
            if s.eligible, let lev = s.leverage, let uses = s.usesTotal {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "flame")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brandAmber)
                        Text(AppLocale.t("trade.trial.taste"))
                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                            .tracking(1.5)
                            .foregroundStyle(Color.rdlMetin)
                        Spacer()
                        Text(AppLocale.plural("trial.uses", uses))
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    // Kademe adı varsa "<Kademe> Keyboard" özel addır (KARAR 57 d);
                    // yoksa cümle sıradan eşyayı anar → TR "klavye" (Blok 150).
                    Text(s.tierLabel.map { AppLocale.plural("trial.feel.body", "\(lev)", $0, "\(uses)", uses) }
                         ?? AppLocale.plural("trial.feel.body.genel", "\(lev)", AppLocale.t("trial.feel.topTier"), "\(uses)", uses))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        hapticFeedback()
                        trialVM.start()
                    } label: {
                        Text(trialVM.isStarting ? "..." : AppLocale.t("trial.taste.cta", "\(lev)"))
                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                            .tracking(1)
                            .foregroundStyle(Color.rdlDerinlik)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .fill(Color.brandAmber)
                            )
                    }
                    .buttonStyle(LFAPressStyle())   // 12.1 · birincil CTA — denemeyi BAŞLATIR
                    // İŞLEV — TASTE fail'i sessizdi ("..." dönüp hiçlik). Tek
                    // dürüst satır + tek atış warning haptic; buton retry kalır.
                    if trialVM.startFailed {
                        Text(AppLocale.t("trade.trial.failed"))
                            .rdlYazi(.mantra)
                            .foregroundStyle(Color.rdlZararCH.opacity(0.8))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .onAppear { HapticManager.fire(.warning) }
                    }
                }
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.brandAmber.opacity(0.06))
                        .stroke(Color.brandAmber.opacity(0.25), lineWidth: 1)
                )
                .padding(.top, normalizeHeight(12))
            } else if s.active, let lev = s.leverage, let left = s.usesRemaining, let total = s.usesTotal {
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(Color.brandAmber)
                    // PK-surec-23 · ULAŞILABİLİR yüzeyde ham İngilizce cümle.
                    // Bu satır terminalin DENEME rozetidir — oyuncu kaldıraç
                    // denemesini burada görür, yani PARA YOLUNDA. Ham hâlde
                    // Türkçe oynayan oyuncuya İngilizce çıkıyordu.
                    // E8 triyajı: «1/1 TASTE LEFT» — çoğulu toplam seçer (stringsdict `%5$#@n@`, beşinci argüman Int).
                    Text(AppLocale.plural("terminal.trial.active",
                                          "\(lev)",
                                          s.tierLabel.map { " · \($0.buyukHarf(.kod))" } ?? "",
                                          "\(left)", "\(total)", total))
                        .rdlYazi(.mantra)
                        .foregroundStyle(Color.brandAmber)
                        .lineLimit(1)
                        .minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
                    Spacer()
                }
                .padding(.vertical, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.brandAmber.opacity(0.08))
                )
                .padding(.top, normalizeHeight(8))
            }
        }
    }

    private var orderTypeCoinRow: some View {
        HStack {
            // 2026-05-04 — Pro pozisyon: Market/Limit free choice (Terminal
            // farklı, orada side ↔ orderType kilit). SwiftUI Menu ile native
            // dropdown — tap label, list açılır, seçim yapılır.
            Menu {
                ForEach(OrderType.allCases, id: \.self) { option in
                    Button {
                        hapticFeedback()
                        selectedOrderType = option
                    } label: {
                        HStack {
                            Text(option.rawValue)
                            if selectedOrderType == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: normalizeWidth(4)) {
                    Text(selectedOrderType.rawValue)
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin)
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                        .foregroundStyle(Color.rdlSoluk)
                }
                .padding(.vertical, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(6))
                        .foregroundStyle(Color.rdlCukur(0.3))
                )
                // X401 ek 6 (A'2b): «Market» yazısına dokunuş açmıyordu, yalnız ok açıyordu. Çizilen çip ≈ 30 pt; K163 (a)
                // hücre ≥ 44 × 44: çip aynı, dokunma hücresi `SKDokunmaHucresi` taşmasıyla kurulur (b: üst / alt komşu
                // boşluğu satırın 20 · 24 pt aralığı — pay 12'yle sınırlı), yerleşim aşağıda geri alınır.
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { turSeciciBoyu = $0 }
                .padding(.top, turSeciciTasmasi.ust)
                .padding(.bottom, turSeciciTasmasi.alt + turSeciciTasmasi.buyume)
                .frame(minWidth: SKDokunmaHucresi.taban)
                .contentShape(Rectangle())
            }
            .padding(.top, -turSeciciTasmasi.ust)
            .padding(.bottom, -turSeciciTasmasi.alt)

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Spacer()

                // 2026-05-04 — Coin info row her zaman market price gösterir
                // (referans). Limit fiyat girişi ayrı bir card'da (limitPriceCard).
                // X352: fiyat henüz yoksa «—» (eskiden 0 «$0.00» basılıyordu; gerçek fiyat 0 olmaz).
                // X358: bu «—» kapalı gönder tuşunun nedenidir (`fiyatBilinen`, aynı kapı).
                Text(marketVM.lastPrice > 0 ? "$\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))" : "—")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            .padding(.vertical, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(6))
                    .foregroundStyle(Color.rdlCukur(0.3))
            )
        }
    }

    /// X369 · Onay 292 Kalem 5 (HÜKÜM C) — iki kutu (ödeme · Limit Fiyat) TEK oranla küçülür: var olan şerit merdiveni
    /// `SKMetinSozlesmesi.seritBasamaklari` (1 · 0,92 · 0,84 · 0,76; `SKIkiKatman.swift`), taban punto 32. Karar geniş kutunun
    /// metnine göre (`SKEsitIkiliDuzen`); 0,76'da da yan yana sığmazsa alt alta, aynı merdivenle (emsal
    /// `SKPozisyonPaneli.swift:279`). Hiçbir dizilimde 0,76'nın altına inilmez; son çare punto 32 + `asgariOlcek`.
    /// Market kipi (tek kutu) aynı kural.
    @ViewBuilder private var tutarVeLimitKutulari: some View {
        // Adaylar AÇIK yazılır (emsal `SKSigmaMerdiveni`, `SKIkiKatman.swift:340-344`): `ViewThatFits` içinde aynı
        // kimlikleri taşıyan iki `ForEach` SwiftUI ön koşulunu kırıp uygulamayı düşürüyordu (SizeFittingState.applyChildren,
        // 2026-11-17 cihaz, `TF-2017-kanit/x368-pro-emir/x369-cokme-viewthatfits-foreach.ips`).
        let b = SKMetinSozlesmesi.seritBasamaklari
        if selectedOrderType == .limit {
            ViewThatFits(in: .horizontal) {
                yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3])
                altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3])
                altAlta(1, olcekli: true)
            }
            .transition(.scale.combined(with: .opacity))
        } else {
            ViewThatFits(in: .horizontal) {
                usdAmountCard(punto: Self.tabanPunto * b[0], olcekli: false)
                usdAmountCard(punto: Self.tabanPunto * b[1], olcekli: false)
                usdAmountCard(punto: Self.tabanPunto * b[2], olcekli: false)
                usdAmountCard(punto: Self.tabanPunto * b[3], olcekli: false)
                usdAmountCard(punto: Self.tabanPunto, olcekli: true)
            }
        }
    }

    /// Yan yana, eşit yarım, iki kutu aynı oranla (karar geniş kutunun metnine göre, `SKEsitIkiliDuzen`).
    private func yanYana(_ oran: CGFloat) -> some View {
        SKEsitIkiliDuzen(aralik: normalizeWidth(8)) {
            usdAmountCard(punto: Self.tabanPunto * oran, olcekli: false)
            limitPriceCard(punto: Self.tabanPunto * oran, olcekli: false)
        }
    }

    /// Alt alta, tam genişlik, iki kutu aynı oranla; `olcekli` yalnız son çarede (punto 32 + `asgariOlcek`).
    private func altAlta(_ oran: CGFloat, olcekli: Bool = false) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            usdAmountCard(punto: Self.tabanPunto * oran, olcekli: olcekli)
            limitPriceCard(punto: Self.tabanPunto * oran, olcekli: olcekli)
        }
    }

    /// İki kutunun büyük sayısının taban puntosu (merdiven bunu çarpar).
    static let tabanPunto: CGFloat = 32

    /// `olcekli`: yalnız son çare dizilimde sayı `minimumScaleFactor(asgariOlcek)` alır (0,76; tabanın altı yok); öteki
    /// dizilimlerde ölçek 1 (sığmayan aday `ViewThatFits`te elenir). Hap her dizilimde tek satır, eşik `asgariOlcek`
    /// (`SKHapIdeali` kararda eşikle sayar).
    private func usdAmountCard(punto: CGFloat, olcekli: Bool) -> some View {
        VStack(spacing: 0) {
            // RDL §compliance (2026-05-10) — Apple Guideline 3.1.2
            // simulation/gambling alignment: "USD" label'ı virtual olduğunu
            // belirten "(virtual)" suffix ile birlikte. Hiçbir gerçek para
            // değişmez; in-game P1X→virtual USD trade pair.
            // SEMBOL SINIRI — altındaki tutar artık P1X işaretli basılıyor;
            // etiketin "USD" demesi hem yanlış hem de tam ters yönde risk
            // (gerçek dolar iması). Oyunun para birimi P1X'tir ve parayla
            // satın alınamaz. "(virtual)" ibaresi gereksizleşti: sembolün
            // kendisi zaten oyun parası olduğunu söylüyor.
            Text(AppLocale.t("terminal.payInP1x"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)

            // dalga-8 (h.34 + KARAR 52): ödenen tutarı oyuncu SANAL $ olarak
            // yazar (gönderimde ×100 P1X); altındaki bakiye de $ (÷100).
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(SKSanalDolar.metin(Double(usdAmountInput.replacingOccurrences(of: ",", with: ".")) ?? 0, dil: AppLocale.paraDili))
                    .font(.inter(normalize(punto), weight: .bold))
            }
            .foregroundStyle(isLimitPriceActive ? Color.rdlSolukIkincil : Color.rdlMetin)
            .lineLimit(1)
            .minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)
            .padding(.top, normalizeHeight(8))

            Spacer()

            HStack {
                Image("Cardholder")
                    .resizable()
                    .frame(width: normalizeWidth(12), height: normalizeWidth(12))

                // Kullanılabilir bakiye P1X → sanal $ (÷100, h.34).
                // Cüzdan okunmadıysa "—" (okunamaz rolü; MAX kapısı ayrı, yukarıda) ve etiket ÇİZİLMEZ.
                // Onay 290 (4) · X337 a: değer + etiket aynı satırda, değerden sonra («$9.79 free» ·
                // «$9,79 serbest»; `coin.elde.kullanilabilir` ile aynı söz, emsal `SKCoinsGovdesi`);
                // VoiceOver aynı metni okur.
                let serbestMetni = userVM.wallet.map {
                    AppLocale.t("trade.sheet.free", P1XSymbol.dolar($0.marketAvailableBalance, dil: AppLocale.paraDili))
                } ?? ZeroLaw.unknownTight
                Text(serbestMetni)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .lineLimit(1)
                    .minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
                    .accessibilityLabel(serbestMetni)
            }
            .modifier(SKHapIdeali())
            .padding(.vertical, normalizeHeight(4))
            .padding(.horizontal, normalizeWidth(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(32))
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeWidth(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color.rdlCukur(0.2))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            // Tap → numpad'i USD amount'a yönlendir.
            SFXManager.shared.haptic(.selectionChange)
            isLimitPriceActive = false
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    /// 2026-05-04 — Sadece Limit modda görünür. Tap → isLimitPriceActive=true,
    /// numpad limitPriceInput'u edit eder. Active durumda tam opaque text +
    /// brand-tinted border ile vurgulu.
    private func limitPriceCard(punto: CGFloat, olcekli: Bool) -> some View {
        VStack(spacing: 0) {
            Text(AppLocale.t("terminal.limitPrice"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text("$\(formattedPrice(Double(limitPriceInput) ?? 0, dil: AppLocale.paraDili))")
                .font(.inter(normalize(punto), weight: .bold))
                .foregroundStyle(isLimitPriceActive ? Color.rdlMetin : Color.rdlSolukIkincil)
                // X369 (rol kuralı): komşu «$ ile Öde» kutusunun büyük sayısıyla AYNI punto ve sığdırma — altı haneli TR
                // fiyat («$64.674,00») yarım genişlikte iki satıra bölünüyordu; tur 16: tek başına küçülmesi de kusur.
                .lineLimit(1)
                .minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)
                .padding(.top, normalizeHeight(8))

            Spacer()

            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "pencil")
                    .resizable()
                    .frame(width: normalizeWidth(10), height: normalizeWidth(10))
                    .foregroundStyle(Color.rdlSoluk)

                Text(AppLocale.t(isLimitPriceActive ? "terminal.limit.editing" : "terminal.limit.tapToEdit"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    // X369 (rol kuralı): komşu kutunun «serbest» hapıyla aynı tek satır (TR «Düzenlemek için dokun» bölünüyordu).
                    .lineLimit(1)
                    .minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
            }
            .modifier(SKHapIdeali())
            .padding(.vertical, normalizeHeight(4))
            .padding(.horizontal, normalizeWidth(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(32))
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeWidth(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color.rdlCukur(0.2))
        )
        .overlay(
            RoundedRectangle(cornerRadius: normalize(16))
                .strokeBorder(
                    isLimitPriceActive ? Color.rdlVurgu : Color.clear,
                    lineWidth: 1
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            SFXManager.shared.haptic(.selectionChange)
            isLimitPriceActive = true
        }
        .accessibilityAddTraits(.isButton)   // 15.4 · VoiceOver: limit fiyat alanı bir KUMANDA
        .accessibilityLabel(AppLocale.t("a11y.limitPrice"))
    }

    private var orderInfoPanel: some View {
        VStack {
            HStack {
                Text("Entry")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                Spacer()
                // X352: fiyat henüz yoksa «—» (eskiden 0 «$0.00» basılıyordu; gerçek fiyat 0 olmaz).
                Text(marketVM.lastPrice > 0 ? "$\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))" : "—")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }

            HStack {
                Text("Leverage")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                Spacer()
                // 2026-05-04 — Leverage equipped en yüksek level'lı klavyeden
                // otomatik. User input yok (LFA equipment ekranında değişir).
                // REFORGE TRIAL — geçici güç amber'la işaretli (altın yalnız
                // kazanılana; trial kazanılmış değil, tadım). Statik, animasyonsuz.
                if trialElevated, let eff = effectiveLeverage {
                    Text(String(format: AppLocale.t("trial.effectiveMultiplier"), "\(eff)"))
                        .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .bold))
                        .foregroundStyle(Color.brandAmber)
                } else if let lev = leverageMultiplier {
                    // TAT MERDİVENİ — leverage bir sayı değil bir KADEME: mevcut
                    // TierDisplayInfo merdiveni leverage'a giydirilir (yeni tier
                    // sistemi İCAT EDİLMEZ). Standard'da künye boş → yalnız Nx.
                    // Statik, animasyonsuz; flag-karanlıkta da tam yaşar (lfaVM).
                    let info = TierDisplayInfo.from(internalLevel: max(0, lev - 1))
                    HStack(spacing: normalizeWidth(6)) {
                        if !info.stageTag.isEmpty {
                            Text(info.stageTag)
                                .rdlYazi(.satir)
                                .foregroundStyle(info.tier.nameColor)
                        }
                        Text("\(lev)x")
                            .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .bold))
                            .foregroundStyle(info.stageTag.isEmpty ? Color.rdlMetin.opacity(0.6) : info.tier.nameColor)
                    }
                } else {
                    Text("—")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                }
                // KAYNAK İZİ — kaldıraç = klavye seviyesi + 1 (değerin sağında).
                SKIzKodu("KLMKM9Z6")
            }

            // 2026-07-08 minimalizm: "Liq. Price" satırı kaldırıldı — hiçbir
            // zaman gerçek değer üretmiyordu (hep placeholder). Bilgi taşımayan
            // satır = gürültü; liq-price hesabı gelirse satır geri eklenir.
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
        )
    }

}

#Preview {
    ZStack {}
        .sheet(isPresented: .constant(true)) {
            LongShortSheet(coinName: "BTC")
                .environmentObject(MarketViewModel())
                .environmentObject(UserViewModel())
                
                .presentationDragIndicator(.visible)
        }
}
