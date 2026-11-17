//
//  PulseCollectStrip.swift
//  CryptoHighway
//
//  SİNYAL AĞI adım 6 (2026-08-08) — ULAŞILABİLİRLİK FIX'İ.
//
//  Yapısal sorun: toplama sistemlerinin kartları (DailyReturn, Quest,
//  DailyChallenge) yalnız ActivityView'da yaşıyor ve Activity bir tab DEĞİL
//  (LFA çift-tık + side-menu destination). Claimable'a ulaşmak 3 adımdı.
//  MLBB lobisinin kuralı: her girişin kapısı İLK ekranda durur. Bu şerit,
//  varsayılan iniş ekranı Terminal'e o kapıyı koyar:
//
//      ◆  3 HAZIR — GÜNLÜK DÖNÜŞ, GÜNLÜK GÖREVLER 2x              ›
//
//  Kurallar:
//   • pulse.total == 0 → Color.clear.frame(height: 0): SIFIR iz
//     (QuestStripView dark-launch deseni). "0 HAZIR" asla basılmaz —
//     ZeroLaw ve anti-enflasyon aynı kapıya çıkar.
//   • Tık → topPriorityKey.route(router): rota defterin kendisinden —
//     yeni navigasyon mantığı YOK.
//   • Renk türü taşır: altın=ganimet (claim), kırmızı=haber (notice).
//   • YALNIZ NewTerminalView'a monte edilir. LFAPlayView'a BİLEREK konmaz
//     (tam-ekran tap-catcher üstünde tıklanabilir şerit = kaza riski;
//     LFA'yı tab rozeti + header kök noktası zaten kapsıyor). ActivityView'a
//     da konmaz (kartlar zaten ekranda = çifte sayım).
//   • Statik; tek-atış varış PulseMark'ın kendi 0.25s'i. repeatForever YOK.
//

import SwiftUI

struct PulseCollectStrip: View {
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var pulse = PulseLedger.shared

    var body: some View {
        if pulse.total > 0, let kind = pulse.rootKind {
            Button {
                hapticFeedback()
                pulse.topPriorityKey?.route(router)
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    PulseMark(count: 1, kind: kind)
                    // Büyük harfli rolde çarpan küçük x (KARAR 62 b / c, Onay 293
                    // kalem 2): tek yol `RDLCarpanliMetin` — «98 HAZIR — BİLDİRİMLER 98x».
                    RDLCarpanliMetin(stripLabel)
                        .rdlYazi(.bolum)
                        .foregroundStyle(accent(for: kind))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(accent(for: kind).opacity(0.6))
                }
                .padding(.horizontal, normalizeWidth(12))
                .frame(height: normalizeHeight(28))
                .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityLabel(
                AppLocale.plural("pulse.strip.a11y", pulse.total)
            )
        } else {
            Color.clear.frame(height: 0)
        }
    }

    private func accent(for kind: PulseMark.Kind) -> Color {
        kind == .claim ? Color.brandGold : Color.brandRed
    }

    /// "3 HAZIR — GÜNLÜK DÖNÜŞ, GÜNLÜK GÖREVLER 2x". Kaynak adları
    /// Localizable'dan; sayı yalnız 1'den büyükse basılır (tek şeyin "1x"i
    /// gürültüdür). Sıra = defter önceliği (kazanılmış-ve-günlük önce).
    private var stripLabel: String {
        let lit = PulseKey.allCases
            .filter { pulse.count($0) > 0 }
            .sorted { $0.priority < $1.priority }
        let parts = lit.map { key -> String in
            let name = AppLocale.t(sourceKey(for: key))
            let n = pulse.count(key)
            return n > 1 ? "\(name) \(n)x" : name
        }
        let ready = String(format: AppLocale.t("pulse.strip.ready"), pulse.total)
        return "\(ready) — \(parts.joined(separator: ", "))"
    }

    private func sourceKey(for key: PulseKey) -> String {
        switch key {
        case .openOrders: return "pulse.source.openOrders"
        case .dailyReturn: return "pulse.source.dailyReturn"
        case .questBoard: return "pulse.source.questBoard"
        case .dailyChallenge: return "pulse.source.dailyChallenge"
        case .seasonTiers: return "pulse.source.seasonTiers"
        case .liveEventJoin: return "pulse.source.liveEventJoin"
        case .reforgeTrial: return "pulse.source.reforgeTrial"
        case .unreadNotices: return "pulse.source.unreadNotices"
        }
    }
}
