//
//  EnvanterHaritasi.swift
//  CryptoHighway
//
//  ENVANTER HARİTASI — sunucu sözleşmesinin iOS AYNASI (F21.6 · 2026-09-10)
//
//  ═══ İLKE ════════════════════════════════════════════════════════════════
//  Her eşya kendi KANALINI kendi künyesinde yazar. Böylece envanter bir depo
//  olmaktan çıkıp oynanmamış alt sistemlerin haritasına döner: sahip
//  OLUNMAYAN kalem gizlenmez, görünür durur ve ŞARTINI söyler.
//
//  MANTRA (doktrin damgası, EN kanonik — çevrilmez):
//      EVERY PIECE NAMES ITS ROAD.
//      THE ROAD IS NAMED. THE WALK IS YOURS.
//
//  LORE: Haritada kilit yoktur. Kilit "kapalı" der; harita "buradan geçilir"
//  der. Elde olmayan parça bir eksiklik değil bir YÖNDÜR — ve yönü söylemek,
//  onu saklamaktan dürüsttür. Zorluk bir bedel değil bir mülkiyet kanıtıdır.
//
//  ═══ 🔴 LİSTE ELLE YAZILMAZ — SUNUCU TÜRETİR, TELEFON YANKILAR ═══════════
//  Bu dosya HİÇBİR kanal listesi kurmaz. Kanallar sunucuda canlı
//  config'lerden türetilir ve `GET /users/:id/items/harita` ile gelir:
//    · LFA havuzu      → `lfa.drop.ts` (`resolveBasicDrop`/`resolveTieredDrop`)
//    · sıralama dilimi → `lfa-leaderboard-reward.worker.ts` (`grantRewardItem`)
//    · Terminal kervanı→ `vendor-liquidity.config.ts` (`GOLD_PRICES` anahtarları)
//    · abonelik teslimi→ `tier-grant.config.ts` (`TIER_GRANTS` gövdesi)
//    · nakit SKU       → canlı `CaravanItem` penceresi (ölüm saati TAŞINMAZ)
//  Yeni bir kalem eklendiğinde harita SESSİZCE AYRIŞAMAZ: iOS'ta düzeltilecek
//  bir liste yoktur. Tek istemci sorumluluğu iki birliği aynada tutmaktır
//  (`HaritaKanalId` · `HaritaYuzeyi`) ve nöbet `envanter_haritasi_guard.py`
//  Y3 o aynayı sunucunun TS metninden okuyup eşitler.
//
//  ═══ KARANLIK KANALLAR — KARTA YAZILMAZ ══════════════════════════════════
//  `QUEST_REWARD` · `SEASON_TIER` · `EVENT_TRACK` bugün bayrak arkasında
//  (`PHASE_FLAG_SEED` hepsini `false` doğuruyor). Sunucu onları SATIRA
//  KOYMAZ; bu enum'da yine de dururlar ki bayrak açıldığı gün istemci
//  öğrenmek zorunda kalmasın. `EARLY_ARRIVAL` kapanmış kohorttur — karta
//  ASLA çıkmaz; kapanmış bir kapı bir yol değildir.
//
//  ═══ KAZANIM EĞRİSİ — ÖLÇÜLDÜ, UYDURULMADI ═══════════════════════════════
//  Haritanın kendisi 0. günden ücretsizdir ve öyle KALIR; kazanılan şey ekran
//  değil HÜCREdir. İlk dolu hücre (ilk brandGold kanıt rozeti) ≈ 62. Omegatsu:
//  zar Omegatsu BAŞINA bir kez atılır, `BASE_DROP_RATES` yüzde PUANIDIR
//  (Σ = %1,111 · combo 0), medyan = ln 0,5 / ln(1 − 0,01111) ≈ 62. Combo
//  1.000'de 56 · 10.000'de 31 · 100.000'de ≈ 5. Sıralama dilimi ilk gün açılır
//  ama yalnız ilk 100 için; yeni oyuncunun gerçekçi ilk kanalı düşüştür.
//  ⚠ `lfa.config.ts` `Basic: 1.00 // 100%` — yorum YALAN, kod %1 okuyor.
//    LFA DONUK: dosyaya dokunulmadı, kusur rapora yazıldı.
//
//  ═══ REFERANSTAN ALINMAYANLAR ═════════════════════════════════════════════
//  ① 'Shop' satırı kazanım satırlarıyla AYNI listede AYNI dille duruyordu.
//     Alınmadı: ödeme kanalı listenin SONUNDA ve NÖTR durur, kazanım kanalı
//     brandGold — "KAZANILAN ve SATIN ALINAN asla aynı görsel dili paylaşmaz".
//     Sıra sunucunundur; istemci YENİDEN SIRALAMAZ.
//  ② 20+ kırmızı "!" rozeti (ref. 17). Alınmadı: bekleyen-iş rozeti bir bilgi
//     değil bir DÜRTÜDÜR. Bu haritada kırmızı nokta yoktur.
//  ③ Kanalın yanına oran/kademe iddiası. Alınmadı: `resolveTieredDrop` her
//     item'ı her kademede düşürebilir; "Ancient'ten gelir" cümlesi bugün
//     yanlış olur. Kart yalnız KANAL söyler.
//  ④ Kilit ikonu. Alınmadı: kilit "kapalı"yı söyler; biz ŞART söyleriz.
//  Özel isim · ikonografi · hamle adı taşınmadı.
//
//  ═══ HAREKET — ÖLÇÜMÜN HÜKMÜ ══════════════════════════════════════════════
//  Bu hattın hiçbir dosyasında yeni hareket YOKTUR. Sebep bir tercih değil
//  bir ölçüm: `karne/perf-taban-2026-08-22/OLCUM.md` (build 360) min fps 107 ·
//  hitch ORT 14,5 ms/s — kapı 110 / 5 ms/s, İKİ YARISI KIRMIZI. Kırmızı tabana
//  ölçülmemiş maliyet eklenmez. Ayrıntı ve park kaydı `HaritaKarti.swift`
//  başlığında (PARK-OLCUM).
//
//  ⇩ MAKİNE OKUR — `envanter_haritasi_guard.py` Y1 bu satırları ayrıştırır,
//    yolu SUNUCU deposunda açar ve `::` sonrası sembolü YORUMSUZ gövdede arar.
//    Yani aşağısı bir açıklama değil bir İDDİADIR; yalan söylerse kırmızı
//    yanar ([[feedback_yorum_kodu_taklit_eder]]).
//
//  HARITA-CAPA: src/features/user/item/user.item.route.ts :: router.get('/harita'
//  HARITA-CAPA: src/features/user/item/envanter-haritasi.controller.ts :: getEnvanterHaritasiHandler
//  HARITA-CAPA: src/features/user/item/envanter-haritasi.controller.ts :: bosDurumMetni
//  HARITA-CAPA: src/features/user/item/kanal-haritasi.ts :: export interface KanalSatiri
//  HARITA-CAPA: src/features/user/item/envanter-haritasi.kurulum.ts :: export interface HaritaKarti
//  HARITA-CAPA: src/features/user/item/kanal-haritasi.ts :: import { GOLD_PRICES } from '../../marketplace/vendor/vendor-liquidity.config'
//  HARITA-CAPA: src/features/user/item/kanal-haritasi.ts :: import { TIER_GRANTS } from '../../subscription/grant/tier-grant.config'
//
import Foundation
import SwiftUI

