//
//  TerminalCaravanView.swift
//  CryptoHighway
//
//  Tek-akış Terminal'de Store bölgesinin görsel kısmı (CaravanSection IAP CTA
//  bloğu + Merchant Zone başlığı + arama/filtre + marketplace listesi).
//  Item bölgesinin altında, parent NewTerminalView'in scroll'una embed edilir.
//
//  VITRIN-1 işlev kapanışı: marketplace item tap'i ARTIK delege edilmez —
//  owner item DeleteItemSheet, başkasının item'ı BuyItemModal (buy/bid) açar
//  (ProSearchView'deki kanonik akışın birebir taşınması). "+" (listeleme) ve
//  arama tek-akışta da canlıdır.
//

import SwiftUI

struct TerminalCaravanView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedSearchIndex: Int = 0
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var sort: String = ""
    @State private var activeSheet: ActiveSheet? = nil
    /// HATA YERİNDE — açık sheet'teki eylemin (al · teklif · ilan · ilanı kaldır)
    /// reddi. Toast sheet açıkken GÖRÜNMEZ (kaplama sheet'in altında kalır);
    /// ret bu yüzden sheet'in içinde, eylem tuşlarının dibinde söylenir.
    @State private var tezgahHatasi: String? = nil
    @State private var selectedItem: StoreItem? = nil

    // Tikin ÖNDE olup olmadığını ölçen tek kaynak (emsal: AmbientBreath.gatesOpen,
    // FPSCounterHUD arka-plan durdurması). App Switcher / Control Center / gelen
    // arama sırasında sahne `.inactive` olur ve `.common` modundaki bir Timer
    // ORADA DA tik atar — oyuncu ekranı görmezken ağ isteği açardı.
    // `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background` döner
    // (Blok 527 ölçümü) — tik hiç geçmiyordu; ön plan `willResign`/`didBecomeActive`
    // bildiriminden (`.inactive` de `willResign` ile kapanır).
    @State private var onde = UIApplication.shared.applicationState == .active
    /// Ekranda mı (onAppear/onDisappear). Gömülü gövde (Item Terminal OFFERS)
    /// başka pile geçince ya da üstüne ekran itilince tik durur (Blok 529-d1).
    @State private var gorunur = false

    /// Pazar listesinin SAYFA BOYU — bu ekranın tek kaynağı. Hem tazeleme
    /// çağrısı hem "oyuncu sayfaladı mı" ölçümü AYNI sabiti okur; ikisi
    /// ayrışamaz. (Değeri `StoreItemsViewModel.loadFirstPage` varsayılanıyla
    /// eşit olmak ZORUNDA — eşitliği `tools/perf/pazar_tazeleme_guard.py`
    /// ölçer, yoruma bırakılmaz.)
    private static let pazarSayfaBoyu = 10

    // `@State` — `private let` iken struct her yeniden kurulduğunda (Item
    // Terminal'in canlı fiyatı üst görünümü 8 sn'den sık yeniden çizer) yeni
    // bir yayıncı doğuyor, `.onReceive` ona yeniden abone oluyor ve 8 sn hiç
    // dolmuyordu: tik HİÇ ateşlemedi (Blok 529 ölçümü, 80 sn'de 0 tik).
    // `@State` ilk değeri bir kez saklar; abonelik görünüm ömrünce sabit.
    @State private var refreshTimer = Timer.publish(every: 8, on: .main, in: .common).autoconnect()

    // MARK: - 8 sn'lik pazar tazelemesi — KOŞULSUZ DEĞİL
    //
    // 🔴 KAPATILAN KUSUR: tikin tek kapısı `!showSearch`ti ve
    // `StoreItemsViewModel.loadFirstPage` sayfa 1'i MERGE ETMEZ, ATAR —
    // `receiveValue`da `self.items = output.items`. Oyuncu `MerchantItems`in
    // sonsuz kaydırmasıyla (kuyruktan 5. satırın `.onAppear`ı → `loadMore()`)
    // 30 satıra indiyse, 8 sn sonra liste `pazarSayfaBoyu` satıra KESİLİYORDU:
    // LazyVStack küçülür, kaydırma konumu sıçrar, kuyruk satırı yeniden
    // görünür, `.onAppear` tekrar ateşler, `loadMore()` sayfa 2'yi TEKRAR
    // çeker — ve 8 sn sonra yine kesilir. Kendini besleyen bir ağ döngüsü;
    // hem pil hem sunucu yükü, hem de oyuncunun yerini kaybetmesi.
    //
    // Tik artık DÖRT kapıdan geçer. Dördü de BU dosyanın kendi durumu:
    // parent'ın `scrollOffset` @State'i buraya geçirilmedi (komşu dosyaya
    // dokunulmaz) — ve gerekmedi, çünkü ölçülmesi gereken şey kaydırmanın
    // pikseli değil listenin SAYFALANMIŞ olması.
    //
    //   0. `gorunur` — görünüm ekranda (onAppear/onDisappear).
    //   1. `onde` — ekran gerçekten önde.
    //   2. `!showSearch` — MEVCUT kural, aynen korundu.
    //   3. `activeSheet == nil` — liste bir sheet'in ALTINDA; oradaki
    //      tazeleme görünmez olduğu gibi, açık Buy/Delete sheet'inin satırını
    //      ayağının altından da çekebilir.
    //   4. `items.count <= pazarSayfaBoyu` — oyuncu SAYFALADIYSA otomatik
    //      tazeleme geri çekilir. Tazelik kapanmaz: ekrana her dönüşte
    //      `setupView()`, filtre/arama değişiminde `MerchantItems`, her
    //      al/sat/listele akışında ilgili çağrı sayfa 1'i zaten yeniler.
    private var tazelemeIzni: Bool {
        gorunur
            && onde
            && !showSearch
            && activeSheet == nil
            && storeItemsVM.items.count <= Self.pazarSayfaBoyu
    }

    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var note: String = ""
    @State private var bidAskText: String = ""

    @FocusState private var searchFocused: Bool

    /// SK'de İTİLEN ekran olarak (çekmece CARAVAN · "Official store ›") bu
    /// görünüm CARAVAN · OFFICIAL vitrinidir (h.50, M1-E · E-2). Gömülü
    /// (Item Terminal içinde) ve Classic'te bugünkü gövde aynen.
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    @Environment(\.skItilenEkran) private var skItilenEkran
    /// E-3/COINS — Item Terminal'in İÇİNDE gömülü çizim. Ortam bayrağı yetmez:
    /// Item Terminal çekmeceden İTİLDİĞİNDE `skItilenEkran` gömülü bu görünüme de
    /// yayılır ve CARAVAN ekranı Item Terminal'in içine düşerdi.
    var gomulu: Bool = false

    var body: some View {
        if skKabukIcinde && skItilenEkran && !gomulu {
            SKCaravanOfficialListesi()
        } else {
            classicGovde
        }
    }

    private var classicGovde: some View {
        ZStack(alignment: .bottomTrailing) {
            // 🔴 KAYDIRMA BAĞLAMI (2026-09-12). Bu ekranda HİÇ YOKTU ve probe
            //   jesti bunu adıyla söyledi: `[probe] scroll 0 → SCROLLVIEW YOK`.
            //   `MerchantItems` künyesi "parent kendi scroll context'ini
            //   sağlıyor" diyor; bu ebeveyn sağlamıyordu. Sonuç: ilk satır
            //   saatin altında, son satırlar ekranın dışında ve sığmayan her
            //   ürün ULAŞILAMAZ — üstelik kuyruk satırı hiç görünmediği için
            //   SAYFALAMA da ölüydü.
            ScrollView {
            VStack(spacing: 0) {
                if !showSearch {
                    // E-3/COINS — SK'de bu gövde Item Terminal › OFFERS'ta gömülüdür
                    // ve yalnız OYUNCU ilanlarını taşır (Merchant Zone); sistemin
                    // teklif rayları SK'nin CARAVAN ekranında (h.50 ayrımı).
                    if !skKabukIcinde {
                    CaravanSection()
                        .padding(.top, normalizeHeight(20))
                    }

                    CaravanThresholdHeader(
                        setComplete: IdentitySet(
                            rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
                        )?.isProven(in: userVM.userItems) ?? false
                    )
                        .padding(.horizontal, normalizeWidth(16))   // X60: kendi payı yok — dış pay kalkınca kenara yapışıyordu
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    // VITRIN-1 — arama onarımı: input alanı tek-akışta hiç
                    // render edilmiyordu (safeAreaInset legacy-only guard'ı;
                    // parent'ta vaat edilen search implementasyonu yoktu).
                    // Scroll-embed'de safeAreaInset ekrana pinlenmez — bar
                    // bölge başında inline gelir.
                    searchBar
                        .padding(.top, normalizeHeight(12))
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                MerchantSearchFilter(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    sort: $sort,
                    showSearch: $showSearch
                )
                .padding(.horizontal, normalizeWidth(16))   // X60: kenar payı parçaya taşındı (dış VStack'ten)
                .padding(.top, normalizeHeight(20))

                MerchantItems(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    searchText: $searchText,
                    sort: $sort,
                    selectedItem: $selectedItem,
                    // E-07 — boş pazarın CTA'sı ilan akışını açar (CreateStoreItem
                    // → OpenMerchant zinciri; pazarı "yenile" değil ARZ canlandırır).
                    onListTap: { activeSheet = .inventory }
                )
                .padding(.horizontal, normalizeWidth(16))   // X60
                // İŞLEV #6 — hata dürüstlüğü: yalnız GERÇEK bakiye hatası
                // InsufficientBalance sheet'i açar; diğer her hata (network
                // dahil) gerçek mesajıyla toast olur — kullanıcı asla yanlış
                // "paran yetmedi" duymaz (error=nil reset'lerinde guard sessiz).
                .onReceive(storeItemsVM.$buyStoreError) { error in
                    routePurchaseError(error)
                }
                .onReceive(storeItemsVM.$bidStoreError) { error in
                    routePurchaseError(error)
                }
                // İŞLEV #3 — listeleme/silme başarısızlığı sessiz kalmaz:
                // sheet açık kalır (alanlar durur, retry doğal), hata söylenir.
                // dropFirst: @Published abonelik anında MEVCUT değeri replay eder;
                // app-ömürlü VM'deki bayat hata remount'ta hayalet toast atardı.
                // Gösterim sonrası nil'leme = tüketim (CaravanTopupsViewModel
                // buyItem başındaki errorMessage=nil deseninin ikizi).
                .onReceive(storeItemsVM.$createStoreItemError.dropFirst()) { error in
                    guard error != nil else { return }
                    notifyLedgerRefusal(error, title: AppLocale.t("market.err.list"))
                    storeItemsVM.createStoreItemError = nil
                }
                .onReceive(storeItemsVM.$deleteStoreItemError.dropFirst()) { error in
                    guard error != nil else { return }
                    notifyLedgerRefusal(error, title: AppLocale.t("market.err.delist"))
                    storeItemsVM.deleteStoreItemError = nil
                }
            }
            // X60 (Reader "hatlar oturmuyor"): dış 16 pt KALKTI. CaravanSection · searchBar
            // kendi 16 pt'lerini taşıyor (SK vitrini onları çıplak barındırır); dış pay onları 32 pt'ye itiyor,
            // OFFERS şeridi ve Premium kartı seçicinin ve pazar filtresinin 16 pt hattından kopuyordu.
            // Kenar payı artık yalnız kendi payı olmayan parçalarda (eşik başlığı, filtre, pazar, CaravanTabs).
            .frame(maxWidth: .infinity, alignment: .top)
            // Son satır yüzen sekme şeridinin arkasında kalmasın — ölçü tek
            // yerde (aynı kare turunda üç okuma yüzeyinde de ölçüldü).
            .padding(.bottom, AltSeritAcikligi.pay)
            }
            // Tüccar/Merchant bölgesi — düz %60 nötr veil doktrin atmosferini
            // örtüp "kırık" gösteriyordu (kullanıcı raporu); doktrine döner.
            .background { DoctrineAtmosphere() }
            .onAppear { setupView() }
            .onDisappear { showSearch = false }
            .onAppear { gorunur = true }
            .onDisappear { gorunur = false }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            .onReceive(refreshTimer) { _ in
                guard tazelemeIzni else { return }
                storeItemsVM.gameId = gameIdForCurrentIndex()
                storeItemsVM.loadFirstPage(
                    forceRefresh: true, limit: Self.pazarSayfaBoyu)
            }
            .onChange(of: showSearch) { _, new in
                if new {
                    searchFocused = true
                } else {
                    searchText = ""
                    searchFocused = false
                }
            }
            // İŞLEV #5 — çift-ateş kaldırıldı: filtre değişiminde yüklemeyi
            // MerchantItems (child, gerçek game id ile) tek başına yapar.
            .onChange(of: selectedItem, handleItemSelection)
            .scrollDismissesKeyboard(.immediately)
            .sheet(item: $activeSheet, onDismiss: {
                tezgahHatasi = nil
                // İŞLEV #4 — temiz tezgah: bayat bid/fiyat state'i bir sonraki
                // sheet'e sızmaz (A'ya bid yaz→vazgeç→B'ye tek tap senaryosu ölür).
                selectedItem = nil
                bidAskText = ""
                note = ""
                price = ""
                quantity = "1"
                total = ""
            }) { sheetType in
                sheetContent(for: sheetType)
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        // DeleteItemSheet sabit yükseklikli: hatayı kendi
                        // tuşlarının altında `hata:` ile taşır.
                        if let h = tezgahHatasi, !sheetType.silmeMi {
                            Text(h)
                                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                                .foregroundStyle(Color.rdlZararCH)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.vertical, normalizeHeight(8))
                                .background(Color.rdlGirdi)
                        }
                    }
            }

            // VITRIN-1 — "+" onarımı: eski `onItemTap == nil` guard'ı canlı
            // tek-akış Terminal'de butonu HİÇ render etmiyordu (legacy rota
            // ölüydü) → dükkan açma girişi kayıptı.
            if !showSearch {
                FloatingPlusButton(color: Color.rdlVurgu) {
                    HapticManager.fire(.tap)
                    activeSheet = .inventory
                }
                .padding()
            }
        }
    }

    @ViewBuilder
    private var searchBar: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField(AppLocale.t("Search..."), text: $searchText)
                    .focused($searchFocused)

                if !searchText.isEmpty {
                    // his:[YOK] — sheet kapatma (xmark) — kapanış hareketi zaten cevap veriyor.
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .background {
                if #available(iOS 26.0, *) {
                    RoundedRectangle(cornerRadius: 100)
                        .glassEffect()
                } else {
                    RoundedRectangle(cornerRadius: 100)
                        .fill(Color(UIColor.secondarySystemBackground))
                }
            }

            Button {
                HapticManager.fire(.tap)
                withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.7))) {
                    showSearch = false
                }
            } label: {
                Image(systemName: "xmark")
                    .resizable()
                    .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.vertical, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(12))
                    .background {
                        if #available(iOS 26.0, *) {
                            Circle()
                                .glassEffect()
                        } else {
                            Circle()
                                .fill(Color(UIColor.secondarySystemBackground))
                        }
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(8))
        .background(.clear)
    }

    /// İŞLEV #6 — buy/bid hata yönlendirme: metin gerçekten bakiye hatasıysa
    /// InsufficientBalance sheet'i; değilse dürüst toast (Add Funds CTA'sı
    /// yalnız gerçek bakiye kıtlığında görünür — integrity).
    private func routePurchaseError(_ error: String?) {
        guard let error, let item = selectedItem else { return }
        if error.localizedCaseInsensitiveContains("balance")
            || error.localizedCaseInsensitiveContains("insufficient") {
            activeSheet = .insufficientBalance(item: item)
        } else {
            notifyLedgerRefusal(error, title: AppLocale.t("market.err.trade"))
        }
    }

    /// İŞLEV #3 — sessiz başarısızlık yasak: hata SFX + haptik + toast
    /// (NewTerminalView handleError'ın üç-duyu grameri). Sheet kapatılmaz —
    /// kullanıcı alanları düzeltip yeniden dener.
    private func notifyLedgerRefusal(_ error: String?, title: String) {
        guard let error else { return }
        SFXManager.shared.playEnhanced(ActionSound.error)
        HapticManager.fire(.error)
        if activeSheet != nil {
            tezgahHatasi = title + " — " + error
            return
        }
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": title,
                "message": error,
                "icon": "exclamationmark.triangle.fill",
                "color": Color.hataMercanHex,
            ]
        )
    }

    private func setupView() {
        DispatchQueue.main.async {
            caravanVM.getCurrentCaravanRotation()
            caravanTopupsVM.load()
            storeItemsVM.gameId = gameIdForCurrentIndex()
            // Sayfa boyu AÇIKÇA geçilir: `tazelemeIzni`in "oyuncu sayfaladı mı"
            // ölçümü bu ekranın TOHUMLADIĞI sayfayı varsayar. Varsayılana
            // güvenmek, ölçüyle çağrının sessizce ayrışmasına kapı açardı.
            storeItemsVM.loadFirstPage(
                forceRefresh: true, limit: Self.pazarSayfaBoyu)
            gamesVM.loadFirstPage(forceRefresh: true)
        }
    }

    /// İŞLEV #5 — tek source-of-truth: gerçek oyun id'si GamesViewModel'den
    /// türetilir (MerchantItems.updateFilterAndLoad ile aynı mantık). 8sn
    /// timer artık filtreyi hardcoded id'ye/All'a EZEMEZ; 3+ oyunda da doğru.
    func gameIdForCurrentIndex() -> String? {
        guard selectedSearchIndex >= 1,
              gamesVM.games.indices.contains(selectedSearchIndex - 1)
        else { return nil }
        return gamesVM.games[selectedSearchIndex - 1].id
    }

    private func handleItemSelection(_ old: StoreItem?, _ new: StoreItem?) {
        guard let item = new else { return }
        // VITRIN-1 — al-sat onarımı: tap sheet makinesine gider. Owner →
        // delete sheet (mevcut davranış korunur), değilse → BuyItemModal
        // (buy/bid). selectedItem sheet kapanana dek dolu kalır —
        // insufficient-balance onReceive'i ve onDismiss temizliği onu okur.
        activeSheet = .itemDetail(item: item)
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
        switch sheetType {
        case .inventory:
            CreateStoreItem { selected in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    activeSheet = .openMerchant(item: selected)
                }
            }

        case .openMerchant(let item):
            OpenMerchant(
                item: item,
                price: $price,
                quantity: $quantity,
                total: $total,
                note: $note,
                cancelAction: { activeSheet = nil },
                listForSaleAction: {
                    tezgahHatasi = nil
                    storeItemsVM.createStoreItem(
                        userItemId: item.id,
                        price: price,
                        quantity: Int(quantity) ?? 1,
                        note: note
                    ) {
                        activeSheet = nil
                        storeItemsVM.refresh()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            // Item pazara LİSTELENDİ — kasa sesi (haptik zaten var).
                            SFXManager.shared.playEnhanced(.sell)
                            HapticManager.fire(.success)
                            activeSheet = .success
                        }
                    }
                }
            )
            .presentationDragIndicator(.visible)

        case .itemDetail(let item):
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet(
                    title: AppLocale.t("market.delete.title"),
                    description:
                        AppLocale.t("market.delete.body"),
                    hata: tezgahHatasi,
                    action: {
                        HapticManager.fire(.heavy)
                        tezgahHatasi = nil
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            activeSheet = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            } else {
                // VITRIN-1 — satın alma: MEVCUT buyStoreItem/bidStoreItem
                // servisleri; UI deseni ProSearchView'den birebir taşındı.
                NavigationStack {
                    BuyItemModal(
                        itemId: item.itemId,
                        bidAskText: $bidAskText,
                        imageUrl: item.imageUrl,
                        itemCode: item.itemCode,
                        itemText: item.name,
                        itemPrice: item.price,
                        itemCurrency: item.currency,
                        description: item.description,
                        note: $note
                    ) {
                        tezgahHatasi = nil
                        if !bidAskText.isEmpty {
                            storeItemsVM.bidStoreItem(id: item.id, bid: P1XSymbol.gonderim(bidAskText, birim: item.currency)) {
                                activeSheet = nil
                                selectedItem = nil
                            }
                        } else {
                            storeItemsVM.buyStoreItem(id: item.id) {
                                activeSheet = nil
                                userVM.getUserWallet(forceRefresh: true)
                                userVM.getUserItems(forceRefresh: true)
                                // Merchant dolum anı — kanonik RealizePop
                                // (ORDER CREATED emsalinin birebir grameri).
                                HapticManager.fire(.success)
                                NotificationCenter.default.post(
                                    name: .realizePop,
                                    object: RealizePayload(
                                        heroText: item.name.buyukHarf(.kod),
                                        subtitle: AppLocale.t("market.joinedCaravan"),
                                        magnitude: .medium,
                                        tone: .gain,
                                        sound: .reward
                                    )
                                )
                            }
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
            }

        case .success:
            Image_TextSheet(
                imageName: "success-2",
                text: AppLocale.t("market.listed")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)

        case .insufficientBalance(let item):
            // İŞLEV #6 — currency-aware künye: fiyat kendi para birimiyle;
            // bakiye USD ilanında cüzdan USD'si, item-currency (GOLD vb.)
            // ilanında o item'ın gerçek adedi (yanlış bakiye gösterimi biter).
            // PARA İŞARETİ (P1XSymbol.swift) — künyedeki BİRİM adı; backend
            // kodu "USD" ama oyuncunun cüzdanı P1X.
            let purseText: String = P1XSymbol.isSoftCurrency(item.currency)
                ? P1XSymbol.dolar(userVM.wallet?.usdBalance, dil: AppLocale.paraDili)
                // Envanter okunmadıysa "—" (okunamaz rolü); GOLD tek kaynaktan.
                : "\(userVM.esyaAdedi(item.currency).map { "\($0)" } ?? ZeroLaw.unknownTight) \(item.currency)"
            // SAYI POLİTİKASI §7b.2 FACT-4 (maliyet) + FACT-8 (yetersiz bakiye
            // uyarısı) — ikisi de daima TAM. Kısaltılmış fiyat ("12.3K"),
            // yanındaki tam bakiye ile karşılaştırılamıyordu.
            InsufficientBalanceSheet(
                itemPrice: P1XSymbol.tutar(item.price, birim: item.currency, dil: AppLocale.paraDili),
                yourBalance: purseText,
                bidAskText: $bidAskText,
                action: {
                    if !bidAskText.isEmpty {
                        storeItemsVM.bidStoreItem(id: item.id, bid: P1XSymbol.gonderim(bidAskText, birim: item.currency)) {
                            activeSheet = nil
                        }
                    }
                },
                addFunds: {
                    activeSheet = nil
                    if P1XSymbol.isSoftCurrency(item.currency) {
                        router.pushLFA()
                    } else {
                        router.pushPurchase(tab: .gold)
                    }
                },
                ctaTitle: P1XSymbol.isSoftCurrency(item.currency)
                    ? AppLocale.t("insufficient.cta.earnP1X")
                    : AppLocale.t("insufficient.cta.getGold")
            )
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
            // 🔴 ÖDEYEN%'in PAYDASI (2026-08-22) — CARAVAN EKRANI BİR PAYWALL
            // DEĞİLDİR. Merchant Zone oyun-içi parayla alışveriştir; ekranı
            // paydaya koymak, mağazayı hiç görmemiş yüzlerce ziyareti "ödeme
            // yüzeyi görüldü" saydırır ve ÖDEYEN%'i olduğundan DÜŞÜK
            // gösterirdi.
            //
            // GERÇEK PAYWALL ANI BUDUR: oyuncu duvara çarptı ve karşısına
            // GERÇEK PARAYLA Gold teklifi çıktı. `when:` şartı o yüzden var —
            // USD (P1X) dalında bu sheet oyuncuyu LFA'ya yollar, yani hiçbir
            // şey satmaz; o dal paydaya GİRMEZ.
            .paywallView(.caravanWall, when: item.currency != "USD")
        }
    }
}

/// MONEY IN — Caravan Threshold: düz "Merchant Zone" etiketi, kuşanılan House'un
/// PRESIDE ettiği bir eşik olur (soğuk-başlangıç kıtlığı → curated exclusivity).
/// Kuşanılmamışsa nötr "MERCHANT ZONE" (mevcut görünüm birebir). Statik, leaf-
/// izole, repeatForever YOK; brandGold yalnız IdentityTitleNameplate'in 5/5 yolu.
private struct CaravanThresholdHeader: View {
    /// Beşi de kazanılmış mı (`isProven(in:)`, tur 14) — `IdentityTitleNameplate.earned:` girdisi.
    /// ⚠ DÜZ DEĞER olarak parent'tan gelir, `@EnvironmentObject` DEĞİL:
    /// bu private struct bir yaprak ve ona yeni bir gözlemci bağlamak
    /// gereksiz re-render kaynağı doğurur. `userVM` zaten ana struct'ta
    /// enjekte; hesap orada yapılır, buraya yalnız sonuç iner.
    var setComplete: Bool = false

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(worn?.accent ?? Color.rdlVurgu)
                Text(AppLocale.t("caravan.zone.title"))
                    .font(.inter(normalize(20), weight: .bold))
                Spacer(minLength: 0)
            }
                // Z-07 — köken cümlesi (koşulu ÖLÇÜLDÜ: N-19 prod sorgusu,
                // vendor 63 canlı ilan): dōjō drop'u ile pazar fiyatı
                // arasındaki zincir tek satırda.
            // X60: köken cümlesi başlığın ALTINDA — yanında 20 pt başlıkla yarışıp iki satıra sıkışıyordu
            // (kare once/L-en-terminal-magaza). Metin, rol ve renk aynı.
            Text(AppLocale.t("caravan.zone.originLine"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlMetin)
            if let worn {
                // Kuşanılan House bu kervanı SAĞLIYOR — tüccar kuşanılan doktrini
                // KAZANILMIŞ ADIYLA tanır ve ona seslenir (aidiyet anı; transaction
                // değil). Rozet = nameplate (badge); altındaki cümle = tanınma (voice).
                // Unvan accent'te söylenir — brandGold DEĞİL (yalnız 5/5 kazanımda gold).
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    // 🔴 `earned:` 2026-08-24'te BAĞLANDI. Yukarıdaki yorum
                    // ("yalnız 5/5 kazanımda gold") bir vaatti ve karşılığı
                    // YOKTU: parametre hiçbir çağrıda geçilmiyordu, varsayılan
                    // `false` ⇒ 5/5 tamamlayan oyuncu da accent görüyordu.
                    // Kanonik helper: IdentitySet.isComplete(in:). `userVM`
                    // bu view'da zaten enjekte — yeni gözlemci doğmaz.
                    IdentityTitleNameplate(
                        earned: setComplete,
                        size: 10,
                        showRules: true
                    )
                    // Provisioner's Ledger — düz provision cümlesi GERÇEK-VERİ
                    // tanımayla DEĞİŞİR (upgrade, clutter değil): worn unvanı +
                    // persisted combo zirvesi + streak günü + ziyaretler-arası
                    // snapshot diff. Veri/eşik yoksa mevcut nötr cümleye düşer.
                    // Detay aşağıdaki CaravanLedgerLine'da.
                    CaravanLedgerLine(worn: worn)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, normalizeHeight(32))
    }
}

