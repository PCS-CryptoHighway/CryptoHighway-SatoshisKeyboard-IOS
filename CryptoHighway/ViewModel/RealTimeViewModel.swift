//
//  RealTimeViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.02.2026.
//

import Combine
import Foundation

/// Real-time data için app-level ViewModel.
/// Bu ViewModel uygulama başlatıldığında dinlemeye başlar ve hiçbir zaman durdurmaz.
/// Sayfa geçişlerinde subscription sorunlarını önler.
@MainActor
final class RealTimeViewModel: ObservableObject {

    // Plan §60 PASS 5 (2026-04-27) — Pro tab AKTİF (showProTab=true).
    // Equity (pcs) subscription + uPNL stream geri açıldı. WS .pcs topic
    // subscribe edilir, decode çalışır, @Published churn aktif. uPNL bar
    // CryptoView'da live veri gösterir.
    private static let isTradingFeaturesEnabled = true

    // MARK: - Published Properties

    @Published var onlineCount: Int = 0
    /// 2026-07-20 degraded-mod görünürlüğü — socket bağlantı durumu
    /// (statePublisher aynası; connect/disconnect frekansı, düşük churn).
    /// TopNavigatorBar sync şeridi OFFLINE • RECONNECTING gösterir.
    @Published var isSocketConnected: Bool = true
    /// X67 — oturum başka cihaza devredildi: şeritler «başka cihazda» der, dokunuş devralır.
    @Published var oturumDevredildi: Bool = false
    @Published var projectedUsd: String = "0"
    @Published var unrealizedPnl: Decimal = 0
    /// X165 (KARAR 153 K3): `unrealizedPnl`'in fiyat anı (sn). `nil` = an bilinmiyor → sayı aynen, yaş satırı yok.
    /// Kaynak YALNIZ `equityUpdate.asOf` (toplamı Server kurar, KARAR 153 K2). `rulesVersion`'a göre SEÇİLMEZ.
    /// KARAR 153 Ek 2 ii (B1): açık pozisyon 0 iken an hiç yoktur (`PnlYas.baslikAni`). X189: başlığı yalnız equity
    /// yazar (REST satır toplamı yolu kalktı) → an ile değer aynı yayından.
    @Published var unrealizedPnlAn: TimeInterval? = nil
    /// X352: Server toplamı GELDİ mi. `unrealizedPnl`in 0'ı hem «kâr 0» hem «toplam henüz gelmedi» demekti: açık pozisyonla
    /// açılışta ilk `equityUpdate`e dek (Server ≤ 2 sn'de bir yayınlar + WS bağlanması) uPnL «$0,00» basılıyordu. Yalnız
    /// toplam gelince / silinince değişir (kare başına yayın yok); okuyan `false` iken «—» basar.
    @Published private(set) var unrealizedPnlBilinen = false
    /// Uygulamanın tek `PositionsViewModel`'inin açık pozisyon sayısı (`baglaAcikPozisyonlar`); bilinmiyorken 0 → yaş yok.
    private var acikPozisyonSayisi = 0
    /// X189 (KARAR 153 K2 + Ek): Server'ın son `equityUpdate`'i — başlığın TEK kaynağı. Başlık yalnız `basligiYaz()`dan
    /// yazılır: değer `projectedP1x`, uPnL `pendingCraftP1x`, an `asOf`. Açık pozisyon > 0 → 0 düşüşünde silinir
    /// (Server yayını keser) → «0» (başlık «-»), uPnL 0, yaşsız.
    private var sonEquity: EquityUpdate?
    private var pozisyonlarBagli = false

    // MARK: - Private Properties

    private var cancellables = Set<AnyCancellable>()
    private var isListening = false

    // MARK: - Public Methods

