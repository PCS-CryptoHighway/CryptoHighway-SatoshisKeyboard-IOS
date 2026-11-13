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
    /// Besleme OFFLINE mı — katman yaprağı yalnız GEÇİŞTE yazar (KARAR 97 soluk).
    @State private var cevrimdisi = false

    var body: some View {
        grafik
            .frame(height: normalize(240))
            .overlay(alignment: .topLeading) {
                SKGrafikCanlilikKatmani(sembol: sembol, mumVar: !mumlar.isEmpty, not: yuklemeNotu, cizimYok: cizimYok,
                                        cevrimdisi: $cevrimdisi)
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
            .onReceive(RealTimeCenter.shared.service.statePublisher
                .removeDuplicates()
                .receive(on: DispatchQueue.main)) { s in
                // Yeniden abonelikteki tekrar (s == sonSoket) hiçbir şey yazmaz.
                guard s != sonSoket else { return }
                let baglandi = s == .connected
                sonSoket = s
                // C5: sunucu döndü — boş grafik hemen yeniden ister (geri çekilmeyi beklemez).
                if baglandi, etkin, mumlar.isEmpty, yuklemeNotu != .hesapGerekli { uyandirma += 1 }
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
            TradingChart(candles: mumlar, symbol: sembol, interval: "1m", dil: AppLocale.paraDili,
                         tintHex: cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : SKTemaHex.veri,
                         fiyatCizgileri: cizgiler,
                         cizimHatasi: { cizimYok = true },
                         cevirici: cevirici,
                         fiyatEkseniOlceklenir: fiyatEkseniOlceklenir)
        } else {
            Color.clear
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
            let token = try await ilkDeger(FirebaseAuthService.shared.getTokenAsync())
            let yanit = try await ilkDeger(MarketService.shared.getChart(symbol: sembol, interval: "1m", bearerToken: token))
            let yeni: [Candle] = yanit.data.compactMap { nokta in
                guard nokta.count >= 2 else { return nil }
                let ts = nokta[0] / 1000.0, fiyat = nokta[1]
                return Candle(openTime: ts, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                              volume: 0, quoteVolume: 0, closeTime: ts, takerBuyQuoteVolume: 0)
            }
            // Boş yanıt aynı piyasanın son görülen mumlarını silmez (soluk durur).
            if !yeni.isEmpty || yukluSembol != sembol { yuklenenMumlar = yeni }
            yukluSembol = sembol
            if let son = yeni.last { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: son.close, an: son.closeTime) }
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

    /// Aynı dakika: son mumun kapanışı; yeni dakika: yeni mum (1m dilimi).
    private func sonMumuGuncelle(_ fiyat: Double) {
        let simdi = Date().timeIntervalSince1970
        SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)
        if let son = yuklenenMumlar.last, simdi - son.openTime < 60 {
            yuklenenMumlar[yuklenenMumlar.count - 1] = Candle(openTime: son.openTime, open: son.open,
                                              high: max(son.high, fiyat), low: min(son.low, fiyat), close: fiyat,
                                              volume: 0, quoteVolume: 0, closeTime: simdi, takerBuyQuoteVolume: 0)
        } else {
            let bas = floor(simdi / 60) * 60
            yuklenenMumlar.append(Candle(openTime: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                                 volume: 0, quoteVolume: 0, closeTime: simdi, takerBuyQuoteVolume: 0))
            if yuklenenMumlar.count > 400 { yuklenenMumlar.removeFirst(yuklenenMumlar.count - 400) }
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
    /// Grafiğin soluk hâli: yalnız değiştiğinde yazılır (saniyelik okuma burada kalır).
    @Binding var cevrimdisi: Bool

    /// Son görülen veri bu kadar görünür kalır (OFFLINE emsali `SKUyanisRoot` 0.6).
    static let solukGorunurluk = 0.6
    /// Veri rengi zemine doğru aynı oranda: OFFLINE grafiğin (çizgi · alan ·
    /// son değer etiketi) tek rengi. Tema değişince yeniden hesaplanır.
    @MainActor static var solukRenk: String {
        "#" + TemaYonetici.karisim(TemaYonetici.palet.zemin, String(SKTemaHex.veri.dropFirst()), oran: solukGorunurluk)
    }

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: sembol) { durum, _, _ in
            ZStack(alignment: .topLeading) {
                if durum == .cevrimdisi, mumVar, not != .hesapGerekli {
                    Color.rdlZemin.opacity(1 - Self.solukGorunurluk)
                }
                if let satir = satir(durum) {
                    // Sol üst: mum varken alt köşedeki satır zaman ekseni etiketinin
                    // üstüne biniyordu (ölçüldü 10-02 kare); fiyat ölçeği sağda, sol
                    // üst boş. Zemin kapsülü çizginin üstünde okunur kalsın diye
                    // (emsal `SKBtcFallKatmanlari` 0.92).
                    SKYuzeyDurumu(metin: satir)
                        .rdlTusIcBoslugu(.satirMetni, 8)
                        .padding(.vertical, normalizeHeight(4))
                        .background(Color.rdlZemin.opacity(0.92), in: Capsule())
                        .padding(normalize(8))
                }
            }
            .allowsHitTesting(false)
            .onChange(of: durum == .cevrimdisi, initial: true) { _, v in
                if cevrimdisi != v { cevrimdisi = v }
            }
        }
    }

    private func satir(_ durum: SKBeslemeDurumu) -> String? {
        if not == .hesapGerekli { return AppLocale.t(SKTerminalHatasi.hesapGerekli.metinAnahtari) }
        if durum == .cevrimdisi {
            // KARAR 97: eski mum yaşı söylenmeden durmaz — fiyat + yaş.
            if mumVar, let n = SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.cevrimdisiSatiri(n) }
            return AppLocale.t("sk.terminal.grafik.canliYok", value: "OFFLINE · no live data")
        }
        if durum == .sonIslem {
            // X135: bağlantı canlı, bu sembolde işlem yok — OFFLINE sözü yok, grafik
            // solmaz; son işlemin fiyatı + yaşı (rozet "LAST TRADE" der).
            if mumVar, let n = SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.baslikSatiri(n) }
            return nil
        }
        if cizimYok { return AppLocale.t("sk.terminal.grafik.cizimYok", value: "CHART OFFLINE · live price above") }
        if !mumVar {
            if let not { return AppLocale.t(not.metinAnahtari) }
            // İlk yanıt gelene dek alan boş kalmaz (rol: `sk.terminal.*.bekliyor`).
            return AppLocale.t("sk.terminal.grafik.bekliyor", value: "Loading the chart…")
        }
        return nil
    }
}
