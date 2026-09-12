//
//  KazanimDolabiCekirdegi.swift
//  CryptoHighway
//
//  THE PROOF LOCKER — kazanım dolabının SAF ÇEKİRDEĞİ (2026-09-11 · hat 21.6).
//
//  ═══ NE YAPAR ═══════════════════════════════════════════════════════════════
//  Üç CANLI raydan gelen sunucu olgularını (nöbet serisi · sezon FREE şeridi ·
//  Convergence mührü) DOLAP KAROLARINA çevirir. Karo bir ödül değildir; bir
//  KAYITTIR. Kilitli karo GİZLENMEZ — tam görünür durur ve üstünde kendi TAM
//  anahtarını yazar.
//
//  ═══ NİYE SAF ═══════════════════════════════════════════════════════════════
//  Bu dosyada `import SwiftUI` YOKTUR ve olmayacaktır. Sebep tek: bu çekirdek
//  `swiftc` ile TEK BAŞINA derlenip ÇALIŞTIRILABİLİR olmalı
//  (`tools/kazanim-dolabi/dolap_cekirdek_sinav.swift`). Derlenmeyen bir
//  mutasyon kanıt değildir; derlenemeyen bir çekirdek de öyle.
//
//  ═══ 🔴 EŞİK BU DOSYADA YAZILI DEĞİLDİR — VE OLAMAZ ═════════════════════════
//  Uygulamada BUGÜN İKİ streak merdiveni yaşıyor:
//    · KANONİK — `StreakBadge.swift` → `StreakTier.milestones = [7,30,90,365,730,1280]`
//    · RAKİP    — `AchievementsViewModel.swift` → id "streak-3" … "streak-365"
//                 yani [3, 7, 30, 100, 365]
//  Üçüncü bir merdiven doğurmamanın tek yapısal yolu, merdiveni HİÇ yazmamaktır:
//  `nobetKarolari` basamakları PARAMETRE olarak alır ve çağıran taraf
//  `StreakTier.milestones` geçmek ZORUNDADIR. Bu dosyada 7/30/90/365/730/1280
//  de, 3/100 de ARANMAZ — çünkü hiçbiri yoktur.
//  Nöbet: `tools/numbers/kazanim_dolabi_icerik_guard.py` YASA D3.
//
//  ═══ 🔴 SAYI SUNUCUDAN GELİR ════════════════════════════════════════════════
//  Sezon HXP eşiği `kademe × xpPerTier` ile TÜRETİLİR ve `xpPerTier` sunucunun
//  `/season/home` gövdesinden okunur (`SeasonInfoDTO.xpPerTier`). İstemciye
//  400 (ya da eski 1000) YAZILMAZ. Gold tier-2 dersi: sunucu 7.500 derken
//  vitrinin "5.000" demesi, oyuncuya kazanmadığı bir sayıyı vaat etmekti.
//
//  ═══ 🔴 KAZANILAN ≠ SATIN ALINAN ════════════════════════════════════════════
//  Üç hâl, üç AYRI ve zaten TANIMLI token (yeni renk icat edilmedi):
//    kazanilmis   → Color.brandGoldHex    "FFD700"  — kanıt rozeti
//    satinAlinmis → Color.kervanAltiniHex "FACC15"  — Color.swift'in kendi
//                   yorumu: "brandGold ASLA (kazanılmış 5/5 dili korunur):
//                   bu SATIN ALINABİLİR tarafın sarısıdır"
//    kilitli      → Color.brandMutedHex   "94A3B8"  — StreakHubView'ın CANLI
//                   kilit dili (saturation 0 · opacity 0.35) ile aynı
//  İki dil asla buluşmaz; `token(_:)` tek satırdır ve istisnası yoktur.
//
//  ═══ 🔴 SAHİPSİZ PREMIUM KARO ÇİZİLMEZ ══════════════════════════════════════
//  Sunucu `hasPremium` iken PREMIUM şerit satırlarını da yollar. Dolap onların
//  YALNIZ `claimed == true` olanını çizer. Sahiplenilmemiş bir premium karo,
//  kilitli bir karonun yanında duran bir SATIŞ VİTRİNİ olurdu — referansın tam
//  da almadığımız yanı. Ve `premiumPurchasable` bu yüzeyde HİÇ OKUNMAZ.
//
import Foundation

// MARK: - Ray

