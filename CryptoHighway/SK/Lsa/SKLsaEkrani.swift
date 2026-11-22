//
//  SKLsaEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA odak seansı ekranı (I5-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototip `lfa/FocusSession.tsx` (salt okunur kaynak), telefona dizilmiş:
//    HAZIRLIK  FOCUS SESSION · ONE COIN, ONE CLOCK ⓘ lfa.focus · [sonuç kartı]
//              COIN 2×2 (canlı fiyat) · LENGTH 1/3/5 min · bankrol · klavye ·
//              batarya · LOCK ON <COIN> · <n> MIN
//    SEANS     halka saat + LOCKED ON · <AD> + fiyat │ SESSION · FOCUS COMBO
//              ⓘ · POINTS ⓘ lfa.drops │ grafik (M1-D `SKFiyatGrafigi`, OKUNUR;
//              ENTRY/LIQ çizgisi) + afiş │ ↑ LONG · CLOSE · ↓ SHORT
//              (`SKAksiyonTusu`) │ durum satırı + LOCK-ON / LUCKY STRIKE │
//              ITEM POWERS ⓘ lfa.powers │ kapanış defteri
//    SONUÇ     not (S/A/B/C) · SESSION OVER · <COIN> · PnL · puan · gold
//              ⓘ lfa.grade — sayıların HEPSİ sunucunun `result`ı
//
//  ═══ PROTOTİPTE OLUP BURADA OLMAYAN (dürüst, DURUM'da) ═══════════════════
//  · Klavye kısayolları (↑/L · ↓/S · Space/X · 1 2 3): telefonda donanım
//    klavyesi yok; tuşlar basışla ateşler.
//  · "End session" (M4 istemci dilimi): durum satırının sonunda kutulu
//    END SESSION → `POST /sk/lfk/focus/:id/end`; sonuç vadeyle aynı yoldan.
//    Fiyat yoksa seans sürer, satır bunu söyler, tuş YENİDEN DENE olur.
//
//  ═══ KARE KADANSI ════════════════════════════════════════════════════════
//  Tek kadans `SKTerminalBeslemeOkuyucu`nun `.periodic` 1 s'si (fiyat, PnL,
//  saat); halka ve saniye onu okur. `TimelineView(.animation)` YOK.
//

import SwiftUI

struct SKLsaEkrani: View {
    @State private var vm = SKLsaViewModel.ortak
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                switch vm.baglanti {
                case .hazir:
                    if vm.seans != nil {
                        SKLsaSeansKarti(vm: vm)
                    } else {
                        if let k = vm.kurul { SKLsaKurulKarti(kurul: k) }
                        SKLsaHazirlikKarti(vm: vm)
                    }
                case .offline, .bilinmiyor:
                    SKYuzeyKarti(baslik: "LSA", dilAnahtari: "sk.cip.lsa", bilgi: "lfa.focus") {
                        SKYuzeyDurumu(metin: vm.hesap ? SKM3KokDurumu.hesap.metin : (vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                        if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .lsa) }   // KARAR 167 (2) · #231
                    }
                }
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
        .onAppear { vm.ac() }
        .onDisappear { vm.kapat() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { Task { await vm.yenile() } }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { Task { await vm.yenile() } }
        }
    }
}

// MARK: - BUGÜNÜN KURULU (M0 `lsa` karesinin ilk kartı; prototip `Lfa.tsx` board kartı)

/// Gerçek satırlar (bot yok, §9 D10): sıradaysan `#n of N`, değilsen "not
/// ranked yet"; lider ve kesime kalan süre. Kimse oynamadıysa N = 0, lider "—".
private struct SKLsaKurulKarti: View {
    let kurul: SKLsaKurulDTO

