//
//  SKLfkModeller.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · `sk-lfk` sözleşmesinin istemci tipleri (I5-a)
//
//  Server `src/features/sk-lfk/lfk.service.ts` (LfkEsya · LfkBen · LaserBaslangic ·
//  LaserSonucu · OdakSeansi · LfkKosuOzeti). Odak seansı tipleri I5-b'nin
//  `SKLsaService.swift`inde doğdu; D9 (M4 notu §9) ile buraya indi — alan
//  adları ve çözümü AYNEN, LSA eski adlarıyla okur (`SKLsaService.swift`
//  takma adları).
//
//  ⚠ Para değiştiren her sayı sunucudan gelir (§4.6). Eşyanın ekrandaki
//    güç değerleri (`cekirdek`) saf çekirdekten ÖNİZLEMEdir.
//

import Foundation

// MARK: - Eşya

/// Eşyanın ekranın okuduğu kısmı. Ad ve güç adı `baseId`den yerelleştirilir
/// (sunucunun İngilizce `name`i ekrana çıkmaz).
struct SKLfkEsyaDTO: Decodable, Equatable, Identifiable {
    struct Aktif: Decodable, Equatable {
        let id: String
        let durationMs: Double
    }
    let id: String
    let baseId: String
    let rarity: String
    let plus: Int
    let roll: Double
    let affix: String
    let affixRoll: Double
    let active: Aktif
    /// `/me` ve `equip` cevaplarında var; odak seansının donanımında da.
    let equipped: Bool?
    /// Core NFT'ye çevrildiyse dolu (bugün çevirme ucu yok).
    let nftItemId: String?
    let acquiredAt: String?
    /// S5-a′ (Server `LfkEsya`): "No. 1001…" (göçten önce doğan eşyada null).
    let serial: Int?
    /// S5-a′: düştüğü sezon.
    let season: Int?
    /// S5-a′: yapılan reforge sayısı (eski sunucu yollamaz → nil).
    let reforges: Int?

    /// Saf çekirdeğin eşyası (önizleme etkileri için); tanınmayan kimlik = nil.
    var cekirdek: SKLfkEsya? {
        guard let t = SKLfkTaban(rawValue: baseId), let n = SKLfkNadirlik(rawValue: rarity),
              let e = SKLfkEk(rawValue: affix) else { return nil }
        return SKLfkEsya(taban: t, nadirlik: n, arti: plus, zar: roll, ek: e, ekZar: affixRoll)
    }

    /// Odakta çalışan iki güçten biri mi (Server `FOCUS_ACTIVES`).
    var odakGucu: Bool { active.id == "lock-on" || active.id == "lucky-strike" }

    /// LASER'da çalışan güç mü (Lock-on yalnız odakta).
    var laserGucu: Bool { active.id != "lock-on" }
}

// MARK: - Odak seansı (LSA · I5-b)

struct SKLfkGucDTO: Decodable, Equatable {
    let itemId: String
    /// Sunucu saati, ms.
    let at: Double
}

struct SKLfkOdakSonucuDTO: Decodable, Equatable {
    struct Dusus: Decodable, Equatable {
        let kind: String
        let gold: Double?
    }
    let points: Int
    let grade: String
    let gold: Double
    let equityEndP1x: Double
    let pnlPct: Double
    let trades: Int
    let wins: Int
    let maxCombo: Int
    let drops: [Dusus]
    let items: [SKLfkEsyaDTO]
    let voidReason: String?
}

struct SKLfkOdakSeansiDTO: Decodable, Equatable {
    struct Batarya: Decodable, Equatable { let gold: Double }
    let sessionId: String
    /// `OPEN` · `DONE` · `VOID`
    let status: String
    let market: String
    let durationS: Int
    let startedAt: String
    let endsAt: String
    let remainingMs: Double
    /// Maç nakdi (açık pozisyonun teminatı hariç), P1X.
    let bankrollP1x: Double
    let stakeP1x: Double
    let battery: Batarya
    let loadout: [SKLfkEsyaDTO]
    let powers: [SKLfkGucDTO]
    let result: SKLfkOdakSonucuDTO?
    /// Seansa donmuş kaldıraç (Server S5-a′ `OdakSeansi.leverage`; kuşanılmış
    /// klavye, yoksa Standard +0 = 1,0). Eski sunucu yollamaz → nil.
    let leverage: Double?
    /// Kaldıracın geldiği `SkKeyboard.id` (nil = varsayılan yuva ya da eski sunucu).
    let keyboardId: String?
    /// Seansın AÇIK pozisyonu (Server M4 LFK uçları, `odakPozisyonu`): terminalin
    /// `PositionDTO`su, `keyboard` = seansın klavyesi. Pozisyon yok / seans
    /// DONE·VOID → null; eski sunucu alanı yollamaz → yine nil.
    let position: SKPozisyonDTO?

    var acik: Bool { status == "OPEN" }
}

// MARK: - Kurul · son koşular · /me

/// Bugünün LFK kurulu (Server `board.reader.ts` `lfkBoard`): LASER + odak
/// koşularının GERÇEK satırları, kullanıcı başına en iyisi; kimse yoksa boş.
struct SKLfkKurulDTO: Decodable, Equatable {
    struct Satir: Decodable, Equatable {
        let rank: Int
        let score: Int
        let runs: Int
        let you: Bool
    }
    let windowStart: String
    let rows: [Satir]
    let you: Satir?
    let total: Int
}

/// Son koşu satırı (Server `LfkKosuOzeti`): LASER ve odak, yeniden eskiye.
struct SKLfkKosuOzetiDTO: Decodable, Equatable, Identifiable {
    /// `laser` · `focus`
    let kind: String
    let id: String
    /// `DONE` · `VOID`
    let status: String
    let at: String
    let points: Int?
    let grade: String?
    let gold: Double?
    let maxCombo: Int?
    let hits: Int?
    let misses: Int?
    let drops: Int?
    let market: String?
    let pnlPct: Double?
    let voidReason: String?

