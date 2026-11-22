//
//  SKTerminalKoku.swift
//  CryptoHighway · Satoshi's Keyboard · CryptoTerminal kökü (M1-D I-a)
//
//  ═══ KÖK CÜMLE (mimari notu §2) ═══════════════════════════════════════════
//  Fun ve Ranked'in gövdesi. Kabuk, üst çubuk, ray, pil ve alt kapsül
//  MEVCUT (`SKKokKabuk`); terminal yalnız gövdedir: yerleşim B (plan §0.3),
//  jup.ag yoğunluğu (kart içi 10, bölüm arası 8, grafik 240), tek satır
//  sözleşmesi, iki katman kuralı (`SKYuzeyEtiketi` · ⓘ).
//
//  ═══ KÖK DİSİPLİNİ (not §6 · kök yaprak kuralı) ═══════════════════════════
//  Bu gövde `PriceStore`u, saati ve kaydırma ofsetini OKUMAZ. Yüksek
//  frekanslı kaynak yalnız yapraklarda (`SKTerminalBeslemeOkuyucu`,
//  `TimelineView`). Kök `SKTerminalServisi.ortak`ı gözler (pozisyon
//  listesi, işlem kaydı, bayrak) — o nesne saniyede değil olayda değişir.
//  Tip denetleyici duvarı: gövde alt görünümlere bölünür (not §8 riskler).
//
//  ═══ İKİ KANAL (plan §0.3 alt navigatör) ═════════════════════════════════
//  `skTepeye` → gerçek tepeye, animasyonsuz (CryptoView emsali A4).
//  `skTekrarBasis` → tepedeyken yenile: `SKTerminalServisi.yenile()`.
//  ⚠ Tepe işareti 1 pt, 0 değil — ölçüldü (CryptoView, iOS 27 sim):
//    0 pt'lik işarete `scrollTo` sayfayı oynatmadı.
//
//  ═══ BUGÜN NE VAR (not §8) ════════════════════════════════════════════════
//  I-a kök + kanallar + `SKGrafikBasligi` · I-b `SKPazarListesi` ·
//  `SKFiyatGrafigi` (price line yuvası) · `SKEmirPaneli` + kotasyon · I-d
//  [Ranked] `SKKulvarPaneli` · `SKAkisPaneli` · `SKJetonKarti` (dürüst
//  kapalı) · [Fun] `SKAjanPaneli` (h.45) · `SKTahtaPaneli` · `SKSohbetPaneli`.
//  I-c `SKPozisyonPaneli` (kart → karne) · `SKIslemGecmisi` (imzalı satır
//  kartı, Verify) · `SKKlavyeYuvasi`. Olmayan parçanın yerine sahte kart
//  konmaz — kök yalnız gerçek olanı çizer.
//

import SwiftUI

struct SKTerminalKoku: View {
    let mod: SKMod

    @Environment(\.skTepeye) private var tepeye
    @Environment(\.skTekrarBasis) private var tekrarBasis
    /// Kökün gözlediği tek nesne (seçili piyasa · form · kotasyon · durum).
    private var durum = SKTerminalDurumu.ortak
    /// Açık pozisyon listesi (olayda değişir): ENTRY · LIQ · TRAIL çizgileri.
    private var servis = SKTerminalServisi.ortak

    private static let tepe = "sk.terminal.tepe"
    private static let kulvar = "sk.terminal.kulvar"
    private static let akis = "sk.terminal.akis"
    private static let ajan = "sk.terminal.ajan"
    private static let tahta = "sk.terminal.tahta"
    private static let pozisyonlar = "sk.terminal.pozisyonlar"
    private static let kayit = "sk.terminal.kayit"
    private static let klavye = "sk.terminal.klavye"
    /// SK·AI paneli Fun'da açık, Ranked'de kapalı doğar (prototip; ⓘ agent.panel).
    @State private var ajanAcik: Bool

