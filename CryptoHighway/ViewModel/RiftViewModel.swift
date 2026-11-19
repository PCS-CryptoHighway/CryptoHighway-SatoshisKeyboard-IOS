//
//  RiftViewModel.swift
//  CryptoHighway
//
//  MINERIFT — oda · derinlik · madencilik (M5f, 2026-08-28)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 BU VM HİÇBİR RIFT KURALI UYGULAMAZ. Derinlik hesaplamaz, direnç bilmez,
// bekleme süresini kendi sabitinden okumaz — hepsi `RiftState`ten gelir.
// Yaptığı tek şey sunucunun söylediğini göstermek ve NİYETİ geri yollamak.
//
// ⚠ BEKLEME SÜRESİ DE SUNUCUDAN: yerel bir sabit tutsaydım sunucu `1000`,
// ekran `800` derdi ve oyuncu reddedilen bir isteği "bug" sanırdı. Yerel
// sayaç yalnız BUTONU söndürmek için; gerçek kapı sunucuda ve o kapı atomik.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

/// Rift hatası KENDİ KAYNAĞIYLA yaşar (H18, `ClashHataDefteri` emsali — D10).
/// `iste` her başarıda (sessiz okumalar dahil) hatayı siliyordu: reddedilen
/// KAZ'ı bir önceki KAZ'ın tetiklediği `durumOku` ya da sessiz
/// `anahtarlariOku` siliyor, oyuncu reddi hiç görmüyordu. Hata yalnız onu
/// doğuran kaynağın sonraki başarısıyla kalkar; sessiz istek hata
/// göstermediği için kaldıramaz da.
struct RiftHataDefteri: Equatable {
    /// `.durum` durum okuma, `.ayril` ayrılma — ikisi tuşsuz, dipte çizilir.
    enum Kaynak: Equatable { case giris, basla, kaz, durum, ayril }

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
final class RiftViewModel: ObservableObject {

    @Published private(set) var room: RiftRoom?
    @Published private(set) var state: RiftState?
    @Published private(set) var keys: RiftKeys?
    @Published private(set) var yukleniyor = false
    @Published private(set) var hata: String?
    private var hataDefteri = RiftHataDefteri() {
        didSet { hata = hataDefteri.metin }
    }
    /// Hatayı DOĞURAN tuş — hata yalnız o tuşun yanında çizilir (HATA YERİNDE,
    /// Kasa `durumSatiri` emsali); `.durum` · `.ayril` dipte kalır. Defterin
    /// her yazımı `hata`yı yayınlar, bu okuma görünümle aynı anda tazelenir.
    typealias HataKaynagi = RiftHataDefteri.Kaynak
    var hataKaynagi: HataKaynagi? { hataDefteri.kaynak }
    /// Madencilik butonunun yerel soğuması — SUNUCUNUN söylediği süreden.
    @Published private(set) var bekliyor = false

    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?

    deinit { timer?.invalidate() }

    private func iste<T>(
        _ yapici: @escaping (String) -> AnyPublisher<T, APIError>,
        sessiz: Bool = false,
        kaynak: HataKaynagi? = nil,
        _ sonuc: @escaping (T) -> Void
    ) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in yapici(t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.yukleniyor = false
                if case let .failure(e) = c {
                    // 🔴 SESSİZ YUTMAK BİR YALANDIR. `devamEt` sessiz koşuyordu
                    // ve bir decode hatası "odan yok" diye okundu — oyuncu
                    // varolan riftini kaybetmiş sandı ([[feedback_vakum_basari]]).
                    // Ekranda susabilir; LOGDA ASLA.
                    #if DEBUG
                    print("🔶 RIFT isteği düştü: \(e)")
                    #endif
                    if !sessiz, let kaynak {
                        self?.hataDefteri.dustu(kaynak, e.localizedDescription)
                    }
                }
            } receiveValue: { [weak self] v in
                // Yalnız KENDİ kaynağının hatasını kaldırır; sessiz başarı
                // hiçbir hatayı silmez (H18 · D12).
                if !sessiz, let kaynak { self?.hataDefteri.basardi(kaynak) }
                sonuc(v)
            }
            .store(in: &cancellables)
    }

    /// Açılışta çağrılır — **çıkmazı kapatan tek çağrı.**
    ///
    /// Aktif oda varsa ekran doğrudan koşuya döner; yoksa giriş kartı çizilir.
    /// Bu olmadan oyuncu "RIFT AÇ"a basıp 409 yiyordu ve ne olduğunu
    /// anlamıyordu (ölçüldü 2026-08-28, bayrak açıldıktan sonra).
    /// - Parameter sonrasindaHata: kurtarma da oda bulamazsa gösterilecek
    ///   cümle. `nil` ise sessiz kalır (normal açılış yolu).
    func devamEt(sonrasindaHata: String? = nil) {
        iste({ RiftService.shared.myRoom(bearerToken: $0) }, sessiz: true) { [weak self] r in
            guard let self else { return }
            self.room = r
            if let r {
                self.durumOku(r.photonRoomId)
            } else if let m = sonrasindaHata {
                // Kurtarma da bulamadıysa oyuncu bir şey duymalı — ama SUNUCU
                // CÜMLESİNİ DEĞİL, kendi dilinde bir cümle.
                self.hataDefteri.dustu(.giris, m)
            }
        }
    }