    /// B1 (KARAR 153 Ek 2 ii): açık pozisyon sayısı. 0 olunca başlığın anı silinir (sıfır pozisyonda yaş yok).
    func baglaAcikPozisyonlar(_ sayi: AnyPublisher<Int, Never>) {
        guard !pozisyonlarBagli else { return }   // `startMainFlow` birden çok koşar; tek abonelik
        pozisyonlarBagli = true
        sayi.removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] n in
                guard let self else { return }
                if PnlYas.equitySilinir(onceki: self.acikPozisyonSayisi, simdi: n) { self.sonEquity = nil }
                self.acikPozisyonSayisi = n
                self.basligiYaz()
            }
            .store(in: &cancellables)
    }

    /// X189 · başlığın TEK yazıcısı (KARAR 153 K2): Server toplamı + açık pozisyon sayısı. İstemci satır toplamaz,
    /// `rulesVersion`'a göre seçmez. Sıfır pozisyona düşüşte `sonEquity` silinir → değer «0», uPnL 0; an yok (B1).
    private func basligiYaz() {
        let n = acikPozisyonSayisi
        let bilinen = sonEquity != nil
        if unrealizedPnlBilinen != bilinen { unrealizedPnlBilinen = bilinen }
        let pnl = sonEquity?.unrealizedPnl ?? 0
        if unrealizedPnl != pnl {
            unrealizedPnl = pnl
            // 🔥 THE HEATER — faz KABA: köprü yalnız SIFIR ÇİZGİSİ geçilince yazar.
            HeaterPhaseBridge.setInProfit(pnl > 0)
        }
        let an = PnlYas.baslikAni(equityAn: PnlYas.an(sonEquity?.asOf), acikPozisyon: n)
        if unrealizedPnlAn != an { unrealizedPnlAn = an }
        let deger = PnlYas.baslikDegeri(projected: sonEquity?.projected)
        if projectedUsd != deger { projectedUsd = deger }
    }

    /// Uygulama başlatıldığında bir kere çağrılır.
    /// Socket bağlantısını kurar ve subscription'ları başlatır.
    func startListening() {
        guard !isListening else { return }
        isListening = true

        // 1. Socket bağlantısını kur
        RealTimeCenter.shared.connect()

        // 2. Presence subscription
        RealTimeCenter.shared.subscribePresence()

        // 3. Online count dinle
        RealTimeCenter.shared.service.onlineCount
            .receive(on: DispatchQueue.main)
            .sink { [weak self] count in
                self?.onlineCount = count
            }
            .store(in: &cancellables)

        // 3b. Bağlantı durumu — degraded modda kullanıcıya dürüst sinyal
        // (sunucu kesintisinde ekranlar sessizce boş kalmasın).
        RealTimeCenter.shared.service.statePublisher
            .map { $0 == .connected }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                self?.isSocketConnected = connected
            }
            .store(in: &cancellables)

        // 3c. X67 — devir durumu (sessionReplaced). Kopukluğun nedeni oyuncuya söylenir.
        RealTimeCenter.shared.service.devredildiPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] devredildi in
                self?.oturumDevredildi = devredildi
            }
            .store(in: &cancellables)

        // 4. Equity + uPNL streams — yalnız trading features açıksa bağlanır.
        // LFA-only launch'ta WS (.pcs) topic subscribe edilmez, decode çalışmaz,
        // @Published churn sıfırlanır.
        guard Self.isTradingFeaturesEnabled else { return }

        RealTimeCenter.shared.subscribeEquity()

        // 2026-05-02 — Throttle 300ms → 100ms. Saliesine PnL hissi için
        // equity tick'ler daha sık geçmeli. PriceTickService 500ms'de fiyat
        // çekiyor, equityUpdate WS de 100ms-1sn arası gelir; 100ms throttle
        // back-pressure korur ama @Published churn'i kabul edilir seviyede
        // tutar (iPhone Air 120fps — 8.33ms main thread bütçesinde rahat).
        RealTimeCenter.shared.service.equityUpdates
            .throttle(for: .milliseconds(100), scheduler: RunLoop.main, latest: true)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                guard let self = self else { return }
                self.sonEquity = update
                self.basligiYaz()
            }
            .store(in: &cancellables)

        // 5. X189 (KARAR 153 K2): REST yenilemesinin istemci satır toplamı (`.uPnlUpdated`) başlığa YAZMAZ —
        //    başlık iki anlam (satır PnL toplamı ↔ Server `projectedP1x`) arasında gidip geliyordu. Tek kaynak Server.
    }
}
