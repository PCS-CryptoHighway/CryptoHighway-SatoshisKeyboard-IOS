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
    /// yalnız 5/5 tamamlayanda döner.
    let identityTitle: String?
    /// 21.6 KAZANIM MÜHRÜ — unvanın KÖKENİ. Sunucu (`leaderboard.service.ts`
    /// → `unvanHesapla`) yalnız BEŞ parçanın BEŞİ DE `EARNED_*` ise `true`
    /// yazar; Gold'la toplanmış bir set unvanı verir ama MÜHRÜ vermez.
    ///
    /// ⚠ OPSİYONEL ve bu KASITLI: alan sunucuda vardır ama eski bir cevap
    /// gövdesinde YOKTUR; zorunlu yapılsaydı `JSONDecoder` TÜM satırı
    /// düşürür ve tahta boş görünürdü ([[feedback_decode_sozlesme]] ailesi).
    /// Eksik alan "bilinmiyor"dur, ve bilinmeyen köken MÜHÜR BASMAZ —
    /// oyuncunun LEHİNE değil, KANITIN lehine yorumlanır: uydurulmuş bir
    /// mühür, olmayan bir mühürden pahalıdır.
    let identityTitleEarned: Bool?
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
/// `above == nil` ⇒ LFA'da 1. sıradasın; öteki tahtalarda zarf `above`
/// taşımaz — zirve kararı `rank == 1` ile verilir (İÇ-A4, 2026-09-04).
///
/// İÇ-A4 — `me` artık market / streak / mindLeague zarfında da gelir.
/// `score` LFA sözleşmesinde çiğ tık (Int) — eski build'ler için DEĞİŞMEZ.
/// Market skoru ONDALIK (yüzde): sunucu onu tam sayıya YUVARLAMAZ (ölçek
/// sessiz yuvarlar), `scoreText` ile metin olarak taşır. Ondalık `score`
/// gelirse decode KIRILMAZ: tık sayacı kesilir, gösterim `scoreText`ten.
struct LeaderBoardMe: Decodable {
    let rank: Int
    let score: Int
    /// Modülün kendi biçiminde skor metni (market: yüzde ondalığı). Opsiyonel:
    /// LFA zarfı taşımaz; yoksa `score` basılır.
    let scoreText: String?
    let above: LeaderBoardAbove?

    /// Gösterilecek skor — sunucunun metni varsa o, yoksa tam sayı.
    var gosterilenSkor: String { scoreText ?? String(score) }

    private enum CodingKeys: String, CodingKey { case rank, score, scoreText, above }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        rank = try c.decode(Int.self, forKey: .rank)
        above = try c.decodeIfPresent(LeaderBoardAbove.self, forKey: .above)
        let metin = try c.decodeIfPresent(String.self, forKey: .scoreText)
        if let tam = try? c.decode(Int.self, forKey: .score) {
            score = tam
            scoreText = metin
        } else {
            // Cast bir iddiadır: dış girdi burada DARALTILIR, susturulmaz.
            // Ondalık skor tam sayıya yuvarlanıp "gerçek" gibi basılmaz —
            // metin yoksa ham ondalık metin taşınır, biçimi modül verir.
            let ondalik = try c.decode(Double.self, forKey: .score)
            score = Int(ondalik.rounded(.towardZero))
            scoreText = metin ?? String(ondalik)
        }
    }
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
