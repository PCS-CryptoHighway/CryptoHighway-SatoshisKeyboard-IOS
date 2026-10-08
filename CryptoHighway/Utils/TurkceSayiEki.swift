//
//  TurkceSayiEki.swift
//  CryptoHighway · TR SAYI EKİ — sayıdan sonraki ek sayının OKUNUŞUNA uyar
//  (iOS Blok 106 · 2026-10-08)
//
//  TR şablonları eki sabit yazıyordu: "GÜN %d'İ AL" 3 için "3'İ" basıyordu
//  (doğrusu "3'Ü"), 2 için "2'İ" (doğrusu "2'Yİ"). Türkçede ek, sayının
//  okunuşunun SON SÖZCÜĞÜNE uyar: 3 → "üç" → 3'ü · 3'e · 3'te · 3'ten;
//  6 → "altı" → 6'yı · 6'ya · 6'da · 6'dan; 40 → "kırk" → 40'ı · 40'ta.
//
//  ═══ ŞABLON DEĞİŞMEZ ═════════════════════════════════════════════════════
//  Şablondaki yazılı ek yalnız EK TÜRÜNÜ söyler; biçim argümana göre yeniden
//  kurulur. Aileler: belirtme (y)I · iyelik (s)I · yönelme (y)A · bulunma DA ·
//  ayrılma DAn · ilgi (n)In; arkasındaki ek (DA+sIn, (s)I+nA) ünlü uyumu ve
//  sertleşmeyle yeniden yazılır. Ünlüyle başlayan çıplak "i/ı/u/ü" iki aileye
//  açıktır: "M X'in N'i" kesir yapısında (şablonda sayı + ilgi ekli sözcük +
//  sayı) İYELİK ("5 parçanın 2'si"), değilse BELİRTME ("GÜN 2'Yİ AL").
//  Tanınmayan ek DOKUNULMADAN kalır (nöbet `tr_sayi_eki_guard` S3 onu yakar).
//
//  ═══ METİN ARGÜMANI ══════════════════════════════════════════════════════
//  Saat "21:00" → saat okunur (yirmi bir → 'de), "22:30" → dakika (otuz →
//  'da); "Mayıs 2026" → yıl (altı → 'dan); "1.000" → nokta binlik ayırıcı
//  (bin); ondalıkta virgülden sonrası KENDİ sayısı olarak okunur: "1,00" bir
//  virgül sıfır sıfır (sıfır → 'dan), "2,50" elli, "1,05" beş (Blok 117;
//  eskiden virgül atılıp "1,00" yüz okunuyordu). Harfle biten metin kendi son
//  ünlüsüne uyar.
//
//  ═══ -ki ═════════════════════════════════════════════════════════════════
//  -ki ünlü uyumuna girmez: "6'daki", "3'ünki", "2'ninki" (Blok 117; eskiden
//  "6'dakı"). Arkasındaki ek ki'nin i'sine uyar ("6'dakiler").
//
//  Yalnız Foundation: nöbet tablosu (swiftc) bu dosyayı tek başına derler.
//

import Foundation

enum TurkceSayiEki {

    /// `String(format:)` karşılığı; TR'de sayı+ek önce argümana göre düzeltilir.
    static func bicimle(_ sablon: String, _ args: [CVarArg], dil: String) -> String {
        String(format: duzelt(sablon, args, dil: dil), arguments: args)
    }

    /// Şablondaki `%d'ek` / `%n$@'ek` eklerini argümanın okunuşuna göre yeniden yazar.
    static func duzelt(_ sablon: String, _ args: [CVarArg], dil: String) -> String {
        guard turkce(dil), sablon.contains("'") || sablon.contains("’") else { return sablon }
        var sonuc = ""
        var imlec = sablon.startIndex
        for e in ekliBelirtecler(sablon) {
            guard e.arguman < args.count,
                  let yeni = yaz(e.ek, okunus(args[e.arguman]), kesir: e.kesir) else { continue }
            sonuc += sablon[imlec..<e.ekAraligi.lowerBound] + yeni
            imlec = e.ekAraligi.upperBound
        }
        return sonuc + sablon[imlec...]
    }