    init(mod: SKMod) {
        self.mod = mod
        _ajanAcik = State(initialValue: mod == .fun)
    }

    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                LazyVStack(spacing: normalize(8)) {
                    Color.clear.frame(height: 1).id(Self.tepe)
                    SKPazarListesi()
                    SKGrafikBasligi(sembol: durum.sembol)
                    SKFiyatGrafigi(sembol: durum.sembol,
                                   cizgiler: SKTerminalCizgiler.onizleme(durum, pozisyonlar: servis.acikPozisyonlar),
                                   kaynak: .mum)
                    SKEmirPaneli(mod: mod)
                    if mod == .ranked { SKKulvarPaneli().id(Self.kulvar) }
                    SKPozisyonPaneli(mod: mod).id(Self.pozisyonlar)
                    SKIslemGecmisi().id(Self.kayit)
                    SKKlavyeYuvasi().id(Self.klavye)
                    SKAkisPaneli().id(Self.akis)
                    SKJetonKarti()
                    if mod == .fun {
                        SKAjanPaneli(mod: mod, acik: $ajanAcik).id(Self.ajan)
                        SKTahtaPaneli().id(Self.tahta)
                        SKSohbetPaneli()
                    }
                }
                .padding(.horizontal, normalize(16))
                .padding(.bottom, normalize(16))
                // #469 rol kuralı: Terminal'in her durum cümlesi (`SKYuzeyDurumu`) AX1'de «…» yerine sözcük arasından sarar.
                .environment(\.skDurumSarar, true)
            }
            .scrollDismissesKeyboard(.interactively)
            // TEMİNAT · KÂR AL · ZARAR DURDUR · TRAILING: "Tamam" + dışarı dokunuş (grafik jesti yutsa da).
            .skSayiKlavyesiKapanisi()
            .background(Color.rdlZemin)
            // I-c: CLOSE kıvılcımı ve klavye buharı (tuval `paused` — akmıyorken kare yok).
            .overlay { SKParcacikKatmani(havuz: .ortak) }
            .onChange(of: tepeye) { _, _ in
                // Dünya girişi / çift dokunuş (A4 · A5): gerçek tepeye, ANİMASYONSUZ.
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(Self.tepe, anchor: .top) }
            }
            .onChange(of: mod) { _, yeni in
                // #474 · tek kök: mod değişince kök YENİDEN KURULMAZ (`SKDunyaKoku` tek dal). Yeni kökün
                // doğuşta yaptığı iki şey burada aynen: SK·AI paneli Fun'da açık, Ranked'de kapalı;
                // sayfa tepeden, ANİMASYONSUZ (pil o rayın KÖKÜNE gider, M0 `pill click`).
                ajanAcik = yeni == .fun
                // Eski modun kotasyonu (ve onun bandı) yeni modda bir kare bile görünmez; yeni modunki
                // `SKEmirPaneli` görevinden gelir (kimliğinde `mod.rawValue`).
                durum.kotasyonDustu()
                durum.kotasyonBandiniSil()
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(Self.tepe, anchor: .top) }
            }
            .onChange(of: tekrarBasis) { _, _ in
                Task { await SKTerminalServisi.ortak.yenile() }
            }
            .task { await SKTerminalServisi.ortak.yukle() }
            .onAppear { kareProbu(okuyucu) }
        }
    }

    /// 🔴 KARE ARGÜMANI — `-sk_terminal_kaydir <kulvar|akis|ajan|tahta>`,
    /// DEBUG-ONLY (emsal `-sk_yol`, `-sk_cekmece`: `xcrun simctl` kaydıramaz,
    /// bu Mac'te dokunma sürücüsü kapalı; ölçülemeyen şeye "ölçüldü" demek
    /// yerine ölçülebilir kapı). Gecikme: ilk kurulum + servis cevabı.
    private func kareProbu(_ okuyucu: ScrollViewProxy) {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_terminal_kaydir"), ix + 1 < a.count else { return }
        let hedef: String
        switch a[ix + 1] {
        case "kulvar": hedef = Self.kulvar
        case "akis": hedef = Self.akis
        case "ajan": hedef = Self.ajan
        case "tahta": hedef = Self.tahta
        case "pozisyonlar": hedef = Self.pozisyonlar
        case "kayit": hedef = Self.kayit
        case "klavye": hedef = Self.klavye
        default: return
        }
        // LazyVStack: hedef henüz kurulmamış olabilir; birkaç kez denenir (ölçüldü:
        // tek 2,5 s'lik deneme ikinci koşuda tepede kaldı).
        for gecikme in [1.5, 3.0, 4.5, 6.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + gecikme) {
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { okuyucu.scrollTo(hedef, anchor: .top) }
            }
        }
        #endif
    }
}

// MARK: - Grafik başlığı (yaprak)

/// "BTC / USDT · 1 MIN" · `$81,100.00` · ● LIVE · VIRTUAL $ · ⓘ terminal.chart
/// (M0 `after-tall.png` fiyat başlığı). Fiyat yalnız canlı: LIVE değilken
/// büyük değer "—", OFFLINE'da son görülen fiyat "son görülen · N s" ile durur;
/// tik yoksa grafiğin son gerçek noktası + yaşı (KARAR 97). İz kodu hiçbir
/// dalda tek başına kalmaz.
struct SKGrafikBasligi: View {
    let sembol: String

