//
//  TrueMind.swift
//  CryptoHighway
//
//  TRUE MIND (TME) — model + TEK GEÇİT formatter.
//  Tasarım kaynağı: Doctrine/TME_STREAK_DESIGN_V3.md (1225 satır, R1-R6 hakem turu).
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 TABAN 1 — VE BU BİR BİÇİM TERCİHİ DEĞİL, DOKTRİNİN KENDİSİ
//
// Belge §7'nin kesin ayrımı: **duruş sayıları 1'de tabanlanır; bugünün ham
// sayımı gerçeği söyler.** İkisi karıştırılamaz:
//
//   DURUŞ (floor1 zorunlu)   mindScore · streakDays · league · willDays
//     → 0 asla gösterilmez. "Momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir."
//     → `willDays` ayrıca MONOTONdur: asla azalmaz ("istemek sıfırlanamaz").
//
//   SAYIM (ham değer)        movements · crest · debt · extras · sittings
//     → Gerçeği söyler, yalan söyleyemez. AMA 0'da SATIR HİÇ RENDER EDİLMEZ (F8)
//       — yani 0 glifi yine doğmaz, çünkü satırın kendisi çizilmez.
//
// ⚠ TEK LİNT EDİLEBİLİR NOKTA: TRUE MIND yüzeylerinde basılan her duruş sayısı
// `TrueMind.floor1(_:)`ten geçer. Ham yazım YASAK. Bu kural bir üslup değil bir
// KAPI: `max(1, x)` çağrısını yüzeye dağıtmak, bir gün birinin unutmasıyla
// ekranda "0" belirmesi demektir — ve belge bunu "vazgeçmek" diye tanımlıyor.
//
// Boş durum YOKTUR: yeni oyuncu ilk saniyede `WANTING · 1`'dir. "Başlamadın"
// dili, boş-ekran illüstrasyonu, `—` glifi YASAK.
// ─────────────────────────────────────────────────────────────────────────────

import Foundation

// MARK: - Sunucu şekli (GET /tme/home)

struct TmeState: Decodable {
    let streakDays: Int
    let willDays: Int
    let sessionTarget: Int
    let extraTarget: Int
    let crestRun: Int
    let crestLifetime: Int
    let mindScore: Int
    let peakLeague: Int
}

struct TmeToday: Decodable {
    let movements: Int
    let planVolume: Int
    let remaining: Int
    let sittingsReached: Int
    let sittingsQualified: Int
    let sessionsToday: Int
    let gathered: Bool
    let extras: Int
    let extraTarget: Int
    let planMet: Bool
}

struct TmeLeague: Decodable {
    let index: Int
    let name: String
    let floor: Int
    let ceil: Int?
    let minDays: Int
    let slipping: Bool
    let holdNeeded: Int
}

struct TmeDebt: Decodable {
    let amount: Int
    /// `CLEAR` · `PRESSED` · `THRESHOLD` — sunucu üretir, istemci YENİDEN HESAPLAMAZ.
    let tier: String
    let daysToClearAtPace: Int?
}

struct TmeForecast: Decodable {
    /// ⚠ Swift tarafında `horizonDays`, tel üzerinde `days`.
    ///
    /// Ad `decode_sozlesme_guard` tarafından yakalandı ve nöbet HAKLI bir
    /// belirsizliğe işaret etti: depoda `days` adı BAŞKA bir serviste
    /// (`consumption.service.ts`) gerçek bir bölmeyle üretiliyor
    /// (`(now - createdAt) / 86400000` → kesirli). Ada göre eşleme iki farklı
    /// alanı ayırt edemez.
    ///
    /// Burada değer bir DÖNGÜ SINIRIDIR (`for i < days`, sabit 7) — yani
    /// tamsayı DOĞRU. Ama nöbete muafiyet yazmak yerine adı ayırdım: muafiyet
    /// "kimsenin vermediği bir aftır" ([[feedback_muhur_kapsami_tiptir]]) ve
    /// bir sonraki `days` alanını da sessizce kapsardı. Ad ayrımı ise hem
    /// nöbeti doğru tutar hem alanın NE OLDUĞUNU söyler.
    let horizonDays: Int
    let score: Int
    let league: Int
    let delta: Int

    private enum CodingKeys: String, CodingKey {
        case horizonDays = "days"
        case score, league, delta
    }
}

