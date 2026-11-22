//
//  SKKalipKabulRet.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `kabul-ret` (P17 «Accept or reject / Kabul ve ret») — I-P17a
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/kabul-ret.ts` (S-P17-2; pilot `P17-T110-kabul-ret.html`): oyuncu canlı BTC 1sa grafiğinde fiyatın son
//  5 günde uğradığı bir seviyeyi işaretler (sürükle ya da dokun), taslak kartı sunucunun ÖNİZLEMESİNDEN gelir
//  (`GET /sefer/:id/onizleme?a&b&dokunus`: kıstırılmış aralık, taraf, boy, ret nedeni — orkestra Q1), oyuncu okumasını
//  seçer: KABUL (fiyat orada kalıp gövde kapattı) ya da RET (fitil bırakıp itildi) → tek istek `POST /sefer/:id/tur
//  {kalip: "kabul-ret", karar: {cizim: {a, b, dokunus}, okuma}}` (2. ve 3. bölge de aynı uç, d2). YENİDEN yereldir.
//  Bölgeyi sunucu kilitler (ATR, kilit ölçüleri: fitil · gövde 1sa/4sa · ziyaret), 72 sa izler, gerçek kayıtla puanlar:
//  BEKLİYOR · PUANLANIYOR · DÖNDÜ · GEÇTİ · TEPKİSİZ · SINANMADI · VOID; okumanın doğruluğu `dogru`. Tur = 3 bölge.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · T1) ════════════════════════════════════
//  İstemcinin ürettiği tek şey çizimin iki ham fiyatıdır (grafik motorunun kendi ölçeği, `SKGrafikCevirici`, P04 deseni).
//  Taslağın aralığı/tarafı/boyu/ret nedeni önizlemenin; bant, durum, uzaklık, geri hareket, eşikler, sayaçlar, ATR
//  (orkestra N1: `gorunurDurum.atr`, null ise önizlemenin `atr`ı), kilit ölçüleri — hepsi sunucunun. Alan yoksa «—».
//
//  ═══ İSTEK ════════════════════════════════════════════════════════════════
//  Sefer durumunu oynatıcının ritmi getirir (süren tur varken 15 sn, T12). Bu görünüm yalnız ÖNİZLEMEYİ sorar
//  (P09 emsali): açılışta, 15 sn'de bir, taslak bırakılınca ve kilitten/YENİDEN'den sonra hemen; yalnız sefer açık +
//  görünür + öndeyken. Taslak varken sorgu taslağın ham sürüklemesini taşır (ret nedeni fiyatla değişebilir).
//
//  ═══ SES (535-a) ══════════════════════════════════════════════════════════
//  KABUL/RET basışı `action`·`.light`, kabul edilen kilit `tradeOpen`·`.medium` bir kez, ret `error` — üçü oynatıcının
//  `turAc`ında (P04 kilidiyle aynı rol; `bolgeKilidi` P17'de de açık). Bileşen haptiği kapalı. Olay geri bildirimi
//  (tost + vuruş + katalog sesi) P04 kuralı (`SKBolgeSunum.yeniOlaylar` · `SKKalipBolge.cal`); tost cümlesi sunucunun
//  `olay`ı + «Okuman doğru/yanlış» kuyruğu (`dogru`dan, d2 Q5).
//
//  ═══ GRAFİK (plan §4 S8) ══════════════════════════════════════════════════
//  Tek `SKTrainGrafigi` + 1SA/4SA seçici (tek WKWebView kuralı; eksiltme yok, iki aralık da görünür). Çizim yalnız
//  dersin `IV` (1sa) aralığında; 4SA bakış içindir.
//

import SwiftUI

