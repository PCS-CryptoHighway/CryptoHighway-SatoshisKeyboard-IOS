// SymbolFormatting.swift
import Foundation

/// "BTCUSDT" -> "BTC / USDT"
/// "ETHTRY"  -> "ETH / TRY"
/// Eşleşmezse son 4 harften böler: "XXXXYYYY" -> "XXXX / YYYY"
func prettySymbol(_ raw: String) -> String {
    let s = raw.uppercased()
    // Binance'te sık görülen quote'lar (gerektikçe ekleyebilirsin)
    let quotes = [
        "USDT", "USDC", "BUSD", "FDUSD", "TUSD", "DAI",
        "TRY", "EUR", "BRL", "UAH",
        "BTC", "ETH", "BNB", "TRX", "DOGE", "SOL", "ARB", "OP", "SEI",
        "USD",
    ]
    if let q = quotes.first(where: { s.hasSuffix($0) }) {
        let base = String(s.dropLast(q.count))
        return base.isEmpty ? s : "\(base) / \(q)"
    }
    // Fallback: son 4 karakterden böl
    if s.count > 4 {
        let idx = s.index(s.endIndex, offsetBy: -4)
        return "\(s[..<idx]) / \(s[idx...])"
    }
    return s
}

//MARK: Formatted Pnl
func formattedPnl(_ pct: Double) -> String {
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US_POSIX")
    nf.numberStyle = .decimal
    nf.minimumFractionDigits = 2
    nf.maximumFractionDigits = 2
    let sign = pct >= 0 ? "+" : "-"
    return "\(sign)\(nf.string(from: NSNumber(value: abs(pct))) ?? "0,00")%"
}

//MARK: Formatted Price
func formattedPrice(_ p: Double) -> String {
    let v = abs(p)  // işareti dışarıdan yöneteceğiz
    let frac: Int
    if v == 0 {
        frac = 2
    } else if v < 0.0001 {
        frac = 8
    } else if v < 0.01 {
        frac = 6
    } else if v < 1 {
        frac = 4
    } else {
        frac = 2
    }

    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US_POSIX")
    nf.usesGroupingSeparator = true
    nf.numberStyle = .decimal
    nf.minimumFractionDigits = frac
    nf.maximumFractionDigits = frac
    return nf.string(from: NSNumber(value: v)) ?? "0.00"
}

// MARK: Safe String -> Double formatter
func formattedPrice(_ s: String?) -> String {
    guard
        let s,
        let dec = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX"))
    else { return "0.00" }
    return formattedPrice((dec as NSDecimalNumber).doubleValue)  // abs format
}

func formattedPriceOrEmpty(_ s: String?) -> String {
    guard
        let s,
        let dec = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX"))
    else { return "" }
    return formattedPrice((dec as NSDecimalNumber).doubleValue)
}

func payloadString(from userText: String, locale: Locale = .current) -> String?
{
    let s = userText.trimmingCharacters(in: .whitespacesAndNewlines)
    let nf = NumberFormatter()
    nf.locale = locale
    nf.numberStyle = .decimal
    guard let number = nf.number(from: s) else { return nil }
    return NSDecimalNumber(decimal: number.decimalValue).stringValue  // "135000.53"
}

// MARK: - PnL Yüzdesi Hesaplama
func pnlPercent(pnlUsd: String?, marginUsd: String?) -> Double {
    guard
        let pnlStr = pnlUsd,
        let marginStr = marginUsd,
        let pnl = Double(pnlStr),
        let margin = Double(marginStr),
        margin != 0
    else { return 0 }

    return (pnl * 100) / margin
}

//MARK: Date Formatted
func formattedLocalDate(_ isoDate: String) -> String {
    let isoFormatter = ISO8601DateFormatter()
    isoFormatter.formatOptions = [
        .withInternetDateTime, .withFractionalSeconds,
    ]

    guard let date = isoFormatter.date(from: isoDate) else {
        return isoDate
    }

    let localFormatter = DateFormatter()
    localFormatter.dateFormat = "dd/MM/yyyy, HH:mm"
    localFormatter.locale = .current
    localFormatter.timeZone = .current

    return localFormatter.string(from: date)
}

func formatToShortNumber(_ num: Int) -> String {
    formatToShortNumber(String(num))
}

func formatToShortNumber(_ num: Double) -> String {
    formatToShortNumber("\(num)")
}
func formatToShortNumber(_ s: String?) -> String {
    guard let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines),
          !raw.isEmpty else { return "0" }

    // "0.02" gibi sayıları engellememesi için bu kontrolü güncelliyoruz veya kaldırıyoruz.
    // Sadece "0" ile başlayıp, ikinci karakteri "." OLMAYAN durumları engelleyelim (örn: 05, 012)
    if raw.count > 1 && raw.hasPrefix("0") && !raw.hasPrefix("0.") {
        return "0"
    }

    guard let n = Double(raw) else { return "0" }
    
    let nAbs = abs(n)
    
    // K/M/B/T mantığı aynı kalıyor
    let q = 1_000_000_000_000_000.0
    let T = 1_000_000_000_000.0
    let B = 1_000_000_000.0
    let M = 1_000_000.0
    let K = 1_000.0

    func floorTo(_ v: Double, decimals: Int) -> Double {
        let f = pow(10.0, Double(decimals))
        return floor(v * f) / f
    }
    
    func fmt(_ value: Double, decimals: Int, suffix: String) -> String {
        let floored = floorTo(value, decimals: decimals)
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US") // Nokta/Virgül standardı için
        nf.numberStyle = .decimal
        nf.minimumFractionDigits = decimals
        nf.maximumFractionDigits = decimals
        return (nf.string(from: NSNumber(value: floored)) ?? "\(floored)") + suffix
    }
    
    if nAbs >= q {
        let v = nAbs / q
        return fmt(v, decimals: v < 10 ? 1 : 0, suffix: "q")
    } else if nAbs >= T {
        let v = nAbs / T
        return fmt(v, decimals: v < 10 ? 1 : 0, suffix: "T")
    } else if nAbs >= B {
        let v = nAbs / B
        return fmt(v, decimals: v < 10 ? 1 : 0, suffix: "B")
    } else if nAbs >= M {
        let v = nAbs / M
        return fmt(v, decimals: v < 10 ? 1 : 0, suffix: "M")
    } else if nAbs >= K {
        let v = nAbs / K
        return fmt(v, decimals: v < 10 ? 1 : 0, suffix: "K")
    } else {
        // SAYI 1000'DEN KÜÇÜKSE BURASI ÇALIŞIR
        let nf = NumberFormatter()
        nf.locale = Locale(identifier: "en_US")
        nf.numberStyle = .decimal
        
        // Eğer sayı 0 ise "0" dön
        if nAbs == 0 { return "0" }
        
        // Küçük sayılar için ondalık gösterimi açıyoruz (Örn: 0.02)
        nf.minimumFractionDigits = 0
        nf.maximumFractionDigits = 2 // Burayı 2 yaptık. 0.02 -> 0.02, 100 -> 100
        
        return nf.string(from: NSNumber(value: nAbs)) ?? "\(nAbs)"
    }
}
