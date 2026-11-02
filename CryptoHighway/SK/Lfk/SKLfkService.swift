//
//  SKLfkService.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · `sk-lfk` sunucu köprüsü (I5-a · D9)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  LFK'nın TEK sunucu köprüsü: LASER koşusu, LFK eşyaları ve (D9 ile I5-b'den
//  inen) LSA odak seansı. Para değiştiren her sayı sunucudan gelir (§4.6).
//
//    GET  /sk/lfk/me                         → eşyalar · donanım · son koşular · açık koşu/seans · kurul · forge
//    POST /sk/lfk/laser/start                → tohum (açık koşu varsa onu döndürür, `resumed`)
//    POST /sk/lfk/laser/finish               → vuruş defteri → sunucu YENİDEN OYNAR; 422 = VOID
//    POST /sk/lfk/items/:id/equip            → {equipped} → {item, loadout}
//    POST /sk/lfk/items/:id/plus · /reforge  → {attemptId} → M2 zarıyla deneme (S5-a′; eski sunucu 409 FORGE_NOT_OPEN)
//    GET  /sk/lfk/items/:id/forge-log        → eşyanın son 20 denemesi (adalet kaydı)
//    POST /sk/lfk/focus/start                → {durationS, market, clientKey} → seans
//    GET  /sk/lfk/focus/:id                  → seansın hâli; vade geldiyse sunucu bitirir
//    POST /sk/lfk/focus/:id/power            → Lock-on · Lucky Strike (eşya başına bir kez)
//    POST /sk/lfk/focus/:id/end              → erken bitiş (idempotent; fiyat yoksa 409 MARKET_OFFLINE)
//    GET  /sk/terminal/markets               → coin listesi + besleme hâli (OKUNUR)
//    POST /sk/terminal/positions  + matchId  → maç bankrolundan açılış
//    POST /sk/terminal/positions/:id/close   → kapanış karnesi (ödeme maç nakdine)
//
//  ═══ D9 (M4 notu §9) ═════════════════════════════════════════════════════
//  I5-b'nin `SKLsaService`i buraya indi: uçlar, gövdeler, hata eşlemesi ve
//  metin anahtarları BİREBİR (LSA davranışı değişmedi). LSA eski adlarıyla
//  çağırır (`SK/Lsa/SKLsaService.swift` takma adları). Terminalin servisine
//  (`SKTerminalServisi`) YAZILMAZ; DTO tipleri oradan OKUNUR.
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Adres/oturum yoksa ağa çıkılmaz → OFFLINE. 404 = bayrak kapalı → "bu
//  sunucuda açık değil". Hiçbir hata sonuç uydurmaz; koşu ve seans sonucu
//  yalnız sunucunundur. Sunucunun hata zarfı yalnız `code` taşır (VOID
//  nedeni istemciye gelmez) — ekran nedeni uydurmaz, "doğrulanamadı" der.
//

import Foundation

// MARK: - Hata (dürüst tek satır)

enum SKLfkHatasi: Error, Equatable {
    // ── LSA (I5-b; anahtarlar aynen) ──
    case fiyatYok          // 409 MARKET_OFFLINE · PRICE_OFFLINE
    case seansAcik         // 409 FOCUS_OPEN
    case bataryaYok        // 409 NO_BATTERY
    case bakiyeYok         // 409/402 NO_FUNDS
    case seansBitti        // 409 SESSION_ENDED · MATCH_ENDED
    case gucKullanildi     // 409 POWER_USED
    case pozisyonAcik      // 409 POSITION_OPEN
    case durumDegisti      // 409 POSITION_STATE_CHANGED (gözcü önce kapattı)
    case hesapGerekli      // 409 ACCOUNT_REQUIRED · 401
    case modulKapali       // 404 (bayrak kapalı)
    case ulasilamadi       // ağ · bilinmeyen
    case sinirli           // 429 — sunucu sınırladı; deneme kimliği KALIR (istek işlenmedi)
    case istekReddi        // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); satır `SKIstekReddiSatiri`
    // ── LASER · eşya (I5-a) ──
    case dogrulanamadi     // 422 LASER_REPLAY_MISMATCH — koşu VOID, ödül yok
    case kosuSuresiDoldu   // 409 RUN_EXPIRED (10 dk)
    case kosuYok           // 404 RUN_NOT_FOUND
    case esyaYok           // 404 ITEM_NOT_FOUND
    case yuvaDolu          // 409 LOADOUT_FULL
    case forgeKapali       // 409 FORGE_NOT_OPEN (eski sunucu; S5-a′ öncesi)
    // ── demirci (`+` · reforge, I-5) ──
    case altinYok(Int?, reforge: Bool) // 402 NO_GOLD {costGold, action} — sunucunun bedeli
    case artiTavani        // 409 MAX_PLUS (+10)
    case denemeCakisti     // 409 ATTEMPT_ID_REUSED · ECONOMY_CLAIM_LOST — kimlik bırakılır, eşya tazelenir
    case denemeGecersiz    // 400 INVALID_ATTEMPT_ID — kimlik bırakılır, eşya tazelenir (aynı cümle, onay 118 K-1)

