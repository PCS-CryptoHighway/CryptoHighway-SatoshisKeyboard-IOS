//
//  P1XSymbol.swift
//  CryptoHighway
//
//  PARA İŞARETİ POLİTİKASI — tek geçit.
//
//  YASA:
//    DOLAR İŞARETİ GÖRDÜĞÜN YERDE GERÇEK PARA VARDIR, BAŞKA HİÇBİR YERDE
//    YOKTUR.
//
//  Yani `$` yalnız App Store satın alma yüzeylerinde kalır (paket fiyatı,
//  abonelik fiyatı, IAP ekranı, founder teklifi). Oyun içi P1X tutarları —
//  bakiye, margin, size, PnL, yükseltme maliyeti, numpad girdisi — kendi
//  işaretini taşır. Kripto PİYASA FİYATLARI (BTC/ETH/SOL kotasyonu, 24s
//  hacim, canlı trade akışı) ayrı bir kategoridir: gerçek piyasa verisidir,
//  dolar cinsinden kote edilir ve bu dosyanın kapsamı DIŞINDADIR.
//
//  ─── GEREKÇE ───────────────────────────────────────────────────────────
//  P1X yalnız oynanışla kazanılır, ASLA satılmaz (DisclaimerViewModel §
//  "P1X is NEVER sold"). Onu `$` ile yazmak iki ayrı zarar üretiyordu:
//    1) COMPLIANCE — sanal bir birime gerçek-para çağrışımı giydirmek
//       (Apple 3.1.1 / 3.1.5(a) hassas yüzey). QuantumForgeView 2026-07-19
//       denetiminde bu tespit edilmiş ve orada elle "$" strip edilmişti;
//       bu dosya o yamanın kanonik hâlidir.
//    2) DİL — aynı ekranda BTC fiyatı da `$`, oyuncunun cüzdanı da `$`.
//       İki farklı şey aynı işareti taşıyınca ikisi de okunmaz olur.
//
//  ─── İŞARETİN TASARIMI ─────────────────────────────────────────────────
//  Dolar işareti "ortasından dikey çizgi geçen S" ise, P1X işareti
//  "ortasından dikey çizgi geçen X"tir. Aynı görsel gramer, farklı harf.
//
//  İki katman vardır ve ikisi de gereklidir:
//
//    (1) METİN SEMBOLÜ — `symbol` = "X" + U+20D2 (COMBINING LONG VERTICAL
//        LINE OVERLAY). String interpolasyonunda çalışır, tek karakterlik
//        yer kaplar (birleştirici işaret sıfır genişliktedir).
//
//    (2) ÇİZİLMİŞ GLİF — `P1XGlyph` view'ı. Text("X") üzerine tipografiyle
//        oranlı bir Rectangle. Hero/büyük gösterimlerde kullanılır: çizgi
//        kalınlığı font ağırlığına uyar, birleştirici işaretin ince
//        fallback çizgisine mahkûm kalmaz.
//
//  ─── RENDER DOĞRULAMASI (varsayım değil, ölçüm) ────────────────────────
//  Inter (Inter18pt-*) ve SF Mono font DOSYALARINDA U+20D2 YOKTUR
//  (CTFontGetGlyphsForCharacters → glyph 0). Bu yüzden karakter, sistem
//  font kaskadıyla başka bir fonttan gelir.
//
//  iOS 26.3 simülatöründe (iPhone 17 Pro) gerçek uygulama derlenip
//  ekran görüntüsü alınarak GÖZLE doğrulandı:
//    · Inter ve `.monospaced` — 8pt / 9pt / 13pt / 20pt / 24pt / 34pt /
//      110pt: çizgi X'in tam ortasına oturuyor, kutu (tofu) YOK, kayma YOK.
//    · `.tracking(0…3)` — HUD dilinin harf aralığı çizgiyi KAYDIRMIYOR.
//    · `.kerning(0)`, `.monospacedDigit()`, `.contentTransition(.numericText())`,
//      gradient/shadow/renk altında bozulma YOK.
//    · Negatif/pozitif önek ("-X⃒1,234.50", "+X⃒980") doğru diziliyor.
//  Bu yüzden METİN YOLU birincil yoldur; çizilmiş glif hero'lar içindir.
//
//  ─── DIŞA AKTARILAN METİN ──────────────────────────────────────────────
//  Panoya/paylaşıma giden sicil metinleri (ENGRAVE) birleştirici karakter
//  TAŞIMAZ: hedef uygulamanın fontu bilinmez. Orada `plain()` kullanılır →
//  "1,234.50 P1X". Uydurma karakter basmaktansa birimin adı yazılır.
//
//  ─── SINIR ─────────────────────────────────────────────────────────────
//  Bu dosya YALNIZ İŞARET basar. Sayıyı ASLA kendisi kısaltmaz, ölçeklemez
//  ya da yuvarlamaz — `mark()` önüne gelen hazır metne dokunmaz, `money()` /
//  `amount()` ise TrueScale'e (SAYI POLİTİKASI §7b) delege eder. TrueScale
//  yasası bozulmadan geçerlidir.
//

