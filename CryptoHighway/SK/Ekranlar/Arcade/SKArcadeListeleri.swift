//
//  SKArcadeListeleri.swift
//  CryptoHighway · Satoshi's Keyboard · M3 ARCADE listeleri (I4-A)
//
//  `SKArcadeTurlarim` — kendi turların (prototip "YOUR ROUNDS", ⓘ arcade.history)
//  `SKArcadeTahtasi`  — günün arcade board'u (prototip "ARCADE BOARD · TODAY",
//                       ⓘ arcade.board). Board yalnız HESAPLAR, ödemez (S3-A):
//                       prototipin "pays H2O and gold at the cutoff" satırı ve
//                       H2O sütunu ÇİZİLMEZ — sunucuda o ödeme yok, vaat okutulmaz.
//  Boş hâl dürüst: "EMPTY · …" (sahte satır yok).
//

import SwiftUI

struct SKArcadeTurlarim: View {
    let servis: SKArcadeSalonServisi

    var body: some View {
        let seri = servis.ustUsteKazanc
        SKYuzeyKarti(baslik: "YOUR ROUNDS", dilAnahtari: "sk.arcade.turlar", bilgi: "arcade.history",
                     rozet: seri >= 2
                        ? SKRozet(metin: String(format: AppLocale.t("sk.arcade.seri", value: "%@ WINS IN A ROW"), "\(seri)"),
                                  renk: .rdlVurgu, bicim: .cerceve)
                        : nil) {
            if servis.girisler.isEmpty {
                SKYuzeyDurumu(metin: "EMPTY · NO ROUNDS YET", dilAnahtari: "sk.arcade.turlar.bos")
            } else {
                VStack(spacing: normalizeHeight(4)) {
                    ForEach(servis.girisler) { g in
                        satir(g)
                    }
                }
            }
        }
    }

    private func satir(_ g: SKArcadeGirisOzetiDTO) -> some View {
        let ad = servis.havuzlar.first { $0.id == g.poolId }?.name ?? g.market
        let dk = SKM3Bicim.dakika(max(1, Int((SKM3Istemci.an(g.closeAt)?.timeIntervalSince(SKM3Istemci.an(g.lockAt) ?? .distantPast) ?? 60) * 1000)))
        return Button {
            hapticFeedback(style: .light)
            servis.sec(g.poolId)
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: String(format: AppLocale.t("sk.arcade.havuz.baslik", value: "%@ · %@ MIN"), ad, dk))
                    .foregroundStyle(Color.rdlVurgu)
                Text(verbatim: SKArcadeYon.ad(g.side))
                    .foregroundStyle(SKArcadeYon.renk(g.side))
                Text(verbatim: SKStrikeBicim.dolar(g.stake, dil: AppLocale.paraDili))
                    .foregroundStyle(Color.rdlMetin)
                Spacer(minLength: 0)
                sonuc(g)
            }
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .skTekSatir()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func sonuc(_ g: SKArcadeGirisOzetiDTO) -> some View {
        if g.status == "VOID" {
            Text(AppLocale.t("sk.arcade.void", value: "VOID")).foregroundStyle(Color.rdlSoluk)
        } else if let kar = g.profit, g.status == "SETTLED" {
            let kazandi = g.outcome == "win"
            Text(verbatim: (kazandi && g.jackpot == true ? AppLocale.t("sk.arcade.jackpot", value: "JACKPOT") + " " : "")
                 + SKStrikeBicim.isaretliDolar(kar, dil: AppLocale.paraDili))
                .foregroundStyle(kazandi ? Color.rdlVeri : (g.outcome == "loss" ? Color.rdlZarar : Color.rdlSoluk))
        } else if g.status == "LOCKED" {
            Text(AppLocale.t("sk.arcade.kosuyor", value: "running")).foregroundStyle(Color.rdlSoluk)
        } else {
            Text(AppLocale.t("sk.arcade.bekliyor", value: "waiting for lock")).foregroundStyle(Color.rdlSoluk)
        }
    }
}

struct SKArcadeTahtasi: View {
    let tahta: SKArcadeTahtaDTO?

    var body: some View {
        SKYuzeyKarti(baslik: "ARCADE BOARD · TODAY", dilAnahtari: "sk.arcade.tahta", bilgi: "arcade.board") {
            if let tahta, !tahta.rows.isEmpty {
                VStack(spacing: normalizeHeight(4)) {
                    ForEach(tahta.rows) { r in
                        satir(r)
                    }
                    if let me = tahta.me, !tahta.rows.contains(where: { $0.you }) {
                        Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        satir(me)
                    }
                    SKYuzeyDurumu(metin: String(format: AppLocale.t("sk.arcade.tahta.oyuncu", value: "%@ players today"),
                                                "\(tahta.players)"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                SKYuzeyDurumu(metin: "EMPTY · NO PLAYERS TODAY", dilAnahtari: "sk.arcade.tahta.bos")
            }
        }
    }

    private func satir(_ r: SKArcadeTahtaSatiriDTO) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            if r.rank == 1 {
                // Taç: RDL glif kuralı — ham piktograf değil sistem sembolü.
                Image(systemName: "crown.fill").font(.caption2).foregroundStyle(Color.rdlVurgu).accessibilityHidden(true)
            } else {
                Text(verbatim: "#\(r.rank)").foregroundStyle(Color.rdlSoluk)
            }
            Text(verbatim: r.handle)
                .foregroundStyle(r.you ? Color.rdlVurgu : Color.rdlMetin)
            Spacer(minLength: 0)
            Text(verbatim: SKStrikeBicim.isaretliDolar(r.profit, dil: AppLocale.paraDili))
                .foregroundStyle(r.profit >= 0 ? Color.rdlVeri : Color.rdlZarar)
            Text(verbatim: String(format: AppLocale.t("sk.arcade.tahta.tur", value: "%@ rounds"), "\(r.rounds)"))
                .foregroundStyle(Color.rdlSoluk)
                .frame(width: normalizeWidth(72), alignment: .trailing)
        }
        .rdlYazi(.satirMetni)
        .fontWeight(r.you ? .bold : .regular)
        .monospacedDigit()
        .skTekSatir()
    }
}
