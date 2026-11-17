//
//  TallySayi.swift
//  CryptoHighway
//
//  ÇETELENİN SAYI BİÇİMİ — binlik ayraç uygulama dilinden (X415 · TF 2017 tarama 2 ✗C, 2026-11-17).
//
//  Kusur: Başarılar › Çetele «1000'DE» / «AT 1000» ve Omegatsu Zinciri satırı «… · 1000 → …» ayraçsızdı; aynı
//  ekranın başarı kartları «12.732/1.000.000» (X313 G21 · X340 kalıbı: `formattedQuantity(_, dil: AppLocale.paraDili)`).
//  Kök: `Tally.strings` sayıyı `%d` ile alır; `String(format:)` `%d`yi gruplamaz.
//
//  ═══ SÖZ BAYTI DEĞİŞMEZ ══════════════════════════════════════════════════
//  Şablon `.strings`te aynen kalır. Yalnız SAYININ biçimi değişir: tam sayı belirteci (`%d` · `%1$d` · `%ld` …)
//  `%@`ye çevrilir, tam sayı argümanı gruplu metne (`bicim`). TR eki (`TurkceSayiEki`) metin argümanını okunuşuyla
//  çözer: «1.000» → bin → «1.000'DE»; «60» → «60'TA». `%%` kaçışı dokunulmaz.
//
//  Yalnız Foundation: nöbet `x415_tarama2_guard.py` bu dosyayı `TurkceSayiEki.swift` ile swiftc'de derleyip koşar.
//
import Foundation

enum TallySayi {
    /// `%%` ya da tam sayı belirteci (konumlu / konumsuz, uzunluk ekli). Bayrak ve genişlik taşıyan belirteç
    /// tabloda yok; taşırsa dokunulmaz (biçimi bozulmasın).
    private static let tamBelirtec = try! NSRegularExpression(pattern: "%%|%(\\d+\\$)?(?:ll|l|q|z|t|j|h|hh)?[diuDU]")

    /// Şablondaki tam sayı belirteçlerini `%@`ye, tam sayı argümanlarını `bicim` çıktısına çevirir.
    static func gruplu(_ sablon: String, _ args: [CVarArg], bicim: (Int64) -> String) -> (sablon: String, args: [CVarArg]) {
        let ns = sablon as NSString
        var yeni = ""
        var imlec = 0
        for m in tamBelirtec.matches(in: sablon, range: NSRange(location: 0, length: ns.length)) {
            guard ns.substring(with: m.range) != "%%" else { continue }
            yeni += ns.substring(with: NSRange(location: imlec, length: m.range.location - imlec))
            let konum = m.range(at: 1).location != NSNotFound ? ns.substring(with: m.range(at: 1)) : ""
            yeni += "%" + konum + "@"
            imlec = m.range.location + m.range.length
        }
        yeni += ns.substring(from: imlec)
        let cevrilmis: [CVarArg] = args.map { a in
            if let n = tamSayi(a) { return bicim(n) as NSString }
            return a
        }
        return (yeni, cevrilmis)
    }

    /// Çetele düğüm ızgarası (`TallyDugumIzgarasi`): genişlik `w`de kaç sütun — en geniş düğümün İDEAL eninin sığdığı en
    /// çok sütun, sonra sıralar dengelenir (8 → 8 · 4 + 4 · 3 + 3 + 2 …). Hiçbir etiket sözcük ortasından kırılmaz.
    static func sutunSayisi(adet: Int, enGenis: CGFloat, aralik: CGFloat, genislik w: CGFloat) -> Int {
        guard adet > 0 else { return 1 }
        let sigan = Int(((w + aralik) / max(1, enGenis + aralik)).rounded(.down))
        let sutun = min(adet, max(1, sigan))
        let satir = (adet + sutun - 1) / sutun
        return (adet + satir - 1) / satir
    }

    private static func tamSayi(_ a: CVarArg) -> Int64? {
        switch a {
        case let n as Int: return Int64(n)
        case let n as Int64: return n
        case let n as Int32: return Int64(n)
        case let n as UInt: return Int64(clamping: n)
        case let n as UInt32: return Int64(n)
        default: return nil
        }
    }
}
