import SwiftUI

/// Pro arama / coin listesi satırı (`ProSearchView` `.signal` · `ProView.CoinSelectSheet`; ikisi de bugün ölü yüzey).
///
/// X232 (2026-11-14): fiyat eskiden `ticker.lastPrice`tı — `MarketViewModel.fetchAllTickers`in `String(currentPrice)`ı,
/// yani CoinGecko `coins/markets` (sunucuda 30 sn önbellek, zaman damgası yok; X232 ölçümü BTC $50–60 geride), biçimsiz
/// ve canlı etiketi olmadan. Artık fiyat depodan (`PriceStore`: WS ya da X227 yedeği `/market/prices.olcum`) ve yalnız
/// depodaki fiyat coin eşiği içindeyken basılır; değilse «—» (erişilebilirlik OFFLINE). 24 sa yüzdesi ve hacim
/// CoinGecko'dan kalır — canlı fiyat değil (X163 §4). Nöbet: `x232_pro_liste_fiyat_guard`.
struct CryptoTickerRow: View {
    let ticker: Ticker24h

    @ObservedObject private var depo = PriceStore.shared
    /// Tazelik saati (`PriceStore.tazelikTiki`, 1 sn): yeni yazım gelmese de eşik geçince fiyat «—»ye düşer.
    @State private var simdi = Date().timeIntervalSince1970

    /// Depodaki fiyat, yalnız coin eşiği içindeyse (X227 `YedekFiyat.taze`); değilse nil → «—».
    private var canliFiyat: Double? {
        guard let f = depo.tickers[ticker.symbol]?.price, f > 0,
              depo.taze(ticker.symbol, simdi: simdi) else { return nil }
        return f
    }

    private var baseSymbol: String {
        ticker.symbol.hasSuffix("USDT")
            ? String(ticker.symbol.dropLast(4))
            : ticker.symbol
    }

    /// K163 (c): Binance açılışı depoda varken yüzde depodan (canlı ÷ open24h − 1, Pro başlığıyla aynı); yoksa CoinGecko (d).
    private var yuzde24: Double {
        if depo.gun24Acilis[ticker.symbol] != nil, let p = depo.tickers[ticker.symbol]?.changePercent { return p }
        return Double(ticker.priceChangePercent) ?? .nan
    }

    /// X381 · Onay 292 Kalem 1: renk basılan (2 haneye yuvarlanmış) yüzdenin yönünden; sıfır görünen «%0,00» nötr.
    /// Kazanç / zarar tonu aynı kartın Pro kardeşinin belirteci (`rdlKazancCH` / `rdlZararCH`; sistem rengi Y1 ihlaliydi).
    private var yuzdeRengi: Color {
        yuzde24.isFinite ? skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) : Color.rdlSoluk
    }

    var body: some View {
        HStack {
            CoinIconView(symbol: baseSymbol, size: normalizeWidth(32))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("\(baseSymbol)/USDT")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                // X352: bilinmeyen hacim ("" — `fetchAllTickers`) «—»; `formatToShortNumber` boşu "0" basardı.
                Text(String(format: AppLocale.t("market.vol"), ticker.quoteVolume.isEmpty ? "—" : formatToShortNumber(ticker.quoteVolume, dil: AppLocale.paraDili)))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.celikSoluk)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Group {
                    if let f = canliFiyat {
                        Text(verbatim: SKSayi.fiyat(f, dil: AppLocale.paraDili))
                            .foregroundStyle(Color.rdlMetin)
                    } else {
                        Text(verbatim: "—")
                            .foregroundStyle(Color.rdlSoluk)
                            .accessibilityLabel(Text(AppLocale.t("sk.rozet.cevrimdisi")))
                    }
                }
                .font(.inter(normalize(14), weight: .bold))
                Text(verbatim: SKSayi.yuzde(yuzde24, dil: AppLocale.paraDili, hane: 2))   // EN -1.23% · TR -%1,23 (KARAR 52 i)
                    .font(.inter(normalize(12), weight: .medium))
                    // X346: bilinmeyen yüzde (.nan → «—») soluk, yeşil değil (aynı satırın bilinmeyen fiyat kalıbı).
                    .foregroundStyle(yuzdeRengi)
                    // Onay 291 kalem 2: liste satırının yüzdesi, geçici «—» (`.nan`); fiyatın «—»su «ÇEVRİMDIŞI» kalır.
                    .sk24SaatSesi(SKSayi.yuzde(yuzde24, dil: AppLocale.paraDili, hane: 2), bekleniyor: !yuzde24.isFinite)
            }
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlDerinlik)   // opak satır paneli (E-1 kuralı)
                .stroke(Color.rdlCizgi, lineWidth: 1)
        )
        .onReceive(depo.tazelikTiki) { simdi = $0.timeIntervalSince1970 }
    }
}
