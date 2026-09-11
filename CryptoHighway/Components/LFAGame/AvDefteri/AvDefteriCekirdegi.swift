//
//  AvDefteriCekirdegi.swift
//  CryptoHighway
//
//  THE HUNT (AV DEFTERİ) — iOS tarafının SAF çekirdeği (2026-09-10 · 21.6).
//
//  Av defteri LFA'nın ETRAFINA kurulur, İÇİNE değil. Bu dosya bilerek
//  BAĞIMLILIKSIZ: yalnız Foundation. Ne SwiftUI, ne ViewModel, ne ağ, ne
//  LFAStore. Sunucudan gelen SAYIYI (fiyat · bakiye · sıra · zincir sayısı)
//  alır, ekranın vereceği HÜKMÜ (slot · hak · mesafe · pusula · aile) döndürür.
//
//  ═══ BEŞ KURAL — beşi de anayasadan ═══════════════════════════════════════
//   1. TEK HEDEF. Temel slot 1'dir. İkinci slot SERİ seviyesiyle, üçüncü
//      AYLIK TAHTA eşya sıralarıyla açılır. Eşikler burada UYDURULMAZ:
//      sunucu sabitlerinin aynasıdır ve nöbet aynayı ölçer (Y12).
//   2. HAK SATILMAZ. Hedef koymak/değiştirmek hak ister; hak yalnız günün
//      ilk Omegatsu zincirinden doğar (isFirstChainOfDay) ve günde birdir.
//      Bırakmak hak istemez.
//   3. MESAFE HEDEFİN DİLİNDE ve ÜRETİLMEZ, OKUNUR. P1X farkı bir çıkarmadır
//      (iki sunucu sayısı), basamak bir çıkarmadır, zincir bir SAYIMDIR.
//      Rastgele düşüş için "N seans kaldı" cümlesi YOKTUR — kalan tahmini
//      uydurma sinyaldir; yalnız yapılan zincir sayılır.
//   4. PAKET SAYAÇSIZDIR. Gerçek parayla alınan paket hedef olabilir ama
//      ilerleme çubuğu, bildirim, aile daraltması ALMAZ (madde e).
//   5. KAZANILAN ≠ SATIN ALINAN. Hedef kartı hep NÖTR (colorTextDark);
//      menzil okuması brandCyan; brandGold yalnız KAZANILMIŞ şeye (açılmış
//      slot rozeti, hak rozeti, teslim edilen parçanın PROVEN mührü).
//
//  ⚠ HAREKET YOK. Tek bir animasyon satırı bulunmaz — hareket sözleşmesi
//    `ContentPacks/av-defteri/av-defteri-icerik.json` → `hareket` içinde
//    yazılıdır ve yalnız RDLMotion token'larını kullanır (PARK-OLCUM).
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. LFAStore gözlemi yok, jest yok, oyun-içi HUD yok.
//
//  🅿 PARK-UC (2026-09-10): sunucuda HEDEF MODELİ YOK (en yakın satır
//    StoreItemBid = P1X rezerve eden teklif, niyet değil). Uç yokken yüzeye
//    bağlamak ÖLÜ VARIŞTIR; bu yüzden bu çekirdek kendi klasörü dışından
//    ÇAĞRILMAZ ve nöbet (`tools/numbers/av_defteri_icerik_guard.py` Y16)
//    bunu ölçer. Uç gelince: HuntCard → LFAGame EQUIPMENT kartının altı.
//
//  Sınav: `tools/av-defteri/av_defteri_cekirdek_sinav.swift` (nöbet her
//  koşumda derler ve çalıştırır; derlenmeyen çekirdek kanıt değildir).
//

import Foundation

// MARK: - Sunucu aynaları (nöbet Y12 bu sayıları sunucu dosyasıyla karşılaştırır)

