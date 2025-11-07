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
    isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

    guard let date = isoFormatter.date(from: isoDate) else {
        return isoDate
    }

    let localFormatter = DateFormatter()
    localFormatter.dateFormat = "dd/MM/yyyy, HH:mm"
    localFormatter.locale = .current
    localFormatter.timeZone = .current

    return localFormatter.string(from: date)
}


func formatToShortNumber(_ num: Double) -> String {
    switch num {
    case 1_000_000_000...:
        return "\(Int(floor(num / 1_000_000_000)))B"
    case 1_000_000...:
        return "\(Int(floor(num / 1_000_000)))M"
    case 1_000...:
        return "\(Int(floor(num / 1_000)))K"
    default:
        return "\(Int(num))"
    }
}

func formatToShortNumber(_ num: Int) -> String {
    switch num {
    case 1_000_000_000...:
        return "\(num / 1_000_000_000)B"
    case 1_000_000...:
        return "\(num / 1_000_000)M"
    case 1_000...:
        return "\(num / 1_000)K"
    default:
        return "\(num)"
    }
}

func formatToShortNumber(_ s: String?) -> String {
    guard
        let s,
        let n = Int(s)
    else { return "0" }
    return formatToShortNumber(n)
}

