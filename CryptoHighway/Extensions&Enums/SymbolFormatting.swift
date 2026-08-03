// SymbolFormatting.swift
import Foundation

/// "BTCUSDT" -> "BTC / USDT"
/// "ETHTRY"  -> "ETH / TRY"
/// Eşleşmezse son 4 harften böler: "XXXXYYYY" -> "XXXX / YYYY"
func prettySymbol(_ raw: String) -> String {
    let s = raw.uppercased()
    // Sık kullanılan quote asset'ler
    let quotes = [
        "USDT", "USDC", "BUSD", "FDUSD", "TUSD", "DAI",
        "TRY", "EUR", "BRL", "UAH",
        "BTC", "ETH", "BNB", "TRX", "DOGE", "SOL", "ARB", "OP", "SEI",
        "USD",
    ]
    if let q = quotes.first(where: { s.hasSuffix($0) }) {
        let base = String(s.dropLast(q.count))
        return base.isEmpty ? s : base
    }
    // Fallback: son 4 karakterden böl
    if s.count > 4 {
        let idx = s.index(s.endIndex, offsetBy: -4)
        return "\(s[..<idx])"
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

func analysisFormatPnl(_ pct: Double) -> String {
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US_POSIX")
    nf.numberStyle = .decimal
    nf.minimumFractionDigits = 2
    nf.maximumFractionDigits = 2
    return "\(nf.string(from: NSNumber(value: abs(pct))) ?? "0,00")%"
}

//MARK: Formatted Price
func formattedPrice(_ p: Double) -> String {
    // TS: if (isNaN(num)) return '0.00';
    if p.isNaN { return "0.00" }
    
    // Logic için mutlak değeri alıyoruz (TS kodunda num < 1 kontrolü negatifleri de kapsar ama fiyat genelde pozitiftir)
    let v = abs(p)
    
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US") // TS: 'en-US'
    nf.roundingMode = .halfUp // toFixed ve genel yuvarlama mantığı
    
    if v < 1 {
        // TS: return parseFloat(num.toFixed(8)).toString();
        // Özellikleri:
        // 1. Binlik ayırıcı (virgül) YOK (.toString() kullandığı için)
        // 2. Maksimum 8 basamak.
        // 3. Sondaki gereksiz sıfırlar silinir (parseFloat sayesinde).
        
        nf.usesGroupingSeparator = false
        nf.minimumFractionDigits = 0 // Sıfırları silmek için
        nf.maximumFractionDigits = 8
        
        // Çok küçük sayılarda bilimsel gösterimi (örn: 1e-7) engellemek için:
        nf.numberStyle = .decimal
        
        return nf.string(from: NSNumber(value: p)) ?? String(format: "%.8f", p)
    }
    
    // Buradan sonrası için binlik ayırıcı (virgül) aktif (toLocaleString varsayılanı)
    nf.usesGroupingSeparator = true
    nf.numberStyle = .decimal
    
    if v < 10 {
        // TS: minimumFractionDigits: 2, maximumFractionDigits: 4
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 4
    } else {
        // TS: Else (>= 10) -> minimumFractionDigits: 2, maximumFractionDigits: 2
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
    }
    
    return nf.string(from: NSNumber(value: p)) ?? "0.00"
}

// MARK: Safe String -> Double formatter
func formattedPrice(_ s: String?) -> String {
    guard
        let s,
        let dec = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX"))
    else { return "0.00" }
    return formattedPrice((dec as NSDecimalNumber).doubleValue)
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

// MARK: - Short Number Formatting

/// `formatToShortNumber`'ın <1000 dalı için sınırlı-hassasiyet formatter'ı.
/// Gruplama YOK (eski `String(num)` davranışıyla aynı şekil), en fazla 2 hane,
/// `.floor` yuvarlama (§7b.5 — hiçbir yuvarlama oyuncunun lehine olamaz).
private let shortDecimalFormatter: NumberFormatter = {
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US_POSIX")
    nf.numberStyle = .decimal
    nf.usesGroupingSeparator = false
    nf.minimumFractionDigits = 0
    nf.maximumFractionDigits = 2
    nf.roundingMode = .floor
    return nf
}()

func formatToShortNumber(_ num: Int) -> String {
    formatToShortNumber(Double(num))
}

func formatToShortNumber(_ s: String?) -> String {
    guard let raw = s?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
        return "0"
    }
    
    guard let doubleValue = Double(raw) else {
        return raw
    }
    
    return formatToShortNumber(doubleValue)
}

func formatToShortNumber(_ num: Double) -> String {
    // NaN kontrolü
    if num.isNaN { return "0" }
    
    let absVal = abs(num)
    
    // 1) 1000'den küçükse olduğu gibi dön
    if absVal < 1000 {
        // 15.0 gibi durumları 15 yapmak için basit format
        let isInteger = floor(num) == num
        if isInteger { return String(Int(num)) }
        // SAYI POLİTİKASI §7b.6 — HAM DOUBLE SIZINTISI FIX.
        // Eski davranış `String(num)` idi: backend "12.340000000000002"
        // gönderdiğinde ekrana AYNEN düşüyordu (PositionsCard PnL yolunda
        // canlıydı). Artık sınırlı hassasiyet + `.floor` (−∞) yuvarlama:
        // hiçbir yuvarlama oyuncunun lehine olamaz (§7b.5), yani zarar
        // asla olduğundan küçük görünmez.
        return shortDecimalFormatter.string(from: NSNumber(value: num))
            ?? String(format: "%.2f", num)
    }
    
    let suffixes = [
        "", // < 1K (Teorik olarak buraya düşmez ama index kaymasın diye boş bırakıyoruz)
        "K", "M", "B", "T", "q", "Q", "s", "S", "O", "N",
        "d", "U", "D", "!", "@", "#", "$", "%", "^", "&", "*"
    ]
    
    // 2) TIER HESAPLAMA: log10(abs) / 3
    var tier = Int(floor(log10(absVal) / 3.0))
    
    // Array sınırlarını aşma
    if tier >= suffixes.count {
        tier = suffixes.count - 1
    }
    // Negatif tier koruması
    if tier < 0 { tier = 0 }
    
    let suffix = suffixes[tier]
    let scale = pow(1000.0, Double(tier))
    
    // 3) BÖL
    let shortVal = num / scale
    
    // 4) YUVARLA (1 ondalık basamak)
    // JS: Math.round(short * 10) / 10
    var rounded = floor(shortVal * 10) / 10.0
    
    // 5) CLAMP: Eğer yuvarlama sonucu 1000'e ulaşıyorsa geriye çek (Tier atlamayı engelle)
    // JS kodunda sadece pozitif kontrolü vardı, burada her iki yönü de kontrol ediyoruz.
    if rounded >= 1000 {
        rounded = 999.9
    } else if rounded <= -1000 {
        rounded = -999.9
    }
    
    // 6) STRING FORMAT VE .0 TEMİZLİĞİ
    // JS: toFixed(1) -> 1 ondalık basamak
    let formatted = String(format: "%.1f", rounded)
    
    // ".0" ile bitiyorsa sil
    if formatted.hasSuffix(".0") {
        return String(formatted.dropLast(2)) + suffix
    }
    
    return formatted + suffix
}