/// DOLABIN ÜÇ RAYI — yedi paralel koleksiyon değil.
///
/// 🔴 `kanalKaynagi` BOŞ OLAMAZ: kanalı olmayan içerik ölü içeriktir.
/// Her ray, CANLI bir sunucu yazıcısına çapalıdır ve nöbet o yolu diskte açar.
public enum DolapRayi: String, CaseIterable, Sendable {
    /// Nöbet serisi — gün kırılmadıkça basamak yükselir.
    case nobet
    /// Sezonun ÜCRETSİZ şeridi — kavşak mühürleri.
    case kavsak
    /// Order Convergence — haftalık zafer onuru.
    case muhur

    /// Bu rayı YAZAN canlı sunucu sembolü. Nöbet bu yolu AÇAR ve içinde
    /// `rolCapasi`nı arar; "dosya var" yeşil saymaz.
    public var kanalKaynagi: String {
        switch self {
        case .nobet:  return "src/features/daily-return/daily-return.service.ts"
        case .kavsak: return "src/features/season/season.service.ts"
        case .muhur:  return "src/features/orders/orders.service.ts"
        }
    }

    /// Kanalın ROLÜ — varlık değil, işlev. Bu metin kaynağın İÇİNDE aranır.
    public var rolCapasi: String {
        switch self {
        case .nobet:  return "longest"
        case .kavsak: return "userSeasonRewardClaim"
        case .muhur:  return "userOrderCrest"
        }
    }

    /// Rayın ADI — DEVRALINAN anahtar. Bu hat yeni bir ad YAZMAZ; kardeşin
    /// cümlesini anahtarıyla çağırır (ikiz cümle yasağı).
    public var adAnahtari: String {
        switch self {
        case .nobet:  return "streak.how.title"
        case .kavsak: return "interchange.title"
        case .muhur:  return "orders.crestHall"
        }
    }

    /// Karoya basınca GİDİLEN ekran. Dolap bir mağaza değil bir TABELADIR:
    /// her karo, onu kazandıracak yüzeye çıkar.
    public var varisEkrani: String {
        switch self {
        case .nobet:  return "StreakHubView"
        case .kavsak: return "HighwayPassView"
        case .muhur:  return "OrderHubView"
        }
    }
}

// MARK: - Karo hâli

/// Bir karonun ÜÇ hâli. Dördüncüsü yoktur: "yakında", "sınırlı süre",
/// "son şans" bu kafeste YER BULAMAZ (sahte aciliyet yasağı).
public enum KaroHali: String, Sendable {
    case kilitli
    case kazanilmis
    case satinAlinmis

    /// 🔴 GÖRSEL DİL — TEK SATIR, İSTİSNASIZ.
    /// Kazanılan ile satın alınan aynı token'ı ASLA paylaşmaz.
    ///
    /// ⚠ HEX DEĞİL TOKEN ADI DÖNER — ve bu bir üslup tercihi değil, ölçülmüş
    /// bir kusurun düzeltmesi. İlk hâl ham hex döndürüyordu ("FFD700" …) ve
    /// `kanon_hex_guard` onu yakaladı: "ham kopya ARTTI 3 > taban 0 — renk
    /// token'dan gelir". Haklıydı. Ham hex bir KOPYADIR ve kopyalar ayrışır:
    /// `Color.kervanAltini` yarın değişse bu dosya eski değeri sessizce
    /// taşımaya devam ederdi — yani satın alınanın rengi, kimsenin
    /// değiştirmediği hâlde yanlış olurdu.
    ///
    /// Çekirdek SAF kalmak zorunda (SwiftUI yok) ⇒ `Color` TİPİNİ döndüremez.
    /// Ama token ADINI döndürebilir; hex'in tek evi `Color.swift` olur ve
    /// görünüm katmanı adı renge çevirir. Saflık da korunur, tek-kaynak da.
    public var token: String {
        switch self {
        case .kazanilmis:   return "brandGold"      // kanıt rozeti
        case .satinAlinmis: return "kervanAltini"   // SATIN ALINABİLİR tarafın sarısı
        case .kilitli:      return "brandMuted"     // kilit dili
        }
    }

