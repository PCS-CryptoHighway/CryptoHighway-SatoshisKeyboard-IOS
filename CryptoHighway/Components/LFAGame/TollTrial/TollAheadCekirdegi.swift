//
//  TollAheadCekirdegi.swift
//  CryptoHighway
//
//  THE TOLL AHEAD (İLERİDEKİ GİŞE) — iOS tarafının SAF çekirdeği
//  (2026-09-11 · hat 21.6 · kavsak-sinavi).
//
//  ═══ NE YAPAR ══════════════════════════════════════════════════════════════
//  Kavşak sınavının İKİNCİ YÜZEYİ. Sınavın kendisi ve eşiğin kökeni sunucuda
//  yaşıyor (`src/content/kavsak-sinavi/esik-olcegi.ts`), kavşağın çatalı
//  kardeş hatta (`kavsak.katalog.ts` · `InterchangeCore.swift`). Açık kalan
//  tek yarı, tırmanışın OYNANAN YERDE görünmesiydi: sezon Highway Pass'te
//  tırmanıyor, oyuncu ise LFA'da. Bu çekirdek o kartın HÜKMÜNÜ verir.
//
//  Bağımlılık bilerek TEK: Foundation. Ne SwiftUI, ne ViewModel, ne ağ, ne
//  Timer. Girdi bir ANLIK GÖRÜNTÜDÜR, çıktı bir OKUMA.
//
//  ═══ ALTI YASA — hepsi YAPISAL, hiçbiri yorum değil ═════════════════════════
//   1. SAHNE KAPISI — kart YALNIZ koşudan önce ya da sonra doğar.
//      `.sirasinda` sahnesinde `kart(...)` **nil** döner. Sebep iki katlı ve
//      ikisi de sert: (a) LFA DONUK — saha üstüne çizilen her şey tap zone'un
//      komşusudur ve bu deponun İKİ revert geçmişi var; (b) ölçülmeden maliyet
//      eklenmez — canlı bir sayaç kare başına iştir, perf tabanı KIRMIZI
//      (build 360 · min 107 fps · hitch 14,5 ms/s). Bir yorum bu kapıyı
//      tutamaz; bir dönüş değeri tutar.
//   2. ANLIK GÖRÜNTÜ — çekirdek hiçbir şeye ABONE OLMAZ ve hiçbir şey YAZMAZ.
//      Saf fonksiyon: aynı girdi → aynı çıktı. LFA'ya sıfır temas.
//   3. PARK DÜRÜSTLÜĞÜ (FAIL-CLOSED) — ölçünün ölçeği PARK'sa kart SAYI
//      BASMAZ, park cümlesini basar; sunucu bir sayı göndermiş olsa bile.
//      Kalibrasyonu olmayan bir sayı, "ölçüldü" kılığında duran bir tercihtir.
//      Ayna sunucudan türer; sunucu `sayiKabulEder`i açtığı gün kart da açılır.
//   4. HİLE TAVANI KOPYALANAMAZ — `peakAps` ölçüsünde eşik ≥ 35 ise YASADIŞI.
//      35 TEK PARMAĞIN biyolojik tavanıdır (`lfa.redis.ts`), 140 ise onun
//      desteklenen parmak sayısıyla çarpımı — yani bir HİLE eşiği. Aradaki
//      bant, anti-hile kapısının ETRAFINDA oynamayı ödüllendirir.
//   5. MESAFE ZAMANLA SÖYLENMEZ — kalan, ölçünün KENDİ birimiyle yazılır
//      ("%d SHORT"). Zamanla söylenen mesafe bir geri sayımdır ve sahte
//      aciliyet yasağına girer. Bu dosyada `Date` YOKTUR.
//   6. KAZANILAN ≠ SATIN ALINAN — altın (brandGold) YALNIZ geçilmiş hâlde
//      doğar. `tierPremium` bu çekirdekte HİÇ geçmez: premium şerit kavşağın
//      parçası değildir, dolayısıyla kartında da yeri yoktur.
//
//  ⚠ SATIŞ YOK: bu dosyada fiyat, para birimi, SKU, `pushPurchase` ya da bir
//    satın alma dalı bulunmaz. Sınav bedava ve sınırsızdır; düşmenin bedeli
//    yalnız zamandır.
//
//  ⚠ HAREKET YOK: tek bir animasyon satırı bulunmaz. Hareket sözleşmesi
//    `ContentPacks/kavsak-sinavi/kavsak-sinavi-icerik.json` → `hareket`
//    içinde yazılı ve PARK-OLCUM'dur (taban kırmızı).
//
//  🅿 PARK-UC: kartın beslendiği sunucu alanı (kavşak durumu) HENÜZ YOK.
//    Bu yüzden çekirdek kendi klasörü dışından ÇAĞRILMAZ ve nöbet bunu ölçer
//    (`tools/numbers/kavsak_sinavi_icerik_guard.py` → YASA-K7). Uç gelince
//    montaj tek satırdır ve JSON'un `kalan` bloğu birlikte değişir.
//
//  Sınav: `tools/kavsak-sinavi/toll_ahead_cekirdek_sinav.swift`
//  (nöbet her koşumda DERLER ve ÇALIŞTIRIR — derlenmeyen çekirdek kanıt değildir).
//

