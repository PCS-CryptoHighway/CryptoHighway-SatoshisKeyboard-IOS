//
//  TallyCekirdegi.swift
//  CryptoHighway
//
//  THE TALLY — ÇETELENİN SAF ÇEKİRDEĞİ (2026-09-10 · indeks 21.6)
//
//  ═══ İLKE ═════════════════════════════════════════════════════════════════
//  Koleksiyon eylemleri TEK bir kalıcı sayım hattını besler. Hat sekiz
//  düğümlü, GERİ SAYIMSIZ ve son düğüm hep açıktır: bugün ulaşmayan yarın
//  ulaşır. Her düğüm bir kozmetik NİŞAN öder; nişan dolap defterine düşer,
//  para değil.
//
//  ═══ KASA SUNUCUDA — BU DOSYA VURUŞ ÜRETMEZ ═══════════════════════════════
//  Sayım istemciden hesaplanamaz: 22 başarım cihazda hesaplanıyor
//  (Achievement.swift künyesi) ve "bir zamanlar sahip oldu" izi bugünkü
//  satırlardan türetilemez (sunucu `userItem.delete` üç yolda). Çekirdek
//  sunucunun DEFTERİNİ okur (`TallyDefteri`), toplamı yalnız DOĞRULAR ve
//  düğüm tablosunun aynasını taşır. Ham alan okuması YOKTUR — nöbet Y11 bu
//  dosyada zincir/yaldız/kazanım alan adlarını ve cihaz deposunu kırmızı
//  yakar.
//
//  ═══ BİLEREK BAĞIMLILIKSIZ ════════════════════════════════════════════════
//  Yalnız Foundation. Ne SwiftUI, ne ağ, ne LFA. Sebebi üç:
//   1. Saf fonksiyon MUTASYONLA sınanabilir; view içine gömülmüş bir `if`
//      sınanamaz. `tools/toplama-hatti/tally_cekirdek_sinav.swift` bu dosyayı
//      `xcrun swiftc` ile derler ve ÇALIŞTIRIR (nöbet Y3/Y14).
//   2. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; skor çiğ APS'tir ve öyle kalır.
//   3. Kural TEK yerde durur: `toplama-hatti-icerik.json` ile bu tablo
//      nöbet Y14 (AYNA) ile eşitlenir; kasa inince sunucu tablosu da.
//
//  ⚠ HAREKET YOK. Bu dosyada tek bir animasyon satırı bulunmaz.
//  ⚠ TAP ZONE'A SIFIR TEMAS. Çekim ekran-üstü bir düğmedir, jest değil.
//

import Foundation

// MARK: - Aileler

/// Çeteleye yazan dört aile — sunucu `TallyEvent.family` aynası
/// (CHAIN · GILD · RELIC · LINE). Başka aile YOKTUR: para hareketli hiçbir
/// sayaç (Gold · Reforge · toplam adet · bakiye) buraya giremez.
enum TallyAilesi: String, CaseIterable, Codable {
    /// OMEGATSU CHAIN — kullanım (odak). Konu EŞİKTİR, olay değil.
    case chain
    /// GILT PIECE — kullanım (relik takılıyken 25 zincir). Konu itemCode.
    case gild
    /// FIRST EARNED RELIC — sahiplik (EARNED_* ilk satır). Konu itemCode.
    case relic
    /// LINE COMPLETE — set tamamlığı (beşi de EARNED_*). Konu hat anahtarı.
    case line

    /// Sunucu `family` alanındaki büyük harfli ad.
    var sunucuAdi: String { rawValue.buyukHarf(.kod) }
}

/// Ailelerin vuruş tablosu — `toplama-hatti-icerik.json` → `aileler` aynası.
enum TallyTablosu {
    /// OMEGATSU CHAIN basamakları: `longest` zincir eşiği → vuruş. Eşikler
    /// başarım kataloğunun canlı eşikleriyle BİREBİR (nöbet Y3 eşitler).
    static let zincirBasamaklari: [(esik: Int, vurus: Int)] = [
        (1, 10), (10, 20), (100, 40), (500, 60), (1000, 80),
    ]
    static let yaldizVurusu = 30
    static let yaldizHavuzu = 15
    static let relikVurusu = 10
    static let relikHavuzu = 38
    static let hatVurusu = 50
    static let hatHavuzu = 3

