//
//  RealTimeService.swift
//  CryptoHighway
//
//  Created by ChatGPT on 06.10.2025.
//  Revised: Presence subscribe + onlineCount payload envelope + pnlUpdate handling
//

import Combine
import FirebaseAuth
import Foundation
import SwiftUI  // 13.2 hex göçü: Color.<token> sabitleri için
import UIKit   // A1 — willEnterForegroundNotification
import Network

// MARK: - Outgoing Subscribe Models

private enum Topic: String, Codable {
    case presence
    case pcs       // backend expects "pcs" for PNL + equity updates
    case activeMissions // backend expects "activeMissions" for position updates
    case liveEvents // FAZ-4 — canlı event leaderboard fanout
    /// 🥇 SIRALAMA ANINDA CANLI (2026-08-31).
    ///
    /// The Reader: *"bir oyuncu bir skor elde ettiyse leaderboards should
    /// INSTANTLY record that, salise bile fazla."*
    ///
    /// ⚠ Sunucu bu topic'e abone OLMAYANA kare göndermez — sıralama ekranını
    /// açmamış oyuncu için ağ trafiği YOKTUR.
    case leaderboard
    /// M3 (I4-K · `M3-MIMARI-NOTU` §4.3): SK yüzeylerinin TEK konusu. Alt
    /// türler `sk:arcade · sk:event · sk:token · sk:manip · sk:flow ·
    /// sk:cutoff · sk:legend · sk:vote`; gizli veri taşımaz, ekran servisi
    /// alt türü süzer ve REST'ten yeniden okur. Sunucu tarafını S4-A açtı
    /// (`Server-m3-arcade` `wssOnline.ts`); I4-A `subscribeSk()` ile abone
    /// olur, kare `sk:update` → `skUpdates` (`ws_sozlugu_guard` Y1).
    case sk
}

/// sk:update { type, payload: { tur, …alanlar, at } } — M3 · S4-A (`sk.yayin.ts`).
/// Tek kare, alt tür `tur`; alanlar türe göre değişir (`sk:arcade`: poolId ·
/// roundId · status). Gizli veri yok; istemci REST'ten yeniden okur.
public struct SKYayinKaresi {
    public let tur: String
    public let alanlar: [String: Any]

    public func metin(_ anahtar: String) -> String? { alanlar[anahtar] as? String }
}

/// leaderboard:update { type, payload: { kind, userId, scoredAt } }
///
/// ⚠ SIRALAMA LİSTESİ GELMEZ, YALNIZ "DEĞİŞTİ" SİNYALİ. Liste sunucuda
/// hesaplanır ve istemci onu KENDİ sayfalama/filtresiyle çeker — aksi hâlde
/// her istemciye kendi filtresine uymayan bir liste gelirdi.
public struct LeaderboardUpdate: Decodable {
    /// `LFA` · `MARKET` · `MINERIFT` · `FIGHT_ARENA` · `MERGEFALL`
    public let kind: String
    public let userId: String
    public let scoredAt: String?
}
private struct LeaderboardUpdateEnvelope: Decodable {
    let payload: LeaderboardUpdate
}

// liveEvent:leaderboard { type, payload: { code, entries: [{rank,userId,name,avatarUrl,score}] } }
private struct LiveEventLbEnvelope: Decodable {
    let payload: LiveEventLbPayload
}
private struct LiveEventLbPayload: Decodable {
    let code: String
    let entries: [LiveEventLbEntry]
}
private struct LiveEventLbEntry: Decodable {
    let rank: Int
    let userId: String
    let name: String
    let avatarUrl: String?
    let score: Int
}

private struct SubscribePayload: Codable {
    let topics: [Topic]
    let positionIds: [String]?  // presence için nil, pnl/positions için [] (backend semantiğine göre)
    /// M4 · I5-d: SK maç odaları (`sk:match:<id>`, Server `sk.yayin.ts`
    /// `SK_ODA_DESENI`). Sunucu odayı YALNIZ `sk` abonesine ekler; `nil` = alan
    /// gönderilmez (eski gövde birebir).
    var skRooms: [String]? = nil
}

private struct SubscribeMessage: Codable {
    var type: String = "subscribe"
    let payload: SubscribePayload
}

/// Abonelikten çıkış. ⚠ Ekran kapanınca ÇAĞRILIR: çıkılamayan bir abonelik,
/// kapalı ekrana kare göndermeye devam eder ve pil/ağ yer.
private struct UnsubscribeMessage: Codable {
    var type: String = "unsubscribe"
    let payload: UnsubscribePayload
}
private struct UnsubscribePayload: Codable {
    let topics: [Topic]
    /// M4 · I5-d: yalnız bu odalardan çık (konu `sk` bırakılırsa sunucu
    /// bütün odaları zaten siler — `wssOnline.ts` `unsubscribe`).
    var skRooms: [String]? = nil
}

// MARK: - Incoming Envelopes

private struct EnvelopePeek: Decodable {
    let type: String
}

// onlineCount { type, payload: { count } }
private struct OnlineCountEnvelope: Decodable {
    let type: String  // "onlineCount"
    let payload: OnlineCountPayload
}
private struct OnlineCountPayload: Decodable {
    let count: Int
}

// subscribed { type, payload: { topics: ["presence"] } }
private struct SubscribedEnvelope: Decodable {
    let type: String  // "subscribed"
    let payload: SubscribedPayload
}
private struct SubscribedPayload: Decodable {
    let topics: [String]
}

// pnlUpdate { type, payload: { positionId, userId, pcs: "12.34"[, asOf: "…Z", rulesVersion: "SK_1"] } }
// X165 (KARAR 153 · `X165-S-SOZLESME.md` §1): Server alanı `pcs`'tir — `pnl` HİÇ gönderilmedi; eski
// çözücü `pnl` istediği için her yayın `try?` ile sessizce düşüyordu (satır WS'den hiç yazılmıyordu).
// `asOf` = fiyatın anı (tik), add-only; CH_13 eski biçiminde yok.
// KAPI — ÜRÜN KURALI (DERSLER KARAR 156 a · X185; ilk hâli X165-i): Classic CH_13 satırının tek yazarı yerel kural
// yolu (`KlasikPnlKurali`); worker'ın `pcs` karesi aynı sayıyı yaşsız getirir, iki yazar titreşir. Kare yalnız
// `rulesVersion == "SK_1"` ise yayılır; `rulesVersion`suz (CH_13 worker) ya da `CH_13` etiketli kare satıra YAZMAZ.
// Yeniden açılma koşulu KARAR 156 (d). Nöbet: `klasik_pnl_455_guard` K4 (gerçek kaynak + Server biçimli kareler).
public struct PnlUpdate: Equatable {
    public let positionId: String
    public let userId: String
    public let pnl: Decimal
    /// Fiyatın anı (ISO). `nil` = an bilinmiyor → sayı aynen, yaş satırı yok (K3).
    public var asOf: String? = nil
}
private struct PnlUpdateEnvelope: Decodable {
    let type: String  // "pnlUpdate"
    let payload: PnlUpdatePayload
}
private struct PnlUpdatePayload: Decodable {
    let positionId: String
    let userId: String
    let pcs: String
    let asOf: String?
    let rulesVersion: String?
    var pnlDecimal: Decimal {
        Decimal(string: pcs, locale: Locale(identifier: "en_US_POSIX")) ?? .zero
    }
}

//MARK: Equity Update Models
public struct EquityUpdate: Equatable {
    public let userId: String
    public let balance: Decimal
    public let reserved: Decimal
    public let margin: Decimal
    public let unrealizedPnl: Decimal
    public let projected: Decimal
    /// X165: SK_1 gözcü yayınının fiyat anı (ISO, add-only); CH_13 worker yayınında yok → K3 yaş yok.
    public var asOf: String? = nil
}

private struct EquityUpdateEnvelope: Decodable {
    let type: String
    let payload: EquityUpdatePayload
}

private struct EquityUpdatePayload: Decodable {
    // Backend 2026-04 itibarıyla USD semantic'ini P1X'e çevirdi (ban-proofing).
    // Field eşleştirme — domain modeli stable tutuyor:
    //   balanceUsd        → balanceP1x
    //   reservedUsd       → reservedP1x
    //   marginUsd         → baseEnergy        (crafting için ayrılmış rezerv)
    //   unrealizedPnlUsd  → pendingCraftP1x   (realize olmayan crafting ödülü)
    //   projectedUsd      → projectedP1x
    let userId: String
    let balanceP1x: String
    let reservedP1x: String
    let baseEnergy: String
    let pendingCraftP1x: String
    let projectedP1x: String
    let asOf: String?

    // String -> Decimal dönüştürücü. Domain tarafında alan adları aynı kalıyor
    // (HeaderUPNL, Wallet, ScoreHeading gibi consumer'lar kırılmasın).
    func toDomain() -> EquityUpdate {
        let locale = Locale(identifier: "en_US_POSIX")
        return EquityUpdate(
            userId: userId,
            balance: Decimal(string: balanceP1x, locale: locale) ?? .zero,
            reserved: Decimal(string: reservedP1x, locale: locale) ?? .zero,
            margin: Decimal(string: baseEnergy, locale: locale) ?? .zero,
            unrealizedPnl: Decimal(string: pendingCraftP1x, locale: locale) ?? .zero,
            projected: Decimal(string: projectedP1x, locale: locale) ?? .zero,
            asOf: asOf
        )
    }
}

// MARK: - LFA WebSocket Models

public enum LFAAction: String, Encodable {
    case normal = "Normal"
    case dash = "Dash"
    case onegetsu = "Onegetsu"
    case ultimate = "Ultimate"
    case omegatsu = "Omegatsu"
    case passive = "Passive"
}

private struct LFAActionPayload: Encodable {
    let action: LFAAction
    let timestamp: Double
}

private struct LFAActionMessage: Encodable {
    let type: String = "lfa:action"
    let payload: LFAActionPayload
}

// ═════════════════════════════════════════════════════════════════════════
// SOHBET (M2, iOS istemcisi 2026-08-27)
//
// ⚠ Sunucu üç şeyi BİRDEN denetliyor ve İSTEMCİ HİÇBİRİNİ tekrarlamaz:
// küfür filtresi (REDDEDER, maskelemez) · engelleme (yayın anında, mesaj
// cihaza HİÇ ULAŞMAZ) · party kanalında üyelik. İstemcinin işi göstermek.
//
// 🔴 Ve engellemenin yayın-anında uygulanması bir tasarım kararı: geçmişi
// filtreleyip anlığı bırakmak, "engelledim ama hâlâ görüyorum" şikâyetini
// üretir ve sebebi hiçbir yerde bulunmaz.
// ═════════════════════════════════════════════════════════════════════════

private struct ChatSubscribeMessage: Encodable {
    let type: String
    let payload: Payload
    struct Payload: Encodable {
        let channels: [String]
        /// 🔴 DM ANAHTARINI İSTEMCİ KURMAZ — karşı tarafın kimliğini verir,
        /// anahtarı SUNUCU türetir (`dmKey`, sıralı).
        ///
        /// ⚠ NEDEN: DM anahtarı `dm:a|b` biçiminde SIRALIDIR. Onu burada
        /// kurmak, sıralama kuralını Swift'te YENİDEN YAZMAK olurdu — ve iki
        /// dilin sıralaması aynı değil (JS `sort()` UTF-16 kod birimi,
        /// Swift `sorted()` Unicode collation). Ayrıştığı gün kusur SESSİZ:
        /// iki kişi aynı sohbette birbirini göremez, her biri KENDİ YARISINI
        /// görür. Sunucu ham `dm:` anahtarını zaten reddediyor.
        let dmPeers: [String]?
    }
}

