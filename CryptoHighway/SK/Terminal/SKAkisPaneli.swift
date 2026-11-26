//
//  SKAkisPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · PERPS · LIVE FLOW (M1-D I-d)
//
//  ═══ NE (M0 `after-tall.png` · mimari notu §2) ════════════════════════════
//  "PERPS · LIVE FLOW" · IN-GAME rozeti · ⓘ perps.flow · "Liquidated in
//  10 min · longs $X · shorts $Y" · gerçek büyük pozisyonlar (anonim: LIQ/OPEN
//  · piyasa · ↑/↓ kaldıraç · boyut · ne zaman; `GET /sk/terminal/flow`).
//
//  ═══ HER ŞEY GERÇEK (plan §0.3 "kurgusal piyasa yapıcı YOK") ═══════════════
//  Akış yalnız gerçek oyuncuların ≥ 1.000.000 $'lık açılış/likidasyonları
//  (sunucu süzer). Kimse yoksa DÜRÜST BOŞ HÂL: "Waiting for the first big
//  position…" — toplamlar da ancak veri geldiğinde yazılır; sunucu yoksa
//  sayı yok, tek satır durum (uydurma $0 yok).
//
//  Yenileme: açılış + 60 s'de bir (not §6 ağ satırı: "2 s'de bir değil").
//

import SwiftUI

struct SKAkisPaneli: View {
    var servis = SKTerminalServisi.ortak

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.akis.baslik", value: "PERPS · LIVE FLOW"))
                Spacer(minLength: 0)
                SKOyunIciRozeti()
                SKBilgiDugmesi(kimlik: "perps.flow")
            }
            if let a = servis.akis {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.akis.likidasyon",
                                                 SKSanalDolar.kisa(a.liq10m.longs, dil: AppLocale.paraDili), SKSanalDolar.kisa(a.liq10m.shorts, dil: AppLocale.paraDili)))
                    .monospacedDigit()
                if a.items.isEmpty {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.akis.bos", value: "Waiting for the first big position…"))
                } else {
                    VStack(spacing: normalize(4)) {
                        ForEach(a.items.prefix(14)) { SKAkisSatirKarti(satir: $0) }
                    }
                }
            } else {
                SKYuzeyDurumu(metin: AppLocale.t(servis.akisHatasi?.modulSatiri ?? servis.neden?.modulSatiri
                                                 ?? "sk.terminal.akis.bekliyor"))
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        // #494 (tarama 14 TR L: kulvar kartı 20 sn «yükleniyor…»): `akisYukle` servis açılmadan (`acik == nil`) erken
        // döner; çıplak `.task` o an koşup 60 sn uyuyordu. Kimlik `servis.acik`: açılınca (ya da kapanınca) döngü
        // hemen yeniden kurulur (emsal `SKEmirPaneli` kotasyon görevi). Nöbet: x494_panel_acik_guard.
        .task(id: servis.acik) {
            while !Task.isCancelled {
                await servis.akisYukle()
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }
}

/// Bir akış satırı: LIQ/OPEN · BTC · ↑ 12x · $1.2M · 3m
private struct SKAkisSatirKarti: View {
    let satir: SKAkisSatiriDTO

    var body: some View {
        let lik = satir.kind == "liquidation"
        let long = satir.side == "long"
        // #469 (AX1 kesme yok · küçültme yok): sabit sütun eni (40 / 36) + `skTekSatir` AX1'de «…» ile keser, küçültür.
        // Ortak iki yanlı satır (`SKDefterIkiYan`, defter / TAPE emsali): sığarsa tek satır (L'de sütunlar aynı, en TABAN),
        // sığmazsa sol grup (tür · piyasa · taraf) üstte, sağ grup (boyut · yaş) altında sağa dayalı; parçalar doğal en.
        SKDefterIkiYan(sol: { sarar in
            Text(verbatim: AppLocale.t(lik ? "akis.kind.liq" : "akis.kind.open"))
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
                .foregroundStyle(lik ? Color.rdlZarar : Color.rdlSoluk)
                .frame(minWidth: normalize(40), alignment: .leading)
            Text(verbatim: satir.marketId)
                .rdlYazi(.satirMetni).bold()
                .skSatirSarar(dogalEn: true)
                .foregroundStyle(Color.rdlMetin)
                .frame(minWidth: normalize(36), alignment: .leading)
            // Anonim akış: taraf · piyasa · boyut · zaman (§4.2 `/flow`); kaldıraç ve kimlik YOK.
            Text(verbatim: (long ? "↑ " : "↓ ") + AppLocale.t(long ? "sk.terminal.long" : "sk.terminal.short"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(long ? Color.rdlVeri : Color.rdlZarar)
                .skSatirSarar(dogalEn: !sarar)
        }, sag: { sarar in
            Text(verbatim: SKSanalDolar.kisa(satir.sizeUsd, dil: AppLocale.paraDili))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skSatirSarar(dogalEn: true)
            // Blok 383: yaş saat sınırsız («31 SA 05 DK») — sütun en az 36, yaş kesilmez (KARAR 97).
            Text(verbatim: SKZamanYazisi.once(satir.at))
                .rdlYazi(.etiket)
                .skSatirSarar(dogalEn: true)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .frame(minWidth: normalize(36), alignment: .trailing)
        }, bosluk: normalize(6))
        .padding(.horizontal, normalize(6))
        .frame(minHeight: normalize(24))
        .background(lik ? Color.rdlZarar.opacity(0.10) : Color.clear,
                    in: RoundedRectangle(cornerRadius: normalize(4)))
        .accessibilityElement(children: .combine)
    }
}

/// "IN-GAME" rozeti (plan §0.3 canlı dil: veri kaynağı rozeti).
struct SKOyunIciRozeti: View {
    var body: some View {
        Text(AppLocale.t("sk.rozet.oyunIci", value: "IN-GAME"))
            .rdlYazi(.rozet)
            .foregroundStyle(Color.rdlSoluk)
            .rdlTusIcBoslugu(.rozet, 6)
            .frame(minHeight: RDLOlcu.rozetYuksekligi)
            .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlCizgi, lineWidth: 1))
            .skSatirSarar(dogalEn: true)
    }
}

/// ISO-8601 → "3m" · "2h" · "now" (prototip `fmtAgo`).
enum SKZamanYazisi {
    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let isoKisa = ISO8601DateFormatter()

    static func tarih(_ s: String) -> Date? { iso.date(from: s) ?? isoKisa.date(from: s) }

    static func once(_ s: String, simdi: Date = Date()) -> String {
        guard let d = tarih(s) else { return "—" }
        // dil-rol: tek kapı `SKGecenSure` (TR sn · dk · sa, saat sınırsız; KARAR 58 d · Blok 383).
        return SKGecenSure.kisa(simdi.timeIntervalSince(d), dil: AppLocale.paraDili)
    }
}
