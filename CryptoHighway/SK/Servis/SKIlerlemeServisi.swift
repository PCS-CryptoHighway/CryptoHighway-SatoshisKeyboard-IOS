//
//  SKIlerlemeServisi.swift
//  CryptoHighway · Satoshi's Keyboard · SK Streak sayfasının servisi (sk-streak-anatomi, 2026-10-08)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `features/sk-ilerleme` (M2 · S2-d) uçları, `SKM3Istemci` köprüsüyle:
//    · GET  /sk/streak        → seri kartı (tek sayaç CH `currentStreak`, günün gold'u, taşlar)
//    · POST /sk/streak/claim  → günün gold'u (409: ACCOUNT_REQUIRED · CLAIM_DAY_CLOSED ·
//                               NOT_PLAYED_TODAY · ALREADY_CLAIMED)
//    · GET  /sk/path          → rehber penceresi (en çok 3 görünür adım + ilerleme)
//  2. dilim (sk-streak-2; Server `sk-streak-gunler`, birlesim-6 791c3827), add-only:
//    · /sk/streak `days[28] {day, kept: true|false|null}` + `daysSince` → LAST 28 DAYS
//    · /sk/path   `all[]` (tam adım listesi) + `week[4] {done: true|false|null}` → THE FIRST WEEK
//  Alanlar OPSİYONEL: eski sunucu göndermez → decode kırılmaz, blok çizilmez.
//  `null` = ölçülemedi (gün defteri o gün yoktu / sayacı bu sunucuda yok).
//    · POST /sk/trial/replay  → rehberden deneme klavyesi (günde bir, 5 dk)
//  Web ikizi aynı uçları okur (`CryptoHighwayApp/src/api/ilerleme.ts`).
//
//  ═══ BEŞ HÂL ══════════════════════════════════════════════════════════════
//  Her uç kendi hâlini taşır: `soruluyor` (cevap yolda) · `offline` (adres/oturum/
//  ağ/5xx) · `kapali` (404 — bayrak `SK_STREAK_ENABLED` / `SK_GUIDE_ENABLED`
//  kapalı) · `hesap` (401 · 409/403 hesap kodu — sunucu cevap verdi, hesap
//  bağla; Blok 210) · `hazir(veri)`. Veri yokken sayı yok: ekran "—" basar
//  (`sk_seri_cumlesi_guard` C3). Yoklama döngüsü YOK: açılış, öne gelme,
//  çek-yenile ve claim sonrası.
//

import Foundation
import Observation

// MARK: - DTO (Server `seri.service.ts` · `yol.service.ts` şekli)

struct SKSeriTasiDTO: Decodable, Equatable, Identifiable {
    let day: Int
    let cosmeticId: String
    let badgeId: String
    let reachedAt: String?
    var id: Int { day }
}

struct SKSeriSonrakiDTO: Decodable, Equatable {
    let day: Int
    let cosmeticId: String
    let badgeId: String
    let daysLeft: Int
}

struct SKSeriDurumuDTO: Decodable, Equatable {
    let currentStreak: Int
    let todayCounted: Bool
    let goldToday: Int
    let claimedToday: Bool
    let claimDay: String
    let milestones: [SKSeriTasiDTO]
    let next: SKSeriSonrakiDTO?
    /// LAST 28 DAYS — eskiden yeniye, sonuncusu `claimDay`. Eski sunucuda yok.
    let days: [SKGunKaydiDTO]?
    /// Gün defterinin kapsamaya başladığı UTC gün (`YYYY-MM-DD`); ölçülemediyse yok.
    let daysSince: String?
    let serverNow: String
}

/// Server `gunler.rules.ts` `GunKaydi`. `kept`: true = o UTC günü sayıldı ·
/// false = defter kapsıyordu, kayıt yok · nil = ölçülemedi (defter öncesi).
struct SKGunKaydiDTO: Decodable, Equatable, Identifiable {
    /// Server `SON_GUN_SAYISI` — ızgara yalnız tam bu sayıda gün gelirse çizilir.
    static let sayi = 28
    let day: String
    let kept: Bool?
    var id: String { day }
}

/// Server `gunler.rules.ts` `HaftaSatiri`. `done` nil = bu sunucuda sayacı yok (Ranked).
struct SKHaftaSatiriDTO: Decodable, Equatable, Identifiable {
    let day: Int
    let id: String
    let title: String
    let done: Bool?
}

struct SKSeriTalebiDTO: Decodable, Equatable {
    let gold: Int
    let claimDay: String
    let currentStreak: Int
    let milestones: [SKSeriTasiDTO]
}

struct SKYolAdimiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let title: String
    let body: String
    let route: String?
    let done: Bool
    let current: Bool
    let replay: String?
}

struct SKYolIlerlemesiDTO: Decodable, Equatable {
    let done: Int
    let total: Int
}