    /// `SKLfk.strings` anahtarı (EN + TR).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "lsa.error.offline"
        case .seansAcik: return "lsa.error.busy"
        case .bataryaYok: return "lsa.error.battery"
        case .bakiyeYok: return "lsa.error.funds"
        case .seansBitti: return "lsa.error.ended"
        case .gucKullanildi: return "lsa.error.power"
        case .pozisyonAcik: return "lsa.error.open"
        case .durumDegisti: return "lsa.error.changed"
        case .hesapGerekli: return "lsa.error.account"
        case .modulKapali: return "lsa.error.closed"
        case .ulasilamadi: return "lsa.error.network"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        case .dogrulanamadi: return "laser.void"
        case .kosuSuresiDoldu: return "laser.error.expired"
        case .kosuYok: return "laser.error.missing"
        case .esyaYok: return "lfk.error.item"
        case .yuvaDolu: return "lfk.error.full"
        case .forgeKapali: return "lfk.forge.closed"
        case .altinYok(_, true): return "lfk.error.noGold.reforge"
        case .altinYok: return "lfk.error.noGold.plus"
        case .artiTavani: return "lfk.sheet.plus.max"
        case .denemeCakisti: return "lfk.error.attempt"
        case .denemeGecersiz: return "lfk.error.attempt"
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`; `lsa.error.account` Server'ın iç hata metni,
    /// onaylı söz değil — Blok 211, aynı rol her yüzeyde tek cümle).
    var metin: String {
        // Bedel sunucunun `details.costGold`ıdır; gelmezse çağıran ön izleme bedelini verir (`bedelli`).
        if case .altinYok(let b, _) = self {
            return SKLfkBicim.f(metinAnahtari, b.map { SKLfkBicim.tam($0, dil: AppLocale.paraDili) } ?? "—")
        }
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKLfk tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKLfkMetin.t(metinAnahtari)
        }
    }

    /// NO_GOLD'un bedeli gelmediyse (eşya o arada silindi) ön izleme bedeliyle doldurur — web ikizi gibi.
    func bedelli(_ onizleme: Int) -> SKLfkHatasi {
        if case .altinYok(nil, let r) = self { return .altinYok(onizleme, reforge: r) }
        return self
    }

    /// Bu hatadan sonra eşya ve tohum `/me`den tazelenir (sunucu durumu istemcininkinden ileride).
    var esyaTazelenir: Bool {
        switch self {
        case .artiTavani, .denemeCakisti, .denemeGecersiz, .esyaYok: return true
        default: return false
        }
    }

    /// Bu hata ekranı OFFLINE'a mı düşürür (oyuncuya tek satır değil, kök hâli).
    var baglantiHatasi: Bool { self == .modulKapali || self == .ulasilamadi || self == .hesapGerekli }

    static func sinifla(_ e: Error) -> SKLfkHatasi {
        if let h = e as? SKLfkHatasi { return h }
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        // Demircinin 402'si odak seansının bakiye satırından ÖNCE (yoksa LSA «stake» cümlesine düşer).
        case (402, "NO_GOLD"):
            let d = api.backendDetails
            return .altinYok((d?["costGold"] as? NSNumber)?.intValue, reforge: d?["action"] as? String == "reforge")
        case (409, "MARKET_OFFLINE"), (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "FOCUS_OPEN"): return .seansAcik
        case (409, "NO_BATTERY"): return .bataryaYok
        case (402, _), (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "SESSION_ENDED"), (409, "MATCH_ENDED"): return .seansBitti
        case (409, "POWER_USED"): return .gucKullanildi
        case (409, "POSITION_OPEN"): return .pozisyonAcik
        case (409, "POSITION_STATE_CHANGED"): return .durumDegisti
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        // LASER · eşya kodları — LSA uçları bunları döndürmez (D9: LSA eşlemesi değişmedi).
        case (422, "LASER_REPLAY_MISMATCH"): return .dogrulanamadi
        case (409, "RUN_EXPIRED"): return .kosuSuresiDoldu
        case (404, "RUN_NOT_FOUND"): return .kosuYok
        case (404, "ITEM_NOT_FOUND"): return .esyaYok
        case (409, "LOADOUT_FULL"): return .yuvaDolu
        case (409, "FORGE_NOT_OPEN"): return .forgeKapali
        case (409, "MAX_PLUS"): return .artiTavani
        // Kimlik başka denemenin ya da bedeli çoktan alınmış: aynı kimlikle yeniden deneme anlamsız (sonsuz döngü olurdu).
        case (409, "ATTEMPT_ID_REUSED"), (409, "ECONOMY_CLAIM_LOST"): return .denemeCakisti
        case (400, "INVALID_ATTEMPT_ID"): return .denemeGecersiz
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

/// `sk-lfk` gövdesi `{ data }` zarfındadır (M4 notu §4 başlığı); terminal uçları çıplaktır.
private struct SKLfkZarf<T: Decodable>: Decodable { let data: T }

private struct SKLfkOdakBaslatGovdesi: Encodable {
    let durationS: Int
    let market: String
    let clientKey: String
}

private struct SKLfkGucGovdesi: Encodable {
    let itemId: String
}

/// Demirci denemesi: `{ attemptId }` (Server `esyaDemirciSchema`, 8–64 harf/rakam/-/_).
private struct SKLfkDemirciGovdesi: Encodable {
    let attemptId: String
}

/// Gövdesiz POST'lar boş nesne yollar (`{}`).
private struct SKLfkBosGovde: Encodable {}

private struct SKLfkTakGovdesi: Encodable {
    let equipped: Bool
}

/// LASER bitişi: `{ runId, hits, misses, powers, endedMs }` (Server `laserBitisSchema`).
private struct SKLaserBitisGovdesi: Encodable {
    let runId: String
    let hits: [SKLaserDefter.Vurus]
    let misses: [Double]
    let powers: [SKLaserDefter.Guc]
    let endedMs: Double
}

/// Terminalin açılış gövdesi + `matchId` (Server `terminal.schema.ts`).
private struct SKLfkAcilisGovdesi: Encodable {
    let marketId: String
    let side: String
    let margin: Double
    let mode: String
    let clientKey: String
    let matchId: String
}

// MARK: - Servis (durumsuz; durum ViewModel'lerde)

@MainActor
final class SKLfkService {
    static let ortak = SKLfkService()

    /// Sunucunun kabul ettiği odak süreleri, saniye (Server `FOCUS_DURATIONS_S`; prototip 60/180/300 s).
    static let sureler: [Int] = SKLsaSabitleri.surelerMs.map { $0 / 1_000 }

    private let client = APIClient()

    private init() {}

    /// Adres + oturum var mı — yoksa ağa çıkılmaz (OFFLINE).
    var istenebilir: Bool { SKM3Istemci.istenebilir }

    func ben() async throws -> SKLfkBenDTO {
        try await sarili { let z: SKLfkZarf<SKLfkBenDTO> = try await SKM3Istemci.al("/sk/lfk/me", client: self.client); return z.data }
    }

    // ── LASER ────────────────────────────────────────────────────────────

    func laserBasla() async throws -> SKLaserBaslangicDTO {
        try await sarili {
            let z: SKLfkZarf<SKLaserBaslangicDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/laser/start", govde: SKLfkBosGovde(), client: self.client)
            return z.data
        }
    }

    /// Vuruş defteri; tekrar çağrı aynı sonucu döner (sunucu idempotent) — ağ kopunca yeniden yollanabilir.
    func laserBitir(kosu: String, defter: SKLaserDefter) async throws -> SKLaserSonucuDTO {
        try await sarili {
            let z: SKLfkZarf<SKLaserSonucuDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/laser/finish",
                govde: SKLaserBitisGovdesi(runId: kosu, hits: defter.hits, misses: defter.misses,
                                           powers: defter.powers, endedMs: defter.endedMs),
                client: self.client)
            return z.data
        }
    }

    // ── EŞYALAR ──────────────────────────────────────────────────────────

    func esyaTak(_ id: String, tak: Bool) async throws -> SKLfkTakmaDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkTakmaDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/items/\(id)/equip", govde: SKLfkTakGovdesi(equipped: tak), client: self.client)
            return z.data
        }
    }

    // ── DEMİRCİ (`+` · reforge · forge-log, I-5) ──────────────────────────
    //  `deneme` istemcinin kimliğidir; aynı kimlik aynı cevabı alır (ikinci
    //  bedel yok). Kimliği tutan ve yeniden kullanan ViewModel'dir.

    func arti(_ id: String, deneme: String) async throws -> SKLfkDemirciSonucuDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkDemirciSonucuDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/items/\(id)/plus", govde: SKLfkDemirciGovdesi(attemptId: deneme), client: self.client)
            return z.data
        }
    }

    func reforge(_ id: String, deneme: String) async throws -> SKLfkDemirciSonucuDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkDemirciSonucuDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/items/\(id)/reforge", govde: SKLfkDemirciGovdesi(attemptId: deneme), client: self.client)
            return z.data
        }
    }

    /// Yeniden eskiye en çok 20 deneme; atışlar tazelenir (açığa çıkan tohumun `serverSeed`i dolu).
    func demirciDefteri(_ id: String) async throws -> [SKLfkDemirciSonucuDTO] {
        try await sarili {
            let z: SKLfkZarf<[SKLfkDemirciSonucuDTO]> = try await SKM3Istemci.al("/sk/lfk/items/\(id)/forge-log", client: self.client)
            return z.data
        }
    }

    // ── ODAK SEANSI (LSA · I5-b, D9 ile indi — imzalar aynen) ─────────────

    func pazarlar() async throws -> [SKPazarDTO] {
        try await sarili { try await SKM3Istemci.al("/sk/terminal/markets", client: self.client) }
    }

    func baslat(sureS: Int, pazar: String, anahtar: String) async throws -> SKLfkOdakSeansiDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkOdakSeansiDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/start",
                govde: SKLfkOdakBaslatGovdesi(durationS: sureS, market: pazar, clientKey: anahtar),
                client: self.client)
            return z.data
        }
    }

    func seans(_ id: String) async throws -> SKLfkOdakSeansiDTO {
        try await sarili { let z: SKLfkZarf<SKLfkOdakSeansiDTO> = try await SKM3Istemci.al("/sk/lfk/focus/\(id)", client: self.client); return z.data }
    }

    func guc(_ id: String, esya: String) async throws -> SKLfkOdakSeansiDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkOdakSeansiDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/\(id)/power", govde: SKLfkGucGovdesi(itemId: esya), client: self.client)
            return z.data
        }
    }

    /// Erken bitiş: gövde yok (sunucu seansın kendi pozisyonlarını kapatır).
    /// DONE/VOID seans aynen döner; açık pozisyon varken canlı fiyat yoksa 409 `MARKET_OFFLINE`.
    func bitir(_ id: String) async throws -> SKLfkOdakSeansiDTO {
        try await sarili {
            let z: SKLfkZarf<SKLfkOdakSeansiDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/\(id)/end", govde: SKLfkBosGovde(), client: self.client)
            return z.data
        }
    }

    /// Maç bankrolundan açılış: `mode` Fun (seansın bataryası Fun kaldıracıyla
    /// alındı — Server `odakBasla`), teminat nakdin tamamı (prototip `focusTrade`).
    func ac(seans: String, pazar: String, taraf: String, teminat: Double) async throws -> SKPozisyonDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/terminal/positions",
                                         govde: SKLfkAcilisGovdesi(marketId: pazar, side: taraf, margin: teminat,
                                                                   mode: "fun", clientKey: UUID().uuidString,
                                                                   matchId: seans),
                                         client: self.client)
        }
    }

    func kapat(_ pozisyon: String) async throws -> SKKapaliIslemDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/terminal/positions/\(pozisyon)/close",
                                         govde: SKKapanisIstegi(clientKey: UUID().uuidString),
                                         client: self.client)
        }
    }

    private func sarili<T>(_ is_: () async throws -> T) async throws -> T {
        do { return try await is_() } catch { throw SKLfkHatasi.sinifla(error) }
    }
}