    var body: some View {
        SKYuzeyKarti(baslik: SKLsaMetin.t("lsa.board.title"), bilgi: "lfa.board") {
            let enIyi = SKLsaMetin.tam(kurul.you?.score ?? 0, dil: AppLocale.paraDili)
            let toplam = SKLsaMetin.tam(kurul.total, dil: AppLocale.paraDili)
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(kurul.you.map { SKLsaMetin.f("lsa.board.rank", SKLsaMetin.tam($0.rank, dil: AppLocale.paraDili), toplam, enIyi) }
                     ?? SKLsaMetin.f("lsa.board.unranked", toplam, enIyi))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                let kesim = SKM3Istemci.an(kurul.windowStart).map {
                    Date(timeIntervalSince1970: Double(SKKesimTakvimi.sonrakiKesim(
                        pencereBasi: Int($0.timeIntervalSince1970 * 1000))) / 1000)
                }
                // Kadans kalan süreden (`CountdownCadence`): uzakken dakikalık, sonda saniyelik.
                SKSayacTakvimi(.countdown(deadline: kesim)) { b in
                    Text(SKLsaMetin.f("lsa.board.leader", kurul.rows.first.map { SKLsaMetin.tam($0.score, dil: AppLocale.paraDili) } ?? "—",
                                      SKM3Bicim.kalan(kesim, simdi: b.date)))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        .accessibilityLabel(String(format: SKLsaMetin.t("lsa.board.leader"), kurul.rows.first.map { SKLsaMetin.tam($0.score, dil: AppLocale.paraDili) } ?? "—", SKM3Bicim.kalanSesli(kesim, simdi: b.date)))   // X347: VoiceOver kısaltmasız süre
                }
            }
        }
    }
}

// MARK: - HAZIRLIK

private struct SKLsaHazirlikKarti: View {
    let vm: SKLsaViewModel

    /// Sunucunun odak piyasaları (`odakBaslatSchema`); ad ve sembol terminalin `markets`inden.
    private var coinler: [(id: String, sembol: String)] {
        let liste = vm.pazarlar.map { ($0.id, $0.symbol) }
        return liste.isEmpty ? ["BTC", "ETH", "SOL", "JUP"].map { ($0, $0 + "USDT") } : liste
    }

    /// Sunucu seansı Fun kaldıracıyla açar (`FUN_KALDIRACI` = standard +0).
    private var kaldirac: Double { SKKlavyeMerdiveni.kaldirac(.standard, 0) }
    private var bataryaGold: Double { max(1, SKKlavyeMerdiveni.bataryaBedeli(.fun, kaldirac: kaldirac).gold.rounded(.down)) }

    var body: some View {
        SKYuzeyKarti(baslik: SKLsaMetin.t("lsa.title"), bilgi: "lfa.focus") {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                if let s = vm.sonuc { SKLsaSonucKarti(seans: s) }

                Text(SKLsaMetin.t("lsa.coin")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                LazyVGrid(columns: [GridItem(.flexible(), spacing: normalizeWidth(6)), GridItem(.flexible())],
                          spacing: normalizeHeight(6)) {
                    ForEach(coinler, id: \.id) { c in
                        SKLsaCoinTusu(coin: c.id, sembol: c.sembol, secili: vm.coin == c.id) { vm.coin = c.id }
                    }
                }

                Text(SKLsaMetin.t("lsa.length")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKLsaService.sureler, id: \.self) { s in
                        SKLsaSureTusu(metin: SKLsaMetin.f("lsa.minutes", s / 60), secili: vm.sureS == s) { vm.sureS = s }
                    }
                }

                VStack(spacing: normalizeHeight(4)) {
                    SKKotasyonSatiri(etiket: SKLsaMetin.t("lsa.stake"),
                                     deger: SKLsaMetin.f("lsa.stake.value", SKSanalDolar.metin(SKLsaSabitleri.stake, dil: AppLocale.paraDili)))
                    SKKotasyonSatiri(etiket: SKLsaMetin.t("lsa.keyboard"),
                                     deger: SKKlavyeMerdiveni.gorunenAd(kademe: .standard, arti: 0) + " · "
                                        + SKKlavyeMerdiveni.kaldiracYazisi(kaldirac, dil: AppLocale.paraDili))
                    SKKotasyonSatiri(etiket: SKLsaMetin.t("lsa.battery"),
                                     deger: SKLsaMetin.f("lsa.battery.value", SKLsaMetin.gold(bataryaGold, dil: AppLocale.paraDili)),
                                     bilgi: "terminal.battery")
                }

                SKAksiyonTusu(etiket: SKLsaMetin.f("lsa.start", vm.coin, vm.sureS / 60),
                              bicim: .birincil, boy: .esnek(asgariYukseklik: 44), acik: !vm.mesgul) {
                    vm.baslat()
                }
                if let u = vm.uyari {
                    SKYuzeyDurumu(metin: uyariMetni(u), renk: .rdlAmber)
                }
            }
        }
    }

    private func uyariMetni(_ u: SKLsaHatasi) -> String {
        u == .bakiyeYok ? SKLsaMetin.f(u.metinAnahtari, SKSanalDolar.metin(SKLsaSabitleri.stake, dil: AppLocale.paraDili)) : u.metin
    }
}

