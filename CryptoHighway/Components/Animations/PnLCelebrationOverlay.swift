//
//  PnLCelebrationOverlay.swift
//  CryptoHighway
//
//  KANONİK FEEDBACK DİLİ — "RealizePop".
//  ------------------------------------------------------------------
//  Oyundaki HER görsel feedback tek bir authentic animasyonla konuşur:
//  Pro sayfasında pozisyon kapatınca ortada çıkan "$+5" realize pop'u.
//  Bu dosya o animasyonu TEK KAYNAK haline getirir (`RealizePopView`)
//  ve iki giriş noktası sunar:
//    1. `.positionClosed` (PnLClosePayload)  → PnL realize (BİREBİR korunur)
//    2. `.realizePop`     (RealizePayload)   → her yerden genel feedback
//  Her ikisi de aynı `RealizeSpec`'e map'lenir → aynı flash + spring pop +
//  rise/fade + worn-doktrin accent + intensity ladder. Tek dil, tek his.
//
//  Katmanlar (birebir): tam-ekran accent flash (.softLight) + merkez
//  monospace .black hero + opsiyonel subtitle/header + .massive worn
//  finisher süpürmesi (.plusLighter, tek atış). repeatForever YOK.
//

import SwiftUI

// MARK: - Notifications

extension Notification.Name {
    /// PnL realize — pozisyon kapanış feedback'i (6 yayıncı: PositionsList,
    /// CryptoView Realize All, Wallet, Market, RealTimeService WS, PositionsVM).
    static let positionClosed = Notification.Name("positionClosed")

    /// Kanonik genel feedback — oyundaki her yüzey (P1X claimed, order created,
    /// drop locked, daily +GOLD, pasif harvest, LFA combo …) bunu post eder.
    /// object: `RealizePayload`.
    static let realizePop = Notification.Name("realizePop")

    /// Kârlı pozisyon kapanışı — peak-end hunisinin tetik sinyali.
    static let founderFirstWinCandidate = Notification.Name("founderFirstWinCandidate")

    /// KALP döngüsü — likidasyon (THE HURT) overlay'i söndükten SONRA dōjō dönüş
    /// kartı adayı (hurt→train linki). object: Bool (firstHurt → daha güçlü copy).
    /// DojoReturnCardHost dinler; yalnız GERÇEK likidasyonda post edilir.
    static let dojoReturnCandidate = Notification.Name("dojoReturnCandidate")
}

// MARK: - PnL payload (değişmedi — 6 yayıncı bunu gönderir)

struct PnLClosePayload {
    let pnlUsd: Double
    let pnlPercent: Double
    let symbol: String
    let side: String
    /// 2026-05-11 — Pozisyon kapanma sebebi (backend ActiveMissionCloseReason):
    /// "USER", "LIQUIDATION", "TPSL". Overlay bu değere göre dramatize edilir.
    /// Eski call-site'lar nil geçse de geriye uyumlu (default USER davranışı).
    let closeReason: String?
    /// 2026-07-26 (çift-pop fix) — kapanan pozisyonun kimliği. AYNI kapanış iki
    /// bağımsız kaynaktan yayınlanıyordu: WS `positionClosedDetail` (anlık) ve
    /// view/VM close akışı → aynı $+X iki kez patlıyordu. Host bu id ile dedup
    /// eder. Toplu (close-all) yayınlarda nil — orada aggregate koruması işler.
    let positionId: String?

    init(
        pnlUsd: Double,
        pnlPercent: Double,
        symbol: String,
        side: String,
        closeReason: String? = nil,
        positionId: String? = nil
    ) {
        self.pnlUsd = pnlUsd
        self.pnlPercent = pnlPercent
        self.symbol = symbol
        self.side = side
        self.closeReason = closeReason
        self.positionId = positionId
    }
}

// MARK: - Kapanış pop'u dedup (tek merkez)

/// Aynı pozisyon kapanışının iki kaynaktan (WS detail + view/VM close callback)
/// çift pop üretmesini engeller. Kural:
///  • positionId varsa: 30s içinde aynı id bir daha kutlanmaz (ilk gelen kazanır).
///  • Toplu "ALL" realize pop'u geldiyse 2.5s boyunca PER-POZİSYON pop'ları
///    susturulur (close-all'da 1 toplam + N tek pop yağmuru olmaz).
///  • LİKİDASYON ASLA susturulmaz — THE HURT her zaman hissedilir.
@MainActor
enum ClosePopDedup {
    private static var seen: [String: Date] = [:]
    private static var aggregateUntil: Date = .distantPast
    private static let ttl: TimeInterval = 30
    private static let aggregateWindow: TimeInterval = 2.5

    static func shouldSkip(_ p: PnLClosePayload) -> Bool {
        let now = Date()
        let isLiquidation = (p.closeReason ?? "").buyukHarf(.kod) == "LIQUIDATION"

        // Toplu realize (close-all) — pencereyi aç, kendisi her zaman geçer.
        if p.positionId == nil && p.symbol.buyukHarf(.kod) == "ALL" {
            aggregateUntil = now.addingTimeInterval(aggregateWindow)
            return false
        }

        guard let id = p.positionId else { return false }   // id yok → dedup edilemez

        // TTL temizliği (sözlük sınırsız büyümesin).
        seen = seen.filter { now.timeIntervalSince($0.value) < ttl }

        if let last = seen[id], now.timeIntervalSince(last) < ttl {
            return true                                     // aynı kapanış, ikinci kaynak
        }
        if !isLiquidation && now < aggregateUntil {
            seen[id] = now                                  // toplu pop'un parçası
            return true
        }
        seen[id] = now
        return false
    }
}

// MARK: - Canonical feedback vocabulary

/// Feedback tonu — hareket ailesini seçer.
///   gain → spring pop + yüksel/sön (kâr dili)
///   loss → spring pop + sarsıntı/sön (zarar dili; PnL'e özel)
enum RealizeTone { case gain, loss }

/// Feedback şiddeti — fontSize / scale / flashPeak / glow merdiveni.
/// (Eski `PnLIntensity`'nin genelleştirilmiş hâli; değerler birebir.)
enum RealizeMagnitude {
    case subtle   // küçük
    case medium
    case strong
    case massive  // seremonik

    /// PnL yüzde eşikleriyle uyumlu miktar-tabanlı türetme (P1X/GOLD/combo).
    static func forAmount(_ n: Int) -> RealizeMagnitude {
        switch abs(n) {
        case ..<100:                 return .subtle
        case 100..<10_000:           return .medium
        case 10_000..<1_000_000:     return .strong
        default:                     return .massive
        }
    }

