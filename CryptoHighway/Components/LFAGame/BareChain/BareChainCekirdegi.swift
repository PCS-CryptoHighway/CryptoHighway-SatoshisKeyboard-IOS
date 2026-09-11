//
//  BareChainCekirdegi.swift
//  CryptoHighway
//
//  BARE CHAIN (ÇIPLAK ZİNCİR) — saf çekirdek (2026-09-11)
//
//  ⚠ SAF: yalnız Foundation. SwiftUI yok, ağ yok, AppLocale yok. Bu dosya
//    hiçbir görünüme MONTE DEĞİLDİR (bağlama turu — sunucu defteri
//    `vow.bareChain` yazabildiği gün). Nöbet (`tools/numbers/ciplak_zincir_guard.py`
//    Y6) bu dosyayı `tools/ciplak-zincir/ciplak_zincir_cekirdek_sinav.swift`
//    ile birlikte `xcrun swiftc` ile DERLER ve ÇALIŞTIRIR.
//
//  TEK KAYNAK SUNUCU: kural `src/content/ciplak-zincir/ciplak-zincir.yuzey.ts`
//  (`satirDurumu` · `durumMetni` · `sicilMetni` · `erisilebilirlikEtiketi` ·
//  `hareketKarari`). Yeminin TUTULUP TUTULMADIĞI (`yeminTutulduMu`) SUNUCU
//  otoritesidir ve buraya KOPYALANMAZ — iOS yalnız satırın hangi hâlde
//  çizileceğini bilir. Aynı gerçeğin iki kopyası bu depoda üç kez ödendi.
//
//  ÜÇ HÂL (sırt ÖNCE, çanta SONRA):
//    TASIYOR — sırtta bir şey var (equippedItems ya da badge pasifi): yemin
//              yürürlükte DEĞİL; satır bunu söyler ve sökmeyi gösterir.
//    CIPLAK  — sırt boş, çantada (availableItems) verecek bir şey var: yemin
//              yürürlükte. GÜN-0 ilk-10k oyuncusu tam bu hâldedir.
//    GIZLI   — ne sırtta ne çantada: satır ÇİZİLMEZ (bedava zorluk kanıtı
//              sahte zorluktur); Sicil yüzeyi `barechain.record.unopened` der.
//

import Foundation

enum BareChainSatirDurumu: String, Equatable {
    case gizli = "GIZLI"
    case tasiyor = "TASIYOR"
    case ciplak = "CIPLAK"
}

/// SIRT — `LFAViewModel.equippedItems.count` + `badgeSlot(forSlot: 1)?.selectedPassive`.
struct BareChainSirt: Equatable {
    let kusanilanSayisi: Int
    let rozetPasifi: String?
}

/// ÇANTA — `LFAViewModel.availableItems.count` (kuşanılabilir sahiplik).
struct BareChainCanta: Equatable {
    let kusanilabilirSahiplik: Int
}

enum BareChainCekirdegi {
    // ── Erişilebilirlik — HIG tabanı; altına inmez ─────────────────────────
    static let hedefMinPt: Double = 44
    static let erisimTrait: String = "isButton"

    // ── Hareket — RDLMotion yolu; sayı burada İCAT EDİLMEZ ─────────────────
    /// `RDLMotion.state` (140 ms, .easeInOut) — travel:false: yalnız opaklık.
    static let hareketToken: String = "state"
    static let hareketTravel: Bool = false
    /// `karne/perf-taban-2026-08-22/OLCUM.md` — LFA Play satırları OLCULEMEDI.
    static let kareButcesiOlculdu: Bool = false
    /// akici() 120 Hz ister (FrameRatePump) — parklıyken çağrılmaz.
    static let frameRatePump: Bool = false

    /// Sırtta bir şey var mı — sunucunun `yeminGosterilirMi` aynası.
    static func tasiyorMu(_ sirt: BareChainSirt) -> Bool {
        sirt.kusanilanSayisi > 0 || sirt.rozetPasifi != nil
    }

    /// Sırt ÖNCE, çanta SONRA. Negatif sayım savunmacı olarak 0 sayılır.
    static func satirDurumu(canta: BareChainCanta, sirt: BareChainSirt) -> BareChainSatirDurumu {
        if tasiyorMu(sirt) { return .tasiyor }
        if canta.kusanilabilirSahiplik > 0 { return .ciplak }
        return .gizli
    }

    /// Satır metninin dize anahtarı — GIZLI'de satır YOK (nil).
    static func satirAnahtari(_ durum: BareChainSatirDurumu) -> String? {
        switch durum {
        case .tasiyor: return "barechain.row.carrying"
        case .ciplak: return "barechain.row.bare"
        case .gizli: return nil
        }
    }

    /// Sicil satırı: çentik varsa TUTULDU (altın), yoksa duruma göre — üç hâl de konuşur.
    static func sicilAnahtari(centikVar: Bool, durum: BareChainSatirDurumu) -> (anahtar: String, altin: Bool) {
        if centikVar { return ("barechain.record.kept", true) }
        if durum == .gizli { return ("barechain.record.unopened", false) }
        return ("barechain.record.waiting", false)
    }

    /// VoiceOver etiketi — "AD. durum" tek öğe.
    static func erisilebilirlikEtiketi(ad: String, durumMetni: String) -> String {
        "\(ad). \(durumMetni)"
    }

    /// Ölçüm yoksa cihazda çalışan tek şey metnin DEĞİŞMESİDİR.
    static func hareketKarari() -> String {
        kareButcesiOlculdu ? "CROSSFADE" : "SNAP"
    }
}
