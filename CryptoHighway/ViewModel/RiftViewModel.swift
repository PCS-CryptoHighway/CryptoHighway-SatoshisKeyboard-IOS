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

@MainActor
final class RiftViewModel: ObservableObject {

    @Published private(set) var room: RiftRoom?
    @Published private(set) var state: RiftState?
    @Published private(set) var keys: RiftKeys?
    @Published private(set) var yukleniyor = false
    @Published private(set) var hata: String?
    /// Madencilik butonunun yerel soğuması — SUNUCUNUN söylediği süreden.
    @Published private(set) var bekliyor = false

    private var cancellables = Set<AnyCancellable>()
    private var timer: Timer?

    deinit { timer?.invalidate() }

    private func iste<T>(
        _ yapici: @escaping (String) -> AnyPublisher<T, APIError>,
        sessiz: Bool = false,
        _ sonuc: @escaping (T) -> Void
    ) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in yapici(t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.yukleniyor = false
                if case let .failure(e) = c, !sessiz { self?.hata = e.localizedDescription }
            } receiveValue: { [weak self] v in
                self?.hata = nil
                sonuc(v)
            }
            .store(in: &cancellables)
    }

    func durumOku(_ photonRoomId: String) {
        iste({ RiftService.shared.state(photonRoomId: photonRoomId, bearerToken: $0) }) {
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
        iste({ RiftService.shared.createRoom(photonRoomId: oda, actorNumber: 1,
                                             visibility: "PRIVATE", tier: tier, bearerToken: $0) }) {
            [weak self] r in
            self?.room = r
            self?.durumOku(r.photonRoomId)
        }
    }

    func basla() {
        guard let r = room else { return }
        iste({ RiftService.shared.start(photonRoomId: r.photonRoomId, bearerToken: $0) }) {
            [weak self] _ in self?.durumOku(r.photonRoomId)
        }
    }

    func kaz() {
        guard let r = room, !bekliyor else { return }
        // ⚠ YEREL SOĞUMA YALNIZ GÖRSEL: gerçek kapı sunucuda ve ATOMİK
        // (`lastMinedAt` koşullu yazımı). Buradaki sayaç kaldırılsa bile
        // sunucu reddeder — bu yalnız oyuncuya "daha değil" demenin yolu.
        bekliyor = true
        iste({ RiftService.shared.mine(photonRoomId: r.photonRoomId, bearerToken: $0) }) {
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

    func ayril() {
        guard let r = room else { return }
        iste({ RiftService.shared.leave(photonRoomId: r.photonRoomId, bearerToken: $0) }) {
            [weak self] _ in
            self?.room = nil
            self?.state = nil
        }
    }
}
