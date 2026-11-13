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

/// Kuyruk yedeği SUNUCUNUN `inQueue`suna bağlıdır (A-20 ölçümü, 2026-10-01).
/// Yedek yalnız "kuyruğa gir"de kuruluyordu: ekran kuyruktayken kapanıp
/// yeniden açılınca `inQueue == true` okunuyor ama yedek KURULMUYOR, eşleşmeyi
/// tetikleyen `GET /clashes/queue` bir daha sorulmuyordu.
enum ClashKuyrukYedegi {
    enum Karar: Equatable { case kur, durdur, dokunma }

    static func karar(inQueue: Bool, kurulu: Bool) -> Karar {
        switch (inQueue, kurulu) {
        case (true, false): return .kur
        case (false, true): return .durdur
        default: return .dokunma
        }
    }
}

/// Lobi hatası KENDİ KAYNAĞIYLA yaşar (A-20 ölçümü, 2026-10-01). Her başarılı
/// okuma (sessiz olanlar dahil) hatayı siliyordu: kuyruğa girme düşüp
/// sıralama sonra dönerse oyuncu hatayı hiç görmüyordu. Hata yalnız onu
/// doğuran kaynağın sonraki başarısıyla kalkar.
struct ClashHataDefteri: Equatable {
    enum Kaynak: Equatable { case katalog, kuyruk, liste, merdiven, mac }

    private(set) var metin: String?
    private(set) var kaynak: Kaynak?

    mutating func dustu(_ k: Kaynak, _ m: String) {
        metin = m
        kaynak = k
    }

    mutating func basardi(_ k: Kaynak) {
        guard kaynak == k else { return }
        metin = nil
        kaynak = nil
    }
}

@MainActor
final class ClashViewModel: ObservableObject {

    // Kuyruk
    @Published private(set) var queue: ClashQueueState?
    @Published private(set) var kuyruktaBekleyen = 0

    // Maç
    @Published private(set) var view: ClashView?
    @Published private(set) var cards: [String: ClashCard] = [:]
    @Published private(set) var ladder: [ClashLadderRow] = []
    @Published private(set) var aktifMaclar: [ClashOzet] = []
    /// Listedeki her maçın görünümü — "SIRA SENDE" buradan okunur.
    @Published private(set) var macGorunumleri: [String: ClashView] = [:]

    // Durum
    @Published private(set) var yukleniyor = false
    @Published private(set) var hata: String?
    private var hataDefteri = ClashHataDefteri() {
        didSet { hata = hataDefteri.metin }
    }
    /// Hatanın kaynağı — `.kuyruk` hatası JOIN/LEAVE tuşunun yanında çizilir
    /// (HATA YERİNDE, Kasa `durumSatiri` emsali); ötekiler lobinin dibinde.
    /// Defterin her yazımı `hata`yı yayınlar (@Published her atamada yayar),
    /// dolayısıyla bu okuma görünümle aynı anda tazelenir.
    var hataKaynagi: ClashHataDefteri.Kaynak? { hataDefteri.kaynak }
    /// Yeni bir eşleşme bulundu — lobi ekranı bunu görüp maça geçer.
    @Published private(set) var eslesenMacId: String?

    /// Seçilen hamleler: kart → alan. Teslim edilene kadar SADECE yerel.
    @Published var secilenler: [String: Int] = [:]