// MARK: - Kanal kimliği

/// Sunucunun `KanalId` birliği — ham değerler `kanal-haritasi.ts`ten BİREBİR.
/// Burada YENİ kanal icat edilmez: bir kanal ancak sunucuda canlı bir yazıcıyla
/// doğar ve nöbet (Y3) iki kümeyi eşitler.
enum HaritaKanalId: String, CaseIterable {
    case lfaDrop         = "LFA_DROP"
    case rankSlice       = "RANK_SLICE"
    case earlyArrival    = "EARLY_ARRIVAL"
    case questReward     = "QUEST_REWARD"
    case seasonTier      = "SEASON_TIER"
    case eventTrack      = "EVENT_TRACK"
    case terminalCaravan = "TERMINAL_CARAVAN"
    case subDelivery     = "SUB_DELIVERY"
    case cashSku         = "CASH_SKU"
}

// MARK: - Varış yüzeyi

/// Sunucunun `VarisYuzeyi` birliği — kanal satırına dokununca gidilen yer.
/// Sunucu YÜZEYİ söyler, ROTAYI iOS eşler; eşleme TEK YERDE (`yurut`).
enum HaritaYuzeyi: String, CaseIterable {
    case lfa          = "LFA"
    case leaderboard  = "LEADERBOARD"
    case terminal     = "TERMINAL"
    case subscription = "SUBSCRIPTION"
    case store        = "STORE"
    case quests       = "QUESTS"
    case season       = "SEASON"
    case events       = "EVENTS"
    case yok          = "YOK"

    /// Bilinmeyen yüzey `.yok`a düşer — FAIL-CLOSED: tanımadığımız bir yere
    /// düğme konmaz. Satır yine çizilir (metin sunucudan), yalnız dokunulmaz.
    static func coz(_ ham: String) -> HaritaYuzeyi {
        HaritaYuzeyi(rawValue: ham) ?? .yok
    }

    var acikMi: Bool { self != .yok }

    /// VoiceOver ipucu anahtarı — HER yüzeyin bir ipucu satırı vardır (Y8:
    /// nöbet her ham değer için iki tabloda anahtar arar).
    var ipucuKey: String { "harita.a11y.opens.\(rawValue)" }

