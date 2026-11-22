//
//  SKTrainGrafigi.swift
//  CryptoHighway · Satoshi's Keyboard · Train kalıp grafiği (R3 · Blok 544)
//
//  ═══ NE (R3-PLAN (b) · KARAR 142) ═══════════════════════════════════════════
//  Train kalıplarında grafik DERSİN ARALIĞINDA MUMDUR: aralık dersin `IV`
//  sabitinden (sunucunun ders detayı; P01/P02/P03/P05 15m, P04 5m — burada
//  yazılı değil). Motor `TradingChart` `.mum` (LightweightCharts
//  CandlestickSeries): yükselen `veri`, düşen `zarar`, fitil + gövde. İsteğe
//  bağlı hacim şeridi (P03; ayrı ölçek, ortalama = sunucunun sayısı) ve bant
//  katmanı (P03/P04 bölge dolgusu; SwiftUI, fiyat↔y grafik motorunun ölçeği).
//  Terminal `SKFiyatGrafigi` ve CH 1.3 grafikleri DEĞİŞMEZ (`.alan` varsayılan).
//
//  ═══ VERİ ════════════════════════════════════════════════════════════════
//  Açılışta `GET /market/klines?symbol&interval=IV&limit=40` (kapanmış mumlar +
//  oluşan mum, hacimli; pilot `_canli.js` 39 + 1). Canlı tik (terminalin aynı
//  ≤ 4 Hz `throttle`'ı, yeni zamanlayıcı YOK) son mumun kapanışını/fitilini
//  günceller. Tik yeni aralığa düşünce oluşan mum açılır VE geçmiş yeniden
//  istenir: kapanan mum sunucunun kesin değerine (hacim dahil) oturur.
//  Oluşan mumun hacmi tikten uydurulmaz: sunucunun son okumasıdır.
//  Sunucu önbelleği aralığın yarısı kadar eski dönebilir: bayat yanıt canlı
//  tikin açtığı mumu silmez (`gecmisBirlestir`, Blok 578 · X148).
//
//  ═══ DÜRÜSTLÜK (KARAR 97 aynen) ═══════════════════════════════════════════
//  OFFLINE: son görülen mumlar + hacim + bantlar SOLUK, üstte fiyat + yaş
//  satırı (`SKGrafikCanlilikKatmani`, terminalin aynı yaprağı). Geçmiş yoksa
//  grafik boş, tek satır. Dersin `IV`'si yoksa istek KURULMAZ («kaynak yok»).
//
//  ═══ ÖLÇEK ═══════════════════════════════════════════════════════════════
//  Fiyat ekseni dikey sürüklemesi Train'de kapalı (`fiyatEkseniOlceklenir:
//  false`, sk-lwc-dikey cb4a98ff; `lwc_dikey_guard` L6) — bu sarmalayıcı
//  bayrağı çağırana açmaz.
//

import Combine
import FirebaseAuth
import SwiftUI

// MARK: - Bant (P03/P04 dolgu katmanı)

/// Grafikte iki fiyat arasında dolgu. Renk TEMADAN (`SKTemaHex`) gelir.
struct SKTrainBandi: Equatable, Identifiable {
    let id: String
    let ust: Double
    let alt: Double
    let renkHex: String
    /// Dolgu opaklığı (pilot: aralık .09, sonuçlanmış bölge .10).
    let dolguOpakligi: Double
    /// Brif 545 · bant tümüyle ekran dışındaysa kenarda «ad ↑/↓» (pilot P04-T013:509-511); `nil` = etiket yok.
    var etiket: String? = nil
    /// Brif 549 (denetim K9 c · pilot P03-T014:596 `i0`): dolgu yalnız SON n mumun üstünde (oluşan mum dahil); `nil` = tam
    /// genişlik (P04 birebir). Başlangıç x'i grafiğin kendi mumundan, aynı toplu ölçümde.
    var sonMumSayisi: Int? = nil
    /// I-P09a (P09-PLAN §4 S6 · O6): dolgu bu BAR zamanından (UTC sn, mumun açılışı) başlar — sunucu her aralık için
    /// barı verir (`baslangic {15m, 1h}`), istemci bölmez (KARAR 61). Bar görünen mumların solundaysa sol kenar;
    /// `nil` = bu seçenek yok (P03/P04 birebir). `sonMumSayisi` ile birlikte verilmez.
    var baslangicSn: TimeInterval? = nil
}

/// Brif 545 · grafikte dolu daire (P04 değme noktası: pilot amber, r 3,5). Zaman bir mumun açılışı (UTC sn).
struct SKTrainNoktasi: Equatable, Identifiable {
    let id: String
    let zamanSn: TimeInterval
    let fiyat: Double
    let renkHex: String
}

// MARK: - Görünüm

struct SKTrainGrafigi: View {
    let sembol: String
    /// Dersin `IV` sabiti (`SKTrainGrafikSunum.aralik(_:)`); `nil` = kaynak yok.
    let aralik: String?
    var cizgiler: [SKFiyatCizgisi] = []
    var bantlar: [SKTrainBandi] = []
    /// Brif 546 · dikey zaman çizgileri (katman `SKTrainGrafigi+Dikey.swift`).
    var dikeyler: [SKTrainDikeyi] = []
    /// Hacim şeridi açık mı (P03).
    var hacim = false
    /// Sunucunun ortalama hacmi (P03 `karar.ortHacim`); çizgi yalnız bununla.
    var ortalamaHacim: Double? = nil
    /// P04 sürükle-çiz: dokunuş → fiyat (`SKKalipBolge` kendi örneğini verir).
    var cevirici: SKGrafikCevirici? = nil
    /// Brif 545 · P04 değme noktaları (bant katmanıyla aynı ölçümde konumlanır).
    var noktalar: [SKTrainNoktasi] = []
    /// Brif 549 · P03 olay mumu ▲/▼ (`SKTrainGrafigi+Isaret.swift`); boşken ölçüm bugünküyle birebir.
    var isaretler: [SKTrainIsareti] = []
    /// Ana seri: `.mum` (beş ders, bugünkü) · `.cizgi` (zamana-yayma koşusu, KARAR 142 yazılı istisnası).
    var seri: Seri = .mum
    /// Okunan / tutulan mum sayısı; varsayılan `Self.mumSayisi` (beş ders birebir). Kurulum grafiği
    /// sunucunun `KUR_MUM_N` sabitini verir.
    var mumSayisi: Int = SKTrainGrafigi.mumSayisi
    /// S1 (P06-PLAN §4): koşu grafiği sunucunun başlangıç anından (`klines(startTime)`); `nil` = son `mumSayisi` mum (beş ders).
    var baslangicMs: Int? = nil
    /// I-P08a (P08-PLAN §4 S3): mum kaynağı. `.spot` (bugünkü, altı ders birebir: `/market/klines` + spot WS tiki) ·
    /// `.perpMark` (P08: `/market/mark-klines`; canlı tik spot WS'ten DEĞİL, çağıranın verdiği sunucu mark'ından —
    /// `gorunurDurum.markFiyat`). Spot ile perp karışmaz: perp kaynakta spot tik hiç uygulanmaz.
    var kaynak: Kaynak = .spot

