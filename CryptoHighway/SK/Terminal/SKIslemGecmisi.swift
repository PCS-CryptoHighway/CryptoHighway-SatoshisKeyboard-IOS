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
//  ═══ KESİLMEZ (#483, TF 2017 son tarama 13 · 2a4d4c9c EN AX1 402 pt) ════════
//  Başlık, sütun başlığı («TRADE · … · P…»), satırın PnL yüzdesi («−1.…») ve maliyet parçası («c…») tek satır
//  sözleşmesinde 0,76'ya küçülüp «…» ile kesiliyordu. Rol kuralı: kesme yok · küçültme yok · sığmazsa alt alta ·
//  kelime ortasından bölünme yok. Başlık ve sütun başlığı SARAR (`SKYuzeyEtiketi(sarar: true)`, sütun adları okuma
//  birimi); satırın ilk sırası `SKDefterIkiYan` (taraf · piyasa · rozet | PnL; sığmazsa PnL altta sağa dayalı); ikinci
//  sıra okuma birimleriyle (giriş → · çıkış · maliyet · sebep) sözcük arasından sarar; imza sırası `ViewThatFits`.
//

import SwiftUI

struct SKIslemGecmisi: View {
    var servis = SKTerminalServisi.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kayit.baslik", value: "SIGNED TRADE RECORD"), sarar: true)
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "terminal.history")
            }
            if let ay = servis.ayMaliyetiUsd {
                HStack(spacing: normalize(6)) {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.ayMaliyeti", SKSanalDolar.metin(ay, dil: AppLocale.paraDili)), renk: .rdlMetin)
                        .monospacedDigit()
                    SKBilgiDugmesi(kimlik: "terminal.costs")
                }
            }
            if servis.acik == true {
                if servis.islemler.isEmpty {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.bos",
                                                     value: "Closed trades appear here, each signed with its price and timestamp."))
                } else {
                    // #483: sütun adları okuma birimi (bölünmez boşluk); satır yalnız « · » aralarından sarar.
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kayit.sutunlar",
                                                      value: "TRADE · ENTRY → EXIT · COSTS · PNL · SIGNATURE")
                                       .components(separatedBy: " · ").map(SKOkumaBirimi.bir).joined(separator: " · "),
                                   sarar: true)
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
            // (1) TARAF PİYASA k.x + FUN|RANKED rozeti | PNL, % — #483: iki yan; sığmazsa PnL altta sağa dayalı.
            SKDefterIkiYan(sol: { sarar in
                Text(verbatim: AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short"))
                    .rdlYazi(.satirMetni).bold()
                    .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                    .skSatirSarar(dogalEn: !sarar)
                Text(verbatim: SKOkumaBirimi.bir("\(kayit.marketId) \(SKKlavyeMerdiveni.kaldiracYazisi(kayit.leverage, dil: AppLocale.paraDili))"))
                    .rdlYazi(.satirMetni).bold()
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)
                    .skSatirSarar(dogalEn: !sarar)
                Text(verbatim: SKModRozeti.ad(kayit.mode))
                    .rdlYazi(.rozet)
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlTusIcBoslugu(.rozet, 6)
                    .frame(minHeight: RDLOlcu.rozetYuksekligi)
                    .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlCizgi, lineWidth: 1))
                    .skSatirSarar(dogalEn: true)
            }, sag: { sarar in
                // Tutar ve yüzde ayrı okuma birimi: yığında yüzde tutarın altına sarar, ortadan bölünmez.
                Text(verbatim: SKOkumaBirimi.bir(SKSanalDolar.pnl(kayit.pnlNetUsd, dil: AppLocale.paraDili)) + " " + SKOkumaBirimi.bir(SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(kayit.pnlPct, tutar: kayit.pnlNetUsd), dil: AppLocale.paraDili)))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(skParaYonRengi(kayit.pnlNetUsd))
                    .multilineTextAlignment(.trailing)
                    .skSatirSarar(dogalEn: !sarar)
            }, bosluk: normalize(6))
            // (2) entry → exit · costs · neden — #483: okuma birimleri; satır yalnız birimlerin arasından sarar.
            Text(verbatim: SKOkumaBirimi.bir("\(SKSanalDolar.fiyat(kayit.entryPrice, dil: AppLocale.paraDili)) →") + " " + SKOkumaBirimi.bir("\(SKSanalDolar.fiyat(kayit.exitPrice, dil: AppLocale.paraDili))") + " · "
                 + SKOkumaBirimi.bir(AppLocale.t("sk.terminal.kayit.maliyet", SKSanalDolar.metin(kayit.costs.total, dil: AppLocale.paraDili)))
                 + " · " + SKOkumaBirimi.bir(SKIslemSebebi.metin(kayit.reason)))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(kayit.reason == "liquidation" ? Color.rdlZarar : Color.rdlSoluk)
                .skSatirSarar()
            // (3) imza 10 kr. + Verify (sağa yaslı) — #483: sığmazsa kod üstte, düğme altında (ikisi de sağa dayalı).
            if let kod = SKIslemDogrulama.kisaKod(kayit) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: normalize(6)) {
                        Spacer(minLength: 0)
                        imzaKodu(kod)
                        dogrulaDugmesi
                    }
                    VStack(alignment: .trailing, spacing: normalize(2)) {
                        imzaKodu(kod)
                        dogrulaDugmesi
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            } else {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kayit.imzasiz", value: "unsigned"))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding(.vertical, normalize(6))
        .accessibilityElement(children: .contain)
    }

    private func imzaKodu(_ kod: String) -> some View {
        Text(verbatim: kod)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(Color.rdlSoluk)
            .skSatirSarar(dogalEn: true)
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
                    .skSatirSarar(dogalEn: true)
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