enum AvDefteriAynasi {
    /// `src/features/mission/mission.progress.service.ts` → `STREAK_LEVEL_2`.
    /// İkinci slot (STREAK MARK) bu seri gününde açılır. UYDURULMADI.
    static let seriSeviye2Gun = 316

    /// `src/workers/lfa-leaderboard-reward.worker.ts` → `REWARD_TABLE`
    /// `Normal` kademesinin `rankEnd`'i: eşya (non-consumable) ödeyen SON sıra.
    /// Üçüncü slot (BOARD MARK) aylık tahtayı bu sıranın içinde bitirmekle
    /// açılır; "places" mesafesi de bu sıraya ölçülür.
    static let tahtaEsyaSiraTavani = 25

    /// Günde kaç hak doğar — `isFirstChainOfDay` günde bir kez true olur.
    static let gunlukHakSayisi = 1
}

// MARK: - Hedef

/// Mesafenin hangi DİLDE söylendiği — KAPALI KÜME.
///
/// "2 kademe uzakta" ile "12.000 GOLD uzakta" aynı cümle değildir; her hedef
/// türü kendi biriminde konuşur ve o birim UYDURULAMAZ. Kural içerikte
/// (`av-defteri-icerik.json` → `hedef_turleri[*].dil`) yaşıyordu ama kodda
/// karşılığı yoktu: tek yerde duran kural, ikinci yerde sessizce çürür.
enum MesafeDili: String, CaseIterable {
    case kademe = "KADEME"
    case p1x = "P1X"
    case gold = "GOLD"
    case sira = "SIRA"
    case seans = "SEANS"
    /// Gerçek para. Mesafesi ANLATILMAZ — çubuk da hatırlatma da almaz.
    case nakit = "NAKIT"
}

enum HedefTuru: String, CaseIterable {
    case kilitliRelic = "kilitli-relic"
    case kervanIlani = "kervan-ilani"
    case kusanilamayanKlavye = "kusanilamayan-klavye"
    case siralamaOdulu = "siralama-odulu"
    case zincirHedefi = "zincir-hedefi"
    case nakitPaket = "nakit-paket"

    /// İçerikteki `dil` alanının aynası — birebir, uydurma yok.
    var mesafeDili: MesafeDili {
        switch self {
        case .kilitliRelic:        return .kademe
        case .kervanIlani:         return .p1x
        case .kusanilamayanKlavye: return .gold
        case .siralamaOdulu:       return .sira
        case .zincirHedefi:        return .seans
        case .nakitPaket:          return .nakit
        }
    }

    /// Madde (e): yalnız KAZANILABİLİR hedef ilerleme çubuğu alır.
    var ilerlemeCubuguVarMi: Bool { self != .nakitPaket }

    /// Madde (e): nakit paket için hatırlatma/bildirim BASILMAZ.
    var bildirimVarMi: Bool { self != .nakitPaket }

    /// Nakit paket teslim havuzunda değildir — daraltma uygulanmaz.
    var daraltmaVarMi: Bool { self != .nakitPaket }
}

struct Hedef: Equatable {
    let tur: HedefTuru
    /// Eşya kodu (relic/klavye) ya da ilanın eşya kodu (kervan) ya da paket kimliği.
    let kod: String
    let ad: String
}

// MARK: - Slotlar (tek hedef; ikinci seriyle, üçüncü tahtayla)

enum AvSlotu: String, CaseIterable {
    case temel
    case seri
    case tahta

    /// Slotun oyuncuya yazılan açılış eşiği (temel: yok).
    var esik: Int? {
        switch self {
        case .temel: return nil
        case .seri: return AvDefteriAynasi.seriSeviye2Gun
        case .tahta: return AvDefteriAynasi.tahtaEsyaSiraTavani
        }
    }

