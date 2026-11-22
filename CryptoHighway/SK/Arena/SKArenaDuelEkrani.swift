//
//  SKArenaDuelEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA düellosu (I5-d)
//
//  ═══ YERLEŞİM (prototip `ArenaDuel.tsx`, telefon tek sütun) ══════════════
//    BAŞLIK    PvP Arena · ELO ligi · bugünün kurulu · DUEL / BATTLE ROYALE
//    HAZIRLIK  (sonuç kartı) · NEW DUEL · piyasa (sunucu rotasyonu) · süre
//              1/3/5 dk · bakiye · batarya · FIND AN OPPONENT · kurallar
//    KUYRUK    gerçek bekleme · gerçek pencere · aynı süreyi bekleyen GERÇEK
//              sayı · LEAVE THE QUEUE
//    DÜELLO    halka saat + piyasa + fiyat │ pes et · iki PnL çubuğu ·
//              grafik · ↑ LONG · CLOSE · ↓ SHORT · durum satırı · VS perdesi
//    LİG       <LİG> LEAGUE · AROUND YOU (sunucunun gerçek dereceli komşuları;
//              yoksa yalnız YOU satırı — M0 `IRON LEAGUE · AROUND YOU`)
//    GEÇMİŞ    YOUR DUELS (sunucunun satırları)
//
//  Kadans: `SKTerminalBeslemeOkuyucu`nun `.periodic` 1 s'si (fiyat, saat);
//  equity sunucu tikiyle (≤ 1/s) okunur. `TimelineView(.animation)` YOK.
//

import SwiftUI

struct SKArenaDuelEkrani: View {
    @State private var vm = SKArenaViewModel.ortak
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            switch vm.baglanti {
            case .hazir:
                SKArenaBaslik(sekme: .duello, derece: vm.derece, kurul: vm.kurul,
                              duelloSuruyor: vm.duello != nil)
                if vm.duello != nil {
                    SKArenaDuelloKarti(vm: vm)
                } else {
                    if let s = vm.sonuc { SKArenaDuelloSonucKarti(vm: vm, d: s) }
                    if vm.kuyruk != nil {
                        SKArenaKuyrukKarti(vm: vm)
                    } else {
                        SKArenaHazirlikKarti(vm: vm)
                    }
                    SKArenaKurallarKarti()
                    if let l = vm.ligCevresi { SKArenaLigKarti(lig: l) }
                }
                SKArenaDuelloGecmisi(gecmis: vm.gecmis)
            case .offline, .bilinmiyor:
                SKYuzeyKarti(baslik: "PVP", dilAnahtari: "sk.cip.pvp", bilgi: "arena.duel") {
                    SKYuzeyDurumu(metin: vm.hesap ? SKM3KokDurumu.hesap.metin : (vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                    if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .arenaDuel) }   // KARAR 167 (2) · #231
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

// MARK: - HAZIRLIK

private struct SKArenaHazirlikKarti: View {
    let vm: SKArenaViewModel

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.duel.new"), bilgi: "arena.duel") {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                SKTerminalBeslemeOkuyucu(sembol: vm.piyasa) { d, tik, _ in
                    HStack(spacing: normalizeWidth(8)) {
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            Text(SKArenaMetin.t("arena.market")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            HStack(spacing: normalizeWidth(6)) {
                                Text(verbatim: vm.piyasa).rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu).skTekSatir()
                                Text(verbatim: d == .canli ? (tik.map { SKSanalDolar.fiyat($0.price, dil: AppLocale.paraDili) } ?? "…") : "…")
                                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                                SKCanliRozeti(durum: d)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                }
                Text(SKArenaMetin.t("arena.length")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(SKArenaService.sureler, id: \.self) { s in
                        SKArenaSureTusu(sureS: s, secili: vm.sureS == s) { vm.sureS = s }
                    }
                }
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    satir(SKArenaMetin.t("arena.stake"), SKArenaMetin.f("arena.stake.value", SKSanalDolar.metin(SKArenaSabitleri.bakiye, dil: AppLocale.paraDili)))
                    satir(SKArenaMetin.t("arena.battery"), SKArenaMetin.t("arena.battery.value"))
                }
                SKAksiyonTusu(etiket: SKArenaMetin.f("arena.find", vm.piyasa, vm.sureS / 60),
                              bicim: .birincil, boy: .esnek(asgariYukseklik: 48),
                              acik: !vm.mesgul) { vm.rakipBul() }
                if let u = vm.uyari {
                    SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                }
                Text(SKArenaMetin.t("arena.duel.hint"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
        }
    }

    private func satir(_ sol: String, _ sag: String) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: sol).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: sag).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
        }
    }
}