/// MONEY IN — Provisioner's Ledger: kuşanılan House'un düz "provisions the
/// STORMBORN" cümlesini GERÇEK-VERİ tanımayla yükseltir (yeni blok değil, aynı
/// satırın yerine geçer → clutter yok). Üç canlı sinyal, hepsi salt OKUNUR
/// (LFA-freeze — tap-zone/mekaniğe/tap-frekansa SIFIR dokunuş):
///   • worn.title/accent — kuşanılan House unvanı (IdentitySet).
///   • lfaPeakCombo — tüm-zamanların combo zirvesi (LFAPlayView persist eder;
///     yüksek-su-işareti). Eşik-altıysa SAYI GÖSTERİLMEZ → mevcut provision
///     cümlesine düşer (uydurma yok, koşullu render).
///   • lfaLastChainStreak — son streak günü (LFAOmegatsuResultHost persist eder).
/// BİRİKİM: caravanLedgerSeenPeak snapshot'ı — House'un GEÇEN ziyarette deftere
/// işlediği zirve. Bu ziyarette artış varsa "since you last stocked here +N"
/// olarak anlatıya döner, sonra snapshot bir sonraki dönüş için güncellenir
/// (OrderHomecomingBanner deseni). İlk ziyaret sessizce tohumlar. Leaf-izole,
/// repeatForever yok — tek-atış, per-instance computeOnce.
private struct CaravanLedgerLine: View {
    let worn: IdentitySet