    private var cancellables = Set<AnyCancellable>()
    private var yedekTimer: Timer?
    private var izlenenMacId: String?
    /// X162: «kuyruk» · «mac» · «liste» · «gorunum:<id>» · «merdiven» yalnız EN SON
    /// çıkan okumanın yanıtıyla yazılır. Dürtü, teslim, yükselt, çekil `fetchView`i
    /// üst üste çıkarır — eski görünüm turu geri sarıp seçimi siliyordu. WS
    /// `matched` dürtüsü uçuştaki kuyruk okumasını geçersiz kılar: eşleşmeden ÖNCE
    /// çıkmış `inQueue:true` yanıtı kuyruğu ve yedek zamanlayıcıyı geri kurmaz.
    private var sira = SKYanitSirasi()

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
            sira.basla("kuyruk")   // X162: canlı «eşleşti», uçuştaki kuyruk okumasından yenidir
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
        iste(.katalog, { ClashService.shared.cards(bearerToken: $0) }, sessizHata: true) { [weak self] liste in
            self?.cards = Dictionary(uniqueKeysWithValues: liste.map { ($0.key, $0) })
        }
    }

    func kart(_ key: String) -> ClashCard? { cards[key] }

    // MARK: - Kuyruk

    func kuyrukDurumu() {
        let n = sira.basla("kuyruk")
        iste(.kuyruk, { ClashService.shared.queueState(bearerToken: $0) }) { [weak self] q in
            guard self?.sira.yazar("kuyruk", n) == true else { return }
            self?.queue = q
            self?.yedegiEsitle(inQueue: q.inQueue)
        }
    }

    func kuyrugaGir() {
        yukleniyor = true
        iste(.kuyruk, { ClashService.shared.joinQueue(bearerToken: $0) }) { [weak self] _ in
            self?.kuyrukDurumu()
            self?.kuyrukBasla()
        }
    }

    func kuyruktanCik() {
        kuyrukDurdur()
        sira.basla("kuyruk")   // X162: uçuştaki kuyruk okuması çıkılan sırayı geri getirmez
        iste(.kuyruk, { ClashService.shared.leaveQueue(bearerToken: $0) }, sessizHata: true) { [weak self] _ in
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

    private func yedegiEsitle(inQueue: Bool) {
        switch ClashKuyrukYedegi.karar(inQueue: inQueue, kurulu: yedekTimer != nil) {
        case .kur: kuyrukBasla()
        case .durdur: kuyrukDurdur()
        case .dokunma: break
        }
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
        let n = sira.basla("mac")
        iste(.mac, { ClashService.shared.view(id: id, bearerToken: $0) }) { [weak self] v in
            guard let self, self.sira.yazar("mac", n) else { return }
                    // ⚠ TUR DEĞİŞTİYSE SEÇİM SIFIRLANIR: eski turun seçimi yeni
                    // turda gönderilirse sunucu haklı olarak reddeder ve oyuncu
                    // sebebini anlamaz.
            if self.view?.turn != v.turn { self.secilenler = [:] }
            self.view = v
        }
    }

    func fetchAktifMaclar() {
        let n = sira.basla("liste")
        iste(.liste, { ClashService.shared.list(bearerToken: $0) }, sessizHata: true) { [weak self] liste in
            guard let self, self.sira.yazar("liste", n) else { return }
            self.aktifMaclar = liste
            let idler = Set(liste.map(\.id))
            self.macGorunumleri = self.macGorunumleri.filter { idler.contains($0.key) }
            // "SIRA SENDE" listede yok → maç başına görünüm (sessiz: okunamazsa
            // rozet çizilmez, iddia da edilmez).
            for m in liste {
                let ng = self.sira.basla("gorunum:" + m.id)
                self.iste(.liste, { ClashService.shared.view(id: m.id, bearerToken: $0) }, sessizHata: true) { [weak self] v in
                    guard let self, self.sira.yazar("gorunum:" + m.id, ng) else { return }
                    self.macGorunumleri[m.id] = v
                }
            }
        }
    }

    func fetchLadder() {
        let n = sira.basla("merdiven")
        iste(.merdiven, { ClashService.shared.ladder(bearerToken: $0) }, sessizHata: true) { [weak self] r in
            guard let self, self.sira.yazar("merdiven", n) else { return }
            self.ladder = r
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
        iste(.mac, { ClashService.shared.submitTurn(id: v.id, moves: moves, bearerToken: $0) }) { [weak self] _ in
            self?.secilenler = [:]
            self?.fetchView(id: v.id)
        }
    }

    func yukselt() {
        guard let v = view else { return }
        iste(.mac, { ClashService.shared.raise(id: v.id, bearerToken: $0) }) { [weak self] _ in
            self?.fetchView(id: v.id)
        }
    }

    func cekil() {
        guard let v = view else { return }
        iste(.mac, { ClashService.shared.retreat(id: v.id, bearerToken: $0) }) { [weak self] _ in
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
        _ kaynak: ClashHataDefteri.Kaynak,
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
                    self?.hataDefteri.dustu(kaynak, e.localizedDescription)
                }
            } receiveValue: { [weak self] v in
                self?.hataDefteri.basardi(kaynak)
                sonuc(v)
            }
            .store(in: &cancellables)
    }
}