    func durumOku(_ photonRoomId: String) {
        iste({ RiftService.shared.state(photonRoomId: photonRoomId, bearerToken: $0) }, kaynak: .durum) {
            [weak self] s in self?.state = s
        }
    }

    func odaOku(_ photonRoomId: String) {
        iste({ RiftService.shared.room(photonRoomId: photonRoomId, bearerToken: $0) }, sessiz: true) {
            [weak self] r in self?.room = r
        }
    }

    func anahtarlariOku() {
        iste({ RiftService.shared.keys(bearerToken: $0) }, sessiz: true) { [weak self] k in
            self?.keys = k
        }
    }

    /// Yeni oda — `photonRoomId` istemcide üretilir ama bir SIR DEĞİL:
    /// gizlilik kapısı sunucuda (`PRIVATE` + davet). Bu yalnız bir addır.
    func odaKur(tier: String?) {
        yukleniyor = true
        let oda = "rift-\(UUID().uuidString.prefix(12))"
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                RiftService.shared
                    .createRoom(photonRoomId: oda, actorNumber: 1, visibility: "PRIVATE",
                                tier: tier, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                guard let self else { return }
                self.yukleniyor = false
                guard case .failure = c else { return }
                // 🔴 409 BİR ÇIKMAZ OLAMAZ — VE BUNU KARE ÖĞRETTİ.
                //
                // Ekranda ham İngilizce sunucu cümlesi belirdi:
                // *"Host already has an active room."* İki kusur tek satırda:
                // (1) Türk oyuncuya İngilizce, (2) ne yapacağını söylemiyor.
                //
                // Kural DOĞRU (bir oyuncunun tek aktif odası olur); eksik olan
                // ÇIKIŞTI. Artık hata gösterilmeden ÖNCE kurtarma denenir:
                // oda gerçekten varsa ekran ona döner ve oyuncu hiçbir hata
                // görmez. Yarış (soğuk açılışta token henüz hazır değilken)
                // burada kapanır.
                self.hataDefteri.basardi(.giris)
                self.devamEt(sonrasindaHata: AppLocale.t("rift.enter.failed"))
            } receiveValue: { [weak self] r in
                self?.hataDefteri.basardi(.giris)
                self?.room = r
                self?.durumOku(r.photonRoomId)
            }
            .store(in: &cancellables)
    }

    func basla() {
        guard let r = room else { return }
        iste({ RiftService.shared.start(photonRoomId: r.photonRoomId, bearerToken: $0) }, kaynak: .basla) {
            [weak self] _ in self?.durumOku(r.photonRoomId)
        }
    }

    func kaz() {
        guard let r = room, !bekliyor else { return }
        // ⚠ YEREL SOĞUMA YALNIZ GÖRSEL: gerçek kapı sunucuda ve ATOMİK
        // (`lastMinedAt` koşullu yazımı). Buradaki sayaç kaldırılsa bile
        // sunucu reddeder — bu yalnız oyuncuya "daha değil" demenin yolu.
        bekliyor = true
        iste({ RiftService.shared.mine(photonRoomId: r.photonRoomId, bearerToken: $0) }, kaynak: .kaz) {
            [weak self] _ in
            self?.durumOku(r.photonRoomId)
            self?.anahtarlariOku()
        }
        let sn = Double(state?.mineCooldownMs ?? 1000) / 1000.0
        let t = Timer.scheduledTimer(withTimeInterval: sn, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.bekliyor = false }
        }
        timer?.invalidate()
        timer = t
        RunLoop.main.add(t, forMode: .common)
    }

#if DEBUG
    /// 🔬 KARE NÖBETİ — `-uiProbe riftnow` (DEBUG, Release'e derlenmez).
    ///
    /// Koşunun İÇİ (derinlik ilerlemesi · KAZ butonu · anahtar) yalnız gerçek
    /// bir rift açılınca doğar; simülatörde kare bu yüzden imkânsızdı ve
    /// yüzeyin ölçülen tek hâli GİRİŞ ekranıydı. Deponun kayıtlı çözümü
    /// budur (`-uiProbe dropnow`/`forgenow` emsali): nöbet ÜRETİM YOLUNU
    /// koşar — aynı servis, aynı VM, aynı kurallar.
    ///
    /// ⚠ Yeni bir kural ya da kestirme YOK: oda sunucuda açılır, bekleme
    /// süresi sunucunun söylediği süredir, reddedilen madencilik reddedilir.
    func kareIcinKosuKur() {
        devamEt()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self else { return }
            if self.room == nil { self.odaKur(tier: nil) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.basla()
                for i in 0..<3 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4 * Double(i + 1)) {
                        self.kazZorla()
                    }
                }
            }
        }
    }

    /// Yerel soğumayı atlar — SUNUCU kapısı aynen geçerli (o atlanamaz).
    private func kazZorla() {
        guard let r = room else { return }
        iste({ RiftService.shared.mine(photonRoomId: r.photonRoomId, bearerToken: $0) }, sessiz: true) {
            [weak self] _ in
            self?.durumOku(r.photonRoomId)
            self?.anahtarlariOku()
        }
    }
#endif

    func ayril() {
        guard let r = room else { return }
        iste({ RiftService.shared.leave(photonRoomId: r.photonRoomId, bearerToken: $0) }, kaynak: .ayril) {
            [weak self] _ in
            self?.room = nil
            self?.state = nil
        }
    }
}
