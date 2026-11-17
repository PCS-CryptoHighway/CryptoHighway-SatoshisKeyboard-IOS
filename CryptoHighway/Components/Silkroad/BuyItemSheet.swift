import Kingfisher
import SwiftUI

struct BuyItemModal: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var itemsVM: ItemsViewModel
    /// C-15 (2026-08-15) — bedel İLERLEME olarak: kese satırı karar anında
    /// proaktif görünür (bugüne dek yalnız yetersiz-bakiye HATASINDA
    /// reaktifti). İki çağıran da (ProSearch/TerminalCaravan) userVM taşır.
    @EnvironmentObject var userVM: UserViewModel

    var itemId: String
    @Binding var bidAskText: String
    var imageUrl: String
    var itemCode: String? = nil
    var itemText: String
    var itemPrice: String
    var itemCurrency: String
    var description: String
    @Binding var note: String
    var action: () -> Void

    @State private var isFailed: Bool = false
    @State private var showDetail: Bool = false
    // ⓘ detay çekimi düşerse buton "ölü" hissetmesin — satır-içi arıza.
    @State private var infoError: String? = nil

    /// Kuşanılan doktrin accent'i — sahne ışığı + lore rengi (nötr → brandCyan;
    /// TradeSuccessSheetView wornAccent grameriyle aynı).
    private var stageAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? .brandCyan
    }

    // MARK: - C-15 kese satırı (proaktif have/need)

    /// Oyuncunun bu ilanın para birimindeki gerçek varlığı.
    /// SAYI POLİTİKASI §7b.2 — satın alma yüzeyinde bakiye DAİMA TAM
    /// (kısaltılmış bakiye üstteki tam fiyatla karşılaştırılamaz).
    private var purseAmount: Double {
        // dalga-8: ham `== "USD"` ölüydü (sunucu "P1X" gönderir) → kese 0 ve
        // av mesafesi = tam fiyat çıkıyordu. Tek geçit `isSoftCurrency`.
        if P1XSymbol.isSoftCurrency(itemCurrency) {
            return Double(userVM.wallet?.usdBalance ?? "0") ?? 0
        }
        return Double(
            userVM.userItems.first(where: { $0.itemCode == itemCurrency })?
                .availableQuantity ?? 0
        )
    }

    private var purseSufficient: Bool {
        purseAmount >= (Double(itemPrice) ?? 0)
    }

    // MARK: - AV DEFTERİ · işaret (2026-09-12 · 21.19)

    /// Bu ilana OLAN MESAFE — iki sunucu sayısının FARKI, hesap değil OKUMA.
    ///
    /// ⚠ Burada mesafe GERÇEKTEN var: ilan fiyatı da bakiye de sunucudan gelen
    ///   sayılar. Kilitli relic hedefinde `0` gönderiliyor çünkü orada
    ///   ölçülecek bir şey YOK (rastgele düşüş); burada `0` göndermek YALAN
    ///   olurdu — bu yüzden iki çağrı yeri aynı alanı farklı doldurur ve
    ///   ikisinin de gerekçesi yazılıdır.
    ///
    /// ⚠ YALNIZ P1X (yumuşak para) ilanı: USD ilanının mesafesi bu hattın
    ///   dili değildir ve gerçek para hiçbir hedefin ölçüsü olamaz.
    private var isaretMesafesi: Int64? {
        guard P1XSymbol.isSoftCurrency(itemCurrency) else { return nil }
        // Cüzdan okunmadıysa mesafe YOK — tam fiyatı mesafe diye basmak
        // okunmamış bakiyeyi 0 saymaktır (okunamaz rolü).
        guard userVM.wallet != nil else { return nil }
        guard let fiyat = Double(itemPrice), fiyat > 0 else { return nil }
        let fark = fiyat - purseAmount
        return fark > 0 ? Int64(fark.rounded(.down)) : 0
    }

    /// Künye metni — USD ilanında cüzdan P1X'i (TAM, exactAmount), item-currency
    /// ilanında o item'ın adedi (Int, kısaltmasız). İŞLEV #6 emsali birebir.
    private var purseText: String {
        if P1XSymbol.isSoftCurrency(itemCurrency) {
            return P1XSymbol.dolar(userVM.wallet?.usdBalance, dil: AppLocale.paraDili)
        }
        // Envanter okunmadıysa "—" (okunamaz rolü); GOLD tek kaynaktan.
        let qty = userVM.esyaAdedi(itemCurrency).map { "\($0)" } ?? ZeroLaw.unknownTight
        return "\(qty) \(itemCurrency)"
    }

    private var purseLine: some View {
        Text(String(format: AppLocale.t("merchant.purse.line"), purseText))
            .rdlYazi(.bolum)
            .foregroundStyle(purseSufficient ? Color.rdlSolukIkincil : Color.rdlZararCH.opacity(0.85))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Katedral zemin — Silkroad'un düz eski zemini bölge diliyle
                // (DoctrineAtmosphere) değişti; kuşanma yoksa nötr parite.
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))
                    .ignoresSafeArea()
                VStack {
                    VStack {
                        HStack {
                            Spacer()
                            // B · KÖPRÜ — item detayını açar.
                            Button {
                                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                infoError = nil  // yeni deneme — bayat satır temizlenir
                                itemsVM.getItemsById(id: itemId) {
                                    showDetail = true
                                }
                            } label: {
                                if itemsVM.getItemsByIdLoading {
                                    // İstek uçuşta — kilit + spinner (ölü buton yok).
                                    ProgressView()
                                        .tint(Color.rdlSolukIkincil)
                                        .frame(
                                            width: normalizeWidth(20),
                                            height: normalizeWidth(20)
                                        )
                                } else {
                                    Image("Info")
                                        .resizable()
                                        .renderingMode(.template)
                                        .frame(
                                            width: normalizeWidth(20),
                                            height: normalizeWidth(20)
                                        )
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                }
                            }
                            .disabled(itemsVM.getItemsByIdLoading)

                        }
                        .padding(normalize(16))

                        if let infoError {
                            // Sessiz no-op yasak — AuthGuardLine grameri.
                            AuthGuardLine(.fault, infoError)
                                .padding(.horizontal, normalizeWidth(24))
                                .padding(.bottom, normalizeHeight(4))
                        }

                        if isFailed {
                            Image("joystick")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(108),
                                    height: normalizeHeight(116)
                                )
                                .padding(.top, normalizeHeight(12))
                        } else {
                            ItemIcon(
                                itemCode: itemCode,
                                imageUrl: imageUrl,
                                size: normalizeWidth(108)
                            )
                            // Oturma ışığı — relic zemine oturur (ItemStageView
                            // zemin-ışığı motifinin tek hafif katmanı; statik).
                            .background(
                                Ellipse()
                                    .fill(stageAccent.opacity(0.10))
                                    .frame(
                                        width: normalizeWidth(150),
                                        height: normalizeWidth(60)
                                    )
                                    .blur(radius: 8)
                                    .offset(y: normalizeHeight(38))
                            )
                            .padding(.top, normalizeHeight(12))
                        }

                        HStack {
                            Text(itemText)
                                .font(.inter(normalize(14), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)

                            // Fiyat plakası — mono tabular (terminal rakam ailesi).
                            // SAYI POLİTİKASI §7b.2 FACT-4/FACT-5 — bu bir SATIN
                            // ALMA ONAY yüzeyi: ödenecek rakam asla kısaltılmaz.
                            Text(
                                // SATIN ALMA ONAY yüzeyi: yumuşak para sanal $
                                // (÷100, h.34), GOLD/ITEM kendi adıyla.
                                P1XSymbol.tutar(itemPrice, birim: itemCurrency, dil: AppLocale.paraDili)
                            )
                            .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .bold))
                            .tracking(0.5)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(Color.rdlMetin)

                        }
                        .padding(.top, normalizeHeight(8))

                        // C-15 — KESE SATIRI (InsufficientBalanceSheet'in
                        // "YOUR PURSE" ledger grameri, artık PROAKTİF):
                        // oyuncu ödemeyi denemeden neye sahip olduğunu görür.
                        // Currency-aware (İŞLEV #6 emsali): USD ilanı → cüzdan
                        // P1X'i; item-currency ilanı → o item'ın gerçek adedi.
                        // Yetersizse dürüst uyarı rengi — baskı dili YOK
                        // (E-05 kuralı: ödeme butonunun üstünde baskı aracı olmaz).
                        purseLine
                            .padding(.top, normalizeHeight(4))

                        // 🔴 KOZMETİK İFŞASI — ÖDEME ANINDA (PK-doktrin-10).
                        //
                        // Kimlik parçaları oyunun en pahalı Gold kalemleri
                        // arasında ve HİÇ stat vermiyorlar. Bu, mimaride
                        // kapalı (`kozmetik_stat_kapisi_guard`) ama oyuncuya
                        // HİÇBİR YÜZEYDE söylenmiyordu — ölçüldü: "stat
                        // vermez" cümlesi yalnız `vip.guardrail`de vardı, o da
                        // VIP için.
                        //
                        // Oyuncunun parasını verdiği AN, ne aldığını ve ne
                        // ALMADIĞINI bilmelidir. Bu bir uyarı değil bir
                        // BEYANDIR: satılan şey görünüştür, güç değil.
                        //
                        // ⚠ ALTIN DEĞİL: bu bir kazanım işareti değil bir
                        // ifşa satırı; brandGold kazanılmışa ayrılmıştır.
                        if let code = itemCode, IdentitySet.kozmetikParcaMi(code) {
                            Text(AppLocale.t("merchant.buy.cosmeticOnly"))
                                .rdlYazi(.bolum)
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, normalizeWidth(40))
                                .padding(.top, normalizeHeight(8))
                        }

                        // RelicLore — bilinen item'a tek satır kazınmış kimlik;
                        // bilinmeyen kodda nil = dürüst sessizlik (satır çizilmez).
                        if let code = itemCode, let lore = RelicLore.line(for: code) {
                            Text(lore)
                                .font(.inter(normalize(11), weight: .medium))
                                .italic()
                                .foregroundStyle(stageAccent.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, normalizeWidth(40))
                                .padding(.top, normalizeHeight(8))
                        }

                        Text(description)
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(Color.rdlMetin.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(48))
                            .padding(.top, normalizeHeight(16))

                        TextField(
                            "",
                            text: $note,
                            prompt:
                                Text(
                                    "Add a short note for the seller (optional)."
                                )
                                .italic()
                                .foregroundStyle(Color.rdlSolukIkincil)
                        )
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        .textFieldStyle(.plain)
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(20))
                        .padding(.leading, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(2))
                                .foregroundStyle(Color.rdlGirdi)
                        )
                        .padding(.top, normalizeHeight(24))
                        .padding(.horizontal, normalizeWidth(24))

                        Spacer()
                    }
                }
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .center
                )
            }
            .navigationDestination(isPresented: $showDetail) {
                if let item = itemsVM.item {
                    ItemDetailView(
                        imageUrl: item.imageUrl,
                        itemName: item.name,
                        game: item.game ?? "",
                        category: item.category ?? "",
                        description: item.description
                    )
                } else {
                    // FIX (audit HIGH): prod'da Türkçe kırmızı debug placeholder gösteriliyordu.
                    // Temiz, kullanıcı-dostu boş-durum mesajı.
                    Text(AppLocale.t("merchant.buy.unavailable"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(normalize(16))
                }
            }
            // dropFirst: app-ömürlü VM'nin bayat hatası abonelik anında replay
            // edilmesin; gösterim sonrası nil'leme = tüketim (CaravanTopups deseni).
            .onReceive(itemsVM.$getItemsByIdError.dropFirst()) { error in
                guard let error else { return }
                HapticManager.fire(.error)
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { infoError = error }
                itemsVM.getItemsByIdError = nil
            }
            .presentationDetents([.height(normalizeHeight(454))])
            .presentationDragIndicator(.visible)
            .scrollDismissesKeyboard(.interactively)
            // BID/ASK sayı klavyesi: "Tamam" + dışarı dokunuş (`SKSayiKlavyesi`).
            .skSayiKlavyesiKapanisi(cubuk: true)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: normalizeHeight(6)) {
                // ⛏ AV DEFTERİ — TEKLİF ve SATIN ALMA yanında ÜÇÜNCÜ YOL:
                //   "alamıyorum, ama İŞARETLİYORUM". P1X REZERVE ETMEZ,
                //   fiyat söylemez, satın alma çağrısı yapmaz.
                //
                // ⚠ CTA DEĞİL: BUY bu sayfanın tek birincil eylemi kalır.
                //   Satır köprü grameriyle çizilir (9pt mono, düşük opaklık) —
                //   üçüncü bir düğme hiyerarşisi doğmaz.
                // ⚠ YALNIZ ULAŞILAMAYANA: kese yetiyorsa işaret anlamsızdır
                //   (zaten alabilirsin) ve satır HİÇ çizilmez.
                if let mesafe = isaretMesafesi, mesafe > 0, let kod = itemCode {
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .light)
                        HuntViewModel.shared.bildir(
                            slot: 1,
                            hedefTuru: "kervan-ilani",
                            hedefKodu: kod,
                            categoryId: nil,
                            ilkMesafe: String(mesafe),
                        )
                    } label: {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(HuntMetin.t("hunt.action.mark"))
                                .tracking(2)
                            Text(verbatim: "·")
                            // dalga-8 (h.34): mesafe P1X → sanal $ (÷100).
                            Text(HuntMetin.tf("hunt.distance.p1x",
                                              P1XSymbol.dolar(Double(mesafe), dil: AppLocale.paraDili)))
                        }
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: normalizeHeight(44))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(HuntMetin.tf("hunt.a11y.mark", itemText))
                    .padding(.horizontal, normalizeWidth(32))
                }

                HStack {
                    BidAskButton(bidAskText: $bidAskText)

                    Spacer()

                    Button {
                        hapticFeedback()
                        action()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(8))
                                .frame(
                                    width: normalizeWidth(148),
                                    height: normalizeHeight(42)
                                )
                                .foregroundStyle(Color.rdlKazancCH)

                            let actionTitle: String =
                                bidAskText
                                    .trimmingCharacters(
                                        in: .whitespacesAndNewlines
                                    )
                                    .isEmpty ? AppLocale.t("BUY") : AppLocale.t("BID/ASK")

                            // Uygulama dili (LocalizedStringKey cihaz dilini okurdu).
                            Text(verbatim: actionTitle)
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                    }
                    .buttonStyle(LFAPressStyle())
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.vertical, normalizeHeight(8))
                }
            }
        }
    }
}
