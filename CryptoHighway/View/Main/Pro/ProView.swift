// ═══════════════════════════════════════════════════════════════════════════
// i18n:[ÖLÜ] — DİRİLTİLDİ VE AYNI GÜN GERİ ALINDI (2026-09-15). ÖLÇÜMLE.
// ═══════════════════════════════════════════════════════════════════════════
//
// 🔴 BENİM HATAM, ADIYLA: bu ekranı "ölü yüzey" diye diriltip yan menüye
//    bir kapı açtım. Sonra probe rota tablosunu okurken gördüm ki PRO
//    SEKMESİ ZATEN CANLI (`MainTabView` `showProTab = true`, kök görünüm
//    `CryptoView`, 996 satır) ve `ProView` onun KÜÇÜK BİR KOPYASI:
//
//      ProView    HeaderView · ProCoinCard · TimeSelect · grafik · footer
//      CryptoView AYNILARI + ProActionPanel + pozisyon/emir listeleri +
//                 ReforgeTrialBridgeLine + KeyNetworkSerit +
//                 MarketProvenanceLine + coachmark + odak odası
//
//    Yani açtığım kapı, oyuncuyu zaten sahip olduğu bir ekranın DAHA
//    FAKİR hâline götürüyordu. Kapı aynı turda kapatıldı.
//
// ⚠ EKSİK SORU ŞUYDU: "bu ekran çağrılıyor mu?" diye sordum ve hayır
//   cevabını diriliş gerekçesi saydım. Sorulması gereken İKİNCİ soru
//   "BU İŞİ BAŞKA KİM YAPIYOR?" — `CryptoHighwayHome` ve `MineRift` için
//   bu soruyu sormuştum, burada SORMADIM çünkü dosya kendi başına eksiksiz
//   ve dürüst görünüyordu. Eksiksizlik, tekliğin kanıtı değildir.
//
// 🟢 YİNE DE ÜÇ BORÇ ÖDENDİ VE ÖYLE KALIYOR (dosya bir gün gerekirse
//    borçsuz doğsun):
//      ① WebView grafiği → yerli `MarketChartSection` (tek motor kararı)
//      ② çıplak grafik → üç hâlli (yükleniyor · veri yok · hata+yeniden dene)
//      ③ çift fetch → tek sahip
//
// SİLİNMİYOR (hüküm 21.137).
// ═══════════════════════════════════════════════════════════════════════════
import SwiftUI

