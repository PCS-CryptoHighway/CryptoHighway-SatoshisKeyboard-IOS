//
//  SeferCekirdegi.swift
//  CryptoHighway
//
//  THE OUTBOUND (SEFER) — iOS tarafının SAF çekirdeği (2026-09-10 · 21.6).
//
//  Sefer LFA'nın ETRAFINA kurulur, İÇİNE değil. Bu dosya bilerek
//  BAĞIMLILIKSIZ: yalnız Foundation + oyuncu sayısının tek biçimleyicisi
//  `SKSayi` (K6 · I-K6-5; o da yalnız Foundation). Ne SwiftUI, ne ViewModel,
//  ne ağ.
//  Sunucudan gelen SAYIYI ve İZİ alır, ekranın vereceği HÜKMÜ döndürür.
//
//  ═══ ÜÇ KURAL — üçü de anayasadan ═══════════════════════════════════════════
//   1. iOS HİÇBİR P1X SAYISI ÜRETMEZ. Getiri sunucuda doğar
//      (`src/features/sefer/sefer.hesap.ts#seferGetirisi`); burası kırılımı
//      yalnız DOĞRULAR: parçalar toplamı yeniden üretmiyorsa kırılım
//      basılmaz, toplam basılır. Uydurma sayı ekrana çıkmaz.
//   2. YALNIZ KAZANILMIŞ PARÇA SEFERE GİRER. Kapı sunucudadır
//      (`kazanim.ts#kazanilmisMi` → `EARNED_*`); buradaki ön-eleme oyuncunun
//      kuralı ÇARPMADAN ÖNCE görmesi içindir ve FAIL-CLOSED'dur: bilinmeyen
//      ya da boş iz "kazanılmış" SAYILMAZ (kanıt uydurulmaz).
//   3. GERİ SAYIM YOK. Dönüş bir MUTLAK SAATTİR ("BACK AT 21:40"). Bu dosyada
//      Timer yok, TimelineView yok, saniyede yeniden çizen hiçbir şey yok —
//      hem sahte aciliyet yasağı hem ölçülmemiş kare maliyeti yasağı.
//
//  ⚠ HAREKET YOK. Tek bir animasyon satırı bulunmaz — hareket sözleşmesi
//    `ContentPacks/sefer/sefer-icerik.json` → `hareket` içinde yazılı ve yalnız
//    RDLMotion token'larını ya da MEVCUT host'ları (AchievementCelebrationHost ·
//    BalanceDeltaWatcher→RealizePop) kullanır.
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. Sefer bir ekran-dışı seçimdir (iki revert emsali).
//
//  ✅ PARK KALKTI (2026-09-12). 2026-09-10'da bu satırda bir uç-parkı damgası
//    duruyordu: sunucu hattı saf kuralı + içeriği + nöbeti indirmiş, UCU
//    indirmemişti ve uç yokken yüzeye bağlamak ÖLÜ VARIŞTIR. O gün kapalı üçü
//    bugün canlıya alındı:
//      · `Sefer` tablosu (migration + 0_baseline),
//      · `POST /sefer/gonder` · `GET /sefer/durum` · `POST /sefer/topla`,
//      · equip kilidi (`equipUserItem` seferdeki parçayı 422 ile reddeder).
//    Ödeme `applyMutationTx` üzerinden idempotenttir; kırılım GÖNDERİM anında
//    donar. Nöbet: `tests/sefer/sefer-yolu.test.ts` 6/6 + mutasyon 5/5, prod
//    doğrulaması `/sefer/durum` → 401 (kimliksiz) ve tablo canlı.
//    Yüzey: `Components/Sefer/SeferView.swift` (rota `.sefer`, giriş Profile).
//    ⚠ `sefer-icerik.json` `durum`/`yuzey` bu dosyayla BİRLİKTE değişir; nöbet
//      (`tools/numbers/sefer_icerik_guard.py` Y5) ikisinin ayrışmasını ölçer.
//
//  Sınav: `tools/sefer/sefer_cekirdek_sinav.swift` (nöbet her koşumda derler
//  ve çalıştırır; derlenmeyen çekirdek kanıt değildir).
//