/// Coin seçim kutusu: kod + canlı fiyat (yaprak okur; fiyat yoksa "…").
private struct SKLsaCoinTusu: View {
    let coin: String
    let sembol: String
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(verbatim: coin).rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu).skTekSatir()
                SKTerminalBeslemeOkuyucu(sembol: coin) { d, tik, _ in
                    Text(verbatim: d == .canli ? (tik.map { SKSanalDolar.fiyat($0.price, dil: AppLocale.paraDili) } ?? "…") : "…")
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .rdlTusIcBoslugu(.dugme, 8)
            .padding(.vertical, normalizeHeight(8))
            .background(secili ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                        in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }
}

private struct SKLsaSureTusu: View {
    let metin: String
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            Text(verbatim: metin)
                .rdlYazi(.dugme).monospacedDigit()
                .foregroundStyle(secili ? Color.rdlVurguUstu : Color.rdlVurgu)
                .skTekSatir()
                .frame(maxWidth: .infinity)
                .rdlTusIcBoslugu(.dugme, 6)
                .padding(.vertical, normalizeHeight(8))
                .background(secili ? Color.rdlVurgu : Color.clear,
                            in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                    .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - SONUÇ

/// Biten seans — sayıların hepsi sunucunun `result`ı (Server `focusResult`).
private struct SKLsaSonucKarti: View {
    let seans: SKLsaSeansDTO

    var body: some View {
        if let r = seans.result {
            if r.voidReason != nil {
                SKYuzeyDurumu(metin: SKLsaMetin.t("lsa.result.void"), renk: .rdlAmber)
            } else {
                HStack(alignment: .center, spacing: normalizeWidth(12)) {
                    Text(verbatim: r.grade)
                        .rdlYazi(.ekranDegeri)
                        .foregroundStyle(Color.rdlVurgu)
                        .skTekSatir()
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(SKLsaMetin.f("lsa.result.over", seans.market))
                                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            SKBilgiDugmesi(kimlik: "lfa.grade")
                        }
                        let pnl = r.equityEndP1x / 100 - seans.stakeP1x / 100
                        Text(verbatim: SKSanalDolar.pnl(pnl, dil: AppLocale.paraDili) + " (" + SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(r.pnlPct, tutar: pnl), dil: AppLocale.paraDili) + ")")
                            .rdlYazi(.buyukDeger).monospacedDigit()
                            .foregroundStyle(skParaYonRengi(pnl))
                            .skTekSatir()
                        Text(SKLsaMetin.cogul("lsa.result.line", SKLsaMetin.tam(r.points, dil: AppLocale.paraDili), r.trades, r.wins, r.maxCombo, r.points))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(Color.rdlMetin)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(verbatim: altinSatiri(r))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(Color.rdlVurgu)
                            .skTekSatir()
                    }
                }
                .padding(normalize(8))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
            }
        }
    }

    private func altinSatiri(_ r: SKLsaSonucDTO) -> String {
        let dusus = r.drops.filter { $0.kind != "none" }.count
        let g = SKLsaMetin.f("lsa.result.gold", SKLsaMetin.gold(r.gold, dil: AppLocale.paraDili))
        guard dusus > 0 else { return g }
        return g + " · " + (dusus == 1 ? SKLsaMetin.t("lsa.result.drop") : SKLsaMetin.f("lsa.result.drops", dusus))
    }
}

