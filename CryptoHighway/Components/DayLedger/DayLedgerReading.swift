//
//  DayLedgerReading.swift
//  CryptoHighway — GÜN DEFTERİ (THE DAY LEDGER) · saf çekirdek
//
//  ═══ NE YAPAR ════════════════════════════════════════════════════════════
//  Gün defterinin OKUMA kurallarını taşır: hangi satır çizilir, hangi sayı
//  nasıl okunur, varış hareketi kaç saniye sürer, hangi afordans doğamaz.
//  Tek bir piksel çizmez ve tek bir sayaca yazmaz — defter yalnız OKUR.
//
//  ═══ NİYE SAF ════════════════════════════════════════════════════════════
//  Foundation dışında hiçbir şey ithal etmez (SwiftUI · UIKit · Timer ·
//  LFAStore · DispatchQueue YOK). Sebebi ideoloji değil ÖLÇÜM: bu kurallar
//  `xcrun swiftc` ile derlenip ÇALIŞTIRILARAK sınanır
//  (`tools/numbers/gun_defteri_probe.swift`). Derlenmeyen bir kural kanıt
//  değildir.
//
//  ═══ TEK GERÇEK KAYNAK ═══════════════════════════════════════════════════
//  Sunucu bildirimi  : src/content/gun-defteri/gun-defteri.icerik.ts
//  iOS aynası        : ContentPacks/gun-defteri/gun-defteri-icerik.json
//  Nöbet             : tools/numbers/gun_defteri_icerik_guard.py
//
//  ⚠ ÖLÜ VARIŞ YASAĞI: yüzey (Profile › Day Ledger) henüz çizilmedi. Bu
//    dosya kendi klasörü DIŞINDAN çağrılmaz; nöbet bunu sayıyla ölçer.
//    Çağıran gelene kadar burası bir sözleşmedir, bir ekran değil.
//

import Foundation

// MARK: - Dört ritim (üçü döner, biri dönmez)

/// Defterin dört ritmi. Tam olarak BİRİ dönmez — ve dönmeyen katmanın saati
/// `nil` değil, **yok**: `saatSembolu` diye bir alan taşımaz.
public enum DayLedgerRitim: String, CaseIterable, Equatable {
    case gun = "GUN"
    case hafta = "HAFTA"
    case sezon = "SEZON"
    case kalici = "KALICI"

    /// Bu ritim döner mi. KALICI katman hiçbir saate bağlı değildir.
    public var doner: Bool { self != .kalici }

    /// Ritim başlığı dizesi (EN kanonik metin `.strings` dosyasında).
    public var baslikAnahtari: String {
        switch self {
        case .gun: return "dayLedger.rhythm.day"
        case .hafta: return "dayLedger.rhythm.week"
        case .sezon: return "dayLedger.rhythm.season"
        case .kalici: return "dayLedger.rhythm.permanent"
        }
    }

    /// Saat cümlesi — MUTLAK an yazar, geri sayım DEĞİL.
    public var saatAnahtari: String {
        switch self {
        case .gun: return "dayLedger.clock.day"
        case .hafta: return "dayLedger.clock.week"
        case .sezon: return "dayLedger.clock.season"
        case .kalici: return "dayLedger.clock.permanent"
        }
    }
}

// MARK: - Sunucudan gelen sayı

/// Sunucunun `dailyQuota` kalemi. İstemci bu alanları HESAPLAMAZ, taşır.
public struct DayLedgerKota: Equatable {
    public let metric: String
    public let dailyCap: Int
    public let used: Int
    public let remaining: Int

    public init(metric: String, dailyCap: Int, used: Int, remaining: Int) {
        self.metric = metric
        self.dailyCap = dailyCap
        self.used = used
        self.remaining = remaining
    }
}

/// Bir satırın okunmuş hâli.
public enum DayLedgerOkuma: Equatable {
    /// Sunucu bu sayıyı GÖNDERMEDİ. Satır çizilmez — elle yazılmış bir
    /// tavana ASLA düşülmez (kapatılan kusurun ta kendisi budur).
    case yok
    /// Tavanı olan sayaç. `kullanilan` daima 0...tavan aralığındadır.
    case kotali(kullanilan: Int, tavan: Int)
    /// Tavanı olmayan sayaç (kalıcı katman, haftalık sıra).
    case duz(deger: Int)

