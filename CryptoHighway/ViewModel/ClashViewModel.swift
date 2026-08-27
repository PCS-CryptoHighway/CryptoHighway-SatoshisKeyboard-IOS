//
//  ClashViewModel.swift
//  CryptoHighway
//
//  CLASH — kuyruk · maç · canlı dürtü (M4f, 2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 TEK GERÇEK KAYNAĞI SUNUCU. Bu VM hiçbir sonuç HESAPLAMAZ: güç toplamaz,
// kazanan seçmez, alan etkisi uygulamaz. Yaptığı tek şey sunucunun söylediğini
// göstermek ve oyuncunun NİYETİNİ geri göndermek.
//
// 🔴 VE YOKLAMA YOK. Dürtü kanalı (`clash:changed`) tam bunun için var: bir
// zamanlayıcı kurmak "kaç saniyede bir?" sorusunu doğurur ve o sorunun doğru
// cevabı yoktur — çok sık pil yakar, çok seyrek oyuncuyu bekletir. Dürtü
// gelince okunur, gelmezse okunmaz.
//
// ⚠ TEK İSTİSNA: ekran AÇILIRKEN bir kez okunur (dürtü, uygulama kapalıyken
// gelmiş olabilir) ve kuyruk ekranında 10 sn'lik bir YEDEK vardır — çünkü
// eşleşmeyi tetikleyen şey sunucuda `GET /clashes/queue`in KENDİSİ; hiç
// sormazsak iki oyuncu da sonsuza dek bekler. Yedek bir tercih değil, o
// tasarımın gereği ve gerekçesi burada yazılı.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

@MainActor
final class ClashViewModel: ObservableObject {

    // Kuyruk
    @Published private(set) var queue: ClashQueueState?
    @Published private(set) var kuyruktaBekleyen = 0

    // Maç
    @Published private(set) var view: ClashView?
    @Published private(set) var cards: [String: ClashCard] = [:]
    @Published private(set) var ladder: [ClashLadderRow] = []
    @Published private(set) var aktifMaclar: [ClashView] = []

    // Durum
    @Published private(set) var yukleniyor = false
    @Published private(set) var hata: String?
    /// Yeni bir eşleşme bulundu — lobi ekranı bunu görüp maça geçer.
    @Published private(set) var eslesenMacId: String?

    /// Seçilen hamleler: kart → alan. Teslim edilene kadar SADECE yerel.
    @Published var secilenler: [String: Int] = [:]

    private var cancellables = Set<AnyCancellable>()
    private var yedekTimer: Timer?
    private var izlenenMacId: String?