    /// Kilitli karo GİZLENMEZ — renksizleşir ve solar, ama TAM ÇİZİLİR.
    /// Değerler StreakHubView'ın CANLI kilit dilinden alındı; ikinci bir
    /// kilit dili icat edilmedi.
    public var doygunluk: Double { self == .kilitli ? 0 : 1 }
    public var opaklik: Double { self == .kilitli ? 0.35 : 1 }

    public var kazanilmisMi: Bool { self == .kazanilmis }
}

// MARK: - Karo

/// Dolabın tek bir karosu. `anahtarAnahtari` + `anahtarSayilari` birlikte
/// REÇETEYİ yazar: "Day 90+", "SEASON 3 · Interchange 10 · 4000 HXP".
/// Metin İSTEMCİDE ÜRETİLMEZ — anahtar ve argümanlar taşınır, cümleyi
/// yerelleştirme dosyası kurar.
public struct DolapKarosu: Equatable, Sendable {
    public let id: String
    public let ray: DolapRayi
    public let hal: KaroHali
    /// Reçete dizesinin ANAHTARI (locker.key.*). Kilitli karo da bunu taşır —
    /// hedef gizlenmez.
    public let anahtarAnahtari: String
    /// Reçetenin sayısal argümanları (sırayla). Boş olabilir.
    public let anahtarSayilari: [Int]
    /// Reçetenin metinsel argümanı (sezon kodu gibi) — SUNUCUDAN gelir.
    public let anahtarMetni: String?
    /// Kazanılmış ama HENÜZ ALINMAMIŞ (sezon FREE claimable). Bir dördüncü
    /// hâl değil, kazanılmış hâlin bir işaretidir.
    public let bekliyor: Bool

    public init(
        id: String,
        ray: DolapRayi,
        hal: KaroHali,
        anahtarAnahtari: String,
        anahtarSayilari: [Int] = [],
        anahtarMetni: String? = nil,
        bekliyor: Bool = false
    ) {
        self.id = id
        self.ray = ray
        self.hal = hal
        self.anahtarAnahtari = anahtarAnahtari
        self.anahtarSayilari = anahtarSayilari
        self.anahtarMetni = anahtarMetni
        self.bekliyor = bekliyor
    }
}

// MARK: - Sunucu aynaları (saf)

/// `SeasonTierDTO`nun saf aynası — çekirdek SwiftUI/ağ katmanına bakmasın diye.
public struct DolapSezonSatiri: Equatable, Sendable {
    public let kademe: Int
    /// "FREE" | "PREMIUM" — sunucunun kendi dizgesi.
    public let serit: String
    public let alindi: Bool
    public let alinabilir: Bool

    public init(kademe: Int, serit: String, alindi: Bool, alinabilir: Bool) {
        self.kademe = kademe
        self.serit = serit
        self.alindi = alindi
        self.alinabilir = alinabilir
    }
}

// MARK: - Çekirdek

public enum KazanimDolabi {
    /// Sunucunun ŞERİT dizgeleri — istemci bunları yeniden adlandırmaz.
    public static let seritUcretsiz = "FREE"
    public static let seritOdemeli = "PREMIUM"

    // ── Ray A · NÖBET ────────────────────────────────────────────────────

    /// Nöbet karoları — basamaklar DIŞARIDAN gelir (`StreakTier.milestones`).
    ///
    /// Giriş basamağı 1'dir ve bu bir eşik değil bir TABANDIR: hiçbir kilometre
    /// taşının düşmediği ilk gün. `StreakHubView.girisGunu` de aynı tabanı
    /// verir (`?? 1`).
    ///
    /// 🔴 SIFIRDA HİÇBİRİ KAZANILMIŞ DEĞİL — `streak == 0` iken dolap BOŞ
    /// görünür ama KAPALI görünmez: yedi karo da tam çizilir, yedisi de
    /// anahtarını yazar. "Sıfırda kazanılmış-görünüm YASAK" kararının ikizi.
    public static func nobetKarolari(seri: Int, basamaklar: [Int]) -> [DolapKarosu] {
        let gunler = ([1] + basamaklar).sorted()
        return gunler.map { gun in
            let kazanildi = seri > 0 && seri >= gun
            return DolapKarosu(
                id: "nobet.\(gun)",
                ray: .nobet,
                hal: kazanildi ? .kazanilmis : .kilitli,
                anahtarAnahtari: "locker.key.watch",
                anahtarSayilari: [gun]
            )
        }
    }

