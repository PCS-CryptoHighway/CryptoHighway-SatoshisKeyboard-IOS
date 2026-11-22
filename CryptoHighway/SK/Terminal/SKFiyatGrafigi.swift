//
//  SKFiyatGrafigi.swift
//  CryptoHighway · Satoshi's Keyboard · fiyat grafiği (M1-D I-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `TradingChart` (LightweightChartsIOS, WKWebView) sarmalı, 240 pt (yerleşim
//  B; taslağın 282 px iç yüksekliği taslak kusuru, not §2). Açılışta
//  `GET /market/chart?symbol=BTC&interval=1m` (Redis tik geçmişi, ≤ 2 saat),
//  sonra canlı tik `updateLast` ile — **≤ 4 Hz** (250 ms `throttle`, not §6).
//
//  ═══ KAYNAK (KARAR 159 · X231) ═════════════════════════════════════════════
//  `kaynak: .mum` — SK Terminal: gerçek 1 dk MUM, `GET /market/klines` 1m ×300
//  (Binance spot OHLC, Train'in yolu `SKPiyasaServisi.klines` + süzgeci) + canlı
//  tikten son mum (yeni dakika → yeni mum). Prototip `PriceChart.tsx` ve web
//  Terminal'le aynı seri. `kaynak: .alan` (varsayılan) — Arena (Düello ·
//  Royale) ve LSA: bugünkü AreaSeries + `/market/chart`, birebir (KARAR 159 c).
//
//  ═══ FİYAT ÇİZGİLERİ ═════════════════════════════════════════════════════
//  ENTRY düz · LIQ + TP kesik · SL + TRAIL noktalı (ⓘ terminal.chart ile
//  aynı). I-b: emir formundaki TP/SL/TRAIL önizlemesi (girildiği an çizilir);
//  I-c: açık pozisyonun ENTRY/LIQ/TRAIL'i.
//
//  ═══ EKSEN (K6 · I-K6-3) ════════════════════════════════════════════════════
//  `TradingChart(dil: AppLocale.paraDili)`: fiyat ekseni, son değer, artı
//  imleci ve ENTRY/LIQ/TP/SL/TRAIL eksen etiketleri uygulamanın dilinde, `$`sız,
//  hane grafik başına sabit (`SKEksenJS`, TradingChart.swift). TR `83.600,00`.
//
//  ═══ UYKU (not §6) ═══════════════════════════════════════════════════════
//  Sekme dışında (`onDisappear`) ya da uygulama arkadayken tik beslemesi ve
//  istek kesilir; geri gelince geçmiş yeniden çekilir — WKWebView boşa çizmez.
//
//  ═══ İSTEK SELİ (2026-10-02, IOS-STATS-SEKIL yan bulgusu) ═══════════════════
//  Binance kapalıyken bu grafik `GET /market/chart`ı saniyede ~60 kez çağırdı
//  (ağ kalkanı 20 sn'de doldu, her uç 429). Kök: gövdede kurulan
//  `.onReceive(statePublisher…)` her çizimde yeniden abone olur; `CurrentValueSubject`
//  `.connected`ı her abonelikte TEKRAR verir; işleyici görev kimliğini artırırdı →
//  istek + yeniden çizim + yeniden abonelik … boş yanıt sürdükçe. Şimdi: yalnız
//  GERÇEK geçiş (önceki hâl ≠ `.connected`) uyandırır; yükleme tek döngüden geçer
//  (`IstekGeriCekilme.kos` — WS sayıları: 1 s ×2, tavan 30 s, eşit sarsıntı; 429 →
//  tavan); görünmez / arkada → istek 0.
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Geçmiş yoksa (sunucu/oturum yok) grafik boş kalır ve tek satır söyler;
//  canlı tik gelmiyorsa son mum durur — uydurma nokta yok (FK6JTC1W). Besleme
//  OFFLINE iken son görülen mumlar SOLUK kalır, üstünde tek satır
//  "OFFLINE · no live data" (KARAR 24 (c): eksik olan kendi öğesine yazılır).
//  Düşen yeniden yükleme aynı piyasanın son görülen mumlarını silmez.
//  Yeniden okunan geçmiş (görünüme dönüş · öne alma) istek sürerken canlı tikin açtığı dakikayı
//  silmez: noktalar dakika dilimine oturur, yanıt Train'in `gecmisBirlestir`iyle birleşir (X161).
//
//  ═══ YAŞ (KARAR 97, Blok 258) ════════════════════════════════════════════
//  240 karesi: OFFLINE iken grafikte 31,6 saat önceki gerçek eğri ve parlak
//  son değer etiketi (83.160,00) duruyordu; başlıkta yalnız iz kodu
//  (FK6JTC1W) tek başına kalıyordu. Şimdi grafiğin son GERÇEK noktası
//  (sunucu mumu ya da canlı tik) `SKGrafikSonNokta`ya yazılır; OFFLINE'da
//  katman satırı ve başlık o noktanın fiyatını VE yaşını söyler (web
//  `PriceChart.tsx` emsali), seri + son değer etiketi örtüyle birlikte
//  solar (`SKGrafikCanlilikKatmani.solukRenk`).
//

import Combine
import FirebaseAuth
import SwiftUI