import Foundation

// MARK: - Gönderim kapısı (yalnız kazanılmış parça)

/// Oyuncunun envanterindeki bir kopyanın sefere GİREBİLİR mi sorusunun
/// ön-elemesi. Karar sunucudadır; bu yalnız ekranın satırı devre dışı
/// bırakıp SEBEBİNİ yazması içindir.
enum SeferGonderimKapisi {
    /// Sunucunun `kazanim.ts#kazanilmisMi` kuralının aynası: iz `EARNED_` ile
    /// başlıyorsa kazanılmıştır. `nil` / boş / sözlük dışı → `false`.
    static func uygunMu(acquisition: String?) -> Bool {
        guard let iz = acquisition, !iz.isEmpty else { return false }
        return iz.hasPrefix("EARNED_")
    }

    /// Devre dışı satırın SEBEP cümlesinin Localizable anahtarı. Uygunsa `nil`.
    ///
    /// İki sebep, iki cümle — ikisi de gizlenmez:
    ///  · satın alınmış / abonelik hediyesi → `sefer.reject.bought`
    ///  · kökeni kayıtlı değil (UNKNOWN, nil, tanınmayan) → `sefer.reject.unknown`
    static func retAnahtari(acquisition: String?) -> String? {
        if uygunMu(acquisition: acquisition) { return nil }
        switch acquisition {
        case "PURCHASED_CASH", "PURCHASED_GOLD", "GRANT_SUB":
            return "sefer.reject.bought"
        default:
            return "sefer.reject.unknown"
        }
    }

    /// Server `para.rules.ts#PARA_BIRIMI_ITEM_KODLARI` — para birimi, `consumable`
    /// bayrağından BAĞIMSIZ tüketilir (Blok 410c; iki tohum GOLD'u çelişik yazar).
    static let paraBirimiKodlari: [String] = ["GOLD", "H2O"]

    /// Server `sefer.hesap.ts#seferNesneRedi`in aynası (KARAR 125; Blok 410c).
    /// Kazanım izinden AYRI sorulur. `nil` = teçhizat, yola çıkabilir.
    ///  · para birimi ya da `consumable` → `sefer.reject.spent` (SEFER_TUKETILIR)
    ///  · bir oyuna bağlı değil → `sefer.reject.notGear` (SEFER_TECHIZAT_DEGIL)
    static func nesneRetAnahtari(itemCode: String?, consumable: Bool, gameId: String?) -> String? {
        if let kod = itemCode, paraBirimiKodlari.contains(kod) { return "sefer.reject.spent" }
        if consumable { return "sefer.reject.spent" }
        if gameId == nil { return "sefer.reject.notGear" }
        return nil
    }

    /// Aday listesi tüketilen ve teçhizat olmayan eşyayı GÖSTERMEZ (KARAR 125 d);
    /// satın alınmış teçhizat ise listede kalır, devre dışı ve sebebiyle.
    static func adayGosterilir(itemCode: String?, consumable: Bool, gameId: String?) -> Bool { nesneRetAnahtari(itemCode: itemCode, consumable: consumable, gameId: gameId) == nil }
}

// MARK: - Kırılım (sunucudan gelir, burada yalnız doğrulanır)

/// Sunucunun `SeferKirilimi` arayüzünün birebir aynası (`sefer.hesap.ts`).
/// Tel anahtarları `CodingKeys`te — uç bağlanırken bu sözleşme aynen uygulanır.
/// Çarpanlar YÜZ TABANLI tam sayıdır (`200` = ×2,00).
///
/// ⚠ `saat` teli `saatSayisi` özelliğine iner (decode_sozlesme_guard): sunucuda
///   `saat` ADLI başka bir alan bölmeyle üretiliyor (season-chain) ve nöbet adı
///   depo geneli eşler. Seferin saati tam sayıdır (`Number.isInteger` kapısı,
///   4/8/12) — ad ayrıştırılır, tel anahtarı DEĞİŞMEZ.
struct SeferKirilimi: Decodable, Equatable {
    let temelSaatlikP1x: Int
    /// Tel: `saat` — sefer süresi, tam saat.
    let saatSayisi: Int
    /// `STANDARD` · `PARAGON` · `ANCIENT` · `PRIMAL_ANCIENT` (ItemTier ile aynı sözlük).
    let kademe: String
    let kademeYuz: Int
    let seriYuz: Int
    let siralamaYuz: Int
    let toplamP1x: Int