    /// Zincir tek başına en fazla buraya çıkar — 6. düğüme ULAŞAMAZ, bilerek.
    static var zincirTavani: Int { zincirBasamaklari.reduce(0) { $0 + $1.vurus } }

    /// Bütün kaynakların kuramsal tavanı. Son düğüm bunun altında olmak
    /// ZORUNDADIR (ulaşılabilirlik yasası, büyük ödül).
    static var tavan: Int {
        zincirTavani
            + yaldizVurusu * yaldizHavuzu
            + relikVurusu * relikHavuzu
            + hatVurusu * hatHavuzu
    }

    /// Ailenin tek vuruş değeri — zincir basamaklıdır, `nil` döner.
    static func vurusHer(_ aile: TallyAilesi) -> Int? {
        switch aile {
        case .chain: return nil
        case .gild:  return yaldizVurusu
        case .relic: return relikVurusu
        case .line:  return hatVurusu
        }
    }
}

// MARK: - Düğümler

/// Hattın bir düğümü: sırası, eşiği ve ödediği nişanın kimliği.
struct TallyDugumu: Identifiable, Equatable {
    let sira: Int
    let esik: Int
    let sigilId: String
    var id: Int { sira }
}

/// Düğümün üç hâli. Sıra anlamlıdır.
/// · `.kilitli`  — eşik görünür, sayı taşır. Düğüm SİLİNMEZ.
/// · `.bekliyor` — ulaşıldı, nişan çekilmedi. Tek meşru rozet budur; kapanmaz.
/// · `.cekildi`  — nişan dolapta. Geri alınmaz.
enum TallyDugumDurumu: Equatable {
    case kilitli
    case bekliyor
    case cekildi
}

enum TallyHatti {
    /// Sekiz düğüm — `toplama-hatti-icerik.json` → `dugumler` aynası.
    static let dugumler: [TallyDugumu] = [
        TallyDugumu(sira: 1, esik: 10, sigilId: "one-stroke"),
        TallyDugumu(sira: 2, esik: 30, sigilId: "the-gate"),
        TallyDugumu(sira: 3, esik: 60, sigilId: "gilt-stroke"),
        TallyDugumu(sira: 4, esik: 100, sigilId: "the-shelf"),
        TallyDugumu(sira: 5, esik: 200, sigilId: "the-count"),
        TallyDugumu(sira: 6, esik: 350, sigilId: "the-patient-hand"),
        TallyDugumu(sira: 7, esik: 600, sigilId: "the-long-wall"),
        TallyDugumu(sira: 8, esik: 1000, sigilId: "full-tally"),
    ]

    static var sayi: Int { dugumler.count }
    /// Hattın tavanı — görünürdür; sayım bunun ötesinde de yazmaya devam eder.
    static var sonEsik: Int { dugumler.last?.esik ?? 0 }

    /// Sıradaki düğüm; hat bitmişse `nil` (tavan cümlesi basılır).
    static func sonraki(vurus: Int) -> TallyDugumu? {
        dugumler.first { $0.esik > vurus }
    }

    /// Kaç düğüme ulaşıldı (çekilmiş ya da bekleyen).
    static func ulasilan(vurus: Int) -> Int {
        dugumler.filter { vurus >= $0.esik }.count
    }

    /// Düğümün hâli. Çekilmiş kayıt sunucu gerçeğidir ve eşikten önce gelir.
    static func durum(_ dugum: TallyDugumu, vurus: Int, cekilenler: Set<Int>) -> TallyDugumDurumu {
        if cekilenler.contains(dugum.sira) { return .cekildi }
        return vurus >= dugum.esik ? .bekliyor : .kilitli
    }

