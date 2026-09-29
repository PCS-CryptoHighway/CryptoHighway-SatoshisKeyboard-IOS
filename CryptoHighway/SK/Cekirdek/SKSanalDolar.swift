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
//  Foundation + kanonik kısaltma geçidi `formatToShortNumber`
//  (`Extensions&Enums/SymbolFormatting.swift`, yalnız Foundation) dışında
//  bağımlılık yok; `tools/sk-cekirdek` harness'ı ikisini birlikte derler.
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

    /// Kısa büyüklük — `$1.2M` · `$850K` · `$12.3K` · `$0` (prototip `fmtCompact`; akış paneli).
    /// Kanonik geçit `formatToShortNumber` üzerinden: SAYI POLİTİKASI §7b.5 —
    /// yuvarlama oyuncunun lehine olamaz, yön `floor` ($1.25M → "$1.2M", "$1.3M"
    /// DEĞİL). Yerel `%.Nf` + sonek kopyası HALF-UP'tır ve yasaktır (Server
    /// nöbeti `tests/faz3/half-up-rounding-ban.test.ts`). $1000 altı prototip
    /// gibi ondalıksız: tam sayıya `floor`. İşaret geçide işaretli gider
    /// (negatif −∞'a yuvarlanır: kayıp küçük görünmez), "$" işaretten sonra.
    public static func kisa(_ usd: Double) -> String {
        guard usd.isFinite else { return "—" }
        let govde = formatToShortNumber(abs(usd) < 1_000 ? usd.rounded(.down) : usd)
        return govde.hasPrefix("-") ? "-$" + govde.dropFirst() : "$" + govde
    }

    /// Yüzde: `+0.30%` · `-1.20%` (prototip `pnlPct.toFixed(2)`).
    public static func yuzde(_ pct: Double) -> String {
        guard pct.isFinite else { return "—" }
        return (pct >= 0 ? "+" : "-") + String(format: "%.2f", abs(pct)) + "%"
    }
}

extension SKSanalDolar {
    /// Prototip `priceDigits`: ≥ 1000 → 2 · ≥ 1 → 3 · ≥ 0,01 → 5 · altı 8.
    public static func fiyatBasamagi(_ fiyat: Double) -> Int {
        let p = abs(fiyat)
        if p >= 1000 { return 2 }
        if p >= 1 { return 3 }
        if p >= 0.01 { return 5 }
        return 8
    }

    /// Fiyat: `$81,108.11` · `$101.190` · `$0.23257` (prototip `fmtPrice`; JUP gibi
    /// ucuz piyasada iki ondalık sıfır gösterirdi). Sonlu değilse `—`.
    public static func fiyat(_ fiyat: Double) -> String {
        guard fiyat.isFinite else { return "—" }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        // E2E 09-28 C8: `en_US_POSIX` gruplamayı KAPALI doğurur ("$84409.83");
        // `metin` gibi açıkça açılır — kart ↔ kotasyon aynı biçim.
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        let b = fiyatBasamagi(fiyat)
        f.minimumFractionDigits = b
        f.maximumFractionDigits = b
        f.roundingMode = .halfUp
        guard let s = f.string(from: NSNumber(value: abs(fiyat))) else { return "—" }
        return (fiyat < 0 ? "-" : "") + "$" + s
    }
}
