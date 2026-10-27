//
//  KanitKozmetikleri.swift
//  CryptoHighway
//
//  🥇 KANIT KOZMETİKLERİ — üç raf, üç besleyici, sıfır fiyat
//  (indeks:21.6 · aday `kanit-kozmetikleri` · 2026-09-10)
//
//  ═══ İLKE — RAF TEK DEĞİL, ÜÇTÜR ════════════════════════════════════════
//  Referansta kozmetik tek bir dolap değil, her biri KENDİ doluluk sayacını
//  ve KENDİ besleyicisini taşıyan bağımsız raflardır. Alınan şey bu
//  MEKANİZMADIR: üç raf, üç ayrı sayaç, üç ayrı kaynak — ve hiçbiri
//  diğerinin sayacını beslemez. Böylece kozmetik, gücü hiç kirletmeden
//  kalıcı bir ilerleme ekseni olur.
//
//  MANTRA (doktrin damgası, EN kanonik):
//      NOTHING HERE HAS A PRICE. EVERYTHING HERE HAS A THRESHOLD.
//
//  ═══ ÜÇ RAF, ÜÇ CANLI YAZAR (2026-09-10 ölçümü, bayrak YOK) ═════════════
//  ┌────────────┬────────────────────┬──────────────────────────────────────┐
//  │ raf        │ okunan alan (iOS)  │ CANLI YAZAR (sunucu)                 │
//  ├────────────┼────────────────────┼──────────────────────────────────────┤
//  │ GILT       │ UserItem.gildedAt  │ src/features/user/item/              │
//  │ GROUND     │ UserItem.mastery-  │   identity-mastery.service.ts        │
//  │            │   Count            │   GILD_THRESHOLD = 25; tick yalnız   │
//  │            │                    │   kimlik parçası TAKILIYKEN, drop     │
//  │            │                    │   teslimi SONRASI (lfa.socket.ts)    │
//  ├────────────┼────────────────────┼──────────────────────────────────────┤
//  │ PERIOD     │ SealedRankEntry.   │ src/features/statistics/             │
//  │ SEAL       │   sealedAt / rank  │   statistics.service.ts              │
//  │            │                    │   getLfaSealedRanks — mühür anı      │
//  │            │                    │   LeaderboardRewardDistribution.     │
//  │            │                    │   processedAt (00:00 UTC worker)     │
//  ├────────────┼────────────────────┼──────────────────────────────────────┤
//  │ FORGE      │ UserItem.level     │ src/features/refinement/             │
//  │ MARK       │                    │   refinement.service.ts              │
//  │            │                    │   STANDARD_MAX=10 · PARAGON_MAX=1010 │
//  │            │                    │   calcBaseChance(level<10) → 100     │
//  └────────────┴────────────────────┴──────────────────────────────────────┘
//
//  ⚠ FORGE RAFININ DÜRÜSTLÜĞÜ: `level` alanını ÜÇ yazar besler — ocak
//    (refinement.service), kademeli düşüş (lfa.drop.ts tier'i önce roll eder)
//    ve tahta ödülü (lfa-leaderboard-reward.worker REWARD_TABLE level). Yani
//    çerçeve "parçanın durduğu basamağı" izler, parçayı oraya kimin
//    taşıdığını değil. Kanıt (altın çip) ise parçanın KAZANIM İZİNDEN gelir
//    (`KazanimIzi.rozetBasar` — sunucu kafesinin aynası). Ocak izi taşır
//    ("THE FORGE KEEPS THE RECORD"), o yüzden Gold'la alınıp dövülen bir
//    parça çerçeveyi AÇAR ama çipi ALAMAZ: raf onu ELDE (held) sayar.
//
//  ═══ HİÇBİRİ SATILMAZ — VE BU BİR TERCİH DEĞİL ═══════════════════════════
//  · Yaldız: `gildedAt` yalnız `masteryCount >= GILD_THRESHOLD` ile yazılır,
//    hiçbir satın alma yolu ona dokunmaz (servis başlığı: "yaldız SATIN
//    ALINAMAZ — yalnız kullanımla kazanılır").
//  · Mühür: sıra `LfaLeaderboard`dan, tarih dağıtım defterinden — "hiçbir
//    SKU tarih basamaz" (statistics.service.ts).
//  · Çerçeve: seviye satılmaz; ve satın alınmış parçanın çerçevesi altın
//    ÇİP ALMAZ (yukarıdaki ELDE kuralı).
//  Üç raf da eşik taşır, fiyat taşımaz. Bu dosyada ve Kanit.strings'te
//  fiyat/satın alma/paket dili SIFIRDIR — nöbet Y4 tarar.
//
//  ═══ EŞİKLER KODDA, METİNDE DEĞİL ═══════════════════════════════════════
//  · 25  → `IdentityAppearanceSlot.ustaEsik` (sunucu GILD_THRESHOLD aynası)
//  · 10 / 1010 / 11010 → `TierConstants` (sunucu STANDARD_MAX/PARAGON_MAX/
//    ANCIENT_MAX aynası; `TierDisplayInfo` başlığı hizayı belgeler)
//  · 3 dönem → `KanitKozmetikleri.donemler` (sunucu KAPANAN_DONEMLER aynası)
//  Bu dosyada bu sayıların LİTERALİ yoktur; metinler `%d` ile alır.
//
//  ═══ 12'LİK TAVAN BİR KAPANMA DEĞİL, BİR PENCEREDİR ═════════════════════
//  Sunucu en çok 12 kapanan dönem döndürür (`MUHUR_SAYISI`). Bu bir
//  GÖRÜNTÜLEME sınırıdır; mühür rafı bu sayıyı hiç BASMAZ ve "son 12, sonra
//  kaybolur" demez — kaçırma korkusu da satılamaz (erteleme kolaylığı
//  satılamaz hükmünün ikizi). Plaka bir kez açılır, kapanmaz.
//
//  ═══ LFA'YA SIFIR TEMAS ═════════════════════════════════════════════════
//  Bu raf combo/drop/tier/sıralama/quantum/pasif OKUMAZ ve YAZMAZ; hiçbir
//  jest kurmaz. Yalnız envanterin ve istatistiğin zaten taşıdığı alanları
//  sayar. Skor çiğ APS'tir ⇒ raf skoru, çarpanı, drop'u DEĞİŞTİREMEZ.
//
//  ═══ REFERANSTAN ALINMAYANLAR ═══════════════════════════════════════════
//  ① Besleyici olarak ÇEKİLİŞ ("Draw") alınmadı — üç kanalın üçü de
//     deterministik: forge seviyesi, dönem kapanışı, kullanım sayacı.
//  ② Kategori adları/ikonografisi (Avatar Frame · Sprite · Aura · Skin ·
//     Scene) alınmadı — eksenlerimiz kendi evrenimizin: dövme izi · dönem ·
//     yaldız.
//  ③ "Bu dükkân her gün 05:16:14'te yenilenir" geri sayımı alınmadı: raf
//     yenilenmez, kaçırılamaz, kapanmaz.
//  ④ Kozmetiği rozet parasıyla fiyatlamak alınmadı: kanıt kozmetiği fiyat
//     değil eşik taşır.
//
//  Nöbet: `tools/numbers/kanit_kozmetikleri_guard.py`
//
import SwiftUI