private struct ChatSendMessage: Encodable {
    let type: String = "chat:send"
    let payload: Payload
    struct Payload: Encodable {
        let channel: String
        let body: String
        let roomId: String?
        let peerId: String?
    }
}

private struct ChatHistoryRequest: Encodable {
    let type: String = "chat:history"
    let payload: Payload
    struct Payload: Encodable {
        let channel: String
        let limit: Int
        let roomId: String?
        let peerId: String?
    }
}

/// Clash dürtüsü — beş sebepten biri, sıfır tahta verisi.
public struct ClashChange: Equatable {
    public let clashId: String
    /// `matched` · `opponentSubmitted` · `turnRevealed` · `raised` · `completed`
    public let reason: String
    public let turn: Int
    public let status: String
}

/// SİNYAL DEĞİŞTİ DÜRTÜSÜ (#279) — Server `mission/signal.channel.ts`
/// `sinyalKaresi`: `{type:'signal:update', payload:{kind,signalId,ts}}`. Satır
/// taşımaz; istemci haberi alır ve sinyali KENDİ ucundan (`/intel/current`) çeker.
public struct SignalUpdate: Equatable {
    /// `CREATED` · `UPDATED`
    public let kind: String
    public let signalId: String
    public let ts: String
}

struct SignalUpdateEnvelope: Decodable {
    let type: String
    let payload: Payload
    struct Payload: Decodable {
        let kind: String
        let signalId: String
        let ts: String
    }

    /// Kare → dürtü; tanınmayan tip ya da boş kimlik `nil` (yutulmaz, çağıran DEBUG'da yazar).
    static func coz(_ data: Data) -> SignalUpdate? {
        guard let env = try? JSONDecoder().decode(SignalUpdateEnvelope.self, from: data),
              env.type == "signal:update",
              ["CREATED", "UPDATED"].contains(env.payload.kind),
              !env.payload.signalId.trimmingCharacters(in: .whitespaces).isEmpty
        else { return nil }
        return SignalUpdate(kind: env.payload.kind, signalId: env.payload.signalId, ts: env.payload.ts)
    }
}

private struct ClashChangeEnvelope: Decodable {
    let payload: Payload
    struct Payload: Decodable {
        let clashId: String
        let reason: String
        let turn: Int
        let status: String
    }
}

public struct ChatMessage: Identifiable, Equatable {
    public let id: String
    public let channel: String
    public let senderId: String
    /// ⚠ OPSİYONEL ve bu KASITLI: alan sunucuya 2026-08-27'de eklendi.
    /// Zorunlu olsaydı eski bir gövde decode'u KOMPLE düşürür ve sohbet
    /// boş görünürdü. Eksik ad "bilinmiyor"dur, "yok" değil.
    public let senderUsername: String?
    public let body: String
    public let createdAt: String

    /// Ekranda görünecek ad — ad yoksa kimliğin ilk 8 hanesi.
    ///
    /// 🔴 Uydurma YOK: ad gelmiyorsa gelmediği belli olur. Rastgele bir
    /// takma ad üretmek, oyuncuya var olmayan bir kişi gösterirdi.
    public var displayName: String {
        if let u = senderUsername, !u.isEmpty { return "@\(u)" }
        return "@\(String(senderId.prefix(8)))"
    }
}

private struct ChatMessageEnvelope: Decodable {
    let payload: Payload
    struct Payload: Decodable {
        let id: String
        let channel: String
        let senderId: String
        let senderUsername: String?
        let body: String
        let createdAt: String
    }
}

private struct ChatHistoryEnvelope: Decodable {
    let payload: Payload
    struct Payload: Decodable {
        let channel: String
        let messages: [Satir]
        struct Satir: Decodable {
            let id: String
            let senderId: String
            let senderUsername: String?
            let body: String
            let createdAt: String
        }
    }
}

/// Gönderim sonucu — sunucu BAŞARIYI da REDDİ de aynı tipte döndürüyor.
///
/// ⚠ `ok:false` bir HATA DEĞİL bir CEVAPTIR: küfür filtresi, jeton kovası,
/// üyelik kapısı. Oyuncu neden gitmediğini okumalı; tek "gönderilemedi"
/// cümlesi onu kendi hatasını göremez bırakır.
public struct ChatSendResult: Equatable {
    public let ok: Bool
    public let code: String?
    public let message: String?
    /// Süreli cezanın BİTİŞ anı (ISO-8601) — yalnız `CHAT_MUTED`te dolar.
    ///
    /// 🔴 NİYE VAR (10.6, 2026-09-07): sunucu susturmada bitiş anını
    /// gönderiyordu ama zarf onu taşımıyordu ⇒ oyuncu "ne zaman bitecek"
    /// sorusunun cevabını GÖREMİYORDU. Ceza gizli olamaz: susturmanın
    /// kendisi kadar SÜRESİ de söylenir.
    public let bitis: String?
}

private struct ChatSendResultEnvelope: Decodable {
    let payload: Payload
    struct Payload: Decodable {
        let ok: Bool
        let kod: String?
        let mesaj: String?
        let bitis: String?
    }
}

public struct LFAStateUpdate: Equatable {
    public let rawCombo: String
    public let displayCombo: String
    public let rawScore: String
    public let displayScore: String
    public let isOmegatsuActive: Bool
    public let isOmegatsuTriggered: Bool
    public let p1xEarned: String
    /// KARAR 66 — Ultimate bonusu GOLD (tamsayı dize; yoksa "0"). Sanal $
    /// (`p1xEarned`) artık HAM.
    public let goldEarned: String
    /// KARAR 68 — günlük 1.000 Gold tavanı bu ödemede kesti mi.
    public let goldBonusTavan: Bool
    public let fireStacks: Int
}

private struct LFAStateUpdateEnvelope: Decodable {
    let type: String
    let payload: LFAStateUpdatePayload
}

private struct LFAStateUpdatePayload: Decodable {
    let rawCombo: String
    let displayCombo: String
    let rawScore: String
    let displayScore: String
    let isOmegatsuActive: Bool
    let isOmegatsuTriggered: Bool
    let p1xEarned: String?
    let goldEarned: String?
    let goldBonusTavan: Bool?
    let fireStacks: Int?
}

public struct LFADropInfo: Equatable {
    public let itemName: String
    public let itemCode: String
    public let imageUrl: String
    public let level: Int
    public let tierDisplay: String
}

public struct LFAOmegatsuResult: Equatable {
    public let score: String
    public let displayScore: String
    public let peakAPS: String
    public let dropTier: String
    public let drop: LFADropInfo?
    /// Chain Complete sonrası streak günü (flagged user için nil).
    public let currentStreak: Int?
    /// Aktif streak boyunca chain sayısı (this chain dahil).
    public let currentChainCount: Int?
    /// O günün ilk chain'inde verilen P1X bonusu (string Decimal). "0" = no bonus.
    public let dailyP1xReward: String?
    /// Bu chain o UTC günün ilki miydi?
    public let isFirstChainOfDay: Bool
    /// 🔴 Bu koşu SIRALAMAYA GİRDİ Mİ (2026-08-21).
    ///
    /// Sunucu bir koşuyu `lfa:flagged_users` üzerinden işaretlediğinde skor
    /// sıralamaya eklenmez ve streak ilerlemez — ama drop ve gameplay ödülü
    /// DEVAM EDER. Bugüne dek bunun oyuncuya ulaşan hiçbir izi yoktu: sunucu
    /// yalnız log yazıyordu. Prod'da o kümenin üye sayısı **1**, yani ceza
    /// canlı ve bir oyuncu koşusunun sayılmadığını bilmeden oynuyordu.
    ///
    /// ⚠ Eski sunucu bu alanı göndermez → `nil`. `nil` "SAYILDI" demek
    /// DEĞİLDİR, "BİLİNMİYOR" demektir; ekran yalnız `false` olduğunda konuşur.
    /// Bilinmeyeni "iyi haber" saymak, tam da kapatılan sessizliğin ta kendisi
    /// olurdu.
    public let ranked: Bool?

    /// 🔴 AC-1 · *"SEBEBİNİ AÇIKLA BANA NEDEN DID NOT COUNT?"* (The Reader,
    /// 2026-08-31 — canlı şikâyet, ikinci kez sorulmuş).
    ///
    /// `ranked == false` **NE** olduğunu söylüyordu, **NEDEN**'i değil.
    /// Oyuncu chain tamamlıyor, Omegatsu atıyor ve ekranda yalnız
    /// *"did not count for ranking"* görüyor — düzeltebileceği bir şey olup
    /// olmadığını bilmeden. Bir cezanın caydırıcı olması için GÖRÜNMESİ,
    /// **adil** olması için ANLAŞILABİLİR olması gerekir.
    ///
    /// Sunucu ölçüyü DEĞİL bir KOD gönderir (`PACE` · `CADENCE`); eşik,
    /// varyans penceresi ve sayaç sözleşmeye hiç girmez — girseydi kapı
    /// atlatılabilir olurdu. Metin burada, EN+TR lock-step.
    ///
    /// ⚠ `String?` ve **bilinmeyen kod SESSİZCE YUTULUR**: yarın sunucu
    /// üçüncü bir kod eklerse bu build çökmez, yalnız o satırı çizmez.
    /// Sözleşmeyi enum yapmak, eski istemcileri yeni bir kodun rehinesi
    /// yapardı.
    public let rankedReason: String?
}

private struct LFAOmegatsuResultEnvelope: Decodable {
    let type: String
    let payload: LFAOmegatsuResultPayload
}

private struct LFAOmegatsuResultPayload: Decodable {
    let score: String
    let displayScore: String
    let peakAPS: String
    let dropTier: String
    let drop: LFADropPayload?
    let currentStreak: Int?
    let currentChainCount: Int?
    let dailyP1xReward: String?
    let isFirstChainOfDay: Bool?
    /// Eski sunucuda YOK → nil (bkz. `LFAOmegatsuResult.ranked`).
    let ranked: Bool?
    /// AC-1 — sayılmayan koşunun sebebi. `ranked == true` iken sunucu alanı
    /// HİÇ göndermez (null değil, yok) ⇒ nil.
    let rankedReason: String?
}

private struct LFADropPayload: Decodable {
    let itemName: String
    let itemCode: String
    let imageUrl: String
    let level: Int
    let tierDisplay: String
}

// Action rejection
public struct LFAActionRejection: Equatable {
    public let reason: String
}

private struct LFAActionRejectionEnvelope: Decodable {
    let type: String
    let payload: LFAActionRejectionPayload
}

private struct LFAActionRejectionPayload: Decodable {
    let reason: String
}

// MARK: - Service

public final class RealTimeService: NSObject {

    // MARK: State

    public enum State: Equatable {
        case disconnected
        case connecting
        case connected
        case closing
        case failed(String)
    }

    // MARK: Publishers