// MARK: - SEANS

private struct SKLsaSeansKarti: View {
    let vm: SKLsaViewModel

    var body: some View {
        if let s = vm.seans {
            let pazar = vm.pazarlar.first { $0.id == s.market }
            SKTerminalBeslemeOkuyucu(sembol: s.market) { d, tik, _ in
                let simdi = Date()
                let fiyat = d == .canli ? tik?.price : nil
                let isaret = fiyat.flatMap { f in
                    vm.pozisyon.map { SKPerpsKotasyon.isaretle(Self.cekirdek($0), fiyat: f, simdiMs: simdi.timeIntervalSince1970 * 1000) }
                }
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ust(s, pazar: pazar, d: d, fiyat: fiyat, isaret: isaret, simdi: simdi)
                    grafik(s)
                    eylemler(d)
                    durumSatiri(fiyat: fiyat, isaret: isaret, simdi: simdi)
                    SKLsaGucler(vm: vm)
                    SKLsaDefter(defter: vm.defter)
                }
            }
            .padding(RDLOlcu.kartIcBosluk)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
        }
    }

    /// Terminal pozisyon kartının çekirdek kurulumu (`SKPozisyonKarti.cekirdek`, OKUNUR) — önizleme.
    static func cekirdek(_ p: SKPozisyonDTO) -> SKAcikPozisyon {
        SKAcikPozisyon(
            yon: SKYon(rawValue: p.side) ?? .long, marj: p.marginUsd,
            buyukluk: p.sizeUsd, miktar: p.qty, girisFiyati: p.entryPrice,
            teminat: p.collateralUsd,
            acilisMs: (SKZamanYazisi.tarih(p.openedAt)?.timeIntervalSince1970 ?? 0) * 1000,
            kapanisUcretiBps: p.feeSnapshot.closeFeeBps,
            odunçYuzdeSaatlik: p.feeSnapshot.borrowPctPerHour,
            kaymaBps: p.feeSnapshot.slippageBps,
            tp: p.tp, sl: p.sl, trailPct: p.trailPct,
            trailCapasi: p.trailAnchor ?? p.entryPrice)
    }

    // ── Üst: halka saat · coin · fiyat │ SESSION · FOCUS COMBO · POINTS ──

    @ViewBuilder
    private func ust(_ s: SKLsaSeansDTO, pazar: SKPazarDTO?, d: SKBeslemeDurumu, fiyat: Double?,
                     isaret: SKPozisyonIsareti?, simdi: Date) -> some View {
        let toplam = Double(s.durationS)
        let kalan = max(0, (vm.bitis ?? simdi).timeIntervalSince(simdi))
        let ozSermaye = vm.ozSermaye(isaret: isaret)
        let seansPnl = ozSermaye.map { $0 - s.stakeP1x / 100 }
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(12)) {
                ZStack {
                    Circle().stroke(Color.rdlCizgi, lineWidth: normalize(4))
                    Circle()
                        .trim(from: 0, to: toplam > 0 ? kalan / toplam : 0)
                        .stroke(kalan < 10 ? Color.rdlZarar : Color.rdlVurgu,
                                style: StrokeStyle(lineWidth: normalize(4), lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(verbatim: SKLsaMetin.saat(kalan))
                        .rdlYazi(.satirMetni).bold().monospacedDigit()
                        .foregroundStyle(Color.rdlMetin)
                }
                .frame(width: normalize(58), height: normalize(58))
                .onChange(of: Int(kalan.rounded(.up))) { _, sn in vm.saniye(sn) }
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    HStack(spacing: normalizeWidth(6)) {
                        // Blok 328: coin adı rolden önce kelime düzeyinde büyür (TR «BITCOIN»).
                        RDLBuyukMetin(SKLsaMetin.f("lsa.lockedOn", pazar?.name ?? s.market))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        SKCanliRozeti(durum: d)
                    }
                    Text(verbatim: fiyat.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "…")
                        .rdlYazi(.ekranDegeri).monospacedDigit()
                        .foregroundStyle(Color.rdlVurgu)
                        .skTekSatir()
                }
                Spacer(minLength: 0)
            }
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                sutun(SKLsaMetin.t("lsa.session"), bilgi: nil,
                      deger: seansPnl.map { SKSanalDolar.pnl($0, dil: AppLocale.paraDili) } ?? "—",
                      renk: seansPnl.map(skParaYonRengi) ?? .rdlSoluk,
                      alt: ozSermaye.map { SKSanalDolar.metin($0, dil: AppLocale.paraDili) } ?? "—")
                sutun(SKLsaMetin.t("lsa.combo"), bilgi: "lfa.focus",
                      deger: SKSayi.carpan(Double(vm.kombo), dil: AppLocale.paraDili), renk: .rdlVurgu,
                      alt: SKLsaMetin.f("lsa.combo.next", SKSayi.sayi(SKLfk.komboCarpani(Double(vm.kombo + 1)), hane: 1, dil: AppLocale.paraDili)))
                sutun(SKLsaMetin.t("lsa.points"), bilgi: "lfa.drops",
                      deger: SKLsaMetin.tam(vm.puan, dil: AppLocale.paraDili), renk: .rdlVurgu,
                      alt: SKLsaMetin.f("lsa.drop.next", Int((vm.siradakiDususSansi * 100).rounded())))
            }
        }
    }

    /// Üç sütun aynı hizada: etiket satırı ⓘ taşımaz (dar sütunda etiketi
    /// kırpıyordu, ⓘ'siz sütun yukarı kayıyordu); ⓘ değerin yanında.
    private func sutun(_ etiket: String, bilgi: String?, deger: String, renk: Color, alt: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: deger).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(renk).skTekSatir()
                if let bilgi { SKBilgiDugmesi(kimlik: bilgi) }
            }
            Text(verbatim: alt).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // ── Grafik + afiş ────────────────────────────────────────────────────

    private func grafik(_ s: SKLsaSeansDTO) -> some View {
        var cizgiler: [SKFiyatCizgisi] = []
        if let p = vm.pozisyon {
            cizgiler.append(SKFiyatCizgisi(id: "lsa.entry", fiyat: p.entryPrice, renkHex: SKTemaHex.amber, stil: .duz, baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"), olcegeGirer: false))
            cizgiler.append(SKFiyatCizgisi(id: "lsa.liq", fiyat: p.liqPrice, renkHex: SKTemaHex.zarar, stil: .kesik, baslik: AppLocale.t("sk.m3.piyasa.grafik.liq", value: "LIQ"), olcegeGirer: false))
        }
        return SKFiyatGrafigi(sembol: s.market, cizgiler: cizgiler)
            .overlay(alignment: .top) {
                if let a = vm.afis {
                    RDLCarpanliMetin(a.metin)   // "ODAK KOMBOSU 3x": kasa x'i büyütmez
                        .rdlYazi(.tus)
                        .foregroundStyle(a.renk)
                        .skTekSatir()
                        .padding(.top, normalizeHeight(8))
                        .id(a.id)
                        .transition(.scale(scale: 1.25).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
            .animation(RDLMotion.honest(RDLMotion.state), value: vm.afis)
    }

    // ── ↑ LONG · CLOSE · ↓ SHORT ─────────────────────────────────────────

    private func eylemler(_ d: SKBeslemeDurumu) -> some View {
        let taraf = vm.pozisyon?.side
        return HStack(spacing: normalizeWidth(8)) {
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.long"), ikon: .ustte("arrow.up"), renk: .rdlVeri,
                          boy: .esnek(asgariYukseklik: 64), acik: d == .canli && !vm.mesgul,
                          secili: taraf == "long") { vm.eylem(.long) }
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.poz.kapat"), renk: .rdlVurgu,
                          boy: .esnek(asgariYukseklik: 64),
                          acik: d == .canli && vm.pozisyon != nil && !vm.mesgul) { vm.eylem(.kapat) }
            SKAksiyonTusu(etiket: AppLocale.t("sk.terminal.short"), ikon: .ustte("arrow.down"), renk: .rdlZarar,
                          boy: .esnek(asgariYukseklik: 64), acik: d == .canli && !vm.mesgul,
                          secili: taraf == "short") { vm.eylem(.short) }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { vm.eylemAlani = $0 }
    }

    // ── Durum satırı + rozetler ──────────────────────────────────────────

    @ViewBuilder
    private func durumSatiri(fiyat: Double?, isaret: SKPozisyonIsareti?, simdi: Date) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                Text(verbatim: pozisyonMetni(isaret))
                    .rdlYazi(.satirMetni).monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if vm.kilitAcik(simdi) {
                    SKRozet(metin: SKLsaMetin.t("lsa.lockOn"), renk: .rdlVeri, bicim: .cerceve)
                }
                if vm.sansKurulu {
                    SKRozet(metin: SKLsaMetin.t("lsa.lucky"), renk: .rdlVeri, bicim: .cerceve)
                }
                SKLsaBitirTusu(vm: vm)
            }
            if vm.kapaniyor {
                SKYuzeyDurumu(metin: SKLsaMetin.t("lsa.settling"), renk: .rdlAmber)
            } else if vm.bitiyor {
                SKYuzeyDurumu(metin: SKLsaMetin.t("lsa.ending"), renk: .rdlSoluk)
            } else if let h = vm.bitisHatasi, let s = vm.seans {
                SKYuzeyDurumu(metin: bitisHatasiMetni(h, pazar: s.market), renk: .rdlAmber)
            } else if let u = vm.uyari {
                SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
            }
        }
    }

    /// Erken bitiş düşmedi: seansın hâlâ sürdüğünü söyleyen tek satır.
    private func bitisHatasiMetni(_ h: SKLsaHatasi, pazar: String) -> String {
        switch h {
        case .fiyatYok: return SKLsaMetin.f("lsa.end.offline", pazar)
        case .ulasilamadi: return SKLsaMetin.t("lsa.end.network")
        default: return h.metin
        }
    }

    private func pozisyonMetni(_ m: SKPozisyonIsareti?) -> String {
        guard let s = vm.seans else { return "" }
        if let p = vm.pozisyon {
            let taraf = AppLocale.t(p.side == "long" ? "sk.terminal.long" : "sk.terminal.short")
            return SKLsaMetin.f("lsa.position", taraf, SKSanalDolar.metin(p.sizeUsd, dil: AppLocale.paraDili), SKSanalDolar.fiyat(p.entryPrice, dil: AppLocale.paraDili),
                                m.map { SKSanalDolar.pnl($0.pnlNet, dil: AppLocale.paraDili) } ?? "—",
                                SKSanalDolar.fiyat(p.liqPrice, dil: AppLocale.paraDili))
        }
        // Seansa donmuş kaldıraç sunucudan (`OdakSeansi.leverage`); eski sunucu → Fun (Standard +0).
        return SKLsaMetin.f("lsa.flat", SKKlavyeMerdiveni.kaldiracYazisi(s.leverage ?? SKKlavyeMerdiveni.kaldirac(.standard, 0), dil: AppLocale.paraDili),
                            SKSanalDolar.metin(s.bankrollP1x / 100, dil: AppLocale.paraDili))
    }
}

