//
//  SideFormatter.swift
//  CryptoHighway
//
//  Plan §60 (2026-04-27) — User feedback:
//    "ios tarafi da sacma sapan bazen long yaziyor bazen reinforce yaziyor".
//
//  Backend (DB enum DeploymentSide) ATTACK/REINFORCE döndürür; Plan §57 PASS 1
//  sanitize layer LONG/SHORT'a çevirir AMA backend deploy edilmedi → iOS
//  bazı response'larda LONG, bazılarında ATTACK alır. UI tutarsız.
//
//  Çözüm: TÜM display point'leri `formatSide(_:)` çağırır → backend ne dönerse
//  iOS daima "Long" / "Short" gösterir. Apple-safe trading terminology
//  unified, kullanıcı için tek tutarlı UI.
//

import Foundation

/// Backend side string'i (ATTACK / REINFORCE / LONG / SHORT / case variant)
/// → display-ready "Long" / "Short". Bilinmeyen değer raw döner (defensive).
func formatSide(_ raw: String) -> String {
    switch raw.uppercased() {
    case "LONG", "ATTACK":
        return "Long"
    case "SHORT", "REINFORCE":
        return "Short"
    default:
        return raw
    }
}

/// Side string'inin LONG semantic taşıyıp taşımadığı. Tüm color/comparison
/// logic'leri bu helper'ı kullanır → backward-compat backend response'ları.
func isLongSide(_ raw: String) -> Bool {
    switch raw.uppercased() {
    case "LONG", "ATTACK":
        return true
    default:
        return false
    }
}

/// Side string'inin SHORT semantic taşıyıp taşımadığı.
func isShortSide(_ raw: String) -> Bool {
    switch raw.uppercased() {
    case "SHORT", "REINFORCE":
        return true
    default:
        return false
    }
}
