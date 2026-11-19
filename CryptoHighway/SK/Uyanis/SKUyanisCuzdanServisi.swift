//
//  SKUyanisCuzdanServisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Cüzdan sheet'inin sunucu köprüsü — connect ve identity vuruşları.
//  Sözleşme: Server `sk-cuzdan/cuzdan.service.ts` (`sk` @ 2eb6c354).
//
//    GET  /sk/wallet          → durum (bağlı mı · sağlayıcı · erteleme · hesap)
//                               + `balances` (`keyUnits` dahil) + `keysEarnable`
//                               (KARAR 55; sheet KEYS satırı `keyUnits`'i
//                               `SKKeysBicim` ile çizer — #95 h16, web `Wallet.tsx`
//                               KEYS satırı + M0 `frag.wallet` eşi; PACKS da okur)
//                               + `starterPack` · `connectPrompt` ·
//                               `keyboard.equipped` · `starterKit` (Blok 455;
//                               yalnız decode — nöbet `cuzdan_dto_455`)
//    POST /sk/wallet/link     → {provider: APPLE|GOOGLE} — Firebase
//                               `link(with:)` SONRASI; token yeni kimliği taşımalı
//    POST /sk/wallet/defer    → "Not now" sayısı (kararı istemci verir, §0.3)
//
//  ═══ ÜRÜN KARARI (plan §0.3 Uyanış) ═══════════════════════════════════════
//  Prototipin cüzdan sheet'inde Passkey → **Sign in with Apple**, Social →
//  **Google**. Kripto cüzdan markaları App Store oyununda YOK (token
//  stratejisi: kripto yok) — gösterilmez; "yakında" da yazılmaz (AI Automation
//  S9 · L238: hazır olmayan şey listelenmez).
//
//  ═══ SERVİS VAR MI ════════════════════════════════════════════════════════
//  Strike servisiyle aynı üç şart: adres · Firebase oturumu · kimlikli
//  `GET /sk/wallet` 200 (modül bu HESAP için açık; `SK_WALLET_ENABLED`
//  kullanıcı bazlı). Kapalıysa "Connect" tuşu kapalı ve NEDENİ yazılı;
//  "Not now" her zaman çalışır (sunucuya ertelemeyi en iyi çabayla yazar).
//
//  ═══ HATA = DÜRÜST DURUM ══════════════════════════════════════════════════
//  Firebase `credentialAlreadyInUse` → bu Apple/Google kimliği başka hesabın ·
//  403 `PROVIDER_PROOF_REQUIRED` / `EMAIL_PROOF_REQUIRED` /
//  `ACCOUNT_LINK_REQUIRED` · 409 `EMAIL_TAKEN` · 404/401/`ACCOUNT_REQUIRED`
//  → kapalı · ağ → ulaşılamadı. Hiçbiri "bağlandı" demez.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme

enum SKCuzdanSaglayici: String, CaseIterable {
    case apple = "APPLE"
    case google = "GOOGLE"

    var metinAnahtari: String {
        switch self {
        case .apple: return "uyanis.cuzdan.apple"
        case .google: return "uyanis.cuzdan.google"
        }
    }
}

struct SKCuzdanHesapDTO: Decodable, Equatable {
    let guest: Bool
    let linked: Bool
}

struct SKCuzdanDurumuDTO: Decodable, Equatable {
    let connected: Bool
    let provider: String?
    let connectedAt: String?
    let deferCount: Int
    let lastDeferredAt: String?
    let account: SKCuzdanHesapDTO
    /// Yalnız `POST /sk/wallet/link` cevabında (201 = ilk yazım).
    let created: Bool?
    /// Blok 455 (S2-e'): h.34 başlangıç paketi — Sanal $ ve verildiği an
    /// (Server `CuzdanDurumu.starterPack`). Add-only → opsiyonel.
    let starterPack: SKCuzdanBaslangicPaketiDTO?
    /// Blok 455: kalan soru hakkı (plan §0.3 Hesap; sunucu sayar, ne zaman
    /// sorulacağı istemcinin kararı). Add-only → opsiyonel.
    let connectPrompt: SKCuzdanSoruHakkiDTO?
    /// §4.5 bakiyeleri (Server `cuzdan.service.ts:172`, üç uçta da). Opsiyonel:
    /// gelmezse durum yine okunur, bakiye uydurulmaz.
    let balances: SKCuzdanBakiyeleriDTO?
    /// DERSLER KARAR 55 (c, f) — KEYS bugün kazanılabilir mi (`cuzdan.service.ts:179`,
    /// paket kataloğunun `keys` sütunuyla AYNI yüklem). Add-only → opsiyonel.
    let keysEarnable: Bool?
    /// Blok 455: kuşanılmış klavye (Server `CuzdanGovdesi.keyboard`; yoksa
    /// `equipped: null`). Add-only → opsiyonel.
    let keyboard: SKCuzdanKlavyeYuvasiDTO?
    /// Blok 455: G4 başlangıç kitinin verildiği an (Server `CuzdanGovdesi.starterKit`).
    /// Add-only → opsiyonel.
    let starterKit: SKCuzdanKitDTO?
    /// Blok 363 (DERSLER KARAR 115 S3): defterin son 30 para satırı, en yenisi
    /// üstte (Server Blok 361 `cuzdan.service.ts` `activity`, `etkinlikKosulu`).
    /// Add-only → opsiyonel: eski Server göndermezse sheet'in ACTIVITY bölümü
    /// OFFLINE'ı dürüstçe yazar, satır uydurulmaz. Nöbet `cuzdan_gecmisi_363`.
    let activity: [SKCuzdanHareketDTO]?
}

