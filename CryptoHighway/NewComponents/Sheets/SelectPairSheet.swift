//
//  SelectPairSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Kingfisher
import SwiftUI

struct SelectPairSheet: View {
    @EnvironmentObject var marketPlaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    
    var isBuyMode: Bool = true
    var onSelect: (PairData) -> Void
    
    @State private var selectedTab: Int = 0
    @State private var searchText: String = ""
    // PARA İŞARETİ (P1XSymbol.swift) — sekme ETİKETİ.
    // 🔴 index 2 = P1X sekmesi. Filtresi (aşağıda `case 2:`) ham
    // `quoteAsset.contains("USD")` ile çalışıyordu; sunucu 2026-04-11'den
    // beri `"P1X"` gönderiyor ⇒ sekme HER ZAMAN BOŞTU. Kardeşi `case 3:`
    // ("ITEM") çalışıyordu — asimetrik ikiz, kusurun en sinsi hâli.
    // dalga-8 (h.34): yumuşak para sekmesinin kısa etiketi "$" (P1X adı görünmez).
    private let tabs = ["Owned", "All", P1XSymbol.isaret, "ITEM"]
    
    init(isBuyMode: Bool = true, onSelect: @escaping (PairData) -> Void) {
        self.isBuyMode = isBuyMode
        self.onSelect = onSelect
        // Buy -> All (index 1), Sell -> Owned (index 0)
        self._selectedTab = State(initialValue: isBuyMode ? 1 : 0)
    }

    var filteredPairs: [PairData] {
        let tabFilteredList: [PairData]
        switch selectedTab {
        case 0:
            let ownedBaseItemIds = Set(userVM.userItems.map { $0.itemId })
            tabFilteredList = marketPlaceVM.pairs.filter { ownedBaseItemIds.contains($0.baseItemId) }
        case 1:
            tabFilteredList = marketPlaceVM.pairs
        case 2:
            // Yumuşak para (P1X) ile kote edilen çiftler — TEK GEÇİT.
            tabFilteredList = marketPlaceVM.pairs.filter {
                P1XSymbol.isSoftCurrency($0.quoteAsset)
            }
        case 3:
            tabFilteredList = marketPlaceVM.pairs.filter {
                $0.quoteAsset.contains("ITEM")
            }
        default:
            tabFilteredList = marketPlaceVM.pairs
        }

        if searchText.isEmpty {
            return tabFilteredList
        } else {
            return tabFilteredList.filter { pair in
                pair.baseItemName.localizedCaseInsensitiveContains(searchText)
                    || pair.quoteAsset.localizedCaseInsensitiveContains(
                        searchText
                    )
            }
        }
    }

