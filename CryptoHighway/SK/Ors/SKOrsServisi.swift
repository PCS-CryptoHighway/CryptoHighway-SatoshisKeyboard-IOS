//
//  SKOrsServisi.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Tek örsün (h.29: tek ekran, iki motor, ortak zar) SK motorunun sunucu
//  köprüsü. CH motoru (`/refinement/*`) BURAYA girmez; bu dosya yalnız
//  klavye ve Master'ı taşır. Sözleşme `M2-MIMARI-NOTU.md` §4.2 (Server S2-b
//  `sk-forge`, bayrak `SK_FORGE_ENABLED`):
//
//    GET  /sk/forge/items                    → klavyeler · Master'lar · kit · aktif tohum hash'i
//    GET  /sk/forge/preview/:id?boost&copy   → adım · bedel · şans · engel
//    POST /sk/forge/strike                   → {strikeId, keyboardId, boost, copy}
//    GET  /sk/forge/log                      → son vuruşlar (atış dahil)
//    GET  /sk/forge/seeds                    → açığa çıkmış tohumlar + aktif hash
//    POST /sk/forge/client-seed              → oyuncu tohumu (eski tohum açığa çıkar)
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Adres yoksa OFFLINE; oturum yoksa, bayrak kapalıysa (404) ya da hesap
//  bağlı değilse (409 ACCOUNT_REQUIRED) liste BOŞ ve nedeni tek satır. Örnek
//  klavye, örnek atış, örnek tohum YOK.
//
//  ═══ ZARIN DOĞRULUĞU BURADA SORULMAZ ══════════════════════════════════════
//  DTO'larda "verified / valid" gibi bir sunucu kararı alanı YOKTUR ve
//  eklenmez (`sk_adalet_guard`): Verify, açığa çıkmış tohumla istemcide
//  `SKZar.atisDogru` ile hesaplanır (`SKAdaletKarti`). Sunucunun "doğru"
//  demesine güvenen bir kanıt kanıt değildir (not §9 D5).
//
//  ═══ İDEMPOTENT VURUŞ ═════════════════════════════════════════════════════
//  `strikeId` istemcide üretilir. Cevap gelmeden ağ düşerse aynı vuruş AYNI
//  kimlikle yeniden gider (sunucu aynı cevabı döner) — ikinci bedel kesilmez.
//  Kimlik yalnız bir cevap (başarı/başarısızlık/sunucu reddi) gelince düşer.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme (DTO)

/// Sunucunun kademe yazımı: Prisma `SkTier` (`ANCIENT_LEGENDARY`) ya da
/// saf kuralın `Tier`ı (`ancient-legendary`). İkisi de aynı kademeye çözülür.
enum SKOrsKademe {
    static func coz(_ ham: String) -> SKKademe? {
        let k = ham.lowercased().replacingOccurrences(of: "_", with: "-")
        return SKKademe(rawValue: k)
    }
}

struct SKOrsNesneDTO: Decodable, Equatable, Identifiable {
    let id: String
    /// `KEYBOARD` · `MASTER`
    let kind: String
    let tier: String
    let plus: Int
    let serial: Int
    let season: Int?
    let equipped: Bool?
    /// Trial klavye: süre sonu (sunucu saati). Trial klavye reforge edilmez.
    let trialEndsAt: String?
    /// `ACTIVE` · `EMBER` — EMBER iki anlam taşır; ayrımı `kayip`/`trial` yapar.
    let status: String?
    /// Satoshi's Keyboard (yanmış PAL): koruyucuda ya da kaybedilmiş.
    let legend: Bool?
    /// DERSLER KARAR 28 (b): kaybedilmiş Satoshi's Keyboard (`legend && EMBER`).
    let lost: Bool?
    /// Kaybedildiyse onu alan koruyucunun no'su; sunucu bilmiyorsa nil.
    let lostToKeeperNo: Int?

    var master: Bool { kind.buyukHarf(.kod) == "MASTER" }
    var kademe: SKKademe? { SKOrsKademe.coz(tier) }
    var nesne: SKForgeNesne? { kademe.map { SKForgeNesne(kademe: $0, arti: plus) } }
    var efsane: Bool { legend == true }
    /// Kaybedilen Satoshi's Keyboard deneme DEĞİLDİR (bir ad, bir anlam).
    var kayip: Bool { lost ?? (efsane && status?.buyukHarf(.kod) == "EMBER") }
    var trial: Bool { !kayip && (trialEndsAt != nil || status?.buyukHarf(.kod) == "EMBER") }
    /// Seçilebilir ve reforge'a girebilir: ne deneme ne kaybedilmiş.
    var elde: Bool { !trial && !kayip }
}