import SwiftUI

enum P1XSymbol {

    // MARK: - İşaret

    /// P1X'in para işareti: ortasından dikey çizgi geçen X.
    /// `X` (U+0058) + `COMBINING LONG VERTICAL LINE OVERLAY` (U+20D2).
    static let symbol = "X\u{20D2}"

    /// Birimin sade adı. Dışa aktarılan metin, VoiceOver ve font garantisi
    /// olmayan her yüzey bunu kullanır.
    static let code = "P1X"

    // MARK: - İşaretleme (SAYIYA DOKUNMAZ)

    /// Hazır formatlanmış bir tutarın önüne işareti koyar.
    /// Çağıran taraf sayıyı nasıl ürettiyse öyle kalır (TrueScale /
    /// formattedPrice sözleşmeleri korunur).
    static func mark(_ formatted: String) -> String {
        "\(symbol)\(formatted)"
    }

    /// İşaretli tutar: `+`/`-` öneki işaretin ÖNÜNDE durur ("-X⃒1,234.50"),
    /// tıpkı "-$1,234.50" gibi.
    static func mark(sign: String, _ formatted: String) -> String {
        "\(sign)\(symbol)\(formatted)"
    }

    /// Dışa aktarılan metin için sade biçim: "1,234.50 P1X".
    /// Birleştirici karakter TAŞIMAZ (pano/paylaşım font garantisi yok).
    static func plain(_ formatted: String) -> String {
        "\(formatted) \(code)"
    }

    /// Önekli (± işaretli) hazır metni DOĞRU SIRAYLA işaretler.
    /// `mark()` körce başa yapıştırdığı için "-1.3K" → "X⃒-1.3K" gibi bozuk
    /// dizilim üretiyordu; burada işaret önde kalır: "-X⃒1.3K".
    /// Sayıya dokunmaz (TrueScale sözleşmesi korunur).
    static func markSigned(_ formatted: String) -> String {
        guard let first = formatted.first,
              first == "-" || first == "\u{2212}" || first == "+"
        else { return mark(formatted) }
        return mark(sign: String(first), String(formatted.dropFirst()))
    }

    // MARK: - YUMUŞAK PARA KODU geçidi (tek doğruluk kaynağı)

    /// Sunucunun yumuşak para birimini gösteren KODLARI.
    ///
    /// 🔴 BURASI BİR GÖÇÜN YARASIDIR (ölçüldü 2026-09-09).
    /// Sunucu 2026-04-11'de (`a30a24c` "P1xelcrafts RPG Refactor") enum'u
    /// `TradeQuoteAsset{USD,ITEM}` → `NetworkQuoteAsset{P1X,ITEM}` yaptı ve
    /// aynı commit'te `quoteItemName`i `"USD"` yerine `"P1X"` göndermeye
    /// başladı. iOS bu göçü YAPMADI: `PairData.quoteAsset` tipsiz bir
    /// `String` olduğu için decode hiç patlamadı, kusur beş ay sessiz kaldı
    /// (bir `as`/tipsizlik yine denetlemedi, SUSTURDU).
    ///
    /// Bedeli sessiz ve para yolundaydı: P1X sekmesi HER ZAMAN boş, limit
    /// alım tavanı SIFIR (MAX/%75/%50 → 0), cüzdan satırı 0 yazıyordu.
    /// Oyuncunun EMEĞİYLE kazandığı para kendi pazarında geçmiyordu.
    ///
    /// ⚠ İKİ KODU DA KABUL EDER ve bu kasıtlıdır. `"P1X"` bugünün sunucusu,
    /// `"USD"` göç öncesi kayıt. Prod DB'nin gerçekten P1X taşıdığı
    /// ÖLÇÜLMEDİ (kanıt: commit atalığı + lokal enum + seed). Eski veri
    /// ihtimalini tek yönlü kapatmak yeni bir sessiz kayıp doğururdu:
    /// bilinmeyeni "yok" saymak bu kusurun ta kendisidir.
    ///
    /// ⚠ ELLE YAZILMAZ: bu küme TEK yerdedir. Her dosyada ayrı bir
    /// `== "P1X"` yazmak, kimsenin vermediği dosya-bazlı bir aftır
    /// (mühür kapsamı TİPTİR, dosya değil). Nöbet:
    /// `tools/numbers/p1x_kote_asset_guard.py`
    static let softCurrencyCodes: Set<String> = ["P1X", "USD"]