    var fontSize: CGFloat {
        switch self {
        case .subtle:  return 28
        case .medium:  return 34
        case .strong:  return 40
        case .massive: return 46
        }
    }
    var textMaxScale: CGFloat {
        switch self {
        case .subtle:  return 1.1
        case .medium:  return 1.3
        case .strong:  return 1.5
        case .massive: return 1.8
        }
    }
    var flashPeak: Double {
        switch self {
        case .subtle:  return 0.08
        case .medium:  return 0.15
        case .strong:  return 0.22
        case .massive: return 0.35
        }
    }
    var glowRadius: CGFloat {
        switch self {
        case .subtle:  return 4
        case .medium:  return 8
        case .strong:  return 14
        case .massive: return 22
        }
    }
}

/// Ses/haptik profili — görsel dil tek olsa da ses bağlama göre değişir.
///   silent  → çağıran kendi sesini çalıyor (LFA tap) veya sessiz
///   confirm → yumuşak UI onay dokunuşu (toast/label — hafif haptic)
///   reward  → ödül kazanımı (GOLD/item — success + successPop)
///   pnlGain/pnlLoss → PnL realize'ın BİREBİR mevcut ses merdiveni
enum RealizeSound { case silent, confirm, reward, pnlGain, pnlLoss }

/// Kanonik feedback isteği — çağıranların post ettiği sade payload.
/// Host bunu `RealizeSpec`'e çözer (worn accent + magnitude türetme).
struct RealizePayload {
    var heroText: String            // "+8", "+1,240 P1X", "ORDER CREATED"
    var subtitle: String? = nil     // "P1X CLAIMED", "BTC LONG", nil
    var header: String? = nil       // üst şerit etiketi (opsiyonel)
    var amount: Int? = nil          // set ise magnitude buradan türetilir
    var magnitude: RealizeMagnitude? = nil  // açık override
    var tone: RealizeTone = .gain
    var accent: Color? = nil        // nil → worn accent (gain) / kırmızı (loss)
    var sound: RealizeSound = .silent
    var duration: TimeInterval? = nil
}

