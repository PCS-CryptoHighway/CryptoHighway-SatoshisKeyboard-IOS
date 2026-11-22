//
//  SKArenaRoyaleEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA royale'si (I5-d)
//
//  ═══ YERLEŞİM (prototip `ArenaRoyale.tsx`, telefon tek sütun) ════════════
//    BAŞLIK  PvP Arena · ELO ligi · kurul · DUEL / BATTLE ROYALE
//    LOBİ    BATTLE ROYALE · <piyasa> · 20 PLAYERS · "starts in" + GERÇEK geri
//            sayım · GERÇEK koltuk sayısı · 20 koltuk ızgarası (dolu = gerçek
//            oyuncu, boş = "open seat") · JOIN / YOU HAVE A SEAT + LEAVE
//    CANLI   halka (sonraki elenme) · piyasa + fiyat │ YOUR PLACE · afiş ·
//            grafik · ↑ LONG · CLOSE · ↓ SHORT · durum · STANDINGS
//    SONUÇ   yer · kazanan · gold · puan · kozmetik nadirlik (kaydedildi)
//    İPTAL   < 2 gerçek koltuk → CANCELLED · iade satırı (bankrol + batarya)
//    ÖDÜLLER + YOUR ROYALES
//

import SwiftUI

struct SKArenaRoyaleEkrani: View {
    @State private var vm = SKArenaRoyaleViewModel.ortak
    @State private var duello = SKArenaViewModel.ortak
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            switch vm.baglanti {
            case .hazir:
                SKArenaBaslik(sekme: .royale, derece: duello.derece, kurul: duello.kurul,
                              royaleSuruyor: vm.royale?.status == "LIVE")
                if let r = vm.royale, r.status == "LIVE" || r.status == "DONE" {
                    SKArenaRoyaleCanliKarti(vm: vm, r: r)
                } else if let r = vm.royale, r.status == "CANCELLED" {
                    SKArenaRoyaleIptalKarti(vm: vm, r: r)
                } else {
                    SKArenaLobiKarti(vm: vm)
                }
                SKArenaOdullerKarti()
                SKArenaRoyaleGecmisi(gecmis: vm.gecmis)
            case .offline, .bilinmiyor:
                SKYuzeyKarti(baslik: "PVP ROYALE", dilAnahtari: "sk.cekmece.pvp.royale", bilgi: "arena.royale") {
                    SKYuzeyDurumu(metin: vm.hesap ? SKM3KokDurumu.hesap.metin : (vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                    if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .arenaRoyale) }   // KARAR 167 (2) · #231
                }
            }
        }
        .padding(normalize(12))
        .padding(.bottom, AltSeritAcikligi.pay)
        .onAppear {
            vm.ac()
            // Başlığın derece + kurulu düellonun okumasından (tek kaynak).
            if duello.derece == nil { Task { await duello.yenile() } }
        }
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

// MARK: - LOBİ (gerçek koltuk, gerçek geri sayım)

private struct SKArenaLobiKarti: View {
    let vm: SKArenaRoyaleViewModel

