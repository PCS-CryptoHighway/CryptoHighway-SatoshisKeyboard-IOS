// SymbolFormatting.swift
import Foundation

/// "BTCUSDT" -> "BTC / USDT"
/// "ETHTRY"  -> "ETH / TRY"
/// Eşleşmezse son 4 harften böler: "XXXXYYYY" -> "XXXX / YYYY"
func prettySymbol(_ raw: String) -> String {
    let s = raw.buyukHarf(.kod)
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

/// PnL yüzdesi — İŞARETİYLE.
///
/// DÜŞEN ± (2026-08-12, ADIM 7): fonksiyon `abs(pct)` alıyordu. Yani %-4,20'lik
/// bir ZARAR ekranda "4,20%" olarak, yani KAZANÇTAN AYIRT EDİLEMEZ biçimde
/// basılıyordu. Üstünde duran değer satırı işareti taşıyor (`markSigned`),
/// hemen altındaki yüzde taşımıyordu — tek kartta iki farklı gerçek.
/// Kayıp bu oyunun tezidir; onu mutlak değere sarmak tezin inkârıdır.
///
/// Ayrıca yedek dize `"0,00"` (virgül) iken formatter `en_US_POSIX` (nokta)
/// üretiyordu — aynı fonksiyonda iki ondalık lehçesi. Yedek de hizalandı.
func analysisFormatPnl(_ pct: Double) -> String {
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US_POSIX")
    nf.numberStyle = .decimal
    nf.minimumFractionDigits = 2
    nf.maximumFractionDigits = 2
    nf.positivePrefix = "+"
    return "\(nf.string(from: NSNumber(value: pct)) ?? "0.00")%"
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

// MARK: - TP/SL tetik seviyeleri — KANONİK METİN
//
// TP/SL alanları `formattedPrice` KULLANMAZ. İki somut arıza vardı:
//
//  1. PRECISION KAYBI — `formattedPrice` 2 ondalığa yuvarlar: saklı
//     `100000.123456` bir TP, sheet açılıp Save'lendiğinde `100000.12` olarak
//     geri yazılırdı. Oyuncunun DOKUNMADIĞI seviye sessizce değişir.
//  2. LOCALE KIRILMASI — aynı fonksiyon binlik ayırıcı ekler ("100,000.00");
//     `payloadString` ise `.current` locale ile parse eder. tr_TR'de ',' ondalık
//     ayırıcıdır ⇒ parse `nil` döner ⇒ alan gövdeye hiç girmez ⇒ TAM
//     DEĞİŞTİRME semantiğiyle sunucu NULL yazar: stop SESSİZCE SİLİNİR.
//
// Bu yüzden seviyeler tel üzerinde geldiği gibi, `en_US_POSIX` ile, binlik
// ayırıcısız ve TAM hassasiyetle taşınır.

/// Sunucudan gelen ham seviyeyi kullanıcıya gösterilecek metne çevirir —
/// yuvarlama YOK, gruplama YOK. Sondaki gereksiz sıfırlar temizlenir
/// (`101000.000000` → `101000`), değer korunur.
func canonicalLevelText(_ raw: String?) -> String {
    guard let raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
          Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX")) != nil
    else { return "" }
    var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if s.contains(".") {
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
    }
    return s.isEmpty ? "" : s
}

/// Kullanıcı metnini gövdeye girecek KANONİK sayıya çevirir.
/// `nil` = "bu metin bir seviye DEĞİL" (boş kutu ile karıştırılmamalıdır —
/// çağıran ikisini ayırt etmek zorundadır, aksi hâlde yazım hatası bir stop'u
/// sessizce siler).
func canonicalLevelPayload(from userText: String) -> String? {
    let s = userText.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !s.isEmpty else { return nil }
    // Yalnız işaretsiz ondalık; bilimsel gösterim / binlik ayırıcı / işaret
    // sunucuda da reddedilir — aynı kabul sınırı burada da geçerlidir.
    let pattern = "^[0-9]+([.][0-9]{1,6})?$"
    guard s.range(of: pattern, options: .regularExpression) != nil else { return nil }
    guard let dec = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX")), dec > 0
    else { return nil }
    return s
}

/// Metnin sayısal karşılığı (bant karşılaştırmaları için). Kanonik olmayan
/// metin için `nil`.
func canonicalLevelDecimal(from userText: String) -> Decimal? {
    guard let s = canonicalLevelPayload(from: userText) else { return nil }
    return Decimal(string: s, locale: Locale(identifier: "en_US_POSIX"))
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

// MARK: - Tam-sayı adet gösterimi (Terminal yüzeyi — TEK sayı lehçesi)
//
// Görsel tur 2 (KUSURSUZ) — aynı kartta iki lehçe karışıyordu: SwiftUI
// `Text("\(Int)")` interpolasyonu CİHAZ locale'inde gruplar (tr_TR'de
// "1.575.962") ama kur satırı `formattedPrice` ile en_US konuşur
// ("60,000.00 Gold"). Adet/giriş gösterimi de aynı en_US lehçesine bağlanır;
// giriş yazılırken canlı binlik ayraç da buradan geçer ("60000" → "60,000").

private let quantityFormatter: NumberFormatter = {
    let nf = NumberFormatter()
    nf.locale = Locale(identifier: "en_US")
    nf.numberStyle = .decimal
    nf.usesGroupingSeparator = true
    nf.maximumFractionDigits = 0
    return nf
}()

func formattedQuantity(_ n: Int) -> String {
    quantityFormatter.string(from: NSNumber(value: n)) ?? String(n)
}

/// Numpad girişi gibi ham rakam string'leri için — parse edilemezse (savunma)
/// olduğu gibi döner, asla "0" basmaz.
func formattedQuantity(_ s: String) -> String {
    guard let n = Int(s) else { return s }
    return formattedQuantity(n)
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

/// BEDEL/FİYAT kısaltması — yuvarlama YUKARI (`ceil`).
///
/// 🔴 NİYE AYRI BİR GİRİŞ (indeks:8.6, 2026-09-09): `formatToShortNumber`
/// `floor` yuvarlar ve gerekçesi §7b.5'te yazılı — *"hiçbir yuvarlama
/// oyuncunun lehine olamaz, yani ZARAR asla olduğundan küçük görünmez."*
/// O kural KAYIP için doğrudur. BEDEL için TERSİ olur: aşağı yuvarlanan bir
/// fiyat, oyuncuya ödeyeceğinden AZINI gösterir — aynı ilkenin ihlali.
///
/// Ölçüldü (`MarketProvenanceLine` P1X bedeli, `targetLevel × 1e9`):
///   seviye  1011 → gerçek 1.011.000.000.000, ekranda "1T"   → 11 milyar EKSİK
///   seviye 11010 → gerçek 11.010.000.000.000, ekranda "11T" → 10 milyar EKSİK
///   seviye  1234 → gerçek 1.234.000.000.000, ekranda "1.2T" → 34 milyar EKSİK
/// Oyuncu "1T" okuyup 1,011T ödüyordu. Bir bedelin eksik görünmesi sessiz
/// bir para hareketidir ([[feedback_olcek_sessiz_yuvarlar]]).
///
/// ⚠ SINIR dürüstçe: PAYLAŞILAN formatlayıcının VARSAYILANI DEĞİŞMEDİ.
/// Yön `floor` kalır (200+ çağrı yeri, çoğu kayıp/bakiye gösterir ve orada
/// `floor` DOĞRU olan). Değişen tek şey: bedel yazan yer artık bunu çağırır.
/// 🔒 Nöbet: tools/numbers/bedel_yuvarlama_guard.py
/// Binlik gruplama, tam sayıyla (`1234567` → `1,234,567` / `1.234.567`).
func binlikGrupla(_ n: Int64, _ binlik: String) -> String {
    let r = Array(String(n.magnitude))
    var out = ""
    for (i, ch) in r.enumerated() {
        if i > 0 && (r.count - i) % 3 == 0 { out += binlik }
        out.append(ch)
    }
    return (n < 0 ? "-" : "") + out
}

/// −∞ tam sayı bölmesi (Swift `/` sıfıra doğru keser; -75 / 100 = 0 olurdu).
private func asagiBol(_ a: Int64, _ b: Int64) -> Int64 {
    let q = a / b
    return (a % b != 0 && (a < 0) != (b < 0)) ? q - 1 : q
}

/// SANAL $ KISALTMASI — kanonik geçidin cent (= P1X) girişi (KARAR 52 · I1,
/// 2026-10-03). Server `para.rules.ts › sanalDolarKisaMetni` ile aynı TAM
/// SAYI algoritması; `$` ve dil (ayraç + harf) çağıranın (`SKSanalDolar.kisa`).
///   · Yön −∞ (§7b.5): $1000 altı tam dolara AŞAĞI (-75 cent → "-1").
///   · Üstü bir ondalık, −∞; ".0" düşer.
///   · Negatif −∞ yuvarlaması 1000.0'a varırsa KADEME ATLAR (-$999.950 →
///     "-1M"); 999.9'a kırpmak kaybı küçük gösterirdi. Pozitif aşağı
///     yuvarlandığından oraya hiç varmaz.
/// Çıktı: "-" + gövde (ör. "1.2K", "1,2\u{00A0}Mn"). Kayan nokta yok — `Double`
/// girişin (`floor(shortVal*10)/10`) ikili temsil kayması burada doğmaz.
func formatToShortNumber(sent: Int64, binlik: String, ondalik: String, harfler: [String]) -> String {
    let dolar = asagiBol(sent, 100)
    if dolar.magnitude < 1000 { return String(dolar) }
    var kademe = min((String(dolar.magnitude).count - 1) / 3, harfler.count - 1)
    func bolen(_ k: Int) -> Int64 { var b: Int64 = 10; for _ in 0..<(3 * k) { b *= 10 }; return b }
    var onda = asagiBol(sent, bolen(kademe))
    if onda.magnitude >= 10_000 && kademe < harfler.count - 1 {
        kademe += 1
        onda = asagiBol(sent, bolen(kademe))
    }
    let m = Int64(onda.magnitude)
    let kesir = m % 10
    return (onda < 0 ? "-" : "") + binlikGrupla(m / 10, binlik)
        + (kesir != 0 ? ondalik + String(kesir) : "") + harfler[kademe]
}

func formatCostToShortNumber(_ num: Double) -> String {
    formatToShortNumber(num, yukari: true)
}

func formatToShortNumber(_ num: Double, yukari: Bool = false) -> String {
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
    
    let scale = pow(1000.0, Double(tier))
    
    // 3) BÖL
    let shortVal = num / scale
    
    // 4) YUVARLA (1 ondalık basamak)
    // JS: Math.round(short * 10) / 10
    // YÖN — kayıpta AŞAĞI (zarar küçük görünmesin), bedelde YUKARI
    // (fiyat küçük görünmesin). İkisi de aynı ilkenin uygulaması:
    // yuvarlama oyuncunun LEHİNE olamaz.
    var rounded = yukari ? ceil(shortVal * 10) / 10.0
                         : floor(shortVal * 10) / 10.0
    
    // 5) CLAMP: Eğer yuvarlama sonucu 1000'e ulaşıyorsa geriye çek (Tier atlamayı engelle)
    // JS kodunda sadece pozitif kontrolü vardı, burada her iki yönü de kontrol ediyoruz.
    // 🔴 CLAMP `ceil`İ YİYORDU (indeks:8.6, ölçüldü 2026-09-09).
    //
    // `999.902.601.522` bedeli yukarı yuvarlanınca 1000.0 oluyor ve bu blok
    // onu 999.9'a GERİ ÇEKİYORDU — yani tam da düzeltmeye çalıştığım şeyi
    // yeniden üretiyordu: fiyat gerçeğinden 2,6 milyon KÜÇÜK görünüyordu.
    // 126 milyon değerlik tarama bunu 12.644 kez yakaladı.
    //
    // Bedel yolunda doğru davranış geri çekmek değil BASAMAK ATLAMAKTIR:
    // "999.9B" değil "1T". Kayıp yolunda da (negatif, `floor`) aynı: −∞
    // yuvarlaması büyüklüğü artırır, kırpmak onu geri küçültürdü (aşağıda).
    if rounded >= 1000 {
        if yukari && tier + 1 < suffixes.count {
            tier += 1
            rounded = 1
        } else {
            rounded = 999.9
        }
    } else if rounded <= -1000 {
        // KARAR 52 · I1 (2026-10-03): negatifte −∞ yuvarlaması büyüklüğü
        // ARTIRIR; 1000.0'a varınca 999.9'a kırpmak kaybı KÜÇÜK gösterirdi
        // (-999.950 → "-999.9K"; doğrusu "-1M"). Bir üst kademede değer tam
        // -1.0'dır → KADEME ATLAR.
        if tier + 1 < suffixes.count {
            tier += 1
            rounded = -1
        } else {
            rounded = -999.9
        }
    }
    let suffix = suffixes[tier]
    
    // 6) STRING FORMAT VE .0 TEMİZLİĞİ
    // JS: toFixed(1) -> 1 ondalık basamak
    let formatted = String(format: "%.1f", rounded)
    
    // ".0" ile bitiyorsa sil
    if formatted.hasSuffix(".0") {
        return String(formatted.dropLast(2)) + suffix
    }
    
    return formatted + suffix
}
