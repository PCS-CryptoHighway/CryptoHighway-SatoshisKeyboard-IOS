//
//  SK24SaatDegisim.swift
//  CryptoHighway · X306 (TF 2017 öncesi, 2026-11-15)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Pro başlığında fiyat canlı akarken 24 saatlik değişim SABİT kalıyordu: üç karede üç farklı fiyat,
//  aynı tutar −$1.118,67 (`TF-2017-kanit/son-dogrulama-9497a97e/tr/50…`, `52…`, `59…`). Kaynak: tutar ve
//  yüzde CoinGecko `/market/tickers` kaydından (`MarketViewModel.loadTickerStats`, `start` başına bir
//  kez) yazılıyor, fiyat ise Binance tikinden saniyede birkaç kez. 1.3'te de aynı (ch-repos, aynı kod).
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  CoinGecko tanımı: `price_change_24h = current_price − 24 saat önceki fiyat`. O referans aynı kayıttan
//  türetilir (`referans = anlık − değişim`), gösterilen değişim = canlı − referans, yüzde = değişim / referans.
//  Uydurma yok: referans gelen kaydın kendi iki sayısıdır, canlı fiyat ekrandaki tiktir. Referans
//  kurulamıyorsa (değişim yok, anlık ≤ 0, referans ≤ 0, NaN, ∞) ya da canlı fiyat yoksa gelen sayılar aynen.
//  Saf blok: Foundation dışında bağımlılık yok (swiftc probe).
//
//  ═══ K163 (c)+(d) · REFERANS FİYATIN KAYNAĞINDAN (DERSLER KARAR 163, 2026-11-16) ═══════════════════════════
//  Canlı fiyat Binance'ten gelir; referans da oradan ve kayan pencereyle gelir: Server `/market/tickers` EKLEME alanları
//  `open24h` (Binance `ticker/24hr` `openPrice`) + `open24hAt` (pencerenin başı, ms) — ikisi birlikte var ya da yok.
//  Varsa referans = `open24h` (her okumada tazelenir → pencere kayar); Piyasa listesi de yüzdeyi aynı formülle
//  (`yuzde`, canlı ÷ open24h − 1) türetir → Pro başlığıyla AYNI sayı. Yoksa (Binance'te olmayan coin, eski Server,
//  Binance hatası) bugünkü hâl aynen: CoinGecko türetmesi (X306) ve listede CoinGecko yüzdesi.
//
//  Nöbet: tools/numbers/x306_24saat_degisim_guard.py (D davranış · R rol · K kaynak).
//

import Foundation

enum SK24SaatDegisim {
    struct Goruntu: Equatable {
        let degisim: Double
        let yuzde: Double
    }

    /// 24 saat önceki fiyat: gelen kaydın `anlik` fiyatı eksi `degisim`i. Kurulamıyorsa `nil`.
    static func referans(anlik: Double, degisim: Double?) -> Double? {
        guard let degisim, degisim.isFinite, anlik.isFinite, anlik > 0 else { return nil }
        let r = anlik - degisim
        return r.isFinite && r > 0 ? r : nil
    }

    /// K163 (c): Binance 24 sa açılışı — `open24h` + `open24hAt` ikisi birlikte ve geçerliyse açılış, değilse `nil`.
    static func binanceAcilis(_ acilis: Double?, _ acilisAn: Double?) -> Double? {
        guard let acilis, let acilisAn, acilis.isFinite, acilis > 0, acilisAn.isFinite, acilisAn > 0 else { return nil }
        return acilis
    }

    /// K163 (c)+(d): 24 sa referansı — Binance açılışı varsa o, yoksa CoinGecko kaydından (X306, bugünkü hâl).
    static func referans(acilis: Double?, acilisAn: Double?, anlik: Double, degisim: Double?) -> Double? {
        binanceAcilis(acilis, acilisAn) ?? referans(anlik: anlik, degisim: degisim)
    }

    /// K163 (c): liste yüzdesi — `goster` ile AYNI formül (Pro başlığıyla aynı sayı); referans ya da canlı yoksa gelen aynen.
    static func yuzde(referans: Double?, canli: Double, gelenYuzde: Double) -> Double {
        goster(referans: referans, canli: canli, gelenDegisim: 0, gelenYuzde: gelenYuzde).yuzde
    }