    // ── Ray B · KAVŞAK ───────────────────────────────────────────────────

    /// Sezon karoları.
    ///
    /// 🔴 SAHİPSİZ PREMIUM KARO ÇİZİLMEZ: `serit == "PREMIUM" && !alindi`
    /// olan satır HİÇ karo üretmez. Sahiplenilmemiş bir ödemeli karo, kilitli
    /// karonun yanında duran bir satın alma kısayolu olurdu.
    ///
    /// HXP eşiği `kademe × xpPerTier` ile TÜRETİLİR; istemci sabit taşımaz.
    /// Sunucunun sezon KODUNU oyuncunun okuyacağı ADA çevirir.
    ///
    /// 🔴 NİYE VAR: `season_2` bir veritabanı kodudur ve 2026-09-12'de
    ///   OYUNCUNUN EKRANINDA görüldü (`karne/probe/dolap.png`). Bu dosyanın
    ///   kendi künyesi doğru biçimi zaten yazıyordu ("SEASON 3 · Interchange
    ///   10 · 4000 HXP"); eksik olan tek şey dönüşümdü.
    ///
    /// ⚠ TANIMADIĞI BİÇİMİ BOZMAZ: beklenen kalıba uymayan bir kod OLDUĞU
    ///   GİBİ döner. Uydurmak, ham kod basmaktan daha kötüdür — yanlış bir ad
    ///   doğru görünür.
    public static func sezonAdi(_ kod: String) -> String {
        let temiz = kod.trimmingCharacters(in: .whitespaces)
        guard temiz.lowercased().hasPrefix("season_") else { return temiz }
        let kuyruk = temiz.dropFirst("season_".count)
        guard !kuyruk.isEmpty, kuyruk.allSatisfy(\.isNumber) else { return temiz }
        return "SEASON \(kuyruk)"
    }

    public static func kavsakKarolari(
        satirlar: [DolapSezonSatiri],
        xpPerTier: Int,
        sezonKodu: String
    ) -> [DolapKarosu] {
        satirlar.compactMap { satir in
            let odemeli = satir.serit == seritOdemeli
            if odemeli && !satir.alindi { return nil }

            let hal: KaroHali
            if odemeli {
                hal = .satinAlinmis
            } else if satir.alindi || satir.alinabilir {
                hal = .kazanilmis
            } else {
                hal = .kilitli
            }

            return DolapKarosu(
                id: "kavsak.\(satir.kademe).\(satir.serit)",
                ray: .kavsak,
                hal: hal,
                anahtarAnahtari: "locker.key.interchange",
                anahtarSayilari: [satir.kademe, satir.kademe * xpPerTier],
                anahtarMetni: sezonKodu,
                bekliyor: !odemeli && satir.alinabilir && !satir.alindi
            )
        }
    }

    // ── Ray C · MÜHÜR ────────────────────────────────────────────────────

    /// Mühür karosu — TEK karo, N tane değil.
    ///
    /// 🔴 ÖLÇÜM BORCU, UYDURMA DEĞİL: `/orders/standings` yalnız bir SAYAÇ
    /// (`crests: Int?`) döndürür; hafta hafta liste veren bir uç YOKTUR
    /// (2026-09-11 ölçümü). Üç mühür için üç karo çizip altlarına hafta
    /// yazmak, sunucunun hiç söylemediği bir cümleyi uydurmak olurdu.
    /// Bu yüzden tek karo ve üstünde sayaç.
    ///
    /// `sayac == nil` → oyuncu bir Order'a HİÇ katkı vermemiş (sunucu alanı
    /// yalnız `myOrder` varken doldurur). Bu "0" DEĞİLDİR ve ayrı reçete yazar.
    ///
    /// 🔴 VAAT YOK: mühür bir HEDEF değil bir OLASILIKTIR (kazanan, per-capita
    /// lideri order VE `points > 0` katkı şartı). Reçetede tarih ve ödül
    /// vaat edilmez.
    /// 🔴 ZEROLAW: SAYAÇ KIMILDAMADIYSA RAKAM DEĞİL KELİME.
    /// Kardeş hattın yazılı kuralı (`ContentPacks/kavsak-haritasi/
    /// Interchange.en.strings.pending` → "durumlar — ZeroLaw: sayaç
    /// kımıldamadıysa rakam değil kelime"). Bu yüzden mührün ÜÇ reçetesi var
    /// ve sıfır olanı SAYI BASMAZ:
    ///   nil → hiç Order katkısı yok     → "locker.key.seal.noOrder" · []
    ///   0   → katkı var, hafta alınmadı → "locker.key.seal"         · []
    ///   ≥1  → mühür var                 → "locker.key.seal.held"    · [adet]
    /// "0 sealed" yazmak, kımıldamamış bir sayacı kımıldamış göstermektir.
    public static func muhurKarosu(sayac: Int?) -> DolapKarosu {
        let anahtar: String
        let sayilar: [Int]
        switch sayac {
        case .none:
            anahtar = "locker.key.seal.noOrder"; sayilar = []
        case .some(let n) where n <= 0:
            anahtar = "locker.key.seal"; sayilar = []
        case .some(let n):
            anahtar = "locker.key.seal.held"; sayilar = [n]
        }
        return DolapKarosu(
            id: "muhur.crest",
            ray: .muhur,
            hal: (sayac ?? 0) > 0 ? .kazanilmis : .kilitli,
            anahtarAnahtari: anahtar,
            anahtarSayilari: sayilar
        )
    }

