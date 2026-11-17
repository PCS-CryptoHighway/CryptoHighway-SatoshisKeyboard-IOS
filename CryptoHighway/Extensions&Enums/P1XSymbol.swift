//
//  P1XSymbol.swift
//  CryptoHighway
//
//  PARA İŞARETİ POLİTİKASI — tek geçit.
//
//  🔴 YASA DEĞİŞTİ (2026-10-03, dal sk-dalga8 · plan §0.4 h.34 + Reader C8 +
//  KARAR 52): oyuncunun gördüğü tek sanal para **sanal $**'dır; P1X sunucuda
//  DEFTER BİRİMİ olarak yaşar, adı ve X⃒ işareti oyuncuya GÖRÜNMEZ.
//  100 P1X = 1 $. Bu dosya artık işaret basmaz: P1X tutarını ÷100 ile sanal
//  $'a çevirip TEK biçimleyiciye (`SKSanalDolar`, dil zorunlu) verir.
//    · `dolar(p1x, dil:)` · `isaretliDolar` · `kisaDolar` — girdi P1X'tir.
//    · Kripto PİYASA FİYATI (BTC/ETH kotasyonu, emrin limit fiyatı, giriş/
//      likidasyon fiyatı) hâlâ kapsam DIŞIDIR: zaten $'dır, bölünmez.
//    · Oyuncunun YAZDIĞI tutar (numpad, limit fiyatı) $'dır; sunucuya P1X
//      giderken ×100 (`p1x(dolarGirdisi:)`).
//  Aşağıdaki "DOLAR İŞARETİ = GERÇEK PARA" yasası ve X⃒ glifi bu tarihe kadar
//  geçerliydi; tarihçe olarak duruyor (sanal $ VIRTUAL $ rozetiyle yaşar,
//  plan §0.3; gerçek para yüzeyleri StoreKit `displayPrice` taşır).
//
//  ─── TARİHÇE (2026-10-03 öncesi yasa) ───────────────────────────────────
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

import Foundation

enum P1XSymbol {

    /// Birimin İÇ adı (sunucu kodu). Oyuncuya GÖRÜNMEZ (h.34).
    static let code = "P1X"

    /// Sanal $'ın kısa etiketi (p1x_ad R2) — sekme, başlık, alan öneki.
    /// Tek yerde durur ki "$" literali yalnız bu geçitte yaşasın
    /// (`dolar_isareti_guard` Y2). Sayının kendisi `dolar(…)` ile biçimlenir.
    static let isaret = "$"

    /// 100 P1X = 1 $ (h.34).
    static let p1xDolar: Double = 100

    // MARK: - P1X → sanal $ (h.34 · KARAR 52)

    /// P1X defter tutarı → sanal $ metni: `$12,345.67` / `$12.345,67`.
    static func dolar(_ p1x: Double, dil: SKParaDili) -> String {
        SKSanalDolar.metin(p1x / p1xDolar, dil: dil)
    }

    static func dolar(_ p1x: Decimal, dil: SKParaDili) -> String {
        dolar(NSDecimalNumber(decimal: p1x).doubleValue, dil: dil)
    }

    /// Sunucu metni (`"123456"`) → sanal $. Biçimsizse `—` (uydurma yok).
    static func dolar(_ p1x: String?, dil: SKParaDili) -> String {
        guard let v = sayi(p1x) else { return "—" }
        return dolar(v, dil: dil)
    }

    /// İşaretli: `+$0.75` · `-$0,75` · sıfırda işaretsiz (`SKSanalDolar.pnl`).
    static func isaretliDolar(_ p1x: Double, dil: SKParaDili) -> String {
        SKSanalDolar.pnl(p1x / p1xDolar, dil: dil)
    }

    static func isaretliDolar(_ p1x: String?, dil: SKParaDili) -> String {
        guard let v = sayi(p1x) else { return "—" }
        return isaretliDolar(v, dil: dil)
    }

    /// X364 — P1X tutarının EKRANDA basılan (cent'e yuvarlanmış) değerinin yönü: −1 · 0 · +1 (`SKSanalDolar.yon`).
    /// Renk bunu okur: −$0,004 «$0,00» basılır → 0 → nötr. Biçimsiz metin 0 (değer iddia edilmez).
    static func yon(_ p1x: Double) -> Int {
        SKSanalDolar.yon(p1x / p1xDolar)
    }

    static func yon(_ p1x: String?) -> Int {
        guard let v = sayi(p1x) else { return 0 }
        return yon(v)
    }

    /// Kısa: `$1.2M` / `$1,2 Mn` (yön −∞, KARAR 52).
    static func kisaDolar(_ p1x: Double, dil: SKParaDili) -> String {
        SKSanalDolar.kisa(p1x / p1xDolar, dil: dil)
    }