struct SKOrsKitDTO: Decodable, Equatable {
    let copy: Int
    let boost: Int
}

struct SKOrsAktifTohumDTO: Decodable, Equatable {
    let hash: String
    let nonceCount: Int?
    let rotateAt: Int?
}

struct SKOrsEsyalarDTO: Decodable, Equatable {
    let keyboards: [SKOrsNesneDTO]
    let masters: [SKOrsNesneDTO]
    let scrolls: SKOrsKitDTO
    let seed: SKOrsAktifTohumDTO
    let clientSeed: String
}

/// Bedel: gold tam · `usd` **sent** (`SkSanalDolar`) · `keys` en küçük birim.
struct SKOrsBedelDTO: Decodable, Equatable {
    let gold: Int
    let usd: Int
    let keys: Int?
}

struct SKOrsAdimDTO: Decodable, Equatable {
    /// `level` · `transform` · `max`
    let type: String
    let index: Int?
}

struct SKOrsOnizlemeDTO: Decodable, Equatable {
    let step: SKOrsAdimDTO
    let cost: SKOrsBedelDTO
    let chanceBps: Int
    /// Sunucunun engel KODU (S2-b sözleşmesi, ilk tutan): `LEGEND_LOST` › `TRIAL` › `MAX` ›
    /// `KEYS_REQUIRED` › `MASTER_MISSING`/`MASTER_LEVEL`/`MASTER_TIER` ›
    /// `MATERIAL_REQUIRED` › `NO_COPY_SCROLL` › `NO_BOOST_SCROLL` › `NO_GOLD` › `NO_FUNDS`.
    let blocker: String?
    /// Sunucunun engel cümlesi (EN+TR). Varsa katalogdan önce gelir.
    let blockerText: SKOrsEngelMetniDTO?
    let masterOk: Bool?
}

struct SKOrsEngelMetniDTO: Decodable, Equatable {
    let en: String
    let tr: String?

    /// Uygulama dili TR ve TR cümle varsa o; yoksa EN.
    var metin: String { AppLocale.code == "tr" ? (tr ?? en) : en }
}

struct SKOrsTohumDonusuDTO: Decodable, Equatable {
    let hash: String
    let rotated: Bool
}

/// Bir atış — doğrulamanın ham girdisi. Tohum açığa çıktıysa `serverSeed` dolu.
struct SKOrsAtisDTO: Decodable, Equatable {
    let nonce: Int
    let clientSeed: String
    let bps: Int
    let seedHash: String
    let serverSeed: String?
}

struct SKOrsDefterSatiriDTO: Decodable, Equatable, Identifiable {
    /// = `strikeId`
    let id: String
    let keyboardId: String
    let kind: String?
    let fromTier: String
    let fromPlus: Int
    let toTier: String
    let toPlus: Int
    let boost: Bool
    let copy: Bool
    let cost: SKOrsBedelDTO
    let chanceBps: Int
    let success: Bool
    let createdAt: String
    let roll: SKOrsAtisDTO

    var master: Bool { kind?.buyukHarf(.kod) == "MASTER" }
    var donusum: Bool { fromTier != toTier }
}

struct SKOrsSeriDTO: Decodable, Equatable {
    let currentStreak: Int
}

struct SKOrsVurusCevabiDTO: Decodable, Equatable {
    let success: Bool
    let roll: SKOrsAtisDTO
    let item: SKOrsNesneDTO
    let log: SKOrsDefterSatiriDTO
    /// Vuruştan sonra aktif tohum: `rotated` = bu vuruşla döndü (eskisi açığa çıktı).
    let seed: SKOrsTohumDonusuDTO?
    let streak: SKOrsSeriDTO?
}

struct SKOrsAcikTohumDTO: Decodable, Equatable, Identifiable {
    let id: String
    let serverSeed: String
    let hash: String
    let revealedAt: String
    /// Bilgi amaçlı; Verify kullanmaz (atışlar kendi nonce'unu taşır).
    let nonceCount: Int?
}

struct SKOrsTohumlarDTO: Decodable, Equatable {
    let revealed: [SKOrsAcikTohumDTO]
    let active: SKOrsAktifTohumDTO
}