    public let statePublisher = CurrentValueSubject<State, Never>(.disconnected)
    /// X67 — oturum başka cihaza devredildi mi (şeritler «başka cihazda» der, dokunuş devralır).
    public let devredildiPublisher = CurrentValueSubject<Bool, Never>(false)
    public let onlineCount = CurrentValueSubject<Int, Never>(0)
    public let errors = PassthroughSubject<Error, Never>()
    /// 20.40 — KUYRUKTAN DÜŞEN VURUŞ SAYISI (25 s+ eski).
    ///
    /// 🔴 NİYE VAR: düşüş MEŞRU olabilir (o kadar uzun kopmada zaten oyun
    /// oynanmıyor) ama SESSİZ olması meşru değildir. Bugüne dek sayı yalnız
    /// `FunnelTelemetry.lfaSessionEnd`e gidiyordu — yani TELEMETRİ biliyordu,
    /// OYUNCU bilmiyordu. Kaybın kendisi değil, kaybın gizli olması kusurdur.
    /// Ana thread'de yayılır; yalnız `dropped > 0` iken.
    public let lfaOutboxDrops = PassthroughSubject<Int, Never>()
    public let pnlUpdates = PassthroughSubject<PnlUpdate, Never>()
    public let latestPnlByPosition = CurrentValueSubject<
        [String: Decimal], Never
    >([:])
    public let equityUpdates = PassthroughSubject<EquityUpdate, Never>()
    public let lfaStateUpdates = PassthroughSubject<LFAStateUpdate, Never>()

    // SOHBET yayınları — üçü AYRI, çünkü üç ayrı soruya cevap veriyorlar:
    // "yeni mesaj geldi" · "geçmiş yüklendi" · "gönderdiğim ne oldu".
    public let chatMessages = PassthroughSubject<ChatMessage, Never>()

    /// CLASH DÜRTÜSÜ (M4f) — **yalnız "bir şey değişti" der, NE değiştiğini
    /// DEĞİL.** Sunucu bilerek sıfır tahta verisi gönderiyor: rakibin
    /// açılmamış hamlesini sızdırmamanın tek güvenli yolu, o veriyi kanaldan
    /// hiç geçirmemek. İstemci dürtüyü alıp durumu REST'ten yeniden okur.
    public let clashChanges = PassthroughSubject<ClashChange, Never>()
    /// SİNYAL DEĞİŞTİ (#279) — `clashChanges` gibi yalnız "değişti" der; sinyal REST'ten okunur.
    public let signalUpdates = PassthroughSubject<SignalUpdate, Never>()
    public let chatHistory = PassthroughSubject<(String, [ChatMessage]), Never>()
    public let chatSendResults = PassthroughSubject<ChatSendResult, Never>()
    public let lfaOmegatsuResults = PassthroughSubject<LFAOmegatsuResult, Never>()
    /// 🥇 Sıralama değişti — bir oyuncu skor kaydetti (2026-08-31).
    public let leaderboardUpdates = PassthroughSubject<LeaderboardUpdate, Never>()
    public let lfaActionRejections = PassthroughSubject<LFAActionRejection, Never>()
    public let marketPriceUpdates = PassthroughSubject<[String: Double], Never>()
    /// FAZ-4 — canlı event leaderboard (code, entries). isMe client-side hesaplanır.
    /// internal: EventLeaderboardEntryDTO internal (aynı modül; public gerekmez).
    let liveEventLeaderboardUpdates = PassthroughSubject<(code: String, entries: [EventLeaderboardEntryDTO]), Never>()
    public let positionsReadyUpdates = PassthroughSubject<Void, Never>()
    public let positionsDirtyUpdates = PassthroughSubject<Void, Never>()
    /// M1-D I-c (not §4.7): SK_1 kapanışının `positionClosedDetail.trade`si
    /// (`ClosedTradeDTO` JSON'u) — terminal karnesi anında. 1.3 yolu (`.positionClosed`)
    /// AYNEN sürer; bu ek yayın yalnız `rulesVersion == "SK_1"` olduğunda atılır.
    public let skPositionClosedUpdates = PassthroughSubject<Data, Never>()
    public let notificationReceived = PassthroughSubject<(title: String, message: String), Never>()
    /// M3 (I4-A · `M3-MIMARI-NOTU` §4.3, S4-A düzeltmesi): SK yüzeylerinin TEK
    /// karesi `sk:update`; alt tür `payload.tur` (`sk:arcade` · `sk:event` …).
    /// Kare gizli veri taşımaz — ekran servisi türü süzer, REST'ten yeniden okur.
    public let skUpdates = PassthroughSubject<SKYayinKaresi, Never>()
    /// M2 dürtüsü `sk:wallet { reason }` (Server `cuzdan.socket.ts`): bakiye
    /// DEĞİŞTİ der, bakiye TAŞIMAZ. Değer = sebep (`starterPack` · `forge` …);
    /// abone `SKCuzdanDurtusu` bakiyeyi REST'ten yeniden okutur.
    public let skWalletNudges = PassthroughSubject<String, Never>()

    // MARK: Config

    public struct Configuration {
        public var pingInterval: TimeInterval = 20
        public var autoReconnect: Bool = true
        public var maxReconnectDelay: TimeInterval = 30
        public var maxReconnectAttempts: Int? = nil
        public var additionalHeaders: [String: String] = [:]
        public init() {}
    }

    // MARK: Init

    private let tokenProvider: () async throws -> String
    private var config: Configuration
    private let workQueue = DispatchQueue(label: "realtime.service.queue")

