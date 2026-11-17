//
//  SKAjan.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · SK·AI komut ayrıştırıcı (M1-D I-d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Klavyenin kural tabanlı ajanı (LLM yok; h.25 sonraki taş). Oyuncunun
//  yazdığı cümleyi bir EYLEME ve bir SÖZE çevirir. Eylem formu doldurur,
//  tetik yazar, CLOSE tuşunu KURAR, mod değiştirir, ekran açar, okuma ister.
//  Ajan hiçbir zaman kendisi basmaz: tuş oyuncunundur (prototip: *"It never
//  opens or closes a position: the player always presses the key."*).
//
//  Kaynak: `sk-prototype/src/sim/agent.ts` — `AGENT_SCOPE` · `parseCommand`
//  · `conditionReply` · `ROUTES` · `GLOSSARY`. Sıra ve düzenli ifadeler
//  birebir; `sk_cekirdek` nöbeti EYLEM şeklini (tür + alanlar) prototiple
//  karşılaştırır.
//
//  ═══ SÖZ AYRI, METİN AYRI ═════════════════════════════════════════════════
//  Bu dosya cümle ÜRETMEZ: `SKAjanSoz` bir anahtar + değerlerdir; metin
//  ekranda `AppLocale` ile EN/TR okunur (`SKAjanSozMetni`). Prototipin
//  İngilizce cümleleri tek dillidir; bu çekirdek dil bilmez ve o yüzden
//  sınanabilir kalır.
//
//  ═══ HENÜZ YOK (mimari notu §9 D2) ════════════════════════════════════════
//  `watch` · `condition` · gerçek takas sunucu bildirimi / cüzdan ister
//  (M3 `sk-ajan`). Ayrıştırıcı bunları prototiple AYNI biçimde tanır (eşlik
//  ölçülür); yüzey dürüst "not yet" der ve çipler görünür kalır.
//

import Foundation

// MARK: - Kapsam

/// Ajanın kademeyle büyüyen kapsamı (`AGENT_SCOPE`).
public struct SKAjanKapsam: Equatable, Sendable {
    public let izleme: Int
    public let kosul: Int
    public let derin: Bool
    public let caprazPiyasa: Bool
}

/// Ajanın anladığı bir rota (`AgentRoute`) — prototip yolu `rawValue`.
public enum SKAjanRota: String, CaseIterable, Sendable {
    case terminal = "/terminal"
    case arcade = "/arcade"
    case events = "/events"
    case manipulation = "/manipulation"
    case launch = "/launch"
    case lfa = "/lfa"
    case mergeFall = "/merge-fall"
    case duel = "/arena/duel"
    case royale = "/arena/royale"
    case forge = "/forge"
    case packs = "/packs"
    case inventory = "/inventory"
    case leaderboards = "/leaderboards"
    case legend = "/legend"
    case council = "/council"
    case vote = "/vote"
    case hall = "/hall"
    case streak = "/streak"
    /// Görev önerisinin hedefi (D-a, 2026-10-08): prototipte görevler `/streak`
    /// sayfasındaydı; CH'de görevler Activity › DAILY QUESTS şeridinde (M0:
    /// "DAILY OPS = CH quests + SK görevleri tek liste"). Rota prototipte yok;
    /// iOS'ta Activity'nin görev çıpasına gider (`SKYol.dailyQuests`).
    case quests = "/activity#quests"
    case invite = "/invite"
    case wallet = "/wallet"
    case profile = "/profile"
    case transparency = "/transparency"
}

public enum SKAjanKosulYonu: String, Sendable { case above, below }

/// Bir bekleme koşulu (`AgentCondition`in kimliksiz hâli).
public struct SKAjanKosul: Equatable, Sendable {
    public let sembol: String
    public let yon: SKAjanKosulYonu
    public let fiyat: Double
    public let sonra: SKYon?
}

/// Ajanın eylemi (`AgentAction`). Yüzey uygular; ajan basmaz.
public enum SKAjanEylem: Equatable, Sendable {
    case onDoldur(sembol: String?, yon: SKYon?, marj: Double?)
    case tetikler(tp: Double?, sl: Double?, trailPct: Double?)
    case kapat
    case mod(SKMod)
    case git(SKAjanRota)
    case izle([String])
    case izlemeyiBirak([String])
    case kosul(SKAjanKosul)
    case kosullariTemizle
    case okuma(sembol: String)
    case gercekTakas(SKTakasIstegi)
}