    var body: some View {
        let seated = vm.royale?.status == "LOBBY"
        let piyasa = vm.royale?.market ?? vm.durum?.next.market ?? "BTC"
        let koltuk = seated ? (vm.royale?.seatCount ?? 0) : (vm.durum?.next.seatCount ?? 0)
        let azami = vm.durum?.next.seatsMax ?? SKArenaSabitleri.royaleOyuncu
        let koltuklar = seated ? (vm.royale?.seats ?? []) : []
        SKYuzeyKarti(baslik: SKArenaMetin.f("arena.royale.title", piyasa, azami), bilgi: "arena.royale") {
            // X347: sayaç kendi yaprağında — eskiden bütün kart (koltuk ızgarası, tuşlar, kurallar) takvim kapanışındaydı
            // ve son 5 dakikada saniyede bir yeniden kuruluyordu. Şimdi saniyede yalnız sayaç metni boyanır.
            VStack(spacing: normalizeHeight(8)) {
                    Text(SKArenaMetin.t(seated ? "arena.royale.yoursStarts" : "arena.royale.nextStarts"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                    SKSayacTakvimi(.countdown(deadline: vm.baslangicAni)) { ctx in
                    let kalan = vm.baslangicaKalan(ctx.date)
                    Text(verbatim: kalan.map { SKM3Bicim.geriSayim($0) } ?? "—")
                        .rdlYazi(.ekranDegeri).monospacedDigit().skTekSatir()
                        .foregroundStyle(seated && (kalan ?? 99) <= 10 ? Color.rdlZarar : Color.rdlVurgu)
                        .onChange(of: Int((kalan ?? 0).rounded(.up))) { _, sn in if seated { vm.saniye(sn) } }
                        .accessibilityLabel(kalan.map { SKM3Bicim.geriSayimSesli($0) } ?? "—")
                    }
                    Text(verbatim: SKArenaMetin.cogul("arena.royale.seats", koltuk, azami))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKArenaKoltukIzgarasi(koltuklar: koltuklar, sayi: koltuk, azami: azami)
                    if seated {
                        HStack(spacing: normalizeWidth(8)) {
                            SKRozet(metin: SKArenaMetin.t("arena.royale.seated"), renk: .rdlVeri)
                            SKAksiyonTusu(etiket: SKArenaMetin.t("arena.royale.leave"), renk: .rdlSoluk,
                                          boy: .esnek(asgariYukseklik: 44), acik: !vm.mesgul) { vm.ayril() }
                        }
                    } else {
                        SKAksiyonTusu(etiket: SKArenaMetin.t("arena.royale.join"), bicim: .birincil,
                                      boy: .esnek(asgariYukseklik: 48), acik: !vm.mesgul) { vm.katil() }
                    }
                    if let u = vm.uyari {
                        SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                    }
                    Text(verbatim: SKArenaMetin.f("arena.royale.rules", SKSanalDolar.metin(vm.durum?.bankrollUsd ?? SKArenaSabitleri.bakiye, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(SKArenaMetin.t("arena.royale.rules.cancel"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            .frame(maxWidth: .infinity)
        }
    }
}

/// 20 koltuk: dolu = sunucunun gerçek koltuğu (oturduysan adlarıyla), boş = "open seat".
private struct SKArenaKoltukIzgarasi: View {
    let koltuklar: [SKArenaKoltukDTO]
    let sayi: Int
    let azami: Int

    private let sutunlar = Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(6)), count: 4)

    var body: some View {
        LazyVGrid(columns: sutunlar, spacing: normalizeHeight(6)) {
            ForEach(0..<azami, id: \.self) { i in
                if i < sayi {
                    let k = i < koltuklar.count ? koltuklar[i] : nil
                    Text(verbatim: k?.handle ?? SKArenaMetin.t("arena.royale.taken"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                        .frame(maxWidth: .infinity, minHeight: normalizeHeight(32))
                        .background(k?.you == true ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                                    in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
                        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                            .stroke(k?.you == true ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                } else {
                    Text(SKArenaMetin.t("arena.royale.open"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        .frame(maxWidth: .infinity, minHeight: normalizeHeight(32))
                        .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                            .stroke(Color.rdlCizgi, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                }
            }
        }
    }
}

// MARK: - CANLI + SONUÇ

private struct SKArenaRoyaleCanliKarti: View {
    let vm: SKArenaRoyaleViewModel
    let r: SKArenaRoyaleDTO

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: r.market) { durum, tik, _ in
            let simdi = Date()
            let fiyat = durum == .canli ? tik?.price : nil
            let bitti = r.status == "DONE"
            let ben = r.you
            let ayakta = r.seats.filter { !$0.out }
            let sira = ayakta.firstIndex(where: \.you).map { $0 + 1 }
            let enDusuk = !bitti && ayakta.count > 1 ? ayakta.last : nil
            let tehlike = sira.map { $0 >= ayakta.count - 1 && ayakta.count > 1 } ?? false
            let kalan = vm.sonrakiCikis(simdi) ?? 0
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(12)) {
                    SKArenaHalka(kalan: kalan, toplam: r.eliminationMs / 1_000, bos: bitti)
                        .onChange(of: Int(kalan.rounded(.up))) { _, sn in if tehlike { vm.saniye(sn) } }
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        HStack(spacing: normalizeWidth(6)) {
                            Text(verbatim: SKArenaMetin.t(bitti ? "arena.royale.over" : "arena.royale.nextOut"))
                                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            SKBilgiDugmesi(kimlik: "arena.elimination")
                        }
                        Text(verbatim: "\(r.market) " + (fiyat.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "…"))
                            .rdlYazi(.ekranDegeri).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                        Text(SKArenaMetin.t("arena.royale.yourPlace")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        Text(verbatim: yerMetni(ben: ben, sira: sira, ayakta: ayakta.count))
                            .rdlYazi(.buyukDeger).monospacedDigit()
                            .foregroundStyle(tehlike && !bitti ? Color.rdlZarar : Color.rdlVurgu).skTekSatir()
                    }
                }
                seritSatiri(enDusuk: enDusuk)
                if let ben, let yer = ben.place { sonuc(ben: ben, yer: yer, bitti: bitti) }
                SKFiyatGrafigi(sembol: r.market, cizgiler: cizgiler(ben?.position))
                SKArenaTuslari(taraf: ben?.position?.side,
                               acik: durum == .canli && !vm.mesgul && !bitti && ben?.out == false) { vm.eylem($0) }
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { vm.eylemAlani = $0 }
                Text(verbatim: ben?.out == true ? SKArenaMetin.t("arena.royale.outLine")
                     : SKArenaPozisyonMetni.metin(ben?.position, nakit: ben?.cashUsd ?? r.bankrollUsd))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                if !r.live && !bitti {
                    SKYuzeyDurumu(metin: SKArenaMetin.f("arena.duel.offline", r.market), renk: .rdlAmber)
                } else if let u = vm.uyari {
                    SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                }
                SKArenaSiralama(r: r, enDusuk: enDusuk?.userId, parlayan: vm.parlayan)
            }
            .padding(RDLOlcu.kartIcBosluk)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
        }
    }

    private func yerMetni(ben: SKArenaRoyaleDTO.Sen?, sira: Int?, ayakta: Int) -> String {
        if let p = ben?.place { return SKArenaMetin.sira(p) }
        guard let sira else { return "—" }
        return SKArenaMetin.f("arena.royale.rankOf", sira, ayakta)
    }

    @ViewBuilder
    private func seritSatiri(enDusuk: SKArenaKoltukDTO?) -> some View {
        if let a = vm.afis {
            Text(verbatim: a.metin)
                .rdlYazi(.tus).foregroundStyle(a.renk).skTekSatir()
                .frame(maxWidth: .infinity)
                .id(a.id)
                .transition(.scale(scale: 1.25).combined(with: .opacity))
        } else if let e = enDusuk {
            Text(verbatim: e.you ? SKArenaMetin.f("arena.royale.youLowest", SKArenaBicim.yuzde(e.pnlPct, dil: AppLocale.paraDili))
                 : SKArenaMetin.f("arena.royale.lowest", e.handle, SKArenaBicim.yuzde(e.pnlPct, dil: AppLocale.paraDili)))
                .rdlYazi(.satirMetni).monospacedDigit()
                .foregroundStyle(e.you ? Color.rdlZarar : Color.rdlSoluk).skTekSatir()
                .frame(maxWidth: .infinity)
        }
    }

    private func cizgiler(_ p: SKPozisyonDTO?) -> [SKFiyatCizgisi] {
        guard let p else { return [] }
        return [
            SKFiyatCizgisi(id: "arena.r.entry", fiyat: p.entryPrice, renkHex: SKTemaHex.amber, stil: .duz, baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"), olcegeGirer: false),
            SKFiyatCizgisi(id: "arena.r.liq", fiyat: p.liqPrice, renkHex: SKTemaHex.zarar, stil: .kesik, baslik: AppLocale.t("sk.m3.piyasa.grafik.liq", value: "LIQ"), olcegeGirer: false),
        ]
    }

    private func sonuc(ben: SKArenaRoyaleDTO.Sen, yer: Int, bitti: Bool) -> some View {
        let kazanan = r.seats.first { $0.place == 1 }
        return VStack(spacing: normalizeHeight(6)) {
            Text(verbatim: SKArenaMetin.t(yer == 1 ? "arena.royale.verdict.win"
                                          : yer <= 3 ? "arena.royale.verdict.podium" : "arena.royale.verdict.out"))
                .rdlYazi(.ekranDegeri).skTekSatir()
                .foregroundStyle(yer == 1 ? Color.rdlVeri : yer <= 3 ? Color.rdlVurgu : Color.rdlZarar)
            Text(verbatim: bitti
                 ? (yer == 1 ? SKArenaMetin.cogul("arena.royale.outlasted", max(0, r.seatCount - 1))
                    : SKArenaMetin.f("arena.royale.winner", kazanan?.handle ?? "—"))
                 : SKArenaMetin.f("arena.royale.stillStanding", r.standing))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: odulMetni(ben))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                SKBilgiDugmesi(kimlik: "arena.rewards")
            }
            if bitti {
                SKAksiyonTusu(etiket: SKArenaMetin.t("arena.royale.back"), renk: .rdlVurgu,
                              boy: .esnek(asgariYukseklik: 44)) { vm.lobiyeDon() }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(RDLOlcu.kartIcBosluk)
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVurgu.opacity(0.5), lineWidth: 1))
    }

    private func odulMetni(_ ben: SKArenaRoyaleDTO.Sen) -> String {
        var s = SKArenaMetin.cogul("arena.result.rewards", SKArenaBicim.gold(ben.gold ?? 0, dil: AppLocale.paraDili), SKArenaBicim.tam(ben.points ?? 0, dil: AppLocale.paraDili), ben.points ?? 0)
        if let n = ben.cosmeticRarity { s += " · " + SKArenaMetin.f("arena.royale.cosmetic", SKArenaMetin.t("arena.rarity.\(n.lowercased())")) }
        return s
    }
}

/// STANDINGS: ayaktakiler equity'ye göre, sonra çıkanlar sıraya göre (sunucu sırası).
private struct SKArenaSiralama: View {
    let r: SKArenaRoyaleDTO
    let enDusuk: String?
    let parlayan: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: SKArenaMetin.f("arena.royale.standings", r.market))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "arena.elimination")
            }
            ForEach(Array(r.seats.enumerated()), id: \.element.userId) { i, k in
                let tehlike = enDusuk == k.userId
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: k.place.map { SKArenaMetin.sira($0) } ?? "#\(i + 1)")
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk)
                        .frame(width: normalizeWidth(40), alignment: .leading)
                    Text(verbatim: k.handle)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(k.you ? Color.rdlVurgu : Color.rdlMetin).skTekSatir()
                    if tehlike { SKRozet(metin: SKArenaMetin.t("arena.royale.danger"), renk: .rdlZarar, bicim: .dolgu) }
                    if k.place == 1 { SKRozet(metin: SKArenaMetin.t("arena.royale.winnerBadge"), renk: .rdlVurgu, bicim: .dolgu) }
                    Spacer(minLength: 0)
                    Text(verbatim: SKArenaBicim.yuzde(k.pnlPct, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(k.pnlPct.map(skYuzdeYonRengi) ?? Color.rdlSoluk).skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(4))
                .background(parlayan.contains(k.userId) ? Color.rdlZarar.opacity(0.25)
                            : tehlike ? Color.rdlZarar.opacity(0.12)
                            : k.you ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                            in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
                .opacity(k.out && k.place != 1 && !parlayan.contains(k.userId) ? 0.45 : 1)
            }
        }
    }
}

// MARK: - İPTAL (< 2 gerçek koltuk → iade; §9 D6)

private struct SKArenaRoyaleIptalKarti: View {
    let vm: SKArenaRoyaleViewModel
    let r: SKArenaRoyaleDTO

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.royale.cancelled.title"), bilgi: "arena.royale", aksan: .rdlAmber) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: SKArenaMetin.f("arena.royale.cancelled.line", r.market,
                                              SKM3Istemci.an(r.slotAt).map(SKM3Istemci.utc) ?? "—"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                SKYuzeyDurumu(metin: SKArenaMetin.f("arena.royale.refund",
                                                    SKSanalDolar.metin(r.bankrollUsd, dil: AppLocale.paraDili)), renk: .rdlVeri)
                SKAksiyonTusu(etiket: SKArenaMetin.t("arena.royale.back"), renk: .rdlVurgu,
                              boy: .esnek(asgariYukseklik: 44)) { vm.lobiyeDon() }
            }
        }
    }
}