    public init(
        config: Configuration = .init(),
        tokenProvider: @escaping () async throws -> String
    ) {
        self.config = config
        self.tokenProvider = tokenProvider
        super.init()
        session = URLSession(
            configuration: .default,
            delegate: self,
            delegateQueue: nil
        )
        // A1 — ön plana geliş: sayaç sıfır + hemen dene (workQueue'da).
        onPlanGozcusu = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.workQueue.async { [weak self] in self?.onPlanaGeldi() }
        }
    }

    deinit {
        if let onPlanGozcusu { NotificationCenter.default.removeObserver(onPlanGozcusu) }
        // 20.31 — deinit tek erişimlidir; `closeInternal`ın kuyruk ön-koşuluna
        // takılmasın diye temizlik satır içi (tek örnek singleton: pratikte koşmaz).
        pingTask?.cancel()
        receiveTask?.cancel()
        reconnectTask?.cancel()
        task?.cancel(with: .normalClosure, reason: "deinit".data(using: .utf8))
    }

    /// 20.31 (TSan 2026-09-05) — alan yazımları (`task` · `receiveTask` · `pingTask` ·
    /// `reconnectTask` · `isConnecting` · `reconnectAttempt` · bayraklar) YALNIZ
    /// `workQueue`da. Delegate kuyruğu / cooperative pool / completion'dan gelen her
    /// yol hop eder. Kilitli gövdeler bu ön-koşulla başlar (Debug'da yanlış kuyruk =
    /// o satırda durur; Release'de sıfır maliyet).
    @inline(__always) private func kuyrukOnKosulu() {
        #if DEBUG
        dispatchPrecondition(condition: .onQueue(workQueue))
        #endif
    }

    // MARK: Private

    private var session: URLSession!
    private var task: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var pingTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var isConnecting: Bool = false
    private var reconnectAttempt: Int = 0
    /// A1 — `willEnterForeground` gözcüsü (init'te kurulur, deinit'te sökülür).
    private var onPlanGozcusu: NSObjectProtocol?
    private var isUserInitiatedClose = false
    /// Server bizi başka bir session ile replace ettiğinde true olur.
    /// Bu durumda close(4000) gelince reconnect tetiklenmez — intentional replacement.
    private var isSessionReplaced = false
    /// X67 (2026-11-08) — OTURUM DEVREDİLDİ: sunucu `sessionReplaced` dedi, aynı uid başka bir istemcide.
    /// `isSessionReplaced` kapanışta sıfırlanır (tek kapanışın bayrağı); bu bayrak KALICIDIR. Açıkken
    /// `connectInternal` soket AÇMAZ — ekranların `onAppear` `connect()`i (Classic Pro/pozisyon listeleri)
    /// devredilen oturumu geri çalıp iki istemci arasında «replaced» ping-pong'u başlatıyordu (ölçüldü:
    /// aynı uid'li iki sim, Classic gezinti). Yalnız AÇIK NİYET temizler: `disconnect()` (çıkış),
    /// `reconnect()` (elle), `connect(devral: true)` (giriş · şerit dokunuşu) ve ön plana dönüş
    /// (`onPlanaGeldi`: son açan cihaz kazanır). Kapı: `ws_tek_soket_x67_guard`.
    private var oturumDevredildi = false {
        didSet { if oldValue != oturumDevredildi { devredildiPublisher.send(oturumDevredildi) } }
    }

    /// İnternet bağlantısı durumu için Combine subscription
    private var networkCancellable: AnyCancellable?
    /// İnternet kesilmeden önceki bağlantı durumu (geri geldiğinde reconnect için)
    private var wasConnectedBeforeNetworkLoss = false

    // reconnect sonrası tekrar kurulacak “niyet”ler
    private var desiredPresence: Bool = false
    private var desiredPnlPositionIds: [String] = []
    /// X359 (denetim tur 13 § 2) — satır PnL aboneliğinin son yazanı; boşaltma yalnız ondan gelirse uygulanır
    /// (`SKPnlAbonelikSahibi`). Yalnız `workQueue`da okunur / yazılır.
    private var pnlSahibi = SKPnlAbonelikSahibi()
    /// M4 · I5-d: `sk` konusunu açık tutan ekran sayısı. A1'den önce
    /// `subscribeSk()` niyet SAKLAMIYORDU → yeniden bağlanınca `sk` geri
    /// gelmiyor, SK ekranları kopuştan sonra sessizce dürtüsüz kalıyordu.
    /// Sayaç: iki ekrandan biri kapanınca ötekinin aboneliği düşmez.
    private var desiredSkSayaci: Int = 0
    /// M4 · I5-d: açık maç odaları (`sk:match:<id>` → açan ekran sayısı).
    private var desiredSkOdalari: [String: Int] = [:]
    #if DEBUG
    /// WS ölçümü (M4 notu §6 "≤ 1 msj/s"): `sk:arena` karesi / saniye.
    private var skArenaSaniye: Int = -1
    private var skArenaSaniyeKare: Int = 0
    private var skArenaEnCok: Int = 0
    #endif

    // MARK: - LFA Tap Outbox (Plan §61 — biyolojik input kaybı fix)
    //
    // User raporu: "4 defa tikladigim halde sadece 1 defa onegetsu atmisim gibi
    // davraniyor". Kök neden: `sendLFAAction` socket kopukken tap'i sessizce
    // `return` ile ÇÖPE ATIYORDU. Log'da WS saniyede bir kopup yeniden
    // bağlanıyor ("Socket is not connected" + reconnect döngüsü) → o
    // pencerelerde atılan HER tap kayboluyordu.
    //
    // Çözüm: tap'i drop etme, FIFO kuyruğa al. Bağlantı geri gelince (didOpen →
    // subscribeDesired) sırayla flush et. Payload'daki `timestamp` tap ANINDA
    // damgalanır — server biyolojik sırayı ve aralığı olduğu gibi görür,
    // APS hesabı bozulmaz.
    //
    // Cap: 240 tap. Biyolojik tavan ~35 APS; 240 ≈ 7 saniyelik kesintisiz
    // maksimum tempo. Bundan uzun kopmada en ESKİ tap düşer (yeni tap'ler
    // korunur) — kullanıcının son hareketleri her zaman kazanır.
    private var lfaOutbox: [LFAActionMessage] = []
    private let lfaOutboxCap = 240

    /// Plan §61 — outbox yaş sınırı. Server `lfa.socket.ts` tap'i
    /// `Math.abs(serverNow - clientTs) > 30000` ise "stale" diye REDDEDER
    /// (replay-attack koruması). Kuyrukta 30sn+ beklemiş tap'i göndermek
    /// boşuna trafik + server warn log spam'i demek.
    ///
    /// 25sn eşiği 5sn güvenlik payı bırakır (flush anı ile server'ın
    /// `Date.now()`'u arasındaki ağ gecikmesi + saat kayması için).
    ///
    /// Timestamp'i flush anında TAZELEMİYORUZ bilinçli olarak: tap'in gerçek
    /// zamanını yalanlamak APS'yi şişirir — biyolojik ölçüm bozulur, anti-cheat
    /// haklı olarak flag'ler. 25sn'den eski tap gerçekten kayıptır; sessizce
    /// düşer (o kadar uzun kopmada zaten oyun oynanmıyor).
    private let lfaOutboxMaxAgeMs: Double = 25_000
    /// 20.35 (2026-09-06) — biriken vuruşlar sunucuya İNSAN TEMPOSUYLA akar: orijinal
    /// tap aralıkları korunur, [taban, tavan] ms'ye kırpılır. Tek seferde patlatılırsa
    /// sunucu (varış zamanıyla sayan APS/CADENCE kapıları) makine görür → bayrak →
    /// koşu sıralamaya girmez. Taban 8 ms'nin ALTINDA olmamalı (CADENCE jitter eşiği),
    /// tavan uzun duraklamaları sıkıştırır (replay kopukluktan uzun sürmesin).
    private let lfaReplayGapMinMs: Double = 12
    private let lfaReplayGapMaxMs: Double = 400
    /// Oturum özetine giden sayaçlar (ölçüm: kaç vuruş kuyruktan gitti, kaçı 25 s+ eski
    /// diye düştü). `FunnelTelemetry.lfaSessionEnd` okur ve sıfırlar.
    private(set) var lfaOutboxFlushedCount = 0
    private(set) var lfaOutboxDroppedCount = 0

    /// Oturum sonu ölçümü: (kuyruktan giden, 25 s+ eski diye düşen) → sıfırlar.
    /// workQueue'da okunur; çağıran `completion`ı ana thread'de alır.
    public func lfaOutboxSayaclariniAlVeSifirla(_ completion: @escaping (Int, Int) -> Void) {
        workQueue.async { [weak self] in
            guard let self else { completion(0, 0); return }
            let f = self.lfaOutboxFlushedCount, d = self.lfaOutboxDroppedCount
            self.lfaOutboxFlushedCount = 0
            self.lfaOutboxDroppedCount = 0
            DispatchQueue.main.async { completion(f, d) }
        }
    }

    // MARK: Public API

    public func connect(devral: Bool = false) {
        // Plan §60 PASS 16 — idempotent: zaten connected/connecting ise no-op.
        // RealTimeTrackingModifier .onAppear + .onReceive(statePublisher) saniyede
        // 2-3 connect() spam üretiyordu (Pro tab açıldıktan sonra). connectInternal
        // SKIPPED kontrolü var ama print log spam'i + workQueue dispatch overhead'i
        // önlemek için early-return.
        let currentState = statePublisher.value
        // 20.31 — `isConnecting` workQueue'nun alanı; buradan (ana thread) okunmaz,
        // aynı bilgi `.connecting` durumunda.
        if currentState == .connected || currentState == .connecting {
            return
        }
        #if DEBUG
        print("🔵 WS connect() called")
        #endif
        workQueue.async { [weak self] in
            guard let self else { return }
            // X67 — devredilmiş oturumu yalnız açık niyet (giriş) geri alır; ekran görünümü almaz.
            if devral { self.oturumDevredildi = false }
            guard !self.oturumDevredildi else {
                #if DEBUG
                print("🟡 WS connect() SKIPPED — oturum devredildi")
                #endif
                return
            }
            self.isUserInitiatedClose = false
            self.startNetworkObserver()
            self.connectInternal()
        }
    }

    public func disconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = true
            self.oturumDevredildi = false   // X67 — çıkış: sonraki giriş temiz başlar
            self.stopNetworkObserver()
            self.closeInternal(
                code: .normalClosure,
                reason: "user-initiated",
                userInitiated: true
            )
        }
    }

    public func reconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = true
            self.closeInternal(
                code: .goingAway,
                reason: "manual-reconnect",
                userInitiated: true
            )
            self.isUserInitiatedClose = false
            self.oturumDevredildi = false   // X67 — elle yeniden bağlan = açık devralma
            self.connectInternal()
        }
    }

    // MARK: Subscriptions

    /// 🥇 SIRALAMA ANINDA CANLI (2026-08-31).
    ///
    /// The Reader: *"bir oyuncu bir skor elde ettiyse leaderboards should
    /// INSTANTLY record that, salise bile fazla."*
    ///
    /// ⚠ Sunucu bu topic'e abone OLMAYANA kare göndermez — sıralama ekranını
    /// açmamış oyuncu için ağ trafiği yoktur. Ekran kapanınca
    /// `unsubscribeLeaderboard()` çağrılır.
    public func subscribeLeaderboard() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.sendSubscribe(topics: [.leaderboard], positionIds: nil)
        }
    }

    public func unsubscribeLeaderboard() {
        workQueue.async { [weak self] in
            guard let self, self.task != nil else { return }
            self.sendJSON(UnsubscribeMessage(payload: .init(topics: [.leaderboard])))
        }
    }

    /// M3 (I4-A): SK yüzeyleri açılınca `sk` konusuna abone (merge; öteki
    /// konuları bozmaz). Sunucu bu konuya abone OLMAYANA kare göndermez —
    /// Arcade/Events açılmamış oyuncu için ağ trafiği yoktur. Ekran kapanınca
    /// `unsubscribeSk()`.
    public func subscribeSk() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredSkSayaci += 1
            if self.desiredSkSayaci == 1 {
                self.sendSubscribe(topics: [.sk], positionIds: nil)
            }
        }
    }

    public func unsubscribeSk() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.skBirak()
        }
    }

    /// M4 · I5-d (M4 notu §4.3): maç odasına GÖRÜNÜRKEN abone ol. `sk`
    /// konusunu da açık tutar (sunucu odayı yalnız `sk` abonesine ekler);
    /// karşılığı `unsubscribeSkOda` — ekran kaybolurken. Oda kimliği
    /// sunucunun desenine uymazsa (`sk:match:[A-Za-z0-9_-]{1,64}`) hiçbir
    /// şey gönderilmez.
    public func subscribeSkOda(_ matchId: String) {
        let oda = Self.skOdasi(matchId)
        guard Self.skOdaGecerliMi(oda) else { return }
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredSkSayaci += 1
            self.desiredSkOdalari[oda, default: 0] += 1
            self.sendSubscribe(topics: [.sk], positionIds: nil, skRooms: [oda])
        }
    }

    public func unsubscribeSkOda(_ matchId: String) {
        let oda = Self.skOdasi(matchId)
        guard Self.skOdaGecerliMi(oda) else { return }
        workQueue.async { [weak self] in
            guard let self else { return }
            if let n = self.desiredSkOdalari[oda] {
                if n <= 1 {
                    self.desiredSkOdalari[oda] = nil
                    if self.task != nil {
                        self.sendJSON(UnsubscribeMessage(payload: .init(topics: [], skRooms: [oda])))
                    }
                } else {
                    self.desiredSkOdalari[oda] = n - 1
                }
            }
            self.skBirak()
        }
    }

    /// Sunucu `sk.yayin.ts` `skOdasi` / `skOdaGecerliMi` aynası.
    nonisolated static func skOdasi(_ matchId: String) -> String { "sk:match:" + matchId }
    nonisolated static func skOdaGecerliMi(_ oda: String) -> Bool {
        oda.range(of: "^sk:match:[A-Za-z0-9_-]{1,64}$", options: .regularExpression) != nil
    }

    /// `sk` sayacını bir düşürür; sıfırda konudan çıkar (sunucu odaları da siler).
    private func skBirak() {
        kuyrukOnKosulu()
        guard desiredSkSayaci > 0 else { return }
        desiredSkSayaci -= 1
        if desiredSkSayaci == 0 {
            desiredSkOdalari.removeAll()
            if task != nil {
                sendJSON(UnsubscribeMessage(payload: .init(topics: [.sk])))
            }
        }
    }

    public func subscribePresence() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredPresence = true
            self.sendSubscribe(topics: [.presence], positionIds: nil)
        }
    }

    public func subscribePnl(positionIds: [String], sahip: String? = nil) {
        workQueue.async { [weak self] in
            self?.pnlAboneligiYaz(positionIds, sahip: sahip)
        }
    }

    /// X359 — aboneliğin TEK yazıcısı, `workQueue`da (çağıranlar tek sıçramayla gelir; eskiden `updatePnlPositions`
    /// kuyruğa iki kez giriyordu, gelen ekranın aboneliği boşaltmanın önüne geçebiliyordu).
    private func pnlAboneligiYaz(_ positionIds: [String], sahip: String?) {
        pnlSahibi.abone(sahip)
        do {
            // Plan §60 PASS 16 — idempotent guard: aynı positionIds ile
            // re-subscribe etme. RealTimeTrackingModifier .onReceive(statePublisher)
            // + .onChange(positionIds) + .onAppear üçlüsü loglarda saniyede 2-3
            // sendSubscribe spam üretiyordu (Pro tab açıldıktan sonra). Backend
            // overload + battery drain riski. Set comparison ile dedupe.
            let newSet = Set(positionIds)
            let oldSet = Set(self.desiredPnlPositionIds)
            guard newSet != oldSet else { return }
            self.desiredPnlPositionIds = positionIds
            self.sendSubscribe(
                topics: [.pcs, .activeMissions],
                positionIds: positionIds
            )
        }
    }

    public func updatePnlPositions(_ ids: [String], sahip: String? = nil) {
        workQueue.async { [weak self] in
            guard let self = self else { return }
            // Bağlantı varsa ve aktifse gönder
            guard self.task != nil,
                self.statePublisher.value == .connected
            else {
                return
            }
            self.pnlAboneligiYaz(ids, sahip: sahip)   // X359: tek sıçrama
        }
    }

    /// X359 (denetim tur 13 § 2) — ekrandan çıkan listenin boşaltması: yalnız aboneliği son yazan kendisiyse uygulanır.
    /// Gelen ekran önce yazdıysa (sıra ne olursa olsun) onun aboneliği kalır.
    public func pnlAboneliginiBirak(sahip: String) {
        workQueue.async { [weak self] in
            guard let self, self.pnlSahibi.birakabilir(sahip) else { return }
            guard self.task != nil, self.statePublisher.value == .connected else { return }
            self.pnlAboneligiYaz([], sahip: nil)
        }
    }

    private var desiredEquity: Bool = false

    public func subscribeEquity() {
        workQueue.async { [weak self] in
            guard let self else { return }
            // Plan §60 PASS 16 — idempotent: tek seferde subscribe yeterli.
            guard !self.desiredEquity else { return }
            self.desiredEquity = true
            // Position ID gerekmez, sadece topic gönderiyoruz
            self.sendSubscribe(topics: [.pcs], positionIds: nil)
        }
    }

    /// FAZ-4 — canlı event leaderboard topic'ine abone (merge; diğer topic'leri
    /// bozmaz). Detay ekranı açılınca çağrılır; polled leaderboard fallback kalır.
    public func subscribeLiveEvents() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.sendSubscribe(topics: [.liveEvents], positionIds: nil)
        }
    }

    // ── SOHBET ────────────────────────────────────────────────────────────
    public func chatSubscribe(channels: [String], dmPeers: [String]? = nil) {
        workQueue.async { [weak self] in
            guard let self, self.task != nil, self.statePublisher.value == .connected else { return }
            self.sendJSON(ChatSubscribeMessage(
                type: "chat:subscribe",
                payload: .init(channels: channels, dmPeers: dmPeers)
            ))
        }
    }

    public func chatUnsubscribe(channels: [String], dmPeers: [String]? = nil) {
        workQueue.async { [weak self] in
            guard let self, self.task != nil, self.statePublisher.value == .connected else { return }
            self.sendJSON(ChatSubscribeMessage(
                type: "chat:unsubscribe",
                payload: .init(channels: channels, dmPeers: dmPeers)
            ))
        }
    }

    /// Mesaj gönder.
    ///
    /// ⚠ Bağlantı yoksa SESSİZCE DÜŞMEZ: `chatSendResults`e bir `ok:false`
    /// basılır. Sessiz düşüş, oyuncuya gönderilmiş sanılan bir mesaj
    /// bırakırdı — bu deponun kayıtlı sınıfı (`sendLFAAction` aynı kusuru
    /// taşıyor ve ayrı bir kalem).
    public func chatSend(channel: String, body: String, roomId: String? = nil, peerId: String? = nil) {
        workQueue.async { [weak self] in
            guard let self else { return }
            guard self.task != nil, self.statePublisher.value == .connected else {
                DispatchQueue.main.async {
                    self.chatSendResults.send(ChatSendResult(
                        ok: false, code: "CHAT_OFFLINE", message: nil, bitis: nil
                    ))
                }
                return
            }
            self.sendJSON(ChatSendMessage(payload: .init(
                channel: channel, body: body, roomId: roomId, peerId: peerId
            )))
        }
    }

    public func chatRequestHistory(channel: String, limit: Int = 50, roomId: String? = nil, peerId: String? = nil) {
        workQueue.async { [weak self] in
            guard let self, self.task != nil, self.statePublisher.value == .connected else { return }
            self.sendJSON(ChatHistoryRequest(payload: .init(
                channel: channel, limit: limit, roomId: roomId, peerId: peerId
            )))
        }
    }

    public func sendLFAAction(_ action: LFAAction) {
        // Plan §61 — timestamp TAP ANINDA damgalanır (workQueue'ya girmeden
        // önce). Kuyrukta beklese bile server tap'in gerçek zamanını görür;
        // APS/combo penceresi kaymaz.
        let msg = LFAActionMessage(
            payload: LFAActionPayload(
                action: action,
                timestamp: Date().timeIntervalSince1970 * 1000
            )
        )

        workQueue.async { [weak self] in
            guard let self else { return }

            // Plan §61 — bağlantı yoksa DROP ETME, kuyruğa al.
            guard self.task != nil, self.statePublisher.value == .connected else {
                self.lfaOutbox.append(msg)
                if self.lfaOutbox.count > self.lfaOutboxCap {
                    // Cap aşıldı: en eski tap'i düşür, yenileri koru.
                    self.lfaOutbox.removeFirst(self.lfaOutbox.count - self.lfaOutboxCap)
                }
                #if DEBUG
                print("🟠 LFA tap QUEUED (offline) — outbox: \(self.lfaOutbox.count)")
                #endif
                return
            }

            // Bağlantı var: önce birikmiş kuyruk (insan temposuyla akar), sonra bu
            // tap → canlı tap replay'i BEKLEMEZ (sunucu sıraya bakmaz). Gönderim
            // hatasında tap kuyruğa geri döner (20.36).
            self.flushLFAOutboxLocked()
            self.sendLFAJSONLocked(msg)
        }
    }

    /// Plan §61 — kuyruğu sırayla gönderir. YALNIZ workQueue içinden çağrılır.
    /// Socket ölmüşse kuyruk olduğu gibi kalır (bir sonraki bağlantıda dener).
    ///
    /// 20.35 (2026-09-06) — ARTIK TEK SEFERDE PATLATMAZ: `replayLocked` biriken
    /// vuruşları orijinal aralıklarıyla (kırpılmış) akıtır. Canlı tap'ler beklemez
    /// (sunucu zaman damgasına göre sıralamaz; combo toplamı sıradan bağımsız).
    private func flushLFAOutboxLocked() {
        kuyrukOnKosulu()
        guard !lfaOutbox.isEmpty else { return }
        guard task != nil, statePublisher.value == .connected else { return }

        let queued = lfaOutbox
        lfaOutbox.removeAll(keepingCapacity: true)

        // Plan §61 — server'ın 30sn stale guard'ını geçemeyecek tap'leri ELE.
        // Göndermek boşuna: server `return` eder, sadece warn log üretir.
        let nowMs = Date().timeIntervalSince1970 * 1000
        let pending = queued.filter { nowMs - $0.payload.timestamp <= lfaOutboxMaxAgeMs }
        let dropped = queued.count - pending.count
        lfaOutboxDroppedCount += dropped
        lfaOutboxFlushedCount += pending.count

        #if DEBUG
        print("🟢 LFA outbox REPLAY — \(pending.count) tap insan temposuyla"
              + (dropped > 0 ? " (\(dropped) tap 25sn+ eski, düşürüldü)" : ""))
        #endif

        // 20.40 — OYUNCUYA SÖYLE. Release'de tek iz `qd` sayacıydı; oyuncu
        // "acaba saydı mı?" diye kalıyordu. Yayın YALNIZ kayıp varken çıkar:
        // sıfır düşüşte hiçbir şey söylemek gürültüdür.
        if dropped > 0 {
            let n = dropped
            DispatchQueue.main.async { [weak self] in
                self?.lfaOutboxDrops.send(n)
            }
        }

        replayLocked(pending, index: 0)
    }

    /// 20.35 — `pending[index]`i gönderir, sonrakini orijinal aralık kadar sonra
    /// (workQueue.asyncAfter) planlar. Bağlantı yeniden düşerse kalanlar kuyruğun
    /// BAŞINA geri döner (sıra korunur; bir sonraki flush yeniden oynatır).
    private func replayLocked(_ pending: [LFAActionMessage], index: Int) {
        kuyrukOnKosulu()
        guard index < pending.count else { return }
        guard task != nil, statePublisher.value == .connected else {
            lfaOutbox.insert(contentsOf: pending[index...], at: 0)
            return
        }
        sendLFAJSONLocked(pending[index])
        let next = index + 1
        guard next < pending.count else { return }
        let ham = pending[next].payload.timestamp - pending[index].payload.timestamp
        let gapMs = min(lfaReplayGapMaxMs, max(lfaReplayGapMinMs, ham))
        workQueue.asyncAfter(deadline: .now() + .milliseconds(Int(gapMs))) { [weak self] in
            self?.replayLocked(pending, index: next)
        }
    }

    /// LFA mesajı gönderimi: hata olursa mesaj KAYBOLMAZ, kuyruğun başına döner
    /// (20.36 — el sıkışma/kopuş penceresinde `t.send` hatası tap'i sessizce yutuyordu).
    private func sendLFAJSONLocked(_ msg: LFAActionMessage) {
        kuyrukOnKosulu()
        guard let t = self.task else {
            lfaOutbox.insert(msg, at: 0)
            return
        }
        do {
            let data = try JSONEncoder().encode(msg)
            guard let text = String(data: data, encoding: .utf8) else { return }
            t.send(.string(text)) { [weak self] error in
                guard let error else { return }
                self?.workQueue.async { [weak self] in
                    guard let self else { return }
                    if self.lfaOutbox.count < self.lfaOutboxCap { self.lfaOutbox.insert(msg, at: 0) }
                    self.handleFailureLocked(error, from: t)
                }
            }
        } catch {
            handleFailure(error)
        }
    }

    // MARK: Connect/Close internals

    private func connectInternal() {
        kuyrukOnKosulu()
        // X67 — TEK KAPI: devredilmiş oturumda hiçbir yol (ekran · ağ gözcüsü · ön plan · geri çekilme) soket açmaz.
        guard !oturumDevredildi else { return }
        #if DEBUG
        // X233 — ölçüm anahtarı (`-sk_ws_kapali`): istemci soketi açılmaz, Server akışı ve REST yedeği sürer.
        guard !SKWSKapatmaAnahtari.acik else { return }
        #endif
        guard NetworkMonitor.shared.isConnected else {
            return
        }
        guard task == nil, !isConnecting else {
            #if DEBUG
            print("🔵 WS connectInternal SKIPPED - task:\(task != nil) isConnecting:\(isConnecting)")
            #endif
            return
        }
        isConnecting = true
        isSessionReplaced = false   // Yeni bağlantıda flag'i sıfırla
        #if DEBUG
        print("🔵 WS connectInternal START - getting token...")
        #endif
        statePublisher.send(.connecting)

        Task { [weak self] in
            guard let self else { return }
            do {
                let token = try await tokenProvider()
                guard let url = Self.makeURL(with: token) else {
                    throw URLError(.badURL)   // 20.31 — alan yazımı catch hop'unda
                }

                var request = URLRequest(url: url)
                request.timeoutInterval = 30
                for (k, v) in config.additionalHeaders {
                    request.setValue(v, forHTTPHeaderField: k)
                }

                self.workQueue.async { [weak self] in
                    guard let self else { return }
                    #if DEBUG
                    print("🟢 WS creating task for URL: \(request.url?.absoluteString ?? "nil")")
                    #endif
                    let t = self.session.webSocketTask(with: request)
                    self.task = t
                    self.isConnecting = false
                    t.resume()
                    self.startReceiveLoop(task: t)
                    self.startPing()
                    // subscribeDesired() artık YALNIZCA urlSession didOpen delegate'inde —
                    // burada da çağırırsak presence/pcs topic'leri 2x gönderiliyor ve
                    // server duplicate subscribe nedeniyle connection'ı reset ediyordu.
                    // reconnectAttempt sıfırlaması da ilk "subscribed" ack'ine taşındı
                    // (handleText case "subscribed") — handshake ≠ alive.
                }
            } catch {
                #if DEBUG
                print("🔴 WS connectInternal FAILED: \(error)")
                #endif
                // 20.31 — cooperative pool'dan alan yazımı YOK: workQueue'ya hop.
                self.workQueue.async { [weak self] in
                    guard let self else { return }
                    self.isConnecting = false
                    self.handleFailureLocked(error, from: nil)
                }
            }
        }
    }

    private func closeInternal(
        code: URLSessionWebSocketTask.CloseCode,
        reason: String?,
        userInitiated: Bool
    ) {
        kuyrukOnKosulu()
        statePublisher.send(.closing)
        stopPing()
        receiveTask?.cancel()
        reconnectTask?.cancel()

        let reasonData = reason?.data(using: .utf8)
        task?.cancel(with: code, reason: reasonData)
        task = nil

        statePublisher.send(.disconnected)
    }

    // MARK: URL helper

    private static func makeURL(with token: String) -> URL? {
        // API adresi yok (OFFLINE derleme): soket kurulmaz, durum OFFLINE kalır.
        guard let taban = APIConfig.adres else { return nil }
        var comps = URLComponents(url: taban, resolvingAgainstBaseURL: false)!
        // http → ws, https → wss
        comps.scheme = (comps.scheme == "https") ? "wss" : "ws"
        comps.queryItems = [URLQueryItem(name: "token", value: token)]
        return comps.url
    }

    // MARK: Subscribe helpers

    private func subscribeDesired() {
        kuyrukOnKosulu()
        if desiredPresence {
            sendSubscribe(topics: [.presence], positionIds: nil)
        }
        if desiredEquity {
            sendSubscribe(topics: [.pcs], positionIds: nil)
        }
        // PnL subscription'ı yalnız gerçekten izlenen positionId varsa yap.
        // LFA-only modda hiçbir view subscribePnl çağırmaz → bu blok atlanır.
        if !desiredPnlPositionIds.isEmpty {
            sendSubscribe(
                topics: [.pcs, .activeMissions],
                positionIds: desiredPnlPositionIds
            )
        }
        // M4 · I5-d: `sk` + açık maç odaları yeniden bağlanınca geri gelir
        // (A1 sonsuz yeniden bağlanır; niyet kaybolursa ekran sessizce donar).
        if desiredSkSayaci > 0 {
            sendSubscribe(topics: [.sk], positionIds: nil,
                          skRooms: desiredSkOdalari.isEmpty ? nil : desiredSkOdalari.keys.sorted())
        }

        // Plan §61 — bağlantı geri geldi: kopukluk sırasında kuyruğa alınan
        // tap'leri sırayla gönder. Bu satır olmadan outbox hiç boşalmaz.
        //
        // workQueue.async ZORUNLU: `subscribeDesired()` URLSession delegate'inden
        // (didOpenWithProtocol) çağrılıyor ve session `delegateQueue: nil` ile
        // kuruldu → delegate kendi background queue'sunda koşuyor. `lfaOutbox`
        // tap yolunda workQueue'dan mutate ediliyor; iki queue'dan aynı array'e
        // dokunmak data race demek. Hop ile tek sahip queue korunur.
        workQueue.async { [weak self] in
            self?.flushLFAOutboxLocked()
        }
    }

    private func sendSubscribe(topics: [Topic], positionIds: [String]?, skRooms: [String]? = nil) {
        kuyrukOnKosulu()
        guard task != nil else {
            #if DEBUG
            print("🔴 WS sendSubscribe SKIPPED (no task) topics: \(topics.map { $0.rawValue })")
            #endif
            return
        }
        #if DEBUG
        print("🟢 WS sendSubscribe topics: \(topics.map { $0.rawValue })")
        #endif
        let msg = SubscribeMessage(
            payload: .init(topics: topics, positionIds: positionIds, skRooms: skRooms)
        )
        sendJSON(msg)
    }

    // MARK: Sending

    private func sendJSON<T: Encodable>(_ value: T) {
        kuyrukOnKosulu()
        guard let t = self.task else { return }
        do {
            let data = try JSONEncoder().encode(value)
            guard let text = String(data: data, encoding: .utf8) else { return }
            t.send(.string(text)) { [weak self] error in
                if let error { self?.handleFailure(error, from: t) }
            }
        } catch {
            handleFailure(error)
        }
    }

    // MARK: Receive

    private func startReceiveLoop(task t: URLSessionWebSocketTask) {
        kuyrukOnKosulu()
        receiveTask?.cancel()
        // 20.31 — soket BİR KEZ yakalanır; `self.task` cooperative pool'dan her karede
        // OKUNMAZ (TSan: delegate kuyruğundaki `task = nil` ile yarışıyordu). Soket
        // iptal edilince `receive()` zaten fırlatır → döngü doğal biter.
        receiveTask = Task { [weak self] in
            guard let self else { return }
            // 20.36 (2026-09-06) — `.connected` BURADA gönderilmez: soket henüz
            // açılmamışken durum "bağlı" olunca el sıkışma penceresindeki tap'ler
            // outbox yerine doğrudan `t.send`e gidip sessizce kayboluyordu. Durum
            // yalnız `didOpenWithProtocol` hop'unda `.connected` olur; o ana dek
            // tap'ler kuyrukta bekler ve açılışta insan temposuyla akar.

            while !Task.isCancelled {
                do {
                    let msg = try await t.receive()
                    switch msg {
                    case .string(let text): self.handleText(text)
                    case .data(let data): self.handleData(data)
                    @unknown default: break
                    }
                } catch {
                    // Only break silently if WE explicitly cancelled the task.
                    // If iOS cancelled it (e.g. app suspended by Unity), we must reconnect.
                    if (error as NSError).code == NSURLErrorCancelled && Task.isCancelled {
                        break
                    }
                    self.handleFailure(error, from: t)
                    break
                }
            }
        }
    }

    #if DEBUG
    /// WS ölçümü (DEBUG): duvar saati saniyesi başına `sk:arena` karesi; saniye
    /// dönünce o saniyenin sayısı ve oturumun en yükseği basılır
    /// (`[skArenaWS]`, M4 notu §6 "≤ 1 msj/s"). Yalnız alma döngüsünden çağrılır.
    private func skArenaKaresiniSay() {
        let sn = Int(Date().timeIntervalSince1970)
        if sn != skArenaSaniye {
            if skArenaSaniye >= 0 {
                skArenaEnCok = max(skArenaEnCok, skArenaSaniyeKare)
                print("[skArenaWS] saniye=\(skArenaSaniye) kare=\(skArenaSaniyeKare) enCok=\(skArenaEnCok)")
            }
            skArenaSaniye = sn
            skArenaSaniyeKare = 0
        }
        skArenaSaniyeKare += 1
    }
    #endif

    private func handleText(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        let decoder = JSONDecoder()

        if let peek = try? JSONDecoder().decode(EnvelopePeek.self, from: data) {
            // 2026-05-05 — LFA hot-path frame'leri (state_update, action_rejected,
            // pnlUpdate gibi yüksek frekanslılar) her tap'te print → main-thread
            // contention + iOSConsole I/O lock. Sustain 120Hz için sessiz.
            // Düşük-frekanslı diagnostic event'ler hâlâ log'lanır.
            switch peek.type {
            case "lfa:state_update", "lfa:action_rejected", "pnlUpdate", "equityUpdate", "market:price_update":
                break
            default:
                #if DEBUG
                print("🔵 WS received: \(peek.type)")
                #endif
            }
            switch peek.type {
            // 🥇 SIRALAMA ANINDA CANLI — sunucu bir skor yazdığı AN gelir.
            case "leaderboard:update":
                if let env = try? JSONDecoder().decode(LeaderboardUpdateEnvelope.self, from: data) {
                    DispatchQueue.main.async { self.leaderboardUpdates.send(env.payload) }
                }

            case "signal:update":
                if let u = SignalUpdateEnvelope.coz(data) {
                    DispatchQueue.main.async { self.signalUpdates.send(u) }
                } else {
                    #if DEBUG
                    print("🔴 WS signal:update çözülemedi: \(text.prefix(200))")
                    #endif
                }

            case "clash:changed":
                if let env = try? JSONDecoder().decode(ClashChangeEnvelope.self, from: data) {
                    let c = ClashChange(
                        clashId: env.payload.clashId, reason: env.payload.reason,
                        turn: env.payload.turn, status: env.payload.status
                    )
                    DispatchQueue.main.async { self.clashChanges.send(c) }
                }
            case "chat:message":
                if let env = try? JSONDecoder().decode(ChatMessageEnvelope.self, from: data) {
                    let m = ChatMessage(
                        id: env.payload.id, channel: env.payload.channel,
                        senderId: env.payload.senderId,
                        senderUsername: env.payload.senderUsername,
                        body: env.payload.body,
                        createdAt: env.payload.createdAt
                    )
                    DispatchQueue.main.async { self.chatMessages.send(m) }
                }
            case "chat:history":
                if let env = try? JSONDecoder().decode(ChatHistoryEnvelope.self, from: data) {
                    let kanal = env.payload.channel
                    let liste = env.payload.messages.map {
                        ChatMessage(id: $0.id, channel: kanal, senderId: $0.senderId,
                                    senderUsername: $0.senderUsername,
                                    body: $0.body, createdAt: $0.createdAt)
                    }
                    DispatchQueue.main.async { self.chatHistory.send((kanal, liste)) }
                }
            case "chat:sendResult":
                if let env = try? JSONDecoder().decode(ChatSendResultEnvelope.self, from: data) {
                    let r = ChatSendResult(ok: env.payload.ok, code: env.payload.kod,
                                           message: env.payload.mesaj, bitis: env.payload.bitis)
                    DispatchQueue.main.async { self.chatSendResults.send(r) }
                }
            case "chat:subscribed":
                break
            case "onlineCount":
                if let env = try? JSONDecoder().decode(
                    OnlineCountEnvelope.self,
                    from: data
                ) {
                    onlineCount.send(env.payload.count)
                }

            case "pnlUpdate":
                if let env = try? JSONDecoder().decode(
                    PnlUpdateEnvelope.self,
                    from: data
                ), env.payload.rulesVersion == "SK_1" {
                    let upd = PnlUpdate(
                        positionId: env.payload.positionId,
                        userId: env.payload.userId,
                        pnl: env.payload.pnlDecimal,
                        asOf: env.payload.asOf
                    )
                    pnlUpdates.send(upd)
                    var map = latestPnlByPosition.value
                    map[upd.positionId] = upd.pnl
                    latestPnlByPosition.send(map)
                }

            case "subscribed":
                // Server bizi gerçekten kabul etti — connection alive.
                // Backoff sayacını burada sıfırla (didOpen'da değil), aksi halde
                // "didOpen + hemen close" döngüsü backoff'u her seferinde
                // 1s'ye çekiyor ve reconnect fırtınası oluşuyor.
                workQueue.async { [weak self] in
                    self?.reconnectAttempt = 0
                }

            case "equityUpdate":
                do {
                    let env = try decoder.decode(
                        EquityUpdateEnvelope.self,
                        from: data
                    )
                    let domainModel = env.payload.toDomain()
                    equityUpdates.send(domainModel)
                } catch {
                    #if DEBUG
                    print("🔴 WS equityUpdate DECODE FAILED: \(error)")
                    #endif
                    if let text = String(data: data, encoding: .utf8) {
                        #if DEBUG
                        print("🔴 WS equityUpdate raw: \(text.prefix(300))")
                        #endif
                    }
                }

            case "lfa:state_update":
                do {
                    let env = try decoder.decode(LFAStateUpdateEnvelope.self, from: data)
                    let p = env.payload
                    lfaStateUpdates.send(LFAStateUpdate(
                        rawCombo: p.rawCombo,
                        displayCombo: p.displayCombo,
                        rawScore: p.rawScore,
                        displayScore: p.displayScore,
                        isOmegatsuActive: p.isOmegatsuActive,
                        isOmegatsuTriggered: p.isOmegatsuTriggered,
                        p1xEarned: p.p1xEarned ?? "0",
                        goldEarned: p.goldEarned ?? "0",
                        goldBonusTavan: p.goldBonusTavan ?? false,
                        fireStacks: p.fireStacks ?? 0
                    ))
                } catch {
                    #if DEBUG
                    print("🔴 WS lfa:state_update DECODE FAILED: \(error)")
                    #endif
                    if let text = String(data: data, encoding: .utf8) {
                        #if DEBUG
                        print("🔴 WS lfa:state_update raw: \(text.prefix(300))")
                        #endif
                    }
                }

            case "lfa:omegatsu_result":
                do {
                    let env = try decoder.decode(LFAOmegatsuResultEnvelope.self, from: data)
                    let p = env.payload
                    let dropInfo: LFADropInfo? = p.drop.map {
                        LFADropInfo(itemName: $0.itemName, itemCode: $0.itemCode, imageUrl: $0.imageUrl, level: $0.level, tierDisplay: $0.tierDisplay)
                    }
                    lfaOmegatsuResults.send(LFAOmegatsuResult(
                        score: p.score,
                        displayScore: p.displayScore,
                        peakAPS: p.peakAPS,
                        dropTier: p.dropTier,
                        drop: dropInfo,
                        currentStreak: p.currentStreak,
                        currentChainCount: p.currentChainCount,
                        dailyP1xReward: p.dailyP1xReward,
                        isFirstChainOfDay: p.isFirstChainOfDay ?? false,
                        // ⚠ `?? true` YAZILMADI: bilinmeyeni "sayıldı" saymak
                        // kapatılan sessizliği geri getirirdi.
                        ranked: p.ranked,
                        rankedReason: p.rankedReason
                    ))
                } catch {
                    #if DEBUG
                    print("🔴 WS lfa:omegatsu_result DECODE FAILED: \(error)")
                    #endif
                    if let text = String(data: data, encoding: .utf8) {
                        #if DEBUG
                        print("🔴 WS lfa:omegatsu_result raw: \(text.prefix(300))")
                        #endif
                    }
                }

            case "lfa:action_rejected":
                do {
                    let env = try decoder.decode(LFAActionRejectionEnvelope.self, from: data)
                    lfaActionRejections.send(LFAActionRejection(reason: env.payload.reason))
                } catch {
                    #if DEBUG
                    print("🔴 WS lfa:action_rejected DECODE FAILED: \(error)")
                    #endif
                    if let text = String(data: data, encoding: .utf8) {
                        #if DEBUG
                        print("🔴 WS lfa:action_rejected raw: \(text.prefix(300))")
                        #endif
                    }
                }

            case "sessionReplaced":
                // Server bizi yeni bir session ile replace etti (aynı kullanıcı yeni bağlantı açtı).
                // Bu close() intentional — reconnect loop'u tetiklememeli.
                // isUserInitiatedClose ile aynı etkiyi yaratıyoruz ama semantik ayrı tutuyoruz.
                #if DEBUG
                print("🟡 WS sessionReplaced — suppressing reconnect")
                #endif
                self.workQueue.async { [weak self] in
                    guard let self else { return }
                    self.isSessionReplaced = true
                    self.oturumDevredildi = true       // X67 — kalıcı: ekranlar geri çalmaz
                    self.isUserInitiatedClose = true   // scheduleReconnect guard'ını tetikler
                    self.closeInternal(
                        code: .normalClosure,
                        reason: "session-replaced",
                        userInitiated: true
                    )
                }

            case "reauthRequired":
                // Server token'ın expire olmak üzere olduğunu bildiriyor.
                // Yeni WS AÇMA — bu replacement loop'unu tetikler.
                // Mevcut connection üzerinden token'ı yenile ve refreshAuth gönder.
                #if DEBUG
                print("🟡 WS reauthRequired — refreshing token inline")
                #endif
                Task { [weak self] in
                    guard let self else { return }
                    do {
                        let freshToken = try await self.tokenProvider()
                        struct RefreshAuthMsg: Encodable {
                            let type: String = "refreshAuth"
                            let payload: Payload
                            struct Payload: Encodable { let token: String }
                        }
                        self.workQueue.async { [weak self] in
                            guard let self else { return }
                            self.sendJSON(RefreshAuthMsg(payload: .init(token: freshToken)))
                            #if DEBUG
                            print("🟢 WS refreshAuth sent inline")
                            #endif
                        }
                    } catch {
                        #if DEBUG
                        print("🔴 WS reauthRequired token refresh failed: \(error)")
                        #endif
                    }
                }

            case "market:price_update":
                // 2026-05-03 — Tolerant parse: backend `prices: {BTC: 78500}`
                // bazı durumlarda Int olarak serialize ediyor; eski cast
                // `as? [String: Double]` Int değerlerde fail edip frame'i
                // sessizce drop ediyordu. Şimdi `[String: Any]` üzerinden
                // her bir değer ya Double ya da Int → Double dönüşümle
                // güvenli okunur. Hatalı değerler atlanır, geri kalan publish.
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let payload = json["payload"] as? [String: Any],
                   let rawPrices = payload["prices"] as? [String: Any] {
                    var prices: [String: Double] = [:]
                    for (key, value) in rawPrices {
                        if let d = value as? Double {
                            prices[key] = d
                        } else if let i = value as? Int {
                            prices[key] = Double(i)
                        } else if let n = value as? NSNumber {
                            prices[key] = n.doubleValue
                        }
                    }
                    if !prices.isEmpty {
                        // X381 · #400 — soket açılışındaki anlık görüntü sembol başına işlem anı taşır (`payload.asOf`,
                        // epoch ms; add-only). Defter yayından ÖNCE yazılır: dinleyen yaşı oradan okur, sonradan kurulan
                        // dinleyici oradan tohumlanır. Damgasız çerçeve bugünkü gibi geliş anıyla yazılır.
                        var asOf: [String: Double?] = [:]
                        if let ham = payload["asOf"] as? [String: Any] {
                            // Denetim 3 Ş1: okunamayan / null damga anahtarı SİLMEZ (`.some(nil)`): çerçeve damgasız sayılmaz,
                            // fiyat taze sayılmaz. ISO metin damga (`toISOString()`) okunur.
                            for (key, value) in ham { asOf[key.buyukHarf(.kod)] = .some(SKSonFiyatDefteri.damgaMs(value)) }
                        }
                        var buyuk: [String: Double] = [:]
                        for (key, value) in prices { buyuk[key.buyukHarf(.kod)] = value }
                        SKSonFiyatDefteri.ortak.yaz(fiyatlar: buyuk, asOfMs: asOf,
                                                    gelisMs: Date().timeIntervalSince1970 * 1000)
                        marketPriceUpdates.send(prices)
                    }
                }

            case "liveEvent:leaderboard":
                if let env = try? JSONDecoder().decode(LiveEventLbEnvelope.self, from: data) {
                    let myUid = FirebaseAuthService.shared.currentUser?.uid
                    let entries = env.payload.entries.map {
                        EventLeaderboardEntryDTO(
                            rank: $0.rank,
                            userId: $0.userId,
                            name: $0.name,
                            avatarUrl: $0.avatarUrl,
                            score: $0.score,
                            isMe: $0.userId == myUid
                        )
                    }
                    liveEventLeaderboardUpdates.send((code: env.payload.code, entries: entries))
                }

            case "positionsReady":
                positionsReadyUpdates.send()

            case "positionsDirty":
                positionsDirtyUpdates.send()

            case "sk:update":
                // M3 · S4-A karesi `{ type:'sk:update', payload:{ tur, …, at } }`.
                // Tür süzülmez: her SK servisi kendi `tur`unu dinler. Alanlar
                // hoşgörülü okunur (`[String: Any]`); `tur` yoksa kare düşer.
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let payload = json["payload"] as? [String: Any],
                   let tur = payload["tur"] as? String {
                    #if DEBUG
                    if tur == "sk:arena" { skArenaKaresiniSay() }
                    #endif
                    skUpdates.send(SKYayinKaresi(tur: tur, alanlar: payload))
                }

            case "sk:wallet":
                // M2 dürtüsü (Server `wssOnline.ts` · `cuzdan.socket.ts`): konu
                // aboneliği istemez, kişiye gider. Bakiye taşımaz — yalnız sebep.
                if let sebep = SKCuzdanDurtusu.sebep(data) {
                    DispatchQueue.main.async { self.skWalletNudges.send(sebep) }
                }

            case "positionClosedDetail":
                // 2026-05-11 — Backend liquidation/TPSL/manual close anlık
                // detail event'i (PnL + symbol + closeReason). 5s throttle'lı
                // positionsDirty'den bağımsız → PnLCelebrationOverlay instant
                // tetiklenir (bilmemkac dolar realize animasyonu).
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let payload = json["payload"] as? [String: Any] {
                    let pnl = Double(payload["pnl"] as? String ?? "0") ?? 0
                    let base = Double(payload["baseEnergy"] as? String ?? "1") ?? 1
                    let pct = base > 0 ? (pnl / base * 100) : 0
                    let payloadOut = PnLClosePayload(
                        pnlUsd: pnl,
                        pnlPercent: pct,
                        symbol: (payload["symbol"] as? String) ?? "",
                        side: (payload["side"] as? String) ?? "",
                        closeReason: payload["closeReason"] as? String,
                        // Çift-pop dedup anahtarı — backend zaten gönderiyordu,
                        // iOS okumuyordu (aynı kapanış iki kez patlıyordu).
                        positionId: payload["positionId"] as? String
                    )
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: payloadOut
                    )
                    // M1-D I-c: SK_1 karnesi (`trade` = ClosedTradeDTO) — ek alan, eski yol değişmedi.
                    if (payload["rulesVersion"] as? String) == "SK_1",
                       let trade = payload["trade"],
                       let veri = try? JSONSerialization.data(withJSONObject: trade) {
                        skPositionClosedUpdates.send(veri)
                    }
                }

            case "notificationReceived":
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let payload = json["payload"] as? [String: Any] {
                    let title = payload["title"] as? String ?? AppLocale.t("notif.fallback.title")
                    let message = payload["message"] as? String ?? payload["body"] as? String ?? ""
                    notificationReceived.send((title: title, message: message))
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": title, "message": message, "icon": "bell.fill", "color": Color.tierPremiumHex]
                    )
                }

            default:
                break
            }
        }
    }

    private func handleData(_ data: Data) {
        // Şimdilik binary beklemiyoruz
    }

    // MARK: Ping

    private func startPing() {
        kuyrukOnKosulu()
        stopPing()
        guard config.pingInterval > 0 else { return }
        pingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(
                    nanoseconds: UInt64(
                        self.config.pingInterval * 1_000_000_000
                    )
                )
                await self.sendPing()
            }
        }
    }

    private func stopPing() {
        kuyrukOnKosulu()
        pingTask?.cancel()
        pingTask = nil
    }

    private func sendPing() async {
        await withCheckedContinuation { cont in
            // 🔴 20.47 — ÇİFT RESUME UYGULAMAYI ÖLDÜRÜYORDU (kayıtlı, 8 çökme;
            // 2'si RELEASE). `URLSessionWebSocketTask.sendPing`in tamamlayıcısı
            // BİRDEN FAZLA kez çağrılabiliyor (iptal × pong yarışı) ve
            // `CheckedContinuation` ikinci resume'da fatal atar — Release'de de.
            // Sarmalayıcı ikinciyi sessizce yutar; ping'in İŞİ değişmez.
            let tek = TekAtisDevami<Void, Never>(cont)
            workQueue.async { [weak self] in
                guard let self, let t = self.task else {
                    tek.bitir()
                    return
                }
                t.sendPing { [weak self] error in
                    if let error { self?.handleFailure(error, from: t) }
                    tek.bitir()
                }
            }
        }
    }

    // MARK: Reconnect

    private func scheduleReconnect() {
        kuyrukOnKosulu()
        guard config.autoReconnect, !isUserInitiatedClose else { return }

        // İnternet yoksa reconnect deneme
        guard NetworkMonitor.shared.isConnected else {
            return
        }

        if let max = config.maxReconnectAttempts, reconnectAttempt >= max {
            statePublisher.send(.failed("Max reconnect attemps reached"))
            return
        }

        reconnectTask?.cancel()
        let delay = nextBackoff()
        reconnectTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            // Reconnect öncesi tekrar internet kontrolü
            guard NetworkMonitor.shared.isConnected else {
                return
            }
            // 20.31 — cooperative pool'dan alan yazımı YOK: workQueue'ya hop.
            self.workQueue.async { [weak self] in self?.connectInternal() }
        }
    }

    private func nextBackoff() -> TimeInterval {
        kuyrukOnKosulu()
        reconnectAttempt += 1
        // A1 (E2E 09-28): tek formül `WSGeriCekilme` (saf, nöbetle koşulur).
        return WSGeriCekilme.gecikme(deneme: reconnectAttempt, tavan: config.maxReconnectDelay)
    }

    // MARK: Foreground (A1)

    /// A1 (DENETIM-M1D-E2E-2026-09-28): uygulama ön plana gelince bekleyen geri
    /// çekilmeyi beklemeden HEMEN dener ve sayacı sıfırlar. Kullanıcı kapattıysa
    /// (`disconnect()` — çıkış) ya da soket zaten varsa dokunmaz.
    private func onPlanaGeldi() {
        kuyrukOnKosulu()
        // X67 — ön plana dönüş devralmadır: oyuncu öbür cihazı bırakıp buna döndü, son açan kazanır.
        // Yalnız DEVİR kapanışını açar; çıkışın (`disconnect`) `isUserInitiatedClose`ına dokunmaz.
        if oturumDevredildi {
            oturumDevredildi = false
            isUserInitiatedClose = false
        }
        guard config.autoReconnect, !isUserInitiatedClose, task == nil, !isConnecting else { return }
        reconnectTask?.cancel()
        reconnectTask = nil
        reconnectAttempt = 0
        connectInternal()
    }

    // MARK: Failure

    /// 20.31 — beş çağıran üç ayrı bağlamdan gelir (cooperative pool · URLSession
    /// kuyruğu · workQueue); alan yazımları YALNIZ workQueue'da: hop + kilitli gövde.
    /// `from:` = hatayı üreten soket. Artık sahibi olmadığımız bir sokete aitse
    /// (aynı kapanışın ikinci kanalı / değiştirilmiş bayat soket) temizlik ZATEN
    /// yapıldı → sessizce çık (ikinci `scheduleReconnect` = ikinci backoff artışı).
    private func handleFailure(_ error: Error, from failed: URLSessionWebSocketTask? = nil) {
        workQueue.async { [weak self] in
            self?.handleFailureLocked(error, from: failed)
        }
    }

    private func handleFailureLocked(_ error: Error, from failed: URLSessionWebSocketTask?) {
        kuyrukOnKosulu()
        if let failed, failed !== task { return }
        // İnternet yoksa hata loglamayı minimize et
        if !NetworkMonitor.shared.isConnected {
            statePublisher.send(.disconnected)
            // X67 — hatalı soket İPTAL edilmeden bırakılmaz: canlı kalırsa sunucuda yenisiyle çakışır («replaced»).
            task?.cancel(with: .goingAway, reason: nil)
            task = nil
            stopPing()
            receiveTask?.cancel()
            // Reconnect denemesi yapma - network observer halledecek
            return
        }

        errors.send(error)
        statePublisher.send(.failed(error.localizedDescription))
        task?.cancel(with: .goingAway, reason: nil)   // X67 — yetim soket yok
        task = nil
        stopPing()
        receiveTask?.cancel()
        scheduleReconnect()
    }

    // MARK: - Network Observer

    private func startNetworkObserver() {
        networkCancellable?.cancel()
        networkCancellable = NetworkMonitor.shared.$isConnected
            .dropFirst()
            .removeDuplicates()
            .receive(on: workQueue)
            .sink { [weak self] isConnected in
                guard let self else { return }
                if isConnected {
                    // İnternet geri geldi - reconnect dene
                    if self.wasConnectedBeforeNetworkLoss && self.task == nil {
                        self.reconnectAttempt = 0
                        self.connectInternal()
                    }
                } else {
                    // İnternet kesildi - bağlantıyı kapat ve reconnect denemelerini iptal et
                    self.wasConnectedBeforeNetworkLoss = (self.task != nil)
                    self.reconnectTask?.cancel()
                    self.reconnectTask = nil
                    // Mevcut task'ı temizle ama user-initiated değil
                    if self.task != nil {
                        self.stopPing()
                        self.receiveTask?.cancel()
                        self.task?.cancel(
                            with: .goingAway,
                            reason: "network-lost".data(using: .utf8)
                        )
                        self.task = nil
                        self.statePublisher.send(.disconnected)
                    }
                }
            }
    }

    private func stopNetworkObserver() {
        networkCancellable?.cancel()
        networkCancellable = nil
    }
}