struct SKFiyatGrafigi: View {
    let sembol: String
    var cizgiler: [SKFiyatCizgisi] = []
    /// P04 sürükle-çiz: dokunuş konumu → fiyat (`TradingChart.cevirici`).
    var cevirici: SKGrafikCevirici? = nil
    /// Fiyat ekseni sürüklemesi (`TradingChart.fiyatEkseniOlceklenir`): Terminal ·
    /// Arena · LSA açık (CH 1.3), Train kalıpları `false` (sk-lwc-dikey d1).
    var fiyatEkseniOlceklenir: Bool = true
    /// KARAR 159: `.mum` yalnız SK Terminal verir; varsayılan `.alan` (Arena · LSA) bugünkü davranış, birebir.
    var kaynak: Kaynak = .alan

    enum Kaynak: Equatable {
        /// AreaSeries + `GET /market/chart` (dakikada tek tik noktası) — Arena · LSA.
        case alan
        /// Candlestick + `GET /market/klines` 1m ×300 (gerçek OHLC) — SK Terminal.
        case mum
    }

    /// Son yüklenen piyasanın mumları (`yukluSembol`).
    @State private var yuklenenMumlar: [Candle] = []
    /// 544-b d1 (denetim K1 karesi): grafiğe giden mumlar YALNIZ yüklü piyasa seçili piyasayken.
    /// Pazar değiştiği an `yuklenenMumlar` hâlâ eski piyasanındı; TradingChart onları yeni sembolün
    /// verisi sanıp yazıyor, yeni mumlar aynı sayıyla gelince yalnız son mum değişiyordu (ETH grafiği
    /// BTC fiyatında düz çizgi, ölçülü kare 11-01). Boş liste TradingChart'ın 05-07 kuralını açar:
    /// yeni piyasanın mumları gelince `setData`. 549'un Train'de kapattığı hatanın Terminal ikizi.
    private var mumlar: [Candle] { yukluSembol == sembol ? yuklenenMumlar : [] }
    @State private var gorunur = false
    /// Uygulama önde mi. ⚠ `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep
    /// `.background` döner (ölçüldü 2026-10-01, `SKBtcFallEkrani`) — bildirim okunur.
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var yuklemeNotu: SKTerminalHatasi?
    @State private var yukluSembol = ""
    /// E2E 09-28 C5: ilk `GET /market/chart` düşünce (açılış yarışı: oturum/HTTP
    /// henüz hazır değil) grafik boş kalıyordu. Düşen yükleme görünürken
    /// `IstekGeriCekilme` ile yeniden denenir; soket GERÇEKTEN bağlanınca (geçiş)
    /// boş grafik beklemeden yeniden ister.
    @State private var uyandirma = 0
    /// Son görülen soket hâli. `statePublisher` bir `CurrentValueSubject`tir ve gövde
    /// her çizimde yeniden abone olur: aynı `.connected` her seferinde TEKRAR gelir.
    /// Geçiş yalnız bu değerle ayırt edilir (tekrar → yazım yok → çizim yok).
    @State private var sonSoket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value

    /// Canlı tikin grafiğe iniş kadansı (not §6: ≤ 4 Hz).
    static let tikAraligi: TimeInterval = 0.25

    /// İstek atılabilir mi: ekranda + uygulama önde.
    private var etkin: Bool { gorunur && onde }
    /// ═══ AÇILIŞ TAKILMASI · Ö1 (sk-acilis-perf, 2026-10-03) ═══════════════
    /// `TradingChart.makeUIView` → `LightweightCharts.init` → `WKWebView.init`
    /// SENKRON 22–31 ms (Release 2009 trace, ölçüldü) ve splash biter bitmez
    /// ilk ağacın kurulduğu TEK runloop turuna biniyordu (o tur 405–550 ms,
    /// Hang eşiği 500). Grafik bu turda kurulmaz: ilk kare 240 pt boş zemin
    /// (WKWebView zaten saydam doğar, HTML yüklenene dek hiçbir şey çizmez →
    /// piksel farkı yok), görünür olduğu turdan SONRAKİ turda takılır.
    /// `onAppear` içinde `DispatchQueue.main.async`: aynı CA commit'inin
    /// içinde değil, bir sonraki runloop turunda — takılma turu dışında.
    /// Yükleme döngüsü (`.task`), tik beslemesi, çizgiler DEĞİŞMEDİ: grafik
    /// gelince `updateUIView` bekleyen mumları ve çizgileri aynen basar.
    @State private var grafikHazir = false
    /// Grafik motoru kurulamadı (`TradingChart.cizimHatasi`): alan boş kalmaz,
    /// katman satırını basar (`grafik_yukleme_guard` G3/G4).
    @State private var cizimYok = false
    /// X381 (denetim 2): grafik motoru ilk dolu veriyi yazdı mı (`TradingChart.ilkCizim`). O ana dek katman «yükleniyor» der —
    /// ön yükleme mumları hazır getirdiği için «mum var» tek başına «çizildi» demek değil (ilk karede ≈ 1 sn boş alan).
    @State private var cizildi = false
    /// Besleme OFFLINE mı — katman yaprağı yalnız GEÇİŞTE yazar (KARAR 97 soluk).
    @State private var cevrimdisi = false
    /// X249 (S9b): sembol sessiz (LAST TRADE) — katmandan yalnız değişince.
    @State private var sonIslem = false
    /// X272 (KARAR 97): bu açılışta (piyasanın ilk yüklemesi · görünür + önde oluş) grafiğe canlı tik uygulandı mı. Açılışta
    /// son mum sunucu yanıtının kapanışıdır (yaşı bilinmez); ilk tike dek son değer etiketi soluk (Train'in kuralı).
    @State private var canliTikUygulandi = false
    /// X287 (B102): beslemenin kesintisiz başladığı an (görünür + önde oluş · soketin yeniden bağlanışı), sn — Train'in kuralı.
    @State private var etkinlesme: Double = 0
    /// X287 (B102): bekleyen düzeltme okuması (`SKTrainGrafikSunum.boslukDuzeltmesi`; yanıt o mumu taşıyınca düşer).
    @State private var duzeltme: SKTrainGrafikSunum.Duzeltme?