    // 2026-07-19 görsel sentez P9 — tek-kahraman vitrini (WR vitrin dili):
    // listenin başında günün deterministik kahramanı. Gün-of-yıl rotasyonu —
    // sahte kıtlık YOK, geri sayım YOK, "son şans" YOK; bir kahraman,
    // gerisi koro. Yalnız arama boşken görünür.
    private var showcasePair: PairData? {
        let candidates = filteredPairs.filter { $0.baseItemCode != nil }
        guard !candidates.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        let sorted = candidates.sorted { $0.id < $1.id }
        return sorted[day % sorted.count]
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere()

            VStack(spacing: 0) {

                PairSearchField(searchText: $searchText)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                // MARK: - Custom Picker
                HStack {
                    FilterChipsView(
                        selection: $selectedTab,
                        items: tabs
                    )
                    Spacer()
                    // X377 · Onay 292 Kalem 4: liste başına TEK mühür, kaydırmanın DIŞINDA (emsal `HistoryView.swift:113-120`,
                    // kapsül biçimi). `TradingDisclaimerFooter` DEĞİL: eşya kuru kamu piyasa verisi değildir.
                    // Yazı ROLDEN (`.satir`, durum künyesi; emsal aynı ekranın kartı `TerminalCashCardInfo` «LAST KNOWN» kapsülü):
                    // HistoryView'un sabit 7 pt'si `dinamik_tip_guard` mandalını (anayasa R12, taban yalnız düşer) 1980 → 1981 kırıyordu.
                    Text(AppLocale.t("sim.badge"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.horizontal, normalizeWidth(6))
                        .padding(.vertical, normalizeHeight(2))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.rdlMetin.opacity(0.18), lineWidth: 0.5)
                        )
                        .skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(8))

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.05))

                // MARK: - List
                // 2026-07-20 fix (kullanıcı raporu) — skeleton YALNIZ liste
                // boşken: periyodik yenilemede isLoading kısaca true olup
                // dalı skeleton'a çeviriyordu → ScrollView yıkılıp yeniden
                // kuruluyor → scroll BAŞA atıyordu. Dolu liste artık yerinde
                // yenilenir (id'ler stabil, pozisyon korunur).
                if marketPlaceVM.isLoading && marketPlaceVM.pairs.isEmpty {
                    // Minimalizm: çıplak spinner yerine içerik-şekilli skeleton —
                    // gelecek listenin formunu önden gösterir (bağlamlı yükleme).
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(16)) {
                            ForEach(0..<6, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.rdlKart)
                                    .frame(height: normalize(56))
                                    .shimmering()
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                    }
                    .allowsHitTesting(false)
                } else {
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(16)) {
                            if filteredPairs.isEmpty {
                                // Boş durum: pair listesi hiç yüklenememiş olabilir
                                // (ör. ağ hatası — getPairs sessizce errorMessage'a
                                // düşüyordu). Kullanıcıyı çıkmaza sokma: hatayı
                                // göster + yeniden dene.
                                VStack(spacing: normalizeHeight(12)) {
                                    // ADIM-6 [6] — Owned sekmesi boşken jenerik
                                    // "No items found." bir çıkmazdı: sebep yok,
                                    // yol yok. Şablon: başlık → ilerleten buton
                                    // (All sekmesine — ilk item oradan alınır).
                                    if selectedTab == 0,
                                       !marketPlaceVM.pairs.isEmpty,
                                       searchText.isEmpty {
                                        Text(AppLocale.t("pair.owned.emptyTitle"))
                                            .font(.inter(14, weight: .semibold))
                                            .foregroundStyle(Color.rdlMetin)
                                        Button {
                                            HapticManager.fire(.tap)
                                            withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                                                selectedTab = 1
                                            }
                                        } label: {
                                            Text(AppLocale.t("pair.owned.buyFirst"))
                                                .font(.inter(13, weight: .black))
                                                .foregroundStyle(Color.rdlVurguUstu)
                                                .padding(.horizontal, normalizeWidth(20))
                                                .padding(.vertical, normalizeHeight(8))
                                                .background(Capsule().fill(Color.brandCyan))
                                                .skTekSatir()
                                        }
                                        .buttonStyle(LFAPressStyle())
                                    } else {
                                    Text(
                                        marketPlaceVM.errorMessage == nil
                                            ? "No items found."
                                            : "Pairs couldn't be loaded."
                                    )
                                    .font(.inter(14, weight: .semibold))
                                    .foregroundStyle(Color.rdlMetin)

                                    // Arama sonucu boşsa çıkmaz sokak bırakma.
                                    if !marketPlaceVM.pairs.isEmpty, !searchText.isEmpty {
                                        Text(AppLocale.t("pair.search.tryDifferent"))
                                            .font(.inter(12, weight: .regular))
                                            .foregroundStyle(Color.rdlSolukAcik)
                                    }

                                    if marketPlaceVM.pairs.isEmpty {
                                        Button {
                                            HapticManager.fire(.tap)
                                            marketPlaceVM.getPairs()
                                        } label: {
                                            Text(AppLocale.t("pair.sheet.tryAgain"))
                                                .font(.inter(13, weight: .bold))
                                                .foregroundStyle(Color.rdlVurguUstu)
                                                .padding(.horizontal, normalizeWidth(20))
                                                .padding(.vertical, normalizeHeight(8))
                                                .background(
                                                    Capsule().fill(Color.brandCyan)
                                                )
                                                .skTekSatir()
                                        }
                                    }
                                    }
                                }
                                .padding(.top, 40)
                            } else {
                                // P9 vitrin — önce arzu, sonra etiket.
                                if searchText.isEmpty, let hero = showcasePair {
                                    Button {
                                        SFXManager.shared.playEnhanced(ActionSound.select)
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        onSelect(hero)
                                    } label: {
                                        ShowcaseHeroCard(pair: hero)
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }

                                ForEach(filteredPairs) { pair in
                                    Button {
                                        SFXManager.shared.playEnhanced(ActionSound.select)
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        onSelect(pair)
                                    } label: {
                                        PairRowItem(pair: pair)
                                    }
                                    // §3C — BASILI-HÂLİ OLMAYAN BUTON ÖLÜ PİKSELDİR.
                                    // Emsal 11 satır yukarıda, AYNI sheet'te: hero
                                    // kartı `ScaleButtonStyle()` taşıyordu, liste
                                    // satırları taşımıyordu. Aynı eylem (parite seç),
                                    // iki farklı his. Kart benzeri etikette varsayılan
                                    // sönümleme fark edilmez — ölü piksel tam orada doğar
                                    // (metin butonlarında doğmaz, o yüzden onlara
                                    // dokunulmadı).
                                    .buttonStyle(ScaleButtonStyle())
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.bottom, normalizeHeight(40))
                    }
                    .scrollDismissesKeyboard(.immediately)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
    }
}