// MARK: - URLSessionWebSocketDelegate

extension RealTimeService: URLSessionWebSocketDelegate {
    public func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol `protocol`: String?
    ) {
        // 20.31 — delegate kuyruğundan alan erişimi YOK: workQueue'ya hop; değiştirilmiş
        // (bayat) soketin geç gelen open'ı kimlik kapısında düşer.
        // reconnectAttempt sıfırlaması ilk "subscribed" ack'ine taşındı — TCP/TLS
        // handshake "alive" demek değil. Server yarım saniye sonra connection'ı
        // reset ediyorsa backoff sıfırlanmamalı, aksi halde 1s → reset → 1s
        // fırtınası başlıyor.
        workQueue.async { [weak self] in
            guard let self, webSocketTask === self.task else { return }
            self.statePublisher.send(.connected)
            self.subscribeDesired()
        }
    }

    public func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        let r = reason.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        // 20.31 (TSan 2026-09-05): bu gövde delegate kuyruğunda `task = nil` yazarken
        // workQueue'daki `sendPing` aynı alanı okuyordu (31 kapanışın 1'inde yakalandı;
        // sınıf: kilitsiz çift release = EXC_BAD_ACCESS). Hop + kimlik kapısı: `task`
        // zaten nil'lenmişse (handleFailureLocked / closeInternal temizledi) ya da bu,
        // değiştirilmiş ESKİ soketin geç kapanışıysa → çık. Bayraklar bir sonraki
        // connect()/connectInternal'da zaten sıfırlanıyor.
        workQueue.async { [weak self] in
            guard let self, webSocketTask === self.task else { return }
            self.task = nil
            self.stopPing()
            self.receiveTask?.cancel()
            if self.isUserInitiatedClose {
                self.statePublisher.send(.disconnected)
            } else if self.isSessionReplaced {
                // Server bizi intentionally replace etti — reconnect istemiyoruz.
                // Flag'i sıfırla ki bir sonraki manual connect() normal çalışsın.
                self.isSessionReplaced = false
                self.isUserInitiatedClose = false
                self.statePublisher.send(.disconnected)
            } else {
                self.statePublisher.send(.failed("closed: \(closeCode.rawValue) \(r)"))
                self.scheduleReconnect()
            }
        }
    }
}