// MARK: - ÖDÜLLER + GEÇMİŞ

private struct SKArenaOdullerKarti: View {
    /// Prototip `PRIZES` satırı (sunucu `royaleGold/royalePoints/royaleCosmetic`).
    private func odul(_ kok: String, podyum: Bool) -> some View {
        HStack {
            Text(SKArenaMetin.t(kok + ".place"))
                .rdlYazi(.satirMetni).foregroundStyle(podyum ? Color.rdlVurgu : Color.rdlSoluk).skTekSatir()
            Spacer(minLength: 0)
            Text(SKArenaMetin.t(kok + ".reward"))
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
    }

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.prizes.title"), bilgi: "arena.rewards") {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                odul("arena.prizes.1", podyum: true)
                odul("arena.prizes.2", podyum: true)
                odul("arena.prizes.3", podyum: true)
                odul("arena.prizes.4", podyum: false)
                odul("arena.prizes.5", podyum: false)
            }
        }
    }
}

private struct SKArenaRoyaleGecmisi: View {
    let gecmis: [SKArenaRoyaleGecmisiDTO]

    var body: some View {
        SKYuzeyKarti(baslik: SKArenaMetin.t("arena.history.royales"), bilgi: "arena.rewards") {
            if gecmis.isEmpty {
                SKYuzeyDurumu(metin: SKArenaMetin.t("arena.history.royales.empty"))
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(gecmis.prefix(6)) { g in
                        HStack(spacing: normalizeWidth(8)) {
                            Text(verbatim: g.status == "CANCELLED" ? SKArenaMetin.t("arena.history.cancelled")
                                 : g.place.map { SKArenaMetin.sira($0) } ?? "—")
                                .rdlYazi(.satirMetni).bold()
                                .foregroundStyle((g.place ?? 99) <= 3 ? Color.rdlVurgu : Color.rdlSoluk).skTekSatir()
                                .frame(width: normalizeWidth(64), alignment: .leading)
                            Text(verbatim: "\(g.market) · \(SKArenaBicim.yuzde(g.pnlPct, dil: AppLocale.paraDili))")
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Spacer(minLength: 0)
                            Text(verbatim: g.status == "CANCELLED" ? SKArenaMetin.t("arena.history.refunded")
                                 : "+" + SKArenaBicim.gold(g.gold ?? 0, dil: AppLocale.paraDili) + "g")
                                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                        }
                    }
                }
            }
        }
    }
}