struct SKYolDurumuDTO: Decodable, Equatable {
    /// Pencere (D7): bitmemişlerden en çok üçü — üst çubuk çipi bunu okur.
    let steps: [SKYolAdimiDTO]
    /// Tam liste (`all.count == progress.total`), `TRIAL_PATH` sırası. Eski sunucuda yok.
    let all: [SKYolAdimiDTO]?
    let progress: SKYolIlerlemesiDTO
    /// THE FIRST WEEK — dört satır. Eski sunucuda yok.
    let week: [SKHaftaSatiriDTO]?
    let serverNow: String
    /// Sunucu denemesi (Blok 267 · T3; `SKDenemeGorunumu.swift`). null = başlamadı ya da
    /// `SK_TRIAL_ENABLED` kapalı; eski sunucuda alan yok — ikisi de nil.
    let trial: SKDenemeDurumuDTO?
}

/// Deneme klavyesi tekrarı — cevap şekli yalnız "oldu" için okunur.
struct SKDenemeTekrariDTO: Decodable {
    let replayDay: String?
}

private struct SKSeriTalepGovdesi: Encodable { let claimDay: String }
private struct SKDenemeTekrarGovdesi: Encodable { let tier: String }

// MARK: - Hâl

enum SKIlerlemeHali<T: Equatable>: Equatable {
    case soruluyor
    case offline
    case kapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` (Blok 210).
    case hesap
    /// Tanınmayan 4xx: sunucu cevap verdi, isteği kabul etmedi (KARAR 97) — satır `SKM3KokDurumu.istekReddi`.
    case istekReddi
    /// 429: sunucu sınırladı, istek işlenmedi — satır `SKM3KokDurumu.sinirli` (kapılı).
    case sinirli
    case hazir(T)

    var veri: T? {
        if case .hazir(let v) = self { return v }
        return nil
    }
}

/// Claim'in oyuncuya söylenecek düşüşleri (Server 409 kodları).
enum SKSeriTalepHatasi: Equatable {
    case hesapGerekli     // 409 ACCOUNT_REQUIRED · 401 — ödül duvarı (Blok 210)
    case gunKapandi       // 409 CLAIM_DAY_CLOSED
    case oynanmadi        // 409 NOT_PLAYED_TODAY
    case zatenAlindi      // 409 ALREADY_CLAIMED
    case kapali           // 404
    case ulasilamadi
    case sinirli          // 429 — sunucu sınırladı; ödül alınmadı (`SKIstekReddiSatiri`)
    case istekReddi       // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); ödül alınmadı

    static func sinifla(_ e: Error) -> SKSeriTalepHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        case (409, "CLAIM_DAY_CLOSED"): return .gunKapandi
        case (409, "NOT_PLAYED_TODAY"): return .oynanmadi
        case (409, "ALREADY_CLAIMED"): return .zatenAlindi
        case (404, _): return .kapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKIlerlemeServisi {
    static let ortak = SKIlerlemeServisi()

    private(set) var seri: SKIlerlemeHali<SKSeriDurumuDTO> = .soruluyor
    private(set) var yol: SKIlerlemeHali<SKYolDurumuDTO> = .soruluyor
    private(set) var talepSuruyor = false
    private(set) var talepHatasi: SKSeriTalepHatasi?
    /// Son başarılı claim — kutlama yalnız bu cevaptaki taşlarda.
    private(set) var sonTalep: SKSeriTalebiDTO?
    private(set) var tekrarSuruyor = false
    private(set) var tekrarHatasi: SKSeriTalepHatasi?

    /// Son `/sk/path` cevabının deneme geçişi (yeni açılım · bitiş · replay) —
    /// sinemalar (T5) okur ve `denemeGosteriminiKapat()` ile söndürür.
    private(set) var denemeGosterimi: SKDenemeGosterimi?

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var denemeGorulen: SKDenemeGorulen?
    @ObservationIgnored private var zamanlayici: Task<Void, Never>?
    @ObservationIgnored private var sonSorulanAnMs: Int64?
    /// X162: WS deneme dürtüsü, talep, tekrar, zamanlayıcı ve üst bar okumayı üst
    /// üste çıkarır; yalnız EN SON çıkan çiftin yanıtı yazar ve deneme geçiş
    /// dedektörüne girer (eski çift sahte/kaçan bir deneme gösterimi doğurmaz).
    @ObservationIgnored private var sira = SKYanitSirasi()

    private init() {}

    func denemeGosteriminiKapat() { denemeGosterimi = nil }

    /// İki ucu birlikte okur. Önceki cevap varsa yeni cevap gelene dek kalır.
    func yenile() async {
        guard SKM3Istemci.istenebilir else {
            seri = SKM3Istemci.oturumsuz ? .hesap : .offline
            yol = SKM3Istemci.oturumsuz ? .hesap : .offline
            return
        }
        let n = sira.basla()
        async let s: SKIlerlemeHali<SKSeriDurumuDTO> = oku("/sk/streak")
        async let y: SKIlerlemeHali<SKYolDurumuDTO> = oku("/sk/path")
        let (sYeni, yYeni) = await (s, y)
        // 571 (X133 deseni): üst bar/Streak `.task`ı ya da açılım zamanlayıcısı iptal edilince iki okuma da OFFLINE döner
        // — bu bir cevap değil. Seri, yol, deneme dedektörü ve zamanlayıcı olduğu gibi kalır (taze cevabın üstüne
        // OFFLINE yazılmaz; zamanlayıcı düşmez).
        if Task.isCancelled { return }
        guard sira.yazar("", n) else { return }
        seri = sYeni
        yol = yYeni
        denemeyiIsle(yYeni.veri?.trial)
    }

    // MARK: Deneme (Blok 267 · T3)

    /// Her cevap geçiş dedektöründen geçer (ilk cevap gösterim üretmez) ve bir
    /// sonraki sunucu anına tek zamanlayıcı kurulur. Sayı burada üretilmez.
    private func denemeyiIsle(_ trial: SKDenemeDurumuDTO?) {
        let simdi = SKOyunSaati.ortak.simdiEpochMs
        let sonuc = SKDenemeKurali.gecis(onceki: denemeGorulen, yeni: trial, simdiMs: simdi)
        denemeGorulen = sonuc.gorulen
        if let g = sonuc.gosterim { denemeGosterimi = g }
        if trial != nil, SKOyunSaati.ortak.durum == .hizalanmadi {
            Task { await SKOyunSaati.ortak.hizala() }
        }
        zamanla(SKDenemeKurali.gorunum(trial, simdiMs: simdi).siradakiAnMs)
    }

    /// Açılım ya da bitiş anında `/sk/path` BİR KEZ okunur (sunucu satırı okumada
    /// doğurur). Yoklama döngüsü yok: her cevapta eski zamanlayıcı iptal, en çok bir yenisi.
    private func zamanla(_ anMs: Int64?) {
        zamanlayici?.cancel()
        zamanlayici = nil
        guard let anMs, anMs != sonSorulanAnMs else { return }
        let bekleMs = max(0, anMs - SKOyunSaati.ortak.simdiEpochMs) + 500
        zamanlayici = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(bekleMs))
            guard !Task.isCancelled, let self else { return }
            self.sonSorulanAnMs = anMs
            await self.yenile()
        }
    }

    private func oku<T: Decodable & Equatable>(_ yol: String) async -> SKIlerlemeHali<T> {
        do {
            let v: T = try await SKM3Istemci.al(yol, client: client)
            return .hazir(v)
        } catch APIError.server(let status, _) where status == 404 {
            return .kapali
        } catch let e where SKM3KokSiniflama.hesapIster(e) {
            // Sunucu cevap verdi: hesap bağlanmalı — OFFLINE değil (Blok 210).
            return .hesap
        } catch APIError.server(let status, _) where status == 429 {
            // Sunucu sınırladı, istek işlenmedi — ret değil, bekleme.
            return .sinirli
        } catch APIError.server(let status, _) where (400...499).contains(status) {
            // Sunucu cevap verdi, isteği kabul etmedi (tanınmayan 4xx) — OFFLINE yalan (KARAR 97; 4xx-satiri-3).
            return .istekReddi
        } catch {
            // Düşüş yutulmaz: ekranın dürüst tek satırı OFFLINE'dır.
            return .offline
        }
    }

    /// Günün gold'u — `claimDay` sunucunun verdiği UTC günüdür (gün dönerse 409).
    @discardableResult
    func talepEt() async -> Bool {
        guard let s = seri.veri, !talepSuruyor else { return false }
        talepSuruyor = true
        talepHatasi = nil
        defer { talepSuruyor = false }
        do {
            let cevap: SKSeriTalebiDTO = try await SKM3Istemci.gonder(
                "/sk/streak/claim", govde: SKSeriTalepGovdesi(claimDay: s.claimDay), client: client)
            sonTalep = cevap
            await yenile()
            return true
        } catch {
            talepHatasi = SKSeriTalepHatasi.sinifla(error)
            return false
        }
    }

    /// Rehberden deneme klavyesi (TRY 5 MIN).
    @discardableResult
    func tekrarla(kademe: String) async -> Bool {
        guard !tekrarSuruyor else { return false }
        tekrarSuruyor = true
        tekrarHatasi = nil
        defer { tekrarSuruyor = false }
        do {
            let _: SKDenemeTekrariDTO = try await SKM3Istemci.gonder(
                "/sk/trial/replay", govde: SKDenemeTekrarGovdesi(tier: kademe), client: client)
            await yenile()
            return true
        } catch {
            tekrarHatasi = SKSeriTalepHatasi.sinifla(error)
            return false
        }
    }
}