    enum Seri: Equatable { case mum, cizgi }
    enum Kaynak: Equatable {
        case spot
        case perpMark(canli: Double?)

        var perp: Bool {
            if case .perpMark = self { return true }
            return false
        }
        var canliMark: Double? {
            if case .perpMark(let c) = self { return c }
            return nil
        }
    }

    @State private var mumlar: [Candle] = []
    @State private var gorunur = false
    /// ⚠ `\.scenePhase` bu uygulamada hep `.background` döner — bildirim okunur.
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var yuklemeNotu: SKTerminalHatasi?
    @State private var yukluAnahtar = ""
    @State private var uyandirma = 0
    @State private var sonSoket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value
    /// Ö1 (sk-acilis-perf): grafik görünür olduğu turdan SONRAKİ turda kurulur.
    @State private var grafikHazir = false
    @State private var cizimYok = false
    /// X381 (denetim 2): Terminal grafiğiyle aynı rol — motor ilk dolu veriyi yazana dek «yükleniyor».
    @State private var cizildi = false
    @State private var cevrimdisi = false
    /// X249 (S9b): sembol sessiz (LAST TRADE) — katmandan yalnız değişince; son değer etiketi soluk.
    @State private var sonIslem = false
    /// X272 (KARAR 97): bu açılışta (anahtarın ilk yüklemesi · görünür + önde oluş) grafiğe canlı tik uygulandı mı. Açılışta
    /// son mumun kapanışı sunucu yanıtıdır (önbellek, yaşı bilinmez); ilk tike dek son değer etiketi soluk.
    @State private var canliTikUygulandi = false
    /// X287 (B102): beslemenin kesintisiz başladığı an (görünür + önde oluş · soketin yeniden bağlanışı), sn. Bundan önce
    /// başlamış dilimde tikle açılan mumun açılışı ilk görülen tiktir → tek düzeltme okuması (`boslukDuzeltmesi`).
    @State private var etkinlesme: Double = 0
    /// X287 (B102): bekleyen düzeltme okuması (yanıt o mumu taşıyınca düşer).
    @State private var duzeltme: SKTrainGrafikSunum.Duzeltme?
    /// Bant katmanı için kendi çeviricisi (çağıran vermediyse).
    @State private var kendiCevirici = SKGrafikCevirici()
    /// Bant kimliği → grafikteki dikey konum (üst y, yükseklik).
    @State private var bantKonumlari: [String: SKTrainGrafikSunum.Konum] = [:]
    /// Nokta kimliği → (x, y).
    @State private var noktaKonumlari: [String: CGPoint] = [:]
    /// Brif 549 · işaret kimliği → (x, fitil ucu y).
    @State private var isaretKonumlari: [String: CGPoint] = [:]
    /// Brif 549 · bant kimliği → dolgunun başladığı x (`sonMumSayisi`); yoksa sol kenar.
    @State private var bantBaslangiclari: [String: CGFloat] = [:]
    /// Brif 549 · K3: fiyat çizgilerinin y'si (işaret, çizgi etiketlerinin dışına itilir).
    @State private var cizgiYleri: [CGFloat] = []
    @State private var eksenGenisligi: CGFloat = 0

    /// Pilot `_canli.js` / P03 `drawChart`: kapanmış 39 + oluşan 1.
    static let mumSayisi = 40
    /// LWC zaman ekseni satırının yüksekliği (+ pay) — ekran dışı «↓» etiketi bunun üstünde (545 d1 K2).
    static let zamanEkseniPayi: CGFloat = normalizeHeight(32)

    private var etkin: Bool { gorunur && onde }
    private var anahtar: String {
        "\(sembol)|\(aralik ?? "")|\(baslangicMs.map(String.init) ?? "")" + (kaynak.perp ? "|perp" : "")
    }
    private var aktifCevirici: SKGrafikCevirici { cevirici ?? kendiCevirici }
    /// Brif 549 (canlı pencere 22:47 · P03 sekme geçişi): sembol değiştiği renderda `mumlar` hâlâ ESKİ sembolündür;
    /// `TradingChart` keyChanged'i eski mumlarla `setData` yapıp yeni sembolü «yüklendi» sayıyordu → yeni mumlar aynı
    /// sayıda gelince yalnız son mum güncelleniyor, eski seri (log eksen 2k–125k) kalıyordu. Yüklenen anahtar şimdiki
    /// değilse mum YOK: `TradingChart`ın kendi «boş mumla geçişte setData atla» kuralı (2026-05-07) devreye girer.
    /// Sembolü sabit derslerde (P01/P02/P04/P05) ilk yüklemeden sonra hep `mumlar` — birebir.
    private var gorunenMumlar: [Candle] { SKTrainSembolGecisi.mumlar(mumlar, yukluAnahtar: yukluAnahtar, anahtar: anahtar) }
    /// X287 (KARAR 161 f): son değer etiketinin canlı değeri (yoksa `nil`) — kalıp başlığı `SKTrainGrafikEtiketi`nden okur.
    private var canliEtiketDegeri: Double? {
        SKTrainGrafikSunum.canliEtiket(son: gorunenMumlar.last?.close, canliTikUygulandi: canliTikUygulandi,
                                       cevrimdisi: cevrimdisi, perp: kaynak.perp)
    }