    /// Bugünlük doldu mu — yalnız kotalı okumada anlamlıdır.
    public var dolu: Bool {
        if case let .kotali(kullanilan, tavan) = self { return kullanilan >= tavan }
        return false
    }
}

/// Satır neden çizilmedi.
public enum DayLedgerGizlemeSebebi: String, Equatable {
    /// Kanalı kapalı: satır kilitli/soluk DEĞİL, hiç yok. Emsal canlı:
    /// `HighwayPassView` arena satırını `arenaVM.isAvailable` ile gizler.
    case bayrakKapali
    /// Sunucu sayıyı göndermedi.
    case sunucuSusuyor
}

public enum DayLedgerSatirDurumu: Equatable {
    case ciz(DayLedgerOkuma)
    case gizle(DayLedgerGizlemeSebebi)
}

/// Defterin bir satırının kimliği (sayı DEĞİL — sayı sunucudan gelir).
public struct DayLedgerSatir: Equatable {
    public let kimlik: String
    public let ritim: DayLedgerRitim
    public let adAnahtari: String
    /// Bu satırı kapatan bayraklar. Boş dizi = bayraksız.
    public let bayraklar: [String]
    public let kotaVar: Bool

    public init(kimlik: String, ritim: DayLedgerRitim, adAnahtari: String, bayraklar: [String], kotaVar: Bool) {
        self.kimlik = kimlik
        self.ritim = ritim
        self.adAnahtari = adAnahtari
        self.bayraklar = bayraklar
        self.kotaVar = kotaVar
    }
}

/// Takvimdeki bir günün hâli. `kacirildi` bir CEZA değil, kalıcı katmanın
/// kanıt günüdür — bu yüzden suçlama dili taşımaz.
public enum DayLedgerTakvimGunu: String, Equatable {
    case yazildi
    case bugun
    case kacirildi
    case gelecek
}

// MARK: - Çekirdek

public enum DayLedgerReading {

    // ── Kalıcı katman ─────────────────────────────────────────────────────

    /// Gün kapanışında emeğin sunulduğu dört kalıcı sayaç. Sıra, gün kapanış
    /// cümlesindeki sırayla AYNIDIR (metin ile kod ayrışamaz).
    public static let kaliciSayaclar: [String] = [
        "kalici.enUzunSeri",
        "kalici.enUzunZincir",
        "kalici.enYuksekAps",
        "kalici.muhurler",
    ]

    // ── Afordanslar ───────────────────────────────────────────────────────

    /// Bu yüzeyde doğabilecek TEK afordanslar — hepsi okuma/gezinme.
    public static let izinliAfordanslar: Set<String> = [
        "DEFTERI_AC", "TAKVIMDE_GUN_SEC", "SATIR_ACIKLAMASI",
    ]

    /// Bu yüzeyde ASLA doğmayacak afordanslar. Kota parayla yenilenmez,
    /// "hemen bitir" jetonu yoktur, streak-freeze ve telafi jetonu yoktur:
    /// kota bittiğinde tek yol yarın gelmektir.
    public static let yasakAfordanslar: Set<String> = [
        "KOTA_YENILE", "HEMEN_BITIR", "STREAK_FREEZE",
        "TELAFI_JETONU", "GUN_ATLA", "SAYAC_HIZLANDIR",
    ]

    /// Bir afordans bu yüzeyde doğabilir mi. Beyaz liste MANTIĞI: bilinmeyen
    /// ad da reddedilir (yeni bir satış afordansı "listede yoktu" diye
    /// sızamaz).
    public static func afordansGecerliMi(_ ad: String) -> Bool {
        izinliAfordanslar.contains(ad) && !yasakAfordanslar.contains(ad)
    }

    /// Defterde satılan öge sayısı. Sabit 0 — defter bir ödül değil,
    /// oyuncunun kendi emeğinin makbuzudur.
    public static let satilikOgeSayisi: Int = 0

    // ── Sayının okunuşu ───────────────────────────────────────────────────