import Foundation

// MARK: - Sahne (yalnız saha KENARI)

/// Kartın doğabileceği anlar. `.sirasinda` bilerek buradadır: yokluğu bir
/// unutkanlık gibi okunurdu; varlığı ve REDDİ bir karardır.
enum TollSahne: String, CaseIterable {
    /// Koşudan önce — LFA giriş şeridi. Kart burada doğar.
    case oncesi
    /// Koşu sırasında — SAHA. Kart burada ASLA doğmaz.
    case sirasinda
    /// Koşudan sonra — koşu-sonu özeti. Kart burada doğar.
    case sonrasi

    /// Sahanın kendisi mi? Tek kullanım noktası `TollAheadCekirdegi.kart`.
    var sahaUstu: Bool { self == .sirasinda }
}

// MARK: - Ölçü (sunucu aynası)

/// Sınavın okuyabileceği sütunlar. KAPALI LİSTE — kaynağı sunucunun
/// `esik-olcegi.ts` → `OlcuKodu` tipidir; buraya yeni bir ölçü EKLENMEZ.
enum TollOlcu: String, CaseIterable {
    case dailyChainCount
    case longestChainCount
    case currentStreak
    case bestPeakAps

    /// Ölçeğin bugün SAYI kabul edip etmediği — sunucu aynası
    /// (`OLCEKLER[].sayiKabulEder`). `false` ⇒ yalnız park yasaldır.
    var sayiKabulEder: Bool {
        switch self {
        case .dailyChainCount:  return true
        case .longestChainCount: return false   // MONOTONİK SÜTUN — dağılımı ölçülmedi
        case .currentStreak:    return true
        case .bestPeakAps:      return true
        }
    }

    /// Ölçünün oyuncuya görünen adının Localizable anahtarı. Ad METNİ burada
    /// YAZMAZ — metin tablodadır, çekirdek yalnız anahtarı taşır.
    var adAnahtari: String {
        switch self {
        case .dailyChainCount:   return "toll.measure.dailyChain"
        case .longestChainCount: return "toll.measure.longestChain"
        case .currentStreak:     return "toll.measure.streak"
        case .bestPeakAps:       return "toll.measure.peakAps"
        }
    }
}

// MARK: - Hile tavanı (kopyalanamaz)

/// Anti-hile sayıları — `lfa.redis.ts` aynası. Bu sayılar bir BAŞARI eşiği
/// değildir ve eşik olarak kullanılamaz.
enum TollHileTavani {
    /// Tek parmağın biyolojik tavanı (`BIYOLOJIK_TAVAN_TEK_PARMAK`).
    static let tekParmak: Int = 35
    /// Desteklenen parmak sayısı (`DESTEKLENEN_PARMAK`).
    static let parmak: Int = 4
    /// `APS_TAVANI` = 35 × 4 = 140 — HİLE eşiği.
    static var hileEsigi: Int { tekParmak * parmak }
}

// MARK: - Kayıt (salt okunur anlık görüntü)

/// Oyuncunun sunucuda duran TEMİZ kaydı. Bayraklanmış koşu bu satırlara
/// zaten HİÇ girmez (kapı sunucuda: `lfa.socket.ts` biyolojik dal).
struct TollKayit {
    let dailyChainCount: Int
    let longestChainCount: Int
    let currentStreak: Int
    let bestPeakAps: Int

