//
//  SKArenaOrtak.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA ortak parçaları (I5-d)
//
//  Prototip `arena/ArenaShared.tsx`: ArenaHeader (başlık · ELO ligi · bugünün
//  kurulu · DUEL / BATTLE ROYALE sekmesi) · TradeKeys (↑ LONG · CLOSE ·
//  ↓ SHORT) · PnlBar (ortadan büyüyen çubuk: kârda sağa, zararda sola).
//  Kurul yalnız gerçek, bitmiş maçlar (Server `board.reader`); kimse
//  oynamadıysa dürüst boş (§9 D10). Klavye tuşları (↑/L, ↓/S) telefonda yok.
//

import SwiftUI

// MARK: - Başlık

struct SKArenaBaslik: View {
    enum Sekme { case duello, royale }

    let sekme: Sekme
    let derece: SKArenaDereceDTO?
    let kurul: SKArenaKurulDTO?
    var duelloSuruyor = false
    var royaleSuruyor = false
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.title"), bilgi: "arena.page") {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .top, spacing: normalizeWidth(8)) {
                    ligKutusu
                    kurulKutusu
                }
                HStack(spacing: normalizeWidth(6)) {
                    sekmeTusu(.duello, metin: SKArenaMetin.t("arena.tab.duel"), suruyor: duelloSuruyor)
                    sekmeTusu(.royale, metin: SKArenaMetin.t("arena.tab.royale"), suruyor: royaleSuruyor)
                }
            }
        }
    }

    private var ligKutusu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(SKArenaMetin.t("arena.elo.title")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "arena.elo")
            }
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
                Text(verbatim: derece.map { SKArenaBicim.tam($0.elo, dil: AppLocale.paraDili) } ?? "—")
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                Text(verbatim: derece.map { SKArenaMetin.lig($0.league.id) } ?? "")
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Text(verbatim: derece.map { SKArenaMetin.f("arena.record", $0.wins, $0.draws, $0.losses) } ?? "")
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var kurulKutusu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(SKArenaMetin.t("arena.board.title")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "arena.board")
            }
            if let k = kurul {
                if let sen = k.you {
                    Text(verbatim: SKArenaMetin.f("arena.board.rank", SKArenaBicim.tam(sen.rank, dil: AppLocale.paraDili), SKArenaBicim.tam(k.total, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                    Text(verbatim: SKArenaMetin.cogul("arena.board.points", SKArenaBicim.tam(sen.points, dil: AppLocale.paraDili), sen.points))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                } else {
                    Text(verbatim: SKArenaMetin.f("arena.board.unranked", SKArenaBicim.tam(k.total, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                // X347: satır takvimsizdi (`Date()` gövdede bir kez) — kart yeniden çizilmedikçe donuyordu; son 5 dakikada
                // saniye basıp akmıyordu. Artık geri sayım takviminde (`CountdownCadence`): uzakken dakikada bir, son 5
                // dakikada saniyede bir; metin her tikte kendi anından türer. Kesim geçince sıradaki günün kesimine sayar.
                SKSayacTakvimi(.countdown(deadline: Date().addingTimeInterval(Self.kesimeKalan(Date())))) { an in
                    let kalan = Self.kesimeKalan(an.date)
                    Text(verbatim: SKArenaMetin.f("arena.board.cutoff", SKM3Bicim.geriSayim(kalan)))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        .accessibilityLabel(String(format: SKArenaMetin.t("arena.board.cutoff"), SKM3Bicim.geriSayimSesli(kalan)))
                }
            } else {
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kurul 00:00 UTC'de kesilir (Server `gunBasi`).
    static func kesimeKalan(_ simdi: Date) -> TimeInterval {
        var t = Calendar(identifier: .gregorian)
        t.timeZone = TimeZone(identifier: "UTC")!
        let yarin = t.startOfDay(for: simdi).addingTimeInterval(86_400)
        return yarin.timeIntervalSince(simdi)
    }

    private func sekmeTusu(_ s: Sekme, metin: String, suruyor: Bool) -> some View {
        let secili = sekme == s
        return Button {
            guard !secili else { return }
            hapticFeedback(style: .light)
            (s == .duello ? SKYol.arenaDuel : SKYol.arenaRoyale).yurut(router)
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: metin).rdlYazi(.dugme).skTekSatir()
                if suruyor {
                    Circle().fill(Color.rdlZarar).frame(width: normalize(6), height: normalize(6))
                }
            }
            .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlSoluk)
            .rdlTusIcBoslugu(.dugme, 6)
            .frame(maxWidth: .infinity)
            .background(secili ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                        in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
            .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - PnL çubuğu (ortadan büyür: kârda sağa, zararda sola)

struct SKArenaPnlCubugu: View {
    let etiket: String
    /// Yüzde PnL; bilinmiyorsa (fiyat yok) çubuk boş, sayı "—".
    let yuzde: Double?
    /// Ölçek: iki taraftan büyüğü (en az 0,5 puan — prototip).
    let olcek: Double
    let sen: Bool
    let onde: Bool

    var body: some View {
        let p = yuzde ?? 0
        let oran = min(0.5, abs(p) / max(0.0001, olcek) * 0.5)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: etiket)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(sen ? Color.rdlVurgu : Color.rdlSoluk)
                    .skTekSatir()
                if onde {
                    SKRozet(metin: SKArenaMetin.t("arena.leading"), renk: .rdlVurgu, bicim: .dolgu)
                }
                Spacer(minLength: 0)
                Text(verbatim: SKArenaBicim.yuzde(yuzde, dil: AppLocale.paraDili))
                    .rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(skYuzdeYonRengi(p))
                    .skTekSatir()
            }
            GeometryReader { g in
                let w = g.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.rdlCizgi.opacity(0.35))
                    Rectangle().fill(Color.rdlSoluk).frame(width: 1).offset(x: w / 2)
                    Rectangle()
                        .fill(skYuzdeYonRengi(p))
                        .frame(width: w * oran)
                        .offset(x: p >= 0 ? w / 2 : w / 2 - w * oran)
                        .animation(RDLMotion.honest(RDLMotion.settle), value: oran)
                }
                .clipShape(Capsule())
            }
            .frame(height: normalize(12))
        }
    }
}

// MARK: - ↑ LONG · CLOSE · ↓ SHORT

struct SKArenaTuslari: View {
    let taraf: String?
    let acik: Bool
    let eylem: (SKArenaEylem) -> Void

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.long"), ikon: .ustte("arrow.up"), renk: .rdlVeri,
                          boy: .esnek(asgariYukseklik: 64), acik: acik, secili: taraf == "long") { eylem(.long) }
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.poz.kapat"), renk: .rdlVurgu,
                          boy: .esnek(asgariYukseklik: 64), acik: acik && taraf != nil) { eylem(.kapat) }
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.short"), ikon: .ustte("arrow.down"), renk: .rdlZarar,
                          boy: .esnek(asgariYukseklik: 64), acik: acik, secili: taraf == "short") { eylem(.short) }
        }
    }
}