/// Defterin bir satırı — Server `CuzdanGovdesi.activity` ile birebir:
/// `{kind, usdCents, gold, items, createdAt}` (100 P1X = 1 $ ⇒ `usdCents`;
/// H2O kalemi centi). `kind` ve `createdAt` zorunlu; sayılar gelmezse 0,
/// kalemler gelmezse boş (tolerans — tek alan bütün cüzdanı düşürmez).
struct SKCuzdanHareketDTO: Decodable, Equatable {
    let kind: String
    let usdCents: Int
    let gold: Int
    let items: [SKCuzdanKalemDTO]
    let createdAt: String

    private enum K: String, CodingKey { case kind, usdCents, gold, items, createdAt }

    init(kind: String, usdCents: Int, gold: Int, items: [SKCuzdanKalemDTO], createdAt: String) {
        self.kind = kind
        self.usdCents = usdCents
        self.gold = gold
        self.items = items
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        kind = try c.decode(String.self, forKey: .kind)
        usdCents = try c.decodeIfPresent(Int.self, forKey: .usdCents) ?? 0
        gold = try c.decodeIfPresent(Int.self, forKey: .gold) ?? 0
        items = try c.decodeIfPresent([SKCuzdanKalemDTO].self, forKey: .items) ?? []
        createdAt = try c.decode(String.self, forKey: .createdAt)
    }
}

/// Satırın eşya kalemi — `{itemCode, quantity}` (`kalemler()`; H2O centi).
struct SKCuzdanKalemDTO: Decodable, Equatable {
    let itemCode: String
    let quantity: Int
}

/// `starterPack {usd, grantedAt}` — `usd` Sanal $ (`BASLANGIC_PAKETI_DOLAR`);
/// `grantedAt` nil = paket henüz verilmedi.
struct SKCuzdanBaslangicPaketiDTO: Decodable, Equatable {
    let usd: Double
    let grantedAt: String?
}

/// `connectPrompt {canAsk, asksLeft}` — bağlı hesapta hak 0 (`soruHakki`).
struct SKCuzdanSoruHakkiDTO: Decodable, Equatable {
    let canAsk: Bool
    let asksLeft: Int
}

/// `keyboard {equipped}` — kuşanılmış klavye yoksa nil.
struct SKCuzdanKlavyeYuvasiDTO: Decodable, Equatable {
    let equipped: SKCuzdanKlavyeDTO?
}

/// Server `SkKeyboardDTO` (`sk-klavye/klavye.service.ts`) birebir, aynı sıra.
/// `kind` KEYBOARD · MASTER; `tier` `keyboard.rules` `Tier`; `status` Prisma
/// `SkKeyboardStatus` — üçü de metin, istemci listesi tutulmaz.
struct SKCuzdanKlavyeDTO: Decodable, Equatable {
    let id: String
    let userItemId: String
    let kind: String
    let tier: String
    let plus: Int
    let leverage: Double
    let name: String
    let serial: Int
    let season: Int
    let batteryPlay: Int
    let batteryRanked: Int
    let equipped: Bool
    let trialEndsAt: String?
    let status: String
    let legend: Bool
    let lost: Bool
    let lostToKeeperNo: Int?
}

/// `starterKit {grantedAt}` — nil = kit henüz verilmedi (bağlanmamış hesap).
struct SKCuzdanKitDTO: Decodable, Equatable {
    let grantedAt: String?
}

