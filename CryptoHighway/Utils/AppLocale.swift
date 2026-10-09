//
//  AppLocale.swift
//  CryptoHighway
//
//  UYGULAMA DİLİ — TEK KAYNAK. `NSLocalizedString`in yerine geçer.
//
//  NEDEN VAR (2026-08-12, SE karne turunda GÖRÜLDÜ):
//  StreakHub'da tek kartta üç Türkçe cümlenin yanında iki İngilizce cümle
//  duruyordu — ve o iki cümlenin anahtarı İKİ TABLODA DA VARDI, Türkçesi
//  doğru yazılmıştı. Sebep çeviri eksiği değildi:
//
//    `NSLocalizedString` → `Bundle.main.localizedString(...)`
//    `Bundle.main` hangi .lproj'i okuyacağına UYGULAMA AÇILIRKEN, CİHAZIN
//    dil listesine bakarak karar verir ve bunu süreç ömrü boyunca önbelleğe
//    alır. Oyuncunun uygulama içinden seçtiği dili (`app_language`) HİÇ
//    görmez.
//
//  Yani cihazı İngilizce, uygulaması Türkçe olan her oyuncu — ve uygulama
//  içinde dil değiştiren HER oyuncu — karışık dilli paneller görüyordu.
//  `Text(LocalizedStringKey(...))` doğru çalışıyordu (o `.environment(\.locale)`
//  okur), `NSLocalizedString` çalışmıyordu; ikisi aynı ekranda yan yanaydı.
//
//  Karışık dilli tek panel, o yüzeyin bütün dürüstlük kredisini harcar
//  (13-esikler "üçüncü hata": metin çalışırken kendi hatalarıyla güveni
//  aşağı çekmek).
//
//  KURAL: yeni kodda `NSLocalizedString` KULLANILMAZ.
//    • View gövdesinde  → `Text(LocalizedStringKey("nokta.anahtar"))`
//    • String gereken yerde (alert başlığı, a11y, biçimli metin, ViewModel)
//      → `AppLocale.t("nokta.anahtar")` / `AppLocale.t("anahtar", arg)`
//
//  NOT: burada dil DEĞİŞTİRİLMEZ, yalnız OKUNUR. Değiştiren yer
//  `ChooseLanguageView` + `AppCoordinator`ın `.environment(\.locale)` /
//  `.id(currentLangCode)` zinciridir; o zincir görünümü yeniden kurunca bu
//  fonksiyon yeni dili döner (önbellek dil koduna göre anahtarlıdır).
//

import Foundation

enum AppLocale {

    /// Oyuncunun uygulama içinden seçtiği dil kodu. `LanguageManager` bu
    /// anahtarı ilk açılışta cihaz dilinden tohumlar.
    static var code: String { UygulamaDili.kod }

    /// Dil koduna göre `.lproj` bundle'ı. Dil koduyla anahtarlı önbellek —
    /// dil değişince farklı girdi kullanılır, bayat kalmaz.
    /// Bundle bulunamazsa `.main`e düşer: en kötü hâlde bugünkü davranış.
    private static var cache: [String: Bundle] = [:]

    static func bundle(for code: String) -> Bundle {
        if let cached = cache[code] { return cached }
        // "tr-TR" gibi bölgeli kodlar için önek denemesi (tr-TR → tr).
        let candidates = [code, String(code.prefix(2))]
        for candidate in candidates {
            if let path = Bundle.main.path(forResource: candidate, ofType: "lproj"),
               let b = Bundle(path: path) {
                cache[code] = b
                return b
            }
        }
        cache[code] = .main
        return .main
    }

    /// Anahtarı UYGULAMA dilinde çözer. Karşılığı yoksa anahtarın kendisi
    /// döner (`NSLocalizedString`in davranışıyla aynı — sessiz boşluk yok).
    static func t(_ key: String) -> String {
        bundle(for: code).localizedString(forKey: key, value: nil, table: nil)
    }

    /// Biçimli metin — `%@`, `%d` vb. Aynı dil çözümü, sonra `String(format:)`.
    /// TR'de sayıdan sonraki ek okunuşa uyar (`TurkceSayiEki`: 3'ü · 2'yi · 6'da).
    static func t(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(bundle(for: code).localizedString(forKey: key, value: nil, table: nil),
                              args, dil: code)
    }