    /// Çoğul (stringsdict) yolu: biçim nesnesi bozulmasın diye şablon değil
    /// biçimlenmiş METİN düzeltilir — `<argüman><kesme><eski ek>` ilk geçişi.
    static func ciktiyiDuzelt(_ metin: String, sablon: String, _ args: [CVarArg], dil: String) -> String {
        guard turkce(dil) else { return metin }
        var sonuc = metin
        for e in ekliBelirtecler(sablon) {
            guard e.arguman < args.count, let yazi = argumanYazisi(args[e.arguman]),
                  let yeni = yaz(e.ek, okunus(args[e.arguman]), kesir: e.kesir), yeni != e.ek else { continue }
            let eski = yazi + e.kesme + e.ek
            if let r = sonuc.range(of: eski) {
                sonuc.replaceSubrange(r, with: yazi + e.kesme + yeni)
            }
        }
        return sonuc
    }

    // MARK: - Şablon

    private struct EkliBelirtec {
        let arguman: Int
        let kesme: String
        let ek: String
        let ekAraligi: Range<String.Index>
        let kesir: Bool
    }

    private static let belirtec = try! NSRegularExpression(
        pattern: "%%|%(?:(\\d+)\\$)?[-+ 0#']*\\d*(?:\\.\\d+)?(?:hh|h|ll|l|q|z|t|j)?[@dDiuUxXoOfFeEgGcCsSpaA](?:(['’])([A-Za-zÇĞİÖŞÜçğıöşü]+))?")

    /// "M X'in N'i": ekin hemen önünde sayı belirteci + boşluk + ilgi ekli sözcük + boşluk.
    private static let kesirOnu = try! NSRegularExpression(
        pattern: "%(?:\\d+\\$)?[-+ 0#']*\\d*(?:hh|h|ll|l|q|z|t|j)?[dDiuU@]\\s+([A-Za-zÇĞİÖŞÜçğıöşü]+)\\s+$")

    private static func ekliBelirtecler(_ sablon: String) -> [EkliBelirtec] {
        let ns = sablon as NSString
        var sira = 0
        var sonuc: [EkliBelirtec] = []
        for m in belirtec.matches(in: sablon, range: NSRange(location: 0, length: ns.length)) {
            if ns.substring(with: m.range) == "%%" { continue }
            let konum = m.range(at: 1).location != NSNotFound ? Int(ns.substring(with: m.range(at: 1))) ?? 0 : 0
            let arguman: Int
            if konum > 0 { arguman = konum - 1 } else { arguman = sira; sira += 1 }
            guard m.range(at: 3).location != NSNotFound,
                  let r = Range(m.range(at: 3), in: sablon) else { continue }
            let once = ns.substring(to: m.range.location)
            var kesir = false
            if let k = kesirOnu.firstMatch(in: once, range: NSRange(location: 0, length: (once as NSString).length)) {
                let sozcuk = kucuk((once as NSString).substring(with: k.range(at: 1)))
                let h = Array(sozcuk)
                kesir = h.count >= 2 && h[h.count - 1] == "n" && unluler.contains(h[h.count - 2])
            }
            sonuc.append(EkliBelirtec(arguman: arguman, kesme: ns.substring(with: m.range(at: 2)),
                                      ek: String(sablon[r]), ekAraligi: r, kesir: kesir))
        }
        return sonuc
    }

    // MARK: - Okunuş

    struct Okunus: Equatable {
        let sonUnlu: Character
        let unluyleBiter: Bool
        let sonHarf: Character
    }

    private static let unluler: Set<Character> = ["a", "e", "ı", "i", "o", "ö", "u", "ü"]
    private static let sertler: Set<Character> = ["ç", "f", "h", "k", "p", "s", "ş", "t"]
    private static let birler = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
    private static let onlar = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
    private static let buyukler = ["bin", "milyon", "milyar", "trilyon", "katrilyon", "kentilyon"]

    /// Sayının okunuşundaki SON sözcük (eki o belirler).
    static func sonSozcuk(_ n: UInt64) -> String {
        if n == 0 { return "sıfır" }
        if n % 10 != 0 { return birler[Int(n % 10)] }
        if n % 100 != 0 { return onlar[Int(n % 100 / 10)] }
        if n % 1000 != 0 { return "yüz" }
        var k = n / 1000
        for ad in buyukler {
            if k % 1000 != 0 { return ad }
            k /= 1000
        }
        return buyukler[buyukler.count - 1]
    }