    var body: some View {
        grafik
            .frame(height: normalize(240))
            .overlay(alignment: .topLeading) {
                SKGrafikCanlilikKatmani(sembol: sembol, mumVar: !mumlar.isEmpty, not: yuklemeNotu, cizimYok: cizimYok,
                                        cizildi: cizildi, cevrimdisi: $cevrimdisi, sonIslem: $sonIslem)
            }
            .onAppear {
                gorunur = true
                if !grafikHazir { DispatchQueue.main.async { grafikHazir = true } }
            }
            .onDisappear { gorunur = false }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            .task(id: "\(sembol)|\(etkin)|\(uyandirma)") {
                guard etkin else { return }
                await IstekGeriCekilme.kos(
                    etkin: { etkin },
                    getir: { await yukle() },
                    uyu: { try await Task.sleep(for: .seconds($0)) })
            }
            // X272: görünmezken / arkadayken tik uygulanmaz — geri gelişte açılış yeniden sayılır (etiket ilk tike dek soluk).
            .onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }
            // X287 (B102 · TF 2017 AD 09-10): grafik ekran dışındayken tik uygulanmaz; geri gelişte ilk tikin açtığı mumun
            // açılışı o tiktir (64.520 ↔ gerçek ≈ 64.45, ≈ 25 sn sonra yetişti). Boşluk burada biter.
            .onChange(of: etkin) { _, e in if e { etkinlesme = Date().timeIntervalSince1970 } }
            // X287 (B102): boşluktan sonra açılan mumun TEK düzeltme okuması — `klines` önbelleği (aralık / 2) dolunca, görünürken.
            .task(id: duzeltme) {
                guard let d = duzeltme else { return }
                let bekle = d.an - Date().timeIntervalSince1970
                if bekle > 0 { try? await Task.sleep(for: .seconds(bekle)) }
                guard !Task.isCancelled, duzeltme == d else { return }
                duzeltme = nil
                if etkin { uyandirma += 1 }
            }
            // X381: düzeltme bekleyen grafik ön yüklemeden beslenmez — düzeltme okuması sunucudan gelir (ön yükleme o mumun
            // açılışından ÖNCEKİ önbellek yanıtı olabilir).
            .onChange(of: duzeltme) { _, d in if d != nil { SKGrafikOnYukleme.birak() } }
            .onReceive(RealTimeCenter.shared.service.statePublisher
                .removeDuplicates()
                .receive(on: DispatchQueue.main)) { s in
                // Yeniden abonelikteki tekrar (s == sonSoket) hiçbir şey yazmaz.
                guard s != sonSoket else { return }
                let baglandi = s == .connected
                sonSoket = s
                // C5: sunucu döndü — boş grafik hemen yeniden ister (geri çekilmeyi beklemez).
                if baglandi, etkin, mumlar.isEmpty, yuklemeNotu != .hesapGerekli { uyandirma += 1 }
                // X287 (B102): soket koptuysa tikler gelmedi — boşluk yeniden bağlanışta biter.
                if baglandi { etkinlesme = Date().timeIntervalSince1970 }
            }
            .onReceive(RealTimeCenter.shared.service.marketPriceUpdates
                .throttle(for: .seconds(Self.tikAraligi), scheduler: DispatchQueue.main, latest: true)) { fiyatlar in
                guard gorunur, yukluSembol == sembol else { return }
                guard let f = fiyatlar.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == sembol })?.value, f > 0 else { return }
                sonMumuGuncelle(f)
            }
    }

    /// Ö1: ilk turda 240 pt boş zemin, sonraki turda grafik (yukarıdaki not).
    @ViewBuilder private var grafik: some View {
        if grafikHazir {
            // KARAR 97: OFFLINE'da seri, alan VE son değer etiketi örtüyle aynı
            // solukluk — renk zeminle karışır (opak; LWC etiket renginde alfa
            // yok sayılır, ölçüldü 10-15 kare). Hâl yapraktan geçişte gelir
            // (TradingChart TimelineView'e girmez).
            // KARAR 97: OFFLINE'da seri VE son değer etiketi örtüyle aynı solukluk — renk zeminle karışır (opak; LWC etiket
            // renginde alfa yok sayılır, ölçüldü 10-15 kare). Hâl yapraktan geçişte gelir (TimelineView'e girmez).
            // KARAR 159: `.mum` (SK Terminal) Candlestick, renk kuralı Train'in (`SKTrainGrafikSunum.renkler`: yükselen veri ·
            // düşen zarar; OFFLINE ikisi soluk); `tintHex` yalnız alan serisine uygulanır (mum kipinde alan serisi yok, no-op).
            let renk = SKTrainGrafikSunum.renkler(cevrimdisi: cevrimdisi, veri: SKTemaHex.veri, zarar: SKTemaHex.zarar,
                                                  soluk: SKGrafikCanlilikKatmani.solukRenk)
            TradingChart(candles: mumlar, symbol: sembol, interval: "1m", dil: AppLocale.paraDili,
                         tintHex: cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : SKTemaHex.veri,
                         fiyatCizgileri: olcekliCizgiler,
                         cizimHatasi: { cizimYok = true },
                         ilkCizim: { cizildi = true },
                         cevirici: cevirici,
                         fiyatEkseniOlceklenir: fiyatEkseniOlceklenir,
                         seriTuru: kaynak == .mum ? .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen) : .alan,
                         sonMumGorunumu: kaynak == .mum ? SKFiyatGrafikSunum.gorunurMum : nil,
                         sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,
                                                                            perp: false, canliMark: nil,
                                                                            canliTikUygulandi: canliTikUygulandi)
                             ? SKGrafikCanlilikKatmani.solukRenk : nil)
        } else {
            Color.clear
        }
    }

    /// X287 (B108 karesi): yanlış taraftaki form önizlemesi ölçeği açmaz — canlı fiyat = grafiğin son mumunun kapanışı
    /// (canlı tik). Geçerli çizgiler ve kuralsız çizgiler bayraklarıyla AYNEN.
    private var olcekliCizgiler: [SKFiyatCizgisi] {
        let canli = mumlar.last?.close
        return cizgiler.map { c in
            var k = c
            k.olcegeGirer = SKFiyatGrafikSunum.olcegeGirer(fiyat: c.fiyat, bayrak: c.olcegeGirer, taraf: c.gecerliTaraf, canli: canli)
            return k
        }
    }

    /// Tek istek; sonucu döngünün diliyle döner (`IstekGeriCekilme.Sonuc`).
    private func yukle() async -> IstekGeriCekilme.Sonuc {
        guard Auth.auth().currentUser != nil, APIConfig.adres != nil else {
            // Adres yoksa gerçek OFFLINE; yalnız yerel oturum yoksa hesap (KARAR 93).
            yuklemeNotu = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        do {
            let yeni: [Candle]
            if kaynak == .mum {
                // X231 (KARAR 159): gerçek 1 dk OHLC — Train'in klines yolu ve mum süzgeci (bozuk / sırasız satır düşer).
                // X381: açılış videosu sürerken başlatılan okuma (`SKGrafikOnYukleme`) hazırsa ya da yoldaysa O beklenir — ikinci
                // istek atılmaz. Yoksa, bayatsa ya da hata verdiyse bugünkü istek AYNEN.
                var hazir: [SKKlineMumDTO]?
                if let on = SKGrafikOnYukleme.al(sembol: sembol) {
                    hazir = try? await on.value
                    // Okuyan ön yüklemeyi TÜKETMEZ (ölçüldü: görünüm kurulurken görev yeniden başlıyor ve ikinci istek
                    // gidiyordu); yeniden başlayan görev ömrü içinde aynı okumayı bulur — sunucunun önbelleği de o sürede
                    // aynı yanıtı verirdi. Düzeltme okuması (X287) ağdan gelmelidir: düzeltme doğunca bırakılır (`.onChange(of: duzeltme)`).
                    try Task.checkCancellation()
                }
                let ham: [SKKlineMumDTO]
                if let hazir {
                    ham = hazir
                } else {
                    ham = try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.mumSayisi)
                }
                yeni = SKFiyatGrafikSunum.mumlar(ham.map {
                    (acilisMs: $0.openTime, open: $0.open, high: $0.high, low: $0.low, close: $0.close, hacim: $0.volume,
                     kapanisMs: $0.closeTime)
                }).map(Candle.init(sunum:))
            } else {
                let token = try await ilkDeger(FirebaseAuthService.shared.getTokenAsync())
                let yanit = try await ilkDeger(MarketService.shared.getChart(symbol: sembol, interval: "1m", bearerToken: token))
                // X161: her nokta dakika dilimine oturur (sunucunun 1m kuralı); istek sürerken tikin açtığı dakika aynı dilimle
                // tanınır.
                yeni = SKFiyatGrafikSunum.dilimle(yanit.data).map(Candle.init(sunum:))
            }
            // Boş yanıt aynı piyasanın son görülen mumlarını silmez (soluk durur).
            // X272: piyasanın ilk yüklemesi yeni açılıştır — son mum yanıtın, etiket ilk canlı tike dek soluk.
            if yukluSembol != sembol, canliTikUygulandi { canliTikUygulandi = false }
            if yukluSembol != sembol { yuklenenMumlar = yeni }
            // X161 (578 X148 kuralı, Train'in tek işlevi): istek sürerken canlı tikin açtığı dakika yanıtla silinmez.
            else if !yeni.isEmpty {
                yuklenenMumlar = SKTrainGrafikSunum.gecmisBirlestir(yerel: yuklenenMumlar.map(SKTrainGrafikSunum.Mum.init(candle:)),
                                                                   yeni: yeni.map(SKTrainGrafikSunum.Mum.init(candle:)),
                                                                   n: SKFiyatGrafikSunum.pencere).map(Candle.init(sunum:))
            }
            // X287 (B102): yeni piyasanın düzeltmesi yok; yanıt bekleyen mumu taşıyorsa gerçek açılış geldi, okuma düşer.
            if yukluSembol != sembol || SKTrainGrafikSunum.duzeltmeKarsilandi(duzeltme, yanitAcilislari: yeni.map(\.openTime)) {
                duzeltme = nil
            }
            yukluSembol = sembol
            if kaynak == .mum {
                // X150 (KARAR 97, Train'in kuralı): son görülen = anı KESİN bilinen en yeni gerçek gözlem — yanıttan yalnız kesin
                // kapanmış mum (oluşan son mum bayat önbellekte olabilir); canlı tik yeniyse o kalır.
                let tik = SKGrafikSonNokta.ortak.oku(sembol).map { SKTrainGrafikSunum.Gozlem(fiyat: $0.fiyat, an: $0.an) }
                if let g = SKTrainGrafikSunum.sonGorulen(tik: tik, mumlar: yeni.map(SKTrainGrafikSunum.Mum.init(candle:)),
                                                         simdi: Date().timeIntervalSince1970), g != tik {
                    SKGrafikSonNokta.ortak.yaz(sembol, fiyat: g.fiyat, an: g.an)
                }
            } else if let son = yeni.last { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: son.close, an: son.closeTime) }
            yuklemeNotu = yeni.isEmpty ? .kaynakYok : nil
            return yeni.isEmpty ? .bos : .dolu
        } catch {
            // 571 (X133 deseni): görünüm/piyasa değişince `.task(id:)` iptal olur — iptal «ulaşılamadı» değil; nota ve
            // son mumlara dokunmaz, yeniden sorma döngüsü de biter (yeni görev kendisi sorar).
            if Task.isCancelled { return .kalici }
            // Başka piyasanın mumu bu başlığın altında kalmaz.
            if yukluSembol != sembol { yuklenenMumlar = [] }
            let not = SKTerminalHatasi.sinifla(error)
            yuklemeNotu = not
            if let api = error as? APIError, case .server(let status, _) = api, status == 429 { return .sinirli }
            // 4xx (`istekReddi`) kalıcıdır: sunucu isteği kabul etmedi, yeniden sormak seli büyütür (Train grafiğiyle aynı kural; iniş d1 K1).
            return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata
        }
    }

    /// Aynı dakika dilimi: son mumun kapanışı; yeni dilim: yeni mum (1m). X161: karar Train'in `tik` kuralı (tek kopya).
    private func sonMumuGuncelle(_ fiyat: Double) {
        let simdi = Date().timeIntervalSince1970
        SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)
        let karar = SKFiyatGrafikSunum.tik(son: yuklenenMumlar.last.map(SKTrainGrafikSunum.Mum.init(candle:)), fiyat: fiyat, simdi: simdi)
        // X272: son mum artık canlı tikten — son değer etiketi veri renginde.
        if karar != .yok, !canliTikUygulandi { canliTikUygulandi = true }
        switch karar {
        case .guncelle(let m):
            yuklenenMumlar[yuklenenMumlar.count - 1] = Candle(sunum: m)
        case .yeniMum(let m):
            yuklenenMumlar.append(Candle(sunum: m))
            if yuklenenMumlar.count > SKFiyatGrafikSunum.pencere {
                yuklenenMumlar.removeFirst(yuklenenMumlar.count - SKFiyatGrafikSunum.pencere)
            }
            // X287 (B102): `.mum` (gerçek OHLC) dilimi boşlukta başladıysa açılış ilk görülen tiktir — tek düzeltme okuması.
            // `.alan` (Arena · LSA) çizgi serisidir: açılış çizilmez, ek istek yok.
            if kaynak == .mum, let d = SKTrainGrafikSunum.boslukDuzeltmesi(yeniMum: m.acilis, etkinlesme: etkinlesme,
                                                                          aralikSn: SKFiyatGrafikSunum.aralikSn) {
                duzeltme = d
            }
        case .yok:
            break
        }
    }

    private func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}