    var body: some View {
        grafik
            .frame(height: normalize(240))
            .overlay { bantKatmani }
            .overlay { SKTrainDikeyKatmani(dikeyler: dikeyler, cevirici: aktifCevirici, tetik: (mumlar.last?.openTime ?? 0) + Double(mumlar.count)) }
            // Brif 545 · 544 denetimi K1: bant yalnız tikte ölçülüyordu → boyut değişiminde (döndürme, yan panel)
            // bayat kalıyordu. Boyut değişince LWC yeniden yerleşir; ölçüm bir runloop sonra (ölçek oturduktan sonra).
            .onGeometryChange(for: CGSize.self, of: { $0.size }) { _ in
                guard !bantlar.isEmpty || !noktalar.isEmpty || !isaretler.isEmpty else { return }
                DispatchQueue.main.async { Task { await bantlariOlc() } }
            }
            .overlay(alignment: .topLeading) {
                SKGrafikCanlilikKatmani(sembol: sembol, mumVar: !gorunenMumlar.isEmpty, not: yuklemeNotu, cizimYok: cizimYok, cizildi: cizildi,
                                        cevrimdisi: $cevrimdisi, sonIslem: $sonIslem)
            }
            .onAppear {
                gorunur = true
                if !grafikHazir { DispatchQueue.main.async { grafikHazir = true } }
            }
            .onDisappear { gorunur = false }
            // X287 (KARAR 161 f · B113): etiketin canlı değeri kalıp başlığına (yaprak okur); ekrandan çıkınca düşer. Perp
            // grafiği (mark) yazmaz — başlık spot son işlemi söyler, aynı sembolün spot kaydını ezmez.
            .onChange(of: canliEtiketDegeri, initial: true) { _, f in if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, f) } }
            .onDisappear { if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, nil) } }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            .task(id: "\(anahtar)|\(etkin)|\(uyandirma)") {
                guard etkin else { return }
                await IstekGeriCekilme.kos(
                    etkin: { etkin },
                    getir: { await yukle() },
                    uyu: { try await Task.sleep(for: .seconds($0)) })
            }
            // X272: görünmezken / arkadayken tik uygulanmaz — geri gelişte açılış yeniden sayılır (etiket ilk tike dek soluk).
            .onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }
            // X287 (B102): boşluk burada biter — bundan önce başlamış dilimde açılan mum düzeltme okuması ister.
            .onChange(of: etkin) { _, e in if e { etkinlesme = Date().timeIntervalSince1970 } }
            // X287 (B102): boşluktan sonra açılan mumun TEK düzeltme okuması — önbellek (aralık / 2) dolunca, görünürken.
            .task(id: duzeltme) {
                guard let d = duzeltme else { return }
                let bekle = d.an - Date().timeIntervalSince1970
                if bekle > 0 { try? await Task.sleep(for: .seconds(bekle)) }
                guard !Task.isCancelled, duzeltme == d else { return }
                duzeltme = nil
                if etkin { uyandirma += 1 }
            }
            .onChange(of: bantlar) { _, _ in Task { await bantlariOlc() } }
            .onChange(of: noktalar) { _, _ in Task { await bantlariOlc() } }
            .onChange(of: isaretler) { _, _ in Task { await bantlariOlc() } }
            #if DEBUG
            .task { await SKTrainGrafikKopruOlcumu.kos() }
            #endif
            .onReceive(RealTimeCenter.shared.service.statePublisher
                .removeDuplicates()
                .receive(on: DispatchQueue.main)) { s in
                guard s != sonSoket else { return }
                let baglandi = s == .connected
                sonSoket = s
                if baglandi, etkin, mumlar.isEmpty, yuklemeNotu != .hesapGerekli { uyandirma += 1 }
                // X287 (B102): soket koptuysa tikler gelmedi — boşluk yeniden bağlanışta biter.
                if baglandi { etkinlesme = Date().timeIntervalSince1970 }
            }
            .onReceive(RealTimeCenter.shared.service.marketPriceUpdates
                .throttle(for: .seconds(SKFiyatGrafigi.tikAraligi), scheduler: DispatchQueue.main, latest: true)) { fiyatlar in
                guard !kaynak.perp, gorunur, yukluAnahtar == anahtar, let sn = aralik.flatMap(SKTrainGrafikSunum.aralikSaniye) else { return }
                guard let f = fiyatlar.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == sembol })?.value, f > 0 else { return }
                tikUygula(f, aralikSn: sn)
            }
            // I-P08a: perp kaynakta canlı tik sunucunun mark'ı (çağıran `gorunurDurum` tazelendikçe verir).
            .onChange(of: kaynak.canliMark) { _, f in
                guard kaynak.perp, gorunur, yukluAnahtar == anahtar, let f, f > 0,
                      let sn = aralik.flatMap(SKTrainGrafikSunum.aralikSaniye) else { return }
                tikUygula(f, aralikSn: sn)
            }
    }

    @ViewBuilder private var grafik: some View {
        if grafikHazir, let aralik {
            let renk = SKTrainGrafikSunum.renkler(cevrimdisi: cevrimdisi, veri: SKTemaHex.veri, zarar: SKTemaHex.zarar,
                                                  soluk: SKGrafikCanlilikKatmani.solukRenk)
            TradingChart(candles: gorunenMumlar, symbol: sembol, interval: aralik, dil: AppLocale.paraDili,
                         fiyatCizgileri: cizgiler,
                         cizimHatasi: { cizimYok = true },
                         ilkCizim: { cizildi = true },
                         cevirici: aktifCevirici,
                         fiyatEkseniOlceklenir: false,
                         seriTuru: seri == .cizgi ? .cizgi(hex: renk.yukselen) : .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen),
                         hacim: hacim ? TradingChart.Hacim(
                            yuksekHex: renk.yukselen, dusukHex: SKTemaHex.soluk, ortalama: ortalamaHacim,
                            ortalamaHex: cevrimdisi ? renk.yukselen : SKTemaHex.amber,
                            ortalamaBaslik: AppLocale.t("sk.train.etiket.ortalama", value: "AVG")) : nil,
                         olcekDegisti: bantlar.isEmpty && noktalar.isEmpty && isaretler.isEmpty ? nil : { Task { await bantlariOlc() } },
                         sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,
                                                                            perp: kaynak.perp, canliMark: kaynak.canliMark,
                                                                            canliTikUygulandi: canliTikUygulandi)
                             ? SKGrafikCanlilikKatmani.solukRenk : nil)
        } else {
            Color.clear
        }
    }

    /// Bantlar mumların ARKASINDA görünmez (WKWebView üstte çizer) → üstte, yarı
    /// saydam dolgu; fiyat ekseni şeridine taşmaz. OFFLINE örtüsü bunun üstünde.
    private var bantKatmani: some View {
        GeometryReader { geo in
            // 545 d1 K2: çizim alanı zaman ekseni satırının ÜSTÜ — bant, değme noktası ve ekran dışı kararı eksene binmez.
            let alan = max(0, geo.size.height - Self.zamanEkseniPayi)
            ForEach(bantlar) { b in
                if let k = bantKonumlari[b.id] {
                    if let kes = SKTrainGrafikSunum.kirp(k, yukseklik: alan) {
                        let bx = bantBaslangiclari[b.id] ?? 0
                        Rectangle()
                            .fill(Color(hex: b.renkHex).opacity(b.dolguOpakligi))
                            .frame(width: max(0, geo.size.width - eksenGenisligi - bx), height: kes.yukseklik)
                            .offset(x: bx, y: kes.y)
                    } else if let e = b.etiket, let yon = SKTrainGrafikSunum.ekranDisi(k, yukseklik: alan) {
                        // Pilot `up?pad+9:dn?H-pad-3` — üstteyse üst kenarda «↑», alttaysa alt kenarda «↓».
                        Text(verbatim: e + (yon == .ust ? " ↑" : " ↓"))
                            .rdlYazi(.rozet)
                            .foregroundStyle(Color(hex: b.renkHex))
                            .skSatirSarar(dogalEn: true)
                            .padding(.leading, normalizeWidth(4))
                            .frame(maxHeight: .infinity, alignment: yon == .ust ? .top : .bottom)
                            // 545 d1 K2: alttaki etiket zaman ekseni satırına biniyordu → eksenin üstünde durur.
                            .padding(.top, RDLOlcu.yogunKartIcBosluk)
                            .padding(.bottom, Self.zamanEkseniPayi)
                    }
                }
            }
            ForEach(noktalar) { n in
                if let p = noktaKonumlari[n.id], p.y >= 0, p.y <= alan {
                    Circle()
                        .fill(Color(hex: n.renkHex))
                        .frame(width: 7, height: 7)
                        .position(p)
                }
            }
            SKTrainIsaretKatmani(isaretler: isaretler, konumlar: isaretKonumlari, alan: alan, cizgiYleri: cizgiYleri)
        }
        .allowsHitTesting(false)
    }

    /// Bantların kenarları + noktaların fiyatı grafik motorunun ölçeğinden — Brif 545 · K1: TOPLU (`yler`: en düşük
    /// ve en yüksek fiyat motordan, aradakiler aynı log ölçekten). Tik başına köprü çağrısı 2·bant + 1 → 2 + 1 (+ nokta
    /// başına 1 `x`). Boyut değişimi (döndürme) yeniden ölçtürür; P04'te çizim katmanı dokunuşu aldığından grafik
    /// kaydırılmaz/kıstırılmaz (ölçek yalnız tikte ve boyutta değişir).
    @MainActor private func bantlariOlc() async {
        guard !bantlar.isEmpty || !noktalar.isEmpty || !isaretler.isEmpty else {
            if !bantKonumlari.isEmpty { bantKonumlari = [:] }
            if !noktaKonumlari.isEmpty { noktaKonumlari = [:] }
            if !isaretKonumlari.isEmpty { isaretKonumlari = [:] }
            return
        }
        #if DEBUG
        SKTrainGrafikKopruOlcumu.olcum(bant: bantlar.count)
        #endif
        // Brif 549: işaretlerin fitil ucu aynı toplu `yler` çağrısına eklenir (boşken liste bugünküyle birebir).
        let isaretMumlari = gorunenMumlar.map { SKTrainIsaretSunum.Mum(acilis: $0.openTime, high: $0.high, low: $0.low) }
        let olculen = isaretler.compactMap { s in
            SKTrainIsaretSunum.fiyat(zamanSn: s.zamanSn, yukari: s.yukari, mumlar: isaretMumlari).map { (s, $0) }
        }
        // K3: işaret varken çizgi fiyatları da aynı çağrıda (etiketlerden kaçınma); işaret yokken liste bugünküyle birebir.
        let kacin = olculen.isEmpty ? [] : cizgiler.map(\.fiyat)
        let fiyatlar = bantlar.flatMap { [$0.ust, $0.alt] } + noktalar.map(\.fiyat) + olculen.map(\.1) + kacin
        let yler = await aktifCevirici.yler(fiyatlar)
        var yeni: [String: SKTrainGrafikSunum.Konum] = [:]
        for (i, b) in bantlar.enumerated() {
            guard let y1 = yler[2 * i], let y2 = yler[2 * i + 1] else { continue }
            yeni[b.id] = SKTrainGrafikSunum.konum(y1, y2)
        }
        var noktaYeni: [String: CGPoint] = [:]
        for (i, n) in noktalar.enumerated() {
            guard let y = yler[2 * bantlar.count + i], let x = await aktifCevirici.x(zamanSn: n.zamanSn) else { continue }
            noktaYeni[n.id] = CGPoint(x: x, y: y)
        }
        var isaretYeni: [String: CGPoint] = [:]
        for (i, o) in olculen.enumerated() {
            guard let y = yler[2 * bantlar.count + noktalar.count + i], let x = await aktifCevirici.x(zamanSn: o.0.zamanSn) else { continue }
            isaretYeni[o.0.id] = CGPoint(x: x, y: y)
        }
        if isaretYeni != isaretKonumlari { isaretKonumlari = isaretYeni }
        let cy = yler.suffix(kacin.count).compactMap { $0 }
        if cy != cizgiYleri { cizgiYleri = cy }
        var bas: [String: CGFloat] = [:]
        for b in bantlar {
            // Dolgu, son n mumun ilkinin sol kenarından başlar: ilk mum ile bir önceki mumun ortası (pilot `i0*cw`).
            // I-P09a: ya da sunucunun verdiği bar zamanının mumundan (aynı orta-nokta kuralı; bölme yok).
            let acilislar = gorunenMumlar.map(\.openTime)
            let m = b.baslangicSn.flatMap { SKTrainIsaretSunum.barMumlari(bar: $0, acilislar: acilislar) }
                ?? b.sonMumSayisi.flatMap { SKTrainIsaretSunum.baslangicMumlari(son: $0, acilislar: acilislar) }
            guard let m, let onceki = m.onceki, let x1 = await aktifCevirici.x(zamanSn: m.ilk),
                  let x0 = await aktifCevirici.x(zamanSn: onceki) else { continue }
            bas[b.id] = max(0, (x0 + x1) / 2)
        }
        if bas != bantBaslangiclari { bantBaslangiclari = bas }
        if !bantlar.isEmpty, let g = await aktifCevirici.eksenGenisligi(), g != eksenGenisligi { eksenGenisligi = g }
        if yeni != bantKonumlari { bantKonumlari = yeni }
        if noktaYeni != noktaKonumlari { noktaKonumlari = noktaYeni }
    }

    private func yukle() async -> IstekGeriCekilme.Sonuc {
        guard let aralik else {
            yuklemeNotu = .kaynakYok
            return .kalici
        }
        guard SKPiyasaServisi.ortak.baglanabilir else {
            yuklemeNotu = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        let istenen = anahtar
        do {
            let ham = kaynak.perp
                ? try await SKPiyasaServisi.ortak.markKlines(sembol: sembol, aralik: aralik, limit: mumSayisi)
                : try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: aralik, limit: mumSayisi, baslangicMs: baslangicMs)
            let yeni: [Candle] = ham.compactMap { m in
                guard let s = SKTrainGrafikSunum.mum(acilisMs: m.openTime, open: m.open, high: m.high, low: m.low,
                                                     close: m.close, hacim: m.volume, kapanisMs: m.closeTime) else { return nil }
                return Candle(openTime: s.acilis, open: s.open, high: s.high, low: s.low, close: s.close,
                              volume: s.hacim, quoteVolume: 0, closeTime: s.kapanis, takerBuyQuoteVolume: 0)
            }
            guard istenen == anahtar else { return .dolu }
            // Boş yanıt aynı piyasanın son görülen mumlarını silmez (soluk durur).
            // X272: anahtarın ilk yüklemesi yeni açılıştır — son mum yanıtın, etiket ilk canlı tike dek soluk.
            if yukluAnahtar != anahtar, canliTikUygulandi { canliTikUygulandi = false }
            if yukluAnahtar != anahtar { mumlar = yeni }
            // X148 (578): bayat önbellek yanıtı canlı tikin açtığı mumu silmez (`gecmisBirlestir`).
            else if !yeni.isEmpty {
                mumlar = SKTrainGrafikSunum.gecmisBirlestir(yerel: mumlar.map(Self.sunumMumu), yeni: yeni.map(Self.sunumMumu),
                                                            n: mumSayisi).map(Self.grafikMumu)
            }
            // X287 (B102): yeni anahtarın düzeltmesi yok; yanıt bekleyen mumu taşıyorsa gerçek açılış geldi, okuma düşer.
            if yukluAnahtar != anahtar || SKTrainGrafikSunum.duzeltmeKarsilandi(duzeltme, yanitAcilislari: yeni.map(\.openTime)) {
                duzeltme = nil
            }
            yukluAnahtar = anahtar
            // I-P08a: perp mark fiyatı spot «son görülen» kaydına yazılmaz (terminal/katman spot okur; birimler karışmaz).
            if !kaynak.perp {
                // X150 (KARAR 97 · RN 573 `sonGorulen` eşi): son görülen = anı KESİN bilinen en yeni gerçek gözlem. Yanıttan
                // yalnız kesin kapanmış mum (yanıtın sonuncusu hiç değil — bayat önbellekte oluşuyordu); canlı tik yeniyse o kalır.
                let tik = SKGrafikSonNokta.ortak.oku(sembol).map { SKTrainGrafikSunum.Gozlem(fiyat: $0.fiyat, an: $0.an) }
                if let g = SKTrainGrafikSunum.sonGorulen(tik: tik, mumlar: yeni.map(Self.sunumMumu),
                                                         simdi: Date().timeIntervalSince1970), g != tik {
                    SKGrafikSonNokta.ortak.yaz(sembol, fiyat: g.fiyat, an: g.an)
                }
            }
            yuklemeNotu = yeni.isEmpty ? .kaynakYok : nil
            return yeni.isEmpty ? .bos : .dolu
        } catch {
            // 571 (X133 deseni): görünüm/anahtar değişince `.task(id:)` iptal olur — iptal «ulaşılamadı» değil; nota ve
            // son mumlara dokunmaz, yeniden sorma döngüsü de biter (yeni görev kendisi sorar).
            if Task.isCancelled { return .kalici }
            if yukluAnahtar != anahtar { mumlar = [] }
            let not = SKTerminalHatasi.sinifla(error)
            yuklemeNotu = not
            if let api = error as? APIError, case .server(let status, _) = api, status == 429 { return .sinirli }
            // 4xx (`istekReddi`) kalıcıdır: sunucu isteği kabul etmedi, yeniden sormak seli büyütür (P09 penceresi 75 × 400).
            return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata
        }
    }

    private func tikUygula(_ fiyat: Double, aralikSn: Double) {
        let simdi = Date().timeIntervalSince1970
        if !kaynak.perp { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi) }
        let son = mumlar.last.map {
            SKTrainGrafikSunum.Mum(acilis: $0.openTime, open: $0.open, high: $0.high, low: $0.low, close: $0.close,
                                   hacim: $0.volume, kapanis: $0.closeTime)
        }
        let karar = SKTrainGrafikSunum.tik(son: son, fiyat: fiyat, simdi: simdi, aralikSn: aralikSn)
        // X272: son mum artık canlı tikten — son değer etiketi veri renginde.
        if karar != .yok, !canliTikUygulandi { canliTikUygulandi = true }
        switch karar {
        case .guncelle(let m):
            mumlar[mumlar.count - 1] = Candle(openTime: m.acilis, open: m.open, high: m.high, low: m.low, close: m.close,
                                              volume: m.hacim, quoteVolume: 0, closeTime: m.kapanis, takerBuyQuoteVolume: 0)
        case .yeniMum(let m):
            mumlar.append(Candle(openTime: m.acilis, open: m.open, high: m.high, low: m.low, close: m.close,
                                 volume: m.hacim, quoteVolume: 0, closeTime: m.kapanis, takerBuyQuoteVolume: 0))
            if mumlar.count > mumSayisi { mumlar.removeFirst(mumlar.count - mumSayisi) }
            // Kapanan mum sunucunun kesin değerine otursun (hacim dahil).
            uyandirma += 1
            // X287 (B102): dilim boşlukta başladıysa açılış ilk görülen tiktir — önbellek dolunca tek düzeltme okuması.
            if let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme, aralikSn: aralikSn) {
                duzeltme = d
            }
        case .yok:
            break
        }
    }

    private static func sunumMumu(_ c: Candle) -> SKTrainGrafikSunum.Mum { SKTrainGrafikSunum.Mum(candle: c) }

    private static func grafikMumu(_ m: SKTrainGrafikSunum.Mum) -> Candle { Candle(sunum: m) }
}

