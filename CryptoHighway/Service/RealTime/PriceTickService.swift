//
//  PriceTickService.swift
//  CryptoHighway
//
//  Fiyat akışı sigorta — backend WS market:price_update artık saliesine
//  yayınlanıyor (binance.service.ts → Redis Pub/Sub → wssOnline.ts fanout).
//  Bu service WS sessiz kaldığında devreye giren battery-friendly fallback.
//
//  Dumb client mantığı: client backend'e bağlanır, backend canlı fiyat
//  push eder. PriceStore.shared.tickers tek source-of-truth.
//
//  Şarj-friendly: polling AÇIK iken iki bağımsız neden var (OR logic):
//   • Pro tab visible (chart canlı olmak için)
//   • Open position var (PnL canlı recompute için)
//  İkisi de false ise polling KAPALI — sıfır CPU/network/battery.
//
//  Cadence: 5sn fallback. WS canlı çalıştığı için polling sadece güvenlik
//  ağı; saliesine fiyat zaten WS push'tan geliyor.
//

import Combine
import Foundation

@MainActor
final class PriceTickService {
    static let shared = PriceTickService()

    /// Polling cadence in seconds. WS canlı push olduğu için bu sadece
    /// fallback — 5sn'de bir REST tickers fetch (battery dostu, network
    /// minimum). WS sessiz kaldığında bile chart/PnL bayatlamaz.
    private let interval: TimeInterval = 5.0

    /// Aktif polling timer cancellable. nil iken polling kapalı (battery saving).
    private var pollCancellable: AnyCancellable?

    /// Driver state — bu ikisinden **HERHANGİ BİRİ** true iken polling açık
    /// (kod `||`, aşağıdaki `reconcile()`).
    ///
    /// ⚠ 2026-08-24 — bu satır "bu üçü AND iken" diyordu ve **hem sayı hem
    /// operatör yanlıştı** (iki alan var, ve bağlaç OR). Kod DOĞRU: açık
    /// pozisyonu olan oyuncunun uPNL'si Pro sekmesinde olmasa da güncel
    /// kalmalı — hemen altındaki kendi cümlesi ("ikisi de false ise sıfır
    /// polling") zaten OR mantığını anlatıyor. Yani kusur koddaydı değil
    /// YORUMDAYDI; ve bayat bir yorum, okuyanı yanlış yeri onarmaya
    /// gönderdiği için sessiz bir tuzaktır.
    private var hasOpenPositions: Bool = false
    private var isProTabVisible: Bool = false

    /// Son fetch in-flight ise yeni tick atlanır (network back-pressure).
    private var inFlight: Bool = false

    private var fetchCancellable: AnyCancellable?

    /// İstek seli onarımı (2026-10-02): üst üste boş / hatalı / 429 yanıtta kadans
    /// `IstekGeriCekilme` ile seyrelir (5 s ızgarada → tavan 30 s; 429 → tavan);
    /// dolu yanıt sıfırlar. Kapatıp açmak (sekme gidip gelmek) beklemeyi aşamaz:
    /// `startPolling`in anlık tik'i de bu kapıdan geçer.
    private var ardisikBasarisiz = 0
    private var sonrakiIzin: Date = .distantPast

    private init() {}

    // MARK: - Public state setters (PositionsViewModel + MainFlowRouter çağırır)

    func setHasOpenPositions(_ value: Bool) {
        guard hasOpenPositions != value else { return }
        hasOpenPositions = value
        reconcile()
    }

    func setProTabVisible(_ value: Bool) {
        guard isProTabVisible != value else { return }
        isProTabVisible = value
        reconcile()
    }

    // MARK: - Reconcile — driver state'ten polling on/off karar verir

    /// Polling açık olması için iki bağımsız neden var:
    /// • Pro tab visible → chart canlı tick'lemeli (pozisyon olmasa da)
    /// • Open position var → PnL canlı recompute edilmeli (Pro'da olmasan da
    ///   uPNL Activity Top-Navigator gibi yerlerde anlık görünür)
    /// İkisi de false ise sıfır polling — şarj minimum.
    private func reconcile() {
        let shouldPoll = hasOpenPositions || isProTabVisible
        if shouldPoll {
            startPolling()
        } else {
            stopPolling()
        }
    }