// MARK: - Convenience Center

public final class RealTimeCenter {
    public static let shared = RealTimeCenter()
    public let service: RealTimeService

    private init() {
        var cfg = RealTimeService.Configuration()
        cfg.pingInterval = 30
        cfg.autoReconnect = true
        // A1 (E2E 09-28): eski `maxReconnectAttempts = 5` ~31 s'lik kesintide WS'i
        // kalıcı öldürüyordu. Sınır yok (sonsuz), tavan 30 s — `WSGeriCekilme`.
        cfg.maxReconnectDelay = WSGeriCekilme.tavan
        cfg.maxReconnectAttempts = WSGeriCekilme.azamiDeneme
        self.service = RealTimeService(
            config: cfg,
            tokenProvider: {
                try await FirebaseAuthService.shared.getIdTokenAsync(
                    forceRefresh: false
                )
            }
        )
        // M2 `sk:wallet` dürtüsü → bakiye REST'ten (tek abone, uygulama ömrü).
        SKCuzdanDurtusu.bagla(service.skWalletNudges)
    }

    /// X67 — `devral: true` yalnız açık giriş niyetinde (AuthViewModel); ekranlar düz `connect()`.
    public func connect(devral: Bool = false) { service.connect(devral: devral) }
    public func disconnect() { service.disconnect() }
    /// M3 (I4-A): SK konusu ve karesi — ekran servisleri buradan okur.
    public func subscribeSk() { service.subscribeSk() }
    public func unsubscribeSk() { service.unsubscribeSk() }
    /// M4 · I5-d: maç odası — görünürken abone, kaybolurken çık.
    public func subscribeSkOda(_ matchId: String) { service.subscribeSkOda(matchId) }
    public func unsubscribeSkOda(_ matchId: String) { service.unsubscribeSkOda(matchId) }
    public var skUpdates: PassthroughSubject<SKYayinKaresi, Never> { service.skUpdates }
    public var marketPriceUpdates: PassthroughSubject<[String: Double], Never> { service.marketPriceUpdates }
    public func lfaOutboxSayaclariniAlVeSifirla(_ completion: @escaping (Int, Int) -> Void) { service.lfaOutboxSayaclariniAlVeSifirla(completion) }
    /// 20.40 — düşen vuruş yayını (yalnız kayıp varken).
    public var lfaOutboxDrops: PassthroughSubject<Int, Never> { service.lfaOutboxDrops }
    public func reconnect() { service.reconnect() }