    init(dailyChainCount: Int = 0,
         longestChainCount: Int = 0,
         currentStreak: Int = 0,
         bestPeakAps: Int = 0) {
        self.dailyChainCount = dailyChainCount
        self.longestChainCount = longestChainCount
        self.currentStreak = currentStreak
        self.bestPeakAps = bestPeakAps
    }

    func deger(_ olcu: TollOlcu) -> Int {
        switch olcu {
        case .dailyChainCount:   return dailyChainCount
        case .longestChainCount: return longestChainCount
        case .currentStreak:     return currentStreak
        case .bestPeakAps:       return bestPeakAps
        }
    }
}

// MARK: - Şart (sunucudan gelen sınav)

/// Sunucunun bildirdiği sınav. `esik` NIL olabilir ve bu bir kusur DEĞİL bir
/// hâldir: eşiğin kökeni henüz ölçülmemiştir.
struct TollSart {
    /// Kaçıncı kavşak (1 tabanlı). Kardeş hattın çatal numarası.
    let catal: Int
    let olcu: TollOlcu
    /// Sunucunun gönderdiği eşik; `nil` ⇒ park.
    let esik: Int?

    init(catal: Int, olcu: TollOlcu, esik: Int?) {
        self.catal = catal
        self.olcu = olcu
        self.esik = esik
    }
}

// MARK: - Okuma (kartın basacağı hüküm)

/// Kartın tek çıktısı. Metin TUTMAZ, ANAHTAR tutar — çeviri tablodadır.
struct TollOkuma: Equatable {
    enum Hal: Equatable {
        /// Eşik yasal ve geçilmiş. TEK altın hâl.
        case gecildi
        /// Eşik yasal, henüz geçilmemiş. Kalan, ölçünün kendi biriminde.
        case kaldi(Int)
        /// Eşik yok ⇒ sayı basılmaz, park cümlesi okunur.
        case park(sebep: TollParkSebebi)
        /// Eşik yasadışı ⇒ kart SAYI BASMAZ. Sessizce geçmek bir kusuru
        /// gizlemek olurdu; park cümlesi okunur ve sebep ayrı durur.
        case yasadisi(TollYasadisiSebep)
    }

    let hal: Hal
    let olcuAdAnahtari: String
    /// Oyuncunun bugünkü değeri — her hâlde basılır (kanıt gizlenmez).
    let kayitDegeri: Int
    /// Basılacak eşik; park/yasadışı hâlde NIL (uydurma sayı ekrana çıkmaz).
    let basilacakEsik: Int?
    /// Aksan token'ı. Altın YALNIZ `.gecildi`de.
    let token: String
}

/// Neden park.
enum TollParkSebebi: String, Equatable {
    /// Sunucu eşik göndermedi.
    case esikYok
    /// Ölçeğin kendisi park (`sayiKabulEder == false`) — sunucu sayı
    /// göndermiş olsa bile basılmaz.
    case olcekPark
}

/// Neden yasadışı.
enum TollYasadisiSebep: String, Equatable {
    /// APS eşiği tek parmağın biyolojik tavanına değiyor ya da aşıyor.
    case hileBandinda
    /// Eşik sıfır ya da negatif — bir sınav değil, bir süs.
    case esikPozitifDegil
}

// MARK: - Çekirdek

enum TollAheadCekirdegi {

    /// KAZANIM tarafının tek aksan token'ı (`Color.brandGold`).
    static let kazanimTokeni = "brandGold"
    /// Nötr metin token'ı — açık/park/mesafe hâlleri.
    static let notrToken = "colorTextMutedDark2"