    private func startPolling() {
        guard pollCancellable == nil else { return }
        // Hemen bir tick at — interval beklemeden ilk fiyatı çek.
        tick()
        pollCancellable = Timer
            .publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopPolling() {
        guard pollCancellable != nil else { return }
        pollCancellable?.cancel()
        pollCancellable = nil
        fetchCancellable?.cancel()
        fetchCancellable = nil
        yuzdeCancellable?.cancel()
        yuzdeCancellable = nil
        buOkumaYeniden = false   // X350: kesilen yeniden okumanın bayrağı kalmasın (sıradaki okuma yeniden deneyebilsin)
        inFlight = false
    }

    // MARK: - Tick — /market/prices.olcum fetch + PriceStore push (X227 · X163-S2)
    //
    // Yedek fiyat Server `/market/prices.olcum`: Binance tiki, coin başına an (`asOf`) + eşik (`tazeMs`).
    // Eskiden `/market/tickers` (CoinGecko, sunucuda 30 sn önbellek, zaman damgasız) idi; X163 ölçümünde sakin
    // piyasada BTC ortalama $69 geride. Tik yok / eşikten eski coin `olcum`da yoktur → yazılmaz (OFFLINE dürüst).
    // 24 sa yüzdesi CoinGecko'dan kalır ama seyrek (`yuzdeKadansi` tikte bir, sunucu önbelleğiyle aynı 30 sn)
    // ve YALNIZ yüzde yazar (`applyYuzdeler`) — CoinGecko fiyatı depoya girmez.

    /// Her `yuzdeKadansi` başarılı tikte bir 24 sa yüzdesi okunur (5 sn × 6 = 30 sn = sunucu `market:tickers` TTL'i).
    private let yuzdeKadansi = 6
    private var tikSayaci = 0
    private var yuzdeCancellable: AnyCancellable?

    private func tick() {
        guard !inFlight else { return }  // önceki istek bitmediyse atla
        guard Date() >= sonrakiIzin else { return }  // geri çekilme sürüyor
        inFlight = true

        fetchCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getPrices(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.inFlight = false
                // Sessiz yedek — bir sonraki izinli tick yine dener.
                if case .failure(let hata) = completion {
                    var sinirli = false
                    if let api = hata as? APIError, case .server(let status, _) = api { sinirli = status == 429 }
                    self?.basarisiz(sinirli: sinirli)
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // `olcum` boş/yok: Server'da taze tik yok (akış durdu) ya da eski Server → yazılacak gerçek fiyat yok.
                guard let olcum = response.olcum, !olcum.isEmpty else {
                    self.basarisiz(sinirli: false)
                    return
                }
                self.ardisikBasarisiz = 0
                self.sonrakiIzin = .distantPast
                PriceStore.shared.applyYedek(olcum)
                if self.tikSayaci % self.yuzdeKadansi == 0 { self.yuzdeTazele() }
                self.tikSayaci &+= 1
            }
    }

    /// X338 (2026-11-16): yoklama kapalıyken de (Pro görünmüyor, açık pozisyon yok) 24 sa yüzdesini gösteren yüzey
    /// (Piyasa arama sayfası) açılışta bir kez okutur. Yoklama yalnız Pro / açık pozisyonda koşar; Fun › Piyasa'da depo
    /// yüzdesi hiç okunmuyordu → arama satırı «%0,00» (başlık kendi `/market/tickers` okumasıyla «+%2,29»).
    func yuzdeleriOku() {
        yuzdeTazele()
    }

    /// X350 (KARAR 163: liste = başlık, tek sayı) — alansız yanıt, açılışı TAZELENMESİ GEREKEN coin varsa bir kez daha okutur.
    /// Server `/market/tickers`ta Binance'i en çok 1,5 sn bekler; geç kalan okumada `open24h` alanını koymaz, isteği arka
    /// planda bitirir ve «sonraki okuma alır» (`acilis24.ts` yokluk kuralı). Sonraki okuma yoksa (Fun › Piyasa: yoklama
    /// kapalı) liste CoinGecko yüzdesinde, başlık CoinGecko türetmesinde kalıyordu → aynı coin, iki sayı.
    /// «Tazelenmesi gereken» = açılışı hiç bilinmeyen YA DA kaydı sunucunun bir tazeleme turundan (60 sn) eski olan coin
    /// (`SK24SaatAcilisDefteri.tazelenmeli`): taze kaydı olan coin için alansız yanıt yeniden okutmaz.
    /// Tek deneme: yeniden okuma da açılışsız dönerse durur (istek seli yok); sıradaki olağan okuma yine bir kez dener.
    private let acilisYenidenOkumaSn: TimeInterval = 2
    private var acilisYenidenOkumaBekliyor = false
    private var buOkumaYeniden = false
    /// X350 — son `/market/tickers` yüzde okumasının başladığı an (yaş yoklaması bunu sıklık kapısı olarak okur).
    private var sonYuzdeOkumaAn: TimeInterval = 0

    /// X350 — açılışların yaş yoklaması. Piyasa ekranı açıkken 1 sn kadansında çağrılır (`MarketViewModel`; fiyat tikinde
    /// DEĞİL). Depo sınırı (iki tazeleme turu) aşan kaydı bırakır; defter okuma istiyorsa (bir turdan eski kayıt ya da
    /// bırakılıp dönmemiş sembol) VE son okumadan beri yoklamanın kendi yüzde kadansı (`yuzdeKadansi` × `interval` = 30 sn)
    /// geçtiyse bir okuma başlatır. Yoklama kapalıyken (Fun › Piyasa) pencereyi kaydıran tek yol budur; Pro'da olağan
    /// okuma zaten 30 sn'de bir koştuğu için burası çoğunlukla sessiz kalır. Uçan / bekleyen okuma varken başlatmaz.
    func acilislariYokla(simdi: TimeInterval = Date().timeIntervalSince1970) {
        guard PriceStore.shared.acilisYasiniDenetle(simdi: simdi) else { return }
        guard yuzdeCancellable == nil, !acilisYenidenOkumaBekliyor,
              simdi - sonYuzdeOkumaAn >= Double(yuzdeKadansi) * interval else { return }
        yuzdeTazele()
    }

    func acilisIcinYenidenOku() {
        guard !acilisYenidenOkumaBekliyor else { return }
        acilisYenidenOkumaBekliyor = true
        DispatchQueue.main.asyncAfter(deadline: .now() + acilisYenidenOkumaSn) { [weak self] in
            guard let self else { return }
            self.acilisYenidenOkumaBekliyor = false
            guard self.yuzdeCancellable == nil else { return }   // başka bir okuma uçuyor: kararı o verir
            self.buOkumaYeniden = true
            self.yuzdeTazele()
        }
    }

    /// 24 sa yüzdesi — CoinGecko `/market/tickers` (sunucuda 30 sn önbellek). Yalnız `changePercent` yazar.
    /// K163 (c): aynı okumada Binance 24 sa açılışı (`open24h` + `open24hAt`) da depoya gider — her okumada tazelenir.
    private func yuzdeTazele() {
        guard yuzdeCancellable == nil else { return }
        sonYuzdeOkumaAn = Date().timeIntervalSince1970
        yuzdeCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.yuzdeCancellable = nil
                self?.buOkumaYeniden = false
            } receiveValue: { [weak self] response in
                var yigin: [(symbol: String, pct: Double, acilis: Double?, acilisAn: Double?)] = []
                var acilisEksik = false
                let simdi = Date().timeIntervalSince1970
                for ticker in response.data {
                    guard let pct = ticker.priceChangePercentage24h else { continue }
                    let base = ticker.symbol.buyukHarf(.kod)
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "")
                        .replacingOccurrences(of: "P1X", with: "")
                    guard !base.isEmpty else { continue }
                    yigin.append((base, pct, ticker.binanceAcilis, ticker.open24hAt))
                    yigin.append((base + "USDT", pct, ticker.binanceAcilis, ticker.open24hAt))
                    if ticker.binanceAcilis == nil, PriceStore.shared.acilisTazelenmeli(base, simdi: simdi) { acilisEksik = true }
                }
                PriceStore.shared.applyYuzdeler(yigin, simdi: simdi)
                // X350: açılışı tazelenmesi gereken coin kaldı → bir kez daha oku (yeniden okumanın kendisi zincirlemez).
                if acilisEksik, self?.buOkumaYeniden == false { self?.acilisIcinYenidenOku() }
            }
    }

    private func basarisiz(sinirli: Bool) {
        ardisikBasarisiz += 1
        let bekle = IstekGeriCekilme.gecikme(deneme: ardisikBasarisiz, sinirli: sinirli,
                                             rastgele: Double.random(in: 0...1))
        sonrakiIzin = Date().addingTimeInterval(bekle)
    }
}