struct ProView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var authVM: AuthViewModel

    /// Default coin — kullanıcı sembol değiştirmek için tap'lar (CoinSelectSheet).
    /// "BTC" first-paint'te lokal state, REST fetch ondan sonra gerçek price set eder.
    @State private var selectedSymbol: String = "BTC"
    @State private var selectedInterval: String = "1D"
    @State private var showCoinSelectSheet: Bool = false

    var body: some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                VStack(spacing: 0) {
                    // 1) Selected coin card — Terminal'in TerminalMerchantsCard
                    // hizasında (sol üst, .padding.top 12, horizontal 16).
                    ProCoinCard(
                        symbol: selectedSymbol,
                        price: marketVM.lastPrice,
                        dayChangePct: marketVM.dayChangePct,
                        degisimBilinen: marketVM.dayChangeBilinen,   // X346: varsayılan `true` bilinmeyeni 0 basardı
                        action: {
                            hapticFeedback()
                            showCoinSelectSheet = true
                        }
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))

                    // 2) Time interval seçici
                    // K163 (b): üstte 12 pt (coin kartı), altta grafik bölümünün 8 pt üst boşluğu.
                    TimeSelect(selectedTime: $selectedInterval,
                               komsuPayi: AralikKomsuPayi(ust: normalizeHeight(12), alt: normalizeHeight(8)))
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    // 3) Çizgi grafik — DİRİLİŞ BEDELİ ÖDENDİ (2026-09-15).
                    //
                    // 🔴 ESKİSİ `TradingChart` İDİ: WKWebView içinde çalışan
                    //    ikinci bir grafik motoru. Bu ekran canlandırılırken
                    //    üç şey birden düzeldi:
                    //
                    //    ① TEK MOTOR — Reader kararı ("iki motoru tekleştir").
                    //      Yerli `PriceLineChart` yön rengini ve dürüst
                    //      hareketini taşıyor; WebView taşımıyor.
                    //    ② HÂL MAKİNESİ — `TradingChart` çıplaktı: veri
                    //      gelmezse ekranda boş bir alan kalırdı, yani
                    //      BAŞARISIZLIK BOŞLUK GİBİ görünürdü (A7). Şimdi
                    //      `MarketChartSection` üç hâli de söylüyor:
                    //      yükleniyor · veri yok · hata + yeniden dene.
                    //    ③ FİLİGRAN — `simulatedChartWatermark` artık
                    //      `PriceLineChart`in İÇİNDE; yüzey onu unutamaz.
                    //
                    // ⚠ VE FETCH'İN TEK SAHİBİ VAR: `MarketChartSection` kendi
                    //   `.task(id:)`iyle çekiyor. Bu yüzden bu ekranın eski
                    //   `loadChart()` çağrıları KALDIRILDI — ikisi birden
                    //   koşsaydı her sembol değişiminde ÇİFT istek giderdi.
                    MarketChartSection(
                        selectedSymbol: selectedSymbol,
                        selectedTime: selectedInterval
                    )
                    .padding(.top, normalizeHeight(8))

                    Spacer(minLength: normalizeHeight(40))
                }

                    // 🔴 BEYAN SAYFANIN SONUNDA — READER KARARI (2026-09-15):
                    //    *"kaldıramam dediğin şeyi SAYFANIN SONUNA yaz."* +
                    //    *"beyan ve beyanın yazıldığı kutu KÜTÜK GİBİ duruyor."*
                    //    Metin silinmedi/zayıflamadı; yalnız YERİ değişti.
                    TradingDisclaimerFooter()
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(16))
            }

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { DoctrineAtmosphere() }
        .sheet(isPresented: $showCoinSelectSheet) {
            CoinSelectSheet(selectedSymbol: $selectedSymbol)
        }
        .onAppear {
            // ⚠ GRAFİK ÇEKİMİ BURADA DEĞİL: tek sahibi `MarketChartSection`.
            //   Coin listesi ayrı bir kanal, o burada çekilir.
            if marketVM.allTickers.isEmpty {
                marketVM.fetchAllTickers()
            }
        }
    }
}

// MARK: - Coin Select Sheet

private struct CoinSelectSheet: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @Binding var selectedSymbol: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    private var filtered: [Ticker24h] {
        let base = searchText.isEmpty
            ? marketVM.allTickers
            : marketVM.allTickers.filter { $0.symbol.localizedCaseInsensitiveContains(searchText) }
        return base.sorted {
            (Double($0.quoteVolume) ?? 0) > (Double($1.quoteVolume) ?? 0)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppLocale.t("pro.coinSelect.title"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Spacer()
                Button {
                    hapticFeedback()   // 12.0
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
            .padding(.bottom, normalizeHeight(8))

            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search coins…", text: $searchText)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: 100)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .padding(.horizontal, normalizeWidth(16))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(filtered, id: \.symbol) { ticker in
                        let baseSymbol = ticker.symbol.hasSuffix("USDT")
                            ? String(ticker.symbol.dropLast(4))
                            : ticker.symbol
                        Button {
                            hapticFeedback()
                            selectedSymbol = baseSymbol
                            dismiss()
                        } label: {
                            CryptoTickerRow(ticker: ticker)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(16))
            }
        }
        .background { DoctrineAtmosphere() }
        .onAppear {
            if marketVM.allTickers.isEmpty {
                marketVM.fetchAllTickers()
            }
        }
    }
}

#Preview {
    ProView()
}
