//
//  SKKulvarPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · RANKED · KEYS LANES (M1-D I-d)
//
//  ═══ NE (prototip `CraftPanel.tsx` · mimari notu §2) ══════════════════════
//  "RANKED · KEYS LANES" · "cutoff in h:mm:ss" (sunucunun `cutoffAt`ı; sayaç
//  `Text(timerInterval:)` — kendi kadansı, kare değil) ⓘ craft.cutoff ·
//  iki kulvar kartı: TRADE PNL AVERAGE · ACCOUNT % (ⓘ craft.lanes; değer
//  `GET /sk/terminal/lanes`; işlem yoksa "no Ranked trade yet") · TEAM
//  (M3: dürüst kapalı satır, ⓘ craft.team) · Hide live / Block copying
//  (sunucu ucu yok → görünür, tek satır "not yet", ⓘ craft.privacy) ·
//  "Leaderboards" → boards · "SK·AI · OPEN" → ajan sheet'i.
//
//  ═══ SAYI YOK, SIRA YOK ═══════════════════════════════════════════════════
//  Sunucu sözleşmesi sıra (`rank`) ve ödül vermiyor (§4.2); prototipin
//  "#12 · 0.31 KEYS if the cutoff were now" satırı burada YAZILMAZ — ödül
//  hesabı sunucunun (M3). Yalnız gelen iki değer gösterilir.
//

import SwiftUI

struct SKKulvarPaneli: View {
    var servis = SKTerminalServisi.ortak
    @State private var gizlilikHenuz = false
    @State private var ajanAcik = false
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kulvar.baslik", value: "RANKED · KEYS LANES"))
                Spacer(minLength: 0)
                if let k = servis.kulvar, let kesim = SKZamanYazisi.tarih(k.cutoffAt) {
                    HStack(spacing: normalize(4)) {
                        Text(AppLocale.t("sk.terminal.kulvar.kesim", value: "cutoff in"))
                        Text(timerInterval: Date.now...max(Date.now, kesim), countsDown: true)
                            .monospacedDigit()
                    }
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlVurgu)
                    .skTekSatir()
                }
                SKBilgiDugmesi(kimlik: "craft.cutoff")
                    .frame(height: RDLOlcu.bilgiCapi)
            }
            if let k = servis.kulvar {
                kulvar(AppLocale.t("sk.terminal.kulvar.islemOrt", value: "TRADE PNL AVERAGE"), k.tradePnlAvg)
                kulvar(AppLocale.t("sk.terminal.kulvar.hesap", value: "ACCOUNT %"), k.accountPct)
                takim
                gizlilik
                HStack {
                    Spacer(minLength: 0)
                    Button {
                        hapticFeedback(style: .light)
                        SKYol.leaderboards.yurut(router)
                    } label: {
                        Text(AppLocale.t("sk.terminal.kulvar.tahtalar", value: "Leaderboards"))
                            .rdlYazi(.dugme)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlVurgu)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } else {
                SKYuzeyDurumu(metin: AppLocale.t(servis.kulvarHatasi?.metinAnahtari ?? servis.neden?.metinAnahtari
                                                 ?? "sk.terminal.kulvar.bekliyor"))
            }
            Button {
                hapticFeedback(style: .light)
                ajanAcik = true
            } label: {
                Text(AppLocale.t("sk.ajan.acDugmesi", value: "SK·AI · OPEN"))
                    .rdlYazi(.dugme)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlVeri)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .rdlTusIcBoslugu(.dugme, 8)
                    .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
                    .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVeri.opacity(0.5), lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.4), lineWidth: 1))
        .task {
            while !Task.isCancelled {
                await servis.kulvarYukle()
                try? await Task.sleep(for: .seconds(60))
            }
        }
        .sheet(isPresented: $ajanAcik) {
            ScrollView {
                SKAjanPaneli(mod: .ranked, tamEkran: true, acik: .constant(true))
                    .padding(normalize(16))
            }
            .background(Color.rdlZemin)
            .presentationDragIndicator(.visible)
            .presentationDetents([.large])
        }
    }

    private func kulvar(_ etiket: String, _ deger: Double?) -> some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            SKYuzeyEtiketi(metin: etiket, bilgi: "craft.lanes")
            if let deger {
                SKYuzeyDegeri(metin: SKSanalDolar.yuzde(deger, dil: AppLocale.paraDili), renk: skYuzdeYonRengi(deger))
                    .monospacedDigit()
            } else {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kulvar.islemYok", value: "no Ranked trade yet"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    /// TEAM — M3 (dürüst kapalı satır, D2).
    private var takim: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kulvar.takim", value: "TEAM"), bilgi: "craft.team")
            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kulvar.takimHenuz", value: "Team lanes open later · not yet"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    /// Hide live · Block copying — sunucu ucu yok: görünür, dokununca tek satır.
    private var gizlilik: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            HStack(spacing: normalize(6)) {
                SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.kulvar.canliGizle", value: "Hide live positions"), sikisik: true) {
                    gizlilikHenuz = true
                }
                SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.kulvar.kopyaEngelle", value: "Block copying"), sikisik: true) {
                    gizlilikHenuz = true
                }
                SKBilgiDugmesi(kimlik: "craft.privacy")
                    .frame(height: RDLOlcu.bilgiCapi)
                Spacer(minLength: 0)
            }
            if gizlilikHenuz {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kulvar.gizlilikHenuz", value: "Privacy switches open with the social lane · not yet"))
            }
        }
    }
}