struct SKArenaSureTusu: View {
    let sureS: Int
    let secili: Bool
    let sec: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            sec()
        } label: {
            Text(verbatim: SKArenaMetin.f("arena.minutes", sureS / 60))
                .rdlYazi(.dugme).monospacedDigit()
                .foregroundStyle(secili ? Color.rdlVurguUstu : Color.rdlVurgu)
                .skTekSatir()
                .frame(maxWidth: .infinity)
                .rdlTusIcBoslugu(.dugme, 6)
                .background(secili ? Color.rdlVurgu : Color.clear,
                            in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
                .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                    .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - KUYRUK (bot yok: gerçek sayı, gerçek bekleme)

private struct SKArenaKuyrukKarti: View {
    let vm: SKArenaViewModel

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.queue.title"), bilgi: "arena.duel",
                     rozet: SKRozet(metin: SKArenaMetin.t("arena.queue.badge"), renk: .rdlVurgu, nokta: true)) {
            // X347b (denetim tur 9 delta 7): «expires» sayacı KENDİ geri sayım takviminde (yaprak); eskiden bütün kuyruk kartı
            // (sütunlar, tuş, uyarı) o takvimin kapanışındaydı. «waited» zaten kendi saniyelik yaprağında.
            let q = vm.kuyruk
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(verbatim: SKArenaMetin.f("arena.queue.line", q?.market ?? vm.piyasa, (q?.durationS ?? vm.sureS) / 60))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                HStack(alignment: .top, spacing: normalizeWidth(8)) {
                    // X347: «waited» GEÇEN süredir ve saniye basar; kartın geri sayım takviminde (kuyruk 10 dk:
                    // ilk 5 dakikada 10 sn'lik tik) onar onar atlıyordu. Kendi saniyelik yaprağında (bitişsiz
                    // takvim = geçen süre sayaçlarının kuralı); kartın geri kalanı takvimsiz (X347b).
                    SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                        sutun(SKArenaMetin.t("arena.queue.waited"), SKM3Bicim.sure(TimeInterval(vm.beklenen(an.date))))
                    }
                    sutun(SKArenaMetin.t("arena.queue.window"),
                          q?.windowElo.map { "±" + SKArenaBicim.tam($0, dil: AppLocale.paraDili) } ?? "—")
                    sutun(SKArenaMetin.t("arena.queue.waiting"), q?.queued.map { SKArenaBicim.tam($0, dil: AppLocale.paraDili) } ?? "—")
                }
                if let son = SKM3Istemci.an(q?.expiresAt) {
                    SKSayacTakvimi(.countdown(deadline: son)) { ctx in
                        Text(verbatim: SKArenaMetin.f("arena.queue.expires", SKM3Bicim.geriSayim(son.timeIntervalSince(ctx.date))))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                            .accessibilityLabel(String(format: SKArenaMetin.t("arena.queue.expires"), SKM3Bicim.geriSayimSesli(son.timeIntervalSince(ctx.date))))
                    }
                }
                Text(SKArenaMetin.t("arena.queue.honest"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKAksiyonTusu(etiket: SKArenaMetin.t("arena.queue.leave"), renk: .rdlSoluk,
                              boy: .esnek(asgariYukseklik: 44), acik: !vm.mesgul) { vm.kuyruktanCik() }
                if let u = vm.uyari {
                    SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                }
            }
        }
    }

    private func sutun(_ etiket: String, _ deger: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: deger).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - DÜELLO

private struct SKArenaDuelloKarti: View {
    let vm: SKArenaViewModel

    var body: some View {
        if let d = vm.duello {
            SKTerminalBeslemeOkuyucu(sembol: d.market) { durum, tik, _ in
                let simdi = Date()
                let fiyat = durum == .canli ? tik?.price : nil
                let kalan = max(0, (vm.bitis ?? simdi).timeIntervalSince(simdi))
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ust(d, durum: durum, fiyat: fiyat, kalan: kalan, simdi: simdi)
                    cubuklar(d)
                    SKFiyatGrafigi(sembol: d.market, cizgiler: cizgiler(d))
                        .overlay(alignment: .top) { afis }
                        .animation(RDLMotion.honest(RDLMotion.state), value: vm.afis)
                    SKArenaTuslari(taraf: d.you.position?.side,
                                   acik: durum == .canli && !vm.mesgul && !vm.girisSuruyor && kalan > 0) { vm.eylem($0) }
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { vm.eylemAlani = $0 }
                    Text(verbatim: SKArenaPozisyonMetni.metin(d.you.position, nakit: d.you.cashUsd))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    durumSatiri(d)
                }
                .overlay { if vm.girisSuruyor { SKArenaVsPerdesi(d: d) } }
            }
            .padding(RDLOlcu.kartIcBosluk)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
        }
    }

    private func ust(_ d: SKArenaDuelloDTO, durum: SKBeslemeDurumu, fiyat: Double?, kalan: TimeInterval, simdi: Date) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            SKArenaHalka(kalan: kalan, toplam: Double(d.durationS))
                .onChange(of: Int(kalan.rounded(.up))) { _, sn in vm.saniye(sn) }
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(SKArenaMetin.f("arena.duel.live", d.durationS / 60, d.market))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKCanliRozeti(durum: durum)
                }
                Text(verbatim: fiyat.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "…")
                    .rdlYazi(.ekranDegeri).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                Button {
                    hapticFeedback(style: .rigid)
                    vm.pesEt()
                } label: {
                    Text(verbatim: pesMetni(simdi))
                        .rdlYazi(.satirMetni)
                        .underline()
                        .foregroundStyle(vm.pesKurulu(simdi) || vm.pesHatasi != nil ? Color.rdlZarar : Color.rdlSoluk)
                        .skTekSatir()
                }
                .buttonStyle(.plain)
                SKBilgiDugmesi(kimlik: "arena.duel")
            }
        }
    }

    private func pesMetni(_ simdi: Date) -> String {
        if vm.pesHatasi != nil { return SKArenaMetin.t("arena.forfeit.retry") }
        return vm.pesKurulu(simdi) ? SKArenaMetin.t("arena.forfeit.armed") : SKArenaMetin.t("arena.forfeit")
    }

    private func cubuklar(_ d: SKArenaDuelloDTO) -> some View {
        let sen = d.you.pnlPct
        let o = d.them.pnlPct
        let olcek = max(0.5, abs(sen ?? 0), abs(o ?? 0))
        let bant = SKArenaSabitleri.beraberlikBandiYuzde
        return VStack(spacing: normalizeHeight(8)) {
            SKArenaPnlCubugu(etiket: SKArenaMetin.f("arena.you", d.you.handle, SKArenaBicim.tam(d.you.elo, dil: AppLocale.paraDili)),
                             yuzde: sen, olcek: olcek, sen: true,
                             onde: (sen ?? 0) > (o ?? 0) + bant)
            SKArenaPnlCubugu(etiket: SKArenaMetin.f("arena.them", d.them.handle, SKArenaBicim.tam(d.them.elo, dil: AppLocale.paraDili))
                             + (d.them.hasPosition ? " · " + SKArenaMetin.t("arena.them.inPosition") : ""),
                             yuzde: o, olcek: olcek, sen: false,
                             onde: (o ?? 0) > (sen ?? 0) + bant)
        }
    }

    private func cizgiler(_ d: SKArenaDuelloDTO) -> [SKFiyatCizgisi] {
        guard let p = d.you.position else { return [] }
        return [
            SKFiyatCizgisi(id: "arena.entry", fiyat: p.entryPrice, renkHex: SKTemaHex.amber, stil: .duz, baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"), olcegeGirer: false),
            SKFiyatCizgisi(id: "arena.liq", fiyat: p.liqPrice, renkHex: SKTemaHex.zarar, stil: .kesik, baslik: AppLocale.t("sk.m3.piyasa.grafik.liq", value: "LIQ"), olcegeGirer: false),
        ]
    }

    @ViewBuilder
    private var afis: some View {
        if let a = vm.afis {
            Text(verbatim: a.metin)
                .rdlYazi(.tus)
                .foregroundStyle(a.renk)
                .skTekSatir()
                .padding(.top, normalizeHeight(8))
                .id(a.id)
                .transition(.scale(scale: 1.25).combined(with: .opacity))
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func durumSatiri(_ d: SKArenaDuelloDTO) -> some View {
        if vm.kapaniyor {
            SKYuzeyDurumu(metin: SKArenaMetin.t("arena.duel.settling"), renk: .rdlAmber)
        } else if let h = vm.pesHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: .rdlAmber)
        } else if !d.live {
            SKYuzeyDurumu(metin: SKArenaMetin.f("arena.duel.offline", d.market), renk: .rdlAmber)
        } else if let u = vm.uyari {
            SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
        }
    }
}