// MARK: - Açılış ön yüklemesi (X381)

/// X381 (TF 2017 aday 638736ea, ölçüm `TF-2017-kanit/x381-ilk-acilis/`): soğuk açılışta Terminal açılış videosu bitince
/// (≈ 6,5 sn) kurulur; grafiğin mum isteği ancak O ZAMAN gidiyordu ve sunucunun önbelleksiz `klines` okuması 2,6–3,7 sn
/// sürüyordu → grafik 10,4–11,4. saniyede. Okuma artık video sürerken başlar (`AppCoordinator.startPrefetchingData`);
/// grafik kurulunca aynı görevi bekler. Tek piyasa, ömrü `SKFiyatGrafikSunum.onYuklemeOmruSn`; veri
/// uydurulmaz — hata, bayat ya da başka piyasa hâlinde grafik kendi isteğini atar (bugünkü yol).
@MainActor
enum SKGrafikOnYukleme {
    private static var tutulan: (sembol: String, an: TimeInterval, gorev: Task<[SKKlineMumDTO], Error>)?

    /// Açılış başına bir kez; oturum ya da adres yoksa ağa çıkmaz. Beklenmez (ateşle-unut).
    static func baslat(sembol: String) {
        guard tutulan == nil, Auth.auth().currentUser != nil, APIConfig.adres != nil else { return }
        let gorev = Task {
            try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.mumSayisi)
        }
        tutulan = (sembol, Date().timeIntervalSince1970, gorev)
    }

    /// Tutulan görevi verir; geçerli değilse (başka piyasa · bayat) bırakır ve `nil`. Okumak tüketmez: ömrü içinde her
    /// okuyucu aynı yanıtı alır (sunucu önbelleğinin o süredeki davranışı).
    static func al(sembol: String) -> Task<[SKKlineMumDTO], Error>? {
        guard let t = tutulan else { return nil }
        let yas = Date().timeIntervalSince1970 - t.an
        guard SKFiyatGrafikSunum.onYuklemeGecerli(istenen: sembol, tutulan: t.sembol, yasSn: yas) else {
            tutulan = nil
            return nil
        }
        return t.gorev
    }

    /// Sonraki okuma ağdan (X287 düzeltme okuması).
    static func birak() { tutulan = nil }
}