    init() {
        // 🔴 DÜRTÜYE ABONE — ve `reason`a göre DALLANMIYORUZ, hepsinde aynı
        // şey yapılıyor: yeniden oku. Sebebe göre kısayol yazmak, sunucunun
        // gerçeğini istemcide TAHMİN etmek olurdu ve bir gün ayrışırdı.
        RealTimeCenter.shared.clashChanges
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in self?.durtuGeldi(c) }
            .store(in: &cancellables)
    }

    deinit { yedekTimer?.invalidate() }

    private func durtuGeldi(_ c: ClashChange) {
        if c.reason == "matched" {
            eslesenMacId = c.clashId
            kuyrukDurdur()
            queue = ClashQueueState(inQueue: false, waitedSeconds: nil, points: nil, windowPoints: nil)
            return
        }
        // İzlemediğimiz bir maçın dürtüsü ekranı DEĞİŞTİRMEZ — ama aktif maç
        // listesini bayatlatır, o yüzden liste tazelenir.
        if let id = izlenenMacId, id == c.clashId { fetchView(id: id) }
        fetchAktifMaclar()
    }

    // MARK: - Katalog

    /// ⚠ BİR KEZ — katalog maç içinde değişmez. Her tur çekmek, değişmeyen
    /// bir şeyi soran bir istektir.
    func katalogYukle() {
        guard cards.isEmpty else { return }
        iste({ ClashService.shared.cards(bearerToken: $0) }, sessizHata: true) { [weak self] liste in
            self?.cards = Dictionary(uniqueKeysWithValues: liste.map { ($0.key, $0) })
        }
    }

    func kart(_ key: String) -> ClashCard? { cards[key] }

    // MARK: - Kuyruk

    func kuyrukDurumu() {
        iste({ ClashService.shared.queueState(bearerToken: $0) }) { [weak self] q in
            self?.queue = q
        }
    }

    func kuyrugaGir() {
        yukleniyor = true
        iste({ ClashService.shared.joinQueue(bearerToken: $0) }) { [weak self] _ in
            self?.kuyrukDurumu()
            self?.kuyrukBasla()
        }
    }

    func kuyruktanCik() {
        kuyrukDurdur()
        iste({ ClashService.shared.leaveQueue(bearerToken: $0) }, sessizHata: true) { [weak self] _ in
            self?.queue = ClashQueueState(
                inQueue: false, waitedSeconds: nil, points: nil, windowPoints: nil)
        }
    }

    /// ⚠ YEDEK, YOKLAMA DEĞİL — gerekçe dosya başlığında.
    private func kuyrukBasla() {
        yedekTimer?.invalidate()
        let t = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.queue?.inQueue == true else { return }
                self.kuyruktaBekleyen += 10
                self.kuyrukDurumu()
            }
        }
        yedekTimer = t
        RunLoop.main.add(t, forMode: .common)
    }

    private func kuyrukDurdur() {
        yedekTimer?.invalidate()
        yedekTimer = nil
        kuyruktaBekleyen = 0
    }

    func eslesmeTuketildi() { eslesenMacId = nil }

    // MARK: - Maç

    func izle(id: String) {
        izlenenMacId = id
        fetchView(id: id)
    }

    func fetchView(id: String) {
        iste({ ClashService.shared.view(id: id, bearerToken: $0) }) { [weak self] v in
            guard let self else { return }
                    // ⚠ TUR DEĞİŞTİYSE SEÇİM SIFIRLANIR: eski turun seçimi yeni
                    // turda gönderilirse sunucu haklı olarak reddeder ve oyuncu
                    // sebebini anlamaz.
            if self.view?.turn != v.turn { self.secilenler = [:] }
            self.view = v
        }
    }

    func fetchAktifMaclar() {
        iste({ ClashService.shared.list(bearerToken: $0) }, sessizHata: true) { [weak self] liste in
            self?.aktifMaclar = liste
        }
    }

    func fetchLadder() {
        iste({ ClashService.shared.ladder(bearerToken: $0) }, sessizHata: true) { [weak self] r in
            self?.ladder = r
        }
    }

    /// Bir kartı bir alana koy / kaldır. **Hiçbir kural denetlenmez burada** —
    /// enerji, kapasite ve alan kilidi SUNUCUNUN kuralları. İstemci onları
    /// tekrar yazsaydı iki kopya bir gün ayrışırdı; hata gelirse gösterilir.
    func secTogglela(cardKey: String, slot: Int) {
        if secilenler[cardKey] == slot { secilenler.removeValue(forKey: cardKey) }
        else { secilenler[cardKey] = slot }
    }

    func teslimEt() {
        guard let v = view else { return }
        let moves = secilenler.map { ClashMove(cardKey: $0.key, slot: $0.value) }
        yukleniyor = true
        iste({ ClashService.shared.submitTurn(id: v.id, moves: moves, bearerToken: $0) }) { [weak self] _ in
            self?.secilenler = [:]
            self?.fetchView(id: v.id)
        }
    }

    func yukselt() {
        guard let v = view else { return }
        iste({ ClashService.shared.raise(id: v.id, bearerToken: $0) }) { [weak self] _ in
            self?.fetchView(id: v.id)
        }
    }

    func cekil() {
        guard let v = view else { return }
        iste({ ClashService.shared.retreat(id: v.id, bearerToken: $0) }) { [weak self] _ in
            self?.fetchView(id: v.id)
        }
    }

    /// Token + istek — tek zincir.
    ///
    /// ⚠ `getTokenAsync()` bir `Future<String, Error>` döndürüyor (callback
    /// DEĞİL); ilk yazımımda callback sandım ve derlenmedi. İdiom
    /// `DmInboxViewModel.fetch` ile birebir aynı tutuldu — ikinci bir kalıp,
    /// bir gün ayrışacak ikinci bir hata yolu demektir.
    private func iste<T>(
        _ yapici: @escaping (String) -> AnyPublisher<T, APIError>,
        sessizHata: Bool = false,
        _ sonuc: @escaping (T) -> Void
    ) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in yapici(t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.yukleniyor = false
                if case let .failure(e) = c, !sessizHata {
                    self?.hata = e.localizedDescription
                }
            } receiveValue: { [weak self] v in
                self?.hata = nil
                sonuc(v)
            }
            .store(in: &cancellables)
    }
}