    private static func okunus(sozcuk: String) -> Okunus? {
        let h = Array(kucuk(sozcuk))
        guard let son = h.last, let unlu = h.last(where: { unluler.contains($0) }) else { return nil }
        return Okunus(sonUnlu: unlu, unluyleBiter: unluler.contains(son), sonHarf: son)
    }

    private static func argumanYazisi(_ a: CVarArg) -> String? {
        switch a {
        case let s as String: return s
        case let s as NSString: return s as String
        case let n as Int: return String(n)
        case let n as Int64: return String(n)
        case let n as Int32: return String(n)
        case let n as UInt: return String(n)
        case let n as UInt64: return String(n)
        case let n as UInt32: return String(n)
        case let n as NSNumber: return n.stringValue
        default: return nil
        }
    }

    static func okunus(_ a: CVarArg) -> Okunus? {
        switch a {
        case let n as Int: return okunus(sozcuk: sonSozcuk(n.magnitude.asUInt64))
        case let n as Int64: return okunus(sozcuk: sonSozcuk(n.magnitude))
        case let n as Int32: return okunus(sozcuk: sonSozcuk(UInt64(n.magnitude)))
        case let n as UInt: return okunus(sozcuk: sonSozcuk(UInt64(n)))
        case let n as UInt64: return okunus(sozcuk: sonSozcuk(n))
        case let n as UInt32: return okunus(sozcuk: sonSozcuk(UInt64(n)))
        default: return argumanYazisi(a).flatMap(okunus(metin:))
        }
    }

    /// Metin argümanı: sondaki sayı (saat · ayırıcılı · ondalık) ya da sözcük.
    static func okunus(metin: String) -> Okunus? {
        let h = Array(metin.trimmingCharacters(in: .whitespaces))
        guard let son = h.last else { return nil }
        if son.isLetter {
            let sozcuk = String(h.reversed().prefix(while: { $0.isLetter }).reversed())
            return okunus(sozcuk: sozcuk)
        }
        guard son.isASCII, son.isNumber else { return nil }
        var basamak = h.reversed().prefix(while: { $0.isASCII && $0.isNumber }).reversed().map { $0 }
        let bas = h.count - basamak.count
        if bas > 0, h[bas - 1] == ":" {
            // Saat: "21:00" saat okunur, "22:30" dakika.
            if basamak.allSatisfy({ $0 == "0" }) {
                basamak = h[..<(bas - 1)].reversed().prefix(while: { $0.isASCII && $0.isNumber }).reversed().map { $0 }
            }
        } else {
            // Ayırıcılı / ondalık: nokta binlik ("1.000" → bin); virgülden sonrası
            // kendi sayısı ("1,00" → sıfır · "2,50" → elli · "1.000,40" → kırk).
            let govde = Array(h.reversed().prefix(while: { ($0.isASCII && $0.isNumber) || $0 == "." || $0 == "," })
                .reversed())
            if let v = govde.lastIndex(of: ","), v + 1 < govde.count {
                basamak = Array(govde[(v + 1)...]).filter { $0 != "." }
            } else {
                basamak = govde.filter { $0 != "." && $0 != "," }
            }
        }
        guard !basamak.isEmpty else { return nil }
        let n = UInt64(String(basamak.suffix(18))) ?? 0
        if n == 0, basamak.contains(where: { $0 != "0" }) {
            return okunus(sozcuk: buyukler[buyukler.count - 1])
        }
        return okunus(sozcuk: sonSozcuk(n))
    }

    // MARK: - Ek

    private enum Tur { case belirtme, iyelik, ilgi, yonelme, bulunma, ayrilma }

    private static let yuksek: Set<Character> = ["ı", "i", "u", "ü"]
    private static let dusuk: Set<Character> = ["a", "e"]

