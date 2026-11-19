//
//  Market.swift · CryptoHighway
//
//  ✅ CANLI (2026-09-14). Giriş: Yan menü → "Market" · rota
//  `MainFlowRouter.pushMarket()` · ölçüm rotası `-uiProbe market`.
//
//  Bu ekran 2026-08-14 ile 2026-09-14 arasında gezinme grafiğinde DEĞİLDİ;
//  dirilişin dört şartı ve nasıl kapandıkları DURUM.md 21.124'te yazılı
//  (kayıt kodda değil defterde yaşar — `muhur_kapsami_guard` canlı bir tipin
//  dosyasında o dili KIRIK sayar ve haklıdır).
//
//  ⚠ DİRİLİŞİN BEDELİ ÖDENDİ: ekran canlanınca `simulated_kapsam_guard` dört
//    yaprağı yakaladı (Apple 3.1.5(a) — canlı fiyat basan yüzey SIMULATED
//    demeden gösterilemez). Dördü de kapatıldı, mandal 14 → 10 sıkıldı.
//
//  ⚠ `onOpenTerminal` GERÇEK bir eylem ister: `init` varsayılanı boş kapanış
//    (`{}`) ve o hâliyle bağlanırsa düğme hiçbir şey yapmaz. Rota bunu
//    `MainFlowRouter`da bağlar; başka bir yerden kurulursa AYNI şart geçerli.
//
//  Created by Mahmut Özkan on 3.09.2025.
//
import SwiftUI

struct Market: View {
    @StateObject private var vm = MarketScreenViewModel()
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var orderVM = OrderViewModel()
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    /// X400 (G-A4 · 27. denetim şart 1 a, X265 emsali) — SK'de çubuk İÇERİKTE (`Screen.skCubukIcerikte` `.market`):
    /// kabuk inset çizmez, `Market` çubuğu başının ilk satırı olarak kendisi çizer. Classic'te `false` (eski düzen).
    @Environment(\.skCubukIcerikte) private var cubukIcerikte
    @Environment(\.skSeciliDunya) private var skDunya
    @Environment(\.skEtkinCip) private var skEtkinCip
    /// X413 — SK yığınında mı: «Tamam» yığının çubuğunda (`SKKlavyeCubugu`), kontroller onun üstünde biter.
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    /// X400 — başın (çubuk + başlık + skor) boyu: kaydırma kabı başın altına bu kadar uzanır, içerik bu kadar boşlukla
    /// başlar. Yalnız ≥ 1 pt değişimde yazılır (X365 ölçü dersi: alt-nokta oynaması gövdeyi yeniden koşturmaz).
    @State private var piyasaBasBoyu: CGFloat = 0
    /// X400 — kaydırma ofseti başın kaymasına; yayın gövdeye değil yalnız `PiyasaBasKaymaEfekti`ne gider (Build 214 dersi).
    @StateObject private var basKayma = PiyasaBasKaymasi()
    /// X400 · 27. delta şart A — kap başın altına YALNIZ baş kayabiliyorken uzanır: okuma (`PiyasaBasOkuyucu`) iOS 18'de.
    /// iOS 17'de baş yerinde durur; kap uzansaydı sabitlenen sekme şeridi (Pozisyonlar · Tümünü Kapat) başın arkasına
    /// girerdi. Orada eski düzen: kap başın altından başlar (öteki itilen ekranların iOS 17 yedeği gibi, çubuk sabit).
    private var basUzanir: Bool {
        guard cubukIcerikte else { return false }
        if #available(iOS 18.0, *) { return true }
        return false
    }