/// Sözlük konuları (`GLOSSARY`) — sıra prototiple aynı; ilk eşleşen kazanır.
public enum SKAjanSozlukKonusu: String, CaseIterable, Sendable {
    case h2o, keys, gold, leverage, battery, liquidation, forge, packs, cutoff,
         ranked, fun, royale, duel, arcade, lfa, mergeFall, manipulation,
         keeper, perps, chat, notifications
}

/// Ajanın sözü — anahtar + değerler; metin yüzeyde EN/TR.
public enum SKAjanSoz: Equatable, Sendable {
    case bosSoyle
    case yardim(kademeAdi: String, izlemeKapasitesi: Int, kosulKapasitesi: Int)
    case tetigiBenCekmem
    case gercekTakasSoyle
    case gercekTakasHazir(SKTakasIstegi)
    case oyunMuGercekMi
    case rehber
    case kapatKuruldu
    case tetikSayiIste(alan: String)
    /// X404 · Onay 296 kalem 1 (a) + Ş1: marjın sayı kelimesi belirsiz ya da okunamaz → tp yoluyla
    /// aynı rol, aynı söz (`sk.ajan.tetikSayiIste` «long sol» «250»); eylem yok.
    case marjSayiIste
    case tetikFormda(alan: String, deger: Double)
    case modZaten(SKMod)
    case modGecis(SKMod, denemeKlavyesi: Bool)
    case kosullarTemizlendi(Int)
    case kosulYok
    case kosulKademeKapali(kademeAdi: String, izlemeKapasitesi: Int)
    case kosulPiyasaFiyatIste
    case kosulKapasiteDolu(kademeAdi: String, kosulKapasitesi: Int)
    case kosulBekliyor(SKAjanKosul, simdiki: Double?, zatenOrada: Bool)
    case kosulListesiBos(kosulKapasitesi: Int)
    case izlemeBirakildi([String])
    case izlenenYok
    case izleniyor([String])
    case izleSoyle(kademeAdi: String, izlemeKapasitesi: Int)
    case izlemeKapasiteDolu(kademeAdi: String, izlemeKapasitesi: Int, izlenen: [String])
    case izlemeyeAlindi([String])
    case okuyor(sembol: String)
    case emirHazir(yon: SKYon?, sembol: String?, marj: Double?, kaldiracNotu: SKAjanKaldiracNotu?)
    case pozisyonYok
    case pozisyonlar([SKAjanPozisyon])
    case gorevler
    /// Görevler sunucuda kapalı (`QUESTS_ENABLED`): düğme yok, dürüst cümle (KARAR 61).
    case gorevlerKapali
    case deneme
    case bakiyeYok
    case bakiye(usd: Double, gold: Double?, h2o: Double?, bataryaSayisi: Int?, kaldirac: Double)
    case aciliyor(SKAjanRota)
    case sozluk(SKAjanSozlukKonusu, kaldirac: Double?)
    case selam
    case kimsin
    case satoshi
    case tesekkur
    case varsayilan
}

/// "Kaldıraç klavyeden gelir: X 2.0x açar, 5x değil."
public struct SKAjanKaldiracNotu: Equatable, Sendable {
    public let klavyeAdi: String?
    public let kaldirac: Double
    public let istenen: Double
}

public struct SKAjanPozisyon: Equatable, Sendable {
    public let sembol: String
    public let yon: SKYon
    public let kaldirac: Double
    public let pnlNet: Double
    public let pnlPct: Double
    public let likFiyati: Double
    public let fiyat: Double

    public init(sembol: String, yon: SKYon, kaldirac: Double, pnlNet: Double, pnlPct: Double, likFiyati: Double, fiyat: Double) {
        self.sembol = sembol; self.yon = yon; self.kaldirac = kaldirac
        self.pnlNet = pnlNet; self.pnlPct = pnlPct; self.likFiyati = likFiyati; self.fiyat = fiyat
    }