// MARK: - Saf sunum (swiftc fikstürü: `sk_terminal_grafik_x161_guard`)

// TERMINAL-GRAFIK-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation + `SKTrainGrafikSunum` kullanır: nöbet onu Train'in saf bloğuyla birlikte kesip
// `swiftc` ile derler. Birleştirme ve tik kuralı Train'indir (X161: iki kopya yok).
enum SKFiyatGrafikSunum {
    typealias Mum = SKTrainGrafikSunum.Mum
    /// 1m dilimi (sunucu `binance.service`: aynı dakika slotu son noktayı değiştirir, yeni slot nokta ekler).
    static let aralikSn: Double = 60
    /// Grafikte tutulan en çok nokta (tik ekledikçe ve birleştirmede aynı tavan).
    static let pencere = 400
    /// KARAR 159: SK Terminal'in istediği geçmiş — `GET /market/klines` 1m ×300 (web Terminal ve X231 karar notuyla aynı).
    static let mumSayisi = 300
    /// X231: ilk açılışta görünen son mum sayısı (prototip / web LWC varsayılanı ~55, RN 60); geri kaydırılır, 300'ün tamamı orada.
    static let gorunurMum = 60

    /// X381: ön yüklemenin ömrü — sunucunun 1m `klines` önbelleğiyle aynı kural (aralık / 2; `klines.service` `klinesTtlSaniye`).
    /// Daha eski okuma grafiğe verilmez: sunucudan şimdi sorulsa gelecek yanıttan bayat olurdu.
    static let onYuklemeOmruSn: Double = aralikSn / 2

