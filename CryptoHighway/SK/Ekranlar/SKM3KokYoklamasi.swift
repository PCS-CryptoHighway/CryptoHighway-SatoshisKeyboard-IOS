//
//  SKM3KokYoklamasi.swift
//  CryptoHighway · Satoshi's Keyboard · boş kökün GERÇEK durumu (TF 2009 K1)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════
//  TF 2009 ön kontrolü (2026-10-03, K1): `SKM3KokIskeleti.durum` varsayılanı
//  `.offline`tı ve dokuz kökün hiçbiri durum vermiyordu → sunucu açıkken,
//  hiç istek atılmadan "ÇEVRİMDIŞI · BAĞLI DEĞİL" yazılıyordu. Plan §0.3
//  *"her şey gerçek"*: OFFLINE yalnız bağlantı gerçekten yoksa söylenir.
//
//  Her kök kendi modülünün okuma ucuna TEK GET atar; cevap beş hâle iner:
//    · istek atılamaz (adres/oturum yok) ya da ağ/5xx    → `.offline`
//    · 404 (modül bayrağı ya da SK kapısı kapalı)       → `.kapali`
//    · 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED`
//      (sunucu cevap verdi, hesap bağla, Blok 210)      → `.hesap`
//    · 200, modülün asıl listesi boş                     → `.bos`
//    · 200, kayıt var                                    → `.acik`
//  Cevap gelene dek `.soruluyor`. Yoklama döngüsü YOK (açılışta bir kez).
//
//  Cevap şekli `SKHamJSON` ile okunur: alan adı değişse bile çözüm düşmez,
//  yalnız "kayıt var mı" sorusu bilinen alanlardan cevaplanır. Çözülemeyen
//  200 cevabı "sunucu cevap verdi" demektir — offline DEĞİL → `.acik`.
//

import Foundation

/// Kökün sorduğu uç ve "kayıt var mı" kuralı. Uçlar Server `sk.kimlikli.route`
/// altındadır (kimlikli, `skModulKapisi` kapalıysa 404).
enum SKM3KokUcu: CaseIterable {
    /// SK INVENTORY — `GET /sk/keyboard/equipped` (klavyeler; SK_TERMINAL_KLAVYE_ENABLED).
    case envanter
    /// LEGEND — `GET /sk/legend` (SK_LEGEND_ENABLED).
    case legend
    /// COUNCIL — `GET /sk/council` (SK_LEGEND_ENABLED).
    case council
    /// VOTE — `GET /sk/vote` (SK_LEGEND_ENABLED).
    case vote
    /// HALL OF CHAMPIONS — `GET /sk/hall` (SK_LEGEND_ENABLED).
    case hall
    /// BOARDS — `GET /sk/boards/me` (SK_CUTOFF_ENABLED).
    case boards
    /// INVITE & GIFT — `GET /sk/invite` + `GET /sk/gifts` (SK_INVITES_ENABLED · SK_GIFTS_ENABLED).
    case davetHediye
    /// TRANSPARENCY — `GET /sk/transparency` (SK_TRANSPARENCY_ENABLED).
    case seffaflik
    /// ALERTS — `GET /sk/agent` (SK_AJAN_ENABLED).
    case uyarilar

    var yollar: [String] {
        switch self {
        case .envanter: return ["/sk/keyboard/equipped"]
        case .legend: return ["/sk/legend"]
        case .council: return ["/sk/council"]
        case .vote: return ["/sk/vote"]
        case .hall: return ["/sk/hall"]
        case .boards: return ["/sk/boards/me"]
        case .davetHediye: return ["/sk/invite", "/sk/gifts"]
        case .seffaflik: return ["/sk/transparency"]
        case .uyarilar: return ["/sk/agent"]
        }
    }

    /// 200 cevabında kayıt var mı (Server cevap şekli, route açıklamaları).
    func kayitVar(_ j: SKHamJSON) -> Bool {
        switch self {
        case .envanter: return j["keyboards"].adet > 0 || !j["equipped"].bos
        case .legend: return !j["keeper"].bos || j["record"].adet > 0
        case .council: return (j["filled"].sayi ?? 0) > 0
        case .vote: return j["proposals"].adet > 0
        case .hall: return j["seasons"].dizi.contains { $0["champions"].adet > 0 }
        case .boards: return j["lanes"].dizi.contains { ($0["players"].sayi ?? 0) > 0 }
        case .davetHediye:
            return j["invites"].adet > 0 || !j["invitedBy"].bos
                || j["sent"].adet > 0 || j["received"].adet > 0
        case .seffaflik: return j["days"].adet > 0 || j["today"]["trace"].adet > 0
        case .uyarilar: return j["watches"].adet > 0 || j["conditions"].adet > 0
        }
    }
}