// MARK: - Son değer etiketi → kalıp başlığı (X287 · KARAR 161 f)

/// Train grafiğinin son değer etiketinin CANLI değeri, sembol başına (`SKTrainGrafikSunum.canliEtiket`). Uydurma yok: yalnız
/// grafiğin kendi son mumunun kapanışı (= etiket) yazılır; canlı tik yokken / OFFLINE / ekran dışında `nil`.
@MainActor
@Observable
final class SKTrainGrafikEtiketi {
    static let ortak = SKTrainGrafikEtiketi()
    private(set) var degerler: [String: Double] = [:]
    private init() {}

    func yaz(_ sembol: String, _ fiyat: Double?) {
        let k = SKTerminalBeslemeSaati.temizle(sembol)
        if degerler[k] != fiyat { degerler[k] = fiyat }
    }

    func oku(_ sembol: String) -> Double? { degerler[SKTerminalBeslemeSaati.temizle(sembol)] }
}

/// Kalıp başlığının yaprağı: etiketin canlı değerini YALNIZ burada okur (0,25 sn'lik yazım kalıbın gövdesini çizdirmez).
/// `acik == false` (tur sürüyor) → `nil`: başlık sunucunun turunu söyler (KARAR 161 f yalnız tur yokken).
struct SKTrainEtiketOkuyucu<Icerik: View>: View {
    let sembol: String?
    let acik: Bool
    @ViewBuilder let icerik: (Double?) -> Icerik