    /// X381: tutulan ön yükleme bu istekte kullanılır mı — aynı piyasa VE yaşı ömrün içinde (sınır dahil). Sonlu olmayan
    /// ya da eksi yaş (saat geri alındı) kullanılmaz.
    static func onYuklemeGecerli(istenen: String, tutulan: String, yasSn: Double) -> Bool {
        istenen == tutulan && yasSn.isFinite && yasSn >= 0 && yasSn <= onYuklemeOmruSn
    }

    /// X287: emir formu önizlemesinin geçerli tarafı, canlı fiyata göre.
    enum Taraf: Equatable {
        case ustunde
        case altinda
    }

    /// Çizgi ölçeğe girer mi (X287 · B108 karesi). Kuralı olmayan çizgi bugünkü bayrağıyla; kurallı önizleme yalnız canlı
    /// fiyatın DOĞRU tarafındaysa (sunucu `tetikSorunu`: TP long'da `tp > fiyat`, short'ta `tp < fiyat`; SL tersi; ≤ 0
    /// geçersiz). Canlı fiyat bilinmiyorsa bayrak (mum yokken ölçek de yok). Bayrağı `false` olan çizgi hiç açılmaz (X269).
    static func olcegeGirer(fiyat: Double, bayrak: Bool, taraf: Taraf?, canli: Double?) -> Bool {
        guard bayrak, let taraf, let canli, canli.isFinite, canli > 0 else { return bayrak }
        guard fiyat.isFinite, fiyat > 0 else { return false }
        return taraf == .ustunde ? fiyat > canli : fiyat < canli
    }

    /// `/market/klines` satırları → mumlar (KARAR 159): Train'in süzgeci (`SKTrainGrafikSunum.mum`: sonlu olmayan, düşük ≤ 0,
    /// yüksek < max(açılış, kapanış) … düşer); ms → sn. Sıra korunur; aynı ya da geri açılışlı satır düşer (yarış / sırasız yanıt).
    static func mumlar(_ satirlar: [(acilisMs: Double, open: Double, high: Double, low: Double, close: Double, hacim: Double,
                                     kapanisMs: Double)]) -> [Mum] {
        var sonuc: [Mum] = []
        for r in satirlar {
            guard let m = SKTrainGrafikSunum.mum(acilisMs: r.acilisMs, open: r.open, high: r.high, low: r.low, close: r.close,
                                                 hacim: r.hacim, kapanisMs: r.kapanisMs) else { continue }
            if let son = sonuc.last, m.acilis <= son.acilis { continue }
            sonuc.append(m)
        }
        return sonuc
    }

    /// `GET /market/chart?interval=1m` noktaları (`[ts ms, fiyat]`, sunucunun o dakikadaki SON tiki) → dakika dilimine
    /// oturmuş mumlar: açılış dilimin başı, kapanış anı tikin gerçek anı. Eskiden açılış tikin kendi anıydı (ör. 12:00:59,6);
    /// istek sürerken tikin açtığı 12:01 mumu yanıtla siliniyor, sonraki tik `şimdi − açılış < 60` ile 12:00 noktasına
    /// yazılıyor, 12:01 noktası ~1 dk görünmüyordu (X161). Bozuk nokta (sonlu olmayan, fiyat ≤ 0) düşer; aynı dilimde iki
    /// nokta (iki yazıcı yarışı) tek muma birleşir, sonraki kapanır.
    static func dilimle(_ noktalar: [[Double]]) -> [Mum] {
        var sonuc: [Mum] = []
        for n in noktalar {
            guard n.count >= 2, n[0].isFinite, n[1].isFinite, n[0] > 0, n[1] > 0 else { continue }
            let an = n[0] / 1000, fiyat = n[1]
            let bas = floor(an / aralikSn) * aralikSn
            if let son = sonuc.last, son.acilis >= bas {
                guard son.acilis == bas else { continue }
                sonuc[sonuc.count - 1] = Mum(acilis: bas, open: son.open, high: max(son.high, fiyat), low: min(son.low, fiyat),
                                             close: fiyat, hacim: 0, kapanis: an)
            } else {
                sonuc.append(Mum(acilis: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat, hacim: 0, kapanis: an))
            }
        }
        return sonuc
    }