    /// Üç slot da brandGold taşır.
    ///
    /// Temel slot NÖTR DEĞİLDİR: bedelsiz açık olmak satın alınmış olmak
    /// demek değildir ve sunucunun A2 kuralı "defter rozetleri nötr token
    /// kullanamaz" der. Nötr dil SATIN ALINANA ayrılmıştır; ilk hedefini
    /// oyuncu parayla almadı, o yüzden kabuk KAZANIM dilindedir.
    var tokenAdi: String { "brandGold" }
}

enum SlotHesabi {
    /// Açık slotlar. Gold, reklam, satın alma bu fonksiyonun GİRDİSİ DEĞİLDİR —
    /// imza bilerek yalnız iki kazanım sinyali alır.
    static func acikSlotlar(seriGunu: Int, aylikTahtayiEsyaSiralarindaBitirdiMi: Bool) -> [AvSlotu] {
        var slotlar: [AvSlotu] = [.temel]
        if seriGunu >= AvDefteriAynasi.seriSeviye2Gun { slotlar.append(.seri) }
        if aylikTahtayiEsyaSiralarindaBitirdiMi { slotlar.append(.tahta) }
        return slotlar
    }

    static func kapasite(seriGunu: Int, aylikTahtayiEsyaSiralarindaBitirdiMi: Bool) -> Int {
        acikSlotlar(seriGunu: seriGunu, aylikTahtayiEsyaSiralarindaBitirdiMi: aylikTahtayiEsyaSiralarindaBitirdiMi).count
    }

    /// Aylık tahta kapanışı eşya sıralarının içinde miydi? (26-100 Basic
    /// consumable öder; orada eşya yoktur ⇒ sayılmaz.)
    static func aylikBitisSayilirMi(sonAylikSira: Int?) -> Bool {
        guard let sira = sonAylikSira, sira >= 1 else { return false }
        return sira <= AvDefteriAynasi.tahtaEsyaSiraTavani
    }

    /// Slot şeridi satırı: kilitli slot ŞARTINI yazar, "LOCKED" yazmaz.
    static func seritAnahtari(_ slot: AvSlotu, acik: Bool) -> String {
        switch (slot, acik) {
        case (.temel, _): return "hunt.slot.base"
        case (.seri, true): return "hunt.slot.earned"
        case (.seri, false): return "hunt.slot.streak.opens"
        case (.tahta, true): return "hunt.slot.earned"
        case (.tahta, false): return "hunt.slot.board.opens"
        }
    }
}

// MARK: - Hak (günün ilk zincirinden doğar, günde bir)

enum HakHesabi {
    /// Hak var mı: bugün ilk zincir tamamlandı VE bugün henüz kullanılmadı.
    static func hakVarMi(bugunIlkZincirTamamlandi: Bool, bugunHakKullanildi: Bool) -> Bool {
        bugunIlkZincirTamamlandi && !bugunHakKullanildi
    }

    /// Hedef KOYMA izni: boş slot + hak. Slot doluysa hak olsa da konmaz
    /// (slotFull cümlesi); hak yoksa boş slot olsa da konmaz (right.none).
    static func hedefKonabilirMi(mevcutHedefSayisi: Int, kapasite: Int, hakVarMi: Bool) -> Bool {
        mevcutHedefSayisi < kapasite && hakVarMi
    }

    /// Bırakmak hak İSTEMEZ — bırakma erteleme kolaylığı değildir, yeni hedef yine hakla gelir.
    static func birakmaHakIsterMi() -> Bool { false }

    static func durumAnahtari(bugunIlkZincirTamamlandi: Bool, bugunHakKullanildi: Bool) -> String {
        if !bugunIlkZincirTamamlandi { return "hunt.right.none" }
        return bugunHakKullanildi ? "hunt.right.used" : "hunt.right.ready"
    }
}

// MARK: - Mesafe (hedefin dilinde; okunur, üretilmez)

enum MesafeBirimi: String {
    case p1x = "P1X"
    case basamak = "places"
    case zincir = "chains"
}