    enum CodingKeys: String, CodingKey {
        case temelSaatlikP1x, kademe, kademeYuz, seriYuz, siralamaYuz, toplamP1x
        case saatSayisi = "saat"
    }
}

enum SeferKirilimDogrulama {
    /// Sunucunun bölücüsü: üç yüz-tabanlı çarpan çarpıldığı için 100³.
    static let yuzBolen = 1_000_000

    /// Kırılım toplamı yeniden üretiyor mu? Tam sayı aritmetiği, tek `/`
    /// (sunucudaki tek `Math.floor`un aynası). Negatif ya da sıfır girdi
    /// tutarsızdır — sunucu böyle bir kırılım üretmez.
    static func tutarliMi(_ k: SeferKirilimi) -> Bool {
        guard k.temelSaatlikP1x > 0, k.saatSayisi > 0, k.kademeYuz > 0,
              k.seriYuz > 0, k.siralamaYuz > 0, k.toplamP1x >= 0 else { return false }
        let (a, t1) = k.temelSaatlikP1x.multipliedReportingOverflow(by: k.saatSayisi)
        let (b, t2) = a.multipliedReportingOverflow(by: k.kademeYuz)
        let (c, t3) = b.multipliedReportingOverflow(by: k.seriYuz)
        let (d, t4) = c.multipliedReportingOverflow(by: k.siralamaYuz)
        if t1 || t2 || t3 || t4 { return false }
        return d / yuzBolen == k.toplamP1x
    }

    /// Ekranın basacağı hâl: tutarlıysa kırılım + toplam; değilse YALNIZ toplam.
    /// Toplam banka gerçeğidir (sunucu yazdı); kırılım açıklamadır ve yanlış
    /// bir açıklama basılmaz.
    enum Sunum: Equatable {
        case kirilimla(SeferKirilimi)
        case yalnizToplam(Int)
    }

    static func sunum(_ k: SeferKirilimi) -> Sunum {
        tutarliMi(k) ? .kirilimla(k) : .yalnizToplam(k.toplamP1x)
    }
}

// MARK: - Çarpan metni (yüz tabanlı tam sayıdan)

enum SeferCarpanMetni {
    /// Çarpan (KARAR 62 c): sayı + sonda ASCII `x`, iki hane — `200` → EN
    /// "2.00x" · TR "2,00x" · `110` → "1.10x" · "1,10x" · `5` → "0.05x" ·
    /// "0,05x". Tek biçimleyici `SKSayi.carpan` (K6 · I-K6-5). `yuz / 100`
    /// iki haneye yuvarlanınca sapmaz: tam sayının yüzde biri bir çiftin en
    /// yakın değeridir, hiçbir zaman `…5` yarımına düşmez.
    static func carpan(_ yuz: Int, dil: SKParaDili) -> String {
        SKSayi.carpan(Double(yuz) / 100, dil: dil, hane: 2...2)
    }

    /// Dilsiz eski çarpan (`1.10x`; KARAR 62 c — önde `×` 10-08
    /// `carpan_glif_guard` ile sonda x'e döndü) — geçiş sarmalayıcısı: tam
    /// sayı iki basamağa BÖLÜNÜR, yuvarlanmaz. Çağıran
    /// `Components/Sefer/SeferView.swift` (I-K6-5 dışı) dilliye geçince
    /// I-K6-son siler.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")
    static func carpan(_ yuz: Int) -> String {
        let tam = yuz / 100
        let kalan = yuz % 100
        let kesir = kalan < 10 ? "0\(kalan)" : "\(kalan)"
        return "\(tam).\(kesir)x"
    }
}

// MARK: - Dönüş kartı (achievement host'a giden metin — sayı üretmez)