    /// Canlı tik: Train'in `tik` kuralı, 1m dilimiyle. İki Terminal farkı (eski davranış korunur): geçmiş yokken tik ilk
    /// mumu açar (boş yanıttan sonra grafik tikle çizilir); cihaz saati son mumun açılışından gerideyse tik o muma yazılır
    /// (saat kayması tiki düşürmez).
    static func tik(son: Mum?, fiyat: Double, simdi: Double) -> SKTrainGrafikSunum.Tik {
        guard fiyat.isFinite, fiyat > 0, simdi.isFinite else { return .yok }
        guard let son else {
            let bas = floor(simdi / aralikSn) * aralikSn
            return .yeniMum(Mum(acilis: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                                hacim: 0, kapanis: bas + aralikSn - 0.001))
        }
        return SKTrainGrafikSunum.tik(son: son, fiyat: fiyat, simdi: max(simdi, son.acilis), aralikSn: aralikSn)
    }
}
// TERMINAL-GRAFIK-SAF:SON

// MARK: - Son gerçek nokta (KARAR 97)

/// Grafiğin çizdiği son GERÇEK nokta (sunucu mumu ya da canlı tik), piyasa
/// başına. Uydurma yok: yalnız grafiğin kendi verisinden yazılır. Başlık
/// (`SKGrafikBasligi`) WS tiki yoksa "son görülen"i buradan okur — iz kodu
/// tek başına kalmaz.
@MainActor
@Observable
final class SKGrafikSonNokta {
    static let ortak = SKGrafikSonNokta()
    struct Nokta: Equatable { let fiyat: Double; let an: TimeInterval }
    private(set) var noktalar: [String: Nokta] = [:]
    private init() {}

    func yaz(_ sembol: String, fiyat: Double, an: TimeInterval) {
        guard fiyat.isFinite, fiyat > 0, an.isFinite, an > 0 else { return }
        // X150 (578 · KARAR 97): kayıt yalnız ileri gider. Yeniden istenen geçmiş (Train bayat önbelleği, Terminal
        // yeniden bağlanış) canlı tikin gerçek anını + fiyatını eski bir okumayla ezmez.
        if let eski = noktalar[sembol], an < eski.an { return }
        let n = Nokta(fiyat: fiyat, an: an)
        if noktalar[sembol] != n { noktalar[sembol] = n }
    }

    func oku(_ sembol: String) -> Nokta? { noktalar[sembol] }

    /// X249 (S8): başlığın okuduğu tik (`SKTerminalBeslemeOkuyucu` fiyat + `yasMs`) → nokta. Yaş TAM saniye: `simdi − k`
    /// (k tamsayı) farkı kayan noktada kesin → `SKGecenSure.kisa` başlığın `yasMs / 1000`ü ile aynı sayıyı yazar.
    static func tikten(_ tik: TickerData?, yasMs: Int?, simdi: Date) -> Nokta? {
        guard let tik, let yasMs, tik.price.isFinite, tik.price > 0 else { return nil }
        return Nokta(fiyat: tik.price, an: simdi.timeIntervalSince1970 - Double(yasMs / 1000))
    }

    /// "ÇEVRİMDIŞI · son görülen $83.160,00 · 31 sa 05 dk önce" — fiyat + yaş birlikte.
    static func cevrimdisiSatiri(_ n: Nokta, simdi: Date = Date()) -> String {
        AppLocale.t("sk.terminal.grafik.sonGorulen",
                    SKSanalDolar.fiyat(n.fiyat, dil: AppLocale.paraDili),
                    SKGecenSure.kisa(simdi.timeIntervalSince1970 - n.an, dil: AppLocale.paraDili))
    }

    /// Başlık satırı (rozet zaten ÇEVRİMDIŞI der): "son görülen $83.160,00 · 31 sa 05 dk önce".
    static func baslikSatiri(_ n: Nokta, simdi: Date = Date()) -> String {
        AppLocale.t("sk.terminal.sonGorulenOnce",
                    SKSanalDolar.fiyat(n.fiyat, dil: AppLocale.paraDili),
                    SKGecenSure.kisa(simdi.timeIntervalSince1970 - n.an, dil: AppLocale.paraDili))
    }
}

// MARK: - Canlılık katmanı (yaprak)

/// #469: tek satırda `Capsule` ile birebir (köşe = boyun yarısı), satır sarınca köşe tek satırın yarıçapında kalır
/// (kapsülün iki satırlık yuvarlağı yazının köşelerini keserdi).
struct SKSarilanKapsul: Shape {
    /// Tek satırın yarıçapı (çağıranın ölçeğinde; `Shape` aktörsüz, `normalize` çağıran tarafta).
    var kose: CGFloat

    func path(in r: CGRect) -> Path {
        Path(roundedRect: r, cornerRadius: min(r.height / 2, kose))
    }
}

/// Grafiğin dürüstlük katmanı. Saniyelik besleme okuması yalnız bu yaprakta
/// (kök yaprak kuralı: `TradingChart` 1 s'lik `TimelineView`e girmez).
/// · OFFLINE + son görülen mum var → mumlar SOLUK (zemin örtüsü) + tek satır
/// · OFFLINE + mum yok → tek satır
/// · LAST TRADE (X135, bağlı ama sembol sessiz) → solma YOK, "last seen $X · N s ago"
/// · hesap yok → hesap satırı · bağlıyken boş → yükleme notu (ör. "No live source yet.")
/// · ilk yanıt gelmeden → "Loading the chart…" · grafik motoru kurulamadı → "CHART OFFLINE · live price above"
struct SKGrafikCanlilikKatmani: View {
    let sembol: String
    let mumVar: Bool
    let not: SKTerminalHatasi?
    let cizimYok: Bool
    /// X381 (denetim 2): grafik motoru mumları yazdı mı. Varsayılan YOK — her çağıran kendi grafiğinin hâlini verir.
    let cizildi: Bool
    /// Grafiğin soluk hâli: yalnız değiştiğinde yazılır (saniyelik okuma burada kalır).
    @Binding var cevrimdisi: Bool
    /// X249 (S9b): sembol sessiz (LAST TRADE) — son değer etiketi başlıktaki fiyatla aynı rolde soluk; yalnız değişince.
    var sonIslem: Binding<Bool>? = nil