/// 🥇 THE STANDING — *"You could not lift it. You did not let go."*
///
/// 🔴 BU BÖLÜM SUNUCUDA VARDI, İSTEMCİDE HİÇ YOKTU (2026-08-31'de ölçüldü).
/// `openStandAttempt` · `resolveAttempt` · `creditStandProof` yazılmış ve
/// pazara bağlı (`market.deployment.service:437`); `GET /tme/home` `stand`
/// gövdesini gönderiyor. Ama iOS `TmeHome`'unda alan YOKTU ⇒ V5'in amiral
/// özelliği oyuncuya **hiç ulaşmıyordu** — `namingLine` ile birebir aynı
/// sessiz kayıp sınıfı.
///
/// ✅ **VE O BORÇ AYNI GÜN KAPANDI (2026-08-31):** faz arkı artık var —
/// `phaseOf` sunucuya indi, `TmeArc` bu dosyada, yay törende çiziliyor.
/// Duruş şeridi KAÇ KEZ durduğunu, ark NASIL gittiğini söyler; ikisi ayrı
/// eksendir ve tören ikisini birden basar.
struct TmeStand: Decodable {
    /// ⚠ §7: **rakam olarak HİÇ BASILMAZ** — daima yay/pip ŞEKLİ.
    let run: Int
    /// Ömür boyu duruş kanıtı. `0` iken bölümün KENDİSİ çizilmez (§6.6/§7).
    let lifetime: Int
    let peak: Int
    let proofsToday: Int
    let capToday: Int
    /// Zincir penceresi hâlâ açık mı — "aynı yerde tekrar dene" hâli.
    let chainOpen: Bool
}

/// 🥇 MAKRO ARK — oturuşun ŞEKLİ (V5 §6b). **Deftere girmez, yalnız HİS.**
///
/// `phase` günün gördüğü en yüksek faz (1..5):
/// `1 STABLE · 2 ACCELERATING · 3 İLK DURUŞ · 4 BURST · 5 MONO LOOP`
///
/// ⚠ `notchCount` **sunucudan gelir, istemci TÜRETMEZ.** `standLifetime == 0`
/// iken 4'tür ve İLK DURUŞ çentiği hiç render edilmez — boş bir yuva değil,
/// **YOK**. Kazanılmamış bir basamağı karanlık göstermek onu erişilebilir
/// sanmaya yol açar; bu, oyunun "kazanılmamış rozet basılmaz" kanonu.
///
/// ⚠ Ve faz **rakam olarak basılmaz** (§7 · Kural 6 "SAYMA YOK") — yayın
/// dolu çentik sayısı olarak görünür.
struct TmeArc: Decodable {
    let phase: Int
    let notchCount: Int
}