    var body: some View {
        icerik(acik ? sembol.flatMap { SKTrainGrafikEtiketi.ortak.oku($0) } : nil)
    }
}

// MARK: - Candle ↔ saf mum (X161: Train ve Terminal `SKFiyatGrafigi` aynı dönüştürücü — tek kopya)

extension SKTrainGrafikSunum.Mum {
    init(candle c: Candle) {
        self.init(acilis: c.openTime, open: c.open, high: c.high, low: c.low, close: c.close, hacim: c.volume, kapanis: c.closeTime)
    }
}

extension Candle {
    init(sunum m: SKTrainGrafikSunum.Mum) {
        self.init(openTime: m.acilis, open: m.open, high: m.high, low: m.low, close: m.close,
                  volume: m.hacim, quoteVolume: 0, closeTime: m.kapanis, takerBuyQuoteVolume: 0)
    }
}

// MARK: - Saf sunum (swiftc fikstürü: `sk_train_grafik_544_guard`)

// TRAIN-GRAFIK-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation kullanır: nöbet onu kesip `swiftc` ile
// derler ve davranışı fikstürlere karşı koşar. SwiftUI / LWC türü girmez.
enum SKTrainGrafikSunum {
    struct Mum: Equatable {
        let acilis: Double
        let open: Double
        let high: Double
        let low: Double
        let close: Double
        let hacim: Double
        let kapanis: Double
    }

