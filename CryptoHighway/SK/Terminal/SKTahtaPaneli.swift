//
//  SKTahtaPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · FUN · CRYPTOMARKET · TODAY (M1-D I-d)
//
//  ═══ NE (M0 `after-tall.png` tahta kesiti · mimari notu §2) ═══════════════
//  Başlık + ⓘ terminal.leaderboard · "● N players" (GERÇEK sayı; 0 ise 0) ·
//  "tap a row: follow, copy" + ⓘ social.board · 8 satır (sıra · ad · ↑BTC/
//  flat · PnL %; zeminde |PnL| oranlı çubuk) · satıra dokun → ayrıntı:
//  FOLLOW (M3 sosyal servis → "not yet") · COPY = formu doldurur (piyasa +
//  taraf; kaldıraç OYUNCUNUN klavyesi, tuş oyuncunun) · FOLLOWING bölümü ·
//  kendi sıran (`me`) ya da "Sign in to appear on the board."
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  `GET /sk/terminal/board`: bugünkü pencere (00:00 UTC), gerçek oyuncular.
//  Boşsa `players: 0` ve satır yok — "3,001 players" gibi bir sayı yalnız
//  sunucudan gelirse yazılır. Yenileme açılış + 60 s.
//

import SwiftUI

struct SKTahtaPaneli: View {
    var servis = SKTerminalServisi.ortak
    var durum = SKTerminalDurumu.ortak
    var ajan = SKAjanDurumu.ortak

    @State private var acikSatir: String?
    @State private var takipHenuz = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack(spacing: normalize(6)) {
                SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.tahta.baslik", value: "FUN · CRYPTOMARKET · TODAY"),
                               bilgi: "terminal.leaderboard")
                Spacer(minLength: 0)
            }
            if let t = servis.tahta {
                HStack(spacing: normalize(6)) {
                    Circle().fill(Color.rdlVeri).frame(width: normalize(6), height: normalize(6))
                    Text(verbatim: AppLocale.t(t.players == 1 ? "sk.terminal.tahta.oyuncuTek" : "sk.terminal.tahta.oyuncuCok", t.players))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlVeri)
                        .skTekSatir()
                    Spacer(minLength: 0)
                    SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.tahta.ipucu", value: "tap a row: follow, copy"), bilgi: "social.board")
                }
                if t.rows.isEmpty {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.tahta.bos", value: "No Fun trade closed today yet."))
                } else {
                    let enBuyuk = max(0.01, t.rows.map { abs($0.pnlPct) }.max() ?? 0.01)
                    VStack(spacing: normalize(4)) {
                        ForEach(t.rows.prefix(8)) { satir in
                            SKTahtaSatiri(satir: satir, oran: abs(satir.pnlPct) / enBuyuk, acik: acikSatir == satir.id) {
                                acikSatir = acikSatir == satir.id ? nil : satir.id
                            }
                            if acikSatir == satir.id { ayrinti(satir) }
                        }
                    }
                }
                Divider().overlay(Color.rdlCizgi)
                if let ben = t.me {
                    HStack(spacing: normalize(8)) {
                        Text(verbatim: "#\(ben.rank)")
                            .rdlYazi(.satirMetni).bold().monospacedDigit()
                            .foregroundStyle(Color.rdlVurgu)
                        Text(verbatim: ben.handle)
                            .rdlYazi(.satirMetni).bold()
                            .foregroundStyle(Color.rdlMetin)
                            .skTekSatir()
                        Spacer(minLength: 0)
                        Text(verbatim: SKSanalDolar.yuzde(ben.pnlPct))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(ben.pnlPct >= 0 ? Color.rdlVeri : Color.rdlZarar)
                    }
                } else {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.tahta.sen", value: "Close a Fun trade today to appear on the board."))
                }
            } else {
                SKYuzeyDurumu(metin: AppLocale.t(servis.tahtaHatasi?.metinAnahtari ?? servis.neden?.metinAnahtari
                                                 ?? "sk.terminal.tahta.bekliyor"))
            }
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .task {
            while !Task.isCancelled {
                await servis.tahtaYukle()
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    /// Satır ayrıntısı: FOLLOW (not yet) · COPY (formu doldurur).
    private func ayrinti(_ satir: SKTahtaSatiriDTO) -> some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            SKYuzeyDurumu(metin: satir.marketId.map { AppLocale.t("sk.terminal.tahta.tutuyor", $0) }
                          ?? AppLocale.t("sk.terminal.tahta.pozisyonYok", value: "No open position right now."))
            HStack(spacing: normalize(6)) {
                SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.tahta.takip", value: "FOLLOW"), sikisik: true) {
                    takipHenuz = true   // M3 sosyal servis: tek satır dürüst
                }
                SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.tahta.kopyala", value: "COPY")
                            + (satir.marketId.map { " " + $0 } ?? ""), sikisik: true) {
                    kopyala(satir)
                }
                Spacer(minLength: 0)
            }
            if takipHenuz {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.tahta.takipHenuz", value: "Follow opens with the social lane · not yet"))
            }
        }
        .padding(normalize(8))
        .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: normalize(4)))
    }

    /// Copy = piyasa forma iner; taraf sunucudan gelmiyorsa yalnız piyasa.
    /// Kaldıraç oyuncunun klavyesi; SK·AI bunu söyler (`AGENT_SAYS.copied`).
    private func kopyala(_ satir: SKTahtaSatiriDTO) {
        guard let m = satir.marketId else {
            ajan.ajanDer(AppLocale.t("sk.ajan.kopyaYok", satir.handle))
            return
        }
        durum.sembol = m
        SKSesCalar.ortak.cal(.thock, kazanc: 0.6)
        ajan.ajanDer(AppLocale.t("sk.ajan.kopyalandi", satir.handle, m))
    }
}

/// Bir tahta satırı: zeminde |PnL| oranlı çubuk (taslak `scaleX`).
private struct SKTahtaSatiri: View {
    let satir: SKTahtaSatiriDTO
    let oran: Double
    let acik: Bool
    let dokun: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            dokun()
        } label: {
            HStack(spacing: normalize(8)) {
                Text(verbatim: String(satir.rank))
                    .rdlYazi(.satirMetni).monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(width: normalize(20), alignment: .leading)
                Text(verbatim: satir.handle)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: satir.marketId.map { "↑ " + $0 } ?? AppLocale.t("sk.terminal.tahta.flat", value: "flat"))
                    .rdlYazi(.rozet)
                    .foregroundStyle(satir.marketId == nil ? Color.rdlSoluk : Color.rdlVeri)
                    .skTekSatir()
                Text(verbatim: SKSanalDolar.yuzde(satir.pnlPct))
                    .rdlYazi(.satirMetni).monospacedDigit()
                    .foregroundStyle(satir.pnlPct >= 0 ? Color.rdlVeri : Color.rdlZarar)
                    .frame(width: normalize(64), alignment: .trailing)
            }
            .padding(.horizontal, normalize(6))
            .frame(minHeight: 44)
            .background(alignment: .leading) {
                GeometryReader { g in
                    (satir.pnlPct >= 0 ? Color.rdlVeri : Color.rdlZarar).opacity(0.10)
                        .frame(width: g.size.width * oran)
                        .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(acik ? .isSelected : [])
    }
}