// MARK: - Üç raf

/// Rafın kimliği. Sıra ANLAMLIDIR ve ÖLÇÜLMÜŞTÜR: en erken açılan en üstte —
/// yaldız 1. gün (günlük hedef 50-100 zincir, eşik 25), mühür 2. gün
/// (00:00 UTC worker), forge rafının günü bu depodan ÖLÇÜLEMEDİ (P1X
/// birikimi sunucuda sabit değil) ⇒ en alta.
enum KanitRafi: String, CaseIterable, Identifiable {
    /// ③ GILT GROUND — kimlik hattı TAKILIYKEN 25 tamamlanmış Omegatsu zinciri.
    case yaldiz
    /// ② PERIOD SEAL — kapanan dönemde tahtada olmak; tarihi sunucu basar.
    case muhur
    /// ① REFORGE MARK — bir parçanın durduğu basamak (Paragon / Ancient / Primal).
    case forge

    var id: String { rawValue }

    /// 🔴 KANAL KANITI — bu rafı dolduran CANLI sunucu dosyası. Nöbet bu
    /// yolu diskte AÇAR ve `kanalSembolu`nu İÇİNDE arar. Bayrak yok, kapı
    /// yok: üçü de koşulsuz çalışıyor (2026-09-10 ölçümü).
    var kanalKaynagi: String {
        switch self {
        case .yaldiz: return "src/features/user/item/identity-mastery.service.ts"
        case .muhur:  return "src/features/statistics/statistics.service.ts"
        case .forge:  return "src/features/refinement/refinement.service.ts"
        }
    }