    /// Bu backend kodu OYUNCUNUN CÜZDANINDAKİ para mı (P1X), yoksa bir
    /// EŞYA mı (GOLD, KEYBOARD…)?
    ///
    /// Karşılaştırma yapan HER yüzey buradan geçer: pazar sekmesi filtresi,
    /// limit-alım kotası, cüzdan satırı, birim adı. `nil` → `false`
    /// (bilinmeyen bir kod para sayılmaz; "Select Pair" da buraya düşer).
    static func isSoftCurrency(_ backendCode: String?) -> Bool {
        guard let backendCode else { return false }
        return softCurrencyCodes.contains(backendCode.buyukHarf(.kod))
    }

    // MARK: - Birim ADI geçidi (backend kodu → oyuncunun gördüğü ad)

    /// Backend'in yumuşak para KODU ekranda AYNEN basıldığında oyuncuya
    /// yanlış BİRİM söylenir: item fiyatı, pair kotasyonu, cüzdan künyesi ve
    /// satın alma onayları "1,240 USD" diyordu. Sayı doğruydu, birim yanlıştı.
    /// (`UserWallet.usdBalance` zaten yalnızca `p1xBalance`'ın takma adıdır.)
    ///
    /// Bu geçit YALNIZ GÖSTERİM adını çevirir; filtreleme/eşleştirme/istek
    /// gövdesi hâlâ ham kodu kullanır (davranış değişmez).
    /// ITEM tarafındaki birimler (GOLD, KEYBOARD…) kendi adlarıyla geçer.
    static func displayCode(_ backendCode: String) -> String {
        isSoftCurrency(backendCode) ? code : backendCode
    }

    // MARK: - TrueScale köprüsü (yeni çağrı yerleri için)

    /// Tam para (2 hane, gruplu, floor) + işaret. FACT-1/2/3.
    static func money(_ value: Double) -> String {
        mark(TrueScale.exactMoney(value))
    }

    /// Backend Decimal string'i → tam para + işaret.
    static func money(_ value: String?) -> String {
        mark(TrueScale.exactMoney(value))
    }

    /// Tam miktar (ödül / maliyet) + işaret. FACT-4 / FACT-6.
    static func amount(_ value: Double) -> String {
        mark(TrueScale.exactAmount(value))
    }

    /// Backend Decimal string'i → tam miktar + işaret.
    static func amount(_ value: String?) -> String {
        mark(TrueScale.exactAmount(value))
    }

    // MARK: - Erişilebilirlik

    /// Gösterilen metnin VoiceOver karşılığı. İşaret "X" diye OKUNMAZ;
    /// birimin adı sonda söylenir: "X⃒1,234.50" → "1,234.50 P1X".
    static func spoken(_ displayed: String) -> String {
        let bare = displayed
            .replacingOccurrences(of: symbol, with: "")
            .trimmingCharacters(in: .whitespaces)
        return bare.isEmpty ? code : "\(bare) \(code)"
    }
}

// MARK: - Çizilmiş glif

/// P1X işaretinin çizilmiş hâli — hero/büyük gösterimler için.
///
/// Birleştirici karakterin çizgisi fallback fonttan gelir ve kalınlığı ana
/// fontun ağırlığına uymaz; 30pt üstü başlıklarda bu fark görünür olur.
/// Burada çizgi doğrudan çizilir ve punto ile ORANTILANIR.
///
/// Metrik notu: hem Inter'de hem SF Mono'da metin kutusunun dikey merkezi
/// ile X'in optik merkezi ~0.36em'de çakışır (ascent/descent ve cap-height
/// oranlarından); bu yüzden `.center` hizalaması doğrudur ve simülatörde
/// gözle doğrulanmıştır.
struct P1XGlyph: View {
    /// Yanındaki rakamla aynı punto.
    let size: CGFloat
    /// Rakamlarla aynı font ailesi kullanılmalı.
    var font: Font
    /// Çizgi kalınlığı / punto oranı. Bold gövdede 0.085 doğrulandı.
    var strokeRatio: CGFloat = 0.085
    /// Çizgi yüksekliği / punto oranı. 1.0 = dolar işaretindeki gibi X'in
    /// üstünden ve altından taşar.
    var lengthRatio: CGFloat = 1.0

    var body: some View {
        Text("X")
            .font(font)
            .overlay(alignment: .center) {
                Rectangle()
                    .frame(
                        width: max(1, (size * strokeRatio).rounded()),
                        height: size * lengthRatio
                    )
            }
            .accessibilityHidden(true)
    }
}

// MARK: - VoiceOver geçidi

extension View {
    /// Tek `Text` için: ekranda işaret, kulakta "P1X".
    /// Kullanım: `Text(P1XSymbol.mark(x)).p1xVoice(P1XSymbol.mark(x))`
    func p1xVoice(_ displayed: String) -> some View {
        accessibilityLabel(Text(P1XSymbol.spoken(displayed)))
    }

    /// `P1XGlyph` + rakam gibi ÇOK PARÇALI gösterimler için: parçalar tek
    /// erişilebilirlik öğesine toplanır ve "1,234.50 P1X" okunur.
    func p1xVoiceGroup(_ formatted: String) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(P1XSymbol.plain(formatted)))
    }
}