/// `{usdCents, gold, h2oCenti, keyUnits}` — 100 P1X = 1 $ ⇒ `usdCents`;
/// H2O centi; KEYS keyUnits (1 KEYS = 1e8). Her alan opsiyonel (tolerans).
struct SKCuzdanBakiyeleriDTO: Decodable, Equatable {
    let usdCents: Int?
    let gold: Int?
    let h2oCenti: Int?
    let keyUnits: Int?
}

private struct SKCuzdanBaglaGovdesi: Encodable {
    let provider: String
}

/// Bağlamanın dürüst hataları — sheet tek satırla söyler.
enum SKCuzdanHatasi: Error, Equatable {
    case iptal                 // oyuncu Apple/Google penceresini kapattı
    case kimlikBaskaHesabin    // Firebase credentialAlreadyInUse
    case kanitYok              // 403 PROVIDER_PROOF_REQUIRED · EMAIL_PROOF_REQUIRED
    case epostaAlinmis         // 409 EMAIL_TAKEN
    case modulKapali           // 404 (bayrak) · Firebase oturumu yok
    case hesapGerekli          // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case ulasilamadi           // ağ, çözümleme, bilinmeyen
    case sinirli               // 429 — sunucu sınırladı (`SKIstekReddiSatiri`)
    case istekReddi            // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97)
    /// Firebase `providerAlreadyLinked` (#95 h16): sağlayıcı bu Firebase kimliğinde ZATEN var (ör. CH
    /// `LinkAccountSheet` yolundan bağlanmış hesap). Hata DEĞİL: `SKCuzdanBaglayici.bagla` sunucu adımına geçer
    /// (Server `cuzdan.service.ts` idempotent). Oyuncuya hiç gösterilmez; eskiden `.ulasilamadi` («ağa
    /// ulaşılamadı») yalanıydı.
    case zatenBagli