struct SKOrsIstemciTohumuCevabiDTO: Decodable, Equatable {
    let clientSeed: String
    let seed: SKOrsAktifTohumDTO
    /// Değişimle açığa çıkan eski tohum (yoksa null).
    let revealed: SKOrsAcikTohumDTO?
}

private struct SKOrsVurusGovdesi: Encodable {
    let strikeId: String
    let keyboardId: String
    let boost: Bool
    let copy: Bool
}

private struct SKOrsIstemciTohumuGovdesi: Encodable {
    let clientSeed: String
}

// MARK: - Durum

/// Servisin dürüst hâli. Her dal ekranda TEK satır olur, hiçbiri örnek veri çizmez.
enum SKOrsDurumu: Equatable {
    case bilinmiyor
    case yukleniyor
    /// Adres yok ya da ağ düştü.
    case offline
    /// Oturum yok (oyuncu giriş yapmamış).
    case oturumYok
    /// 404 — `SK_FORGE_ENABLED` bu hesap için kapalı.
    case modulKapali
    /// 409 `ACCOUNT_REQUIRED` — h.34: bağlanmamış hesapta reforge yok.
    case hesapGerekli
    /// 429 — sunucu sınırladı (Server iki kalkanı da 429 döner); satır `SKIstekReddiSatiri`.
    case sinirli
    /// Öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97: «OFFLINE» yalan olur).
    case istekReddi
    case hazir