/// Overlay'in ihtiyaç duyduğu tam çözülmüş konfigürasyon (tek gerçek kaynak).
struct RealizeSpec: Identifiable {
    let id = UUID()
    var heroText: String
    var subtitle: String? = nil
    var header: String? = nil
    var magnitude: RealizeMagnitude
    var tone: RealizeTone
    var accent: Color
    /// X364 · Onay 292 kalem 1 — alt satırın (yüzde) kendi rengi; `nil` → `accent`. Tutar «$0,00» nötrken yanındaki
    /// «-%0,4» kendi basılan değerinden boyanır (KARAR 160 c).
    var altAccent: Color? = nil
    var dramatic: Bool = false          // liquidation-seviyesi zarar draması
    var sound: RealizeSound = .silent
    var registerHeat: Bool = false      // SessionHeatTracker.registerWin (PnL kâr)
    var showFinisher: Bool = false      // .massive worn çapraz süpürme
    var titleStamp: String? = nil       // .massive worn unvan damgası
    /// Zirvenin SESİ — kuşanılı doktrinin `sting`i (Ryu #22 DoctrineVoice).
    ///
    /// 🔴 KAPATILAN AYRIŞMA (2026-08-24): `.massive` kârda ekrana `worn.title`
    /// damgası basılıyordu ama ses jenerik `.rare` kalıyordu. Yani zirvede
    /// **göz kimliği görüyor, kulak duymuyordu** — aynı anın iki duyusu iki
    /// farklı şey söylüyor ([[feedback-ikiz-ekran]]nın duyular arası hâli).
    ///
    /// ⚠ `titleStamp` ile AYNI koşuldan doğar (aşağıdaki iki kurucu). Bağ
    /// koşula değil, koşulun KENDİSİNE bağlandı: damga varsa ses de vardır,
    /// yoksa ikisi birden yoktur. Ayrışma yapısal olarak imkânsız.
    ///
    /// ⚠ nil ⇒ bugünkü ses BİREBİR korunur (`.rare`). Kuşanmamış oyuncu
    /// için değişiklik SIFIR — ve bu kanon: *"kuşanmamışa kazanılmamış bir
    /// hattın davulu çalınmaz"* (`LFAPlayView` K2 reçetesi).
    /// Tören ZAMANLAMASINA dokunulmaz: aynı çağrı, aynı `asyncAfter`.
    var doctrineSting: ActionSound? = nil
    /// Zirvenin DOKUNUŞU — kuşanılı doktrinin imza haptiği (Ryu #20).
    ///
    /// 🔴 ÜÇÜNCÜ DUYU (2026-08-24). Aynı an için üç duyu ayrı ayrı kapandı:
    /// göz (`titleStamp` — daha önce) · kulak (`doctrineSting` — bu turda) ·
    /// **dokunuş (bu alan)**. Ses indiği turda haptik `.heavy` jenerik kalmıştı;
    /// yani ayrışma tam olarak kapanmamış, bir duyu geride bırakılmıştı.
    ///
    /// ⚠ ÜÇÜ DE AYNI KOŞULDAN doğar (aşağıdaki iki kurucu). Nöbet üçünün
    /// ifadesinin BİREBİR eşit olmasını çiviler — biri gevşerse zirvede
    /// duyular yine ayrışır.
    ///
    /// ⚠ Kuşanmamışta nil ⇒ bugünkü ikili vuruş (`.heavy` + 0.12s `.successPop`)
    /// BİREBİR korunur. Kuşanılıda imza KENDİ ikinci vuruşunu taşıdığı için
    /// jenerik ikinci vuruş DÜŞER — yoksa iki farklı "ikinci vuruş" üst üste
    /// biner ve tören bulanır.
    var doctrineIdentity: IdentitySet? = nil
    var duration: TimeInterval = 1.4
    var founderPnL: PnLClosePayload? = nil  // dismiss sonrası founder dürtmesi
    /// İMZA/REFERANS efekt (PnL $+5) — kullanıcının EN SEVDİĞİ; efekt ayarlarından
    /// MUAF (popsOn/flashesOn/glowOn/intensity ne olursa olsun HER ZAMAN tam gösterilir).
    /// Yalnız genel .realizePop çağıranları (LFA/ödül) ayarlara tabidir.
    var bypassGates: Bool = false
    /// THE HURT (2026-07-24 · MLBB Dalga 2) — CryptoMarket likidasyonunda dürüst
    /// eğitici DERS satırı (kuşanılıysa kimlik sesi; "the dōjō was for this").
    var lessonLine: String? = nil
    /// THE HURT — risk-ÖLÇEKLİ dünya-sarsıntısı: yalnız likidasyon (disiplinsiz
    /// blowup), % wipe büyüdükçe ağırlaşır. Disiplinli/manuel kayıp = 0 (sarsmaz).
    var hurtShake: CGFloat = 0
    /// MULTI-KILL TRANSFER — kârlı kapanışta LFA heat bandı (×N ASCENDING...) →
    /// dojo'nun bağımlılık dili CryptoMarket kazancına taşınır.
    var heatBand: String? = nil
    /// İLK LİKİDASYON — vizyonun öğretme anı (tek-sefer, "THE FIRST FALL"). true iken
    /// render (startAnimation) hasSeenFirstLiquidation flag'ini yazar (superseded spec değil).
    ///
    /// 🔒 MÜHÜR — İLK-İDDİA ÇAPASI CİHAZ YERELİ, BİLEREK DÜZELTİLMEDİ (2026-08-22)
    ///
    /// Bu iki bayrak oyuncuya AÇIK BİR "İLK" BEYANI yaptırır: ekrana
    /// `pnl.first.fall` ("THE FIRST FALL" / "İLK DÜŞÜŞ") ve `pnl.first.edge`
    /// ("THE FIRST EDGE" / "İLK ÜSTÜNLÜK") basılır, ders satırı değişir ve
    /// tören SÜRESİ bile buna bağlıdır (`duration = (firstHurt || firstTriumph)
    /// ? 2.6 : …`). Yani burası "henüz kurulmamış bir tören" değil, CANLI bir
    /// iddiadır. İddia KİMLİĞE aittir — ama çapası CİHAZA: `UserDefaults`
    /// (`hasSeenFirstLiquidation` · `hasSeenFirstTriumph`).
    ///
    /// ÖLÇÜLEN İKİ KUSUR (2026-08-22 — ikisi de bugün CANLI, ters yönlerde):
    ///   A · FAZLA-İDDİA — sil/yeniden kur ya da ikinci cihaz, AYNI hesap:
    ///       bayrak 0'dan doğar → oyuncuya "THE FIRST FALL" İKİNCİ KEZ denir.
    ///       Hesap aynı olduğu için "yeni oyuncu" mazereti YOK; oyunun en
    ///       ağır cümlesi yalan söyler.
    ///   B · EKSİK-İDDİA (sessiz kayıp) — aynı cihazda İKİNCİ hesap: bayrak
    ///       zaten true ve çıkışta hiçbir yer temizlemiyor (ölçüldü: depoda
    ///       `removePersistentDomain` = 0 isabet, bu iki anahtar için
    ///       `removeObject` = 0) → GERÇEKTEN ilk düşüşünü yaşayan oyuncu
    ///       töreni HİÇ görmez.
    ///
    /// DOĞRU ÇAPA sunucuda kullanıcı-başına MONOTONİK bir alandır ("halka":
    /// `UserRingState.deepestIndex`; geçiş anını YALNIZ sunucu üretir).
    /// Ölçüm 2026-08-22: sunucuda `UserRingState|deepestIndex|crossedNow|
    /// getRingState` = 0 isabet (src/ + prisma/ + tests/) — VAKUM KONTROLÜ
    /// `grep -c '^model ' prisma/schema.prisma` = 129, yani tarama gerçekten
    /// koştu; iOS'ta da 0. Kararın kendisi ve KALDIRMA KOŞULU
    /// `prisma/schema.prisma` sonundaki "HALKA (RING) KURULMADI" mühründedir.
    ///
    /// ✅ 2026-09-06 · 20.48 — A ŞIKKI KAPANDI, MÜHÜR DURUYOR.
    /// Halka kuruldu: sunucuda `UserRecord` üzerinde `ceremony.firstFall` ·
    /// `ceremony.firstEdge` (monotonik `GREATEST`, 0→1, geri dönmez).
    /// `firstFall`in geçiş anını SUNUCU üretir (gerçek LIQUIDATION kapanışı);
    /// `firstEdge`inki istemcide kalır çünkü eşiği (|pnl%| >= 50) bir GÖRÜNTÜ
    /// ölçeğidir ve sunucuya kopyalamak aynı gerçeğin iki kopyası olurdu.
    /// Bu bayraklar YERİNDE KALIR ve tören onları okumaya DEVAM eder — mührün
    /// kendi uyarısı: töreni ağa bağlama, çevrimdışı ilk likidasyonda susmasın.
    /// Giriş anında `RekorDefteri` yerel aynayı TOHUMLAR (`max(yerel, sunucu)`),
    /// tören oynadığı AN da sunucuya bildirir. B şıkkı 20.33'te kapanmıştı.
    ///
    /// ⛔ CAZİP AMA YANLIŞ DÜZELTME — anahtarı kullanıcıyla adlamak
    /// (`"hasSeenFirstLiquidation.<userId>"`): B'yi kapatır, A'yı KAPATMAZ ve
    /// aynı hamlede MEVCUT HER OYUNCUNUN bayrağını sıfırlar → bir sonraki
    /// likidasyonda hepsine toplu "THE FIRST FALL" denir. Yerel depo kimliğe
    /// ait bir iddiayı taşıyamaz; çözüm daha iyi bir anahtar ADI değil,
    /// SUNUCU ALANIDIR.
    /// ⛔ Ve töreni AĞA BAĞLAMA: çevrimdışı ilk likidasyonda tören HİÇ
    /// oynamazsa kusur yalnızca yön değiştirir (sessiz kayıp — B'nin ikizi).
    /// Sunucu alanı yerel aynayı TOHUMLAR; tören yereli okumaya devam eder.
    ///
    /// NÖBET: `tools/numbers/ilk_iddia_capasi_guard.py` — çapalı "ilk" iddiası
    /// kümesi TAM OLARAK bu ikisidir; üçüncü bir iddia doğarsa kırmızı yanar.
    var firstHurt: Bool = false
    /// İLK ANLAMLI KAZANÇ — "THE FIRST EDGE" (fall'ın simetriği). true iken render
    /// hasSeenFirstTriumph flag'ini yazar. Çapa mührü: yukarıda (`firstHurt`) —
    /// bu bayrak AYNI cihaz-yerel kusuru paylaşır (A: tekrar, B: sessiz kayıp).
    var firstTriumph: Bool = false