    /// Sunucu kotasını okumaya çevirir.
    ///
    /// - `nil` → `.yok` (satır çizilmez)
    /// - `dailyCap <= 0` → `.yok`: sıfır tavan bir VAAT DEĞİLDİR, ölçüm
    ///   yokluğudur; "0/0" basmak oyuncuya olmayan bir hak göstermektir.
    /// - aksi hâlde `kullanilan` 0...tavan aralığına KIRPILIR: sunucu zaten
    ///   kırpıyor, istemci bunu geri açamaz ("52/50" ekrana çıkamaz).
    public static func okuma(kota: DayLedgerKota?) -> DayLedgerOkuma {
        guard let k = kota, k.dailyCap > 0 else { return .yok }
        let kirpik = min(max(k.used, 0), k.dailyCap)
        return .kotali(kullanilan: kirpik, tavan: k.dailyCap)
    }

    /// Tavansız sayaç (kalıcı katman / haftalık sıra).
    /// `nil` → `.yok`; negatif değer de `.yok` (uydurma sayı basılmaz).
    public static func okuma(duzDeger: Int?) -> DayLedgerOkuma {
        guard let d = duzDeger, d >= 0 else { return .yok }
        return .duz(deger: d)
    }

    /// Satır çizilir mi, çizilmezse NEDEN.
    public static func satirDurumu(
        _ satir: DayLedgerSatir,
        acikBayraklar: Set<String>,
        okuma: DayLedgerOkuma
    ) -> DayLedgerSatirDurumu {
        for bayrak in satir.bayraklar where !acikBayraklar.contains(bayrak) {
            return .gizle(.bayrakKapali)
        }
        if okuma == .yok { return .gizle(.sunucuSusuyor) }
        return .ciz(okuma)
    }

    /// Ekranda görünecek sayı metni. `.yok` için `nil` döner — çağıran satırı
    /// çizmemek zorundadır.
    public static func sayiMetni(_ okuma: DayLedgerOkuma) -> String? {
        switch okuma {
        case .yok:
            return nil
        case let .kotali(kullanilan, tavan):
            return "\(kullanilan)/\(tavan)"
        case let .duz(deger):
            return "\(deger)"
        }
    }

    /// VoiceOver dizesinin anahtarı. Kota dolduğunda AYRI bir cümle döner:
    /// "doldu" tek başına *"boşuna mı oynuyorum"* dedirtir; cümlenin ikinci
    /// yarısı (koşular sayılmaya devam ediyor) birincisi kadar önemlidir.
    public static func a11yAnahtari(_ okuma: DayLedgerOkuma) -> String? {
        switch okuma {
        case .yok:
            return nil
        case let .kotali(kullanilan, _):
            if kullanilan == 0 { return "dayLedger.a11y.none" }
            return okuma.dolu ? "dayLedger.a11y.quotaFull" : "dayLedger.a11y.quota"
        case let .duz(deger):
            return deger == 0 ? "dayLedger.a11y.none" : "dayLedger.a11y.plain"
        }
    }

    /// Kota cümlesi (`dayLedger.day.capFull`) yazılmalı mı — en az bir satır
    /// dolduysa EVET. Sessiz kaybın söze döküldüğü yer burasıdır.
    public static func kotaCumlesiGerekliMi(_ okumalar: [DayLedgerOkuma]) -> Bool {
        okumalar.contains { $0.dolu }
    }

    /// HXP TESELLİSİ YALNIZ HXP SATIRI DOLDUĞUNDA BASILIR.
    ///
    /// 🔴 NİYE VAR (2026-09-12): teselli cümlesi *"score, P1X ve drop
    ///   etkilenmiyor — yalnız HXP sonraki güne kalıyor"* diyor. Bu cümle
    ///   `gun.hxp.*` satırları için DOĞRU, `gun.zincir` (günlük görev
    ///   zinciri) için YANLIŞTIR: o bir HXP kotası değildir. Kapsamı
    ///   ölçmeyen bir teselli, doğru anda basılan yanlış bir cümledir.
    ///
    /// ⚠ KİMLİK ÖNEKİ İLE ÖLÇÜLÜR, metrik adıyla değil: metrik adları
    ///   sunucunun `XP_CONFIG` sözlüğünden gelir ve o sözlük büyüyebilir;
    ///   satır kimliği içeriğin kararıdır ve `DayLedgerKaynak.satirlar` ile
    ///   birebirdir.
    public static let hxpSatirOneki = "gun.hxp."

    public static func hxpTesellisiGerekliMi(_ doluKimlikler: [String]) -> Bool {
        doluKimlikler.contains { $0.hasPrefix(hxpSatirOneki) }
    }