// MARK: - END SESSION (prototip durum satırının sonu)

/// Kutulu küçük tuş: seansı vadeden önce bitirir (onay yok — prototip tek
/// basış). Erken bitiş düşmediyse aynı yerde YENİDEN DENE olur. Canlı
/// fiyat beslemesine bakmaz: fiyatın yetip yetmediğine sunucu karar verir.
private struct SKLsaBitirTusu: View {
    let vm: SKLsaViewModel

    var body: some View {
        let yeniden = vm.bitisHatasi != nil
        // Akışkan: bir istek sürerken ya da vade kapanışı sunucudayken (o
        // satır "Time is up · the server is closing" yazar); kendiliğinden açılır.
        let isleniyor = vm.mesgul || vm.kapaniyor
        Button {
            hapticFeedback(style: .light)
            vm.erkenBitir()
        } label: {
            Text(SKLsaMetin.t(yeniden ? "lsa.end.retry" : "lsa.end"))
                .rdlYazi(.dugme)
                .foregroundStyle(yeniden ? Color.rdlAmber : Color.rdlSoluk)
                .skTekSatir()
                .rdlTusIcBoslugu(.dugme, 8)
                .padding(.vertical, normalizeHeight(4))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                    .stroke(yeniden ? Color.rdlAmber : Color.rdlCizgi, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isleniyor ? 0.45 : 1)
        .disabled(isleniyor)
        .accessibilityLabel(Text(SKLsaMetin.t(yeniden ? "lsa.end.retry" : "lsa.end")))
    }
}

// MARK: - ITEM POWERS · ONCE PER SESSION

private struct SKLsaGucler: View {
    let vm: SKLsaViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(SKLsaMetin.t("lsa.powers")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "lfa.powers")
            }
            HStack(spacing: normalizeWidth(6)) {
                ForEach(0..<3, id: \.self) { yuva in
                    yuvaTusu(yuva, esya: yuva < vm.esyalar.count ? vm.esyalar[yuva] : nil)
                }
            }
        }
    }

    private func yuvaTusu(_ yuva: Int, esya: SKLsaEsyaDTO?) -> some View {
        let harcandi = esya.map { e in vm.seans?.powers.contains { $0.itemId == e.id } ?? false } ?? false
        let kullanilir = (esya?.odakGucu ?? false) && !harcandi
        return Button {
            guard let esya else { return }
            hapticFeedback(style: .light)
            vm.gucKullan(esya)
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(verbatim: "\(yuva + 1) · " + (esya.map(SKLsaMetin.gucAdi) ?? SKLsaMetin.t("lsa.power.empty")))
                    .rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu).skTekSatir()
                Text(verbatim: esya.map { $0.odakGucu ? SKLsaMetin.esyaAdi($0) : SKLsaMetin.t("lsa.power.reflexOnly") } ?? "—")
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .rdlTusIcBoslugu(.dugme, 6)
            .padding(.vertical, normalizeHeight(6))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(kullanilir ? Color.rdlVurgu.opacity(0.6) : Color.rdlCizgi, lineWidth: 1))
            .opacity(kullanilir ? 1 : 0.45)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(esya == nil || harcandi || vm.mesgul)
    }
}

// MARK: - Kapanış defteri

private struct SKLsaDefter: View {
    let defter: [SKLsaDefterSatiri]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // Kuralın kendisi (prototip boş defterde yazar): kombo nasıl büyür,
            // nasıl kırılır — defterin açıklaması, boş-durum değil; hep üstte.
            Text(SKLsaMetin.t("lsa.log.empty"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            ForEach(defter) { l in
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: sol(l)).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: SKSanalDolar.pnl(l.pnlNet, dil: AppLocale.paraDili) + (l.puan > 0 ? " · +" + SKLsaMetin.tam(l.puan, dil: AppLocale.paraDili) : ""))
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(skParaYonRengi(l.pnlNet))
                        .skTekSatir()
                }
            }
        }
    }

    private func sol(_ l: SKLsaDefterSatiri) -> String {
        let taraf = AppLocale.t(l.long ? "sk.terminal.long" : "sk.terminal.short")
        if l.kazanc { return SKLsaMetin.f("lsa.log.win", taraf, l.kombo) }
        return SKLsaMetin.f(l.korundu ? "lsa.log.kept" : "lsa.log.broken", taraf)
    }
}