    /// Kanal dosyasında ARANAN sembol — yazıcının kendisi.
    var kanalSembolu: String {
        switch self {
        case .yaldiz: return "GILD_THRESHOLD"
        case .muhur:  return "getLfaSealedRanks"
        case .forge:  return "calcBaseChance"
        }
    }

    var adKey: String {
        switch self {
        case .yaldiz: return "kanit.shelf.gilt"
        case .muhur:  return "kanit.shelf.seal"
        case .forge:  return "kanit.shelf.forge"
        }
    }

    /// KURAL SATIRI — raf BOŞKEN de yazılıdır. Hedef gizlenmez.
    var kuralKey: String {
        switch self {
        case .yaldiz: return "kanit.rule.gilt"
        case .muhur:  return "kanit.rule.seal"
        case .forge:  return "kanit.rule.forge"
        }
    }

    /// KANAL SATIRI — bu raf NASIL kazanılır, adıyla. Kanalsız raf ölü raftır.
    var kanalKey: String {
        switch self {
        case .yaldiz: return "kanit.channel.gilt"
        case .muhur:  return "kanit.channel.seal"
        case .forge:  return "kanit.channel.forge"
        }
    }

    /// Kilitli karonun ÇIKIŞ KAPISI — kapısız kilit çıkmaz sokaktır.
    var kapiKey: String {
        switch self {
        case .yaldiz: return "kanit.gate.lfa"
        case .muhur:  return "kanit.gate.board"
        case .forge:  return "kanit.gate.forge"
        }
    }

    /// VoiceOver ipucu — kapının nereye açıldığı.
    var kapiIpucuKey: String {
        switch self {
        case .yaldiz: return "kanit.a11y.gate.lfa"
        case .muhur:  return "kanit.a11y.gate.board"
        case .forge:  return "kanit.a11y.gate.forge"
        }
    }

    var glif: String {
        switch self {
        case .yaldiz: return "seal.fill"
        case .muhur:  return "calendar.badge.checkmark"
        case .forge:  return "flame"
        }
    }
}

// MARK: - Karo

/// Karonun ÜÇ hâli. Sıra anlamlıdır: kanıt yukarı doğru sertleşir.
///
/// · `.kilitli`  — şart görünür, kapı açık. Karo SİLİNMEZ.
/// · `.elde`     — çerçeve açık ama parça KAZANILMAMIŞ (yalnız forge rafında
///                 mümkün: satın alınmış/bilinmeyen kökenli parça). Nötr dil,
///                 çip YOK, cümle YOK — satın alınan aşağılanmaz, sessizdir.
/// · `.kazanildi`— kanıt çipi (brandGold). Yalnız burada altın doğar.
enum KaroDurumu: Int, Comparable {
    case kilitli = 0
    case elde = 1
    case kazanildi = 2

    static func < (l: KaroDurumu, r: KaroDurumu) -> Bool { l.rawValue < r.rawValue }
}

