//
//  SKSanalDolar.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · sanal dolar biçimi (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oyuncunun gördüğü her para sayısının TEK biçimleyicisi: `$81,100.00`.
//  Prototip `fmtPrice` (`toLocaleString('en-US', {min/maxFractionDigits: 2})`)
//  + PnL biçimi (`${pnl >= 0 ? '+' : '-'}$${Math.abs(pnl).toFixed(2)}`).
//
//  ═══ P1X ADI ASLA (h.34 · kaynak izi BK6RHSEH'nin SK yarısı) ══════════════
//  100 P1X = 1 $ ve P1X adı oyuncuya GÖRÜNMEZ. Bu dosya P1X sözcüğünü hiçbir
//  çıktıya koymaz; sunucu $ gönderir (`marginUsd`, `pnlNetUsd`), dönüşüm
//  istemcide yoktur (not §4.6: istemcide para matematiği yok).
//
//  ═══ SAF ═════════════════════════════════════════════════════════════════
//  Foundation dışında bağımlılık yok; `tools/sk-cekirdek` harness'ı derler.
//  Yuvarlama `halfUp` = JS `halfExpand` (yarım sıfırdan uzağa), `en_US_POSIX`
//  (fiyat bir sayıdır, cümle değil — dil değişse de biçim değişmez).
//

import Foundation

public enum SKSanalDolar {
    private static let bicim: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.roundingMode = .halfUp
        return f
    }()

    /// `$81,100.00` · negatif `-$0.75` · sonlu değilse `—`.
    public static func metin(_ usd: Double) -> String {
        guard usd.isFinite, let s = bicim.string(from: NSNumber(value: abs(usd))) else { return "—" }
        return (usd < 0 && s != "0.00" ? "-" : "") + "$" + s
    }

    /// İşaretli PnL: `+$0.75` · `-$0.75` · sıfır `+$0.00` (prototip `pnl >= 0`).
    public static func isaretli(_ usd: Double) -> String {
        guard usd.isFinite, let s = bicim.string(from: NSNumber(value: abs(usd))) else { return "—" }
        return (usd >= 0 ? "+" : "-") + "$" + s
    }

    /// Yüzde: `+0.30%` · `-1.20%` (prototip `pnlPct.toFixed(2)`).
    public static func yuzde(_ pct: Double) -> String {
        guard pct.isFinite else { return "—" }
        return (pct >= 0 ? "+" : "-") + String(format: "%.2f", abs(pct)) + "%"
    }
}