/// `AchievementUnlockPayload`a tek satırla eşlenen saf metin. Bu dosya
/// SwiftUI'yı bilmediği için payload'ın kendisini KURMAZ; alanlarını hazırlar.
struct SeferDonusKartiMetni: Equatable {
    let id: String
    /// Localizable anahtarı — üst şerit (`sefer.title`).
    let headerKey: String
    /// Localizable anahtarı — başlık (`sefer.returned.title`).
    let titleKey: String
    /// Kırılım satırı: "TIER 2.00x · STREAK 1.70x · RANK 1.50x" (TR "KADEME
    /// 2,00x · …"). Etiketler ve ayraç çağıranın dilinden gelir; sayılar sunucudan.
    let description: String
    /// RDL TOKEN ADI — `brandCyan`, mekanik aksan (kazanılmış-rozeti DEĞİL; altın
    /// burada yok). Çekirdek HEX TAŞIMAZ (kanon_hex_guard: palet hex'i Color.swift
    /// dışında ham yaşamaz); bağlama turu `Color.brandCyanHex` ile eşler.
    let categoryColorToken: String
    let icon: String
    /// Sefer bir kilometre taşı DEĞİLDİR: normal dwell, normal ses.
    let isMilestone: Bool
}

enum SeferDonusKarti {
    static let ikon = "arrow.uturn.backward.circle.fill"
    /// Renk elle yazılmaz, TOKEN'dan gelir (RDL). Altın (`brandGold`) burada OLAMAZ.
    static let mekanikAksanToken = "brandCyan"

    /// Etiketler dilden (çağıran `AppLocale.t("sefer.breakdown.tier")` vb. geçer).
    struct Etiketler: Equatable {
        let tier: String
        let streak: String
        let rank: String
    }

    static func kirilimSatiri(_ k: SeferKirilimi, etiketler e: Etiketler, dil: SKParaDili) -> String {
        "\(e.tier) \(SeferCarpanMetni.carpan(k.kademeYuz, dil: dil)) · "
            + "\(e.streak) \(SeferCarpanMetni.carpan(k.seriYuz, dil: dil)) · "
            + "\(e.rank) \(SeferCarpanMetni.carpan(k.siralamaYuz, dil: dil))"
    }

    /// Kart METNİ — kırılım tutarsızsa `nil`: tutarsız bir kırılım kutlanmaz,
    /// yalnız toplam (sonuç bloğu) basılır. Kart bir OLAYDIR, uydurma sayı taşımaz.
    static func metin(seferId: String, kirilim k: SeferKirilimi, etiketler e: Etiketler,
                      dil: SKParaDili) -> SeferDonusKartiMetni? {
        guard SeferKirilimDogrulama.tutarliMi(k) else { return nil }
        return SeferDonusKartiMetni(
            id: "sefer-\(seferId)",
            headerKey: "sefer.title",
            titleKey: "sefer.returned.title",
            description: kirilimSatiri(k, etiketler: e, dil: dil),
            categoryColorToken: mekanikAksanToken,
            icon: ikon,
            isMilestone: false
        )
    }
}

// MARK: - Dönüş saati (mutlak — geri sayım DEĞİL)

enum SeferDonusSaati {
    /// "BACK AT" satırının değeri. Aynı gün: "21:40"; başka gün: kısa tarih + saat.
    /// Bir kez yazılır; tıklamaz. `simdi` ve `takvim` dışarıdan gelir (sınanabilirlik).
    static func etiket(donus: Date, simdi: Date, takvim: Calendar, locale: Locale) -> String {
        let f = DateFormatter()
        f.calendar = takvim
        f.timeZone = takvim.timeZone
        f.locale = locale
        f.timeStyle = .short
        f.dateStyle = takvim.isDate(donus, inSameDayAs: simdi) ? .none : .short
        return f.string(from: donus)
    }

    /// Döndü mü — saat okuması DIŞARIDAN gelir; sunucunun `donduMu` kuralının aynası.
    static func donduMu(donus: Date, simdi: Date) -> Bool {
        simdi >= donus
    }
}