    /// Dolan bir satırın cümlesine giren iki sayı. Cümle SABİT SAYI TAŞIMAZ —
    /// 2026-09-12'de taşıyordu ve ekran kendi satırını yalanlıyordu
    /// (`OMEGATSU IS FULL … 50 of 50` yazarken satır `0/50` diyordu).
    public static func doluSayilari(_ okuma: DayLedgerOkuma) -> (kullanilan: Int, tavan: Int)? {
        guard case let .kotali(kullanilan, tavan) = okuma, kullanilan >= tavan else { return nil }
        return (kullanilan, tavan)
    }

    // ── Tavanın ne saydığı ────────────────────────────────────────────────

    /// ×2 penceresi tavanı DEĞİŞTİRİR Mİ — hayır. `dailyCap` OLAY sayar,
    /// puan değil; çarpan her olayın DEĞERİNİ ikiye katlar. Bunu yazmazsak
    /// oyuncu "×2 daha çok hak" sanır: sahte vaat.
    public static func tavanDegisirMi(carpanAktif: Bool) -> Bool { false }

    /// Çarpan açıkken bile tavan aynı sayıdır.
    public static func tavan(_ temelTavan: Int, carpanAktif: Bool) -> Int { temelTavan }

    // ── Takvim ────────────────────────────────────────────────────────────

    /// Takvim hücresinin etiket anahtarı. Gelecek gün etiketsizdir (boş bir
    /// gün hakkında söylenecek dürüst bir şey yoktur).
    public static func takvimEtiketAnahtari(_ gun: DayLedgerTakvimGunu) -> String? {
        switch gun {
        case .yazildi: return "dayLedger.calendar.written"
        case .bugun: return "dayLedger.calendar.today"
        case .kacirildi: return "dayLedger.calendar.missedTag"
        case .gelecek: return nil
        }
    }

    /// Kaçırılan gün SUÇLANMAZ. Bu sabit bir sözleşmedir: takvim hücresi
    /// yargı dili taşıyamaz.
    public static let takvimSuclamasi: Bool = false

    // ── Hareket (kare bütçesi KODLA çivili) ───────────────────────────────

    /// `RDLMotion.stagger` — 0.035 sn.
    public static let varisAdimi: Double = 0.035
    /// `RDLMotion.staggerCap` — 6 kademe.
    public static let varisKademeTavani: Int = 6
    /// 0.035 × 6 = 0.21 sn. Varış bu süreden UZUN olamaz; panelin kendi
    /// geçişinin İÇİNDE biter, ikinci bir animasyon katmanı doğmaz.
    public static let varisTavaniSn: Double = 0.21

    /// Kaçıncı kademede belirir. Reduce Motion'da kademe YOKTUR: satırlar
    /// TAM ve OKUNUR hâlde anında yerinde durur (boşluk değil, dürüst hâl).
    public static func varisKademesi(_ indeks: Int, reduceMotion: Bool) -> Int {
        if reduceMotion { return 0 }
        return min(max(indeks, 0), varisKademeTavani)
    }

    /// Varış gecikmesi (sn). Reduce Motion → 0. Açıkken tavan 0.21 sn.
    public static func varisGecikmesi(_ indeks: Int, reduceMotion: Bool) -> Double {
        min(Double(varisKademesi(indeks, reduceMotion: reduceMotion)) * varisAdimi, varisTavaniSn)
    }

    /// Bu yüzeyde `repeatForever` kullanan bir efekt YOKTUR — nabız atan bir
    /// sayaç geri sayımı baskı aracına çevirirdi (ve sürekli çizim ölçülmedi).
    public static let surekliEfektSayisi: Int = 0

    // ── Gün kapanışı ──────────────────────────────────────────────────────

    /// Gün kapanış cümlesinde adı geçen sayaçlar — metinle kod aynı dörtlüyü
    /// söyler.
    public static func gunKapanisSayaclari() -> [String] { kaliciSayaclar }

    /// Gün kapanış metninin anahtarı.
    public static let gunKapanisAnahtari: String = "dayLedger.day.closed"

    /// Boş durum metninin anahtarı — satın almaya GÖTÜRMEZ.
    public static let bosDurumAnahtari: String = "dayLedger.empty"
}