    enum Tik: Equatable {
        /// Aynı aralık: kapanış + fitil güncellenir, hacim sunucunun son değeri kalır.
        case guncelle(Mum)
        /// Yeni aralık: oluşan mum açılır (hacim 0 — sunucu okuması gelene dek), geçmiş yeniden istenir.
        case yeniMum(Mum)
        /// Geçmiş yok ya da tik eski/bozuk: grafik uydurma mum açmaz.
        case yok
    }

    struct Konum: Equatable {
        let y: Double
        let yukseklik: Double
    }

    /// Dersin `IV` sabiti → Server `/market/klines` aralığı. Yalnız `<n><m|h|d|w>`
    /// biçimi; başka bir şey (boş, sayı, «1M» ay) → `nil` (istek kurulmaz).
    static func aralik(_ deger: String?) -> String? {
        guard let d = deger, aralikSaniye(d) != nil else { return nil }
        return d
    }

    /// «15m» → 900 · «5m» → 300 · «1h» → 3600 · «1d» · «1w». Ay («1M») sabit
    /// süresiz → `nil`.
    static func aralikSaniye(_ a: String) -> Double? {
        guard a.count >= 2, let birim = a.last, let n = Int(a.dropLast()), n > 0 else { return nil }
        switch birim {
        case "m": return Double(n) * 60
        case "h": return Double(n) * 3600
        case "d": return Double(n) * 86_400
        case "w": return Double(n) * 604_800
        default: return nil
        }
    }

    /// Server mumu (ms) → grafik mumu (s). Sonlu olmayan ya da fitili gövdeyi
    /// kapsamayan mum düşer (uydurma düzeltme yok).
    static func mum(acilisMs: Double, open: Double, high: Double, low: Double, close: Double,
                    hacim: Double, kapanisMs: Double) -> Mum? {
        let v = [acilisMs, open, high, low, close, hacim, kapanisMs]
        guard v.allSatisfy(\.isFinite), hacim >= 0, low > 0,
              high >= max(open, close), low <= min(open, close) else { return nil }
        return Mum(acilis: acilisMs / 1000, open: open, high: high, low: low, close: close,
                   hacim: hacim, kapanis: kapanisMs / 1000)
    }

    /// Canlı tik: oluşan mumun aralığındaysa onu günceller, sonraki aralıktaysa
    /// yeni mum açar. Geçmiş yokken ya da tik son mumdan ESKİyse hiçbir şey.
    static func tik(son: Mum?, fiyat: Double, simdi: Double, aralikSn: Double) -> Tik {
        guard let son, fiyat.isFinite, fiyat > 0, aralikSn > 0, simdi >= son.acilis else { return .yok }
        if simdi < son.acilis + aralikSn {
            return .guncelle(Mum(acilis: son.acilis, open: son.open, high: max(son.high, fiyat), low: min(son.low, fiyat),
                                 close: fiyat, hacim: son.hacim, kapanis: son.kapanis))
        }
        let bas = floor(simdi / aralikSn) * aralikSn
        return .yeniMum(Mum(acilis: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                            hacim: 0, kapanis: bas + aralikSn - 0.001))
    }

    /// X148 (578 · RN 573 `gecmisBirlestir` eşi): yeniden istenen geçmiş elde olanla birleşir. Server `klines`
    /// önbelleği aralığın yarısı kadar eski olabilir (`klines.service`: TTL = aralık/2). Canlı tik yeni aralığın mumunu
    /// açıp geçmişi yeniden isteyince bayat yanıt o mumu siliyordu; sonraki tik mumu yeniden açıp yine istiyordu —
    /// önbellek düşene dek (15m'de ≤ 7,5 dk) saniyede birkaç istek ve donmuş fiyat (578 simi).
    /// Kural: yanıtın son mumundan YENİ yerel mumlar (yalnız canlı tikten doğmuş olabilirler) sona eklenir, pencere `n`.
    /// Yanıt güncelse (yerelde ondan yeni mum yok) aynen alınır — kapanan mum sunucunun kesin değerine oturur.
    /// Bayat yanıtın son mumu önbellek anında oluşuyordu; yerel aynı mumu kapanışına dek tiklerle gördü → açılış
    /// yanıtın, fitil iki okumanın birleşimi, kapanış yerelin, hacim büyüğü (kapanış önbellek anına geri sıçramaz).
    static func gecmisBirlestir(yerel: [Mum], yeni: [Mum], n: Int) -> [Mum] {
        guard let sonYeni = yeni.last else { return yeni }
        let ek = yerel.filter { $0.acilis > sonYeni.acilis }
        guard !ek.isEmpty else { return yeni }
        var birlesik = yeni
        if let y = yerel.last(where: { $0.acilis == sonYeni.acilis }) {
            birlesik[birlesik.count - 1] = Mum(acilis: sonYeni.acilis, open: sonYeni.open, high: max(sonYeni.high, y.high),
                                              low: min(sonYeni.low, y.low), close: y.close,
                                              hacim: max(sonYeni.hacim, y.hacim), kapanis: sonYeni.kapanis)
        }
        birlesik += ek
        return birlesik.count > n ? Array(birlesik.suffix(n)) : birlesik
    }

