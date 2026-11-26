//
//  SKSunumKurali.swift
//  CryptoHighway · Satoshi's Keyboard · sunum paneli (M5 · I6-b)
//
//  PRESENTER'IN KURALI — kim görür, hangi düğme çizilir (saf, yalnız Foundation)
//  ============================================================================
//
//  Kaynak: `M5-MIMARI-NOTU.md` §2.1 · §3 · §8 D2 D3; sunucu sözleşmesi Server
//  `src/features/sk-sunum/sunum.service.ts` (S6-c, dal `sk-m5-sunum`).
//
//  ═══ D2 · KİM GÖRÜR ══════════════════════════════════════════════════════
//  Yalnız sunucunun `GET /sk/sunum/durum`a 200 verdiği hesap: elle atanmış
//  ADMIN rolü VE o kullanıcı için açık `SK_PRESENTER_ENABLED`. Biri yoksa
//  sunucu 404 der ve istemci jesti BAĞLAMAZ, panel kodu ÇİZİLMEZ. Cevap hiç
//  gelmezse (ağ, adres yok, 5xx) rol BİLİNMİYOR demektir ve bilinmeyen rol
//  YOK sayılır — sunucunun `sunum.ortam.ts` kapısıyla aynı yön: açılmak bir
//  KANIT ister, kapalı kalmak hiçbir şey istemez.
//
//  ═══ D3 · NE YAPAR ═══════════════════════════════════════════════════════
//  Her ortamda dört güç İSTEMCİDE koşar: `beat` · `bilgi` (ⓘ) · `sessiz` ·
//  `gecikme`. `saat` ve `zorla` yalnız sunucu listelediyse VE sunucu üretim
//  dışıysa VE hesap kum havuzundaysa VE sunucu şu an ulaşılabilirse çizilir.
//  Sunucu zaten süzüyor; istemci aynı kuralı İKİNCİ KEZ uygular (savunma
//  derinliği): üretim sunucusu yanlışlıkla `saat` gönderse de düğme yok.
//  Bilinmeyen ortam adı ÜRETİM sayılır (sunucunun fail-closed allowlist'i).
//
//  ═══ SUNUCU KAPALI ═══════════════════════════════════════════════════════
//  Panel AÇIKKEN yenileme ağa düşerse panel kapanmaz: yerel dört güç sürer,
//  sunucu güçleri gizlenir, üstte tek satır "Server offline". Yetki geri
//  alınırsa (404) panel kapanır ve jest sökülür.
//
//  ⚠ METİN İNGİLİZCE (KARAR 24 presenter istisnası): panel bir sunum aracı,
//    oyuncu yüzeyi değil; `Localizable`a girmez, `Text(verbatim:)` ile çizilir.
//    Nöbet `sk_sunum_guard` S5: panel metni yalnız bu dosyanın [K-BLOK]unda.
//

import Foundation

// MARK: - Güçler

enum SKSunumGucu: String, CaseIterable, Sendable {
    case beat, bilgi, sessiz, gecikme, saat, zorla

    /// Yalnız üretim dışı sunucuda ve kum havuzu hesabında (D3).
    var uretimDisi: Bool { self == .saat || self == .zorla }
}

/// `sunucuOrtami`. Bilinmeyen ad üretimdir (fail-closed).
enum SKSunucuOrtami: String, Sendable {
    case production, staging, local

    static func coz(_ ham: String?) -> SKSunucuOrtami {
        ham.flatMap(SKSunucuOrtami.init(rawValue:)) ?? .production
    }
}

// MARK: - Sözleşme (Server `sunum.service.ts`, alan alan)

/// `GET /sk/sunum/durum`. `acik` dışındaki alanlar OPSİYONEL: S6-c `sk`ye
/// birleşmeden önce eksik bir alan bütün cevabı düşürmesin (`ios_sozlesme_guard`
/// emsali); eksik güç = verilmemiş güç.
struct SKSunumDurumuDTO: Decodable, Equatable {
    let acik: Bool
    let roller: [String]?
    let sunucuOrtami: String?
    let guc: [String]?
    let kumHavuzu: Bool?
    let saatOfsetMs: Int64?
    let zorlaTurleri: [String]?
}

