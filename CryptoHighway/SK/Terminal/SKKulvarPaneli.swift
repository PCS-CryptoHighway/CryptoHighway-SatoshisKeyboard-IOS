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
    @State private var ajanAcik = false
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            if let k = servis.kulvar {
                SKKulvarGovdesi(kayit: k) {
                    SKYol.leaderboards.yurut(router)
                }
            } else {
                SKKulvarBasligi(kesim: nil)
                SKYuzeyDurumu(metin: AppLocale.t(servis.kulvarHatasi?.metinAnahtari ?? servis.neden?.metinAnahtari
                                                 ?? "sk.terminal.kulvar.bekliyor"))
            }
            Button {
                hapticFeedback(style: .light)
                ajanAcik = true
            } label: {
                Text(AppLocale.t("sk.ajan.acDugmesi", value: "SK·AI · OPEN"))
                    .rdlYazi(.dugme)
                    .skSatirSarar()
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
        // #494 (tarama 14 TR L: kulvar kartı 20 sn «yükleniyor…»): `kulvarYukle` servis açılmadan (`acik == nil`) erken
        // döner; çıplak `.task` o an koşup 60 sn uyuyordu. Kimlik `servis.acik`: açılınca (ya da kapanınca) döngü
        // hemen yeniden kurulur (emsal `SKEmirPaneli` kotasyon görevi). Nöbet: x494_panel_acik_guard.
        .task(id: servis.acik) {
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
}

// SK-KULVAR-481:BAS
/// #481 (TF 2017 son tarama 13 · 2a4d4c9c AX1 TR 402 pt): kart sola taşıyordu — gizlilik satırındaki iki çip
/// (`SKYuzdeCipi`, doğal en: `skSatirSarar(dogalEn: true)`) + ⓘ tek `HStack`teydi; AX1'de satır kart eninden genişti,
/// kartın VStack'i en geniş çocuğu kadar açıldı ve Terminal yığını onu ortaladı → sol yarı ekran dışı, başlık «KEYS
/// KULV…» kesik. Şimdi başlık satırı ve gizlilik satırı `ViewThatFits`: doğal eninde yan yana sığarsa tek satır (L'de
/// bugünkü görünüm), sığmazsa alt alta. Kesme yok, küçültme yok, sözcük bölünmez. Nöbet: x443 R18.
struct SKKulvarBasligi: View {
    let kesim: Date?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: normalize(6)) {
                baslik
                Spacer(minLength: 0)
                sayac
            }
            VStack(alignment: .leading, spacing: normalize(4)) {
                baslik
                HStack(spacing: normalize(6)) {
                    sayac
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var baslik: some View {
        SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.kulvar.baslik", value: "RANKED · KEYS LANES"))
            .fixedSize()
    }

    /// «kesime 0:39» tek okuma birimi (doğal en) + ⓘ craft.cutoff.
    @ViewBuilder
    private var sayac: some View {
        HStack(spacing: normalize(6)) {
            if let kesim {
                HStack(spacing: normalize(4)) {
                    Text(AppLocale.t("sk.terminal.kulvar.kesim", value: "cutoff in"))
                        .skSatirSarar(dogalEn: true)
                    Text(timerInterval: Date.now...max(Date.now, kesim), countsDown: true)
                        .monospacedDigit()
                        .skSatirSarar(dogalEn: true)
                }
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlVurgu)
            }
            SKBilgiDugmesi(kimlik: "craft.cutoff")
        }
    }
}

/// Verili kulvar kaydının gövdesi (başlık · iki kulvar · TEAM · gizlilik · Leaderboards). Ölçüm kökü
/// (`SKX469RozetOlcumu` «TERMINAL-KULVAR») aynı gövdeyi çizer.
struct SKKulvarGovdesi: View {
    let kayit: SKKulvarDTO
    let tahtalar: () -> Void
    @State private var gizlilikHenuz = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            SKKulvarBasligi(kesim: SKZamanYazisi.tarih(kayit.cutoffAt))
            kulvar(AppLocale.t("sk.terminal.kulvar.islemOrt", value: "TRADE PNL AVERAGE"), kayit.tradePnlAvg)
            kulvar(AppLocale.t("sk.terminal.kulvar.hesap", value: "ACCOUNT %"), kayit.accountPct)
            takim
            gizlilik
            HStack {
                Spacer(minLength: 0)
                Button {
                    hapticFeedback(style: .light)
                    tahtalar()
                } label: {
                    Text(AppLocale.t("sk.terminal.kulvar.tahtalar", value: "Leaderboards"))
                        .rdlYazi(.dugme)
                        .skSatirSarar()
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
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

    /// Hide live · Block copying — sunucu ucu yok: görünür, dokununca tek satır. #481: iki çip + ⓘ yan yana sığmazsa
    /// alt alta (çip doğal eninde, sözcük bölünmez); satır kart eninden asla geniş olmaz.
    private var gizlilik: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: normalize(6)) {
                    canliGizleCipi
                    kopyaEngelleCipi
                    SKBilgiDugmesi(kimlik: "craft.privacy")
                    Spacer(minLength: 0)
                }
                VStack(alignment: .leading, spacing: normalize(6)) {
                    canliGizleCipi
                    HStack(spacing: normalize(6)) {
                        kopyaEngelleCipi
                        SKBilgiDugmesi(kimlik: "craft.privacy")
                        Spacer(minLength: 0)
                    }
                }
            }
            if gizlilikHenuz {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.kulvar.gizlilikHenuz", value: "Privacy switches open with the social lane · not yet"))
            }
        }
    }

    private var canliGizleCipi: some View {
        SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.kulvar.canliGizle", value: "Hide live positions"), sikisik: true) {
            gizlilikHenuz = true
        }
    }

    private var kopyaEngelleCipi: some View {
        SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.kulvar.kopyaEngelle", value: "Block copying"), sikisik: true) {
            gizlilikHenuz = true
        }
    }
}
// SK-KULVAR-481:SON