    /// X287 (B102 · KARAR 97): boşluktan sonra açılan mumun TEK düzeltme okuması. Grafik ekran dışında / arkadayken ya da
    /// soket kopukken canlı tik uygulanmaz; geri gelişte ilk tik yeni dilimde mum açarsa açılışı dilimin gerçek açılışı
    /// değil, ilk GÖRÜLEN tiktir (TF 2017 B102: kırmızı mum 64.520 açılışlı, gerçeği ≈ 64.45; ≈ 25 sn sonra yetişti).
    /// Geri gelişin yeniden okuması o dilimi içermeyebilir: Server `klines` / `mark-klines` önbelleği aralığın yarısı kadar
    /// eskidir (`klines.service` TTL = aralık / 2). Kural: mum, beslemenin kesintisiz başladığı andan (`etkinlesme`:
    /// görünür + önde oluş · soketin yeniden bağlanışı) ÖNCE başlamış bir dilimde açıldıysa dilimin başı + aralık / 2 + 1 sn'de
    /// tek yeniden okuma — o andaki yanıt dilimi kesin içerir, gerçek OHLC yanlış açılışı düzeltir (`gecmisBirlestir`:
    /// yanıt o mumu taşıyınca mum yanıtındır). Dilim etkinleşmeden SONRA başladıysa → `nil`: açılış dilimin ilk tikidir,
    /// ek istek yok. Uydurma mum yok: düzeltme sunucunun gerçek mumudur.
    struct Duzeltme: Equatable {
        /// Düzeltilecek mumun açılışı (sn).
        let mum: Double
        /// Yeniden okumanın anı (sn).
        let an: Double
    }

    static func boslukDuzeltmesi(yeniMum acilis: Double, etkinlesme: Double, aralikSn: Double) -> Duzeltme? {
        guard acilis.isFinite, etkinlesme.isFinite, aralikSn.isFinite, aralikSn > 0, acilis < etkinlesme else { return nil }
        return Duzeltme(mum: acilis, an: acilis + aralikSn / 2 + 1)
    }

    /// Yanıt bekleyen düzeltmenin mumunu taşıyor mu (taşıyorsa okuma düşer: gerçek açılış geldi).
    static func duzeltmeKarsilandi(_ d: Duzeltme?, yanitAcilislari: [Double]) -> Bool {
        guard let d else { return false }
        return yanitAcilislari.contains(d.mum)
    }

    /// X287 (KARAR 161 f · B113): grafiğin son değer etiketinin CANLI değeri. Kalıp başlığı tur yokken bunu yazar — ekranda
    /// tek canlı fiyat (pilot P01 `S.price` tek kaynak). Yalnız bu açılışta canlı tik uygulandıysa (X272: etiket veri
    /// renginde) ve besleme OFFLINE değilse; perp kaynakta (mark) hiç. Değilse `nil`: başlık sunucunun değerine döner.
    static func canliEtiket(son: Double?, canliTikUygulandi: Bool, cevrimdisi: Bool, perp: Bool) -> Double? {
        guard canliTikUygulandi, !cevrimdisi, !perp, let son, son.isFinite, son > 0 else { return nil }
        return son
    }

    /// Kalıp başlığının büyük fiyatı: grafiğin canlı etiketi, o yoksa sunucunun değeri (ilk tike dek / akış kesikken bugünkü
    /// hâl). Hesap yok: iki gerçek gözlemden biri seçilir (§3.11 «istemci hesaplamaz»).
    static func baslikFiyati(etiket: Double?, sunucu: Double?) -> Double? {
        if let etiket, etiket.isFinite, etiket > 0 { return etiket }
        return sunucu
    }

    /// Fiyat + anı birlikte kesin bir gözlem (RN `Gozlem`).
    struct Gozlem: Equatable {
        let fiyat: Double
        let an: Double
    }

    /// X150 (KARAR 97 · RN 573 `sonGorulen` eşi): «son görülen» = anı KESİN bilinen en yeni gerçek gözlem. Kaynak yalnız
    /// iki: canlı tik (fiyat + anı) ve yanıtın son KAPANMIŞ mumu (kapanış + kapanış anı). OLUŞAN mum (kapanışı
    /// gelecekte) kaynak değil: kapanışın ne zaman görüldüğü bilinmez (eski `min(kapanış, şimdi)` OFFLINE'da
    /// «6 sn önce» diyordu, gerçek son tik daha eskiydi). `mumlar` YANITIN mumlarıdır ve SONUNCUSU hiç kaynak değil:
    /// önbellek anında yanıtın son mumu hep oluşuyordu; bayat yanıtta sınır geçince kapanış anı geçmişe düşer ama
    /// kapanışı önbellek anının fiyatıdır (578 simi: …760'ın fiyatı …800 diye yazıldı, gerçek son tik …784 ezildi).
    /// Sondan bir önceki mum önbellek anında da kapanmıştı. Yeni olan kazanır, eşit anda tik.
    static func sonGorulen(tik: Gozlem?, mumlar: [Mum], simdi: Double) -> Gozlem? {
        let mum = mumlar.dropLast().last(where: { $0.kapanis <= simdi }).map { Gozlem(fiyat: $0.close, an: $0.kapanis) }
        guard let mum else { return tik }
        guard let tik else { return mum }
        return tik.an >= mum.an ? tik : mum
    }

    /// İki kenarın y'si → üst y + yükseklik (sıra fark etmez; en az 1 pt).
    static func konum(_ y1: Double, _ y2: Double) -> Konum {
        Konum(y: min(y1, y2), yukseklik: max(1, abs(y1 - y2)))
    }

    /// Grafik alanına kırp; tümüyle dışarıdaysa `nil` (bant çizilmez).
    static func kirp(_ k: Konum, yukseklik h: Double) -> Konum? {
        let ust = max(0, k.y), alt = min(h, k.y + k.yukseklik)
        guard h > 0, alt > ust else { return nil }
        return Konum(y: ust, yukseklik: alt - ust)
    }

    /// Brif 545 · bant tümüyle grafik alanının dışında mı, hangi yanda (pilot `up=bot<pad` · `dn=top>H-pad`).
    enum Yon: Equatable { case ust, alt }

    static func ekranDisi(_ k: Konum, yukseklik h: Double) -> Yon? {
        guard h > 0 else { return nil }
        if k.y + k.yukseklik <= 0 { return .ust }
        if k.y >= h { return .alt }
        return nil
    }

