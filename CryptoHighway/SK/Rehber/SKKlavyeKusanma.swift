//
//  SKKlavyeKusanma.swift
//  CryptoHighway · Satoshi's Keyboard · klavye kuşanma — saf kural (Blok 269 · T5)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Deneme sinemasının "Equip it"i: `POST /sk/keyboard/equip` `{keyboardId}`
//  (Server `sk-klavye/kusanma.route.ts`, S2-b'). Kuşanmayı SUNUCU yapar;
//  burada yerel kuşanma YOK. Slot bayrağı `SK_TERMINAL_KLAVYE_ENABLED`
//  kapalıysa Server 404 der → düğmenin yerine satır, ikinci istek yok
//  (web `TrialUnlockCinematic.close` + `serverRefusal` eşi; not §4 Equip satırı).
//
//  ═══ NEDEN SAF ═════════════════════════════════════════════════════════════
//  Taşıyıcı dışarıdan verilir: uygulamada `SKKlavyeKusanmaAgi` (SKM3Istemci),
//  nöbette (`sk_deneme_toreni_guard` C2 · C3) istek SAYAN bir kapanış.
//

import Foundation

/// Server zod şeması `body: { keyboardId }` ile birebir.
struct SKKusanmaGovdesi: Encodable, Equatable {
    let keyboardId: String
}

/// Taşıyıcının cevabı (ağ ucu `APIError`dan çevirir).
enum SKKusanmaCevabi: Equatable {
    case tamam
    /// HTTP durumu · sunucu kodu · sunucunun oyuncuya satırı (yoksa nil).
    case ret(durum: Int, kod: String?, satir: String?)
    case ulasilamadi
}

enum SKKusanmaSonucu: Equatable {
    case kusandi
    /// 404: slot bayrağı kapalı (satırsız) ya da klavye yok (sunucunun satırı).
    case kapali(satir: String?)
    /// 400 · 409 (TRIAL_ENDED · LEGEND_LOST · EQUIP_BUSY …): sunucunun satırı.
    case reddedildi(satir: String?)
    case ulasilamadi
}

/// Sinemadaki Equip'in hâli.
enum SKKusanmaHali: Equatable {
    case hazir
    case gidiyor
    case sonuc(SKKusanmaSonucu)
}

/// Düğmenin yerine yazılan satır.
enum SKKusanmaSatiri: Equatable {
    case sunucu(String)
    /// Satırsız 404 — terminal kapalı (`sk.deneme.kusan.kapali`).
    case kapali
    case ulasilamadi
}

enum SKKlavyeKusanma {
    static let yol = "/sk/keyboard/equip"

    typealias Gonderici = (_ yol: String, _ govde: SKKusanmaGovdesi) async -> SKKusanmaCevabi

    /// Bir basış = bir istek. Sonuç yalnız sunucunun cevabıdır.
    static func kus(id: String, gonder: Gonderici) async -> SKKusanmaSonucu {
        switch await gonder(yol, SKKusanmaGovdesi(keyboardId: id)) {
        case .tamam: return .kusandi
        case .ret(let durum, _, let satir) where durum == 404: return .kapali(satir: satir)
        case .ret(_, _, let satir): return .reddedildi(satir: satir)
        case .ulasilamadi: return .ulasilamadi
        }
    }

    /// Yalnız hazırken basılır: istek giderken ya da cevaptan sonra ikinci istek yok.
    static func basilabilir(_ h: SKKusanmaHali) -> Bool { h == .hazir }

    /// Düğme cevaptan önce çizilir; cevap geldiyse yerinde satır (ya da kapanış).
    static func dugmeVar(_ h: SKKusanmaHali) -> Bool { h == .hazir || h == .gidiyor }

    static func satir(_ h: SKKusanmaHali) -> SKKusanmaSatiri? {
        guard case .sonuc(let s) = h else { return nil }
        switch s {
        case .kusandi: return nil
        case .kapali(let x): return x.map { .sunucu($0) } ?? .kapali
        case .reddedildi(let x): return x.map { .sunucu($0) } ?? .ulasilamadi
        case .ulasilamadi: return .ulasilamadi
        }
    }
}
