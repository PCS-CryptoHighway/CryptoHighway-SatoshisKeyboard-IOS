//
//  SKTusTakimiGirdisi.swift
//  CryptoHighway · X401 KARAR (4) = B (33. denetim, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Item Terminal fiyat sayfası (`PriceSheet`) Sanal $ kipinde metni cent'li kurar (+% `PriceSheet.swift` `"%.2f"`,
//  açılış fiyatı `NewTerminalView.swift` `"%.2f"`), ama tuş takımı yalnız tam sayı okuyordu (`TerminalNumpad`
//  `Int(next) ?? 0` · `Int(input) ?? 0`): +% sonrası (ve açılışta) ilk rakam ya da silme girdiyi «0»a düşürüyordu.
//  KARAR (4) B (denetim 33 § 4: eksiltme yasağı · KARAR 52 e / j · AI Automation «kanonik biçim» pasajı): Sanal $
//  FİYATINDA cent yazımı açılır — 1.3 bu sayfada tam sayı P1X (= 1 cent adım) yazıyordu; tam dolar $1'ın altındaki
//  eşya fiyatını $0'a indirirdi. TUTAR kutuları tam birim kalır (`ondalikHane: 0`, bugünkü davranış ve uyarı aynen).
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  Metin içte TEK kanonik biçimdedir: nokta ayraçlı (`"12.34"`); ekrandaki ayraç uygulama dilinin (`SKParaDili.ondalik`,
//  X386 tuş etiketi), görünen tutar `SKSanalDolar.metin` (KARAR 52). `ondalikHane` 0 → yalnız tam sayı (eski yol, bayt
//  aynı sonuç); > 0 → ayraç bir kez, en çok `ondalikHane` hane; fazla hane ve ikinci ayraç yok sayılır; silme son
//  karakteri (ayraç dahil) siler, boşalan metin «0». Gelen metin virgüllüyse (eski kayıt) noktaya çevrilir. Rakam
//  eklenirken oyuncunun kesir sıfırı korunur («0,05»); uygulamanın kurduğu dolgu (sondaki sıfırlar) yalnız metni kuran
//  yerde atılır (`PriceSheet` açılış · +%: «12.60» → «12.6», + 7 → «12.67»). Tam sayı kısmı kesin sınırı (2^53 birim)
//  aşamaz (ŞD5).
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKTusTakimiGirdisi {
    /// Kanonik biçim: virgül → nokta, boş → «0».
    static func kanonik(_ metin: String) -> String {
        let m = metin.replacingOccurrences(of: ",", with: ".")
        return m.isEmpty ? "0" : m
    }

    /// Rakam tuşu. `ondalikHane == 0`: bugünkü tam sayı yolu (baştaki 0 düşer, `Int` okunamazsa 0).
    static func rakamEkle(_ metin: String, _ rakam: Character, ondalikHane: Int) -> String {
        guard rakam.isASCII, rakam.isNumber else { return metin }
        guard ondalikHane > 0 else {
            var sonraki = metin
            if sonraki == "0" { sonraki = "" }
            sonraki.append(rakam)
            return String(max(Int(sonraki) ?? 0, 0))
        }
        // 33-delta ŞD1: dolgu burada ATILMAZ — oyuncunun tuşladığı kesir sıfırı («0,05» · «12,05») korunur. Uygulamanın
        // kurduğu dolgulu metni (açılış · +%) kuran yer dolgusuz yazar (`PriceSheet`, `dolguSiz`).
        let m = kanonik(metin)
        let sonraki: String
        if let nokta = m.firstIndex(of: ".") {
            let kesir = m[m.index(after: nokta)...]
            guard kesir.count < ondalikHane else { return m }   // fazla hane yok sayılır
            sonraki = m + String(rakam)
        } else {
            sonraki = m == "0" ? String(rakam) : m + String(rakam)
        }
        // 33-delta ŞD5: kesin sayı tavanı — metnin en küçük birim karşılığı (×10^hane) Double'ın tam sayıyı kesin
        // taşıdığı sınırı (2^53) aşamaz; aşan rakam yok sayılır (gönderimde `Int64` taşma çökmesi / sessiz yuvarlama yok).
        guard kesinMi(sayi(sonraki), hane: ondalikHane) else { return m }
        return sonraki
    }

    /// 2^53: Double'ın her tam sayıyı KESİN taşıdığı sınır (emsal `Int(exactly:)` P1X okumaları, `SKTrainModelleri`).
    static let kesinTavan: Double = 9_007_199_254_740_992

    /// Değerin en küçük birim karşılığı (×10^hane) kesin sınırın içinde mi.
    static func kesinMi(_ deger: Double, hane: Int) -> Bool {
        let birim = deger * pow(10, Double(max(hane, 0)))
        return birim.isFinite && abs(birim) <= kesinTavan
    }

    /// P1X sayısı → tam sayı (kesin sınırda, `Int64(exactly:)`); aşan / sonlu olmayan / kesirli → `nil` (istek yok).
    static func kesinP1x(_ p1x: Double) -> Int64? {
        guard p1x.isFinite, abs(p1x) <= kesinTavan else { return nil }
        return Int64(exactly: p1x)
    }

    /// 33-delta ŞE1: `Double` → `Int` (eski `Int(x)` anlamı: sıfıra doğru kırpılır) kesin sınırda; sonlu olmayan / aşan →
    /// `nil`. Çıplak `Int(Double)` 9,22e18 üstünde ve NaN'da TUZAKTIR (Piyasa teminat kutusuna 20 hane → çökme). Gösterim
    /// ve oyuncu metni bunu kullanır: `nil` → metin yazılmaz / «—».
    static func kesinTam(_ x: Double) -> Int? {
        guard x.isFinite, abs(x) <= kesinTavan else { return nil }
        return Int(exactly: x.rounded(.towardZero))
    }

    /// Üst sınır (MAX tuşu · kaydırıcı · alınabilir adet) için: kesin sınıra kırpılmış tam sayı, NaN → 0. Sınır anlamını
    /// korur (dev bakiye «sınırsız» sayılır, 0'a inmez); çökmez.
    static func tavanliTam(_ x: Double) -> Int {
        guard !x.isNaN else { return 0 }
        return kesinTam(min(max(x, -kesinTavan), kesinTavan)) ?? 0
    }

    /// Uygulamanın KURDUĞU metnin (açılış fiyatı · +% · `"%.2f"`) gösterim dolgusu: kesrin sondaki sıfırları ve boş kalan
    /// ayraç atılır («0.00» → «0», «12.60» → «12.6», «12.00» → «12»). Cihazda ölçüldü (13:33): dolgulu «0.00»da ilk rakamlar
    /// yok sayılıyordu (kesir dolu). YALNIZ metni kuran çağırır (`PriceSheet` açılış · +%) — oyuncunun yazdığı metne
    /// uygulanmaz (33-delta ŞD1: «0,05» → $5 kusuru).
    static func dolguSiz(_ m: String) -> String {
        guard let nokta = m.firstIndex(of: "."), m.index(after: nokta) < m.endIndex else { return m }
        var sonuc = m
        while sonuc.hasSuffix("0") { sonuc.removeLast() }
        if sonuc.hasSuffix(".") { sonuc.removeLast() }
        return sonuc.isEmpty ? "0" : sonuc
    }

    /// Ayraç tuşu. `ondalikHane == 0` → `nil` (çağıran «yalnız tam sayı» uyarısını gösterir). İkinci ayraç yok sayılır.
    static func ayracEkle(_ metin: String, ondalikHane: Int) -> String? {
        guard ondalikHane > 0 else { return nil }
        let m = kanonik(metin)
        return m.contains(".") ? m : m + "."
    }

    /// Silme tuşu: son karakter (ayraç dahil); boşalan ya da yalnız «-» kalan metin «0».
    static func sil(_ metin: String, ondalikHane: Int) -> String {
        guard metin != "0" else { return metin }
        guard ondalikHane > 0 else {
            if metin.count <= 1 { return "0" }
            var m = metin
            m.removeLast()
            return String(max(Int(m) ?? 0, 0))
        }
        var m = kanonik(metin)
        if m.count <= 1 { return "0" }
        m.removeLast()
        return m.isEmpty ? "0" : m
    }

    /// Metnin sayısı (kanonik okuma); okunamayan 0.
    static func sayi(_ metin: String) -> Double {
        Double(kanonik(metin)).flatMap { $0.isFinite ? $0 : nil } ?? 0
    }
}