struct Mesafe: Equatable {
    let birim: MesafeBirimi
    /// P1X: kalan fark (≤0 menzilde) · places: eşya sıralarına basamak (≤0 menzilde)
    /// · chains: BUGÜN yapılan zincir SAYISI (kalan değil; menzil kavramı yok).
    let deger: Int64
    let menzilde: Bool
    /// Ekran anahtarı: hunt.distance.* ya da hunt.compass.drop
    let anahtar: String
}

enum MesafeHesabi {
    /// Kervan: en ucuz canlı ilan − bakiye. İlan yoksa `nil` (pusula
    /// "No listing" der; sıfır ya da uydurma fiyat basılmaz).
    static func kervan(enUcuzIlanP1x: Int64?, bakiyeP1x: Int64) -> Mesafe? {
        guard let fiyat = enUcuzIlanP1x, fiyat > 0 else { return nil }
        let fark = fiyat - bakiyeP1x
        return Mesafe(birim: .p1x, deger: max(0, fark), menzilde: fark <= 0,
                      anahtar: fark <= 0 ? "hunt.distance.inRange.caravan" : "hunt.distance.p1x")
    }

    /// Tahta: günlük sıra − eşya sırası tavanı. Sıra yoksa `nil` (pusula "unranked").
    static func tahta(gunlukSira: Int?) -> Mesafe? {
        guard let sira = gunlukSira, sira >= 1 else { return nil }
        let fark = sira - AvDefteriAynasi.tahtaEsyaSiraTavani
        return Mesafe(birim: .basamak, deger: Int64(max(0, fark)), menzilde: fark <= 0,
                      anahtar: fark <= 0 ? "hunt.distance.inRange.board" : "hunt.distance.places")
    }

    /// Zincir: bugün tamamlanan zincir SAYISI. Menzil kavramı YOK — düşüş
    /// rastgele ve donuk; kalan tahmini basılmaz.
    static func zincir(bugunTamamlanan: Int) -> Mesafe {
        Mesafe(birim: .zincir, deger: Int64(max(0, bugunTamamlanan)), menzilde: false,
               anahtar: "hunt.compass.drop")
    }

    /// Hedef için mesafe satırları — türün izin verdiği birimler (icerik.json
    /// `mesafe_birimleri` aynası). Paket: BOŞ (madde e).
    static func hedefIcin(_ hedef: Hedef,
                          enUcuzIlanP1x: Int64?,
                          bakiyeP1x: Int64,
                          gunlukSira: Int?,
                          bugunTamamlananZincir: Int) -> [Mesafe] {
        switch hedef.tur {
        case .nakitPaket:
            return []
        case .kervanIlani:
            return [kervan(enUcuzIlanP1x: enUcuzIlanP1x, bakiyeP1x: bakiyeP1x)].compactMap { $0 }
        case .siralamaOdulu:
            // Dil SIRA: mesafe yalnız tahtadan okunur. Sırasız oyuncuya
            // satır BASILMAZ — sıra yoksa mesafe de yok (uydurulmaz).
            return [tahta(gunlukSira: gunlukSira)].compactMap { $0 }
        case .zincirHedefi:
            // Dil SEANS: bugün tamamlanan zincir sayısı. Tek satır, tek kaynak.
            return [zincir(bugunTamamlanan: bugunTamamlananZincir)]
        case .kilitliRelic, .kusanilamayanKlavye:
            var satirlar: [Mesafe] = []
            if let k = kervan(enUcuzIlanP1x: enUcuzIlanP1x, bakiyeP1x: bakiyeP1x) { satirlar.append(k) }
            if let t = tahta(gunlukSira: gunlukSira) { satirlar.append(t) }
            satirlar.append(zincir(bugunTamamlanan: bugunTamamlananZincir))
            return satirlar
        }
    }

    /// Menzile girdi mi — bildirimin tetiği (paket: asla).
    static func menzildeMi(_ hedef: Hedef, satirlar: [Mesafe]) -> Bool {
        guard hedef.tur.bildirimVarMi else { return false }
        return satirlar.contains { $0.menzilde }
    }