    @State private var hasAppeared: Bool = false
    /// X332 (TF 2017 · doğrulama 79c36e7e) — Piyasa'nın süreçteki İLK açılışı tek turda kuruluyordu: 4/4 koşuda
    /// 315–396 ms Microhang (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md`; iz dökümü `TF-2017-kanit/x332-hiz/OLCUM.md`).
    /// O kesintisiz aralıkta: itme + bütün ağacın kuruluşu + yerleşim + CA commit; ayrıca grafik bölümü ÖNCEKİ ekranın
    /// (Pro) ortak `MarketViewModel`de kalan mumlarıyla bir Swift Charts grafiği kuruyor (67–70 ms), bölümün kendi
    /// `.task`ı aynı turda o mumları silip grafiği söküyordu. İçerik KADEMELİ kurulur (X256 `CryptoView` · X277
    /// `Settings` emsali) ve kademeler arasında ana thread GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 zemin + başlık · 1 skor · 2 kaydırma (aralık · coin · grafik · sekme başlığı) + beyan şeridi + emir
    ///   kontrolleri · 3 kıvrımın altı (pozisyon / emir / işlem listesi) + vuruş katmanı + ilk açılışın istekleri.
    /// Mumlar grafik bölümünün kademesiyle AYNI işlemde devredilir (`grafigiDevret`): bölüm bekleme hâlinde doğar,
    /// grafik bir kez (kendi isteğinin verisiyle) kurulur. Skor ve istekler ayrı kademede: ikisinin de yayınları
    /// (`UserViewModel` · `PositionsViewModel` · `FavoritesViewModel`) kabuğu ve ALTTAKİ ekranları da yeniden
    /// hesaplatır — ilk ölçümde (`sonra/` c2 · c3) itme turunun 207–234 ms'sinin ≈ 100 ms'si buydu.
    /// Sayaç bir kez ilerler, geri dönmez (alt sayfadan dönüşte yeniden başlamaz).
    /// 🔒 Nöbet: tools/numbers/x332_piyasa_acilis_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 3
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            // Devir yalnız ekran hâlâ açıkken: kapanmış ekranda bölüm kurulmaz, isteği atacak kimse kalmaz.
            if kademe == 1, hasAppeared { marketVM.grafigiDevret() }
            kademe += 1
            if kademe == Self.sonKademe, hasAppeared { ilkVeriyiIste() }
            kademeIlerlet()
        }
    }
    /// Ekran görününce atılan istekler (açık pozisyonlar + favoriler). İlk açılışta son kademeyle (`kademeIlerlet`),
    /// sonraki görünüşlerde (alt sayfadan dönüş) hemen (`handleOnAppear`).
    private func ilkVeriyiIste() {
        if positionsVM.openPositions.isEmpty {
            positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")
        }
        favoritesVM.refreshFavorites()
    }
    /// X321 · Y2 — kaydırma penceresinin görünen boyu (alt beyan şeridi hariç) ve grafik bölümünün içerikteki tepesi.
    /// Grafik açılışta pencereye sığar: saat etiketleri şeridin altında kalmaz (bkz. `piyasaGrafikBoyu`).
    @State private var piyasaPencereBoyu: CGFloat = 0
    @State private var piyasaGrafikTepesi: CGFloat = 0
    @State private var piyasaSekmeBoyu: CGFloat = 0
    /// X411 · 38. denetim Ş1 (+ delta kararı: X321 «klavye açıkken sayfa DONAR») — klavye açıkken kaydırma kabının
    /// boyu (başın arkası dahil). Baş yerinde, sayfa kaymaz, grafik boyu donuk; başın altında kalan pencere ≈ 40 pt:
    /// aralık çiplerinin 32 pt tepe boşluğu + YARIM çip satırı görünüyordu. Pencerede tek TAM satır kalır: çiplerin
    /// tepe boşluğu pencereye göre kısalır (`aralikTepePayi`), çipler beyan şeridinin hemen üstünde biter, altındaki
    /// satırlar şeridin altında kalır.
    @State private var klavyeliPencere: CGFloat = 0
    /// Ş1 — aralık çip satırının boyu (tepe boşluğu hariç); bir kez ve ≥ 1 pt değişimde yazılır.
    @State private var aralikSatiriBoyu: CGFloat = 0
    /// Ş1 — çip satırı ile beyan şeridi arasındaki nefes (alttaki coin satırı bu payın altında, görünmez: < 6).
    private static let seritNefesi: CGFloat = 3
    /// Ş1 — çiplerin tepe boşluğu: tasarımda 32 (K163 b); SK · iOS 18+ klavye açıkken pencereye oturur (≤ 32).
    /// iOS 17 / Classic (`basUzanir` false) ve klavye kapalıyken tasarım boyu.
    private var aralikTepePayi: CGFloat {
        let tasarim = normalizeHeight(32)
        guard basUzanir, keyboard.height > 0, klavyeliPencere > 0, aralikSatiriBoyu > 0 else { return tasarim }
        let pencere = klavyeliPencere - piyasaBasBoyu
        let pay = pencere - aralikSatiriBoyu - Self.seritNefesi
        return min(tasarim, max(0, pay))
    }

    /// X413 — klavye açıkken emir kontrollerinin alt payı. SK yığınında «Tamam» yığının çubuğundadır (sistem araç
    /// çubuğu verilmez) ve çubuk klavyenin ÜSTÜNDE durur: kontroller çubuğun üst kenarında biter (ölçülen kenar
    /// `SKKlavye.cubukUstY`). Classic'te «Tamam» sistem çubuğunda, klavye çerçevesinin içinde → klavyenin boyu.
    private var klavyePayi: CGFloat {
        let k = SKKlavye.ortak
        if skKabukIcinde, k.acik, k.cubukUstY > 0 {
            return max(keyboard.height, UIScreen.main.bounds.height - k.cubukUstY)
        }
        return keyboard.height
    }
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    @StateObject private var keyboard = KeyboardObserver()

    var pageName: String = "CryptoMarket"
    let onOpenTerminal: () -> Void

    init(pageName: String = "CryptoMarket", onOpenSilkroad: @escaping () -> Void = {})
    {
        self.pageName = pageName
        self.onOpenTerminal = onOpenSilkroad
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""), intensity: 0.6)

                VStack(spacing: 0) {
                    // X400 — Piyasa'nın BAŞI. SK'de (çubuk içerikte) çubuk + başlık + skor kaydırma kabının ÜSTÜNE biner ve
                    // içerikle 1:1 kayar (plan § 0.3 Chrome KARARI: «içeriğin başı gibi içerikle kayar»); kap başın altına
                    // uzanır (`.padding(.top, -piyasaBasBoyu)` + içerikte aynı boyda boşluk) → baş gidince yerinde içerik
                    // akar, boş şerit kalmaz. Classic'te çubuk yok, kayma yok, kap başın altından başlar (eski hâl).
                    VStack(spacing: 0) {
                        if cubukIcerikte { SKCamCubuk(dunya: skDunya, etkinCip: skEtkinCip) }

                        Header(pageName: "CryptoMarket") {
                            router.pushProfile(context: .terminal)
                        }

                        if kademe >= 1 {   // X332 kademe 1 — skor
                        ScoreHeading()
                        }   // X332 kademe 1
                    }
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { h in   // X400: başın boyu
                        guard abs(h - piyasaBasBoyu) >= 1 else { return }
                        piyasaBasBoyu = h
                    }
                    .modifier(PiyasaBasKaymaEfekti(kayma: basKayma, etkin: cubukIcerikte))
                    .zIndex(1)

                    if kademe >= 2 {   // X332 kademe 2 — kaydırma + beyan şeridi + emir kontrolleri
                    ScrollViewReader { proxy in
                        mainScrollView(proxy: proxy)
                    }
                    .padding(.top, basUzanir ? -piyasaBasBoyu : 0)   // X400: kap başın altına uzanır (SK, iOS 18+)
                    .frame(maxHeight: .infinity)
                    // 🔴 COMPLIANCE ŞERİDİ KAYDIRMANIN DIŞINDA — dirilişin
                    //    4. şartı (dosya başındaki mühür kaydı) + GEREK-0159
                    //    (`compliance_metin_guard`). `safeAreaInset` şeridi
                    //    kaydırma alanının ALTINA sabitler; oyuncu listeyi nereye
                    //    kaydırırsa kaydırsın metin EKRANDA KALIR.
                    // X310 · G25 — şerit ZEMİNSİZDİ: kayan içerik (Pozisyonlar /
                    //    Emirler / İşlemler sekmeleri, Short · Long · Tümünü Kapat)
                    //    metnin altından görünüp üst üste biniyordu (TF 2017 tur 2
                    //    · 77 · en-10). Zemin yapışkan sekme başlığınınki
                    //    (`rdlDerinlik`): içerik şeridin altında kalır, görünmez.
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        TradingDisclaimerFooter()
                            .background(Color.rdlDerinlik)
                    }

                    MarketBottomControls(
                        selectedSymbol: vm.selectedSymbol,
                        // X346 (KARAR 163 c+d): Pro başlığıyla aynı kapı — yüzde bilinmiyorsa «—» (CoinAction renksiz çizer).
                        pnl: marketVM.dayChangePctBilinen.map { formattedPnl($0, dil: AppLocale.paraDili) } ?? "—",
                        currentPrice: formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili),
                        value: $vm.value,
                        limitInput: $vm.limitInput,
                        selection: $vm.selection,
                        marginUsdInput: $vm.marginUsdInput,
                        coinValue: $vm.coinValue,
                        onCreateShort: createShortOrder,
                        onCreateLong: createLongOrder,
                        onHarvestAction: handleHarvestAction,
                        // İŞLEV — Harvest preview uçarken tuş kilitli (aynı
                        // isLoadingCreate deseni); her tap yeni istek atmaz.
                        isLoading: orderVM.isLoadingCreate
                            || positionsVM.isHarvestProfitsPreview,
                        fiyatBilinen: marketVM.lastPrice > 0,   // X358 tur 13 § 4: MARKET emri fiyat gelene dek kapalı
                        onLeverageInteraction: {
                            vm.checkLeverageWarning()
                        }
                    )
                    // `-uiProbe leverage` (Blok 262, DEBUG-only): kaldıraç
                    // etkileşiminin TA KENDİSİ — uyarı sheet'i gerçek
                    // sunum yolundan açılır (30 günlük kapı dahil).
                    .probeEylem("market.leverage.interaction", vm.checkLeverageWarning)
                    .layoutPriority(1)
                    .padding(.bottom, keyboard.height > 0 ? klavyePayi : normalizeHeight(82))
                    .animation(RDLMotion.honest(RDLMotion.reveal), value: keyboard.height)
                    } else {
                        // X332 kademe 0–1 — başlık (+ skor) yerinde, tepede kalır; kalan alan boş zemin.
                        Color.clear.frame(maxHeight: .infinity)
                    }   // X332 kademe 2
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onChange(of: vm.orderSelection) { _, newSel in
                    vm.handleTabChange(
                        to: newSel,
                        positionsVM: positionsVM,
                        orderVM: orderVM
                    )
                }

                // Attack Overlay Logic
                if kademe >= 3 {   // X332 kademe 3 — vuruş katmanı (tetiklenene dek görünmez; emir kontrolleri 2. kademede)
                MarketAttackOverlay(
                    triggerID: vm.attackTriggerID,
                    type: vm.attackType,
                    leverage: Int(vm.value)
                )
                .zIndex(999)
                }   // X332 kademe 3

                if vm.timeMachineAnimation {
                    TimeMachineAnimation {
                        vm.timeMachineAnimation = false
                    }
                }

            }
            .toolbar(.hidden, for: .navigationBar)
            .ignoresSafeArea(edges: .bottom)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onTapGesture { hapticFeedback(); hideKeyboard() }   // üç duyu (2026-09-14)
            // 🔴 VOICEOVER KAÇIŞI (2026-09-14): "arka plana dokun" GÖREN
            //    oyuncunun kapısıdır; VoiceOver kullanan oyuncu o hedefi
            //    göremez. `.escape` aynı kapıyı ses kumandasına açar.
            .accessibilityAction(.escape) { hideKeyboard() }
            .listenToLiveEquity(using: userVM)
            .onAppear(perform: handleOnAppear)
            .onDisappear(perform: handleOnDisappear)
            .sheet(isPresented: $vm.searchFavorite) {
                SearchAndFavoritesSheet(
                    searchSelection: $vm.searchSelection,
                    searchText: $vm.searchText,
                    // X400 (Y-A2) — satır coini seçer, sayfa kapanır (favori şeridinin seçimiyle aynı bağ: grafik ·
                    // başlık · emir aynı `selectedSymbol`dan). Emsal Pro coin listesi (`ProView`: seç + `dismiss`).
                    onSelect: { kisa in
                        vm.selectedSymbol = kisa
                        vm.searchFavorite = false
                    }
                )
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $vm.showIntervals) {
                IntervalsSheet(selected: $vm.selectedIntervals)
                    .presentationDragIndicator(.visible)
            }
            .sheet(
                item: $orderVM.createError
            ) { error in
                let content = errorContent(for: error)
                DeleteItemSheet(
                    title: content.title,
                    description: content.description,
                    actionButtonName: content.buttonTitle,
                    action: {
                        orderVM.createError = nil
                        content.action()
                    }
                )
            }
            .sheet(
                isPresented: $vm.showHarvestInfo,
                onDismiss: {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
                    // İŞLEV — hüküm sheet kapanınca temizlenir; yeniden
                    // açılışta bayat hata konuşmaz.
                    positionsVM.postHarvestProfitError = nil
                },
                content: {
                    harvestInfoContent
                }
            )
            // İŞLEV — harvestProfitsPreviewError SIFIR observer'dı: preview
            // fail'inde ekranda hiçbir şey olmuyordu, kullanıcı tuşu bozuk
            // sanıyordu. OrdersList hata-sheet ikizi; gösterildiği yüzeyde
            // tüketilip nil'lenir.
            .sheet(
                isPresented: Binding<Bool>(
                    get: { positionsVM.harvestProfitsPreviewError != nil },
                    set: { presented in
                        if !presented {
                            positionsVM.harvestProfitsPreviewError = nil
                        }
                    }
                )
            ) {
                Image_TextSheet(
                    imageName: "error",
                    text: positionsVM.harvestProfitsPreviewError
                        ?? "Unknown Error"
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
                .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
            }
            // İŞLEV — closeAllPositionsError Market'te SIFIR observer'dı:
            // Close All fail'inde spinner bitip pozisyonlar sebepsiz geri
            // geliyordu; stale hata Pro realize sheet'inde bayat hüküm
            // konuşuyordu. Gösterildiği yüzeyde tüketilip nil'lenir
            // (cross-surface sızıntı kapalı).
            .sheet(
                isPresented: Binding<Bool>(
                    get: { positionsVM.closeAllPositionsError != nil },
                    set: { presented in
                        if !presented {
                            positionsVM.closeAllPositionsError = nil
                        }
                    }
                )
            ) {
                Image_TextSheet(
                    imageName: "error",
                    text: AppLocale.t("market.err.nothingClosed")
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
                .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
            }
            .sheet(isPresented: $vm.showLeverageWarning) {
                LeverageWarningSheet {
                    vm.showLeverageWarning = false
                }
            }
        }
        // X411 (TF 2017 son tarama ✗1) — klavye açılınca DIŞ kap da küçülmez. Ölçüldü (SK-ork-2017, 11-17): klavyeyle
        // güvenli alanın altı 368 pt'ye çıkıyor (klavye 302 + yığının «Tamam» çubuğu `SKAltKapsul` 66); içteki ZStack /
        // VStack yalnız klavyenin payını geri alıyordu, çubuğun 66 pt'si başı AŞAĞI itiyordu (VStack 62 → 128, kap 1 pt:
        // üstte boş şerit, çubuk ≈ 66 pt aşağıda). Klavyeyi ekran kendisi taşır (`KeyboardObserver` → emir kontrollerinin
        // alt payı); bu kap da bütün alt güvenli alanı yok sayar → baş saatin altında kalır (VStack 62–874), kontroller
        // klavye çerçevesinin hemen üstünde biter. Classic / iOS 17 için aynı: içteki katmanlar zaten yok sayıyordu.
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Subviews

    /// X321 · Y2 (TF 2017 son doğrulama, `tr/10-piyasa`) — X310 beyan şeridine opak zemin verdi; grafiğin 250 pt'si
    /// pencereden uzun kalınca saat etiketlerinin alt yarısı şeridin ALTINDA kalıyordu. Grafik açılışta pencereye
    /// sığacak boyu alır (şerit kendi yerinde, etiketler tam); en çok tasarım boyu (250), en az 180 —
    /// altında eski hâl (kaydırınca görünür). Ölçü yokken (ilk kare) tasarım boyu. Yapışkan sekme başlığı da
    /// pencerede kalır: açılışta şeridin altında yarım kalan içerik yok.
    private static let icerikAlani = "piyasa.icerik"
    private var piyasaGrafikBoyu: CGFloat {
        let tasarim = normalizeHeight(250)
        guard piyasaPencereBoyu > 0 else { return tasarim }
        let sigan = piyasaPencereBoyu - piyasaGrafikTepesi - normalizeHeight(6) - piyasaSekmeBoyu
        return min(tasarim, max(normalizeHeight(180), sigan))
    }

    // PIYASA-BAS-TOPLANMA:BAS
    /// X420 (TF 2017 tarama 4 ✗1 · alfa kararı 11-19 «B1»): AX1'de sabit alt blok (beyan şeridi + emir kontrolleri) ekranın
    /// alt yarısını tutar; baş (çubuk + başlık + skor) açıkken grafiğe ≈ 80 pt kalıyor, altı şeridin arkasında görünüyor,
    /// Pozisyonlar satırı ve Kapat düğmeleri ekran dışında kalıyordu (`TF-2017-kanit/x420-ax1/celiski/a1`). Sabit bantlar
    /// KARAR'la yerinde (GEREK-0159 · DERSLER KARAR ek (j)); onun yerine baş TOPLANMIŞ açılır: sayfa bir kez başın boyu
    /// kadar kaymış başlar (oyuncunun kendi kaydırmasıyla aynı hâl; yukarı kaydırınca baş geri gelir). Tetik ÖLÇÜMDÜR, boy
    /// adı değil: baş açıkken asgari grafik + sekme başlığı pencereye sığmıyorsa. Ölçü eksikse (0) toplanmaz.
    static func basToplanir(pencere: CGFloat, grafikTepesi: CGFloat, sekme: CGFloat, bas: CGFloat,
                            bosluk: CGFloat, asgariGrafik: CGFloat) -> Bool {
        guard pencere > 0, grafikTepesi > 0, sekme > 0, bas > 0, asgariGrafik > 0 else { return false }
        return pencere - grafikTepesi - bosluk - sekme < asgariGrafik
    }
    /// X420 Ş3 (alfa denetimi 11-19, kare `x420-ax1/sart/once-tr-AX1-tepe`): toplanmış açılışta skor satırı («5.089 · $127,15»)
    /// saatin altında yarım görünüyordu. İki kök, iki kural:
    /// (1) HEDEF PAYI — baş `baş` kadar kayınca alt kenarı saat şeridinin ALT kenarındadır; şerit yalnız üst `dolu` oranında
    ///     örter (`SKSaatSeridi`), eriyen alt payında başın son satırı görünür. Hedef `baş + pay`: pay = şeridin eriyen payı
    ///     (üst güvenli alan × (1 − dolu), yukarı yuvarlı; AX1: 13 pt), aralık çiplerinin tepe boşluğunu (K163: 32) aşmaz —
    ///     şeridin altına giren yalnız o boşluktur, çipler görünür kalır. Baş içerikle hep 1:1 kayar (plan § 0.3 Chrome;
    ///     denetim 3: başı son 13 pt'de önden götüren ilk çözüm REDDEDİLDİ), içerikte boşluk yok (denetim 2 şart 3).
    static func toplanmaHedefPayi(toplanir: Bool, ust: CGFloat, seritDolu: CGFloat, tepeBoslugu: CGFloat) -> CGFloat {
        guard toplanir, ust.isFinite, ust > 0, seritDolu.isFinite, seritDolu >= 0, seritDolu < 1, tepeBoslugu > 0 else { return 0 }
        return min((ust * (1 - seritDolu)).rounded(.up), tepeBoslugu.rounded(.down))
    }
    /// (2) ASGARİ İÇERİK — sayfa en çok içerik − pencere kadar kayar; içerik kısaysa toplanma içeriğin sonuna dayanıp yarım
    ///     kalıyordu. Denetim 3 şart 1 (iz ölçüldü 11-19, TR 3/4 · EN 2/4 açılış yarım): eski çözüm eksiği ÖLÇÜLEN içerik
    ///     boyundan hesaplayıp sona dolgu ekliyordu; `LazyVStack`in bildirdiği boy kuruluşta oynuyor (TR 744 → 563 → 655,
    ///     gerçek kayma sınırı 189 = 563 − 374 kaldı): geçici uzun ölçüm dolguyu 0'a geri yazıyor, toplanma 13 pt (EN 27)
    ///     eksik kalıyordu. Şimdi ölçülen içerik boyuna bağlı değil: içeriğe asgari boy verilir = pencere + baş + payın
    ///     tavanı (aralık çiplerinin tepe boşluğu), yukarı yuvarlı — içerik ne ölçülürse ölçülsün hedef kadar kayar.
    ///     Toplanmıyorsa ya da ölçü yoksa 0 (asgari yok).
    static func toplanmaAsgariIcerik(toplanir: Bool, bas: CGFloat, pay: CGFloat, pencere: CGFloat) -> CGFloat {
        guard toplanir, bas > 0, pencere > 0, pay >= 0, bas.isFinite, pencere.isFinite, pay.isFinite else { return 0 }
        return (pencere + bas + pay).rounded(.up)
    }
    // PIYASA-BAS-TOPLANMA:SON
    /// X420: açılışta baş toplanır mı — yalnız baş kayabiliyorken (SK · iOS 18+), klavye kapalıyken ve kuruluş bitince
    /// (son kademe: liste yerindeyken; ölçüldü — sekme başlığının kademesinde içerik kısa, kaydırma ≈ 45 pt'de kırpılıyor).
    private var acilistaBasToplanir: Bool {
        guard basUzanir, keyboard.height == 0, kademe >= Self.sonKademe else { return false }
        return Self.basToplanir(pencere: piyasaPencereBoyu, grafikTepesi: piyasaGrafikTepesi, sekme: piyasaSekmeBoyu,
                                bas: piyasaBasBoyu, bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(180))
    }

    /// X420 Ş3 — toplanan boyutlarda içeriğin asgari boyu (`Market.toplanmaAsgariIcerik`). GÖVDEDE türer, olayla yazılmaz
    /// (denetim 3 şart 1, iz: `onChange` aynı karede ikinci değişimi düşürüyor — kural doğruya döndüğü kare kaçınca asgari
    /// boy hiç yazılmıyor, toplanma içeriğin sonunda kalıyordu). Klavyeye bakmaz: klavye açılınca içerik boyu oynamaz
    /// (pencere ölçüsü klavyede donuk).
    private var piyasaAsgariIcerik: CGFloat {
        guard basUzanir, kademe >= Self.sonKademe else { return 0 }
        let kural = Self.basToplanir(pencere: piyasaPencereBoyu, grafikTepesi: piyasaGrafikTepesi, sekme: piyasaSekmeBoyu,
                                     bas: piyasaBasBoyu, bosluk: normalizeHeight(6), asgariGrafik: normalizeHeight(180))
        return Self.toplanmaAsgariIcerik(toplanir: kural, bas: piyasaBasBoyu, pay: normalizeHeight(32), pencere: piyasaPencereBoyu)
    }

    private func mainScrollView(proxy: ScrollViewProxy) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                Color.clear.frame(height: 1).id("top")
                // X400 — SK (iOS 18+): başın altında kalan pay (baş kabın üstüne biner; içerik onun altından başlar).
                if basUzanir { Color.clear.frame(height: piyasaBasBoyu) }

                // K163 (b): üstte 32 pt boş (kaydırmanın tepesi), altta 6 pt sonra coin düğmeleri — hücre yukarı kayar.
                TimeButtons(
                    intervals: $vm.selectedIntervals,
                    selectedTime: $vm.selectedTime,
                    moreAction: { vm.showIntervals = true },
                    komsuPayi: AralikKomsuPayi(ust: normalizeHeight(32), alt: normalizeHeight(6))
                )
                .padding(.leading, normalizeWidth(16))
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in   // Ş1: çip satırının boyu
                    guard abs(h - aralikSatiriBoyu) >= 1 else { return }
                    aralikSatiriBoyu = h
                }
                .padding(.top, aralikTepePayi)   // Ş1: klavyede (SK · iOS 18+) pencereye oturur, değilse 32

                FavoritesCoinsAndSearch(
                    selectedSymbol: $vm.selectedSymbol,
                    action: { vm.searchFavorite = true },
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(6))

                MarketChartSection(
                    selectedSymbol: vm.selectedSymbol,
                    selectedTime: vm.selectedTime,
                    yukseklik: piyasaGrafikBoyu,
                    // X354 sahiplik yolu: ekrandan çıkınca yalnız kendi isteğini keser (`handleOnDisappear`)
                    sahip: "piyasa"
                )
                // X365 — tepe ve sekme başlığının boyu BİR KEZ ölçülür (ilk kare: grafik tepede, üstündeki satırların boyu
                // sabit). Liste erişilir olunca cihazda bulundu: aşağı kaydırılmışken içerik kısalınca (Tümünü Kapat · satır
                // kapanışı) kaydırma konumu kırpılıyor, tembel yığın (`LazyVStack`) satırları söküp kuruyor; her geçişte
                // ölçü eylemleri (`onGeometryChange`) yeni değer yazıp gövdeyi ve düzeni yeniden koşturuyor, döngü dönmüyordu
                // (aday 5cedb065'te de: %100 CPU, kare donuk, kapatma isteği gitmedi — `TF-2017-kanit/x365-piyasa-liste/`).
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(Self.icerikAlani)).minY } action: { y in
                    guard piyasaGrafikTepesi == 0 else { return }
                    piyasaGrafikTepesi = y
                }
                .padding(.bottom, normalizeHeight(0))

                // 🔴 FOOTER BURADAN ÇIKARILDI (2026-09-14, dirilişin 4. şartı).
                //
                // Mühür şunu yazmıştı: *"`TradingDisclaimerFooter()` grafik ile
                // liste ARASINDA, yani `ScrollView`in İÇİNDE. Liste kaydırılınca
                // yukarı kayar ve kaybolur — compliance metni yalnız en dibe
                // kaydırmayan oyuncuya HİÇ görünmez. Görünmeyen bir disclaimer,
                // olmayan bir disclaimer'dır."*
                //
                // Emsal de yazılıydı: `PnlAnalysisView` 2026-08-12'de aynı kusuru
                // `.safeAreaInset(edge: .bottom)` ile kapattı. Şerit oraya taşındı
                // — `ScrollViewReader`ın DIŞINA, kalıcı alt bant olarak.

                Section(header: stickyHeader
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
                        guard piyasaSekmeBoyu == 0 else { return }   // X365: bir kez (yukarıdaki tepe notu)
                        piyasaSekmeBoyu = h
                    }) {
                    if kademe >= 3 {   // X332 kademe 3 — kıvrımın altı (açılışta beyan şeridinin altında başlar)
                    listContent
                    Spacer()
                    }   // X332 kademe 3
                }

            }
            .coordinateSpace(.named(Self.icerikAlani))
            // X420 Ş3 — toplanmış açılış: içerik hedef kadar kayabilsin (asgari boy; fazlası sonda boş. Toplanmıyorsa yok).
            .frame(minHeight: piyasaAsgariIcerik > 0 ? piyasaAsgariIcerik : nil, alignment: .top)
        }
        // X321 · Y2 — pencere boyu kaydırmanın kendi çerçevesi: şerit (safeAreaInset) zaten DIŞINDA (11-16 ölçüldü:
        // çerçeve 241→546 pt, şerit 545,6'da). `safeAreaInsets.bottom` de şeridi bildiriyor — ikinci kez düşmek grafiği
        // asgariye sıkıştırıyordu. Klavye açıkken donar (grafik klavyeyle zıplamasın).
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
            guard keyboard.height == 0 else { return }
            guard abs(h - piyasaPencereBoyu) >= 1 else { return }   // X365: alt-nokta oynaması gövdeyi yeniden koşturmaz
            piyasaPencereBoyu = h
        }
        // Ş1 — klavye açıkken pencere AYRI ölçülür (açık pencere ve grafik boyu donuk kalır, X321); çip satırı buna oturur.
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
            guard keyboard.height > 0, abs(h - klavyeliPencere) >= 1 else { return }
            klavyeliPencere = h
        }
        .onChange(of: keyboard.height > 0) { _, acik in
            if !acik { klavyeliPencere = 0 }   // kapanınca tasarım boşluğu; sayfa kaymaz
        }
        // X400 — başın kayması kabın KENDİ ofsetinden (tepeye göre). iOS 17.6'da okuma yok: baş yerinde durur, içerik
        // altından geçer (boş şerit yine yok).
        .modifier(PiyasaBasOkuyucu(kayma: basKayma, etkin: cubukIcerikte))
        // X420 — toplanmış açılış: ölçüler gelince, animasyonsuz (ekran böyle açılır); oyuncu dokununca konum onundur.
        .modifier(PiyasaBasToplayici(toplanir: acilistaBasToplanir, boy: piyasaBasBoyu, tepeBoslugu: normalizeHeight(32), asgariIcerik: piyasaAsgariIcerik, kayma: basKayma))
        .refreshable {
            await handlePullToRefresh()
        }
        .onChange(of: vm.orderSelection) {
            withAnimation {
                proxy.scrollTo("top", anchor: .top)
            }
        }
    }

    // Liste İçeriği
    @ViewBuilder
    private var listContent: some View {
        if positionsVM.isClosingAllPositions {
            ProgressView()
                .tint(Color.rdlKazancCH)
                .padding()
        } else {
            // View Identity'yi korumak için Group içine alabiliriz
            Group {
                switch vm.orderSelection {
                case 0: PositionsList(mode: "MARKET")
                case 1: OrdersList(mode: "MARKET")
                default: TradesList(mode: "MARKET")
                }
            }
        }
    }

    // Yapışkan Başlık (Header)
    // X416 · 41. denetim Ş2 (KARAR ✗1 = B, Onay 292 k5): yan yana (seçici + Kapat tuşları) ancak seçici TABAN oranında
    // (0,76, `SKOlcekliIdeal` — emsal `SKHapIdeali`) tuşlarla sığıyorsa; sığmazsa ALT ALTA: seçici tam genişlikte üstte,
    // Kapat tuşları altında sağda (emsal X414 D1 «taşınca başlık TAM, rozetler altta»). Alt alta arada tuşların üst
    // boşluğu kadar pay: 44 pt hücre yalnız o boşluğa taşar, seçicinin üstüne binmez (X414 K163 b). Zemin, üst boşluk
    // ve tuşlar aynı. L'de birinci aday → bugünkü yerleşim.
    private var stickyHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                SKOlcekliIdeal(oran: SKMetinSozlesmesi.asgariOlcek) { sekmeSecici }

                // Kapatılacak kova YÖN ile seçilir; tel değeri HAM ENUM'dur
                // (TradeDirection.wireValue). Eski backend'in close-all'ı yalnız
                // ham enum kabul ediyor ("SHORT" gönderilse 400) — App Review
                // penceresi bu yüzden ham enumla kapatıldı.
                // DÜZELTME: eskiden "Close Short" REINFORCE (= long) kovasını
                // kapatıyordu; artık gerçekten short olan kovayı kapatıyor.
                // Blok 155: metin tablodan (TR'de "Close Short" basılıyordu).
                // Onay 294 · 3.b + Onay 295: üç tuş ve onay sayfası tek yuvalı kendi tipinde (sheet_zinciri: bir tip, bir yuva).
                // X414 (son tarama 2 ✗A): tuşların 44 pt hücresi başlığın üst boşluğuna taşar (K163 b), şeride inmez.
                kapatTuslari
            }
            VStack(alignment: .trailing, spacing: PiyasaKapatTuslari.basUstBoslugu) {
                sekmeSecici
                kapatTuslari
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, PiyasaKapatTuslari.basUstBoslugu)   // X414: tuşların hücresi bu boşluğa taşar
        .background(Color.rdlDerinlik)
    }

    private var sekmeSecici: some View {
        UnderlineSegmentedPicker(
            selection: $vm.orderSelection,
            items: ["Positions", "Orders", "Trades"]
        )
    }

    private var kapatTuslari: some View {
        PiyasaKapatTuslari { yon, bitti in kapat(direction: yon, bitti: bitti) }
    }


    /// Bugünkü kapatma gövdesi (yön süzgeci · kutlama · yenileme); onay sayfasının eylemi (`bitti`: başarıda sayfa kapanır).
    private func kapat(direction: TradeDirection?, bitti: @escaping () -> Void) {
        let side = direction?.wireValue
        do {
                // BUG FIX: burada ham enum ile sunucunun sanitize edilmiş
                // değeri karşılaştırılıyordu ("ATTACK" vs "LONG") ⇒ filtre HER
                // ZAMAN boş ⇒ kapanış kutlaması PnL/yüzde olarak DAİMA 0
                // gösteriyordu. Karşılaştırma artık kelimeye değil ÇÖZÜLMÜŞ
                // YÖNE göre (SideFormatter tek karar noktası).
                let positions: [Position] = {
                    guard let direction else { return positionsVM.openPositions }
                    return positionsVM.openPositions.filter {
                        resolveDirection(direction: $0.direction, side: $0.side) == direction
                    }
                }()
                let totalPnl = positions.compactMap { Double($0.pnlUsd) }.reduce(0, +)
                let totalMargin = positions.compactMap { Double($0.marginUsd) }.reduce(0, +)
                let pct = totalMargin > 0 ? (totalPnl / totalMargin) * 100 : 0
                let postPnl = {
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: totalPnl,
                            pnlPercent: pct,
                            symbol: "ALL",
                            // Kutlama etiketi — davranış etkilemez, ham enum
                            // yerine kullanıcı kelimesi gider.
                            side: direction?.displayName.buyukHarf(.kod) ?? "REALIZE"
                        )
                    )
                }
                if let side = side {
                    positionsVM.closeAllPositions(side: side) {
                        bitti()
                        handleCloseAllButton()
                        postPnl()
                    }
                } else {
                    positionsVM.closeAllPositions {
                        bitti()
                        handleCloseAllButton()
                        postPnl()
                    }
                }
        }
    }

    //Harvest Sheet
    @ViewBuilder
    private var harvestInfoContent: some View {
        if positionsVM.postHarvestProfitError != nil {
            // İŞLEV — postHarvestProfitError SESSİZDİ: Confirm fail'inde sheet
            // açık kalıp hiçbir şey söylenmiyordu. Hüküm aynı sheet içinde
            // (OrdersList hata dili); dismiss'te temizlenir.
            Image_TextSheet(
                imageName: "error",
                text: positionsVM.postHarvestProfitError ?? "Unknown Error"
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
            .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
        } else if positionsVM.harvestPreviewData?.harvested == 0 {
            InfoCloseSheet {
                vm.showHarvestInfo = false
                vm.timeMachineAnimation = false
            }
        } else {
            DeleteItemSheet(
                title: AppLocale.t("market.harvest.title"),
                description:
                    // SAYI POLİTİKASI §7b.2 FACT-5/FACT-6 — bu bir ONAY
                    // diyaloğu: oyuncunun onayladığı miktar tam olmalı.
                    // "12.3K P1X earned" gerçekte 12.349 olabiliyordu.
                    // Ücret BİRİMSİZ basıyordu ("Fee: 3.") — aynı cümlede kazanç
                    // P1X diye künyeliyken oyuncu neyi ödediğini bilmiyordu.
                    AppLocale.plural(
                        "market.harvest.confirm",
                        "\(positionsVM.harvestPreviewData?.harvested ?? 0)",
                        // dalga-8 (h.34): `totalProfitUsd` = totalCraftedP1x → sanal $ (÷100).
                        P1XSymbol.dolar(positionsVM.harvestPreviewData?.totalProfitUsd ?? "0", dil: AppLocale.paraDili),
                        "\(positionsVM.harvestPreviewData?.fee.GOLD ?? 0)",
                        positionsVM.harvestPreviewData?.harvested ?? 0),
                actionButtonName: AppLocale.t(positionsVM.isPostHarvestProfit
                    ? "market.harvest.cta.busy" : "market.harvest.cta")
            ) {
                positionsVM.postHarvestProfits {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
                    // X217: liste burada yenilenmez — `postHarvestProfits` başarıda `.gameActionPerformed`
                    // yayar, `PositionsViewModel` dinleyicisi önbelleği boşaltıp OPEN + CLOSED'ı yeniden
                    // çeker. Buradaki hedefsiz `refreshPositions` çağrısı hiçbir şey yüklemiyordu.
                    userVM.getUserWallet(forceRefresh: true)
                }
            }
            // İŞLEV — çift-submit kapısı: istek uçarken Confirm kilitli
            // (isLoadingCreate deseni); sunucuya çifte harvest gitmez.
            .disabled(positionsVM.isPostHarvestProfit)
        }
    }
}