    // MARK: PnL adapter — mevcut $+5 davranışı BİREBİR korunur.
    static func fromPnL(_ p: PnLClosePayload) -> RealizeSpec {
        let isProfit = p.pnlUsd >= 0
        let isLiq = p.closeReason == "LIQUIDATION"
        // closeReason EŞLEMESİ (çekirdek değişmedi, yalnız sözlük genişledi):
        // backend `TAKE_PROFIT` / `STOP_LOSS` üretir; `"TPSL"` bu backend'de
        // ASLA üretilmez ve eşleşme hiç tutmuyordu ⇒ TP/SL kapanışında başlık
        // basılmıyordu. Legacy değer tolerans olarak korunur.
        let isTPSL = p.closeReason == "TPSL"
            || p.closeReason == "TAKE_PROFIT"
            || p.closeReason == "STOP_LOSS"
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        // X364 · Onay 292 kalem 1: kahraman tutarın rengi BASILAN (cent'e yuvarlanmış) değerin yönünden — «$0,00» (tam 0
        // da, −0,4 P1X da) nötr kahraman tonu `rdlMetin` (Onay: büyük değer → rdlMetin); eskiden ham `pnlUsd >= 0`:
        // küçük zarar kırmızı «$0,00». Tek kural `skYonRengi`. Likidasyon kırmızı kalır (kayıp dramı).
        let accent: Color = isLiq ? .brandRed
            : skYonRengi(P1XSymbol.yon(p.pnlUsd), kar: worn?.accent ?? .brandCyan, zarar: .brandRed, notr: .rdlMetin)
        let mag: RealizeMagnitude = {
            if isLiq { return .massive }
            let a = abs(p.pnlPercent)
            if a < 5 { return .subtle }
            if a < 50 { return .medium }
            if a < 200 { return .strong }
            return .massive
        }()
        let sign = isProfit ? "+" : ""
        // SEMBOL SINIRI (2026-08-04) — bu tutar P1X'tir, dolar DEĞİL. Oyunun
        // en görünür rakamının "$" demesi, kurduğumuz tek kuralı en yüksek
        // sesle çiğniyordu: dolar işareti gördüğün yerde GERÇEK para vardır,
        // başka hiçbir yerde yoktur. Kutlamanın DNA'sı (merkezi konum,
        // şiddet ölçeği, süre, renk, ses) DEĞİŞMEDİ — yalnız birim doğru
        // söyleniyor. Kısaltma da kalktı: para ölçeklenmez (TrueScale yasası).
        // dalga-8 (h.34 + KARAR 52): yukarıdaki "dolar = gerçek para" yasası
        // değişti — PnL P1X'tir ve oyuncuya SANAL $ olarak görünür (÷100,
        // tam, kısaltmasız). Eski dizilim "X⃒-1,234" (eksi işaretin ardında)
        // da böylece düzeldi: "-$12.34".
        let hero = isProfit ? P1XSymbol.isaretliDolar(p.pnlUsd, dil: AppLocale.paraDili)
                            : P1XSymbol.dolar(p.pnlUsd, dil: AppLocale.paraDili)
        let sub = SKSayi.yuzde(p.pnlPercent, dil: AppLocale.paraDili, hane: 1)   // EN +4.2% · TR +%4,2 (KARAR 52 i)
        // X364 · Onay 292 kalem 1: alt satır kendi BASILAN metninin yönünden («%0,0» işaretsiz → nötr). Likidasyonda accent.
        let subAccent: Color? = isLiq ? nil
            : skYonRengi(skMetinYonu(sub), kar: worn?.accent ?? .brandCyan, zarar: .brandRed, notr: .rdlMetin)
        // İLK LİKİDASYON — vizyonun ÖĞRETME ANI ("bir şeyi fark etmelerini istiyorum:
        // it is going to hurt more"). Oyuncu LFA'da disiplin eğitip gerçek kaybı İLK KEZ
        // hissettiği pivotal an; tek-sefer persisted → daha uzun + daha açık ders beat'i.
        // Flag'ler SALT-OKUNUR burada (fabrika saf) — render'da set edilir (startAnimation),
        // superseded/gösterilmeyen spec "ilk" anları tüketmesin (heat fix ile aynı desen).
        // ⚠ ÇAPA CİHAZ YERELİ (bilinen, mühürlü): yeniden kurulum/ikinci cihaz →
        // "İLK" ikinci kez; aynı cihazda ikinci hesap → tören hiç oynamaz. Gerekçe ve
        // kaldırma koşulu `RealizeSpec.firstHurt` tanımındaki mühürde — buraya
        // userId eklemek kusuru BÜYÜTÜR (mühre bak).
        let firstHurt = isLiq && !UserDefaults.standard.bool(forKey: "hasSeenFirstLiquidation")
        // İLK KAZANÇ (anlamlı, >=strong ≈ >=%50) — THE FIRST EDGE: eğitilen elin gerçek
        // pazarda İLK KEZ karşılığını bulduğu an. THE FIRST FALL'ın SİMETRİĞİ: fall+rise =
        // eğitim→bedel/ödül arkı. Küçük scalp tetiklemesin diye >=strong eşiği.
        let firstTriumph = isProfit && (mag == .strong || mag == .massive)
            && !UserDefaults.standard.bool(forKey: "hasSeenFirstTriumph")
        // Z-10 (2026-08-14) — YALNIZ STRING anahtarlandı; süre/sarsıntı/ses/
        // magnitude fabrikada bit-birebir (kutlama yasası). TAKE PROFIT /
        // STOP LOSS açılımı TR'de KÂR AL · ZARAR DURDUR (KARAR 58 c; yalnız
        // dar TP/SL iki dilde aynı kalır).
        let header: String? = isLiq
            ? (firstHurt ? AppLocale.t("pnl.first.fall") : AppLocale.t("pnl.liquidated"))
            : (firstTriumph ? AppLocale.t("pnl.first.edge")
               : (isTPSL ? AppLocale.t(isProfit ? "pnl.header.tp" : "pnl.header.sl") : nil))
        let duration: TimeInterval = (firstHurt || firstTriumph) ? 2.6 : (isLiq ? 1.8 : (isProfit ? 1.4 : 1.2))
        // MULTI-KILL TRANSFER — bandı MUTASYON-SUZ önizle (projectedBandLabel = level+1);
        // gerçek sayım render'da (registerHeat=isProfit → startAnimation'da registerWin).
        // Böylece omegatsu penceresinde superseded/gösterilmeyen kâr pop'u heat'i
        // şişirmez (denetim: heat over-count fix; fabrika saf kalır).
        let heatBand: String? = isProfit ? SessionHeatTracker.shared.projectedBandLabel : nil
        // THE HURT — risk-ölçekli. pnlPercent likidasyonda DAİMA ~%100 wipe (backend
        // 0.995·margin eşiği → sabit, gradyan veremez); onun yerine pozisyon BÜYÜKLÜĞÜ
        // (pnlUsd = mutlak risk edilen) ekseninde ölçekle: büyük pozisyon likidasyonu
        // daha ağır iner. Yalnız likidasyon; disiplinli/manuel kayıp sarsmaz. Dürüst-
        // eğitici ağırlık (dark-pattern DEĞİL); ölçek (/4000) cihazda tunable.
        // Formül `TraumaScale.liquidation(riskUsd:)`e taşındı — BİREBİR aynı
        // (0.45 taban · 0.72 tavan · /4000 ölçek). Sayı burada değil merdivende
        // yaşıyor ki likidasyonun MUGETSU'dan ağır, supernova'dan hafif olduğu
        // TEK yerden okunabilsin.
        let hurtShake: CGFloat = isLiq ? TraumaScale.liquidation(riskUsd: p.pnlUsd) : 0
        let lessonLine: String? = firstHurt
            ? AppLocale.t("pnl.lesson.firstFall")
            : firstTriumph
                ? AppLocale.t("pnl.lesson.firstEdge")
                : (isLiq ? AppLocale.t("pnl.lesson.liquidated") : nil)
        return RealizeSpec(
            heroText: hero,
            subtitle: sub,
            header: header,
            magnitude: mag,
            tone: isProfit ? .gain : .loss,
            accent: accent,
            altAccent: subAccent,
            dramatic: isLiq,
            sound: isProfit ? .pnlGain : .pnlLoss,
            registerHeat: isProfit,   // render'da say (startAnimation) — superseded spec heat'i şişirmez.
            showFinisher: isProfit && mag == .massive && worn != nil,
            titleStamp: (isProfit && mag == .massive) ? worn?.title : nil,
            doctrineSting: (isProfit && mag == .massive) ? worn?.sting : nil,
            doctrineIdentity: (isProfit && mag == .massive) ? worn : nil,
            duration: duration,
            founderPnL: isProfit ? p : nil,
            bypassGates: true,  // $+5 referans efekt — ayarlardan muaf, HER ZAMAN tam.
            lessonLine: lessonLine,
            hurtShake: hurtShake,
            heatBand: heatBand,
            firstHurt: firstHurt,
            firstTriumph: firstTriumph
        )
    }