    /// X346 (KARAR 163 c+d): gösterilen yüzde GERÇEK mi — referans + canlı fiyattan türüyorsa (`goster`ın türetme kapısı)
    /// ya da sunucu yüzdeyi verdiyse evet; ikisi de yoksa ekrandaki `0` «bilinmiyor»dur → başlık «—», renksiz.
    static func bilinen(referans: Double?, canli: Double, gelenYuzdeVar: Bool) -> Bool {
        if let referans, referans.isFinite, referans > 0, canli.isFinite, canli > 0 { return true }
        return gelenYuzdeVar
    }

    /// Gösterilen değişim: referans + canlı fiyat varsa canlıdan türetilir, yoksa gelen sayılar aynen.
    static func goster(referans: Double?, canli: Double, gelenDegisim: Double, gelenYuzde: Double) -> Goruntu {
        guard let referans, referans.isFinite, referans > 0, canli.isFinite, canli > 0 else {
            return Goruntu(degisim: gelenDegisim, yuzde: gelenYuzde)
        }
        let d = canli - referans
        return Goruntu(degisim: d, yuzde: d / referans * 100)
    }
}

// MARK: - X353 · sembol değişimi (saf; `MarketViewModel.semboleGec` uygular, nöbet AYNEN koşar)

extension SK24SaatDegisim {
    /// Sembol değişiminde modelin YENİ girdileri. Bu işleve yalnız YENİ coinin depodaki kaydı girer: eski coinin fiyatı,
    /// referansı, yüzdesi imzada yoktur → yeni coinin altına sızamaz (X353: BTC → ETH'de eski fiyat ÷ yeni referans).
    struct SembolGecisi: Equatable {
        /// Yeni coinin depodaki fiyatı; yoksa / geçersizse 0 (→ «—», grafiğin ilk boyaması yazabilir).
        let fiyat: Double
        /// Yeni coinin depodaki Binance açılışı; yoksa `nil`.
        let referans: Double?
        /// Açılış yokken depodaki yüzde (arama satırının bastığı sayı); açılış varken `nil` (yüzde referanstan türer).
        let depodanYuzde: Double?

        var binance: Bool { referans != nil }
        /// Bu girdilerle ekranın göstereceği sayı (bağlayıcının aynısı: `goster` + `bilinen`).
        var goruntu: Goruntu { SK24SaatDegisim.goster(referans: referans, canli: fiyat, gelenDegisim: 0, gelenYuzde: depodanYuzde ?? 0) }
        var bilinen: Bool { SK24SaatDegisim.bilinen(referans: referans, canli: fiyat, gelenYuzdeVar: depodanYuzde != nil) }
    }

    static func sembolGecisi(depoFiyati: Double?, depoAcilisi: Double?, depoYuzdesi: Double?) -> SembolGecisi {
        let fiyat = depoFiyati.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0
        let referans = depoAcilisi.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
        let depodan = referans == nil ? depoYuzdesi.flatMap { $0.isFinite ? $0 : nil } : nil
        return SembolGecisi(fiyat: fiyat, referans: referans, depodanYuzde: depodan)
    }
}

// MARK: - X358 · bırakılan açılış (saf; `MarketViewModel.bayatAcilisiBirak` uygular, nöbet AYNEN koşar)

extension SK24SaatDegisim {
    /// Depo yaşlanan Binance açılışını bırakınca (X350, 120 sn) başlığın YENİ girdileri. Satır o an depodaki yüzdeyi basar
    /// (son gelen CoinGecko yüzdesi); başlık da yalnız o kaydı okur → referans yok, yüzde depodan, depoda yoksa bilinmiyor.
    /// Başlığın kendi son CoinGecko referansı imzada yok: son `start`tan beri yaşlanır, satırla iki sayı verirdi (denetim
    /// tur 10 delta 1; KARAR 163: liste = Piyasa başlığı = Pro başlığı).
    static func acilisBirakilinca(canli: Double, depoYuzdesi: Double?) -> SembolGecisi {
        sembolGecisi(depoFiyati: canli, depoAcilisi: nil, depoYuzdesi: depoYuzdesi)
    }
}