// MARK: - Logic & Extensions
extension Market {

    // Action Button Logic - Short
    // HAM ENUM gönderilir: ATTACK = (entry − current) = düşüşten kazanır.
    // Eskiden burada REINFORCE gönderiliyordu, yani "Short" butonu LONG
    // açıyordu. "SHORT" kelimesi GÖNDERİLMEZ — eski backend onu REINFORCE'a
    // çevirir, yeni backend ATTACK'a; ham enum her iki sürümde de aynıdır.
    private func createShortOrder() {
        vm.createOrder(side: TradeDirection.short.wireValue, orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    // Action Button Logic - Long
    // HAM ENUM: REINFORCE = (current − entry) = yükselişten kazanır.
    private func createLongOrder() {
        vm.createOrder(side: TradeDirection.long.wireValue, orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    private func handleHarvestAction() {
        positionsVM.getHarvestProfitsPreview {
            vm.timeMachineAnimation = true
            vm.showHarvestInfo = true
        }
    }

    // Lifecycle Handlers
    private func handleOnAppear() {
        // X358 tur 13 § 1: açılış yaşı yoklaması ekran görünürken (grafik bölümü tembel listede görünmese de).
        marketVM.ekranGorunur("piyasa", true)
        // X332 — HAZIR SİNYALİ (yönlendiricinin perde sözleşmesi, `MainFlowRouter.triggerNavLoading`): itilen öteki
        // ekranlar bunu `.pageTitle` ile verir (`PageTitleModifier`); Piyasa kendi başlığını çizdiği için vermiyordu.
        // 120 ms'lik perde süresi kuruluş turu bitince dolmuş oluyor, yükleme perdesi (`ReaderLoadingView` +
        // `MatrixRainView`) aynı kesintisiz aralıkta kuruluyordu (izde ≈ 100–130 ms) ve hazır ekranı 450 ms örtüyordu.
        router.dismissNavLoading()
        // X358 tur 13 delta D1 — dönüşte (ilk açılışta değil) model başka coindeyse (Pro sembolü değiştirdi) Piyasa kendi
        // sembolüyle başlatır: grafik bölümü tembel listede görünmüyorsa `.task`ı koşmaz, başlık Pro coininin yüzdesini
        // Piyasa coininin adıyla basardı. Grafik görünürse bölümün `start`ı da gelir; yanıtı yalnız son istek yazar (X321).
        if kademeBasladi, SKPiyasaSembolu.donusteBaslar(model: marketVM.sembol, ekran: vm.selectedSymbol) {
            marketVM.start(symbol: "\(vm.selectedSymbol)USDT", interval: vm.selectedTime, sahip: "piyasa")
        }
        // X332 — kademeli kuruluş bir kez başlar (alt sayfadan her dönüşte değil).
        if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }
        guard !hasAppeared else { return }
        hasAppeared = true
        // X332 — ilk açılışta istekler son kademeyle atılır (`kademeIlerlet`); kademeler bittiyse (dönüş) hemen.
        if kademe >= Self.sonKademe { ilkVeriyiIste() }

        // DÜZELTME 5: Task'leri biraz daha kontrollü başlatalım
        Task {
            // Main thread'i hemen bloklamaması için yield veya sleep
            try? await Task.sleep(nanoseconds: 500_000_000)

            await MainActor.run {
                positionsVM.refreshPositions(
                    targetStatus: "CLOSED",
                    mode: "MARKET"
                )

                if orderVM.orders.isEmpty {
                    orderVM.refreshOrders(
                        targetStatus: "PENDING",
                        mode: "MARKET"
                    )
                }
            }
        }
    }

    private func handleOnDisappear() {
        // Denetim tur 10 delta 2: Piyasa kapanınca `stop` çağrılmıyordu, `isStarted` açık kalıyordu → açılış yaşı
        // yoklaması (≈ 2 `/market/tickers` / 65 sn) oyun ekranlarında da sürüyordu. Çıplak `stop()` sahipsiz keser:
        // Pro'ya geçişte Pro'nun yeni grafik isteğini de keserdi (X354). Sahipli kesme yalnız son istek Piyasa'nınsa keser.
        marketVM.stop(sahip: "piyasa")
        marketVM.ekranGorunur("piyasa", false)   // X358 tur 13 § 1: yoklama ekranla kapanır
        hasAppeared = false
        isLimitFocused = false
        isCoinFocused = false
        vm.showIntervals = false
        vm.searchFavorite = false

        // X359 (denetim tur 11 § 6 · tur 13 § 2) — Piyasa'nın satır PnL aboneliğini kendi `PositionsList`i yazar ve çıkarken
        // KENDİ adıyla bırakır (`RealTimeTrackingModifier`, `SKPnlAbonelikSahibi`). Buradaki sahipsiz `updatePnlPositions([])`
        // onun kopyasıydı ve sıra garantisi yoktu (eskiden `Task.detached`; eşzamanlısı da iki kuyruk sıçramasıyla girip
        // Pro'nun yeni aboneliğini boşaltabiliyordu) — kaldırıldı; boşaltma yalnız aboneliği son yazandan gelir.
    }

    private func handleCloseAllButton() {
        positionsVM.refreshPositions(
            targetStatus: "OPEN",
            mode: "MARKET",
            forceRefresh: true
        )
        positionsVM.refreshPositions(
            targetStatus: "CLOSED",
            mode: "MARKET",
            forceRefresh: true
        )
        orderVM.refreshOrders(
            targetStatus: "PENDING",
            mode: "MARKET",
            forceRefresh: true
        )
    }

    private func handlePullToRefresh() async {
        await Task.detached(priority: .userInitiated) {
            await MainActor.run {
                userVM.getUserWallet(forceRefresh: true)
                favoritesVM.refreshFavorites(forceRefresh: true)

                vm.performRefreshForTab(
                    vm.orderSelection,
                    positionsVM: positionsVM,
                    orderVM: orderVM,
                    force: true
                )

            }
        }.value

        try? await Task.sleep(nanoseconds: 500_000_000)
    }

    private func errorContent(for error: AppError) -> (
        title: String, description: String, buttonTitle: String,
        action: () -> Void
    ) {
        switch error.code {

        case .insufficientGold:
            let currentLeverage = Int(vm.value)
            let requiredGold = currentLeverage / 100
            let currentGold = userVM.goldBakiyesi ?? 0

            return (
                title: AppLocale.t("market.err.insufficientFunds"),
                description: String(format: AppLocale.t("market.err.needGold"), requiredGold, currentGold),
                buttonTitle: AppLocale.t("market.cta.buyGold"),
                action: {
                    onOpenTerminal()
                }
            )

        case .insufficientUSD:
            // Cüzdan okunmadıysa `dolar(String?)` "—" basar — "you have $0.00"
            // okunmamış bakiyeye söylenmez (okunamaz rolü).
            let currentUSD = userVM.wallet?.usdBalance

            return (
                title: AppLocale.t("market.err.insufficientFunds"),
                description:
                    // Cüzdan bakiyesi P1X → sanal $ (÷100, h.34).
                    String(format: AppLocale.t("market.err.insufficientP1x"), P1XSymbol.dolar(currentUSD, dil: AppLocale.paraDili)),
                buttonTitle: AppLocale.t("market.cta.earnP1x"),
                action: {
                    onOpenTerminal()
                }
            )

        case .keyboardRequired:
            // 🔴 CTA ÖLÜYDÜ (2026-09-08 ölçümü). "Go to Activity" düğmesi
            // `.activity` sekmesini seçiyordu; o sekme C-15 mührüyle
            // KAYITLI DEĞİL (`showActivityTab = false`, `.tag(.activity)`
            // bloğu silinmiş) — yani işlem açamayan oyuncunun tek çıkış
            // kapısı HİÇBİR YERE gitmiyordu. Uygulamadaki son kalıntıydı.
            //
            // İKİZ EKRAN: aynı kusur `LongShortSheet`te 2026-07-05'te
            // kapatılmıştı (`goToEquipScreen` → `pushCryptoEquipment`) ve
            // oradaki yorum bu satırı adıyla anıyordu: *"Market.swift'teki
            // 'Go to Activity'den daha direkt."* Bir yerde kapatılan kusur
            // ikizinde yaşar ([[feedback_ikiz_ekran]]). Varış artık AYNI.
            return (
                title: AppLocale.t("market.err.keyboardRequired"),
                description: AppLocale.t("market.err.keyboardBody"),
                buttonTitle: AppLocale.t("trade.keyboard.equip.cta"),
                action: {
                    router.pushCryptoEquipment()
                }
            )

        default:
            return (
                title: AppLocale.t("common.error"),
                description: error.localizedMessage,
                buttonTitle: "OK",
                action: {
                }
            )
        }
    }
}

#Preview {
    Market()
        .environmentObject(UserViewModel())
        
        .environmentObject(MarketViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(SymbolSearchViewModel())
        .environmentObject(SignalViewModel())
}

// MARK: - X400 · Piyasa'nın başı içerikle kayar (SK, çubuk içerikte)

/// Başın kayması — `SKUstKayma`nın Piyasa'daki eşi (yayın yalnız değişince; tavan başın boyundan uzun). Eksi değer
/// (çekip yenileme) başı içerikle AŞAĞI götürür: yenileme çarkı başın arkasında kalmaz.
@MainActor
final class PiyasaBasKaymasi: ObservableObject {
    static let tavan: CGFloat = 600
    static let taban: CGFloat = -200
    @Published private(set) var ofset: CGFloat = 0
    func yaz(_ ham: CGFloat) {
        let yeni = min(max(Self.taban, ham), Self.tavan)
        if yeni != ofset { ofset = yeni }
    }
}

/// Kaydırma kabının ofsetini (tepeye göre) başın kanalına yazar. Doğrudan Piyasa'nın dikey kabına takılır (yatay kap
/// yayını buraya gelmez). iOS 17'de okuma yok → `basUzanir` da kapalı (aynı `#available`).
struct PiyasaBasOkuyucu: ViewModifier {
    let kayma: PiyasaBasKaymasi
    let etkin: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: CGFloat.self) { g in
                g.contentOffset.y + g.contentInsets.top
            } action: { _, ofset in
                guard etkin else { return }
                MainActor.assumeIsolated { kayma.yaz(ofset) }
            }
        } else {
            content
        }
    }
}