    /// Likidasyona uzaklık, yüzde (`positionText`).
    public var likUzakligiPct: Double { abs(fiyat - likFiyati) / fiyat * 100 }
    /// "Tight: say close" eşiği (prototip 1.5).
    public var dar: Bool { likUzakligiPct < 1.5 }
}

/// Ajanın gördüğü dünya (`AgentContext`). Hepsi dışarıdan; ajan hiçbir şey okumaz.
public struct SKAjanBaglam: Sendable {
    public var kaldirac: Double?
    public var klavyeAdi: String?
    public var kademe: SKKademe?
    public var mod: SKMod?
    public var sembol: String?
    public var fiyatlar: [String: Double] = [:]
    public var bakiye: (usd: Double, gold: Double?, h2o: Double?)?
    public var pozisyonlar: [SKAjanPozisyon] = []
    public var izlenen: [String] = []
    public var kosulSayisi = 0
    public var denemeKlavyesi = false
    /// Günlük Görevler açık mı (`QuestHomeViewModel.home?.available`); bilinmiyorsa `nil`
    /// → yer cümlesi var, düğme yok (KARAR 61: cümle yalnız doğruyken).
    public var gorevlerAcik: Bool? = nil

    public init(kaldirac: Double? = nil, klavyeAdi: String? = nil, kademe: SKKademe? = nil, mod: SKMod? = nil,
                sembol: String? = nil, fiyatlar: [String: Double] = [:],
                bakiye: (usd: Double, gold: Double?, h2o: Double?)? = nil,
                pozisyonlar: [SKAjanPozisyon] = [], izlenen: [String] = [], kosulSayisi: Int = 0,
                denemeKlavyesi: Bool = false, gorevlerAcik: Bool? = nil) {
        self.kaldirac = kaldirac; self.klavyeAdi = klavyeAdi; self.kademe = kademe; self.mod = mod
        self.sembol = sembol; self.fiyatlar = fiyatlar; self.bakiye = bakiye
        self.pozisyonlar = pozisyonlar; self.izlenen = izlenen; self.kosulSayisi = kosulSayisi
        self.denemeKlavyesi = denemeKlavyesi; self.gorevlerAcik = gorevlerAcik
    }
}

public struct SKAjanCevap: Equatable, Sendable {
    public let soz: SKAjanSoz
    public let eylem: SKAjanEylem?
    /// Yanında bir düğme: "Open quests →" (`suggest`).
    public let oneri: SKAjanRota?

    init(_ soz: SKAjanSoz, _ eylem: SKAjanEylem? = nil, oneri: SKAjanRota? = nil) {
        self.soz = soz; self.eylem = eylem; self.oneri = oneri
    }
}

// MARK: - Ajan

public enum SKAjan {

    /// Aynı kalite her klavyede; kapsam kademeyle büyür (`AGENT_SCOPE`).
    public static let kapsamlar: [SKKademe: SKAjanKapsam] = [
        .standard: SKAjanKapsam(izleme: 1, kosul: 0, derin: false, caprazPiyasa: false),
        .paragon: SKAjanKapsam(izleme: 2, kosul: 1, derin: false, caprazPiyasa: false),
        .ancient: SKAjanKapsam(izleme: 3, kosul: 2, derin: true, caprazPiyasa: false),
        .legendary: SKAjanKapsam(izleme: 4, kosul: 3, derin: true, caprazPiyasa: false),
        .ancientLegendary: SKAjanKapsam(izleme: 4, kosul: 5, derin: true, caprazPiyasa: true),
        .primal: SKAjanKapsam(izleme: 4, kosul: 8, derin: true, caprazPiyasa: true),
        .pal: SKAjanKapsam(izleme: 4, kosul: 12, derin: true, caprazPiyasa: true),
    ]

    public static func kapsam(_ kademe: SKKademe?) -> SKAjanKapsam { kapsamlar[kademe ?? .standard]! }

    /// Terminalin dört piyasası (`MARKETS`): kimlik → ad.
    public static let pazarlar: [(id: String, ad: String)] = [
        ("BTC", "Bitcoin"), ("ETH", "Ethereum"), ("SOL", "Solana"), ("JUP", "Jupiter"),
    ]

