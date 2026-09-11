//
//  DayLedgerKaynak.swift
//  CryptoHighway
//
//  GÜN DEFTERİNİN VERİ KAPISI — on iki satır tek yerden doğar (2026-09-11).
//
//  ═══ NİYE AYRI DOSYA ══════════════════════════════════════════════════════
//  `DayLedgerView` bir ÇİZİCİDİR: hesap yapmaz, veri kaynağı bilmez.
//  Satırların KİMLİĞİ ve ADRESİ ise içeriğin kararıdır
//  (`ContentPacks/gun-defteri/gun-defteri-icerik.json` → `satirlar`). İkisini
//  aynı dosyaya koymak, bir gün tablonun ekranda düzeltilip içerikte
//  düzeltilmemesi demekti — kural iki yerde duramaz.
//
//  ═══ SATIRLAR İÇERİĞİN AYNASI ════════════════════════════════════════════
//  Aşağıdaki on iki tanım `satirlar[*]` ile BİREBİRDİR: kimlik · ritim ·
//  bayraklar · kotaVar. Bir satır değişecekse ÖNCE içerik paketinde değişir.
//
//  ═══ SUNUCU SUSUYORSA SATIR ÇİZİLMEZ ══════════════════════════════════════
//  Hiçbir sayı burada UYDURULMAZ. Sunucu bir alanı göndermediyse okuma `.yok`
//  olur ve çekirdek satırı GİZLER — elle yazılmış bir tavana ASLA düşülmez.
//  Yanlış sayı gösteren bir satır, hiç satır olmamasından kötüdür.
//
//  ═══ KOTA BİR OLAY SAYAR, PUAN DEĞİL ═════════════════════════════════════
//  `dailyCap` olay sayar. ×2 penceresinde her olay iki kat ÖDER ama tavan
//  yerinde durur (`DayLedgerReading.tavanDegisirMi` → daima false). Bu, para
//  etiğinin ölçülebilir yarısıdır: çarpan satın alınsa bile tavanı oynatmaz.
//
import Foundation

enum DayLedgerKaynak {
    // MARK: - Satır tablosu (içeriğin aynası)