    /// Brif 545 · K1 toplu ölçüm: doğrusal fiyat ekseninde (X255) y, fiyatın doğrusal işlevidir → iki ölçülmüş uçtan
    /// (lo, yLo) · (hi, yHi) aradaki her fiyatın y'si. Uçlar aynıysa yLo; geçersiz fiyat `nil`.
    /// X255: log ölçekte (yalnız Pro «Tümü») y, ln(fiyat)'ın doğrusal işlevidir. Uçlar aynıysa yLo; geçersiz fiyat `nil`.
    static func logAra(_ p: Double, lo: Double, yLo: Double, hi: Double, yHi: Double) -> Double? {
        guard p.isFinite, p > 0, lo > 0, hi > 0, yLo.isFinite, yHi.isFinite else { return nil }
        guard hi != lo else { return p == lo ? yLo : nil }
        return yLo + (log(p) - log(lo)) / (log(hi) - log(lo)) * (yHi - yLo)
    }

    static func dogrusalAra(_ p: Double, lo: Double, yLo: Double, hi: Double, yHi: Double) -> Double? {
        guard p.isFinite, p > 0, lo > 0, hi > 0, yLo.isFinite, yHi.isFinite else { return nil }
        guard hi != lo else { return p == lo ? yLo : nil }
        return yLo + (p - lo) / (hi - lo) * (yHi - yLo)
    }

    /// X267 (KARAR 97): son değer etiketi soluk mu. Sembol sessizse (LAST TRADE, X249) ya da perp kaynakta canlı mark
    /// yoksa: P08 pozisyon yokken mumlar sunucunun önbellekli `/market/mark-klines` yanıtı (Redis TTL aralığın yarısı —
    /// 1 sa'te 30 dk), oluşan mumun kapanışı yaşı bilinmeyen eski sayı; başlıktaki «SON» gibi soluk yazılır, canlı gibi
    /// değil. Canlı mark gelince (pozisyon açık, 1 sn) etiket veri renginde. OFFLINE'da bütün seri zaten soluk.
    /// X272: bu açılışta grafiğe henüz canlı tik uygulanmadıysa da soluk — açılışta son mum sunucu yanıtının (önbellek)
    /// kapanışıdır; ilk tik uygulanınca veri renginde. Train ve SK Terminal (`SKFiyatGrafigi`) aynı kural.
    static func sonDegerSoluk(sonIslem: Bool, cevrimdisi: Bool, perp: Bool, canliMark: Double?,
                              canliTikUygulandi: Bool) -> Bool {
        guard !cevrimdisi else { return false }
        return sonIslem || !canliTikUygulandi || (perp && canliMark == nil)
    }

    /// Mum renkleri: yükselen veri · düşen zarar; OFFLINE ikisi de soluk (KARAR 97).
    static func renkler(cevrimdisi: Bool, veri: String, zarar: String, soluk: String) -> (yukselen: String, dusen: String) {
        cevrimdisi ? (soluk, soluk) : (veri, zarar)
    }

}
// TRAIN-GRAFIK-SAF:SON

extension SKTrainGrafikSunum {
    /// Dersin sabitlerinden `IV` (Server ders detayı).
    static func aralik(_ sabitler: [String: SKTrainDersSabitiDTO]) -> String? {
        guard case .metin(let s) = sabitler["IV"]?.deger ?? .yok else { return nil }
        return aralik(s)
    }

    /// TF 2015 T4: oynatıcı şeridinin aralığı = kalıbın GRAFİĞİNİN aralığı (şerit grafiğin üstündedir). Grafiği ders
    /// sabitinden çizen kalıplar: `IV` (tp-sl-tur · sinyal-seferi · çağrı · bölge) ve P08 tasfiye `ATR_ARALIK`
    /// (`SKKalipTasfiye`: `SKTrainGrafikSunum.aralik(k.atrAraligi)`). Grafiği oyuncunun seçiminden (rejim 15M/1H segmenti ·
    /// zamana-yayma planı) ya da hiç mumdan (likidite · ikili) gelen kalıpta `nil` → şerit turun aralığını yazar (rejimde
    /// tur aralığı = IV, doğru).
    static func seritAraligi(_ kalip: SKTrainKalip, _ sabitler: [String: SKTrainDersSabitiDTO]) -> String? {
        switch kalip {
        case .tpSlTur, .sinyalSeferi, .cagri, .bolge:
            return aralik(sabitler)
        case .tasfiye:
            guard case .metin(let s) = sabitler["ATR_ARALIK"]?.deger ?? .yok else { return nil }
            return aralik(s)
        case .rejim, .zamanaYayma, .likidite, .ikili, .bilinmeyen:
            return nil
        // P15 `sikisma` iskeleti (I-P15a-0): grafik yok → şerit turun aralığını yazar; grafiği I-P15a getirince karar orada.
        case .sikisma:
            return nil
        // P16 `itki` iskeleti (I-P16a-0): grafik yok → şerit turun aralığını yazar; grafiği I-P16a getirince karar orada.
        case .itki:
            return nil
        // P17 `kabul-ret` (I-P17a): çizim grafiği dersin `IV`si (1sa; 4SA segmenti yalnız bakış). Turun kayıt aralığı Server'da
        // `1m` (yol) — şeride yazılırsa T4'ün P02 «1M» hatası doğar; şerit grafiğin aralığını yazar.
        case .kabulRet:
            return aralik(sabitler)
        // P18 `akis` iskeleti (I-P18a-0): grafik yok → şerit turun aralığını yazar; grafiği I-P18a getirince karar orada.
        case .akis:
            return nil
        }
    }
}

#if DEBUG
// MARK: - K1 köprü ölçümü (yalnız DEBUG · `-sk_545_kopru_olcum`)

/// Brif 545 · 544 denetimi K1: grafik ekrandayken her 10 sn'de köprü çağrısı/sn basar (birleşik günlük, `log show`).
enum SKTrainGrafikKopruOlcumu {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_545_kopru_olcum") }

    /// Ölçüm sayısı ve eski yolun (bant başına 2 + eksen 1) köprü çağrısı karşılığı.
    @MainActor static var olcumSayaci = 0
    @MainActor static var eskiYolCagrisi = 0

    @MainActor static func olcum(bant: Int) {
        olcumSayaci += 1
        eskiYolCagrisi += bant > 0 ? 2 * bant + 1 : 0
    }

    @MainActor static func kos() async {
        guard acik else { return }
        while !Task.isCancelled {
            let (k, o, e) = (SKGrafikCevirici.kopruSayaci, olcumSayaci, eskiYolCagrisi)
            try? await Task.sleep(for: .seconds(10))
            NSLog("%@", "SK545-KOPRU olcum/sn \(Double(olcumSayaci - o) / 10) · cagri/sn \(Double(SKGrafikCevirici.kopruSayaci - k) / 10)"
                  + " · eski yol cagri/sn \(Double(eskiYolCagrisi - e) / 10)")
        }
    }
}
#endif