    /// Kartın hükmü. `nil` ⇒ kart ÇİZİLMEZ.
    ///
    /// - Parameters:
    ///   - sahne: hangi an. `.sirasinda` ⇒ **her zaman nil** (YASA-1).
    ///   - sart: sunucunun bildirdiği sınav; `nil` ⇒ ortada kavşak yok.
    ///   - kayit: oyuncunun temiz kaydının anlık görüntüsü.
    static func kart(sahne: TollSahne,
                     sart: TollSart?,
                     kayit: TollKayit) -> TollOkuma? {
        // YASA-1 · SAHNE KAPISI. Saha üstünde kart YOK — koşulsuz, dalsız.
        if sahne.sahaUstu { return nil }

        guard let sart else { return nil }

        let kayitDegeri = kayit.deger(sart.olcu)

        // YASA-3 · PARK DÜRÜSTLÜĞÜ (fail-closed). Ölçek park ise sunucunun
        // gönderdiği sayıya BAKILMAZ. Sıra önemlidir: bu kapı eşik
        // kapısından ÖNCE gelir, yoksa park bir sütuna yazılmış bir sayı
        // sessizce ekrana çıkardı.
        guard sart.olcu.sayiKabulEder else {
            return okuma(.park(sebep: .olcekPark), sart, kayitDegeri, esik: nil)
        }

        guard let esik = sart.esik else {
            return okuma(.park(sebep: .esikYok), sart, kayitDegeri, esik: nil)
        }

        // YASA-4 · sıfır/negatif eşik bir sınav değildir.
        guard esik > 0 else {
            return okuma(.yasadisi(.esikPozitifDegil), sart, kayitDegeri, esik: nil)
        }

        // YASA-4 · HİLE TAVANI KOPYALANAMAZ. Yalnız APS ölçüsünde: zincir ve
        // streak sütunlarının böyle bir tavanı yoktur.
        if sart.olcu == .bestPeakAps, esik >= TollHileTavani.tekParmak {
            return okuma(.yasadisi(.hileBandinda), sart, kayitDegeri, esik: nil)
        }

        // YASA-5 · MESAFE, ölçünün kendi biriminde.
        if kayitDegeri >= esik {
            return okuma(.gecildi, sart, kayitDegeri, esik: esik)
        }
        return okuma(.kaldi(esik - kayitDegeri), sart, kayitDegeri, esik: esik)
    }

    /// YASA-6 · altın YALNIZ geçilmiş hâlde. Tek yerden kurulur ki bir gün
    /// ikinci bir dal altın giymesin.
    private static func okuma(_ hal: TollOkuma.Hal,
                              _ sart: TollSart,
                              _ kayitDegeri: Int,
                              esik: Int?) -> TollOkuma {
        let token: String
        if case .gecildi = hal { token = kazanimTokeni } else { token = notrToken }
        return TollOkuma(hal: hal,
                         olcuAdAnahtari: sart.olcu.adAnahtari,
                         kayitDegeri: kayitDegeri,
                         basilacakEsik: esik,
                         token: token)
    }

    /// Kartın gövde cümlelerinin anahtarları — sırasıyla. Metin TUTMAZ.
    /// `interchange.*` ve `olcek.*` anahtarları KARDEŞ HATLARIN malıdır ve
    /// burada yeniden YAZILMAZ, yalnız ÇAĞRILIR (ikiz cümle yasağı).
    static func satirAnahtarlari(_ okuma: TollOkuma) -> [String] {
        var satirlar = ["toll.ahead.title", "toll.ahead.subtitle", "toll.ahead.measure"]
        switch okuma.hal {
        case .gecildi:
            satirlar.append("toll.ahead.requirement")
            satirlar.append("toll.ahead.cleared")
        case .kaldi:
            satirlar.append("toll.ahead.requirement")
            satirlar.append("toll.ahead.short")
        case .park, .yasadisi:
            satirlar.append("olcek.park.bos")     // kardeş hattın cümlesi
            satirlar.append("olcek.park.sebep")   // kardeş hattın cümlesi
        }
        satirlar.append("toll.ahead.record")
        satirlar.append("interchange.rule.toll")  // bedava + sınırsız cümlesi (kardeş hat)
        satirlar.append("toll.ahead.snapshot")
        return satirlar
    }

    /// Sezon yokken kartın yerine okunan tek cümle. Boşluk DEĞİL.
    static let sezonYokAnahtari = "toll.ahead.empty.season"
    /// VoiceOver etiketi — kart bir DÜĞMEDİR.
    static let erisimEtiketiAnahtari = "toll.ahead.a11y"
    /// Dokunma hedefinin alt sınırı (pt).
    static let hedefAlaniPt: CGFloat = 44
}