    /// Defterin on iki satırı, çizim SIRASIYLA. Sıra üslup değil karar:
    /// GÜN → HAFTA → SEZON → KALICI. En hızlı dönen saat en üstte durur;
    /// hiç dönmeyen katman en altta, çünkü son söz onundur.
    static let satirlar: [DayLedgerSatir] = [
        .init(kimlik: "gun.zincir", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.zincir", bayraklar: [], kotaVar: true),
        .init(kimlik: "gun.hxp.giris", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.hxp.giris", bayraklar: ["SEASON_ENABLED"], kotaVar: true),
        .init(kimlik: "gun.hxp.omegatsu", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.hxp.omegatsu", bayraklar: ["SEASON_ENABLED"], kotaVar: true),
        .init(kimlik: "gun.hxp.dusus", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.hxp.dusus", bayraklar: ["SEASON_ENABLED"], kotaVar: true),
        .init(kimlik: "gun.hxp.takas", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.hxp.takas", bayraklar: ["SEASON_ENABLED"], kotaVar: true),
        .init(kimlik: "gun.hxp.arena", ritim: .gun,
              adAnahtari: "dayLedger.row.gun.hxp.arena",
              bayraklar: ["SEASON_ENABLED", "FIGHTARENA_ENABLED"], kotaVar: true),
        .init(kimlik: "hafta.siralama", ritim: .hafta,
              adAnahtari: "dayLedger.row.hafta.siralama", bayraklar: [], kotaVar: false),
        .init(kimlik: "sezon.serit", ritim: .sezon,
              adAnahtari: "dayLedger.row.sezon.serit", bayraklar: ["SEASON_ENABLED"], kotaVar: false),
        .init(kimlik: "kalici.enUzunSeri", ritim: .kalici,
              adAnahtari: "dayLedger.row.kalici.enUzunSeri", bayraklar: [], kotaVar: false),
        .init(kimlik: "kalici.enUzunZincir", ritim: .kalici,
              adAnahtari: "dayLedger.row.kalici.enUzunZincir", bayraklar: [], kotaVar: false),
        .init(kimlik: "kalici.enYuksekAps", ritim: .kalici,
              adAnahtari: "dayLedger.row.kalici.enYuksekAps", bayraklar: [], kotaVar: false),
        .init(kimlik: "kalici.muhurler", ritim: .kalici,
              adAnahtari: "dayLedger.row.kalici.muhurler", bayraklar: [], kotaVar: false),
    ]

    /// HXP satırlarının sunucu metriğine karşılığı — `SeasonQuotaDTO.metric`.
    /// Bu eşleme sunucunun `XP_CONFIG` adlarıdır; istemci ad UYDURMAZ.
    static let hxpMetrigi: [String: String] = [
        "gun.hxp.giris": "LOGIN",
        "gun.hxp.omegatsu": "OMEGATSU_COMPLETE",
        "gun.hxp.dusus": "LFA_DROP",
        "gun.hxp.takas": "TRADE_COMPLETE",
        "gun.hxp.arena": "FIGHTARENA_BOUT",
    ]

    // MARK: - Çizilecek satır

    /// Bir satırın ekrandaki hâli: kimliği, adı ve okuması. Okuma `.yok` ise
    /// bu tip HİÇ üretilmez — gizlemenin kararı çekirdektedir.
    struct Cizilecek: Identifiable, Equatable {
        let satir: DayLedgerSatir
        let okuma: DayLedgerOkuma
        var id: String { satir.kimlik }
    }

    // MARK: - Girdi

    /// Sunucudan okunan ham girdiler. HİÇBİRİ ZORUNLU DEĞİL: gelmeyen alan
    /// `nil` kalır ve satır çizilmez. `nil` ile `0` burada AYRI şeylerdir —
    /// biri "sunucu susuyor", öteki "bugün hiç yapmadın".
    struct Girdi {
        var gunlukZincir: Int?
        var gunlukZincirHedefi: Int?
        var hxpKotalari: [SeasonQuotaDTO]
        var haftalikSira: Int?
        var sezonKademesi: Int?
        var enUzunSeri: Int?
        var enUzunZincir: Int?
        var enYuksekAps: Int?
        var muhurSayisi: Int?
        var acikBayraklar: Set<String>

        init(gunlukZincir: Int? = nil,
             gunlukZincirHedefi: Int? = nil,
             hxpKotalari: [SeasonQuotaDTO] = [],
             haftalikSira: Int? = nil,
             sezonKademesi: Int? = nil,
             enUzunSeri: Int? = nil,
             enUzunZincir: Int? = nil,
             enYuksekAps: Int? = nil,
             muhurSayisi: Int? = nil,
             acikBayraklar: Set<String> = []) {
            self.gunlukZincir = gunlukZincir
            self.gunlukZincirHedefi = gunlukZincirHedefi
            self.hxpKotalari = hxpKotalari
            self.haftalikSira = haftalikSira
            self.sezonKademesi = sezonKademesi
            self.enUzunSeri = enUzunSeri
            self.enUzunZincir = enUzunZincir
            self.enYuksekAps = enYuksekAps
            self.muhurSayisi = muhurSayisi
            self.acikBayraklar = acikBayraklar
        }
    }

    // MARK: - Okuma

    /// Bir satırın okumasını girdiden türetir. Kota satırları `DayLedgerKota`
    /// üstünden, düz satırlar tek sayı üstünden geçer; ikisinin de kırpma ve
    /// `nil` kararı ÇEKİRDEKTEDİR.
    static func okuma(_ satir: DayLedgerSatir, girdi: Girdi) -> DayLedgerOkuma {
        switch satir.kimlik {
        case "gun.zincir":
            guard let simdi = girdi.gunlukZincir, let hedef = girdi.gunlukZincirHedefi, hedef > 0 else {
                return .yok
            }
            return DayLedgerReading.okuma(kota: DayLedgerKota(
                metric: "DAILY_CHAIN", dailyCap: hedef, used: simdi,
                remaining: max(0, hedef - simdi)))
        case "hafta.siralama":
            return DayLedgerReading.okuma(duzDeger: girdi.haftalikSira)
        case "sezon.serit":
            return DayLedgerReading.okuma(duzDeger: girdi.sezonKademesi)
        case "kalici.enUzunSeri":
            return DayLedgerReading.okuma(duzDeger: girdi.enUzunSeri)
        case "kalici.enUzunZincir":
            return DayLedgerReading.okuma(duzDeger: girdi.enUzunZincir)
        case "kalici.enYuksekAps":
            return DayLedgerReading.okuma(duzDeger: girdi.enYuksekAps)
        case "kalici.muhurler":
            return DayLedgerReading.okuma(duzDeger: girdi.muhurSayisi)
        default:
            // HXP satırları: sunucunun kota tablosundan METRİK adıyla bulunur.
            // Tablo hiç gelmediyse (arşiv sezonu · eski sunucu) satır çizilmez.
            guard let metrik = hxpMetrigi[satir.kimlik],
                  let kota = girdi.hxpKotalari.first(where: { $0.metric == metrik }) else {
                return .yok
            }
            return DayLedgerReading.okuma(kota: DayLedgerKota(
                metric: kota.metric, dailyCap: kota.dailyCap,
                used: kota.used, remaining: kota.remaining))
        }
    }

    /// Çizilecek satırların TAMAMI, sırayla. Gizlenen satır listeye HİÇ
    /// girmez — soluk/kilitli bir satır "burada bir şey var ama sana yok"
    /// der; oysa gerçek şu ki o satırın sayısı YOK.
    static func cizilecekler(_ girdi: Girdi) -> [Cizilecek] {
        satirlar.compactMap { satir in
            let okuma = okuma(satir, girdi: girdi)
            switch DayLedgerReading.satirDurumu(satir, acikBayraklar: girdi.acikBayraklar, okuma: okuma) {
            case .ciz(let o): return Cizilecek(satir: satir, okuma: o)
            case .gizle: return nil
            }
        }
    }

    /// Bir ritimdeki çizilecek satırlar. Boş dönen ritim BAŞLIK DA BASMAZ —
    /// içi boş bir başlık, olmayan bir katmanı varmış gibi gösterirdi.
    static func cizilecekler(_ girdi: Girdi, ritim: DayLedgerRitim) -> [Cizilecek] {
        cizilecekler(girdi).filter { $0.satir.ritim == ritim }
    }
}