    /// BEDEL kısası: yön YUKARI (`formatCostToShortNumber` yasası — bedel
    /// küçük görünmez). Tek biçimleyicinin −∞ yolunun aynası: ceil(x) =
    /// −floor(−x); kademe atlaması da oradan gelir ($999.95K → `$1M`).
    static func kisaBedel(_ p1x: Double, dil: SKParaDili) -> String {
        guard p1x > 0 else { return kisaDolar(p1x, dil: dil) }
        let s = SKSanalDolar.kisa(-p1x / p1xDolar, dil: dil)
        return s.hasPrefix("-") ? String(s.dropFirst()) : s
    }

    /// Oyuncunun $ olarak yazdığı tutar → sunucuya gidecek P1X (×100, cent'e
    /// yuvarlanır; P1X tam sayıdır — `Decimal(36,0)`).
    static func p1x(dolarGirdisi usd: Double) -> Double {
        // En yakın cent, yön AÇIK: girdi ondalık yazılmış bir tutardır;
        // `.down` 0,29 × 100 = 28,999… ikili kaymasını 28'e indirirdi.
        (usd * p1xDolar).rounded(.toNearestOrAwayFromZero)
    }

    /// Kısa etiket (p1x_ad R2): yumuşak para kodu → "$", ITEM adı aynen.
    /// YALNIZ ad/başlık/sekme içindir; bir SAYININ yanına konmaz — P1X sayısı
    /// "$" etiketiyle 100 kat yanlış okunur. Sayı `dolar(…)` ile biçimlenir.
    /// (Eski `displayCode` "P1X" basıyordu; 2026-10-03'te kalktı.)
    static func kisaAd(_ backendCode: String) -> String {
        isSoftCurrency(backendCode) ? isaret : backendCode
    }

    /// Ad/başlık yerinde birimin oyuncuya görünen adı (h.34 · dil-rol 10-07):
    /// yumuşak para → "virtual $" / "sanal $" (eşya pazarı "BTC/USD", kur
    /// hücresi "1234 USD" ham kodu basıyordu); ITEM kotası kendi adıyla.
    /// Gerçek kripto kotasyonunun "USD"si bu kapıdan GEÇMEZ (rol ayrı).
    static func birimAdi(_ backendCode: String, itemAdi: String?, dil: SKParaDili) -> String {
        isSoftCurrency(backendCode) ? (dil == .tr ? "sanal $" : "virtual $") : (itemAdi ?? backendCode)
    }

    /// İlan/teklif tutarı kendi para birimiyle (SAYI POLİTİKASI §7b.2 FACT-4,
    /// tam): yumuşak parada sanal $ (`$1,240.00`, ÷100); ITEM/GOLD parada
    /// tam adet + kod ("12 GOLD"). Silkroad vitrini, satın alma onayı, kese
    /// künyesi ve teklif satırları aynı kuraldan okur.
    static func tutar(_ ham: String?, birim: String, dil: SKParaDili) -> String {
        isSoftCurrency(birim) ? dolar(ham, dil: dil) : "\(TrueScale.exactAmount(ham, dil: dil)) \(birim)"
    }

    /// Teklif/fiyat girdisi sunucuya: yumuşak para ilanında oyuncu $ yazar →
    /// P1X tam sayı metni (×100); GOLD/ITEM ilanında girdi aynen gider.
    static func gonderim(_ girdi: String, birim: String) -> String {
        guard isSoftCurrency(birim), let v = sayi(girdi.replacingOccurrences(of: ",", with: ".")) else { return girdi }
        // X401 · 33-delta ŞD5 (aynı sınıf): `Int64(Double)` kesin sınır dışında çöküyordu. Sınır dışı tutar "0" gider
        // (sunucu pozitif ister → reddeder); dolar metnini P1X diye yollamak 100 kat sessiz hata olurdu.
        guard let tam = kesinP1x(p1x(dolarGirdisi: v)) else { return "0" }
        return String(tam)
    }

    /// X401 · 33-delta ŞD5: P1X → tam sayı, Double'ın tam sayıyı kesin taşıdığı sınırda (2^53; `SKTusTakimiGirdisi.kesinTavan`
    /// ile aynı sayı — bu dosya bağımsız derlenir, nöbet ikisini eşit tutar). Aşan / sonlu olmayan / kesirli → `nil`.
    static func kesinP1x(_ p1x: Double) -> Int64? {
        guard p1x.isFinite, abs(p1x) <= 9_007_199_254_740_992 else { return nil }
        return Int64(exactly: p1x)
    }

    /// `"1234.5"` · `"1,234.5"` → Double; boş/biçimsiz → nil.
    static func sayi(_ metin: String?) -> Double? {
        guard let t = metin?.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces),
              !t.isEmpty, let v = Double(t), v.isFinite else { return nil }
        return v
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

}