    /// ÇOĞUL — CLDR kuralıyla çözer (`Localizable.stringsdict`).
    ///
    /// TAŞIYICI YASA — `bundle(for: code)`:
    /// Çoğul biçimi seçen CLDR kural kümesini Foundation, dizenin GELDİĞİ
    /// `.lproj`ten okur. Yani doğru çoğulu getiren şey doğru BUNDLE'dır.
    /// `Bundle.main` kullanılsaydı, cihazı İngilizce ama uygulaması Türkçe
    /// olan oyuncu İngilizce çoğul görürdü — bu dosyanın var oluş sebebi
    /// olan hatanın ta kendisi (yukarıdaki başlık).
    ///
    /// ⚠ `locale:` ARGÜMANI ÖLÇÜLDÜ VE TAŞIYICI DEĞİL (2026-09-08).
    /// Önce "`%#@…@` jetonunu genişleten şey locale'dir, locale'siz çağrı
    /// jetonu HAM basar" diye yazmıştım — `strings_doctor`ın kendi notu da
    /// öyle diyordu. KONTROL NUMUNESİ ÇÜRÜTTÜ: locale'siz çağrı da doğru
    /// çözdü. İkinci hipotez ("locale kural kümesini seçer") de çürüdü:
    /// EN tablosu `kural=tr` ve `kural=ru` ile de "1 day left" verdi.
    /// Argüman Apple'ın belgelediği deyimdir ve bedeli sıfırdır; bu yüzden
    /// KALIYOR — ama bir GARANTİ olarak değil, EMNİYET KEMERİ olarak.
    /// Ölçülmemiş bir şeyi taşıyıcı ilan etmek kapıyı süse çevirir.
    ///
    /// ⚠ `t(_:_:)` BİLEREK DEĞİŞTİRİLMEDİ: ona locale eklemek `%f` taşıyan
    /// her cümlenin ondalık ayıracını değiştirirdi ve o cümlelerin çoğu
    /// PARA gösteriyor. Ölçülmemiş, uygulama geneli bir para-görüntüsü
    /// değişikliği bu kalemin kapsamı değildir.
    ///
    /// TR sayı eki (`TurkceSayiEki`): stringsdict biçim nesnesi şablon
    /// değişince düşeceği için ek BİÇİMLENMİŞ metinde düzeltilir.
    static func plural(_ key: String, _ args: CVarArg...) -> String {
        let sablon = bundle(for: code).localizedString(forKey: key, value: nil, table: nil)
        let metin = String(format: sablon, locale: Locale(identifier: code), arguments: args)
        guard code.lowercased().hasPrefix("tr") else { return metin }
        return TurkceSayiEki.ciktiyiDuzelt(metin, sablon: duzSablon(sablon, key: key, tablo: nil), args, dil: code)
    }

    /// TABLO ÇOĞULU (iOS Blok 156) — `plural`ın aynı yolu, kendi tablosu olan
    /// yüzeyler için (`<tablo>.stringsdict`; nöbet `en_cogul_guard`). Şablon
    /// DOKUNULMADAN biçimlenir: stringsdict bağı yalnız `localizedString`in
    /// döndürdüğü nesnede yaşar; birleştirme, büyük harf ya da ek düzeltmesi
    /// onu koparır ve ekrana ham `%#@…@` basar (ölçüldü: `t(k) + ""`).
    static func cogul(tablo: String?, _ key: String, _ args: [CVarArg]) -> String {
        let sablon = bundle(for: code).localizedString(forKey: key, value: nil, table: tablo)
        let metin = String(format: sablon, locale: Locale(identifier: code), arguments: args)
        guard code.lowercased().hasPrefix("tr") else { return metin }
        return TurkceSayiEki.ciktiyiDuzelt(metin, sablon: duzSablon(sablon, key: key, tablo: tablo), args, dil: code)
    }