    /// İzlenen piyasa hızlı hareket eşiği, 5 dk (`WATCH_MOVE_PCT`).
    public static let izlemeHareketPct: [String: Double] = ["BTC": 0.4, "ETH": 0.6, "SOL": 0.8, "JUP": 1.2]
    public static let izlemePenceresiMs = 5 * 60_000

    // ── Rotalar (sıra prototiple aynı; ilk eşleşen kazanır) ───────────────
    static let rotalar: [(rota: SKAjanRota, desen: String)] = [
        (.royale, #"\broyale\b"#),
        (.duel, #"\bduels?\b|\barena\b|\bpvp\b"#),
        (.mergeFall, #"\bmerge ?fall\b"#),
        (.lfa, #"\blfa\b|\blaser focus\b"#),
        (.launch, #"\blaunch(pad)?\b"#),
        (.manipulation, #"\bmanipulation\b"#),
        (.events, #"\bevent markets?\b|\bevents\b"#),
        (.arcade, #"\barcade\b"#),
        (.forge, #"\b(re)?forge\b|\banvil\b"#),
        (.packs, #"\bpacks?\b|\bcrates?\b"#),
        (.inventory, #"\binventory\b|\bitems\b"#),
        (.leaderboards, #"\bleaderboards?\b|\bboards?\b|\branks?\b"#),
        (.legend, #"\blegend\b|\bkeeper\b|\bthrone\b"#),
        (.council, #"\bcouncil\b"#),
        (.vote, #"\bvote\b|\bvoting\b"#),
        (.hall, #"\bhall\b|\bchampions\b"#),
        (.streak, #"\bstreak\b"#),
        (.invite, #"\binvites?\b|\bgifts?\b"#),
        (.wallet, #"\bwallet\b"#),
        (.profile, #"\bprofile\b"#),
        (.transparency, #"\btransparency\b|\btreasury\b"#),
        (.terminal, #"\bterminal\b"#),
    ]

    static let sozluk: [(konu: SKAjanSozlukKonusu, desen: String)] = [
        (.h2o, #"\bh2o\b|\bwater\b"#),
        (.keys, #"\bkeys?\b"#),
        (.gold, #"\bgold\b"#),
        (.leverage, #"\bleverage\b"#),
        (.battery, #"\bbatter(y|ies)\b"#),
        (.liquidation, #"\bliquidat"#),
        (.forge, #"\b(re)?forge\b|\bscrolls?\b|\bmaster\b"#),
        (.packs, #"\bpacks?\b"#),
        (.cutoff, #"\bcutoff\b"#),
        (.ranked, #"\bcraft\b|\branked\b"#),
        (.fun, #"\bplay\b|\bfun\b"#),
        (.royale, #"\broyale\b"#),
        (.duel, #"\bduels?\b|\belo\b"#),
        (.arcade, #"\barcade\b"#),
        (.lfa, #"\blfa\b|\blaser\b"#),
        (.mergeFall, #"\bmerge ?fall\b"#),
        (.manipulation, #"\bmanipulation\b|\blaunch\b"#),
        (.keeper, #"\bkeeper\b|\bthrone\b|\bsatoshi’?s keyboard\b"#),
        (.perps, #"\bperps\b|\bflow\b"#),
        (.chat, #"\bchat\b"#),
        (.notifications, #"\bnotifications?\b"#),
    ]

    // ── Yardımcılar ───────────────────────────────────────────────────────

    static func eslesir(_ desen: String, _ metin: String) -> Bool {
        guard let re = try? NSRegularExpression(pattern: desen) else { return false }
        return re.firstMatch(in: metin, range: NSRange(metin.startIndex..., in: metin)) != nil
    }

    static func yakala(_ desen: String, _ metin: String) -> [String]? {
        guard let re = try? NSRegularExpression(pattern: desen),
              let m = re.firstMatch(in: metin, range: NSRange(metin.startIndex..., in: metin))
        else { return nil }
        return (0..<m.numberOfRanges).map { i in
            guard let r = Range(m.range(at: i), in: metin) else { return "" }
            return String(metin[r])
        }
    }

    /// `toNumber`: `$`, `%`, `x` atılır; ayraçları `SKAjanKomut.miktarOkuma`
    /// çözer (X404: virgül eskiden hep silinirdi, TR «tp 1,5» → 15). Belirsiz
    /// (`1,500`) ve okunamayan → `.nan` (istek yok, yeniden sorulur).
    static func sayi(_ s: String) -> Double { sayiOkuma(s).deger ?? .nan }

    static func sayiOkuma(_ s: String) -> SKMiktarOkuma {
        var t = s
        for c in ["$", "%", "x", "X"] { t = t.replacingOccurrences(of: c, with: "") }
        return SKAjanKomut.miktarOkuma(t)
    }

    /// `parsePrice`: `>`, `<`, `>=`, `<=` öneki atılır; `$1,250.5` ve `82k` okunur
    /// (ayraçlar `SKAjanKomut.miktarOkuma`, X404).
    static func fiyatOku(_ kelime: String) -> Double { fiyatOkuma(kelime).deger ?? .nan }

    static func fiyatOkuma(_ kelime: String) -> SKMiktarOkuma {
        var w = kelime
        for onek in [">=", "<=", ">", "<"] where w.hasPrefix(onek) { w = String(w.dropFirst(onek.count)); break }
        guard eslesir(#"^\$?\d(?:[\d.,]*\d)?k?$"#, w) else { return .gecersiz }
        var t = w
        for c in ["$", "k"] { t = t.replacingOccurrences(of: c, with: "") }
        let o = SKAjanKomut.miktarOkuma(t)
        guard case .deger(let n) = o else { return o }
        return .deger(w.hasSuffix("k") ? n * 1_000 : n)
    }

    static func piyasalar(_ kelimeler: [String]) -> [String] {
        pazarlar.filter { kelimeler.contains($0.id.lowercased()) || kelimeler.contains($0.ad.lowercased()) }.map(\.id)
    }

    static func kademeAdi(_ k: SKKademe?) -> String { SKKlavyeMerdiveni.kademeAdi(k ?? .standard) }

    /// Sunucunun verdiği kaldıraçtan kademe: klavyeyi sunucu bilir, iOS'ta
    /// kuşanılan klavye kaydı M2'de doğar; o güne dek kademe bantlardan okunur
    /// (`SKKlavyeMerdiveni.bantlar`: başlangıç ≤ x < bitiş; 250 = PAL).
    public static func kademe(kaldirac x: Double?) -> SKKademe? {
        guard let x, x > 0 else { return nil }
        for b in SKKlavyeMerdiveni.bantlar where x >= b.baslangic && (x < b.bitis || b.id == .pal) { return b.id }
        return nil
    }

    // ── Komut ─────────────────────────────────────────────────────────────

    /// `parseCommand` — birebir sıra.
    public static func komut(_ girdi: String, _ b: SKAjanBaglam) -> SKAjanCevap {
        var text = girdi.lowercased()
        text = (try? NSRegularExpression(pattern: #"[?!.,;:]+(?=\s|$)"#))
            .map { $0.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "") } ?? text
        text = (try? NSRegularExpression(pattern: #"\s+"#))
            .map { $0.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: " ") } ?? text
        text = text.trimmingCharacters(in: .whitespaces)
        let words = text.split(separator: " ").map(String.init).filter { !$0.isEmpty }
        let kapsam = kapsam(b.kademe)
        let kademeAdi = kademeAdi(b.kademe)
        if words.isEmpty { return SKAjanCevap(.bosSoyle) }

        if text == "help" || text == "?" || eslesir(#"\bwhat can you do\b|\bcommands\b"#, text) {
            return SKAjanCevap(.yardim(kademeAdi: kademeAdi, izlemeKapasitesi: kapsam.izleme, kosulKapasitesi: kapsam.kosul))
        }

        if eslesir(#"\bfor me\b|\bauto ?trade\b|\bautopilot\b|\bby yourself\b|\bon your own\b"#, text) {
            return SKAjanCevap(.tetigiBenCekmem)
        }

        let takasFiili = eslesir(#"\b(buy|sell|swap)\b"#, text)
        if takasFiili && eslesir(#"\bjupiter\b|\bon-?chain\b|\bmy wallet\b|\breal\b"#, text) {
            guard let tx = SKAjanKomut.takasAyristir(text) else { return SKAjanCevap(.gercekTakasSoyle) }
            return SKAjanCevap(.gercekTakasHazir(tx), .gercekTakas(tx))
        }
        if takasFiili && eslesir(#"\b(h2o|keys|usdc)\b"#, text) {
            return SKAjanCevap(.oyunMuGercekMi)
        }

        if eslesir(#"\bguide\b|\bwhat next\b|\bwhat should i do\b|\bfirst steps?\b|\bnext step\b"#, text) {
            // Rehber (ilk adımlar) M3'te; bugün dürüst tek cümle + Günlük Görevler önerisi
            // (D-a: hedef Activity'nin görev çıpası; görevler açıkken düğme).
            return SKAjanCevap(.rehber, oneri: b.gorevlerAcik == true ? .quests : nil)
        }

        if words[0] == "close" {
            return SKAjanCevap(.kapatKuruldu, .kapat)
        }

        if words[0] == "tp" || words[0] == "sl" || words[0] == "trail" {
            let deger = sayi(words.count > 1 ? words[1] : "")
            guard deger > 0 else { return SKAjanCevap(.tetikSayiIste(alan: words[0])) }
            let eylem: SKAjanEylem = words[0] == "trail" ? .tetikler(tp: nil, sl: nil, trailPct: deger)
                : words[0] == "tp" ? .tetikler(tp: deger, sl: nil, trailPct: nil)
                : .tetikler(tp: nil, sl: deger, trailPct: nil)
            return SKAjanCevap(.tetikFormda(alan: words[0], deger: deger), eylem)
        }

        // Prototip `craft|play`; ürün dili Fun/Ranked — ikisi de anlaşılır.
        if let g = yakala(#"^(?:(?:switch|go|change|move|back)\s+(?:to\s+|into\s+)?)?(craft|play|ranked|fun)(?:\s+mode)?$"#, text) {
            let hedef: SKMod = (g[1] == "craft" || g[1] == "ranked") ? .ranked : .fun
            if b.mod == hedef { return SKAjanCevap(.modZaten(hedef)) }
            return SKAjanCevap(.modGecis(hedef, denemeKlavyesi: b.denemeKlavyesi), .mod(hedef))
        }

        if eslesir(#"\b(clear|cancel|remove|delete|stop)\b.*\b(alerts?|conditions?)\b"#, text) {
            return b.kosulSayisi > 0 ? SKAjanCevap(.kosullarTemizlendi(b.kosulSayisi), .kosullariTemizle) : SKAjanCevap(.kosulYok)
        }
        if eslesir(#"\b(alert|when|if|notify|tell me|ping me|wake me)\b"#, text)
            && (eslesir(#"\b(above|over|below|under|hits|reaches|crosses|breaks|loses)\b"#, text) || eslesir(#"[<>]"#, text)) {
            return kosulCevabi(text, words, b)
        }
        if eslesir(#"\b(alerts|conditions)\b"#, text) {
            if kapsam.kosul == 0 { return SKAjanCevap(.kosulKademeKapali(kademeAdi: kademeAdi, izlemeKapasitesi: kapsam.izleme)) }
            return SKAjanCevap(.kosulListesiBos(kosulKapasitesi: kapsam.kosul))
        }

        if eslesir(#"\bunwatch\b|\bstop watching\b"#, text) {
            let adli = piyasalar(words)
            let hedefler = adli.isEmpty ? b.izlenen : adli
            return hedefler.isEmpty ? SKAjanCevap(.izlenenYok) : SKAjanCevap(.izlemeBirakildi(hedefler), .izlemeyiBirak(hedefler))
        }
        if eslesir(#"\bwatch(ing|list)?\b"#, text) {
            let mevcut = b.izlenen
            let adli = eslesir(#"\ball\b|\beverything\b"#, text) ? pazarlar.map(\.id) : piyasalar(words)
            if adli.isEmpty {
                return mevcut.isEmpty ? SKAjanCevap(.izleSoyle(kademeAdi: kademeAdi, izlemeKapasitesi: kapsam.izleme))
                    : SKAjanCevap(.izleniyor(mevcut))
            }
            var sonraki = mevcut
            for m in adli where !sonraki.contains(m) { sonraki.append(m) }
            if sonraki.count > kapsam.izleme {
                return SKAjanCevap(.izlemeKapasiteDolu(kademeAdi: kademeAdi, izlemeKapasitesi: kapsam.izleme, izlenen: mevcut))
            }
            return SKAjanCevap(.izlemeyeAlindi(sonraki), .izle(adli))
        }

        let soru = eslesir(#"\b(what|whats|what’s|explain|why|how does|how do)\b"#, text)

        if !soru && eslesir(#"\b(brief|analy[sz]e|analysis|reading|outlook|trend|how is|how’s|hows|looking)\b"#, text) {
            let m = piyasalar(words).first ?? b.sembol ?? "BTC"
            return SKAjanCevap(.okuyor(sembol: m), .okuma(sembol: m))
        }

        let piyasa = piyasalar(words).first
        let yon: SKYon? = words.contains(where: { $0 == "long" || $0 == "buy" }) ? .long
            : words.contains(where: { $0 == "short" || $0 == "sell" }) ? .short : nil
        if !soru && (yon != nil || (piyasa != nil && words.count <= 3)) {
            let sayiKelimeleri = words.filter { eslesir(#"^\$?\d(?:[\d.,]*\d)?$"#, $0) }
            // X404 · KARAR (B) + Onay 296 Ş1: belirsiz (`1,500`) ya da okunamayan (`1,2,3`) marj → istek YOK,
            // ön dolum yok; tp yoluyla aynı söz (`.marjSayiIste` → `sk.ajan.tetikSayiIste`).
            if sayiKelimeleri.contains(where: { sayiOkuma($0).deger == nil }) { return SKAjanCevap(.marjSayiIste) }
            let miktarKelimesi = sayiKelimeleri.first
            let kaldiracKelimesi = words.first { eslesir(#"^\d+(\.\d+)?x$"#, $0) }
            let marj = miktarKelimesi.map(sayi)
            var notu: SKAjanKaldiracNotu?
            if let kk = kaldiracKelimesi, let k = b.kaldirac, case let istenen = sayi(kk), !istenen.isNaN, istenen != k {
                notu = SKAjanKaldiracNotu(klavyeAdi: b.klavyeAdi, kaldirac: k, istenen: istenen)
            }
            return SKAjanCevap(.emirHazir(yon: yon, sembol: piyasa, marj: marj, kaldiracNotu: notu),
                               .onDoldur(sembol: piyasa, yon: yon, marj: marj))
        }

        if eslesir(#"\b(my )?positions?\b|\bpnl\b|\bhow am i doing\b"#, text) {
            return b.pozisyonlar.isEmpty ? SKAjanCevap(.pozisyonYok) : SKAjanCevap(.pozisyonlar(b.pozisyonlar))
        }
        if eslesir(#"\bquests?\b|\btasks?\b|\bmissions?\b"#, text) {
            // D-a (2026-10-08): görevlerin evi Activity › DAILY QUESTS, StreakHub değil
            // (orada görev şeridi yok). Kapalıysa dürüst cümle, düğme yok; bilinmiyorsa düğme yok.
            if b.gorevlerAcik == false { return SKAjanCevap(.gorevlerKapali) }
            return SKAjanCevap(.gorevler, oneri: b.gorevlerAcik == true ? .quests : nil)
        }
        if !soru && eslesir(#"\btrial\b"#, text) { return SKAjanCevap(.deneme) }
        if !soru && (eslesir(#"\bbalances?\b|\bhow much\b|\bmy (gold|h2o|keys|money)\b"#, text)
                     || eslesir(#"^(gold|h2o|keys|usd|money)$"#, text)) {
            guard let bk = b.bakiye else { return SKAjanCevap(.bakiyeYok, oneri: .wallet) }
            let lev = b.kaldirac ?? 1
            // Gold bilinmiyorsa batarya sayısı da bilinmez (H2O'nun kaynağı M2'de doğar).
            let batarya = bk.gold.map { Int((($0 + 1e-9) / lev).rounded(.down)) }
            return SKAjanCevap(.bakiye(usd: bk.usd, gold: bk.gold, h2o: bk.h2o, bataryaSayisi: batarya, kaldirac: lev), oneri: .wallet)
        }

        if let r = rotalar.first(where: { eslesir($0.desen, text) }),
           !soru, eslesir(#"\b(open|go|take me|show|visit|jump|join|start|enter)\b"#, text) || words.count <= 2 {
            return SKAjanCevap(.aciliyor(r.rota), .git(r.rota))
        }

        if let k = sozluk.first(where: { eslesir($0.desen, text) }) {
            return SKAjanCevap(.sozluk(k.konu, kaldirac: b.kaldirac))
        }

        if eslesir(#"\b(gm|gn|hello|hi|hey|yo)\b"#, text) { return SKAjanCevap(.selam) }
        if eslesir(#"\bwho are you\b|\bwhat are you\b|\byour name\b"#, text) { return SKAjanCevap(.kimsin) }
        if eslesir(#"\bsatoshi\b|\b2009\b"#, text) { return SKAjanCevap(.satoshi) }
        if eslesir(#"\bthanks?\b|\bthank you\b|\bty\b"#, text) { return SKAjanCevap(.tesekkur) }

        return SKAjanCevap(.varsayilan)
    }

    /// `conditionReply` — birebir.
    static func kosulCevabi(_ text: String, _ words: [String], _ b: SKAjanBaglam) -> SKAjanCevap {
        let kapsam = kapsam(b.kademe)
        let kademeAdi = kademeAdi(b.kademe)
        if kapsam.kosul == 0 { return SKAjanCevap(.kosulKademeKapali(kademeAdi: kademeAdi, izlemeKapasitesi: kapsam.izleme)) }
        let piyasa = piyasalar(words).first ?? b.sembol
        // X404 · KARAR (B): belirsiz fiyat (`1,500`) → koşul YOK, yeniden sorulur.
        let okumalar = words.map(fiyatOkuma)
        if okumalar.contains(.belirsiz) { return SKAjanCevap(.kosulPiyasaFiyatIste) }
        let fiyat = okumalar.compactMap(\.deger).first { $0 > 0 }
        guard let piyasa, let fiyat else { return SKAjanCevap(.kosulPiyasaFiyatIste) }
        if b.kosulSayisi >= kapsam.kosul {
            return SKAjanCevap(.kosulKapasiteDolu(kademeAdi: kademeAdi, kosulKapasitesi: kapsam.kosul))
        }
        let simdiki = b.fiyatlar[piyasa]
        let yon: SKAjanKosulYonu = eslesir(#"\b(above|over|breaks)\b|>"#, text) ? .above
            : eslesir(#"\b(below|under|loses)\b|<"#, text) ? .below
            : (simdiki != nil && fiyat < simdiki!) ? .below : .above
        let sonra: SKYon? = eslesir(#"\bthen\s+(long|buy)\b|\bprefill\s+(a\s+)?long\b"#, text) ? .long
            : eslesir(#"\bthen\s+(short|sell)\b|\bprefill\s+(a\s+)?short\b"#, text) ? .short : nil
        let zaten = simdiki.map { yon == .above ? $0 >= fiyat : $0 <= fiyat } ?? false
        let kosul = SKAjanKosul(sembol: piyasa, yon: yon, fiyat: fiyat, sonra: sonra)
        return SKAjanCevap(.kosulBekliyor(kosul, simdiki: simdiki, zatenOrada: zaten), .kosul(kosul))
    }

    // ── Okuma (`readMarket`in yerel, mumsuz hâli) ─────────────────────────

    /// Beş dakikalık tik penceresinden hareket yüzdesi (`watchMove` kuralı:
    /// pencere ≥ 60 s dolmadan sayı yok). `nil` = veri henüz yok.
    public static func hareketPct(gecmis: [(atMs: Int, fiyat: Double)], simdiMs: Int) -> Double? {
        guard let bas = gecmis.first(where: { simdiMs - $0.atMs <= izlemePenceresiMs }),
              let son = gecmis.last, son.atMs - bas.atMs >= 60_000, bas.fiyat > 0 else { return nil }
        return (son.fiyat / bas.fiyat - 1) * 100
    }
}
