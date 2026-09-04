//
//  LeaderBoardData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import Foundation

struct LeaderBoardData: Codable, Identifiable {
    let id: String
    let name: String?
    let username: String
    let avatarUrl: String
    let score: String
    /// Sergi sahnesi (Ryu Etkisi B5) — sahip olunan kimlik hatları
    /// ("bushido" | "tempest" | "tetsu"). Satır kozmetiği; skora asla etki etmez.
    let identityBadges: [String]?
    /// Dalga 5 — kazanılmış set unvanı (STILL HAND / STORMBORN / UNBROKEN);
    /// yalnız 5/5 tamamlayanda döner. brandGold kanon (kazanılan dil).
    let identityTitle: String?
    /// FAZ-5 VIP satır kozmetiği — server-embedded (VIP_ENABLED global). Frame/
    /// renk; SKORA/SIRALAMAYA ASLA ETKİ ETMEZ (pay-to-win yok — kozmetik).
    let vipTier: Int?
    let vipFrameMotif: String?
    let vipColor: String?
    /// Community Order Crest sayısı (kazanılan zafer onuru). Satır kozmetiği;
    /// skora asla etki etmez (ORDERS_ENABLED global).
    let orderCrests: Int?

    var hasBushido: Bool { identityBadges?.contains("bushido") == true }
    var hasTempest: Bool { identityBadges?.contains("tempest") == true }
}

/// 🆕 F25.6 — ÜSTÜNDEKİ İNSAN (2026-09-04). Sunucu liste zarfına yalnız İLK
/// sayfada ve kimlikli çağrıda `me` ekler: kendi sıran/skorun ve hemen
/// üstündeki GERÇEK oyuncu + aradaki fark (çiğ tık — `scoreBN += 1n` kanonu).
/// `me == nil` ⇒ bu dönem tahtada değilsin (satır çizilmez, sayı uydurulmaz).
/// `above == nil` ⇒ 1. sıradasın.
struct LeaderBoardMe: Decodable {
    let rank: Int
    let score: Int
    let above: LeaderBoardAbove?
}

struct LeaderBoardAbove: Decodable {
    let username: String
    let name: String?
    let avatarUrl: String
    let score: Int
    /// `above.score − me.score`; 0 ⇒ eşit tık, üstteki tie-break ile önde.
    let gap: Int
    let identityTitle: String?
    /// F25.8 — RAKİP: bu hafta kaç günlük dönemde bu kişi önümdeydi (bugün dahil);
    /// sunucu mevcut satırlardan türetir. ≥2 ⇒ oyun onu adlandırır.
    let rivalDays: Int?

    /// Gösterilecek ad — [K] tek dil, sunucudan geldiği gibi.
    var gorunenAd: String { (name?.isEmpty == false ? name : nil) ?? username }
}