/// Rafa dizilen TEK karo. Raf her zaman N karo çizer — kilitli karo da bir
/// karodur; kilit görseliyle ve ŞARTIYLA görünür.
struct KanitKarosu: Identifiable, Equatable {
    enum Govde: Equatable {
        /// Çerçeve: basamağın tier'ı + o basamağa ulaşan temsil parça (varsa).
        case forge(tier: ItemTier, esik: Int, itemCode: String?, imageUrl: String?)
        /// Plaka: dönem tipi + en iyi mühürlü sıra + son mühür tarihi.
        /// `bekliyor` = dönem kapandı ama defter henüz yazmadı (tarih uydurulmaz).
        case muhur(periodType: String, enIyiSira: Int?, sonMuhur: String?, bekliyor: Bool)
        /// Zemin: hat + hattın temsil parçası + en yüksek zincir sayacı.
        case yaldiz(set: IdentitySet, heroCode: String, zincir: Int, sahiplenilen: Int)
    }

    let id: String
    let raf: KanitRafi
    let durum: KaroDurumu
    let govde: Govde
}

/// Tek rafın çıktısı: karolar + sayaç.
struct KanitRafDurumu: Identifiable {
    let raf: KanitRafi
    let karolar: [KanitKarosu]

    var id: String { raf.rawValue }
    /// n — KAZANILMIŞ karo sayısı. ELDE sayılmaz: sayaç kanıt sayar.
    var kazanilan: Int { karolar.filter { $0.durum == .kazanildi }.count }
    /// N — rafın tavanı. Sabit değil, karo sayısından türer.
    var toplam: Int { karolar.count }
    /// ELDE karo sayısı — nötr şeridin konusu.
    var elde: Int { karolar.filter { $0.durum == .elde }.count }
}

// MARK: - Raf kurucu (saf — VM'siz, sınanabilir)

enum KanitKozmetikleri {

    /// ① FORGE — üç çerçeve. Eşikler `TierConstants`ten (sunucu aynası);
    /// burada LİTERAL yoktur.
    static let forgeBasamaklari: [(tier: ItemTier, esik: Int)] = [
        (.paragon,       TierConstants.standardMax),
        (.ancient,       TierConstants.paragonMax),
        (.primalAncient, TierConstants.ancientMax),
    ]

    /// ② MÜHÜR — kapanabilen dönemler, sunucu `KAPANAN_DONEMLER` aynası.
    /// ALL_TIME kapanmaz ⇒ plakası yoktur.
    static let donemler: [String] = ["DAILY", "WEEKLY", "MONTHLY"]

    /// Üç raf, sırayla.
    static func raflar(items: [UserItem], sealed: [SealedRankEntry]?) -> [KanitRafDurumu] {
        KanitRafi.allCases.map { raf in
            switch raf {
            case .yaldiz: return KanitRafDurumu(raf: raf, karolar: yaldizRafi(items))
            case .muhur:  return KanitRafDurumu(raf: raf, karolar: muhurRafi(sealed))
            case .forge:  return KanitRafDurumu(raf: raf, karolar: forgeRafi(items))
            }
        }
    }

    // MARK: ① REFORGE MARK

    /// Çerçeve basamağa ULAŞAN parçayla açılır (`level >= esik`). Bir Primal
    /// parça üç çerçeveyi birden açar — bu bir kusur değil, basamağın
    /// tanımıdır (11010 ≥ 1010 ≥ 10).
    ///
    /// KANIT parçanın kazanım izinden: `rozetBasar` (sunucu `kazanilmisMi`
    /// aynası, tek satır). Bilinmeyen köken (`UNKNOWN`) kanıt DEĞİLDİR.
    static func forgeRafi(_ items: [UserItem]) -> [KanitKarosu] {
        let adaylar = items.filter { $0.quantity > 0 && !$0.consumable }
        return forgeBasamaklari.map { basamak in
            let ulasanlar = adaylar.filter { $0.level >= basamak.esik }
            let kanitli = ulasanlar
                .filter { KazanimIzi.coz($0.acquisition).rozetBasar }
                .max { $0.level < $1.level }
            let herhangi = ulasanlar.max { $0.level < $1.level }
            let durum: KaroDurumu
            if kanitli != nil { durum = .kazanildi }
            else if herhangi != nil { durum = .elde }
            else { durum = .kilitli }
            let temsil = kanitli ?? herhangi
            return KanitKarosu(
                id: "forge-\(basamak.tier.rawValue)",
                raf: .forge,
                durum: durum,
                govde: .forge(tier: basamak.tier,
                              esik: basamak.esik,
                              itemCode: temsil?.itemCode,
                              imageUrl: temsil?.imageUrl)
            )
        }
    }