    var metinAnahtari: String? {
        switch self {
        case .bilinmiyor, .yukleniyor, .hazir: return nil
        case .offline: return "sk.ors.durum.offline"
        case .oturumYok: return "sk.ors.durum.hesap"   // KARAR 93: yerel oturum yok = hesap hâli, tek söz
        case .modulKapali: return "sk.ors.durum.kapali"
        case .hesapGerekli: return "sk.ors.durum.hesap"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar     // Localizable (`AppLocale.t`)
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    static func sinifla(_ e: Error) -> SKOrsDurumu {
        if let api = e as? APIError, case .server(let status, _) = api {
            switch (status, api.backendCode) {
            case (404, _): return .modulKapali
            case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
            case (429, _): return .sinirli
            case (400...499, _): return .istekReddi
            default: return .offline
            }
        }
        return .offline
    }
}

/// Vuruşun sunucu reddi — tek satır, bedel kesilmedi.
enum SKOrsVurusHatasi: Error, Equatable {
    /// 409 engel kodu · 402 NO_GOLD/NO_FUNDS · 404 KEYBOARD_NOT_FOUND.
    /// `sunucu`: reddin kendi cümlesi (`details {blocker, en, tr}`, KARAR 85;
    /// Server Blok 125 `engelHatasi`) — varsa katalogdan önce gelir.
    case engel(String, sunucu: SKOrsEngelMetniDTO? = nil)
    case ulasilamadi        // ağ — aynı strikeId ile yeniden denenebilir
    case kapali             // 404 bayrak
    case hesapGerekli       // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case sinirli            // 429 — sunucu sınırladı; aynı strikeId ile yeniden denenir (bedel kesilmedi)
    case istekReddi         // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); bedel kesilmedi

    var metinAnahtari: String {
        switch self {
        case .engel(let kod, _): return SKOrsEngelMetni.anahtar(kod)
        case .ulasilamadi: return "sk.ors.hata.ag"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        case .kapali: return "sk.ors.durum.kapali"
        case .hesapGerekli: return "sk.ors.durum.hesap"
        }
    }

    /// Oyuncunun okuduğu satır. Engelde sunucu cümlesi önce (MATERIAL_IN_USE ·
    /// MATERIAL_NOT_IDENTICAL · NO_KEYS kataloğa düşüp genel satır olmaz).
    var metin: String {
        switch self {
        case .engel(let kod, let sunucu): return SKOrsEngelMetni.metin(kod: kod, sunucu: sunucu)
        case .ulasilamadi, .kapali, .hesapGerekli, .sinirli, .istekReddi: return AppLocale.t(metinAnahtari)
        }
    }

    static func sinifla(_ e: Error) -> SKOrsVurusHatasi {
        if let api = e as? APIError, case .server(let status, _) = api {
            let kod = api.backendCode ?? ""
            // Cümle yalnız bu kodun reddiyse alınır (`blocker == kod`): yarış
            // yedeği ya da başka gövde başka kodun cümlesini yapıştırmasın.
            let d = api.backendDetails
            let sunucu: SKOrsEngelMetniDTO? = (d?["blocker"] as? String) == kod
                ? (d?["en"] as? String).map { SKOrsEngelMetniDTO(en: $0, tr: d?["tr"] as? String) }
                : nil
            switch status {
            case 402: return .engel(kod.isEmpty ? "NO_FUNDS" : kod, sunucu: sunucu)
            case 409 where kod == "ACCOUNT_REQUIRED": return .hesapGerekli
            case 403 where kod == "ACCOUNT_LINK_REQUIRED": return .hesapGerekli
            case 409: return .engel(kod, sunucu: sunucu)       // engel kodu · STRIKE_ID_REUSED
            case 404 where kod == "KEYBOARD_NOT_FOUND": return .engel(kod)
            case 400: return .engel(kod)                       // INVALID_STRIKE_ID (istemci kusuru; genel satır)
            case 401: return .hesapGerekli
            case 404: return .kapali
            case 429: return .sinirli
            case 400...499: return .istekReddi
            default: return .ulasilamadi
            }
        }
        return .ulasilamadi
    }
}

/// Engel KODU → oyuncunun okuduğu tek satırın anahtarı. Kod bilinmiyorsa
/// genel "bu adım şu an atılamaz" satırı — uydurma sebep yazılmaz.
enum SKOrsEngelMetni {
    static func anahtar(_ kod: String) -> String {
        switch kod {
        case "MASTER_MISSING": return "sk.ors.engel.masteryok"
        case "MASTER_LEVEL": return "sk.ors.engel.masterseviye"
        case "MASTER_TIER": return "sk.ors.engel.masterkademe"
        case "KEYS_REQUIRED": return "sk.ors.engel.standardbitti"
        case "MATERIAL_REQUIRED": return "sk.ors.engel.malzeme"
        case "NO_COPY_SCROLL": return "sk.ors.engel.copyyok"
        case "NO_BOOST_SCROLL": return "sk.ors.engel.boostyok"
        case "NO_GOLD": return "sk.ors.engel.goldyok"
        case "NO_FUNDS": return "sk.ors.hata.yetersiz"
        case "KEYBOARD_NOT_FOUND": return "sk.ors.engel.esyayok"
        case "LEGEND_LOST": return "sk.ors.engel.kayip"
        case "TRIAL": return "sk.ors.engel.trial"
        case "MAX": return "sk.ors.engel.tepe"
        default: return "sk.ors.engel.genel"
        }
    }

    /// Önizleme engeli: sunucu cümlesi varsa o (EN/TR), yoksa katalog.
    static func metin(kod: String, sunucu: SKOrsEngelMetniDTO?) -> String {
        sunucu?.metin ?? AppLocale.t(anahtar(kod))
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKOrsServisi {
    static let ortak = SKOrsServisi()

    private(set) var durum: SKOrsDurumu = .bilinmiyor
    private(set) var esyalar: SKOrsEsyalarDTO?
    private(set) var defter: [SKOrsDefterSatiriDTO] = []
    private(set) var tohumlar: SKOrsTohumlarDTO?
    /// Son vuruş cevabındaki seri — Streak yüzeyi (I3-d) buradan okuyabilir.
    private(set) var sonSeri: Int?

    /// Cevabı gelmemiş vuruşun kimliği (aynı vuruş yeniden denenirse aynı kimlik).
    @ObservationIgnored private var bekleyenVurus: (anahtar: String, strikeId: String)?
    @ObservationIgnored private let client = APIClient()
    /// X162: «esya» · «defter» · «tohum» yalnız EN SON çıkan okumanın yanıtıyla yazılır;
    /// vuruş cevabı uçuştaki defter okumasını geçersiz kılar (yerel defter satırı silinmez).
    @ObservationIgnored private var sira = SKYanitSirasi()

    private init() {}

    /// Ekran açılışında ve her vuruştan sonra. Adres ya da oturum yoksa ağa çıkmaz.
    func yukle() async {
        guard APIConfig.adres != nil else { durum = .offline; return }
        guard Auth.auth().currentUser != nil else { durum = .oturumYok; return }
        if esyalar == nil { durum = .yukleniyor }
        let n = sira.basla("esya")
        let nd = sira.basla("defter")
        let nt = sira.basla("tohum")
        do {
            let e: SKOrsEsyalarDTO = try await istek(Endpoint(path: "/sk/forge/items", method: .GET),
                                                     govde: Optional<EmptyRequestBody>.none)
            guard sira.yazar("esya", n) else { return }
            esyalar = e
            durum = .hazir
            // Defter ve tohumlar ikinci katmandır: düşerlerse liste boş kalır,
            // örs yine çalışır (ana durum eşyalardan okunur).
            async let d: [SKOrsDefterSatiriDTO]? = try? istek(Endpoint(path: "/sk/forge/log", method: .GET),
                                                              govde: Optional<EmptyRequestBody>.none)
            async let t: SKOrsTohumlarDTO? = try? istek(Endpoint(path: "/sk/forge/seeds", method: .GET),
                                                        govde: Optional<EmptyRequestBody>.none)
            if let d = await d, sira.yazar("defter", nd) { defter = d }
            if let t = await t, sira.yazar("tohum", nt) { tohumlar = t }
        } catch {
            // 571 (X133 deseni): panel kapanınca `.task` iptal olur — iptal OFFLINE değil; hâle ve son eşyalara dokunmaz.
            if Task.isCancelled { return }
            guard sira.yazar("esya", n) else { return }
            durum = SKOrsDurumu.sinifla(error)
            #if DEBUG
            print("[skOrs] eşyalar okunamadı: \(durum)")
            #endif
        }
    }

    /// Sunucunun önizlemesi — yerel önizlemeyi (SKForge) doğrular. Düşerse `nil`:
    /// ekran yerel hesabı gösterir, vuruşun kararını yine sunucu verir.
    func onizle(_ id: String, boost: Bool, copy: Bool) async -> SKOrsOnizlemeDTO? {
        guard durum == .hazir else { return nil }
        var e = Endpoint(path: "/sk/forge/preview/\(id)", method: .GET)
        e.queryItems = [URLQueryItem(name: "boost", value: boost ? "1" : "0"),
                        URLQueryItem(name: "copy", value: copy ? "1" : "0")]
        return try? await istek(e, govde: Optional<EmptyRequestBody>.none)
    }

    /// Tek vuruş. Başarısızlıkta eşya YANMAZ (sunucu kuralı); bedel ve scroll düşer.
    func vur(_ id: String, boost: Bool, copy: Bool) async -> Result<SKOrsVurusCevabiDTO, SKOrsVurusHatasi> {
        let anahtar = "\(id)|\(boost)|\(copy)"
        let strikeId = bekleyenVurus?.anahtar == anahtar ? bekleyenVurus!.strikeId : UUID().uuidString.lowercased()
        bekleyenVurus = (anahtar, strikeId)
        do {
            let c: SKOrsVurusCevabiDTO = try await istek(
                Endpoint(path: "/sk/forge/strike", method: .POST),
                govde: SKOrsVurusGovdesi(strikeId: strikeId, keyboardId: id, boost: boost, copy: copy))
            bekleyenVurus = nil
            sonSeri = c.streak?.currentStreak
            sira.basla("defter")   // X162: vuruş cevabı uçuştaki defter okumasından yenidir
            if !defter.contains(where: { $0.id == c.log.id }) { defter.insert(c.log, at: 0) }
            await yukle()
            return .success(c)
        } catch {
            let h = SKOrsVurusHatasi.sinifla(error)
            // Ağ düştüyse vuruş sunucuda olmuş olabilir → kimlik KALIR (aynı cevap).
            if h != .ulasilamadi, h != .sinirli { bekleyenVurus = nil }   // 429: işlenmedi, aynı strikeId kalır
            return .failure(h)
        }
    }

    /// Oyuncu tohumunu değiştirir; sunucu aktif tohumu zorla döndürür ve
    /// eskisini açığa çıkarır — Verify'ın hesaplayabileceği ilk an budur.
    func istemciTohumunuDegistir() async -> Bool {
        guard durum == .hazir else { return false }
        var bayt = [UInt8](repeating: 0, count: 8)
        for i in bayt.indices { bayt[i] = UInt8.random(in: 0...255) }
        let yeni = bayt.map { String(format: "%02x", $0) }.joined()
        let c: SKOrsIstemciTohumuCevabiDTO? = try? await istek(
            Endpoint(path: "/sk/forge/client-seed", method: .POST),
            govde: SKOrsIstemciTohumuGovdesi(clientSeed: yeni))
        guard c != nil else { return false }
        await yukle()
        return true
    }

    // MARK: - HTTP (SKCuzdanServisi deseni)

    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?) async throws -> C {
        let token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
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