    /// Bekleyen nişanlar — ulaşılmış, çekilmemiş. Süre şartı YOKTUR: bugün
    /// çekilmeyen yarın da bekler.
    static func bekleyenler(vurus: Int, cekilenler: Set<Int>) -> [TallyDugumu] {
        dugumler.filter { durum($0, vurus: vurus, cekilenler: cekilenler) == .bekliyor }
    }

    /// Kilometre taşı — yalnız SON düğüm (büyük ödül). Ötekiler `Spark`
    /// sınıfı kutlama alır.
    static func kilometreTasiMi(_ dugum: TallyDugumu) -> Bool {
        dugum.sira == dugumler.count
    }
}

// MARK: - Nişanlar

/// Nişanın glifi — `toplama-hatti-icerik.json` → `sigiller[].glif` aynası.
/// Adı ve lore'u `Tally.strings`te (`tally.sigil.<id>.name|lore|desc`).
enum TallySigilleri {
    static let glifler: [String: String] = [
        "one-stroke": "line.diagonal",
        "the-gate": "number",
        "gilt-stroke": "sparkle",
        "the-shelf": "books.vertical.fill",
        "the-count": "sum",
        "the-patient-hand": "hand.raised.fill",
        "the-long-wall": "rectangle.split.3x1.fill",
        "full-tally": "checkmark.seal.fill",
    ]

    static func glif(_ id: String) -> String { glifler[id] ?? "circle" }
}

// MARK: - Sunucu defteri (DTO aynası)

/// Bir vuruş satırı — sunucu `TallyEvent` aynası.
struct TallyOlayi: Codable, Equatable {
    let family: String
    let subject: String
    let strokes: Int
    /// İSTEĞE BAĞLI (A-18 ölçümü, 2026-10-01): Server `tally.service.ts`
    /// `TallyOlayi` `{family, subject, strokes}` yollar, `at` YOK. Zorunluyken
    /// olayı olan her oyuncuda çözme düşüyor, şerit "THE COUNT DID NOT
    /// ANSWER" diyordu. Ekran bu alanı okumaz; gelirse taşınır.
    let at: String?
}

/// Çekilmiş nişan — sunucu `TallySigil` aynası.
struct TallySigilKaydi: Codable, Equatable {
    let knot: Int
    let sigilId: String
    let drawnAt: String
}

/// `GET /tally` cevabı. İstemci hiçbir alanı ÜRETMEZ.
struct TallyDefteri: Codable, Equatable {
    let strokes: Int
    let events: [TallyOlayi]
    let drawn: [TallySigilKaydi]
    let ceiling: Int
    let knots: [Int]
}

// MARK: - Doğrulama (banka gerçeği)

enum TallyDogrulama {
    /// Kırılım toplamı yeniden üretiliyorsa kırılımla, üretilmiyorsa YALNIZ
    /// toplamla sunulur — sayı uydurulmaz, sessizce düzeltilmez.
    enum Sunum: Equatable {
        case kirilimla(TallyDefteri)
        case yalnizToplam(Int)
    }

    /// Defter kendi içinde tutarlı mı: satırlar toplamı yeniden üretir,
    /// aile adları sözlükte, sunucunun düğüm tablosu bu çekirdeğin aynası.
    /// Taşma sessizce yuvarlanmaz — TUTARSIZ sayılır.
    static func tutarliMi(_ defter: TallyDefteri) -> Bool {
        var toplam = 0
        for olay in defter.events {
            guard olay.strokes > 0 else { return false }
            guard TallyAilesi(rawValue: olay.family.lowercased()) != nil else { return false }
            let (yeni, tasti) = toplam.addingReportingOverflow(olay.strokes)
            if tasti { return false }
            toplam = yeni
        }
        guard toplam == defter.strokes else { return false }
        guard defter.knots == TallyHatti.dugumler.map(\.esik) else { return false }
        guard defter.ceiling == TallyHatti.sonEsik else { return false }
        return true
    }

    static func sunum(_ defter: TallyDefteri) -> Sunum {
        tutarliMi(defter) ? .kirilimla(defter) : .yalnizToplam(defter.strokes)
    }