    // ── Dolap ────────────────────────────────────────────────────────────

    /// Tüm dolap — üç ray, tek sıra.
    public static func dolap(
        seri: Int,
        basamaklar: [Int],
        sezonSatirlari: [DolapSezonSatiri],
        xpPerTier: Int,
        sezonKodu: String,
        muhurSayaci: Int?
    ) -> [DolapKarosu] {
        nobetKarolari(seri: seri, basamaklar: basamaklar)
            + kavsakKarolari(satirlar: sezonSatirlari, xpPerTier: xpPerTier, sezonKodu: sezonKodu)
            + [muhurKarosu(sayac: muhurSayaci)]
    }

    /// Başlıktaki sayaç: "3 / 12". Kazanılan VE satın alınan aynı paydada
    /// toplanmaz — sayaç YALNIZ kanıtı sayar.
    public static func kanitSayaci(_ karolar: [DolapKarosu]) -> (kazanilmis: Int, toplam: Int) {
        let sayilabilir = karolar.filter { $0.hal != .satinAlinmis }
        return (sayilabilir.filter { $0.hal.kazanilmisMi }.count, sayilabilir.count)
    }

    /// Dolap BOŞ MU — yani hiç kanıt var mı. Boş dolap "kapalı" değildir:
    /// her karo yine tam çizilir ve anahtarını yazar.
    public static func bos(_ karolar: [DolapKarosu]) -> Bool {
        kanitSayaci(karolar).kazanilmis == 0
    }

    /// VoiceOver hâl ANAHTARI — cümle DEĞİL.
    ///
    /// 🔴 İSTEMCİ METİN ÜRETMEZ. Bu fonksiyonun ilk hâli "earned" / "locked"
    /// gibi İngilizce kelimeleri kodun İÇİNDE kuruyordu: o, yerelleştirmeyi
    /// atlayan İKİNCİ bir sözlüktür ve TR oyuncuya İngilizce okur. Çekirdek
    /// yalnız ANAHTARI söyler; cümleyi `locker.a11y.tile` kurar.
    ///
    /// Kilitli karo "devre dışı" DEMEZ: dokunulabilir, VoiceOver'a DÜĞME der
    /// ve seni kazandıracak ekrana götürür.
    public static func halAnahtari(_ karo: DolapKarosu) -> String {
        switch karo.hal {
        case .kazanilmis:   return karo.bekliyor ? "locker.state.waiting" : "locker.state.earned"
        case .satinAlinmis: return "locker.state.owned"
        case .kilitli:      return "locker.state.locked"
        }
    }

    /// Karoya basınca gidilecek ekranın ÇAĞRI anahtarı. Dolap bir mağaza
    /// değil bir TABELADIR: her karo, onu kazandıracak yüzeye çıkar.
    public static func varisAnahtari(_ karo: DolapKarosu) -> String {
        switch karo.ray {
        case .nobet:  return "locker.goto.watch"
        case .kavsak: return "locker.goto.interchange"
        case .muhur:  return "locker.goto.seal"
        }
    }

    /// Hedef alanı tabanı (pt). 44'ün altında bir karo ÇİZİLMEZ.
    public static let hedefAlaniPt: Double = 44
}