    // MARK: Genel adapter — .realizePop çağıranları için worn accent çözer.
    static func fromPayload(_ pl: RealizePayload) -> RealizeSpec {
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        let mag = pl.magnitude ?? pl.amount.map { RealizeMagnitude.forAmount($0) } ?? .medium
        let accent = pl.accent ?? (pl.tone == .loss ? .brandRed : (worn?.accent ?? .brandCyan))
        return RealizeSpec(
            heroText: pl.heroText,
            subtitle: pl.subtitle,
            header: pl.header,
            magnitude: mag,
            tone: pl.tone,
            accent: accent,
            dramatic: false,
            sound: pl.sound,
            registerHeat: false,
            // Kimlik mührü — .massive genel KÂR pop'unda (P1X/order/streak dev
            // anları) kuşanılan doktrin unvanı + finisher süpürmesi PnL ile BİREBİR
            // aynı dille basılır. worn kuşanılmıyorsa sıfır ek iz (nötr).
            showFinisher: pl.tone == .gain && mag == .massive && worn != nil,
            titleStamp: (pl.tone == .gain && mag == .massive) ? worn?.title : nil,
            doctrineSting: (pl.tone == .gain && mag == .massive) ? worn?.sting : nil,
            doctrineIdentity: (pl.tone == .gain && mag == .massive) ? worn : nil,
            duration: pl.duration ?? 1.4,
            founderPnL: nil
        )
    }
}

// MARK: - Host (tek merkez leaf host — PnL + genel feedback)

struct RealizePopHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @State private var currentSpec: RealizeSpec? = nil
    /// Omegatsu modal aktifken gelen feedback burada bekler (flash renk çakışması
    /// önlenir). Modal dismiss'inden sonra present. Tek seferde tek sinyal.
    @State private var pendingSpec: RealizeSpec? = nil
    /// Auto-dismiss süperseding token'ı — hızlı ardışık pop'larda eski dismiss
    /// task'ı yeni pop'u kapatmasın (LFA yüksek-frekans için de güvenli).
    @State private var dismissToken: Int = 0

    var body: some View {
        ZStack {
            if let s = currentSpec {
                RealizePopView(spec: s).id(s.id)
            }
        }
        .allowsHitTesting(false)
        .onReceive(NotificationCenter.default.publisher(for: .positionClosed)) { note in
            guard let p = note.object as? PnLClosePayload else { return }
            // Çift-pop fix (2026-07-26) — aynı kapanış WS detail + close callback
            // olarak iki kez geliyordu; likidasyon muaf (THE HURT susturulmaz).
            guard !ClosePopDedup.shouldSkip(p) else { return }
            present(RealizeSpec.fromPnL(p))
        }
        .onReceive(NotificationCenter.default.publisher(for: .realizePop)) { note in
            guard let payload = note.object as? RealizePayload else { return }
            present(RealizeSpec.fromPayload(payload))
        }
        .onChange(of: lfaStore.omegatsuResult) { _, newValue in
            if newValue == nil, let queued = pendingSpec {
                pendingSpec = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    show(queued)
                }
            }
        }
    }

    private func present(_ spec: RealizeSpec) {
        // Ayarlardan "Realize Pops" kapalıysa gösterme — AMA $+5 referans efekt
        // (bypassGates) muaf: ayar ne olursa olsun her zaman gösterilir.
        //
        // 🔴 İŞ SİNYALLERİ GÖRSEL TERCİHE BAĞLANAMAZ (2026-08-12).
        //
        // Bu guard erken dönünce `show()` hiç çalışmıyordu; oysa üç iş
        // sinyalinin TEK yayıncısı `show()` içindeki Task'tı:
        //   • `.founderFirstWinCandidate` — Genesis/Founder teklifi (PARA)
        //   • `.identityClaimCandidate`   — misafirin isim hakkı töreni
        //   • `.dojoReturnCandidate`      — likidasyon sonrası dōjō daveti
        // Yani Grafik ayarlarından "Realize Pops"u KAPATAN oyuncu — ki bunu
        // pil için yapar — ilk kârlı kapanışında Founder teklifini HİÇ
        // görmüyordu. Bir görsel tercih, gelir ve bağ hattını sessizce
        // kesiyordu.
        //
        // Çözüm mevcut deseni izler: dosya zaten `bypassGates` ile "ayardan
        // MUAF olan şey ayrı yürür" kuralını kurmuş. Sinyaller de muaf.
        // Gecikme YOK — sönecek bir tören olmadığı için beklenecek bir şey de
        // yok; normal yolda ise gecikme AYNEN korunur (tören bitince).
        guard spec.bypassGates || EffectsSettings.popsOn else {
            emitOutcomeSignals(spec)
            return
        }
        // RDL §overlay exclusion — Omegatsu açıkken flash chain tier renkleriyle
        // çakışır. Pending'e at (en son gelen kazanır).
        guard lfaStore.omegatsuResult == nil else {
            pendingSpec = spec
            return
        }
        show(spec)
    }

    private func show(_ spec: RealizeSpec) {
        currentSpec = spec
        dismissToken += 1
        let token = dismissToken
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(spec.duration * 1_000_000_000))
            guard token == dismissToken else { return }  // yeni pop devraldı
            currentSpec = nil
            emitOutcomeSignals(spec)
        }
    }

    /// Töreni DEĞİL, SONUCU duyuran sinyaller — tek yayıncı.
    ///
    /// Normal yolda tören söndükten sonra çağrılır (zamanlama aynen korunur:
    /// Founder kartı pop'un üstüne binmez). Görsel kapalıyken `present()`
    /// doğrudan çağırır — beklenecek tören yoktur.
    @MainActor
    private func emitOutcomeSignals(_ spec: RealizeSpec) {
        if let p = spec.founderPnL { maybeShowFounderNudge(for: p) }
        // KALP döngüsü — hurt→train linki. Likidasyon (THE HURT) söndükten
        // SONRA dōjō dönüş kartı adayı. spec.dramatic == isLiq (fromPnL yalnız
        // LIQUIDATION'da set eder; fromPayload daima false) → disiplinli/manuel
        // kayıp tetiklemez, hurtShake ile aynı dürüst eşik. object: firstHurt →
        // ilk düşüşte daha güçlü copy. Sunum kararı DojoReturnCardHost'ta.
        if spec.dramatic && spec.tone == .loss {
            NotificationCenter.default.post(name: .dojoReturnCandidate, object: spec.firstHurt)
        }
    }

    /// Kutlama söndükten sonra: kârlı kapanış = Founder Peak Card ADAYI.
    /// Sunum kararının tamamı FounderPeakCardHost'ta — burada yalnız sinyal.
    @MainActor
    private func maybeShowFounderNudge(for p: PnLClosePayload) {
        // MİSAFİR S8 — tanık (b): İLK MANUEL KAPANIŞ da isim hakkı doğurur
        // (kâr/zarar FARK ETMEZ — tasarım §Adım 5; likidasyonu sunucu zaten
        // saymaz). Ucuz sinyal; karar sunucuda + host'ta.
        NotificationCenter.default.post(name: .identityClaimCandidate, object: nil)

        guard p.pnlUsd > 0 else { return }
        MantraVault.registerFirstWin()  // "Stillness is speed." ilk-kâr milestone'u
        NotificationCenter.default.post(name: .founderFirstWinCandidate, object: nil)
    }
}