    var sayildi: Bool { status == "DONE" }
}

struct SKLfkAcikKosuDTO: Decodable, Equatable {
    let runId: String
    let startedAt: String
    let expiresAt: String
}

/// Forge zarı (`+` · reforge). S5-a′'den beri `open:true`; `seed` sıradaki
/// atışın taahhüdüdür (vuruştan ÖNCE yüzeyde, M2 not §9 D5). Eski sunucu
/// `open:false` + `code` yollar, `seed` yok.
struct SKLfkForgeDTO: Decodable, Equatable {
    struct Tohum: Decodable, Equatable {
        let hash: String
        let nonceCount: Int?
        let rotateAt: Int?
    }
    let open: Bool
    let code: String?
    let seed: Tohum?
    let clientSeed: String?
}

/// `POST /sk/lfk/items/:id/{plus,reforge}` ve forge-log satırı (Server
/// `DemirciSonucu`). Sonucun HEPSİ sunucunun: `success`, atışlar, yeni eşya.
/// İstemci zar atmaz; açığa çıkmış atışı yalnız DENETLER (`SKAdaletDogrulama`).
struct SKLfkDemirciSonucuDTO: Decodable, Equatable, Identifiable {
    struct Tohum: Decodable, Equatable {
        let hash: String
        let rotated: Bool
    }
    let attemptId: String
    /// `plus` · `reforge`
    let action: String
    /// `+`: zar eşiğin altına düştü mü · reforge: her zaman true.
    let success: Bool
    let costGold: Int
    /// `+`: eşik (bps) · reforge: null.
    let chanceBps: Int?
    /// Sırayla (`+` 1 · reforge 2); `serverSeed` yalnız tohum açığa çıktıysa dolu.
    let rolls: [SKOrsAtisDTO]
    /// Sıradaki atışın taahhüdü (dönüş olduysa YENİ tohumun hash'i).
    let seed: Tohum
    let item: SKLfkEsyaDTO
    let createdAt: String

    var id: String { attemptId }
    var reforge: Bool { action == "reforge" }
}

/// `GET /sk/lfk/me`. LSA'nın okuduğu üç alan (`loadout` · `openFocus` ·
/// `board`) eskisi gibi zorunlu çözülür; LFK sayfasının alanları ESNEK
/// çözülür (eksik ya da beklenmedik biçimde gelirse nil — LSA'nın okuması
/// bu alanlar yüzünden düşmez; D9 "LSA davranışı değişmez").
struct SKLfkBenDTO: Decodable, Equatable {
    let loadout: [SKLfkEsyaDTO]
    let openFocus: SKLfkOdakSeansiDTO?
    let board: SKLfkKurulDTO
    let items: [SKLfkEsyaDTO]?
    let slots: Int?
    let runs: [SKLfkKosuOzetiDTO]?
    let openRun: SKLfkAcikKosuDTO?
    let forge: SKLfkForgeDTO?

    private enum K: String, CodingKey { case loadout, openFocus, board, items, slots, runs, openRun, forge }

    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: K.self)
        loadout = try c.decode([SKLfkEsyaDTO].self, forKey: .loadout)
        openFocus = try c.decodeIfPresent(SKLfkOdakSeansiDTO.self, forKey: .openFocus)
        board = try c.decode(SKLfkKurulDTO.self, forKey: .board)
        items = try? c.decodeIfPresent([SKLfkEsyaDTO].self, forKey: .items)
        slots = try? c.decodeIfPresent(Int.self, forKey: .slots)
        runs = try? c.decodeIfPresent([SKLfkKosuOzetiDTO].self, forKey: .runs)
        openRun = try? c.decodeIfPresent(SKLfkAcikKosuDTO.self, forKey: .openRun)
        forge = try? c.decodeIfPresent(SKLfkForgeDTO.self, forKey: .forge)
    }
}

// MARK: - LASER

/// `POST /sk/lfk/laser/start` (Server `LaserBaslangic`).
struct SKLaserBaslangicDTO: Decodable, Equatable {
    let runId: String
    let seed: String
    /// `seedHash("\(seed):\(runId)")` — hedef kodları bununla.
    let targetSeed: Double
    let loadout: [SKLfkEsyaDTO]
    let startedAt: String
    let expiresAt: String
    /// true = açık koşu geri döndü (yeni tohum verilmedi).
    let resumed: Bool
}

/// Sunucunun drop'u (Server `LfaDrop`).
struct SKLaserDususDTO: Decodable, Equatable {
    /// `none` · `gold` · `item`
    let kind: String
    let chance: Double
    let gold: Double?
    let baseId: String?
    let rarity: String?
}

/// `POST /sk/lfk/laser/finish` (Server `LaserSonucu`) — sayıların HEPSİ sunucunun.
struct SKLaserSonucuDTO: Decodable, Equatable {
    let runId: String
    let status: String
    let points: Int
    let quality: Double
    let grade: String
    /// Ödenen gold (tamsayı).
    let gold: Double
    let runGold: Double
    let pouchGold: Double
    let hits: Int
    let misses: Int
    let wrong: Int
    let maxCombo: Int
    let avgReactionRatio: Double
    let drops: [SKLaserDususDTO]
    let items: [SKLfkEsyaDTO]
    let finishedAt: String
}

/// `POST /sk/lfk/items/:id/equip` → `{ item, loadout }`.
struct SKLfkTakmaDTO: Decodable, Equatable {
    let item: SKLfkEsyaDTO
    let loadout: [SKLfkEsyaDTO]
}
