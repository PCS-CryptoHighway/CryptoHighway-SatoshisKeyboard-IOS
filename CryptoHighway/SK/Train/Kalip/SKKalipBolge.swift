//
//  SKKalipBolge.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `bolge` (P04) — TI-3d (Blok 531)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/bolge.ts` (pilot `P04-T013-destek-direnc.html`): oyuncu canlı
//  BTC grafiğinde bir destek/direnç bölgesi çizer — yukarı ya da aşağı
//  sürükler (iki uç) ya da tek dokunur (sunucu TAPH ATR'lik bölge kurar).
//  Tek istek `POST /sefer/:id/tur {kalip: "bolge", karar: {cizim: {a, b,
//  dokunus}}}`; bölgeyi sunucu kilitler (kapanmış 5m mumla ATR, dönüş sayısı,
//  taraf), 24 saat izler ve gerçek mumla puanlar: BEKLİYOR · PUANLANIYOR ·
//  TUTTU · KIRILDI · TEPKİSİZ · SINANMADI. Tur = 3 bölge; turu sunucu seçer.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T16) ═════════════
//  İstemcinin ürettiği tek şey çizimin iki fiyatıdır: dokunuşun dikey konumu
//  grafik motorunun KENDİ ölçeğiyle fiyata çevrilir (`SKGrafikCevirici`, LWC
//  `coordinateToPrice`). Bant y0–y1, taraf, durum, dönüş sayısı, puanlanan
//  kapanış, geri sayım (`bitisMs`), karne — hepsi sunucunun
//  (`gorunurDurum.bolgeler` · `sonuc.bolgeler`). Ret nedeni `details.neden`
//  (`SKTrainHatasi.bolgeReddi`) → `p04.ret.*`. Alan yoksa satır çizilmez.
//
//  ═══ İSTEK YOK ════════════════════════════════════════════════════════════
//  Bu görünüm sunucuya kendisi sormaz; tek eylemi `baglam.turAc`. Bölgelerin
//  durumunu oynatıcının sefer ritmi getirir (`SKDersOynatici.tazelemeRitmi`,
//  yalnız ekran görünür + uygulama öndeyken — T12; süren tur varken 15 sn).
//  Geri sayım `TimelineView` gösterimidir, istek atmaz.
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel durum (meşgul, gönderilen bant, ret satırı) sefer kimliğine bağlıdır;
//  sürükleme taslağı `@GestureState` — hareket bitince/iptalde kendisi düşer.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Çizim `action` + `tradeOpen` · ret `error` — oynatıcının `turAc`ında çalar
//  (burada çift çalmaz). Okuma hatası satırına dokunuş `action` + hafif
//  haptik. Yeni ses dosyası yok.
//

import SwiftUI