    public func subscribePresence() { service.subscribePresence() }
    public func subscribePnl(positionIds: [String], sahip: String? = nil) {
        service.subscribePnl(positionIds: positionIds, sahip: sahip)
    }
    public func subscribeEquity() { service.subscribeEquity() }
    public func sendLFAAction(_ action: LFAAction) { service.sendLFAAction(action) }

    // SOHBET forward'ları — emsal `subscribeLiveEvents` / `liveEventLeaderboardUpdates`.
    public func chatSubscribe(channels: [String], dmPeers: [String]? = nil) {
        service.chatSubscribe(channels: channels, dmPeers: dmPeers)
    }
    public func chatUnsubscribe(channels: [String], dmPeers: [String]? = nil) {
        service.chatUnsubscribe(channels: channels, dmPeers: dmPeers)
    }
    public func chatSend(channel: String, body: String, roomId: String? = nil, peerId: String? = nil) {
        service.chatSend(channel: channel, body: body, roomId: roomId, peerId: peerId)
    }
    public func chatRequestHistory(channel: String, limit: Int = 50, roomId: String? = nil, peerId: String? = nil) {
        service.chatRequestHistory(channel: channel, limit: limit, roomId: roomId, peerId: peerId)
    }
    public var chatMessages: PassthroughSubject<ChatMessage, Never> { service.chatMessages }
    public var clashChanges: PassthroughSubject<ClashChange, Never> { service.clashChanges }
    public var signalUpdates: PassthroughSubject<SignalUpdate, Never> { service.signalUpdates }
    public var chatHistory: PassthroughSubject<(String, [ChatMessage]), Never> { service.chatHistory }
    public var chatSendResults: PassthroughSubject<ChatSendResult, Never> { service.chatSendResults }

    // FAZ-4 — canlı event leaderboard fanout forward'ları.
    public func subscribeLiveEvents() { service.subscribeLiveEvents() }
    var liveEventLeaderboardUpdates: PassthroughSubject<(code: String, entries: [EventLeaderboardEntryDTO]), Never> {
        service.liveEventLeaderboardUpdates
    }
}

// MARK: - FirebaseAuthService helper

extension FirebaseAuthService {
    func getIdTokenAsync(forceRefresh: Bool = false) async throws -> String {
        try await withCheckedThrowingContinuation { cont in
            // 20.47 — aynı şekil: dış bir SDK'nın tamamlayıcısından resume.
            // Sözleşme "bir kez" der ama GARANTİ ETMEZ; ikinci resume fataldir.
            let tek = TekAtisDevami<String, Error>(cont)
            guard let user = Auth.auth().currentUser else {
                tek.firlat(URLError(.userAuthenticationRequired))
                return
            }
            user.getIDTokenForcingRefresh(forceRefresh) { token, error in
                if let token {
                    tek.dondur(token)
                } else {
                    tek.firlat(error ?? URLError(.cannotLoadFromNetwork))
                }
            }
        }
    }
}