// MARK: - X358 tur 13 delta D1 · Piyasa'ya dönüşte sembol (saf; `MarketViewModel.start` + `Market.handleOnAppear` uygular)

/// Ortak piyasa modelinin sembolü. Pro sembolü değiştirir; Fun › Piyasa aşağı kaydırılmışken (grafik bölümü tembel listede
/// görünmüyor, `.task` koşmaz) Pro'dan dönülünce model Pro'nun coininde kalıyordu: Piyasa başlığı Pro coininin yüzdesini
/// (ve limit alanı fiyatını) Piyasa coininin ADIYLA basıyordu. Dönüşte sembol farklıysa Piyasa kendi sembolüyle `start` der.
enum SKPiyasaSembolu {
    /// `BTCUSDT` / `BTCUSD` / `BTCP1X` → `BTC` (modelin tek temizleme kuralı).
    static func temiz(_ s: String) -> String {
        s.replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")
            .replacingOccurrences(of: "P1X", with: "")
    }

    /// Dönüşte model yeniden başlatılmalı mı: modelin sembolü ekranınkinden farklı.
    static func donusteBaslar(model: String, ekran: String) -> Bool { temiz(model) != temiz(ekran) }
}

// MARK: - X358 tur 13 § 1 · yoklamanın görünürlüğü (saf; `MarketViewModel` tutar, nöbet AYNEN koşar)

/// Açılış yaşı yoklamasının GÖRÜNÜRLÜK bayrağı — grafik isteğinden AYRI. Fun › Piyasa'nın grafik bölümü tembel listede
/// (`Market.swift` `LazyVStack`): oyuncu Pozisyonlar'a kaydırıp alt sayfaya gidip dönünce bölümün `.task`ı koşmaz,
/// `start` yeniden çağrılmaz; yoklama `isStarted`a bağlıyken orada dururdu (açılış yaşlanmaz, yüzde bayat). Ekran
/// kendi adıyla yazar (`onAppear` açar, `onDisappear` kapar); grafik görünür olsun olmasın, ekran görünürken yoklanır.
struct SKYoklamaGorunurlugu: Equatable {
    private(set) var ekranlar: Set<String> = []
    var acik: Bool { !ekranlar.isEmpty }

    /// Ekranın görünürlüğünü yazar; açık hâl değiştiyse `true`.
    mutating func yaz(_ ekran: String, gorunur: Bool) -> Bool {
        let once = acik
        if gorunur { ekranlar.insert(ekran) } else { ekranlar.remove(ekran) }
        return once != acik
    }
}

// MARK: - X350 · açılışın yaşı (saf; `PriceStore` bu defteri tutar, nöbet AYNEN koşar)

/// Depodaki Binance 24 sa açılışlarının defteri.
///
/// ═══ NEDEN ═══ Server `/market/tickers`ta Binance'i en çok 1,5 sn bekler; geç kalan okumada `open24h` YOK (X350). İlk
/// onarım alansız okumada bilinen açılışı TUTTU — ama süresiz: Fun › Piyasa'da (yoklama kapalı) seyrek okumaların hepsi
/// alansız kalınca açılış oturum başında donuyordu (3 saatlik açılışla «+%5,00», gerçek «+%1,94»; denetim tur 10 § 1).
/// «24 sa» etiketi kayan pencere ister (KARAR 163 c: «her okumada tazeler · pencere kayar»).
///
/// ═══ YAŞ ═══ Kaydın yaşı = şimdi − o `open24hAt`in İSTEMCİDE ilk görüldüğü an. Cihaz saatiyle Binance saati
/// karşılaştırılmaz (saat kayması yaşı bozmasın); sunucunun aynı önbellek kaydını yeniden vermesi (aynı `open24hAt`)
/// yaşı TAZELEMEZ — yalnız yeni pencere başı tazeler.
///
/// ═══ SINIRLAR (ikisi de sunucunun kendi tazeleme aralığından) ═══
///  · `sunucuTazelemeSn` = 60 — Server `ACILIS24_OMRU_MS` (`acilis24.ts:29`): sunucu bir açılışı en çok 60 sn tutar,
///    sonra Binance'ten yeniler. Bundan eski kayıt sunucunun artık vermeyeceği kayıttır → alansız yanıt YENİDEN OKUTUR
///    («sonraki okuma alır», `acilis24.ts:18-19`) ve yoklama kapalıyken okuma istenir.
///  · `yasSiniriSn` = 2 × 60 — bir tur gecikme sunucunun kendi kuralıyla «geç okuma»dır; İKİ tur dolduysa sunucu bir tam
///    tazeleme turu boyunca açılış verememiştir → KARAR 163 (d) «alan yoksa istemci bugünkü hâle düşer»: kayıt BIRAKILIR
///    (liste CoinGecko yüzdesine, başlık CoinGecko türetmesine — ikisi birlikte).
struct SK24SaatAcilisDefteri {
    static let sunucuTazelemeSn: TimeInterval = 60
    static let yasSiniriSn: TimeInterval = 2 * sunucuTazelemeSn