    /// P1X yazımı — GRUPLU ve TAM. "2,400,000" · "312,000" · "950".
    ///
    /// 🔴 BURADA ÖNCE BİR KISALTICI VARDI (`2.4M` · `312K`) ve iki yasayı
    ///   birden çiğniyordu:
    ///     · Sayı politikası (`TrueScale` künyesi · Doctrine §7b.2): bakiye,
    ///       fiyat ve BORÇ birer FACT'tir — asla kısaltılmaz. Mesafe satırı
    ///       "şu kadar P1X uzaktasın" der; oyuncunun yanlış bilmekten ZARAR
    ///       GÖRECEĞİ sayı tam olanıdır.
    ///     · Yuvarlama yönü (§7b.5): `String(format: "%.1f")` HALF-UP'tır,
    ///       yani 2.450.000 → "2.5M". Eksik görünen bir borç oyuncunun
    ///       LEHİNE yuvarlamadır ve tam olarak yasaklanan şey budur.
    ///   Nöbet: `tools/numbers/para_yuzeyi_tam_rakam_guard.py` Y2 — kısaltıcı
    ///   geri doğarsa kırmızı yanar (o nöbet bugüne dek KOŞMUYORDU; keşif
    ///   deseni tutmadığı için süitin dışında kalmıştı).
    ///
    /// ⚠ `TrueScale.exact` NEDEN ÇAĞRILMIYOR: bu çekirdek BAĞIMLILIKSIZDIR ve
    ///   tek başına derlenip koşturuluyor (`tools/av-defteri/…_sinav.swift`).
    ///   Çıktı `TrueScale.exact` ile BİREBİR aynıdır: gruplu, kesirsiz,
    ///   negatifi sıfıra kırpılmış. İki yazım ayrışırsa sınav kırılır.
    static func p1xYazimi(_ deger: Int64) -> String {
        let rakamlar = Array(String(max(0, deger)))
        var parcalar: [String] = []
        var i = rakamlar.count
        while i > 3 {
            parcalar.insert(String(rakamlar[(i - 3)..<i]), at: 0)
            i -= 3
        }
        parcalar.insert(String(rakamlar[0..<i]), at: 0)
        return parcalar.joined(separator: ",")
    }
}

// MARK: - Pusula (elde edilemeyen şey yön olur)

enum PusulaAnahtari {
    /// Pusula satırları: kanalın kendisi. Sırası: kervan · tahta · zincir.
    static func satirlar(_ hedef: Hedef,
                         enUcuzIlanP1x: Int64?,
                         ilanKalktiMi: Bool,
                         gunlukSira: Int?) -> [String] {
        switch hedef.tur {
        case .nakitPaket:
            return ["hunt.pack.note"]
        case .kervanIlani:
            if ilanKalktiMi { return ["hunt.compass.listingGone"] }
            return enUcuzIlanP1x == nil ? ["hunt.compass.noListing"] : []
        case .siralamaOdulu:
            // Sırasızsan pusula yön gösterir: "henüz tahtada değilsin".
            return gunlukSira == nil ? ["hunt.compass.unranked"] : []
        case .zincirHedefi:
            // Zincir her seans elde; ulaşılamayan bir yön YOK, pusula susar.
            return []
        case .kilitliRelic, .kusanilamayanKlavye:
            var s: [String] = []
            if enUcuzIlanP1x == nil { s.append("hunt.compass.noListing") }
            s.append(gunlukSira == nil ? "hunt.compass.unranked" : "hunt.compass.board")
            s.append("hunt.compass.drop")
            return s
        }
    }
}

// MARK: - Aile (teslim noktasındaki daraltmanın anahtarı — sunucu aynası)