    // MARK: ② PERIOD SEAL

    /// Plaka, o dönem tipinde en az bir MÜHÜRLÜ satırla açılır
    /// (`isSealed` = `sealedAt != nil`, sunucu defterinin `processedAt`ı).
    /// Kapanmış ama defteri yazılmamış dönem plakayı AÇMAZ; `bekliyor`
    /// işaretlenir ve tarih uydurulmaz.
    ///
    /// `sealed == nil` (henüz okunmadı / okunamadı) ⇒ üç plaka da kilitli.
    /// Yüzey bu iki hâli AYRICA söyler; kurucu sessizce "0" üretmez.
    static func muhurRafi(_ sealed: [SealedRankEntry]?) -> [KanitKarosu] {
        let satirlar = sealed ?? []
        return donemler.map { tip in
            let donemin = satirlar.filter { $0.periodType == tip }
            let muhurlu = donemin.filter(\.isSealed)
            let enIyi = muhurlu.min { $0.rank < $1.rank }
            // Sunucu `periodStart: desc` sıralar ⇒ ilk mühürlü = en yeni.
            let son = muhurlu.first
            let bekliyor = muhurlu.isEmpty && !donemin.isEmpty
            return KanitKarosu(
                id: "muhur-\(tip)",
                raf: .muhur,
                durum: enIyi != nil ? .kazanildi : .kilitli,
                govde: .muhur(periodType: tip,
                              enIyiSira: enIyi?.rank,
                              sonMuhur: son?.formattedSealedAt,
                              bekliyor: bekliyor)
            )
        }
    }

    // MARK: ③ GILT GROUND

    /// Zemin, hattın herhangi bir parçası YALDIZLIYSA açılır
    /// (`UserItem.isGilded` = `gildedAt != nil` — sunucu gerçeği; istemci
    /// eşiği YENİDEN hesaplamaz). İlerleme metni için hattın en yüksek
    /// `masteryCount`u ve `IdentityAppearanceSlot.ustaEsik` (25 aynası).
    ///
    /// ⚠ `IdentityAppearanceSlot.Rutbe.usta` BİLEREK kullanılmadı: o rütbe
    /// hâl için 3/5 sahiplik ister; zemin ise yaldızın kendisidir. İki farklı
    /// kural iki farklı yerde durur — bu bir kopya değil, iki ayrı eşiktir.
    static func yaldizRafi(_ items: [UserItem]) -> [KanitKarosu] {
        IdentitySet.allCases.map { set in
            let hattinkiler = items.filter { $0.quantity > 0 && set.codes.contains($0.itemCode) }
            let yaldizli = hattinkiler.contains(where: \.isGilded)
            let zincir = hattinkiler.compactMap(\.masteryCount).max() ?? 0
            let sahiplenilen = Set(hattinkiler.map(\.itemCode)).count
            let hero = hattinkiler.first(where: \.isGilded)?.itemCode
                ?? hattinkiler.max { ($0.masteryCount ?? 0) < ($1.masteryCount ?? 0) }?.itemCode
                ?? set.codes[0]
            return KanitKarosu(
                id: "yaldiz-\(set.rawValue)",
                raf: .yaldiz,
                durum: yaldizli ? .kazanildi : .kilitli,
                govde: .yaldiz(set: set, heroCode: hero, zincir: zincir, sahiplenilen: sahiplenilen)
            )
        }
    }
}