/// VS perdesi (prototip `intro`, 2,4 s): iki gerçek oyuncu, ELO'larıyla.
private struct SKArenaVsPerdesi: View {
    let d: SKArenaDuelloDTO

    var body: some View {
        HStack(spacing: normalizeWidth(16)) {
            taraf(d.you.handle, elo: d.you.elo)
            Text(verbatim: "VS").rdlYazi(.ekranDegeri).foregroundStyle(Color.rdlZarar).skTekSatir()
            taraf(d.them.handle, elo: d.them.elo)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .transition(.opacity)
    }

    private func taraf(_ ad: String, elo: Int) -> some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(verbatim: ad).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlVurgu).skTekSatir()
            Text(verbatim: SKArenaBicim.tam(elo, dil: AppLocale.paraDili)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - SONUÇ (sunucunun `result`ı; VOID = iade satırı)

private struct SKArenaDuelloSonucKarti: View {
    let vm: SKArenaViewModel
    let d: SKArenaDuelloDTO

    var body: some View {
        VStack(spacing: normalizeHeight(6)) {
            if d.status == "VOID" {
                Text(SKArenaMetin.t("arena.result.void.title"))
                    .rdlYazi(.ekranDegeri).foregroundStyle(Color.rdlAmber).skTekSatir()
                SKYuzeyDurumu(metin: SKArenaMetin.t("arena.result.void"), renk: .rdlAmber)
            } else if let r = d.result {
                Text(verbatim: baslik(r))
                    .rdlYazi(.ekranDegeri)
                    .foregroundStyle(renk(r))
                    .skTekSatir()
                Text(verbatim: SKArenaMetin.f("arena.result.pct", SKArenaBicim.yuzde(d.you.pnlPct, dil: AppLocale.paraDili),
                                              d.them.handle, SKArenaBicim.yuzde(d.them.pnlPct, dil: AppLocale.paraDili)))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                HStack(spacing: normalizeWidth(4)) {
                    Text(verbatim: SKArenaMetin.f("arena.result.elo", SKArenaBicim.tam(d.you.elo - r.eloDelta, dil: AppLocale.paraDili),
                                                  SKArenaBicim.tam(d.you.elo, dil: AppLocale.paraDili), SKArenaBicim.fark(r.eloDelta)))
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(r.eloDelta >= 0 ? Color.rdlVeri : Color.rdlZarar).skTekSatir()
                    SKBilgiDugmesi(kimlik: "arena.elo")
                }
                HStack(spacing: normalizeWidth(4)) {
                    Text(verbatim: SKArenaMetin.cogul("arena.result.rewards", SKArenaBicim.gold(r.gold, dil: AppLocale.paraDili), SKArenaBicim.tam(r.points, dil: AppLocale.paraDili), r.points))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                    SKBilgiDugmesi(kimlik: "arena.rewards")
                }
            }
            // REMATCH = Server `rovans`: bu düellonun piyasası + süresi, seçili süre değil.
            SKAksiyonTusu(etiket: SKArenaMetin.f("arena.rematch", d.market, d.durationS / 60),
                          renk: .rdlVurgu, boy: .esnek(asgariYukseklik: 44), acik: !vm.mesgul) {
                vm.sonucuKapat()
                vm.rovans(d.id)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(RDLOlcu.kartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
    }

    private func baslik(_ r: SKArenaSonucDTO) -> String {
        if r.forfeit { return SKArenaMetin.t(r.forfeitedByYou ? "arena.result.forfeit" : "arena.result.win") }
        switch r.outcome {
        case "win": return SKArenaMetin.t("arena.result.win")
        case "draw": return SKArenaMetin.t("arena.result.draw")
        default: return SKArenaMetin.t("arena.result.loss")
        }
    }

    private func renk(_ r: SKArenaSonucDTO) -> Color {
        switch r.outcome {
        case "win": return .rdlVeri
        case "draw": return .rdlAmber
        default: return .rdlZarar
        }
    }
}

// MARK: - LEAGUE · AROUND YOU (Server `ligCevresi`; prototip `ArenaDuel.tsx` aside)

private struct SKArenaLigKarti: View {
    let lig: SKArenaLigCevresiDTO

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.f("arena.league.around", SKArenaMetin.lig(lig.you.league.id).buyukHarf(.kod)),
                     bilgi: "arena.elo") {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                if lig.rows.isEmpty {
                    // Komşu yok: dürüst boş — yalnız sen (bot üretilmez).
                    satir(ad: nil, elo: lig.you.elo, sen: true)
                } else {
                    ForEach(lig.rows) { r in satir(ad: r.handle, elo: r.elo, sen: r.you) }
                }
            }
        }
    }

    private func satir(ad: String?, elo: Int, sen: Bool) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: sen ? SKArenaMetin.t("arena.league.you") : (ad ?? ""))
                .rdlYazi(.satirMetni).fontWeight(sen ? .bold : .regular)
                .foregroundStyle(sen ? Color.rdlVurgu : Color.rdlSoluk).skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: SKArenaBicim.tam(elo, dil: AppLocale.paraDili))
                .rdlYazi(.satirMetni).monospacedDigit().fontWeight(sen ? .bold : .regular)
                .foregroundStyle(sen ? Color.rdlVurgu : Color.rdlSoluk).skTekSatir()
        }
        .padding(.horizontal, normalizeWidth(6))
        .padding(.vertical, normalizeHeight(2))
        .background(sen ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                    in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
            .stroke(sen ? Color.rdlVurgu : Color.clear, lineWidth: 1))
    }
}