    struct Kayit: Equatable {
        /// Binance `openTime` (ms): pencerenin başı — kaydın kimliği.
        let pencereBasi: Double
        /// Bu pencere başının istemcide ilk görüldüğü an (sn, epoch).
        let gorulme: TimeInterval
    }

    /// Sembol → açılış fiyatı (sıcak yol bunu okur; yalnız sınırı aşmamış kayıtlar).
    private(set) var fiyatlar: [String: Double] = [:]
    private(set) var kayitlar: [String: Kayit] = [:]
    /// Yaşı sınırı aştığı için bırakılmış, henüz geri gelmemiş semboller (okuma isteği sürsün diye).
    private(set) var birakilanlar: Set<String> = []

    /// Bir okumadaki açılışı yazar; değiştiyse `true`. Alan yoksa (`nil`) bilinen kayıt KALIR (yaşlanmaya devam eder).
    /// Aynı ya da daha eski pencere başı yaşı tazelemez.
    mutating func yaz(_ sembol: String, acilis: Double?, pencereBasi: Double?, simdi: TimeInterval) -> Bool {
        guard let acilis, let pencereBasi, acilis.isFinite, acilis > 0, pencereBasi.isFinite, pencereBasi > 0 else { return false }
        if let var_ = kayitlar[sembol], pencereBasi <= var_.pencereBasi { return false }
        fiyatlar[sembol] = acilis
        kayitlar[sembol] = Kayit(pencereBasi: pencereBasi, gorulme: simdi)
        birakilanlar.remove(sembol)
        return true
    }

    /// Kaydın yaşı (sn); kayıt yoksa `nil`.
    func yas(_ sembol: String, simdi: TimeInterval) -> TimeInterval? { kayitlar[sembol].map { simdi - $0.gorulme } }

    /// Alansız yanıt bu sembol için yeniden okutur mu: açılış hiç yok ya da sunucunun bir tazeleme turundan eski.
    func tazelenmeli(_ sembol: String, simdi: TimeInterval) -> Bool {
        yas(sembol, simdi: simdi).map { $0 > Self.sunucuTazelemeSn } ?? true
    }

    /// Defter okuma istiyor mu: bir tazeleme turundan eski kayıt ya da bırakılıp geri gelmemiş sembol var.
    func okumaIster(simdi: TimeInterval) -> Bool {
        !birakilanlar.isEmpty || kayitlar.values.contains { simdi - $0.gorulme > Self.sunucuTazelemeSn }
    }

    /// Yaş sınırını aşan kayıtları bırakır; bırakılan semboller (çoğu çağrıda boş).
    mutating func yaslananlariBirak(simdi: TimeInterval) -> [String] {
        var giden: [String] = []
        for (sembol, kayit) in kayitlar where simdi - kayit.gorulme > Self.yasSiniriSn { giden.append(sembol) }
        for sembol in giden {
            kayitlar[sembol] = nil
            fiyatlar[sembol] = nil
            birakilanlar.insert(sembol)
        }
        return giden
    }
}