/// `src/features/leaderboard/reward/av-defteri-daraltma.ts` ile AYNI sözleşme:
/// `set:<PREFIX>` · `keys` · `item:<CODE>`. Paket: `nil` (daraltma yok).
enum AileAnahtari {
    static let setOnekleri: Set<String> = ["BUSHIDO", "TEMPEST", "TETSU"]

    static func klavyeMi(_ itemCode: String) -> Bool {
        itemCode == "KEYBOARD" || itemCode.hasSuffix("_KEYS")
    }

    static func setOneki(_ itemCode: String) -> String? {
        guard let i = itemCode.firstIndex(of: "_") else { return nil }
        let onek = String(itemCode[..<i])
        return setOnekleri.contains(onek) ? onek : nil
    }

    static func aile(_ hedef: Hedef) -> String? {
        switch hedef.tur {
        case .nakitPaket:
            return nil
        case .kusanilamayanKlavye:
            return "keys"
        case .siralamaOdulu:
            // Ödül eşyası tahtadan teslim edilir; daraltmanın anahtarı
            // eşyanın kendi kodudur (set önekliyse set).
            if let onek = setOneki(hedef.kod) { return "set:\(onek)" }
            return "item:\(hedef.kod)"
        case .zincirHedefi:
            // Teslim edilen bir eşya YOK → daraltılacak havuz da yok.
            // Buraya uydurma bir aile yazmak, olmayan bir kural icat etmektir.
            return nil
        case .kilitliRelic:
            if let onek = setOneki(hedef.kod) { return "set:\(onek)" }
            return "item:\(hedef.kod)"
        case .kervanIlani:
            if let onek = setOneki(hedef.kod) { return "set:\(onek)" }
            if klavyeMi(hedef.kod) { return "keys" }
            return "item:\(hedef.kod)"
        }
    }

    static func uyeMi(_ itemCode: String, aile: String) -> Bool {
        if aile == "keys" { return klavyeMi(itemCode) }
        if aile.hasPrefix("set:") { return itemCode.hasPrefix(String(aile.dropFirst(4)) + "_") }
        if aile.hasPrefix("item:") { return itemCode == String(aile.dropFirst(5)) }
        return false
    }
}

// MARK: - Bildirim kuralı (satış cümlesi taşımaz)

enum BildirimKurali {
    /// Menzil bildiriminde geçemeyecek sözlük (EN + TR). Sahte kıtlık + whale-avı.
    static let satisSozlugu: [String] = [
        "buy", "purchase", "gold", "offer", "pack", "discount", "subscribe", "upgrade",
        "shop", "store", "sale", "deal", "premium", "vip",
        "satın al", "satin al", "teklif", "paket", "indirim", "abone", "mağaza", "magaza",
    ]

    static func satisCumlesiIceriyorMu(_ metin: String) -> Bool {
        let kucuk = metin.lowercased()
        return satisSozlugu.contains { kucuk.range(of: $0, options: [.literal]) != nil }
    }

    /// Bildirim basılır mı: tür izin veriyor VE metin temiz.
    static func basilirMi(_ hedef: Hedef, metin: String) -> Bool {
        hedef.tur.bildirimVarMi && !satisCumlesiIceriyorMu(metin)
    }
}

// MARK: - Görsel dil (kazanılan ≠ satın alınan)

enum GorselDil {
    /// edinim → token. Yalnız `kazanilan` brandGold alır.
    static func token(edinim: String) -> String {
        switch edinim {
        case "kazanilan": return "brandGold"
        case "menzilde": return "brandCyan"
        default: return "colorTextDark"
        }
    }

    /// Hedef kartı: menzildeyken okuma rengi brandCyan; aksi hâlde nötr.
    /// Hiçbir durumda brandGold — hedef henüz kazanılmamıştır.
    static func hedefKartiToken(_ hedef: Hedef, menzilde: Bool) -> String {
        if hedef.tur == .nakitPaket { return "colorTextDark" }
        return menzilde ? "brandCyan" : "colorTextDark"
    }
}