    // Salt OKUMA — LFA gameplay'in persist ettiği gerçek rekorlar (yazılmaz).
    @AppStorage("lfaPeakCombo") private var peakCombo: Int = 0
    @AppStorage("lfaLastChainStreak") private var chainStreak: Int = 0

    // Anlamlı bir run eşiği — küçük/silik sayı "X-combo hand" olarak saçma
    // durmasın (sensei ritüelindeki >=100 disiplininin hafif sürümü).
    private let peakFloor = 50
    private let kSeen = "caravanLedgerSeenPeak"

    @State private var climb: Int = 0
    @State private var computed = false

    var body: some View {
        Group {
            if peakCombo >= peakFloor {
                recognition
            } else {
                // Veri yok/eşik altı → mevcut nötr provision cümlesi (uydurma yok).
                (
                    Text(AppLocale.t("caravan.house.provision.prefix"))
                        .foregroundColor(Color.rdlSolukIkincil)
                    + Text(worn.title)
                        .foregroundColor(worn.accent)
                    + Text(AppLocale.t("caravan.house.provision.suffix"))
                        .foregroundColor(Color.rdlSolukIkincil)
                )
                .font(.inter(normalize(10), weight: .medium))
                .lineLimit(2)
            }
        }
        .allowsHitTesting(false)
        .onAppear(perform: computeOnce)
    }