    /// Çekilmiş düğüm sıraları — sunucu kaydından, cihaz deposundan değil.
    static func cekilenler(_ defter: TallyDefteri) -> Set<Int> {
        Set(defter.drawn.map(\.knot))
    }
}

// MARK: - Kutlama kartı (başarım host'una gider)

/// Çekim töreninin verisi. Yüzey bunu `AchievementUnlockPayload`a çevirir ve
/// `.achievementUnlocked` ile KANONİK host'a gönderir — izole ses YOK.
struct TallyKutlamaKarti: Equatable {
    let id: String
    let headerKey: String
    let titleKey: String
    let descKey: String
    let icon: String
    let isMilestone: Bool
    // RENK BURADA YOK — bilerek. Bu çekirdek HİÇBİR ŞEY import etmez, yani
    // renk defterine ulaşamaz; renk taşısaydı ancak HAM BİR KOPYA taşıyabilirdi
    // ve kopya bir gün sessizce ayrışırdı. Renk bir SUNUM kararıdır: tek
    // tüketicisi `TallySeridi` ve orada `Color.brandGoldHex` deniyor.
}

enum TallyKutlama {
    static func kart(_ dugum: TallyDugumu) -> TallyKutlamaKarti {
        TallyKutlamaKarti(
            id: "tally-knot-\(dugum.sira)",
            headerKey: "tally.title",
            titleKey: "tally.sigil.\(dugum.sigilId).name",
            descKey: "tally.sigil.\(dugum.sigilId).lore",
            icon: TallySigilleri.glif(dugum.sigilId),
            isMilestone: TallyHatti.kilometreTasiMi(dugum)
        )
    }
}

// MARK: - 22 sayacın sınıflandırması

/// Başarım sayacı çeteleye nasıl bağlanır.
/// · BAGLI     — aile doğrudan yazar.
/// · SARTLI    — yalnız kazanım kapısından (EARNED_*) geçen kopya yazar.
/// · BAGLANMAZ — gerekçeli (JSON `neden`); para hareketli sayaç BAĞLI OLAMAZ.
enum SayacKarari: String {
    case bagli = "BAGLI"
    case sartli = "SARTLI"
    case baglanmaz = "BAGLANMAZ"
}

struct SayacBaglantisi: Equatable {
    let id: String
    let karar: SayacKarari
    let aile: TallyAilesi?
}

enum TallySayaclari {
    /// `toplama-hatti-icerik.json` → `sayac_siniflandirmasi.kalemler` aynası.
    /// Küme AchievementsViewModel.swift'teki 22 id'nin TAMAMIDIR (nöbet Y13).
    static let tablo: [SayacBaglantisi] = [
        SayacBaglantisi(id: "combat-first-omegatsu", karar: .bagli, aile: .chain),
        SayacBaglantisi(id: "combat-chains-10", karar: .bagli, aile: .chain),
        SayacBaglantisi(id: "combat-chains-100", karar: .bagli, aile: .chain),
        SayacBaglantisi(id: "combat-chains-500", karar: .bagli, aile: .chain),
        SayacBaglantisi(id: "combat-chains-1000", karar: .bagli, aile: .chain),
        SayacBaglantisi(id: "combat-aps-30", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "combat-aps-50", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "streak-3", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "streak-7", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "streak-30", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "streak-100", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "streak-365", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "forge-first", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "forge-paragon", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "forge-ancient", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "forge-primal", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "wealth-p1x-1m", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "wealth-p1x-1b", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "wealth-gold-1k", karar: .baglanmaz, aile: nil),
        SayacBaglantisi(id: "collector-master-1", karar: .sartli, aile: .relic),
        SayacBaglantisi(id: "collector-master-3", karar: .sartli, aile: .relic),
        SayacBaglantisi(id: "collector-100", karar: .baglanmaz, aile: nil),
    ]

    static func karar(_ id: String) -> SayacBaglantisi? {
        tablo.first { $0.id == id }
    }

    /// Kasaya yazan sayaçlar (BAGLI + SARTLI).
    static var kasayaBaglilar: [String] {
        tablo.filter { $0.karar != .baglanmaz }.map(\.id)
    }
}