    /// Yazılı eki türüne ayırır: (tür, arkasındaki ek). Tanınmayan → nil.
    private static func coz(_ e: [Character], kesir: Bool) -> (Tur, ArraySlice<Character>)? {
        guard let ilk = e.first else { return nil }
        let ikinci = e.count > 1 ? e[1] : nil
        switch ilk {
        case "y" where ikinci.map(yuksek.contains) == true: return (.belirtme, e.dropFirst(2))
        case "s" where ikinci.map(yuksek.contains) == true: return (.iyelik, e.dropFirst(2))
        case "n" where ikinci.map(yuksek.contains) == true: return (.ilgi, e.dropFirst(2))
        case "y" where ikinci.map(dusuk.contains) == true: return (.yonelme, e.dropFirst(2))
        case _ where (ilk == "d" || ilk == "t") && ikinci.map(dusuk.contains) == true:
            if e.count == 3, e[2] == "n" { return (.ayrilma, []) }
            return (.bulunma, e.dropFirst(2))
        case _ where dusuk.contains(ilk): return (.yonelme, e.dropFirst(1))
        case _ where yuksek.contains(ilk):
            let kalan = e.dropFirst(1)
            if Array(kalan) == ["n"] || Array(kalan.prefix(2)) == ["n", "k"] { return (.ilgi, kalan) }
            if kalan.first == "n" { return (.iyelik, kalan) }
            return (kesir ? .iyelik : .belirtme, kalan)
        default: return nil
        }
    }

    private static func dar(_ v: Character) -> Character {
        switch v {
        case "a", "ı": return "ı"
        case "e", "i": return "i"
        case "o", "u": return "u"
        default: return "ü"
        }
    }

    private static func genis(_ v: Character) -> Character {
        ["a", "ı", "o", "u"].contains(v) ? "a" : "e"
    }

    /// Yazılı eki (`İ`, `ye`, `DE`, `desin`, `ine`…) okunuşa göre yeniden kurar.
    static func yaz(_ yazili: String, _ o: Okunus?, kesir: Bool) -> String? {
        guard let o, let (tur, kalan) = coz(Array(kucuk(yazili)), kesir: kesir) else { return nil }
        let v = o.sonUnlu
        let d: Character = sertler.contains(o.sonHarf) ? "t" : "d"
        var cikti: [Character]
        switch tur {
        case .belirtme: cikti = (o.unluyleBiter ? ["y"] : []) + [dar(v)]
        case .iyelik: cikti = (o.unluyleBiter ? ["s"] : []) + [dar(v)]
        case .ilgi: cikti = (o.unluyleBiter ? ["n"] : []) + [dar(v)]
        case .yonelme: cikti = (o.unluyleBiter ? ["y"] : []) + [genis(v)]
        case .bulunma: cikti = [d, genis(v)]
        case .ayrilma: cikti = [d, genis(v), "n"]
        }
        var kiYeri = false
        for c in kalan {
            let onceki = cikti.last(where: { unluler.contains($0) }) ?? v
            // -ki uyuma girmez: "k"dan sonraki dar ünlü hep "i".
            if kiYeri, c == "i" || c == "ı" { cikti.append("i"); kiYeri = false; continue }
            kiYeri = c == "k"
            if yuksek.contains(c) { cikti.append(dar(onceki)) }
            else if dusuk.contains(c) { cikti.append(genis(onceki)) }
            else if c == "d" || c == "t" { cikti.append(sertler.contains(cikti.last ?? o.sonHarf) ? "t" : "d") }
            else { cikti.append(c) }
        }
        let sonuc = String(cikti)
        return buyukHarfli(yazili) ? buyuk(sonuc) : sonuc
    }

    // MARK: - Harf

    private static func turkce(_ dil: String) -> Bool { dil.lowercased().hasPrefix("tr") }

    private static func kucuk(_ s: String) -> String {
        s.replacingOccurrences(of: "I", with: "ı").replacingOccurrences(of: "İ", with: "i").lowercased()
    }

    /// TR büyütme harf tablosuyla (ek yalnız TR'de yazılır; yerelsiz
    /// `.uppercased()` yasak — `buyuk_harf_yereli_guard` B1).
    private static let buyukHarf: [Character: Character] = [
        "a": "A", "e": "E", "ı": "I", "i": "İ", "o": "O", "ö": "Ö", "u": "U", "ü": "Ü",
        "ç": "Ç", "ğ": "Ğ", "ş": "Ş",
    ]

    private static func buyuk(_ s: String) -> String {
        String(s.map { c -> Character in
            if let b = buyukHarf[c] { return b }
            guard let a = c.asciiValue, a >= 97, a <= 122 else { return c }
            return Character(Unicode.Scalar(a - 32))
        })
    }

    private static func buyukHarfli(_ s: String) -> Bool {
        s.contains(where: { $0.isLetter }) && !s.contains(where: { $0.isLowercase })
    }
}

private extension UInt {
    var asUInt64: UInt64 { UInt64(self) }
}