    private var recognition: some View {
        let peakStr = NumberFormatter.localizedString(
            from: NSNumber(value: peakCombo), number: .decimal)
        return VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // Birincil tanıma — unvan + gerçek zirve (+ varsa gün sayısı).
            (
                Text(AppLocale.t("caravan.house.ledger.prefix"))
                    .foregroundColor(Color.rdlSolukIkincil)
                + Text(worn.title)
                    .foregroundColor(worn.accent)
                + Text(AppLocale.t("caravan.house.ledger.hand", peakStr))
                    .foregroundColor(Color.rdlMetin)
                + Text(chainStreak > 0
                       ? (chainStreak == 1
                          ? AppLocale.t("caravan.house.ledger.daysOne")
                          : AppLocale.t("caravan.house.ledger.daysMany", chainStreak))
                       : ".")
                    .foregroundColor(Color.rdlSolukIkincil)
            )
            .font(.inter(normalize(10), weight: .medium))
            .lineLimit(2)

            // BİRİKİM payoff — yalnız geçen ziyaretten bu yana zirve arttıysa.
            if climb > 0 {
                let climbStr = NumberFormatter.localizedString(
                    from: NSNumber(value: climb), number: .decimal)
                (
                    Text(AppLocale.t("caravan.ledger.notes.prefix"))
                        .foregroundColor(Color.rdlSolukIkincil)
                    + Text("+\(climbStr)")
                        .foregroundColor(worn.accent)
                    + Text(AppLocale.t("caravan.ledger.notes.suffix"))
                        .foregroundColor(Color.rdlSolukIkincil)
                )
                .font(.inter(normalize(9), weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            }
        }
    }

    /// Snapshot diff — House'un deftere işlediği önceki zirveyle karşılaştır,
    /// artışı anlatıya çevir, sonra bir sonraki dönüş için güncelle. Tek kez.
    private func computeOnce() {
        guard !computed else { return }
        computed = true
        let d = UserDefaults.standard
        let seen = d.integer(forKey: kSeen)   // 0 = ilk kez (sessiz tohum)
        if seen > 0, peakCombo > seen {
            climb = peakCombo - seen
        }
        d.set(peakCombo, forKey: kSeen)
    }
}

#Preview {
    TerminalCaravanView()
        .environmentObject(MainFlowRouter())
        .environmentObject(CaravanViewModel())
        .environmentObject(CaravanTopupsViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(GamesViewModel())
        .environmentObject(UserViewModel())
}

private extension ActiveSheet {
    /// Kendi ilanının detayı = ilanı kaldırma sheet'i (`DeleteItemSheet`);
    /// hatayı kendi `hata:` satırıyla taşır, alt kaplama ona eklenmez.
    var silmeMi: Bool {
        if case .itemDetail(let item) = self {
            return FirebaseAuthService.shared.currentUser?.uid == item.sellerId
        }
        return false
    }
}