/// `POST /sk/sunum/saat` cevabı.
struct SKSunumSaatCevabiDTO: Decodable, Equatable {
    let kayitId: String?
    let oncekiMs: Int64?
    let ofsetMs: Int64?
    let epochMs: Int64?
    let iso: String?
}

/// `lfa.rules.ts` `LfaDrop` — `none` · `gold` · `item`.
struct SKSunumZorlaSonucuDTO: Decodable, Equatable {
    let kind: String
    let chance: Double?
    let gold: Int?
    let baseId: String?
    let rarity: String?
    let roll: Double?
    let affix: String?
    let affixRoll: Double?
}

/// `POST /sk/sunum/zorla/:tur` cevabı. Eşya VERİLMEZ, para YAZILMAZ: sonuç
/// sahnede gösterilir, defter sunucunun `SkSunumKaydi`.
struct SKSunumZorlaCevabiDTO: Decodable, Equatable {
    let kayitId: String?
    let tur: String?
    let seed: String?
    let runId: String?
    let sonuc: SKSunumZorlaSonucuDTO?
}

/// `GET /sk/time` (`sk.service.ts` `sunucuZamani`).
/// #436 yol 1: `saatOfsetMs` sunum ofseti (üretimde 0); eski sunucu göndermez → `nil` = 0.
struct SKSunucuZamaniDTO: Decodable, Equatable {
    let epochMs: Int64
    let iso: String?
    let saatOfsetMs: Int64?

    /// #500 · Train DUVAR SAATİ = `epochMs − saatOfsetMs` (alan yoksa 0). Server Train'i duvar saatinde tutar
    /// (#436 yol 1: karar penceresi borsa tik/mum zamanından doğar), 409 kıyası `şimdi ≥ sonKararMs` da o saatte.
    /// Train dışı yüzeyler (seri · gün · kesim · arena · deneme) ofsetli `epochMs` ile kalır.
    var duvarEpochMs: Int64 { epochMs - (saatOfsetMs ?? 0) }
}

// MARK: - Hâl

/// Sunucunun verdiği yetki (yalnız 200 + `acik`).
struct SKSunumYetkisi: Equatable {
    let ortam: SKSunucuOrtami
    let gucler: Set<SKSunumGucu>
    let roller: [String]
    let kumHavuzu: Bool
    let saatOfsetMs: Int64
    let zorlaTurleri: [String]
}

/// Bir yoklamanın ağdan bağımsız sonucu.
enum SKSunumYaniti: Equatable {
    case cevap(SKSunumDurumuDTO)
    /// HTTP hata kodu (404 · 401 · 403 · 5xx …).
    case durum(Int)
    /// Ağ, çözümleme ya da API adresi yok.
    case ulasilamadi
    /// Firebase oturumu yok.
    case oturumYok
}

enum SKSunumHali: Equatable {
    case bilinmiyor
    /// Rol ya da bayrak yok, oturum yok → jest yok, panel yok.
    case kapali
    /// Hiç cevap alınamadı → jest yok (bilinmeyen rol = yok); sonra yeniden sorulur.
    case ulasilamadi
    case acik(SKSunumYetkisi)
}

// MARK: - Kural

enum SKSunumKurali {
    static func yetki(_ d: SKSunumDurumuDTO) -> SKSunumYetkisi {
        SKSunumYetkisi(ortam: SKSunucuOrtami.coz(d.sunucuOrtami),
                       gucler: Set((d.guc ?? []).compactMap(SKSunumGucu.init(rawValue:))),
                       roller: d.roller ?? [],
                       kumHavuzu: d.kumHavuzu ?? false,
                       saatOfsetMs: d.saatOfsetMs ?? 0,
                       zorlaTurleri: d.zorlaTurleri ?? [])
    }

    /// İlk yoklama → hâl. Yalnız 200 + `acik: true` açar.
    static func hal(_ y: SKSunumYaniti) -> SKSunumHali {
        switch y {
        case .cevap(let d): return d.acik ? .acik(yetki(d)) : .kapali
        case .durum(let kod): return kod >= 500 ? .ulasilamadi : .kapali
        case .ulasilamadi: return .ulasilamadi
        case .oturumYok: return .kapali
        }
    }