// MARK: - KURALLAR + GEÇMİŞ

private struct SKArenaKurallarKarti: View {
    private func kural(_ anahtar: String) -> some View {
        Text(verbatim: "· " + SKArenaMetin.t(anahtar))
            .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
    }

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.rules.title"), bilgi: "arena.duel") {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                kural("arena.rules.1")
                kural("arena.rules.2")
                kural("arena.rules.3")
                kural("arena.rules.4")
            }
        }
    }
}

private struct SKArenaDuelloGecmisi: View {
    let gecmis: [SKArenaDuelloGecmisiDTO]

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.history.duels"), bilgi: "arena.elo") {
            if gecmis.isEmpty {
                SKYuzeyDurumu(metin: SKArenaMetin.t("arena.history.duels.empty"))
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(gecmis.prefix(6)) { g in
                        HStack(spacing: normalizeWidth(8)) {
                            Text(verbatim: etiket(g))
                                .rdlYazi(.satirMetni).bold()
                                .foregroundStyle(renk(g)).skTekSatir()
                                .frame(width: normalizeWidth(44), alignment: .leading)
                            Text(verbatim: "\(g.market) · \(SKArenaBicim.yuzde(g.youPct, dil: AppLocale.paraDili))")
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Spacer(minLength: 0)
                            if let r = g.result {
                                Text(verbatim: SKArenaBicim.fark(r.eloDelta))
                                    .rdlYazi(.satirMetni).monospacedDigit()
                                    .foregroundStyle(r.eloDelta >= 0 ? Color.rdlVeri : Color.rdlZarar).skTekSatir()
                            }
                        }
                    }
                }
            }
        }
    }

    private func etiket(_ g: SKArenaDuelloGecmisiDTO) -> String {
        guard let r = g.result else { return SKArenaMetin.t("arena.history.void") }
        switch r.outcome {
        case "win": return SKArenaMetin.t("arena.history.win")
        case "draw": return SKArenaMetin.t("arena.history.draw")
        default: return SKArenaMetin.t("arena.history.loss")
        }
    }

    private func renk(_ g: SKArenaDuelloGecmisiDTO) -> Color {
        switch g.result?.outcome {
        case "win": return .rdlVeri
        case "draw": return .rdlAmber
        case "loss": return .rdlZarar
        default: return .rdlSoluk
        }
    }
}