struct TmeHome: Decodable {
    let available: Bool
    let serverNow: String?
    let dayKey: String?
    let dayClosesAt: String?
    let state: TmeState
    let today: TmeToday
    let league: TmeLeague
    let debt: TmeDebt
    let forecast: TmeForecast
    /// 🥇 THE STANDING — bkz. `TmeStand`. `lifetime == 0` iken bölüm çizilmez.
    let stand: TmeStand
    /// 🥇 MAKRO ARK — bkz. `TmeArc`. Oturuşun şekli; puana asla dokunmaz.
    let arc: TmeArc
    /// Yüzeyde TAM BİR TANE. Sunucu üretir; istemci seçmez, sıralamaz, çevirmez.
    let askLine: String
    /// Sorunun TÜRÜ — `slipping` · `debt` · `plan` · `shape` · `stand` · `extra`
    /// (sunucu `TmeAskLineKind`). 🔴 BU ALAN 2026-08-31'DEN BERİ "BİLİNEN BORÇ"TU
    /// (`tests/ops/istemci-sozlesmesi.test.ts` `BILINEN_BORC`): sunucu gönderiyor,
    /// istemci yok sayıyordu ve sözleşme kapısı ona af tanıyordu — af, bir sonraki
    /// yeni alanı da sessizce kapsardı. Borç kapandı (19.8, 2026-09-10); kapı artık
    /// SIFIR afla ölçer. Ton `askLine`ın kendisinde pişmiş gelir; tür bugün
    /// karar vermez, YALNIZ okunur — okunmayan alan, sözleşmenin dışında kalır.
    let askKind: String
    /// Sorunun KANITI — `presenceDays` · `vigilDays` · `seasonTier`. V5 §7
    /// ("SAYMA YOK") gereği rakam olarak BASILMAZ; sözleşme için okunur.
    let evidence: TmeEvidence
    /// 🥇 ADLANDIRMA — deneyimden SONRA isimlendirir (V5 §1042: "günde en fazla 1,
    /// asla önceden gösterilmez, motivasyon dili YASAK, yalnız soru/sayı/gerçek").
    ///
    /// 🔴 BU ALAN SUNUCUDA VARDI, İSTEMCİDE YOKTU (2026-08-31'de ölçüldü).
    /// `JSONDecoder` bilinmeyen anahtarı SESSİZCE yok sayar ⇒ sunucu satırı
    /// gönderiyor, ekranda hiçbir şey görünmüyordu. T10'un ikinci yarısı
    /// ("zorluk, tuttuğun şeyi SENİN kılan bekçidir") bu yüzden oyuncuya HİÇ
    /// ULAŞMIYORDU — bir string üretmek onu yaşatmak değildir
    /// ([[feedback_icerik_kazanimla_gelir]]: kanalı olmayan içerik ölüdür).
    ///
    /// ⚠ Opsiyonel: sunucu `null` döndürebilir (adlandıracak bir şey yoksa) ve
    /// eski istemciler alanı hiç görmemişti — `String?` ikisini de tolere eder.
    let namingLine: String?
    let seals: [String]
    /// ATTACK'in varış noktası — sunucu verir (§8).
    /// ⚠ Bugün her zaman `terminal`, çünkü TME hareketi TİCARETTİR
    /// (`tickTme` yalnız TRADE_COMPLETE ve POSITION_CLOSE'dan çağrılıyor).
    /// İstemci bunu YENİDEN KARAR VERMEZ; gelen değeri uygular.
    let ctaRoute: String?
    let ctaLabel: String?
}

/// 19.8 · sorunun kanıtı (sunucu `evidence`). Basılmaz (V5 §7); okunur.
struct TmeEvidence: Decodable {
    let presenceDays: Int
    let vigilDays: Int
    let seasonTier: Int
}

struct TmeHomeResponse: Decodable {
    let data: TmeHome
}

// MARK: - TEK GEÇİT

enum TrueMind {

    /// 🔴 DURUŞ sayılarının TEK yazım yolu. Ham `"\(mindScore)"` yasak.
    ///
    /// Belge §7: *"0 vazgeçmektir."* Bir duruş sayısı 0'a düşse bile ekranda
    /// 1'dir — çünkü ölçtüğü şey momentum değil, **istemenin kendisi**.
    static func floor1(_ value: Int) -> String {
        String(max(1, value))
    }

    /// SAYIM satırı çizilmeli mi — 0'da satırın KENDİSİ render edilmez (F8).
    ///
    /// Bu, `floor1`in tersidir ve karıştırılırsa doktrin bozulur: sayım yalan
    /// söyleyemez, o yüzden 1'e yuvarlanmaz; ama 0 glifi de basılmaz, o yüzden
    /// satır gizlenir. İki farklı kural, iki farklı fonksiyon.
    /// VoiceOver — HERO TEK CÜMLE (anayasa 'hero tek cümle' kuralı, 2026-09-10).
    /// Beş olgu, aynı sırayla: lig (+kayıyor) · zihin puanı · kalan ya da
    /// "gün açık" · borç ya da "borç yok" · günün kapanış saati (oyuncunun
    /// saat diliminde — `DayClock.localResetClock`, streak hub ile aynı kaynak).
    /// Lig adı KANONİKtir, çevrilmez; sayılar `showsCount` sözleşmesine uyar
    /// (0 iken sayı okunmaz, kelime okunur — ZERO LAW sese de uygulanır).
    static func voiceLine(_ h: TmeHome) -> String {
        var lig = AppLocale.t("tme.voice.league", h.league.name)
        if h.league.slipping { lig += ", " + AppLocale.t("tme.voice.slipping") }
        let puan = AppLocale.t("tme.voice.score", h.state.mindScore)
        let kalan = showsCount(h.today.remaining)
            ? AppLocale.t("tme.voice.toGo", h.today.remaining)
            : AppLocale.t("tme.voice.dayOpen")
        let borc = showsCount(h.debt.amount)
            ? AppLocale.t("tme.voice.debt", h.debt.amount)
            : AppLocale.t("tme.voice.noDebt")
        let kapanis = AppLocale.t("tme.voice.closes", DayClock.localResetClock())
        return [lig, puan, kalan, borc, kapanis].joined(separator: ". ") + "."
    }