    /// TR sayı eki düz şablonu görmeli (Blok 156): stringsdict biçim anahtarı
    /// `%2$#@c@` gibi bir JETONDUR, ek ("%1$d'i") jetonun `other` biçimindedir.
    /// Jeton seçili dilin `<tablo>.stringsdict`inden `other` ile açılır; bulunamazsa
    /// şablon olduğu gibi döner (ek düzeltmesi o zaman yalnız düz metne uygulanır).
    static func duzSablon(_ sablon: String, key: String, tablo: String?) -> String {
        guard sablon.contains("#@"),
              let yol = bundle(for: code).path(forResource: tablo ?? "Localizable", ofType: "stringsdict")
        else { return sablon }
        let sozluk: NSDictionary
        if let onbellek = cogulOnbellek.object(forKey: yol as NSString) {
            sozluk = onbellek
        } else {
            guard let okunan = NSDictionary(contentsOfFile: yol) else { return sablon }
            cogulOnbellek.setObject(okunan, forKey: yol as NSString)
            sozluk = okunan
        }
        guard let giris = sozluk[key] as? [String: Any] else { return sablon }
        var sonuc = sablon
        while let r = sonuc.range(of: "%(\\d+\\$)?#@[A-Za-z0-9_]+@", options: .regularExpression) {
            let jeton = String(sonuc[r])
            let ad = String(jeton.split(separator: "@")[1])
            guard let degisken = giris[ad] as? [String: Any], let diger = degisken["other"] as? String else { return sablon }
            let indis = jeton.dropFirst().prefix { $0.isNumber }
            sonuc.replaceSubrange(r, with: indis.isEmpty ? diger : indisle(diger, String(indis)))
        }
        return sonuc
    }

    /// Varyanttaki indissiz belirteç jetonun argümanıdır (`%2$#@c@` → `%d` = `%2$d`);
    /// düz şablonda indis yazılır, yoksa ek düzeltici onu 1. argüman sanar.
    private static func indisle(_ varyant: String, _ indis: String) -> String {
        var sonuc = ""
        var i = varyant.startIndex
        while i < varyant.endIndex {
            guard varyant[i] == "%" else { sonuc.append(varyant[i]); i = varyant.index(after: i); continue }
            let j = varyant.index(after: i)
            if j < varyant.endIndex, varyant[j] == "%" { sonuc += "%%"; i = varyant.index(after: j); continue }
            var k = j
            while k < varyant.endIndex, varyant[k].isNumber { k = varyant.index(after: k) }
            let indisli = k > j && k < varyant.endIndex && String(varyant[k]) == konumSonu
            sonuc += indisli ? "%" : "%" + indis + konumSonu
            i = j
        }
        return sonuc
    }

    private static let cogulOnbellek = NSCache<NSString, NSDictionary>()
    /// Konumlu belirtecin sonu (U+0024): `%2` + bu = 2. argüman. Para işareti değil.
    private static let konumSonu = "\u{24}"

    /// PUSH İÇİN dil kodu — sunucunun şablon varyantı kümesine normalize.
    ///
    /// Sunucu varyantları `tr-TR` / `en-US` olarak tohumlanmıştır ve eşleşme
    /// birebirdir; bu yüzden istemci o kümeye çevirir. Uygulama dili
    /// KAYNAKTIR (cihaz dili değil) — oyuncu arayüzü hangi dilde okuyorsa
    /// bildirimi de o dilde alır.
    ///
    /// Bilinmeyen bir uygulama dili gelirse cihazın kendi kimliği döner:
    /// uydurma bir eşleme yapmaktansa sunucunun prefix eşlemesine bırakmak
    /// dürüsttür.
    static func pushLocale() -> String {
        switch code.lowercased().prefix(2) {
        case "tr": return "tr-TR"
        case "en": return "en-US"
        default:   return Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        }
    }

    /// `NSLocalizedString(_:value:comment:)` karşılığı — tabloda anahtar yoksa
    /// verilen varsayılan basılır.
    static func t(_ key: String, value: String) -> String {
        let resolved = bundle(for: code).localizedString(forKey: key, value: value, table: nil)
        return resolved.isEmpty ? value : resolved
    }

    /// Sanal $ metninin dili (KARAR 52 b) — `SKSanalDolar.metin/isaretli/kisa`
    /// her çağrıda bunu açıkça alır; cihaz bölgesi değil, seçili dil.
    static var paraDili: SKParaDili { SKParaDili(kod: code) }

    /// Uygulama dilinin yereli — tek kaynak `UygulamaDili` (Utils/BuyukHarf.swift).
    static var locale: Locale { UygulamaDili.yerel }
}