// MARK: - Halka saat

struct SKArenaHalka: View {
    let kalan: TimeInterval
    let toplam: TimeInterval
    var bos = false

    var body: some View {
        ZStack {
            Circle().stroke(Color.rdlCizgi, lineWidth: normalize(4))
            Circle()
                .trim(from: 0, to: toplam > 0 && !bos ? min(1, kalan / toplam) : 0)
                .stroke(kalan < 10 ? Color.rdlZarar : Color.rdlVurgu,
                        style: StrokeStyle(lineWidth: normalize(4), lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(verbatim: bos ? "—" : SKArenaBicim.saat(kalan))
                .rdlYazi(.satirMetni).bold().monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
        }
        .frame(width: normalize(58), height: normalize(58))
    }
}

// MARK: - Pozisyon satırı

enum SKArenaPozisyonMetni {
    /// "LONG $1,000.00 at $81,100.00 · liq $79,000.00" ya da "Flat · nakit $1,000.00".
    static func metin(_ p: SKPozisyonDTO?, nakit: Double) -> String {
        guard let p else { return SKArenaMetin.f("arena.flat", SKSanalDolar.metin(nakit, dil: AppLocale.paraDili)) }
        return SKArenaMetin.f("arena.position", p.side.buyukHarf(.kod), SKSanalDolar.metin(p.sizeUsd, dil: AppLocale.paraDili),
                              SKSanalDolar.fiyat(p.entryPrice, dil: AppLocale.paraDili), SKSanalDolar.fiyat(p.liqPrice, dil: AppLocale.paraDili))
    }
}