    var metinAnahtari: String {
        switch self {
        case .iptal: return "uyanis.cuzdan.hata.iptal"
        case .kimlikBaskaHesabin: return "uyanis.cuzdan.hata.baska"
        case .kanitYok: return "uyanis.cuzdan.hata.kanit"
        case .epostaAlinmis: return "uyanis.cuzdan.hata.eposta"
        case .modulKapali: return "uyanis.cuzdan.kapali"
        case .hesapGerekli: return "sk.paket.hata.hesap"
        case .ulasilamadi: return "uyanis.strike.hata.ag"
        // Gösterilmez (`bagla` sunucu adımına geçer); anahtar yalnız `switch` bütünlüğü için — yeni söz yok.
        case .zatenBagli: return "uyanis.cuzdan.baslik"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`, Localizable — SKUyanis tablosunda değil; Blok 210).
    var metin: String {
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKUyanis tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKUyanisMetin.t(metinAnahtari)
        }
    }

    static func sinifla(_ e: Error) -> SKCuzdanHatasi {
        if let api = e as? APIError, case .server(let status, _) = api {
            switch (status, api.backendCode) {
            case (403, "PROVIDER_PROOF_REQUIRED"), (403, "EMAIL_PROOF_REQUIRED"): return .kanitYok
            case (409, "EMAIL_TAKEN"): return .epostaAlinmis
            case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
            case (404, _): return .modulKapali
            case (429, _): return .sinirli
            case (400...499, _): return .istekReddi
            default: return .ulasilamadi
            }
        }
        let ns = e as NSError
        if ns.domain == AuthErrorDomain {
            switch AuthErrorCode(rawValue: ns.code) {
            case .credentialAlreadyInUse, .emailAlreadyInUse, .accountExistsWithDifferentCredential:
                return .kimlikBaskaHesabin
            case .providerAlreadyLinked:
                return .zatenBagli
            case .webContextCancelled:
                return .iptal
            default:
                return .ulasilamadi
            }
        }
        // ASAuthorizationError.canceled (1001) · GIDSignInError.canceled (-5)
        if ns.domain == "com.apple.AuthenticationServices.AuthorizationError", ns.code == 1001 { return .iptal }
        if ns.domain == "com.google.GIDSignIn", ns.code == -5 { return .iptal }
        if e is CancellationError { return .iptal }
        return .ulasilamadi
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKCuzdanServisi {
    static let ortak = SKCuzdanServisi()

    /// `nil` = henüz sorulmadı · `false` = kapalı (bayrak, adres ya da oturum yok).
    private(set) var acik: Bool?
    /// `acik == false` iken: sunucu 404 dedi (uç/bayrak kapalı) ⇒ "henüz açık değil".
    private(set) var kapali = false
    /// `acik == false` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED` ·
    /// 403 `ACCOUNT_LINK_REQUIRED`) ⇒ onaylı hesap cümlesi. İkisi de değilse
    /// (ağ · 5xx · adres yok) OFFLINE (Blok 211, Uyanış Arcade emsali). Yerel
    /// oturum yoksa da hesap (KARAR 93, Blok 240).
    private(set) var hesap = false
    /// Son bilinen durum (yükleme, bağlama ya da erteleme cevabı).
    private(set) var durum: SKCuzdanDurumuDTO?

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var soruluyor = false

    private init() {}

    /// Uyanış saati başlarken bir kez. Adres ya da oturum yoksa ağa çıkmaz.
    func yukle() async {
        guard acik == nil, !soruluyor else { return }
        guard APIConfig.adres != nil, Auth.auth().currentUser != nil else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            acik = false
            #if DEBUG
            print("[skCuzdan] servis kapalı: adres=\(APIConfig.adres != nil) oturum=\(Auth.auth().currentUser != nil)")
            #endif
            return
        }
        soruluyor = true
        defer { soruluyor = false }
        // Düşüş yutulmaz (Blok 211; eskiden `try?` ağı ve 401'i de "Hesap bağlama
        // henüz açık değil." sayıyordu): 404 kapalı · hesap isteyen cevap hesap
        // cümlesi · ağ/5xx OFFLINE.
        var d: SKCuzdanDurumuDTO?
        do {
            d = try await istek(Endpoint(path: "/sk/wallet", method: .GET),
                                govde: Optional<EmptyRequestBody>.none)
            kapali = false
            hesap = false
            acik = true
        } catch {
            let h = SKCuzdanHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            acik = false
        }
        durum = d
        #if DEBUG
        print("[skCuzdan] servis=\(acik == true) bağlı=\(d?.connected ?? false) (GET /sk/wallet)")
        #endif
    }

    /// Firebase bağlaması BİTMİŞ hesabın sunucu kaydı. Token zorla tazelenir:
    /// sunucu `firebase.identities` alanında yeni sağlayıcıyı arar.
    func bagla(_ s: SKCuzdanSaglayici) async throws -> SKCuzdanDurumuDTO {
        let d: SKCuzdanDurumuDTO = try await istek(Endpoint(path: "/sk/wallet/link", method: .POST),
                                                   govde: SKCuzdanBaglaGovdesi(provider: s.rawValue),
                                                   tazeToken: true)
        durum = d
        return d
    }

    /// "Not now" — en iyi çaba, bilerek sessiz (sayıyı sunucu tutar, kararı istemci verir).
    func ertele() {
        guard acik == true else { return }
        Task {
            let d: SKCuzdanDurumuDTO? = try? await istek(Endpoint(path: "/sk/wallet/defer", method: .POST),
                                                         govde: EmptyRequestBody())
            if let d { durum = d }
            #if DEBUG
            if d == nil { print("[skCuzdan] erteleme yazılamadı") }
            #endif
        }
    }

    // MARK: - HTTP (SKStrikeServisi deseni)

    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?, tazeToken: Bool = false) async throws -> C {
        let token: String
        if tazeToken, let u = Auth.auth().currentUser {
            token = try await u.getIDToken(forcingRefresh: true)
        } else {
            token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        }
        return try await Self.ilkDeger(client.send(e, body: govde,
                                                   additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}

// MARK: - Firebase bağlama adımı

/// Anonim Firebase oturumuna Apple/Google kimliği bağlar (uid KORUNUR —
/// `linkEmailCredential` emsali), sonra sunucuya yazdırır. İki kapı, tek sıra.
@MainActor
enum SKCuzdanBaglayici {
    static func bagla(_ s: SKCuzdanSaglayici, kimlik: @escaping () async throws -> AuthCredential) async throws -> SKCuzdanDurumuDTO {
        guard let user = Auth.auth().currentUser else { throw SKCuzdanHatasi.modulKapali }
        let credential = try await kimlik()
        do {
            _ = try await user.link(with: credential)
        } catch {
            let hata = SKCuzdanHatasi.sinifla(error)
            #if DEBUG
            print("[skCuzdan] Firebase link düştü: \(hata) — \((error as NSError).domain) \((error as NSError).code)")
            #endif
            // #95 h16: sağlayıcı bu kimlikte zaten bağlı → hata değil, sunucu kaydına geç (idempotent 200/201).
            guard hata == .zatenBagli else { throw hata }
        }
        do {
            let d = try await SKCuzdanServisi.ortak.bagla(s)
            // Bağlanan oturum artık misafir değil — CH'nin yayını tazelenir.
            GuestSession.shared.refreshGuestFlag()
            return d
        } catch {
            throw SKCuzdanHatasi.sinifla(error)
        }
    }
}