/// X420 — toplanmış açılış (`Market.basToplanir`): kap hedef (`baş + pay`, `Market.toplanmaHedefPayi`) kadar kaymış başlar
/// (oyuncu dokunana dek). Animasyon yok; baş `PiyasaBasOkuyucu` üstünden kendi kanalıyla 1:1 kayar. iOS 17'de hiçbir şey
/// yapmaz (`basUzanir` kapalı).
///
/// Denetim 3 şart 1 — «bazen yarım / hiç toplanmıyor» kökü OLAY ZİNCİRİYDİ (iz, 11-19): asgari boy ve «kayabilir» `onChange`
/// / ölçü eylemleriyle duruma yazılıyor, kaydırma o durumların değişimine bağlıydı; kuruluşta aynı karede iki değişim
/// gelince SwiftUI ikincisini düşürüyor (asgari boy hiç yazılmadı: EN 2/9 açılış) ya da Bool eski değerde kalıyordu
/// (kap geri düştü, komut yinelenmedi). Şimdi zincir yok: asgari boy `Market`in gövdesinde türer; burada tek görev var —
/// kural doğruyken kabın GERÇEK ofsetini (`PiyasaBasKaymasi.ofset`) kısa aralıkla yoklar, hedefin gerisindeyse komutu
/// yineler. Pencere açılıştan ≈ 2 sn sonra da değişiyor (ölçüldü EN: 374 → 342): görev tetik değişince baştan başlar.
struct PiyasaBasToplayici: ViewModifier {
    let toplanir: Bool
    let boy: CGFloat
    /// Aralık çiplerinin tepe boşluğu (K163): hedef payının tavanı.
    let tepeBoslugu: CGFloat
    /// İçeriğin asgari boyu (`Market.piyasaAsgariIcerik`): yalnız tetik — değişince yoklama baştan başlar.
    let asgariIcerik: CGFloat
    let kayma: PiyasaBasKaymasi

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.modifier(Govde(toplanir: toplanir, boy: boy, tepeBoslugu: tepeBoslugu, asgariIcerik: asgariIcerik, kayma: kayma))
        } else {
            content
        }
    }

    @available(iOS 18.0, *)
    private struct Govde: ViewModifier {
        let toplanir: Bool
        let boy: CGFloat
        let tepeBoslugu: CGFloat
        let asgariIcerik: CGFloat
        /// Gözlenmez (yayını gövdeye gelmez): yalnız yoklamada okunur.
        let kayma: PiyasaBasKaymasi
        /// Kabın üst güvenli alanı (saat şeridinin boyu): hedef payının girdisi.
        @State private var ust: CGFloat = 0
        @State private var konum = ScrollPosition()
        /// Oyuncu kaydırmaya dokundu: bundan sonra konum onundur, toplanma yeniden uygulanmaz.
        @State private var dokunuldu = false

        private var hedef: CGFloat {
            boy + Market.toplanmaHedefPayi(toplanir: toplanir, ust: ust, seritDolu: SKSaatSeridiOlcusu.dolu, tepeBoslugu: tepeBoslugu)
        }

        func body(content: Content) -> some View {
            content
                .scrollPosition($konum)
                .onScrollGeometryChange(for: CGFloat.self) { g in
                    g.contentInsets.top
                } action: { _, yeni in
                    ust = yeni
                }
                .onScrollPhaseChange { _, yeni in
                    if yeni == .interacting { dokunuldu = true }
                }
                .task(id: Tetik(toplanir: toplanir, boy: boy, ust: ust, asgari: asgariIcerik)) {
                    guard toplanir, boy > 0 else { return }
                    for _ in 0..<Self.yoklamaSayisi {
                        if Task.isCancelled || dokunuldu { return }
                        let h = hedef
                        if kayma.ofset < h - 1 { konum.scrollTo(y: h) }
                        try? await Task.sleep(for: Self.yoklamaArasi)
                    }
                }
        }

        /// Yoklama: tetik her değiştiğinde bu kadar, bu aralıkla (≈ 4 sn; açılışta ölçülen yerleşme ≈ 2,5 sn).
        private static let yoklamaSayisi = 16
        private static let yoklamaArasi: Duration = .milliseconds(250)

        private struct Tetik: Equatable {
            let toplanir: Bool
            let boy: CGFloat
            let ust: CGFloat
            let asgari: CGFloat
        }
    }
}

/// Başın TEK abonesi: çizimi 1:1 kaydırır (`visualEffect`, yerleşim değişmez); baş saatin altından tamamen çıkar.
/// Dokunuş tepe payında açık (`SKUstKayma.tepePayi`): yerleşim karesi yerinde kalır, kaymış başın görünmez kısmı
/// alttaki içeriğin dokunuşunu yutmaz. Classic'te (`etkin` false) hiçbir şey yapmaz.
struct PiyasaBasKaymaEfekti: ViewModifier {
    @ObservedObject var kayma: PiyasaBasKaymasi
    let etkin: Bool

    func body(content: Content) -> some View {
        let o = etkin ? kayma.ofset : 0
        content
            .visualEffect { v, g in
                v.offset(y: -min(o, g.size.height + g.safeAreaInsets.top))
            }
            .allowsHitTesting(o <= SKUstKayma.tepePayi)
    }
}