    static func showsCount(_ value: Int) -> Bool {
        value > 0
    }

    // ⚠ `remainingLine` KALDIRILDI ve sebebi kayda değer: `NSLocalizedString`
    // bu depoda YASAK ÇAĞRI (strings_doctor C7, bloklayıcı) — çünkü `Bundle.main`
    // tablosunu süreç ömründe önbelleğe alır ve oyuncu dili değiştirdiğinde
    // uygulama yeniden açılana kadar BAYAT kalır (F3.3'ün ölçülmüş dersi).
    // Metin artık kartta `Text("anahtar")` ile basılıyor; sayı ayrı `Text`.

    /// Oturuş pip'leri — BAŞINDAN İTİBAREN görünür (H1 kapısı sürpriz olmasın).
    /// `○ ○` → `● ○` → `● ●`
    static func sittingPips(reached: Int, target: Int) -> String {
        guard target > 0 else { return "" }
        let dolu = min(max(0, reached), target)
        return String(repeating: "● ", count: dolu)
            .appending(String(repeating: "○ ", count: target - dolu))
            .trimmingCharacters(in: .whitespaces)
    }

    /// 🥇 MAKRO ARK ŞERİDİ — oturuşun şekli, V5 §6b.6'nın çentik grameriyle.
    ///
    /// `▁ ▂ ▄ █ ▓` — yükselen bir yay. Dolu çentikler yaşanmış fazlar,
    /// boş olanlar `·` ile durur.
    ///
    /// 🔴 İKİ KURAL, İKİSİ DE ŞEKLİN İÇİNDE:
    /// **①** `notchCount` **SUNUCUDAN GELİR** — istemci `standLifetime`den
    ///    yeniden türetmez. İki katmanda iki eşik bir gün sessizce ayrışır
    ///    (bu deponun en pahalı kusur ailesi).
    /// **②** `notchCount == 4` iken İLK DURUŞ çentiği (`▄`) **hiç doğmaz** —
    ///    boş bir yuva değil, YOK. Kazanılmamış bir basamağı karanlık
    ///    göstermek onu erişilebilir sanmaya yol açar.
    ///
    /// ⚠ **Hiçbir zaman boş değildir:** en kötü hâl tek dolu çentiktir
    /// (STABLE); asla `0`, asla `—` (§7 ZeroLaw).
    static func standArc(phase: Int, notchCount: Int) -> String {
        let besli = ["▁", "▂", "▄", "█", "▓"]
        // 4 çentikli yay İLK DURUŞu (index 2) ATLAR — silmez, hiç doğurmaz.
        let glifler = notchCount >= 5 ? besli : [besli[0], besli[1], besli[3], besli[4]]

        // Faz index'i (1..5) → bu yaydaki DOLU çentik sayısı. 4 çentikli yayda
        // faz 3 (İLK DURUŞ) erişilemez olduğu için 4 ve 5 bir basamak iner.
        //
        // ⚠ VE FAZ 3 BU YAYDA BİR TUTARSIZLIKTIR (sunucuda `standPhase >= 3`
        // ancak `creditStandProof`tan gelir ve o `standLifetime`ı ≥1 yapar,
        // yani yay 5 çentiğe çıkar). Yine de savunma yazılı: faz 3 gelirse
        // **2'de durulur** — BURST çentiğini yakmak, YAŞANMAMIŞ bir fazı
        // yaşanmış göstermek olurdu. Belirsizlikte daima ALT basamak.
        let dolu: Int
        if notchCount >= 5 {
            dolu = min(max(1, phase), 5)
        } else if phase >= 4 {
            dolu = min(phase - 1, 4)
        } else {
            dolu = min(max(1, phase), 2)
        }

        return glifler.enumerated()
            .map { i, g in i < dolu ? g : "·" }
            .joined(separator: " ")
    }

    /// Borç kademesinin RDL rengi — sunucunun `tier` dizesinden, istemci
    /// eşiği YENİDEN HESAPLAMAZ (iki katmanda iki eşik = sessiz ayrışma).
    static func debtAccent(_ tier: String) -> String {
        switch tier {
        case "THRESHOLD": return "brandRed"
        case "PRESSED":   return "brandAmber"
        default:          return "brandCyan"
        }
    }
}