    /// ROTA HARİTASI — TEK YER. Kart ve bölüm hangi rotanın hangi yüzeye ait
    /// olduğunu BİLMEZ; yalnız yüzeyi yürütür. `.yok` dalı `break`tir:
    /// kapı kazara çağrılsa bile hiçbir yere gitmez.
    ///
    /// `.store` = `CASH_SKU`: nakit vitrini `CaravanItem`dir ve iOS'ta
    /// `TerminalCaravanView` içinde yaşar (ölçüldü: `CaravanViewModel` tek
    /// yüzeyde kurulur). Satın alma sekmesi DEĞİL — o sekme abonelik/Gold/paket
    /// satar, kervan kalemini değil.
    @MainActor
    func yurut(_ router: MainFlowRouter) {
        switch self {
        case .lfa:          router.pushLFA()
        case .leaderboard:  router.pushLeaderBoard(context: .lfa)
        case .terminal:     router.pushTerminalCaravan()
        case .subscription: router.pushPurchase(tab: .subscriptions)
        case .store:        router.pushTerminalCaravan()
        case .quests:       router.pushDailyChallenge()
        case .season:       router.pushHighwayPass()
        case .events:       router.pushLiveEvents()
        case .yok:          break
        }
    }
}

// MARK: - Renk rolü

/// Sunucunun `RenkRolu` birliği. `brandGold` = kazanım yolu (kanıt),
/// `notr` = ödeme yolu. Renk kararı SUNUCUDA `kazanimYolu`ndan TÜRETİLİR;
/// istemci ikinci kez karar VERMEZ — yalnız token'a çevirir.
enum HaritaRenkRolu: String, CaseIterable {
    case brandGold
    case notr

    /// Bilinmeyen rol ALTIN OLAMAZ — kanıt dili fail-closed'dur. Tanımadığımız
    /// bir rolü altına boyamak, satın alınana kanıt giydirme riskidir.
    static func coz(_ ham: String) -> HaritaRenkRolu {
        HaritaRenkRolu(rawValue: ham) ?? .notr
    }
}

// MARK: - Boş durum

/// Sunucunun `BosDurum` birliği (`envanter-haritasi.kurulum.ts`). Cümlenin
/// kendisi de sunucudan gelir (`bosDurumMetni`, `Accept-Language` ile
/// çözülür) — istemci boş hâle KENDİ cümlesini uydurmaz.
enum HaritaBosDurum: String, CaseIterable {
    case yok         = "YOK"
    case yolsuz      = "YOLSUZ"
    case yalnizOdeme = "YALNIZ_ODEME"
    case kokensiz    = "KOKENSIZ"

    static func coz(_ ham: String) -> HaritaBosDurum {
        HaritaBosDurum(rawValue: ham) ?? .yok
    }
}

/// Sunucunun çözdüğü boş/eksik hâl cümlesi — olduğu gibi yankılanır.
struct HaritaBosMetin: Decodable, Equatable {
    let ad: String
    let satir: String
}

// MARK: - Kanal satırı (sunucu `KanalSatiri`)

/// Bir kartın tek kanal satırı. Ham `id`/`yuzey`/`renkRolu` DİZE olarak
/// çözülür: yarın doğan bir kanal, eski sürümde satırı DÜŞÜRMEZ — metin
/// sunucudan gelir; yalnız kapı fail-closed kapanır ve renk nötre düşer.
struct HaritaKanali: Decodable, Identifiable, Equatable {
    let id: String
    let ad: String
    let satir: String
    let adTr: String
    let satirTr: String
    let renkRolu: String
    let yuzey: String

    var kanal: HaritaKanalId? { HaritaKanalId(rawValue: id) }
    var rol: HaritaRenkRolu { HaritaRenkRolu.coz(renkRolu) }
    var varis: HaritaYuzeyi { HaritaYuzeyi.coz(yuzey) }
}

// MARK: - Kart (sunucu `HaritaKarti`)

/// Katalogun bir kalemi — sahip olunan da olunmayan da. Alanlar sunucu
/// arayüzünün ALT KÜMESİDİR (nöbet Y3 bunu TS metninden doğrular).
struct HaritaKarti: Decodable, Identifiable, Equatable {
    let itemId: String
    let itemCode: String
    let name: String
    let imageUrl: String
    let sahip: Bool
    let adet: Int
    let acquisition: String?
    let sourceLabel: String?
    let kanitRozeti: Bool
    let kanallar: [HaritaKanali]
    let bosDurum: String
    let bosDurumMetni: HaritaBosMetin?

    var id: String { itemId }
    var bos: HaritaBosDurum { HaritaBosDurum.coz(bosDurum) }
}

/// `GET /users/:id/items/harita` gövdesi.
struct EnvanterHaritasiYaniti: Decodable {
    struct Meta: Decodable {
        let toplam: Int
        let sahipOlunan: Int
    }

    let data: [HaritaKarti]
    let meta: Meta
}
