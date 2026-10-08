//
//  SKIslemGecmisi.swift
//  CryptoHighway · Satoshi's Keyboard · SIGNED TRADE RECORD (M1-D I-c)
//
//  ═══ NE (M0 `after-slice1.png` · mimari notu §2 · prototip `TradeHistory.tsx`) ═
//  "SIGNED TRADE RECORD" · ⓘ terminal.history · "This month you paid $X in
//  costs." ⓘ terminal.costs · sütun başlığı TRADE · ENTRY → EXIT · COSTS |
//  PNL · SIGNATURE · 12 satır `SKIslemSatirKarti` (iki satır, beş sütun
//  korunur) · boş: "Closed trades appear here, each signed with its price and
//  timestamp."
//
//  ═══ VERIFY (§3.6 · §9 D3) ════════════════════════════════════════════════
//  İmza kısa kodu (10 kr.) + "Verify": yerel Ed25519 doğrulaması
//  (`SKIslemDogrulama`), sonuç tek satır "Valid ✓" / "Invalid"; imzasız kayıt
//  "unsigned" der ve Verify çizilmez (K4). Ses: prototip `tick` / `hiss`.
//
//  ═══ SAYILAR SUNUCUDAN ════════════════════════════════════════════════════
//  Ay maliyeti `GET /trades` `monthCostsUsd` (UTC ay); istemci toplamaz.
//  Sunucu yoksa satır yok, tek satır neden (uydurma $0 yok).
//

import SwiftUI

struct SKIslemGecmisi: View {
    var servis = SKTerminalServisi.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kayit.baslik", value: "SIGNED TRADE RECORD"))
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "terminal.history")
                    .frame(height: RDLOlcu.bilgiCapi)
            }
            if let ay = servis.ayMaliyetiUsd {
                HStack(spacing: normalize(6)) {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.ayMaliyeti", SKSanalDolar.metin(ay, dil: AppLocale.paraDili)), renk: .rdlMetin)
                        .monospacedDigit()
                    SKBilgiDugmesi(kimlik: "terminal.costs")
                        .frame(height: RDLOlcu.bilgiCapi)
                }
            }
            if servis.acik == true {
                if servis.islemler.isEmpty {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.bos",
                                                     value: "Closed trades appear here, each signed with its price and timestamp."))
                } else {
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kayit.sutunlar",
                                                      value: "TRADE · ENTRY → EXIT · COSTS · PNL · SIGNATURE"))
                    VStack(spacing: 0) {
                        ForEach(servis.islemler.prefix(12)) { t in
                            SKIslemSatirKarti(kayit: t)
                            Divider().overlay(Color.rdlCizgi)
                        }
                    }
                }
            } else if let n = servis.neden {
                SKYuzeyDurumu(metin: AppLocale.t(n.metinAnahtari))
            } else {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.bekliyor", value: "Loading the record…"))
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

// MARK: - Satır kartı (iki satır, beş sütun)

struct SKIslemSatirKarti: View {
    let kayit: SKKapaliIslemDTO
    var servis = SKTerminalServisi.ortak

    private var long: Bool { kayit.side == "long" }

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            // (1) TARAF PİYASA k.x + FUN|RANKED rozeti | PNL, %
            HStack(spacing: normalize(6)) {
                Text(verbatim: AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short"))
                    .rdlYazi(.satirMetni).bold()
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                    .skTekSatir()
                Text(verbatim: "\(kayit.marketId) \(SKKlavyeMerdiveni.kaldiracYazisi(kayit.leverage, dil: AppLocale.paraDili))")
                    .rdlYazi(.satirMetni).bold()
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Text(verbatim: SKModRozeti.ad(kayit.mode, varsayilan: .fun))
                    .rdlYazi(.rozet)
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlTusIcBoslugu(.rozet, 6)
                    .frame(height: RDLOlcu.rozetYuksekligi)
                    .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlCizgi, lineWidth: 1))
                    .skTekSatir()
                Spacer(minLength: normalize(8))
                Text(verbatim: SKSanalDolar.pnl(kayit.pnlNetUsd, dil: AppLocale.paraDili) + " " + SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd), dil: AppLocale.paraDili))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(skParaYonRengi(kayit.pnlNetUsd))
                    .skTekSatir()
            }
            // (2) entry → exit · costs · neden
            Text(verbatim: "\(SKSanalDolar.fiyat(kayit.entryPrice, dil: AppLocale.paraDili)) → \(SKSanalDolar.fiyat(kayit.exitPrice, dil: AppLocale.paraDili)) · "
                 + AppLocale.t("sk.terminal.kayit.maliyet", SKSanalDolar.metin(kayit.costs.total, dil: AppLocale.paraDili))
                 + " · " + SKIslemSebebi.metin(kayit.reason))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(kayit.reason == "liquidation" ? Color.rdlZarar : Color.rdlSoluk)
                .skTekSatir()
            // (3) imza 10 kr. + Verify (sağa yaslı)
            HStack(spacing: normalize(6)) {
                Spacer(minLength: 0)
                if let kod = SKIslemDogrulama.kisaKod(kayit) {
                    Text(verbatim: kod)
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    dogrulaDugmesi
                } else {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.imzasiz", value: "unsigned"))
                }
            }
        }
        .padding(.vertical, normalize(6))
        .accessibilityElement(children: .contain)
    }

    private var dogrulaDugmesi: some View {
        let sonuc = servis.dogrulamalar[kayit.id]
        let metin: String
        let renk: Color
        let simge: String?
        switch sonuc {
        case nil:
            metin = AppLocale.t("sk.terminal.kayit.dogrula", value: "Verify"); renk = .rdlVurgu; simge = nil
        case .gecerli?:
            metin = AppLocale.t("sk.terminal.kayit.gecerli", value: "Valid"); renk = .rdlVeri; simge = "checkmark"
        case .gecersiz?:
            metin = AppLocale.t("sk.terminal.kayit.gecersiz", value: "Invalid"); renk = .rdlZarar; simge = "xmark"
        }
        return Button {
            hapticFeedback(style: .light)
            servis.dogrula(kayit)
        } label: {
            HStack(spacing: normalize(4)) {
                Text(verbatim: metin)
                    .rdlYazi(.rozet)
                    .skTekSatir()
                if let simge {
                    Image(systemName: simge)
                        .font(.caption2.weight(.bold))
                }
            }
                .foregroundStyle(renk)
                .rdlTusIcBoslugu(.rozet, 8)
                .frame(minHeight: 44)
                .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(renk.opacity(0.6), lineWidth: 1)
                    .frame(height: RDLOlcu.rozetYuksekligi + normalize(8)))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AppLocale.t("sk.terminal.kayit.dogrula.a11y", value: "Verify this trade's signature"))
    }
}