struct SKKalipKabulRet: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .kabulRet
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var cizimHatasi: SKTrainHatasi?
    /// Sürüklenen taslak — grafik içi dikey konumlar (pt); parmak kalkınca düşer.
    @GestureState private var surukleme: Surukleme?
    /// Bırakılan taslak: ham iki fiyat + dokunuş (sunucuya giden); kilit ya da YENİDEN düşürür.
    @State private var taslak: Taslak?
    @State private var onizleme: SKTrainKabulRetOnizlemeDTO?
    @State private var onizlemeOkunamadi = false
    @State private var onizlemeTiki = 0
    @State private var cevirici = SKGrafikCevirici()
    @State private var oncekiIz: [SKBolgeSunum.Iz]?
    @State private var toast: SKTrainToastIcerigi?
    @State private var vurus: (id: String, an: Date)?
    @State private var canliY: CGFloat?
    @State private var soket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value
    /// Grafiğin aralığı — dersin `IV`si (çizim) ya da `IV4` (bakış).
    @State private var aralik: String?
    @State private var gorunurMu = false
    @State private var onde = UIApplication.shared.applicationState == .active
    @Environment(\.accessibilityReduceMotion) private var hareketiAzalt

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let etkin: Bool
        let tik: Int
    }

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            fiyatSatiri
            if let iv, let iv4 {
                SKSegmentSecici(ogeler: [.init(deger: iv, ad: AppLocale.t("sk.train.p09.segment.1h", value: "1H")),
                                         .init(deger: iv4, ad: AppLocale.t("sk.train.p17.segment.4h", value: "4H"))],
                                secili: aralik ?? iv) { aralik = $0 }
            }
            if let s = sembol {
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: SKTrainGrafikSunum.aralik(aralik ?? iv), cizgiler: cizgiler, bantlar: bantlar,
                               cevirici: cevirici, noktalar: degmeNoktalari)
                    .overlay { cizimKatmani }
                    .overlay(alignment: .top) { SKTrainToast(icerik: $toast).padding(.top, normalizeHeight(12)) }
            }
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    durumSatiri
                    if seferAcik { panelGovdesi }
                    if liste.isEmpty {
                        bosListe
                    }
                    ForEach(liste, id: \.id) { z in
                        bolgeSatirlari(z)
                            .padding(.vertical, normalizeHeight(6))
                            .padding(.horizontal, RDLOlcu.yogunKartIcBosluk)
                            .overlay(vurusKenari(z.id))
                    }
                    hataSatiri
                }
            }
            odakKarti
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            cizimHatasi = nil
            taslak = nil
            oncekiIz = nil
            toast = nil
            vurus = nil
            onizlemeTiki += 1
        }
        .onAppear {
            gorunurMu = true
            if oncekiIz == nil { oncekiIz = izler }
            #if DEBUG
            // Vitrin (yalnız DEBUG): taslak hâllerinde fikstürün ham sürüklemesi bırakılmış sayılır (önizleme de fikstürden).
            if SKP17Vitrini.acik, let t = SKP17Vitrini.taslak { taslak = Taslak(a: t.a, b: t.b, dokunus: t.dokunus) }
            #endif
        }
        .onDisappear { gorunurMu = false }
        // KARAR 143 «yalnız taze olay»: arka plandan dönüş = yeniden açılış; arada biriken olaylar sessizce listeye işlenir.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
            oncekiIz = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in onde = true }
        .onChange(of: izler) { _, yeni in olaylariSoyle(yeni) }
        .onReceive(RealTimeCenter.shared.service.statePublisher.removeDuplicates().receive(on: DispatchQueue.main)) { yeni in
            #if DEBUG
            // Oturumsuz 375 pt cihaz karesi: panel soket yüzünden ÇEVRİMDIŞI'na düşmesin (grafik yine kendi hâlinde).
            if SKP17Vitrini.soketBagli { soket = .connected; return }
            #endif
            soket = yeni
        }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin, tik: onizlemeTiki)) {
            await onizlemeDongusu(etkin: onizlemeEtkin)
        }
    }

    // MARK: - Sunucunun verisi

    /// Ders sabiti `SYM` (sunucunun izlediği tek sembol); yoksa grafik çizilmez.
    private var sembol: String? {
        guard case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok else { return nil }
        return SKTerminalBeslemeSaati.temizle(s)
    }

    /// Dersin çizim aralığı `IV` (1sa) ve bakış aralığı `IV4` (4sa).
    private var iv: String? { SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }
    private var iv4: String? {
        guard case .metin(let s) = baglam.ders.sabitler["IV4"]?.deger ?? .yok else { return nil }
        return SKTrainGrafikSunum.aralik(s)
    }

    private var seferAcik: Bool { baglam.sefer.durum == .acik }
    private var onizlemeEtkin: Bool { seferAcik && gorunurMu && onde }

    /// Süren P17 turu (3 bölgesi dolmamış ya da puanlanıyor).
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .kabulRet && !$0.durum.bittiMi }
    }

    private var gorunur: SKTrainKabulRetGorunurDurumu? {
        surenTur.flatMap { SKTrainKabulRetGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne)) }
    }

    /// Seferin bütün P17 bölgeleri (süren + önceki turlar) — saf biçimde.
    private var tumBolgeler: [SKP17Sunum.Bolge] {
        baglam.sefer.turlar.filter { $0.kalip == .kabulRet }
            .flatMap { SKTrainKabulRetGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne))?.bolgeler ?? [] }
            .map(SKP17Sunum.bolge)
    }

    /// Liste: açıklar önce (n), sonuçlananlar son önce; en çok 3 (pilot `listZones`).
    private var liste: [SKP17Sunum.Bolge] { SKP17Sunum.liste(tumBolgeler) }

    private var canliFiyat: Double? { gorunur?.canli?.fiyat ?? onizleme?.canli?.fiyat }

    /// Grafiğin / önizlemenin ÇEVRİMDIŞI hâli (KARAR 97): okuma düştü, akış bağlı değil, önizleme OFFLINE dedi ya da ulaşılamadı.
    private var cevrimdisi: Bool {
        baglam.okumaHatasi != nil || soket != .connected || onizlemeOkunamadi || onizleme?.neden == .OFFLINE
    }

    private var cizimAraliginda: Bool { iv != nil && (aralik ?? iv) == iv }

    /// Pilot `canDraw` / `gOrtu`: çevrimdışı, sunucu «kilit kapalı» dedi, önizleme henüz yok ya da 4SA bakışı.
    private var kilitli: Bool {
        guard seferAcik else { return false }
        return SKP17Sunum.cizimKilitli(cevrimdisi: cevrimdisi, kilitAcik: onizleme?.kilitAcik, cizimAraligi: cizimAraliginda)
    }

    private func sabit(_ k: String) -> Double? { baglam.ders.sabitler[k]?.deger.sayi }

    private var aralikSn: Double? { (aralik ?? iv).flatMap(SKTrainGrafikSunum.aralikSaniye) }

    private var pencereBas: Double? {
        SKBolgeSunum.pencereBasMs(simdiMs: SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000,
                                  aralikSn: aralikSn, mumSayisi: SKTrainGrafigi.mumSayisi)
    }

    // MARK: - Fiyat + ATR(14) (pilot `fiyat-sat` :104-107)

    private var fiyatSatiri: some View {
        let dil = AppLocale.paraDili
        let atr = SKP17Sunum.atrBaslik(gorunurAtr: gorunur?.atr, onizlemeAtr: onizleme?.atr)
        return HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            // X287 (KARAR 161 f · B113): tur yokken grafiğin son değer etiketiyle AYNI tik; canlı tik yokken sunucunun değeri.
            // Çizim katmanının canlı çizgisi (`canliY`) sunucunun `canliFiyat`ında kalır.
            SKTrainEtiketOkuyucu(sembol: sembol.map(SKTerminalBeslemeSaati.temizle), acik: surenTur == nil) { etiket in
                let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: canliFiyat)
                Text(verbatim: cevrimdisi ? "—" : (f.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—"))
                    .rdlYazi(.buyukDeger)
                    .monospacedDigit()
                    .foregroundStyle(cevrimdisi ? Color.rdlSoluk : Color.rdlVeri)
                    .skTekSatir()
            }
            Spacer(minLength: normalizeWidth(8))
            // Pilot `'$'+f0(atrNow)` (:540): tam dolar, hane 0 (P09 ATR satırıyla aynı biçim).
            Text(AppLocale.t("sk.train.p17.atrBaslik", atr.map { SKSayi.fiyat($0, dil: dil, hane: 0) } ?? "—"))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    // MARK: - Grafik katmanları

    private var bantlarSunum: [SKP17Sunum.Bant] {
        var b = SKP17Sunum.bantlar(tumBolgeler, pencereBasMs: pencereBas)
        if taslak != nil, let t = onizleme?.taslak {
            b.append(SKP17Sunum.taslakBandi(y0: t.y0, y1: t.y1))
        }
        return b
    }

    private var bantlar: [SKTrainBandi] {
        let adlar = Dictionary(tumBolgeler.map { ($0.id, SKP17Sunum.ad(side: $0.side, n: $0.n)) }, uniquingKeysWith: { a, _ in a })
        return bantlarSunum.map {
            SKTrainBandi(id: $0.id, ust: $0.ust, alt: $0.alt, renkHex: SKP17Sunum.bantHex($0.rol), dolguOpakligi: $0.dolgu,
                         etiket: $0.rol == .taslak ? "?" : adlar[$0.id])
        }
    }

    /// Bantların kenarı + puanlanan bölgenin DÖNME EŞİĞİ (veri kesik) — sunucunun fiyatı.
    private var cizgiler: [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        for b in bantlarSunum where b.rol != .taslak {
            let renk = SKP17Sunum.bantHex(b.rol)
            let ad = tumBolgeler.first { $0.id == b.id }.map { SKP17Sunum.ad(side: $0.side, n: $0.n) } ?? ""
            c.append(SKFiyatCizgisi(id: "train.p17.\(b.id).ust", fiyat: b.ust, renkHex: renk, stil: .duz, baslik: ad))
            c.append(SKFiyatCizgisi(id: "train.p17.\(b.id).alt", fiyat: b.alt, renkHex: renk, stil: .duz, baslik: "", eksenEtiketi: false))
        }
        for z in tumBolgeler where z.st == "eval" {
            c.append(SKFiyatCizgisi(id: "train.p17.\(z.id).esik", fiyat: z.tutmaEsigi, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p17.donmeEsigi", value: "TURNS AT")))
        }
        return c
    }

    /// Değme noktaları (pilot amber daire): sunucunun `touchT`/`touchP`si, değdiği mumun açılışına oturur.
    private var degmeNoktalari: [SKTrainNoktasi] {
        tumBolgeler.compactMap { z in
            guard let t = z.touchT, let p = z.touchP,
                  let an = SKBolgeSunum.degmeMumu(touchTMs: t, aralikSn: aralikSn, pencereBasMs: pencereBas) else { return nil }
            return SKTrainNoktasi(id: "train.p17.\(z.id).degme", zamanSn: an, fiyat: p, renkHex: SKTemaHex.amber)
        }
    }

    // MARK: - Olay geri bildirimi (KARAR 143 · P04 kuralı)

    private var izler: [SKBolgeSunum.Iz] {
        baglam.sefer.turlar.filter { $0.kalip == .kabulRet }.flatMap { t in
            (SKTrainKabulRetGorunurDurumu(t.gorunurDurum.map(SKHamJSON.nesne))?.bolgeler ?? []).map {
                SKBolgeSunum.Iz(id: $0.id, turId: t.id, st: $0.st, touchT: $0.touchT, resT: $0.resT, turBitti: t.durum.bittiMi)
            }
        }
    }

    private func olaylariSoyle(_ yeni: [SKBolgeSunum.Iz]) {
        let olaylar = SKBolgeSunum.yeniOlaylar(eski: oncekiIz, yeni: yeni)
        oncekiIz = yeni
        guard let son = SKBolgeSunum.toastOlayi(olaylar) else { return }
        if let z = hamBolge(son.bolgeId), let metin = z.olay?.metin(baglam.ders.sonucCumleleri) {
            // d2 Q5: «Okuman doğru/yanlış» kuyruğu ayrı anahtar, sunucunun `dogru`sundan.
            let kuyruk = SKP17Sunum.kuyrukAnahtari(z.dogru).map { " " + AppLocale.t($0.0, value: $0.1) } ?? ""
            RDLMotion.akici(RDLMotion.reveal) { toast = SKTrainToastIcerigi(id: z.id + "·" + son.olay.rawValue, metin: metin + kuyruk) }
        }
        vurus = (son.bolgeId, Date())
        if let o = SKBolgeSunum.calinacak(olaylar) { SKKalipBolge.cal(o) }
    }

    private func hamBolge(_ id: String) -> SKTrainKabulRetGorunurDurumu.Bolge? {
        baglam.sefer.turlar.filter { $0.kalip == .kabulRet }
            .flatMap { SKTrainKabulRetGorunurDurumu($0.gorunurDurum.map(SKHamJSON.nesne))?.bolgeler ?? [] }
            .first { $0.id == id }
    }

    @ViewBuilder
    private func vurusKenari(_ id: String) -> some View {
        let sekil = RoundedRectangle(cornerRadius: normalize(8))
        if let v = vurus, v.id == id {
            switch SKBolgeSunum.vurusKipi(hareketAcik: EffectsSettings.motionOn, hareketiAzalt: hareketiAzalt) {
            case .ikiVurus:
                TimelineView(.animation(paused: false)) { an in
                    let p = SKBolgeSunum.vurusAmberi(gecen: an.date.timeIntervalSince(v.an)) ?? 0
                    sekil.stroke(Color.rdlCizgi, lineWidth: 1)
                        .overlay(sekil.stroke(Color.rdlAmber.opacity(p), lineWidth: 1))
                }
                .task(id: v.an) { await vurusuBitir(v.an) }
            case .tekGecis:
                sekil.stroke(Color.rdlAmber, lineWidth: 1)
                    .task(id: v.an) { await vurusuBitir(v.an) }
            }
        } else {
            sekil.stroke(Color.rdlCizgi, lineWidth: 1)
        }
    }

    private func vurusuBitir(_ an: Date) async {
        try? await Task.sleep(for: .seconds(SKBolgeSunum.vurusSuresi * Double(SKBolgeSunum.vurusTekrari)))
        guard !Task.isCancelled, vurus?.an == an else { return }
        withAnimation(RDLMotion.honest(RDLMotion.state, travel: false)) { vurus = nil }
    }

    // MARK: - Çizim (sürükle · dokun) — P04 deseni

    private var cizimKatmani: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.contentShape(Rectangle())
            if let t = surukleme {
                let kenar = StrokeStyle(lineWidth: 1, dash: SKBolgeSunum.taslakDeseni.map { CGFloat($0) })
                Rectangle()
                    .fill(Color.rdlAmber.opacity(SKP17Sunum.dolguTaslak))
                    .overlay(alignment: .top) { P17YatayCizgi().stroke(Color.rdlAmber, style: kenar).frame(height: 1) }
                    .overlay(alignment: .bottom) { P17YatayCizgi().stroke(Color.rdlAmber, style: kenar).frame(height: 1) }
                    .frame(maxWidth: .infinity)
                    .frame(height: max(2, abs(t.son - t.bas)))
                    .offset(y: min(t.bas, t.son))
                    .allowsHitTesting(false)
                if let taraf = SKP17Sunum.taslakTarafi(bas: Double(t.bas), son: Double(t.son), canliY: canliY.map(Double.init)) {
                    Text(verbatim: SKP17Sunum.tarafMetni(taraf) + "?")
                        .rdlYazi(.rozet)
                        .foregroundStyle(Color.rdlAmber)
                        .skSatirSarar(dogalEn: true)
                        .padding(.leading, normalizeWidth(4))
                        .offset(y: max(0, min(t.bas, t.son) - normalizeHeight(14)))
                        .allowsHitTesting(false)
                }
            }
            if seferAcik, cevrimdisi {
                kilitOrtusu
            }
        }
        // `highPriorityGesture`: oynatıcı `ScrollView` içinde — düz `.gesture` dikey sürüklemeyi kaydırmaya kaptırır.
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .updating($surukleme) { d, durum, _ in
                    guard !mesgul, !kilitli else { return }
                    durum = Surukleme(bas: d.startLocation.y, son: d.location.y)
                }
                .onEnded { d in
                    guard !mesgul, !kilitli else { return }
                    Task { await birak(Surukleme(bas: d.startLocation.y, son: d.location.y)) }
                }
        )
        .onChange(of: surukleme == nil) { _, bos in
            guard !bos else { return }
            Task {
                if let f = canliFiyat { canliY = await cevirici.y(f) } else { canliY = nil }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(kilitli ? Self.kilitMetni
                                 : AppLocale.t("sk.train.p17.ciz", value: "Drag over a past high or low to mark it, then call it.")))
    }

    static var kilitMetni: String {
        AppLocale.t("sk.train.p17.kilit.OFFLINE", value: "OFFLINE. Marking is locked until live data returns.")
    }

    /// Pilot `gOrtu` + `gOrtuT` (:108-109 · :542-544): yarı saydam örtü + tek satır.
    private var kilitOrtusu: some View {
        ZStack {
            Color.rdlOrtu.opacity(0.5)
            Text(verbatim: Self.kilitMetni)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))
        }
        .allowsHitTesting(false)
    }

    /// Dokunuş ile sürükleme arasındaki eşik (pt) — dokunuş yüzeyinin payı, fiyat değil.
    private static let dokunusPayi: CGFloat = 6

    /// Parmak kalktı: iki uç grafik ölçeğinden fiyata çevrilir, taslak kurulur, önizleme taslakla sorulur. İstek YOK
    /// (okuma seçilince gider; P04'ten farkı budur).
    private func birak(_ s: Surukleme) async {
        let dokunus = abs(s.son - s.bas) < Self.dokunusPayi
        guard let a = await cevirici.fiyat(s.bas), a > 0 else { return }
        var b = a
        if !dokunus {
            guard let son = await cevirici.fiyat(s.son), son > 0 else { return }
            b = son
        }
        cizimHatasi = nil
        taslak = Taslak(a: a, b: b, dokunus: dokunus)
        onizlemeTiki += 1
    }

    /// Okuma seçildi → `POST /sefer/:id/tur` (gövde TEK kurucudan). Kabul edilince taslak düşer, önizleme yeniden sorulur.
    private func oku(_ okuma: SKTrainKabulRetOkumasi) async {
        guard !mesgul, let t = taslak, let govde = SKTrainKabulRetIstek.karar(a: t.a, b: t.b, dokunus: t.dokunus, okuma: okuma) else { return }
        mesgul = true
        defer { mesgul = false }
        cizimHatasi = await baglam.turAc(govde)
        if cizimHatasi == nil { taslak = nil }
        onizlemeTiki += 1
    }

    /// YENİDEN: yerel; istek yok (plan §2.1).
    private func yeniden() {
        taslak = nil
        cizimHatasi = nil
        onizlemeTiki += 1
    }

    // MARK: - Önizleme ritmi (P09 emsali)

    private func onizlemeDongusu(etkin: Bool) async {
        #if DEBUG
        if SKP17Vitrini.acik {
            onizleme = SKP17Vitrini.onizleme
            onizlemeOkunamadi = false
            return
        }
        #endif
        guard etkin, SKTrainServisi.istenebilir else { return }
        var deneme = 0
        while !Task.isCancelled {
            var bekle: TimeInterval
            do {
                let sorgu = taslak.map { SKTrainKabulRetIstek.onizlemeSorgusu(a: $0.a, b: $0.b, dokunus: $0.dokunus) }
                    ?? SKTrainKabulRetIstek.taslaksizSorgu
                let o = try await SKTrainServisi.ortak.kabulRetOnizleme(seferId: baglam.sefer.id, sorgu: sorgu)
                if Task.isCancelled { return }
                onizleme = o
                onizlemeOkunamadi = false
                deneme = 0
                bekle = 15
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                default: break
                }
                // KARAR 97: sunucu cevap verdiyse (429 · 5xx) OFFLINE değil — önizleme düşer, kilit kapalı kalır; yalnız ağa
                // ulaşılamadıysa ÇEVRİMDIŞI.
                onizleme = nil
                onizlemeOkunamadi = !(error is APIError)
                deneme += 1
                bekle = IstekGeriCekilme.gecikme(deneme: deneme, sinirli: h == .sinirli, rastgele: Double.random(in: 0...1))
            }
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    // MARK: - Panel (pilot `renderPanel` :554-566)

    private var panel: SKP17Sunum.Panel {
        SKP17Sunum.panel(okumaDustu: baglam.okumaHatasi != nil, grafikCevrimdisi: soket != .connected || onizlemeOkunamadi,
                         onizlemeVar: onizleme != nil, onizlemeNeden: onizleme?.neden.map(\.rawValue), kayitBekleniyor: gorunur?.kayitBekleniyor ?? false,
                         taslakVar: taslak != nil, serbest: gorunur?.sayac.serbest ?? onizleme?.serbest)
    }

    @ViewBuilder
    private var durumSatiri: some View {
        if baglam.okumaHatasi == nil, tumBolgeler.contains(where: { SKP17Sunum.aktif($0.st) }) {
            Text(AppLocale.t("sk.train.p04.izliyor", value: "WATCHING YOUR ZONES"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    @ViewBuilder
    private var panelGovdesi: some View {
        let dil = AppLocale.paraDili
        switch panel {
        case .cevrimdisi:
            // Söz yalnız katalogdan (T5 doktrin taraması: Swift kaynağında varsayılan yok; P09 `offlineKorunur` emsali).
            Text(AppLocale.t("sk.train.p17.kilit.offlineKorunur"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber).fixedSize(horizontal: false, vertical: true)
        case .kayit:
            Text(AppLocale.t("sk.train.p17.kayitBekleniyor", value: "Missed stretch is being filled from the trade record. Zones wait."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber).fixedSize(horizontal: false, vertical: true)
        case .taslak:
            taslakKarti
        case .yukleniyor:
            Text(AppLocale.t("sk.train.p17.baglaniyor", value: "Connecting to live data…"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
        case .kilit(let neden):
            if let a = SKP17Sunum.kilitAnahtari(neden) {
                // HAZIR_DEGIL tutucusu sunucunun `kilitMum`u (kapının kendisi; KARAR 61). Alan yoksa (eski Server) sayı uydurulmaz: «—».
                Text(neden == "HAZIR_DEGIL"
                     ? AppLocale.t(a, onizleme?.kilitMum.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—")
                     : AppLocale.t(a))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).fixedSize(horizontal: false, vertical: true)
            } else {
                // Bu build'in tanımadığı kilit nedeni: uydurma söz yok, kilit yine kapalı (I-P09c emsali).
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
        case .bos(let serbest):
            Text(AppLocale.t("sk.train.p17.ciz", value: "Drag over a past high or low to mark it, then call it."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).fixedSize(horizontal: false, vertical: true)
            Text(AppLocale.t("sk.train.p17.yuva", serbest.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—",
                             sabit("MAXZ").map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"))
                .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
    }

    /// Taslak kartı (pilot :558-563): taraf rozeti + kıstırılmış aralık + «x ATR yükseklik» + soru ya da ret nedeni +
    /// KABUL · RET · YENİDEN alt alta. Aralık/taraf/boy/ret SUNUCUNUN önizlemesinden; gelmediyse «—» ve tuşlar kapalı.
    private var taslakKarti: some View {
        let dil = AppLocale.paraDili
        let t = onizleme?.taslak
        let ret = t?.ret.map(\.rawValue)
        let acik = SKP17Sunum.tusAcik(kilitAcik: onizleme?.kilitAcik ?? false, ret: ret, mesgul: mesgul, cevrimdisi: cevrimdisi)
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                if let t {
                    SKRozet(metin: SKP17Sunum.tarafMetni(t.side.rawValue), renk: SKP17Sunum.tarafRengi(t.side.rawValue), bicim: .dolgu)
                }
                Text(verbatim: t.map { SKP17Sunum.aralik($0.y0, $0.y1, dil: dil) } ?? "—")
                    .rdlYazi(.satir).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                Text(AppLocale.t("sk.train.p17.yukseklik", t.map { SKP17Sunum.yukseklik($0.wAtr, dil: dil) } ?? "—"))
                    .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Text(verbatim: retSatiri(ret))
                .rdlYazi(.satirMetni)
                .foregroundStyle(ret == nil ? Color.rdlMetin : Color.rdlZarar)
                .fixedSize(horizontal: false, vertical: true)
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p17.okuma.KABUL", value: "ACCEPTED"), renk: .rdlVurgu, bicim: .tus(golge: 4),
                          boy: .esnek(asgariYukseklik: 44), acik: acik, basisHaptigi: false) {
                Task { await oku(.KABUL) }
            }
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p17.okuma.RET", value: "REJECTED"), renk: .rdlVurgu, bicim: .tus(golge: 4),
                          boy: .esnek(asgariYukseklik: 44), acik: acik, basisHaptigi: false) {
                Task { await oku(.RET) }
            }
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p17.yeniden", value: "REDRAW"), renk: .rdlSoluk, bicim: .tus(golge: 4),
                          boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                yeniden()
            }
        }
    }

    /// Soru (taslak geçerli) ya da ret nedeninin sözü (`p17.ret.*`; FIYATA_YAKIN tutucusu ders sabiti `MINGAP`); bilinmeyen
    /// ret genel 400 satırı. Önizleme gelmediyse soru.
    private func retSatiri(_ ret: String?) -> String {
        guard let ret else { return AppLocale.t("sk.train.p17.taslak.soru", value: "How did price treat this level before?") }
        guard let a = SKP17Sunum.retAnahtari(ret) else { return SKTrainHatasi.gecersizKarar.metin }
        if ret == "FIYATA_YAKIN" {
            guard let esik = sabit("MINGAP") else { return SKTrainHatasi.gecersizKarar.metin }
            return AppLocale.t(a, SKSayi.sayi(esik, hane: 0...2, dil: AppLocale.paraDili))
        }
        return AppLocale.t(a)
    }

    // MARK: - Bölge satırları (pilot `renderList` :580-588)

    private func bolgeSatirlari(_ z: SKP17Sunum.Bolge) -> some View {
        let dil = AppLocale.paraDili
        let aktif = SKP17Sunum.aktif(z.st)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                SKRozet(metin: SKP17Sunum.ad(side: z.side, n: z.n), renk: aktif ? SKP17Sunum.tarafRengi(z.side) : .rdlSoluk, bicim: .dolgu)
                Text(verbatim: SKP17Sunum.okumaMetni(z.okuma))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                SKRozet(metin: SKP17Sunum.durumMetni(z.st), renk: SKP17Sunum.renk(SKP17Sunum.durumRolu(z.st)), nokta: aktif)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.bolge", SKP17Sunum.ad(side: z.side, n: z.n)),
                             deger: SKP17Sunum.aralik(z.y0, z.y1, dil: dil),
                             degerRengi: SKP17Sunum.tarafRengi(z.side))
            if z.st == "wait" {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.uzaklik", value: "DISTANCE TO FIRST TOUCH"),
                                 deger: SKP17Sunum.uzaklik(atr: z.uzaklikAtr, fiyat: z.uzaklikFiyat, dil: dil), degerRengi: .rdlVeri)
                SKOlcekCubugu(oran: SKBolgeSunum.yakinlik(uzaklikAtr: z.uzaklikAtr, far: sabit("FAR")), rol: .veri, boyut: .orta)
                kalanSure(gorunurBitis(z.id))
            } else if z.st == "eval" {
                if let n = SKP17Sunum.mum(st: z.st, closes: z.closes, k: z.puanMumu) {
                    Text(AppLocale.t("sk.train.p03.puan", SKSayi.sayi(Double(n), hane: 0, dil: dil), SKSayi.sayi(Double(z.puanMumu), hane: 0, dil: dil)))
                        .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                SKOlcekCubugu(oran: SKBolgeSunum.uzaklasma(bestAtr: z.bestAtr, away: sabit("AWAY")), rol: .amber, boyut: .orta)
            }
            if let olay = hamBolge(z.id)?.olay?.metin(baglam.ders.sonucCumleleri) {
                Text(verbatim: olay)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let d = z.dogru, let (a, v) = SKP17Sunum.kuyrukAnahtari(d) {
                Text(AppLocale.t(a, value: v))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(SKP17Sunum.renk(SKP17Sunum.dogruRolu(d)))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Bekleyen bölgenin sunucu `bitisMs`i (SINANMADI anı).
    private func gorunurBitis(_ id: String) -> Date? {
        hamBolge(id)?.bitisMs.map { Date(timeIntervalSince1970: $0 / 1000) }
    }

    /// SINANMADI'ya geri sayım — sunucunun `bitisMs`i; yalnız gösterim (P04 satırı, aynı anahtar).
    @ViewBuilder
    private func kalanSure(_ bitis: Date?) -> some View {
        if let bitis {
            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                Text(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalan(bitis, simdi: SKTrainZaman.simdi(an.date))))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(SKTrainZaman.simdi(an.date))))
                    .skTekSatir()
                    .accessibilityLabel(AppLocale.t("sk.train.p04.kalanSure", SKM3Bicim.kalanSesli(bitis, simdi: SKTrainZaman.simdi(an.date))))   // X347: VoiceOver kısaltmasız süre
            }
        }
    }

    /// Pilot `.bos` (:582): kesikli çerçeve, başlık (P04 ortak sözü) + P17'nin satırı.
    private var bosListe: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("sk.train.p04.bos.baslik", value: "NO ZONES YET"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(AppLocale.t("sk.train.p17.bos.metin", value: "Your called zones and their distance to price show here."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(12))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = cizimHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    private var rozet: SKRozet? {
        guard seferAcik else { return nil }
        guard surenTur != nil else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlSoluk)
        }
        return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    // MARK: - Kare 3 · Okuman ve değme anı (pilot `renderF3` :621-651)

    @ViewBuilder
    private var odakKarti: some View {
        let dil = AppLocale.paraDili
        let k = sabit("K").map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"
        if let z = SKP17Sunum.odak(tumBolgeler) {
            SKYuzeyKarti(baslik: AppLocale.t("sk.train.p17.okumanBaslik", value: "Your read"),
                         rozet: SKRozet(metin: SKP17Sunum.durumMetni(z.st), renk: SKP17Sunum.renk(SKP17Sunum.durumRolu(z.st)),
                                        nokta: SKP17Sunum.aktif(z.st))) {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text(verbatim: SKP17Sunum.ad(side: z.side, n: z.n) + " · " + SKP17Sunum.tarafMetni(z.side))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKP17OkumaSatirlari(bolge: z)
                    SKP17DegmeSatirlari(bolge: z, far: sabit("FAR"), away: sabit("AWAY"))
                    Text(AppLocale.t("sk.train.p17.donmeNotu", k))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).fixedSize(horizontal: false, vertical: true)
                }
            }
        } else {
            SKYuzeyKarti(baslik: AppLocale.t("sk.train.p17.okumanBaslik", value: "Your read"),
                         rozet: SKRozet(metin: "—", renk: .rdlSoluk)) {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text(AppLocale.t("sk.train.p17.bolgeYok", value: "NO ZONE YET"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(AppLocale.t("sk.train.p17.okumaIpucu",
                                     value: "Mark a past level on the live chart and call it. Its history is measured here when you lock."))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).fixedSize(horizontal: false, vertical: true)
                    SKP17OkumaSatirlari(bolge: nil)
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p04.degdi", value: "TOUCHED"), deger: "—")
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.tablo.mum", value: "CANDLE"), deger: "—")
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.donmeEsigi", value: "TURNS AT"), deger: "—")
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p17.gecmeKapanisi", value: "THROUGH IF A CLOSE PASSES"), deger: "—")
                    Text(AppLocale.t("sk.train.p17.donmeNotu", k))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Sürüklemenin iki dikey ucu (grafik içi pt).
private struct Surukleme: Equatable {
    let bas: CGFloat
    let son: CGFloat
}

/// Bırakılan taslak — sunucuya giden ham iki fiyat + dokunuş (önizleme sorgusu ve karar gövdesi aynı üçlüden).
private struct Taslak: Equatable {
    let a: Double
    let b: Double
    let dokunus: Bool
}

/// Taslağın kesik kenarı — yatay tek çizgi (pilot `setLineDash([4,3])`).
private struct P17YatayCizgi: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        return p
    }
}