struct SKKalipBolge: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .bolge
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var cizimHatasi: SKTrainHatasi?
    /// Sürüklenen taslak — grafik içi dikey konumlar (pt); sunucuya giden fiyat değil.
    /// `@GestureState`: parmak kalkınca ya da hareket iptal olunca (sistem, kaydırma)
    /// kendiliğinden düşer — amber taslak asılı kalmaz.
    @GestureState private var taslak: Taslak?
    /// Bırakılan çizim — istek sürerken gösterilen bant; istek bitince düşer.
    @State private var gonderilen: Taslak?
    @State private var cevirici = SKGrafikCevirici()

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if let s = sembol {
                SKFiyatGrafigi(sembol: s, cizgiler: cizgiler, cevirici: cevirici, fiyatEkseniOlceklenir: false)
                    .overlay { cizimKatmani }
            }
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    durumSatiri
                    ForEach(acikBolgeler) { z in
                        bolgeSatirlari(z)
                    }
                    ipucuSatirlari
                    hataSatiri
                }
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            cizimHatasi = nil
            gonderilen = nil
        }
    }

    // MARK: - Sunucunun bölgeleri

    /// Ders sabiti `SYM` (sunucunun izlediği tek sembol); yoksa grafik çizilmez.
    private var sembol: String? {
        guard case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok else { return nil }
        return SKTerminalBeslemeSaati.temizle(s)
    }

    /// Süren P04 turu (3 bölgesi dolmamış ya da puanlanıyor).
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .bolge && !$0.durum.bittiMi }
    }

    /// Süren turun görünür durumu (bölgeler + son taze fiyat `canli`).
    private var gorunur: SKTrainBolgeGorunurDurumu? {
        surenTur.flatMap { SKTrainBolgeGorunurDurumu($0.gorunurDurum) }
    }

    /// Süren turun bölgeleri — sunucunun `n` sırasıyla.
    private var acikBolgeler: [SKTrainBolgeGorunurDurumu.Bolge] {
        gorunur?.bolgeler ?? []
    }

    /// Grafikte bant: sunucunun hâlâ izlediği her bölgenin üst (y1) ve alt (y0) sınırı.
    private var cizgiler: [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        for z in acikBolgeler where z.st.aktif {
            let renk = z.side == .S ? SKTemaHex.veri : SKTemaHex.zarar
            let ust = z.y1
            let alt = z.y0
            c.append(SKFiyatCizgisi(id: "train.bolge.\(z.id).ust", fiyat: ust, renkHex: renk, stil: .kesik, baslik: Self.ad(z)))
            c.append(SKFiyatCizgisi(id: "train.bolge.\(z.id).alt", fiyat: alt, renkHex: renk, stil: .kesik, baslik: ""))
        }
        return c
    }

    // MARK: - Çizim (sürükle · dokun)

    /// Grafiğin üstünde dokunuş yüzeyi: sürüklerken taslak bant, bırakınca tek istek.
    private var cizimKatmani: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
            if let t = taslak ?? gonderilen {
                Rectangle()
                    .fill(Color.rdlAmber.opacity(0.16))
                    .overlay(Rectangle().stroke(Color.rdlAmber, lineWidth: 1))
                    .frame(maxWidth: .infinity)
                    .frame(height: max(2, abs(t.son - t.bas)))
                    .offset(y: min(t.bas, t.son))
                    .allowsHitTesting(false)
            }
        }
        // `highPriorityGesture`: oynatıcı `ScrollView` içinde — düz `.gesture` dikey
        // sürüklemeyi kaydırmaya kaptırır, `onEnded` gelmez (emsal SKKokKatmani tost).
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .updating($taslak) { d, durum, _ in
                    guard !mesgul else { return }
                    durum = Taslak(bas: d.startLocation.y, son: d.location.y)
                }
                .onEnded { d in
                    guard !mesgul else { return }
                    let t = Taslak(bas: d.startLocation.y, son: d.location.y)
                    gonderilen = t
                    Task { await ciz(t) }
                }
        )
        .accessibilityElement()
        .accessibilityLabel(Text(AppLocale.t("sk.train.p04.ciz", value: "Drag up or down on the chart to draw a zone.")))
    }

    /// Taslağın iki ucu → grafik ölçeğinden fiyat → `POST /sefer/:id/tur`. Çeviri
    /// olmazsa (grafik henüz çizilmedi, OFFLINE) istek atılmaz.
    private func ciz(_ t: Taslak) async {
        guard !mesgul else { return }
        mesgul = true
        defer {
            mesgul = false
            gonderilen = nil
        }
        let dokunus = abs(t.son - t.bas) < Self.dokunusPayi
        guard let a = await cevirici.fiyat(t.bas), a > 0 else { return }
        var b = a
        if !dokunus {
            guard let son = await cevirici.fiyat(t.son), son > 0 else { return }
            b = son
        }
        cizimHatasi = await baglam.turAc(["cizim": .nesne(["a": .sayi(a), "b": .sayi(b), "dokunus": .mantik(dokunus)])])
    }

    // MARK: - Kart satırları

    /// Okuma hatası (ritim durdu) → sebebin tek satırı, dokununca yeniden sorar;
    /// değilse sunucu bölge izliyorsa «izleniyor».
    @ViewBuilder
    private var durumSatiri: some View {
        if let h = baglam.okumaHatasi {
            Button {
                SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)
                baglam.yenidenSor()
            } label: {
                SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text(AppLocale.t("common.retry", value: "Retry")))
        } else if acikBolgeler.contains(where: { $0.st.aktif }) {
            Text(AppLocale.t("sk.train.p04.izliyor", value: "WATCHING YOUR ZONES"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Bir bölge: ad · durum rozeti · taraf + bant · önceki dönüş · geri sayım ya da puanlama.
    private func bolgeSatirlari(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> some View {
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: Self.ad(z), renk: Self.tarafRengi(z.side), bicim: .dolgu)
                Text(verbatim: Self.tarafMetni(z.side))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                SKRozet(metin: Self.durumMetni(z.st), renk: Self.durumRengi(z.st), nokta: z.st.aktif)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.bolge", Self.ad(z)),
                             deger: SKSanalDolar.fiyat(z.y0, dil: dil) + " – " + SKSanalDolar.fiyat(z.y1, dil: dil),
                             degerRengi: Self.tarafRengi(z.side))
            Text(AppLocale.t("sk.train.p04.donus", SKSayi.sayi(Double(z.turns), hane: 0, dil: dil)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            canliSatirlari(z)
            // Blok 534-d1 · D2: sonuçlanan bölgenin cümlesi (Server `olay` = `bolgeOlayCumlesi`, pilot `toast(z)`
            // P04-T013:560-567); şablon dersin `sonucCumleleri`nde, değer sunucunun. Yoksa satır yok.
            if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {
                Text(verbatim: olay)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if z.st == .wait {
                kalanSure(Self.an(z.bitisMs))
            } else if z.st == .eval, let n = z.closes, let k = baglam.ders.sabitler["K"]?.deger.sayi {
                Text(AppLocale.t("sk.train.p03.puan", SKSayi.sayi(Double(n), hane: 0, dil: dil), SKSayi.sayi(k, hane: 0, dil: dil)))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    /// Blok 534-c · pilot P04-T013:595–615: bekleyen bölgede İLK DEĞMEYE UZAKLIK (taze fiyat
    /// yoksa OFFLINE); puanlanan bölgede DEĞDİ + KENARDAN UZAKLAŞMA (sunucunun `bestAtr`ı / `AWAY`);
    /// izlenen bölgede TUTMA EŞİĞİ · KIRILMA KAPANIŞI — hepsi sunucunun fiyatı, istemci eklemez.
    @ViewBuilder
    private func canliSatirlari(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> some View {
        let dil = AppLocale.paraDili
        if z.st == .wait {
            if let u = z.uzaklik {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.uzaklik", value: "DISTANCE TO FIRST TOUCH"),
                                 deger: SKSanalDolar.fiyat(u.fiyat, dil: dil) + " · " + SKSayi.carpan(u.atr, dil: dil) + " ATR",
                                 degerRengi: .rdlVeri)
            } else if gorunur?.canli == nil {
                SKTrainCanliYok()
            }
        }
        if z.st == .eval {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.degdi", value: "TOUCHED"),
                             deger: z.touchP.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—")
            if let away = baglam.ders.sabitler["AWAY"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.uzaklasma", value: "MOVE AWAY FROM THE EDGE"),
                                 deger: (z.bestAtr.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—")
                                     + " / " + SKSayi.sayi(away, hane: 2, dil: dil) + " ATR",
                                 degerRengi: .rdlAmber)
            }
        }
        if z.st.aktif {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.tutmaEsigi", value: "HELD IF IT REACHES"),
                             deger: SKSanalDolar.fiyat(z.tutmaEsigi, dil: dil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.kirilmaKapanisi", value: "BROKEN IF A CLOSE PASSES"),
                             deger: SKSanalDolar.fiyat(z.kirilmaKapanisi, dil: dil))
        }
    }

    /// SINANMADI'ya geri sayım — sunucunun `bitisMs`i (istemci saat toplamaz); yalnız gösterim.
    private func kalanSure(_ bitis: Date?) -> some View {
        TimelineView(CountdownSchedule(deadline: bitis)) { an in
            // Blok 535-a: geri sayım bir DEĞERDİR (P02'deki aynı anahtar gibi `.satirMetni`); rengi Train'in tek eşiği.
            Text(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalan(bitis, simdi: SKTrainZaman.simdi(an.date))))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))))
                .skTekSatir()
        }
    }

    /// Nasıl çizilir — pilotun iki sözü; dokunuş boyu ders sabiti `TAPH` (ATR katı).
    @ViewBuilder
    private var ipucuSatirlari: some View {
        if baglam.sefer.durum == .acik {
            Text(AppLocale.t("sk.train.p04.ciz", value: "Drag up or down on the chart to draw a zone."))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
            if let taph = baglam.ders.sabitler["TAPH"]?.deger.sayi {
                Text(AppLocale.t("sk.train.p04.dokun", SKSayi.sayi(taph, hane: 0...2, dil: AppLocale.paraDili)))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = cizimHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    private var rozet: SKRozet? {
        guard baglam.sefer.durum == .acik else { return nil }
        guard surenTur != nil else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlSoluk)
        }
        return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    // MARK: - Parçalar (karne de kullanır)

    /// Dokunuş ile sürükleme arasındaki eşik (pt) — dokunuş yüzeyinin payı, fiyat değil.
    private static let dokunusPayi: CGFloat = 6

    /// Pilot `zname`: taraf + seferdeki sıra (R2) — sunucunun iki alanı yan yana.
    static func ad(_ z: SKTrainBolgeGorunurDurumu.Bolge) -> String {
        z.side.rawValue + "\(z.n)"
    }

    static func tarafMetni(_ t: SKTrainBolgeTarafi) -> String {
        switch t {
        case .S: return AppLocale.t("sk.train.p04.taraf.S", value: "SUPPORT")
        case .R: return AppLocale.t("sk.train.p04.taraf.R", value: "RESISTANCE")
        }
    }

    static func tarafRengi(_ t: SKTrainBolgeTarafi) -> Color {
        t == .S ? .rdlVeri : .rdlZarar
    }

    static func durumMetni(_ d: SKTrainBolgeDurumu) -> String {
        switch d {
        case .wait: return AppLocale.t("sk.train.durum.bekliyor", value: "WAITING")
        case .eval: return AppLocale.t("sk.train.p04.durum.eval", value: "SCORING")
        case .held: return AppLocale.t("sk.train.p03.tuttu", value: "HELD")
        case .broken: return AppLocale.t("sk.train.p04.durum.broken", value: "BROKEN")
        case .flat: return AppLocale.t("sk.train.p04.durum.flat", value: "NO REACTION")
        case .expired: return AppLocale.t("sk.train.p04.durum.expired", value: "NOT TESTED")
        }
    }

    static func durumRengi(_ d: SKTrainBolgeDurumu) -> Color {
        switch d {
        case .wait, .flat, .expired: return .rdlSoluk
        case .eval: return .rdlAmber
        case .held: return SKTrainRolSunum.bolgeSonucRengi(tuttu: true)
        case .broken: return SKTrainRolSunum.bolgeSonucRengi(tuttu: false)
        }
    }

    /// Sunucunun ms anı → `Date` (birim çevirisi; toplama yok).
    private static func an(_ ms: Double?) -> Date? {
        ms.map { Date(timeIntervalSince1970: $0 / 1000) }
    }
}

/// Sürüklemenin iki dikey ucu (grafik içi pt).
private struct Taslak: Equatable {
    let bas: CGFloat
    let son: CGFloat
}

// MARK: - Kapanan tur karnesi (P04)

/// Kapanan P04 turunun bölgeleri — sunucunun `sonuc.bolgeler`i (`bolgeTurKarnesi`):
/// ad · taraf · sonuç. `SKKarne`nin tur bölümünde, brüt/ücret/net sırasının üstünde.
struct SKBolgeKarnesi: View {
    let tur: SKTrainTurDTO

    var body: some View {
        let satirlar = (tur.sonuc?["bolgeler"]?.dizi ?? []).compactMap(Satir.init)
        if !satirlar.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                ForEach(satirlar) { s in
                    SKKarneSatiri(etiket: s.ad + " · " + SKKalipBolge.tarafMetni(s.side) + " · "
                                      + AppLocale.t("sk.train.p04.donus", SKSayi.sayi(Double(s.turns), hane: 0, dil: AppLocale.paraDili)),
                                  deger: SKKalipBolge.durumMetni(s.st), renk: SKKalipBolge.durumRengi(s.st))
                }
            }
        }
    }

    /// `bolgeTurKarnesi.bolgeler[]` satırı — şekli tutmazsa atlanır.
    private struct Satir: Identifiable {
        let ad: String
        let side: SKTrainBolgeTarafi
        let st: SKTrainBolgeDurumu
        let turns: Int
        var id: String { ad }

        init?(_ h: SKHamJSON) {
            guard case .metin(let ad) = h["ad"], case .metin(let s) = h["side"], let side = SKTrainBolgeTarafi(rawValue: s),
                  case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d), let turns = h["turns"].sayi else { return nil }
            self.ad = ad
            self.side = side
            self.st = st
            self.turns = Int(turns)
        }
    }
}