    /// Son görülen veri bu kadar görünür kalır (OFFLINE emsali `SKUyanisRoot` 0.6).
    static let solukGorunurluk = 0.6
    /// Veri rengi zemine doğru aynı oranda: OFFLINE grafiğin (çizgi · alan ·
    /// son değer etiketi) tek rengi. Tema değişince yeniden hesaplanır.
    @MainActor static var solukRenk: String {
        "#" + TemaYonetici.karisim(TemaYonetici.palet.zemin, String(SKTemaHex.veri.dropFirst()), oran: solukGorunurluk)
    }

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { durum, tik, yasMs in
            ZStack(alignment: .topLeading) {
                if durum == .cevrimdisi, mumVar, not != .hesapGerekli {
                    Color.rdlZemin.opacity(1 - Self.solukGorunurluk)
                }
                if let satir = satir(durum, tik: tik, yasMs: yasMs) {
                    // Sol üst: mum varken alt köşedeki satır zaman ekseni etiketinin
                    // üstüne biniyordu (ölçüldü 10-02 kare); fiyat ölçeği sağda, sol
                    // üst boş. Zemin kapsülü çizginin üstünde okunur kalsın diye
                    // (emsal `SKBtcFallKatmanlari` 0.92).
                    // #469 (denetci-3 AX1 TR «ÇEVRİMDIŞI · son görülen $60.777,38 · 7…»): satır kesilmez, küçülmez —
                    // sığmazsa sözcük arasından alt satıra iner; zemin tek satırda kapsül, çok satırda köşesi aynı.
                    SKYuzeyDurumu(metin: satir, sarar: true)
                        .rdlTusIcBoslugu(.satirMetni, 8)
                        .padding(.vertical, normalizeHeight(4))
                        .background(Color.rdlZemin.opacity(0.92), in: SKSarilanKapsul(kose: normalize(12)))
                        .padding(normalize(8))
                }
            }
            .allowsHitTesting(false)
            .onChange(of: durum == .cevrimdisi, initial: true) { _, v in
                if cevrimdisi != v { cevrimdisi = v }
            }
            .onChange(of: durum == .sonIslem, initial: true) { _, v in
                if let sonIslem, sonIslem.wrappedValue != v { sonIslem.wrappedValue = v }
            }
        }
    }

    /// X249 (S8, TF 2017 elle deneme 11 · 12 · 36): başlık «$0,25800 · son görülen 22 sn» derken bu satır «son görülen
    /// $0,25790 · 1 dk önce» diyordu — başlık deponun tikini (`SKTerminalBeslemeOkuyucu`: fiyat + `yasMs`), satır grafiğin
    /// kendi son noktasını (`SKGrafikSonNokta`) okuyordu. Tek kaynak: başlığın sırası aynen (KARAR 97) — tik varsa onun
    /// fiyatı ve yaşı (başlıkla aynı saniye sayısı), yoksa grafiğin son gerçek noktası (başlık da o zaman onu okur).
    private func satir(_ durum: SKBeslemeDurumu, tik: TickerData?, yasMs: Int?) -> String? {
        if not == .hesapGerekli { return AppLocale.t(SKTerminalHatasi.hesapGerekli.metinAnahtari) }
        let dil = AppLocale.paraDili
        let simdi = Date()
        if durum == .cevrimdisi {
            // KARAR 97: eski mum yaşı söylenmeden durmaz — fiyat + yaş. X249 (S8): önce başlığın tiki, yoksa grafiğin noktası.
            if mumVar, let n = SKGrafikSonNokta.tikten(tik, yasMs: yasMs, simdi: simdi) ?? SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.cevrimdisiSatiri(n, simdi: simdi) }
            return AppLocale.t("sk.terminal.grafik.canliYok", value: "OFFLINE · no live data")
        }
        if durum == .sonIslem, mumVar {
            // X135: bağlantı canlı, bu sembolde işlem yok — OFFLINE sözü yok, grafik
            // solmaz; son işlemin fiyatı + yaşı (rozet "LAST TRADE" der).
            if let tik, let yasMs {
                return AppLocale.t("sk.terminal.sonGorulen", SKSanalDolar.fiyat(tik.price, dil: dil), yasMs / 1000)
            }
            if let n = SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.baslikSatiri(n) }
            return nil
        }
        // X248 (S2): sessiz sembolde mum yokken de yükleme notu / «Grafik yükleniyor…» (ETH ile JUP aynı davranır).
        if cizimYok { return AppLocale.t("sk.terminal.grafik.cizimYok", value: "CHART OFFLINE · live price above") }
        if !mumVar || !cizildi {
            if !mumVar, let not { return AppLocale.t(not.metinAnahtari) }
            // İlk yanıt gelene VE grafik motoru onu yazana dek alan boş kalmaz (rol: `sk.terminal.*.bekliyor`; X381 G5).
            return AppLocale.t("sk.terminal.grafik.bekliyor", value: "Loading the chart…")
        }
        return nil
    }
}