/// Sınıflama — saf, sınanabilir.
enum SKM3KokSiniflama {
    /// Tek ucun cevabı → hâl. Çözülemeyen 200 "sunucu cevap verdi" demektir.
    static func durum(_ cevap: Result<SKHamJSON, Error>, uc: SKM3KokUcu) -> SKM3KokDurumu {
        switch cevap {
        case .success(let j): return uc.kayitVar(j) ? .acik : .bos
        case .failure(APIError.server(let status, _)) where status == 404: return .kapali
        case .failure(let e) where hesapIster(e): return .hesap
        case .failure(APIError.decoding): return .acik
        // 429: sunucu sınırladı, istek işlenmedi — ret değil, bekleme (`.sinirli`).
        case .failure(APIError.server(let status, _)) where status == 429: return .sinirli
        // Tanınmayan 4xx: sunucu cevap verdi, isteği kabul etmedi — OFFLINE yalan (KARAR 97; 4xx-satiri-3).
        case .failure(APIError.server(let status, _)) where (400...499).contains(status): return .istekReddi
        case .failure: return .offline
        }
    }

    /// Sunucu "önce hesabını bağla" dedi mi (Blok 210): 401 · 409
    /// `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED`. Bağlantı VAR, modül
    /// AÇIK — OFFLINE de "açık değil" de yalan olur. Ortak sınıflama: Train,
    /// BOARDS tahtası, kesim kayıtları ve ilerleme aynı kuralı buradan okur.
    static func hesapIster(_ e: Error) -> Bool {
        guard let api = e as? APIError, case .server(let status, _) = api else { return false }
        switch (status, api.backendCode) {
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return true
        default: return false
        }
    }

    /// Çok uçlu kök (Invite & Gift): biri kayıt verdiyse açık; biri cevap
    /// verdi ama boşsa boş; biri hesap istediyse hesap (sunucu cevap verdi,
    /// oyuncunun yapacağı iş belli); biri isteği reddettiyse ret (bağlantı VAR —
    /// 4xx-satiri-3 iniş d1: dokuz M3 kökü buradan geçer, OFFLINE yalan olur);
    /// biri sınırlandıysa sınırlı (ret kalıcıdır, bekleme geçicidir: ret önce gelir — beklemek reddi düzeltmez);
    /// hepsi 404 ise kapalı; aksi hâlde offline.
    static func birlestir(_ parcalar: [SKM3KokDurumu]) -> SKM3KokDurumu {
        if parcalar.contains(.acik) { return .acik }
        if parcalar.contains(.bos) { return .bos }
        if parcalar.contains(.hesap) { return .hesap }
        if parcalar.contains(.istekReddi) { return .istekReddi }
        if parcalar.contains(.sinirli) { return .sinirli }
        if !parcalar.isEmpty && parcalar.allSatisfy({ $0 == .kapali }) { return .kapali }
        return .offline
    }
}

@MainActor
@Observable
final class SKM3KokYoklamasi {
    @ObservationIgnored let uc: SKM3KokUcu
    private(set) var durum: SKM3KokDurumu = .soruluyor
    @ObservationIgnored private let client = APIClient()

    init(_ uc: SKM3KokUcu) { self.uc = uc }

    /// Açılışta bir kez (kök `.task`). Önceki cevap varsa yeni cevap gelene
    /// dek o kalır — "soruluyor"a geri düşmez. 429'da bir dakika sonra TEK
    /// yeniden sorma (`SKSinirliYenidenSorma`; dokuz kök + BOARDS buradan geçer).
    func yokla() async {
        await sorBirKez()
        await SKSinirliYenidenSorma.birKez({ durum == .sinirli }) { await sorBirKez() }
    }

    private func sorBirKez() async {
        guard SKM3Istemci.istenebilir else { durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        var parcalar: [SKM3KokDurumu] = []
        for yol in uc.yollar {
            parcalar.append(SKM3KokSiniflama.durum(await sor(yol), uc: uc))
        }
        // X133: görevi iptal edilen yoklama bir şey öğrenmedi (iptal `.failure` olur, OFFLINE'a düşerdi) — hâle dokunmaz;
        // görünüm dönünce `.task` yeniden sorar.
        if Task.isCancelled { return }
        durum = SKM3KokSiniflama.birlestir(parcalar)
    }

    /// Hata yutulmaz: `Result` olarak sınıflamaya taşınır.
    private func sor(_ yol: String) async -> Result<SKHamJSON, Error> {
        do { return .success(try await SKM3Istemci.al(yol, client: client)) }
        catch { return .failure(error) }
    }
}

// MARK: - Ham JSON

/// Her JSON'u çözen ağaç: şekil bilinmese de çözüm düşmez.
enum SKHamJSON: Decodable {
    case nesne([String: SKHamJSON])
    case dizi([SKHamJSON])
    case sayi(Double)
    case metin(String)
    case mantik(Bool)
    case yok

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .yok }
        else if let b = try? c.decode(Bool.self) { self = .mantik(b) }
        else if let n = try? c.decode(Double.self) { self = .sayi(n) }
        else if let s = try? c.decode(String.self) { self = .metin(s) }
        else if let a = try? c.decode([SKHamJSON].self) { self = .dizi(a) }
        else if let o = try? c.decode([String: SKHamJSON].self) { self = .nesne(o) }
        else { self = .yok }
    }

    subscript(_ anahtar: String) -> SKHamJSON {
        if case .nesne(let o) = self { return o[anahtar] ?? .yok }
        return .yok
    }

    var dizi: [SKHamJSON] {
        if case .dizi(let a) = self { return a }
        return []
    }

    var adet: Int { dizi.count }

    var sayi: Double? {
        if case .sayi(let n) = self { return n }
        return nil
    }

    var bos: Bool {
        if case .yok = self { return true }
        return false
    }
}