    /// Başlık satırının rozetleri (● LIVE · VIRTUAL $ · ⓘ) — merdivenin iki basamağı da AYNI sırayı çizer (X414).
    @ViewBuilder
    private func grafikRozetleri(_ durum: SKBeslemeDurumu) -> some View {
        SKCanliRozeti(durum: durum, nabiz: true)
        SKSanalDolarRozeti()
        SKBilgiDugmesi(kimlik: "terminal.chart")   // 44'lük dokunma alanı taşar, satır ince kalır
    }

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { durum, tik, yasMs in
            VStack(alignment: .leading, spacing: normalize(6)) {
                // X414 (TF 2017 son tarama 2 ✗D, AX1 `tr/w3-AX1-canli-fun.png`): başlık «BTC / USDT · …» kesiliyordu —
                // etiket (`skTekSatir`, 0,76'ya dek) ile üç rozet aynı satırda yarışıyordu. X412 emsali
                // (`SignalStreakBar`, Onay 292 kalem 5 kalıbı): satır ORTAK oranla şerit merdiveniyle küçülür
                // (`SKSigmaMerdiveni` 1 · 0,92 · 0,84 · 0,76); tabanda da sığmazsa başlık kendi satırında TAM, rozetler
                // altında aynı sırayla. Eksiltme yok: hiçbir rozet gizlenmez.
                SKSigmaMerdiveni {
                    HStack(spacing: normalize(6)) {
                        SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.grafik.baslik", sembol))
                        Spacer(minLength: 0)
                        grafikRozetleri(durum)
                    }
                } tasarsa: {
                    VStack(alignment: .leading, spacing: normalize(6)) {
                        SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.grafik.baslik", sembol))
                        HStack(spacing: normalize(6)) {
                            Spacer(minLength: 0)
                            grafikRozetleri(durum)
                        }
                    }
                }
                // #469 (denetci-3 AX1 TR: «son görülen … ·… FK6JTC1W» «…» ile kesik): fiyat satırı kesilmez, küçülmez.
                // Sığarsa büyük değer + durum cümlesi + iz kodu tek satır (L'de bugünkü görünüm); sığmazsa büyük değer
                // üstte, durum cümlesi altında SARAR (sözcük arasından), iz kodu cümlenin yanında.
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                        fiyatDegeri(durum, tik: tik)
                        fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: false)
                    }
                    VStack(alignment: .leading, spacing: normalize(4)) {
                        fiyatDegeri(durum, tik: tik)
                        HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                            fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: true)
                        }
                    }
                }
            }
            .padding(RDLOlcu.yogunKartIcBosluk)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        }
    }

    @ViewBuilder
    private func fiyatDegeri(_ durum: SKBeslemeDurumu, tik: TickerData?) -> some View {
        let sonIslemFiyati = durum == .sonIslem && tik != nil
        SKYuzeyDegeri(metin: durum == .canli || sonIslemFiyati ? SKSanalDolar.fiyat(tik?.price ?? .nan, dil: AppLocale.paraDili) : "—",
                      renk: sonIslemFiyati ? .rdlSoluk : .rdlVeri)
            .monospacedDigit()
            .contentTransition(.numericText())
    }

    /// Fiyatın yanındaki durum cümlesi + iz kodu. `sarar`: yığın dalında cümle sözcük arasından sarar (#469).
    @ViewBuilder
    private func fiyatDurumu(_ durum: SKBeslemeDurumu, tik: TickerData?, yasMs: Int?, sarar: Bool) -> some View {
        switch durum {
        case .cevrimdisi:
            if let tik, let yasMs {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulen",
                                                 SKSanalDolar.fiyat(tik.price, dil: AppLocale.paraDili), yasMs / 1000), sarar: sarar)
                SKIzKodu("FK6JTC1W")
            } else if let n = SKGrafikSonNokta.ortak.oku(sembol) {
                // KARAR 97: WS tiki yoksa grafiğin son gerçek noktası + yaşı.
                SKYuzeyDurumu(metin: SKGrafikSonNokta.baslikSatiri(n), sarar: sarar)
                SKIzKodu("FK6JTC1W")
            } else {
                // Son görülen yok: iz kodu tek başına kalmaz, cümlesiyle durur.
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.grafik.canliYok", value: "OFFLINE · no live data"), sarar: sarar)
                SKIzKodu("FK6JTC1W")
            }
        case .sonIslem:
            // X135: bağlı, akış canlı, bu sembolde son işlem > 5 s — OFFLINE
            // değil (iz kodu FK6JTC1W OFFLINE'ın izi, burada yok). Son işlem + yaşı.
            if tik != nil, let yasMs {
                SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulenKisa", yasMs / 1000), sarar: sarar)
            } else if let n = SKGrafikSonNokta.ortak.oku(sembol) {
                SKYuzeyDurumu(metin: SKGrafikSonNokta.baslikSatiri(n), sarar: sarar)
            }
        case .baglaniyor:
            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.baglaniyor", value: "Connecting to live prices · up to 8 s"), sarar: sarar)
        case .canli:
            EmptyView()
        }
    }
}