// MARK: - Canonical overlay (tek gerçek animasyon kaynağı)

struct RealizePopView: View {
    let spec: RealizeSpec

    @State private var flashOpacity: Double = 0
    @State private var textScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var textOffsetY: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0
    // Doctrine Signature Strike — .massive kâr FİNISHER'ı: doktrin renginde
    // çapraz süpürme (zafer darbesi), tek atış. -1→1 süpürür, sonra kapalı.
    @State private var finisherSweep: CGFloat = -1.0
    // HEAT BREATH — heat bandı kapsülünün tek-atış nabzı (MLBB kill-streak
    // sıcaklık merdiveni). repeatForever YOK; view spec.id ile yeniden
    // yaratıldığından state pop başına sıfırlanır → cleanup gerekmez.
    @State private var bandPulse: CGFloat = 1.0

    // Ayar-duyarlı efekt değerleri (EffectsSettings): glow/flash kapatılabilir +
    // kalite intensity çarpanı.
    // $+5 referans efekt (bypassGates) ayarlardan MUAF — her zaman tam intensity + glow.
    private var fxIntensity: Double { spec.bypassGates ? 1.0 : EffectsSettings.intensity }
    private var effectiveGlow: CGFloat {
        (spec.bypassGates || EffectsSettings.glowOn) ? spec.magnitude.glowRadius * CGFloat(fxIntensity) : 0
    }
    /// Deed Stamp — kuşanılan doktrinin finisher JEST'i (recolor DEĞİL imza):
    /// BUSHIDŌ tek keskin çapraz (katana), TEMPEST çatallı (bolt), TETSU ağır
    /// yatay slam (örs). nil → çapraz (marka).
    private var wornGesture: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }

    // MARK: Heat Breath (SessionHeatTracker bandı — MLBB multi-kill sıcaklık merdiveni)

    /// Band tier'ı METİNDEN türetilir (×3 ASCENDING=1, ×5 UNCHAINED=2, ×8 UNSTOPPABLE=3).
    /// Tracker body'de OKUNMAZ: registerWin startAnimation'da (ilk render'dan SONRA)
    /// çalışır → render-zamanı level okuması bir-eksik olurdu. Band metni fabrikada
    /// projectedBandLabel'dan geldi; tek gerçek kaynak spec'in kendisi. Etiketler
    /// değişirse tier 0'a düşer → kapsül bugünkü statik haliyle render olur (güvenli).
    private var heatTier: Int {
        guard let band = spec.heatBand else { return 0 }
        if band.hasSuffix("UNSTOPPABLE") { return 3 }
        if band.hasSuffix("UNCHAINED")   { return 2 }
        if band.hasSuffix("ASCENDING")   { return 1 }
        return 0
    }

    /// Renk sıcaklığı — ×3-4 kuşanılan doktrin aksanında kalır (kimlik çekirdeği),
    /// ×5+ ambere ISINIR, ×8+ köz turuncusuna TUTUŞUR. brandRed ASLA (kayıp dili —
    /// THE HURT sözlüğü kazanç tarafına sızmaz).
    private var heatBandColor: Color {
        switch heatTier {
        case 3:  return .pulseEmber            // köz — UNSTOPPABLE (RDL jetonu)
        case 2:  return .brandAmber            // ısınıyor — UNCHAINED
        default: return spec.accent            // doktrin aksanı — değişmez
        }
    }

    /// Kapsül glow'u — yalnız ×5+ ve glowOn açıkken. Yeni efekt: $+5 referansının
    /// bypassGates muafiyetine DAHİL DEĞİL (kapalıysa bugünkü statik kapsül birebir).
    private var heatGlowRadius: CGFloat {
        guard heatTier >= 2, EffectsSettings.glowOn else { return 0 }
        return normalize(CGFloat(heatTier) * 3) * CGFloat(EffectsSettings.intensity)
    }

    var body: some View {
        ZStack {
            spec.accent
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .blendMode(.softLight)

            if spec.tone == .gain {
                gainContent
            } else {
                lossContent
            }

            // .massive kâr FİNISHER'ı — DEED STAMP: kuşanılan doktrinin JEST'i
            // (tek atış, plusLighter, hit-test kapalı — repeatForever YOK).
            // flashesOn kapalıysa finisherSweep -1.0'da kalır → hiç render edilmez.
            if finisherSweep > -0.95 {
                doctrineFinisher
                    .ignoresSafeArea()
                    .blendMode(.plusLighter)
                    .allowsHitTesting(false)
            }
        }
        .offset(x: shakeOffset)
        .onAppear { startAnimation() }
    }

    /// Deed Stamp — doktrin JEST'i (aynı finisherSweep -1→1 sürer; tek-atış).
    /// BUSHIDŌ/default: tek keskin çapraz (katana kesiği). TEMPEST: iki ayrık dik
    /// bant (çatallı bolt). TETSU: geniş yatay bant aşağı slam (örs darbesi).
    @ViewBuilder private var doctrineFinisher: some View {
        let s = finisherSweep
        switch wornGesture {
        case .tempest:
            ZStack {
                LinearGradient(colors: [.clear, spec.accent.opacity(0.5), .clear],
                    startPoint: UnitPoint(x: s - 0.22, y: 1.0),
                    endPoint: UnitPoint(x: s + 0.10, y: 0.0))
                LinearGradient(colors: [.clear, spec.accent.opacity(0.32), .clear],
                    startPoint: UnitPoint(x: s + 0.16, y: 1.0),
                    endPoint: UnitPoint(x: s - 0.02, y: 0.0))
            }
        case .tetsu:
            // Örs — geniş yatay bant, s ile yukarıdan aşağı slam (dikey gradient).
            LinearGradient(colors: [.clear, spec.accent.opacity(0.55), .clear],
                startPoint: UnitPoint(x: 0.5, y: s - 0.32),
                endPoint: UnitPoint(x: 0.5, y: s + 0.32))
        default:
            // BUSHIDŌ / marka — tek keskin çapraz katana kesiği (mevcut).
            LinearGradient(colors: [.clear, spec.accent.opacity(0.5), .clear],
                startPoint: UnitPoint(x: s - 0.4, y: 1.0),
                endPoint: UnitPoint(x: s + 0.4, y: 0.0))
        }
    }

    /// Üst şerit etiketi (LIQUIDATED / TAKE PROFIT / STOP LOSS / özel).
    @ViewBuilder private var headerView: some View {
        if let title = spec.header {
            Text(title)
                .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                .tracking(3)
                .foregroundStyle(spec.accent)
                .shadow(color: spec.accent.opacity(0.75), radius: 12)
                .padding(.bottom, normalizeHeight(8))
        }
    }

    private var gainContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            headerView
            Text(spec.heroText)
                .font(.system(size: normalize(spec.magnitude.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(spec.accent)
                .shadow(color: spec.accent.opacity(0.6), radius: effectiveGlow)

            if let sub = spec.subtitle {
                Text(sub)
                    .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                    .foregroundStyle((spec.altAccent ?? spec.accent).opacity(0.75))   // X364: alt satır kendi rengi
            }

            // MULTI-KILL TRANSFER — LFA heat bandı (×N ASCENDING/UNCHAINED/UNSTOPPABLE)
            // kârlı kapanışta da görünür → dojo'nun "on fire" bağımlılık dili CryptoMarket
            // kazancına taşınır (LFAOmegatsuResultHost kapsül diliyle birebir).
            if let band = spec.heatBand {
                Text(band)
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(heatBandColor)
                    .skHarfAraligi(2 + CGFloat(heatTier) * 0.6)   // nefes: harf aralığı sıcaklıkla açılır
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(2))
                    .background(
                        Capsule().fill(heatBandColor.opacity(heatTier >= 2 ? 0.18 : 0.14))
                            // ×8+ — LFAOmegatsuResultHost kapsülünün hairline lehçesi
                            // (iki host en üst basamakta aynı dili konuşur).
                            .overlay(
                                Capsule().strokeBorder(
                                    heatBandColor.opacity(heatTier >= 3 ? 0.5 : 0),
                                    lineWidth: 0.8)
                            )
                    )
                    .shadow(color: heatBandColor.opacity(0.55), radius: heatGlowRadius)
                    .scaleEffect(bandPulse)
                    .padding(.top, normalizeHeight(4))
                    .skTekSatir()
            }

            // .massive worn unvan damgası (STORMBORN vb.) — zafer kimliğinle mühürlenir.
            if let stamp = spec.titleStamp {
                Text(stamp)
                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                    .foregroundStyle(spec.accent)
                    .tracking(3)
                    .shadow(color: spec.accent.opacity(0.6), radius: normalize(8))
                    .padding(.top, normalizeHeight(6))
            }

            // THE FIRST EDGE — ilk anlamlı kazançta eğitim-payoff satırı (THE FIRST
            // FALL'ın simetriği). lessonLine gain tarafında yalnız firstTriumph'ta dolu.
            if let lesson = spec.lessonLine {
                Text(lesson)
                    .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                    .foregroundStyle(spec.accent.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, normalizeHeight(6))
                    .padding(.horizontal, normalizeWidth(24))
            }
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(y: textOffsetY)
    }

    private var lossContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            headerView
            Text(spec.heroText)
                .font(.system(size: normalize(spec.magnitude.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(spec.accent)
                .shadow(color: spec.accent.opacity(0.5), radius: effectiveGlow)

            if let sub = spec.subtitle {
                Text(sub)
                    .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                    .foregroundStyle((spec.altAccent ?? spec.accent).opacity(0.75))   // X364: alt satır kendi rengi
            }

            // THE HURT — likidasyonda tek DÜRÜST eğitici ders satırı ("trading is
            // risky" ile hizalı; manipülatif kayıp-baskısı DEĞİL). Kaybı LFA
            // eğitimine bağlar: "the dōjō was for this" → duygusal kas-hafızası köprüsü.
            if let lesson = spec.lessonLine {
                Text(lesson)
                    .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.brandRed.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, normalizeHeight(6))
                    .padding(.horizontal, normalizeWidth(24))
            }
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(x: shakeOffset)
    }

    // MARK: - Animation

    private func startAnimation() {
        if spec.registerHeat {
            // Session Ascension Heat — kârlı kapanış cross-surface heat besler.
            SessionHeatTracker.shared.registerWin()
        }
        // İLK anlar RENDER'da yazılır (superseded spec değil) — "THE FIRST FALL/EDGE"
        // yalnız gerçekten gösterildiğinde tüketilir.
        // 20.48 — çapa artık HESABA da yazılır: yerel bayrak AYNEN korunur
        // (tören onu okur, çevrimdışı susmaz), ek olarak sunucudaki monotonik
        // deftere taşınır ki sil/yeniden kur ya da ikinci cihaz aynı "İLK"i
        // İKİNCİ KEZ söylemesin. Kutlamanın DNA'sı (süre/şiddet/ses/renk)
        // DEĞİŞMEDİ; bu satırlar yalnız çapayı taşır.
        if spec.firstHurt {
            UserDefaults.standard.set(true, forKey: "hasSeenFirstLiquidation")
            RekorDefteri.bildir(cihazAnahtari: "hasSeenFirstLiquidation")
        }
        if spec.firstTriumph {
            UserDefaults.standard.set(true, forKey: "hasSeenFirstTriumph")
            RekorDefteri.bildir(cihazAnahtari: "hasSeenFirstTriumph")
        }
        if spec.tone == .gain {
            gainAnimation()
        } else {
            lossAnimation()
        }
        playSound()
    }

    private func gainAnimation() {
        // Flash ayarlardan kapatılabilir + kalite intensity çarpanı ($+5 muaf).
        let flashPeak = (spec.bypassGates || EffectsSettings.flashesOn) ? spec.magnitude.flashPeak * fxIntensity : 0

        // Foundations of Feel — dev an ekranı fiziksel SARSAR (.massive). LFA/genel
        // dahil dünya sarsılır (kullanıcı: "diğer her şey omegatsu arkasında shake
        // olmalı eskisi gibi"). Omegatsu ceremony .traumaShake() DIŞINDA olduğu için
        // (MainTabView) bu shake'ten ETKİLENMEZ → ceremony sabit, dünya sarsılır.
        if spec.magnitude == .massive {
            NotificationCenter.default.post(name: .screenShake, object: TraumaScale.massiveGain)
        }

        // .massive kâr FİNISHER'ı — doktrin çapraz süpürme (tek atış, sonra snap).
        if spec.showFinisher && (spec.bypassGates || EffectsSettings.flashesOn) {
            finisherSweep = -1.0
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) { finisherSweep = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { finisherSweep = -1.0 }
            }
        }

        withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { flashOpacity = flashPeak }
        withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.08))) { flashOpacity = 0 }

        withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.6))) {
            textScale = spec.magnitude.textMaxScale
            textOpacity = 1
        }
        withAnimation(RDLMotion.honest(RDLMotion.tapOut)?.delay(0.15)) {
            textScale = 1.0
        }
        // HEAT BREATH — kapsülün tek-atış nabzı: hero yerine oturduktan hemen sonra
        // (0.22) sıcaklıkla ölçekli tek vuruş, 0.58'de sükûnete döner. flashesOn
        // gate'li (yeni efekt — $+5 bypassGates muafiyetine dahil değil); kapalıysa
        // kapsül bugünkü gibi tamamen statik. repeatForever YOK — iki tek-atış.
        if heatTier >= 1 && EffectsSettings.flashesOn {
            let peak = 1.0 + 0.04 * CGFloat(heatTier)   // ×3:1.04  ×5:1.08  ×8:1.12
            withAnimation(RDLMotion.honest(.spring(response: 0.28, dampingFraction: 0.55).delay(0.22))) {
                bandPulse = peak
            }
            withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.58), travel: false)) {
                bandPulse = 1.0
            }
        }
        // Denetim fix (HIGH, build 206) — fade delay'i spec.duration'a bağlı:
        // THE FIRST EDGE'in 2.6s dwell'i hardcoded 0.8 yüzünden ölüydü (metin
        // 0.8'de sönüyordu). Formül default 1.4s'te BİREBİR eski davranış (0.8).
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.4).delay(max(0.8, spec.duration - 0.6)), travel: false)) {
            textOpacity = 0
            textOffsetY = -30
        }
    }

    private func lossAnimation() {
        let flashPeak: Double = (spec.bypassGates || EffectsSettings.flashesOn) ? (spec.dramatic ? 0.55 : 0.35) * fxIntensity : 0
        let shakeAmp: CGFloat = spec.dramatic ? 12 : 6

        // THE HURT — likidasyonda DÜNYA bir kez çöker (risk-ölçekli hurtShake;
        // TraumaShake reuse, screenShakeOn+reduceMotion gate'li, tek-atış). Kazanç
        // odayı sarsıyorsa (gainAnimation 0.6) disiplinsiz blowup da sarsmalı —
        // LFA→CryptoMarket duygusal kas-hafızası köprüsü. Disiplinli kayıp (0) sarsmaz.
        if spec.hurtShake > 0 {
            NotificationCenter.default.post(name: .screenShake, object: spec.hurtShake)
        }

        withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { flashOpacity = flashPeak }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.08)) { flashOpacity = 0 }

        withAnimation(RDLMotion.honest(RDLMotion.tapOut)) {
            textScale = 1.0
            textOpacity = 1
        }

        let shakes: [CGFloat] = [
            shakeAmp, -shakeAmp, shakeAmp * 0.66, -shakeAmp * 0.66,
            shakeAmp * 0.33, -shakeAmp * 0.33, 0,
        ]
        for (i, offset) in shakes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.04) {
                withAnimation(RDLMotion.honest(.linear(duration: 0.04))) { shakeOffset = offset }
            }
        }

        // Denetim fix — THE FIRST FALL'un 2.6s dwell'i de aynı sınıftaydı; formül
        // default'larda birebir eski (loss 0.7 / dramatic 1.3), firstHurt'ta 2.0.
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.3).delay(max(spec.dramatic ? 1.3 : 0.7, spec.duration - 0.6)), travel: false)) {
            textOpacity = 0
        }
    }

    private func playSound() {
        switch spec.sound {
        case .silent:
            break
        case .confirm:
            SFXManager.shared.haptic(.light)
        case .reward:
            SFXManager.shared.playEnhanced(.success, haptic: .successPop)
        case .pnlGain:
            AmbienceManager.shared.duck(to: 0.08, restoreAfter: 2.5)
            switch spec.magnitude {
            case .subtle:
                SFXManager.shared.playEnhanced(ActionSound.win, haptic: .light)
            case .medium:
                SFXManager.shared.play(.combo, haptic: .medium)
            case .strong:
                SFXManager.shared.play(.success, haptic: .successPop)
            case .massive:
                // Zirvenin sesi kuşanılı hattan gelir; kuşanmamışta `.rare`
                // BİREBİR korunur. Zamanlama/haptik/asyncAfter DEĞİŞMEDİ —
                // yalnız hangi örneğin çalındığı değişti.
                //
                // ⚠ İKİ AYRI SES SİSTEMİ, `??` ile birleşemezler (derleyici
                // yakaladı): `SFX` sistem sesidir (UInt32 · `.rare` = 1394),
                // `ActionSound` dosya tabanlıdır (`sfx_bushido_taiko` …).
                // Bu yüzden fallback bir ternary değil AYRI DAL — ve nöbet
                // iki dalın da durduğunu çiviler.
                if let sting = spec.doctrineSting {
                    SFXManager.shared.playEnhanced(sting, haptic: .heavy)
                } else {
                    SFXManager.shared.play(.rare, haptic: .heavy)
                }
                // İkinci vuruş: kuşanılıda doktrinin İMZASI, değilse bugünkü
                // jenerik pop. İkisi birden çalınmaz — imza kendi ikinci
                // vuruşunu taşır ve üst üste binerse tören bulanır.
                if let worn = spec.doctrineIdentity {
                    worn.playSignatureHaptic()
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        SFXManager.shared.haptic(.successPop)
                    }
                }
            }
        case .pnlLoss:
            if spec.dramatic {
                SFXManager.shared.play(.rare, haptic: .heavy)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                    SFXManager.shared.haptic(.heavy)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    SFXManager.shared.haptic(.warning)
                }
            } else {
                SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)
            }
        }
    }
}
