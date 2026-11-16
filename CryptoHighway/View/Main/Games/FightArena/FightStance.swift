//
//  FightStance.swift
//  CryptoHighway
//
//  Faz A (DŌJŌ) — duruş modeli. Kimlik kilidi SAHİPLİKTEN: hat item'ı
//  olan doktrin duruşunu açar (satın alınamaz); herkes RONIN başlar;
//  5/5 set → master varyant (kabuki giriş + identityTitle bandı).
//  Duruş SALT KOZMETİK — skor/ödül üzerinde sıfır etki (compliance).
//

import SwiftUI

enum FightStance: String, CaseIterable, Identifiable {
    case ronin
    case bushido
    case tempest
    case tetsu

    var id: String { rawValue }

    /// Duruşun bağlı olduğu kimlik hattı (RONIN bağsız — herkese açık).
    var identityLine: IdentitySet? {
        switch self {
        case .ronin: return nil
        case .bushido: return .bushido
        case .tempest: return .tempest
        case .tetsu: return .tetsu
        }
    }

    var title: String {
        switch self {
        case .ronin: return "RONIN"
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu: return "TETSU"
        }
    }

    /// Duruş felsefesi — Stance Chamber'da tek satır.
    // DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ: doktrin sesi (K4 kardeşi). Yüzeyi AÇIK: arena
    // (FIGHTARENA_ENABLED) kapalıyken de Duruş Odası (`StanceChamberView`, çekmece ME · ACCOUNT ›
    // STANCE CHAMBER) bu satırları TR oyuncuya EN basar (Onay 288 yan bulgu 1).
    var doctrine: String {
        switch self {
        case .ronin: return "No banner yet. Every master began here."
        case .bushido: return "The parry is a decision made before the strike."
        case .tempest: return "Don't count the storm's strikes. Be one of them."
        case .tetsu: return "The anvil doesn't dodge. It answers."
        }
    }

    /// Dövüş tarzı imzası — vitrin alt satırı (salt anlatı, mekanik değil).
    var styleSignature: String {
        switch self {
        case .ronin: return AppLocale.t("fight.stance.style.ronin")
        case .bushido: return AppLocale.t("fight.stance.style.bushido")
        case .tempest: return AppLocale.t("fight.stance.style.tempest")
        case .tetsu: return AppLocale.t("fight.stance.style.tetsu")
        }
    }

    var accent: Color {
        switch self {
        case .ronin: return Color.celikNotr // nötr çelik — kazanılmamış hiçbir hat rengini taşımaz
        case .bushido: return IdentitySet.bushido.accent
        case .tempest: return IdentitySet.tempest.accent
        case .tetsu: return IdentitySet.tetsu.accent
        }
    }

    /// Sahiplikten kilit: hattın en az 1 item'ı duruşu açar.
    func isUnlocked(items: [UserItem]) -> Bool {
        guard let line = identityLine else { return true }
        let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
        return line.codes.contains { owned.contains($0) }
    }

    /// 5/5 set → master varyant (tören katmanı; identityTitle bandı).
    func isMaster(items: [UserItem]) -> Bool {
        guard let line = identityLine else { return false }
        return line.isComplete(in: items)
    }

    /// Kaç parça sahipli (vitrin "2/5" göstergesi).
    func ownedCount(items: [UserItem]) -> Int {
        guard let line = identityLine else { return 0 }
        let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
        return line.codes.filter { owned.contains($0) }.count
    }

    /// Seçili duruş — AppStorage anahtarı (salt kozmetik tercih).
    static let storageKey = "fightArenaStance"
}

// MARK: - Yerel yargı motoru (sunucu kata.sim.ts sözleşmesinin aynası)

/// Bout SIRASINDA anlık görsel geri bildirim üretir (PERFECT/HIT/WHIFF).
/// KANONİK skor her zaman sunucu re-sim'idir — bu motor yalnız sahne
/// yargısı içindir; pencere sabitleri sunucuyla bire bir aynı tutulur.
enum FightJudgment {
    case perfect
    case hit
    case whiff // eşleşmeyen girdi — sunucuda unmatched cezası

    static let hitWindowMs = 150
    static let perfectWindowMs = 60
}

final class FightLocalJudge {
    private let events: [KataEventDTO]
    private var consumed: Set<Int> = []

    init(events: [KataEventDTO]) {
        self.events = events
    }

    /// Girdi anında en yakın tüketilmemiş aynı-fiil olayını eşler.
    func judge(verb: FightVerb, tMs: Int) -> (judgment: FightJudgment, eventIndex: Int?) {
        var bestIdx = -1
        var bestDt = Int.max
        for (i, event) in events.enumerated() {
            guard !consumed.contains(i), event.verb == verb else { continue }
            let dt = abs(event.atMs - tMs)
            if dt <= FightJudgment.hitWindowMs && dt < bestDt {
                bestIdx = i
                bestDt = dt
            }
        }
        guard bestIdx >= 0 else { return (.whiff, nil) }
        consumed.insert(bestIdx)
        return (bestDt <= FightJudgment.perfectWindowMs ? .perfect : .hit, bestIdx)
    }

    var matchedCount: Int { consumed.count }

    func isConsumed(_ index: Int) -> Bool { consumed.contains(index) }
}