// MARK: - Fiyat çizgileri (form önizlemesi)

enum SKTerminalCizgiler {
    /// Emir formundaki TP / SL / TRAIL girdileri grafiğe çizgi olarak iner
    /// (girildiği an; stil ⓘ terminal.chart ile aynı). Açık SK_1 pozisyonun
    /// çizgileri (I-c, prototip `PriceChart.tsx`): ENTRY düz · LIQ kesik · TP
    /// kesik · SL noktalı · TRAIL noktalı; fiyatlar sunucu DTO'sundan (çapa
    /// ≤ 1 yazma/s ile gelir; kök tik okumaz).
    @MainActor static func onizleme(_ d: SKTerminalDurumu, pozisyonlar: [SKPozisyonDTO] = []) -> [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        for p in pozisyonlar where p.rulesVersion == "SK_1" && p.marketId == d.sembol {
            c.append(SKFiyatCizgisi(id: "poz.entry", fiyat: p.entryPrice, renkHex: SKTemaHex.amber, stil: .duz, baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"), olcegeGirer: false))
            c.append(SKFiyatCizgisi(id: "poz.liq", fiyat: p.liqPrice, renkHex: SKTemaHex.zarar, stil: .kesik, baslik: AppLocale.t("sk.m3.piyasa.grafik.liq", value: "LIQ"), olcegeGirer: false))
            if let tp = p.tp { c.append(SKFiyatCizgisi(id: "poz.tp", fiyat: tp, renkHex: SKTemaHex.veri, stil: .kesik, baslik: "TP", olcegeGirer: false)) }
            if let sl = p.sl { c.append(SKFiyatCizgisi(id: "poz.sl", fiyat: sl, renkHex: SKTemaHex.zarar, stil: .noktali, baslik: "SL", olcegeGirer: false)) }
            let cekirdek = SKAcikPozisyon(
                yon: SKYon(rawValue: p.side) ?? .long, marj: p.marginUsd, buyukluk: p.sizeUsd, miktar: p.qty,
                girisFiyati: p.entryPrice, teminat: p.collateralUsd, acilisMs: 0,
                kapanisUcretiBps: p.feeSnapshot.closeFeeBps, odunçYuzdeSaatlik: p.feeSnapshot.borrowPctPerHour,
                kaymaBps: p.feeSnapshot.slippageBps, tp: p.tp, sl: p.sl, trailPct: p.trailPct,
                trailCapasi: p.trailAnchor ?? p.entryPrice)
            if let t = SKPerpsKotasyon.trailDurusFiyati(cekirdek) {
                c.append(SKFiyatCizgisi(id: "poz.trail", fiyat: t, renkHex: SKTemaHex.soluk, stil: .noktali, baslik: "TRAIL", olcegeGirer: false))
            }
            return c   // klavye başına tek açık pozisyon; form önizlemesi açıkken çizilmez
        }
        // 544-b d1: form çizgisi yalnız yazıldığı pazarda (`SKTerminalDurumu.formSembolu`).
        guard d.formSembolu == d.sembol else { return c }
        if let tp = d.tp, tp > 0 {
            // X287: TP long'da fiyatın üstü, short'ta altı (sunucu `tetikSorunu`); yanlış taraftaki önizleme ölçeği açmaz.
            c.append(SKFiyatCizgisi(id: "form.tp", fiyat: tp, renkHex: SKTemaHex.amber, stil: .kesik, baslik: "TP",
                                    gecerliTaraf: d.secilenYon == .long ? .ustunde : .altinda))
        }
        if let sl = d.sl, sl > 0 {
            c.append(SKFiyatCizgisi(id: "form.sl", fiyat: sl, renkHex: SKTemaHex.zarar, stil: .noktali, baslik: "SL",
                                    gecerliTaraf: d.secilenYon == .long ? .altinda : .ustunde))
        }
        return c
    }
}