    /// Panel açıkken yenileme. Ağ düşerse yetki KORUNUR ve `sunucuKapali`
    /// döner (yerel güçler sürer); 404/401/403 yetkiyi geri alır.
    static func yenile(_ onceki: SKSunumHali, _ y: SKSunumYaniti) -> (hal: SKSunumHali, sunucuKapali: Bool) {
        let yeni = hal(y)
        if yeni == .ulasilamadi {
            if case .acik = onceki { return (onceki, true) }
            return (.ulasilamadi, true)
        }
        return (yeni, false)
    }

    /// Gizli jest yalnız sunucu yetki verdiyse bağlanır.
    static func jestBaglanir(_ h: SKSunumHali) -> Bool {
        if case .acik = h { return true }
        return false
    }

    /// Panel açılabilir mi: yetki ya da (yalnız DEBUG) `-skSunum` probu.
    static func panelAcilir(_ h: SKSunumHali, probe: Bool) -> Bool {
        jestBaglanir(h) || probe
    }

    /// Bir güç panelde çizilir mi (D3).
    static func cizilir(_ g: SKSunumGucu, _ h: SKSunumHali, sunucuKapali: Bool, probe: Bool) -> Bool {
        if g.uretimDisi {
            guard case .acik(let y) = h, y.gucler.contains(g) else { return false }
            return !sunucuKapali && y.ortam != .production && y.kumHavuzu
        }
        if case .acik(let y) = h, y.gucler.contains(g) { return true }
        // Prob (DEBUG) yalnız İSTEMCİDE koşan dört gücü açar; sunucu gücü asla.
        return probe
    }

    /// `+1m`, `+10m`, `+1h` — web panelinin sıçramaları (`PresenterPanel.tsx`).
    static let saatAdimlariMs: [Int64] = [60_000, 600_000, 3_600_000]
    /// Sunucunun tavanı (`SAAT_OFSET_TAVANI_MS`, ±31 gün). İstemci aşmaz.
    static let saatTavaniMs: Int64 = 31 * 24 * 3_600_000

    /// Mevcut ofsete bir adım; tavana kırpılır.
    static func yeniOfset(_ mevcut: Int64, adim: Int64) -> Int64 {
        max(-saatTavaniMs, min(saatTavaniMs, mevcut + adim))
    }
}

// MARK: - Metin (EN · KARAR 24 presenter istisnası)

// i18n:[K-BLOK] — sunum paneli: presenter metni İngilizce kalır (DERSLER KARAR 24), oyuncu yüzeyine çıkmaz.
enum SKSunumMetni {
    static let baslik = "PRESENTER"
    static let kapat = "Close presenter"
    static let ilkDakika = "First minute"
    static let atla = "Jump to beat…"
    static let tekrar = "Replay first minute"
    static let bilgiModu = "Info mode"
    static let sessiz = "Mute"
    static let perfHud = "Perf HUD"
    static let cevap = "Response"
    static let ornekYok = "no samples yet — touch the screen"
    static let saat = "Time"
    static let hizalanmadi = "not aligned"
    static let gercek = "Real"
    static let zorla = "Force outcome"
    static let zorlaRelic = "Next drop: relic"
    static let zorlaItem = "Next drop: item"
    static let sunucuKapali = "Server offline"
    static let sunucuYok = "Server: no presenter role or flag (404)"
    static let oturumYok = "Server: not signed in"
    static let kumHavuzu = "sandbox"
    static let hata = "Server refused"
    static let bekliyor = "Waiting for the server…"

    /// Uyanışın 12 tablo satırı (`sk-prototype/src/config/onboarding-beats.ts`
    /// birebir; `waking` satırsız — `SKUyanisVuruslari` başlığı).
    static let vuruslar: [SKVurus: String] = [
        .intro: "0.0 s · Typing on a black screen",
        .prompt: "4 s · Press any key",
        .awake: "5 s · Keyboard wakes, live BTC",
        .strikeOffer: "9 s · LONG or SHORT",
        .strikeLive: "12 s · First Strike",
        .strikeResult: "27 s · Result card",
        .leaderboard: "28 s · Live leaderboard",
        .connect: "33 s · Connect a wallet",
        .identity: "40 s · Handle and trial bar",
        .arcadeCall: "48 s · Arcade round call",
        .arcadeLocked: "55 s · Round locked, Day 1",
        .arcadeResult: "1:55 · Round result",
    ]
}
