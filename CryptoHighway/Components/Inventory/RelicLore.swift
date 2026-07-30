//
//  RelicLore.swift
//  CryptoHighway
//
//  Vitrin-1 — relic kimlik katmanı. RelicTime: createdAt/gildedAt GERÇEĞİNDEN
//  tarih damgası + taze-dövme izi (sahte kıtlık değil). RelicLore: itemCode →
//  tek cümle kazınmış kimlik-lore; bilinmeyen kodda dürüst sessizlik.
//  Formatter'lar cached static — satır başına formatter yaratılmaz.
//

import Foundation

// MARK: - RelicTime — ISO parse (cached formatter'lar; 120Hz bütçesi)

enum RelicTime {
    private static let isoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let isoPlain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()
    private static let display: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "d MMM yyyy"
        return f
    }()

    static func parse(_ raw: String?) -> Date? {
        guard let raw, !raw.isEmpty else { return nil }
        return isoFrac.date(from: raw) ?? isoPlain.date(from: raw)
    }

    /// FIRST MARKS — son 48 saatte dövülen relic raf satırında ▲ izi taşır.
    /// createdAt gerçeğinden türetilir; sahte kıtlık/aciliyet DEĞİL.
    static func isFreshForge(_ raw: String?) -> Bool {
        guard let d = parse(raw) else { return false }
        return Date().timeIntervalSince(d) < 48 * 3600
    }

    /// ISO → "12 MAY 2026"; parse edilemezse nil (çağıran "—" basar).
    static func stampLabel(_ raw: String?) -> String? {
        guard let d = parse(raw) else { return nil }
        return display.string(from: d).uppercased()
    }
}

// MARK: - RelicLore — itemCode → tek cümle kimlik-lore (statik sözlük)

enum RelicLore {
    /// Bilinen kod → kazınmış tek cümle. Kimlik hattı kodu sözlükte yoksa
    /// hattın doktrin cümlesine düşer; onun dışında nil → satır çizilmez
    /// (uydurma lore YOK — dürüst sessizlik).
    static func line(for itemCode: String) -> String? {
        if let exact = lines[itemCode] { return exact }
        if let set = IdentitySet.allCases.first(where: { $0.codes.contains(itemCode) }) {
            return set.doctrineLine
        }
        return nil
    }

    private static let lines: [String: String] = [
        // Masters — LFA'nın altı ustası
        "FIRE_MASTER": "It does not burn brighter. It burns longer.",
        "APS_MASTER": "Speed is not hurry — it is no wasted motion.",
        "OMEGATSU_MASTER": "The chain remembers every link you did not break.",
        "ULTIMATE_MASTER": "Kept sheathed for the moment that deserves it.",
        "ATACK_MASTER": "Strike once. Mean it.",
        "REFINE_MASTER": "Finished when nothing is left to remove.",
        // Çekirdek aletler
        "KEYBOARD": "Every fortune here was typed, not wished.",
        "PRISM_REFRACTOR": "Splits one light into every path it could have taken.",
        "GOLD": "Weighed, never worshipped.",
        "REFINEMENT_BOOST_SCROLL": "Ink that argues with the odds.",
        "REFINEMENT_COPY_SCROLL": "A perfect line, written twice.",
        "CRITICAL_OVERDRIVE": "Past the red line lives a quieter mind.",
        "MOMENTUM_LENS": "Sees the wave before it names itself.",
        // Kervan silahları (Merchant Zone koleksiyonu)
        "ITM_001": "Forged in a market that refused to close.",
        "ITM_002": "Foolish grip. Flawless cut.",
        "ITM_003": "Feeds the caravan. Settles arguments.",
        "ITM_004": "Patience, weaponized.",
        "ITM_005": "Lifts only what discipline earned.",
        "ITM_006": "No error survives its shadow.",
        "ITM_007": "What is yours finds you.",
        "ITM_008": "The best trade is the loss not taken.",
        "ITM_009": "The mistake is removed. The lesson stays.",
        "ITM_010": "Holds the point it was given.",
        "ITM_011": "First light. First strike.",
        "ITM_013": "Polished until it disappears into the hand.",
        "ITM_015": "Open by design. Sharp by choice.",
        // BUSHIDŌ — sükûnetin yüzü
        "BUSHIDO_ZANSHIN_BLADE": "The cut ends. The awareness does not.",
        "BUSHIDO_ENSO_BRUSH": "One stroke, unclosed — tomorrow enters there.",
        "BUSHIDO_MUSHIN_KEYS": "Hands that move before the mind can flinch.",
        "BUSHIDO_FUDO_EMBER": "The immovable flame does not flicker for news.",
        "BUSHIDO_IKKEN_TAIKO": "One strike. One drum. One heart.",
        // TEMPEST — öfkenin yüzü
        "TEMPEST_RAIKO_FANG": "Thunder does not ask permission.",
        "TEMPEST_ARASHI_KEYS": "Typed in the eye of the storm.",
        "TEMPEST_KAMINARI_DRUM": "The sky keeps the beat. You keep striking.",
        "TEMPEST_DENKO_COIL": "Charge held is charge wasted.",
        "TEMPEST_SUSANOO_BANNER": "Raised where the storm was loudest.",
        // TETSU — demirin yüzü
        "TETSU_ANVIL": "Everything that lands here leaves harder.",
        "TETSU_HAMMER": "It is going to hurt more. Swing anyway.",
        "TETSU_CHAIN": "Every link, a session that did not break.",
        "TETSU_BRAND": "Not decoration. Proof.",
        "TETSU_CORE": "Iron remembers the fire that made it.",
    ]
}