/// P9 — Tek-kahraman vitrin kartı: 2x satır yüksekliği, pixel-art ikon
/// merkezde, geniş negatif alan, hat/brand aksanında 1pt hairline çerçeve,
/// fiyat sağ altta küçük mono (önce arzu, sonra etiket). Animasyon yalnız
/// onAppear tek 0.3s fade.
struct ShowcaseHeroCard: View {
    let pair: PairData

    @State private var appearOpacity: Double = 0

    private var accent: Color {
        guard let code = pair.baseItemCode else { return .brandCyan }
        if code.hasPrefix("BUSHIDO_") { return IdentitySet.bushido.accent }
        if code.hasPrefix("TEMPEST_") { return IdentitySet.tempest.accent }
        if code.hasPrefix("TETSU_") { return IdentitySet.tetsu.accent }
        return .brandCyan
    }

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("pair.showcase.today"))
                .foregroundStyle(accent.opacity(0.85))
                .rdlYazi(.satir)

            ItemIcon(
                itemCode: pair.baseItemCode,
                imageUrl: pair.baseItemImageUrl,
                size: normalize(64)
            )

            Text(pair.baseItemName)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            HStack {
                Spacer()
                if pair.lastPrice != nil {
                    // X377 · Onay 292 Kalem 4: liste satırıyla tek kapı (`SKCiftFiyati`; eşya kotasında ham `\(price)` değil tam miktar).
                    Text(SKCiftFiyati.metin(pair.lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))
                        .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color.rdlSolukAcik)
                }
            }
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlDerinlik)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                )
        )
        .opacity(appearOpacity)
        .onAppear {
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { appearOpacity = 1 }
        }
    }
}

struct PairRowItem: View {
    let pair: PairData

    var body: some View {
        HStack {
            // Sol Taraf: İkon ve İsim
            ItemIcon(
                itemCode: pair.baseItemCode,
                imageUrl: pair.baseItemImageUrl,
                size: normalizeWidth(32)
            )
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(pair.baseItemName)/\(P1XSymbol.birimAdi(pair.quoteAsset, itemAdi: pair.quoteItemName, dil: AppLocale.paraDili))")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Text(String(format: AppLocale.t("market.vol"), formatToShortNumber(pair.volume24h, dil: AppLocale.paraDili)))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukAcik)
            }

            Spacer()

            // Sağ Taraf: Fiyat
            VStack(alignment: .trailing, spacing: 2) {
                // X371: fiyatı hiç olmamış çift «—» soluk (eskiden boş; emsal emir sayfası fiyat satırı, X352).
                // X377 · Onay 292 Kalem 4: fiyat kotasyon kapısından (`SKCiftFiyati` → `P1XSymbol.tutar`); ham sunucu metni değil.
                Text(SKCiftFiyati.metin(pair.lastPrice, quoteAsset: pair.quoteAsset, quoteItemName: pair.quoteItemName, dil: AppLocale.paraDili))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(pair.lastPrice == nil ? Color.rdlSoluk : Color.rdlMetin)

                // Fiyat değişimi — X371: 24 saatte işlem yoksa Server'ın 0'ı ölçüm değil → «—» soluk (`SKCiftDegisim`);
                // bilinen sıfır «%0,00» yön rengi almaz (eskiden her satır YEŞİL «%0,00»).
                let degisim = SKCiftDegisim.bilinen(hacim: pair.volume24h, degisim: pair.priceChange24h)
                let yon = SKCiftDegisim.yon(degisim)
                Text(verbatim: SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2))   // EN -1.23% · TR -%1,23; bilinmeyen — (KARAR 52 i)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(yon < 0 ? Color.rdlZararCH : (yon > 0 ? Color.rdlKazancCH : Color.rdlSoluk))
                    // Onay 292 Kalem 2: kalıcı «—» (24 saatte işlem yok) adsız durur → «24 saatlik değişim BİLİNMİYOR».
                    .accessibilityLabel(SKCiftDegisim.sesi(degisim, metin: SKSayi.yuzde(degisim ?? .nan, dil: AppLocale.paraDili, hane: 2)))
            }
        }
        .padding(normalize(12))
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
    }
}
