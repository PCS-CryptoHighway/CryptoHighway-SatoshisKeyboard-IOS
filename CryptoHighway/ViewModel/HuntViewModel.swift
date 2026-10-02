//
//  HuntViewModel.swift
//  CryptoHighway
//
//  AV DEFTERİ (THE HUNT) — durum tutucusu (2026-09-12).
//
//  ═══ HÜKÜM SUNUCUNUN ══════════════════════════════════════════════════════
//  "Kaç slot açık", "hak var mı", "harcandı mı", "bildirim bedelsiz mi" —
//  dördü de SUNUCUNUN cevabıdır. Bu sınıf hiçbirini yeniden hesaplamaz;
//  istemci hesaplarsa iki gerçek doğar ve ayrıştıkları gün hangisinin yalan
//  söylediği görünmez.
//
//  ═══ RET SEBEBİ SÖYLENİR ══════════════════════════════════════════════════
//  Sunucu bildirimi reddederse sebebi ADIYLA gelir ("Close a chain today
//  first." · "Today's right is spent."). Sessizce yutulmaz: sessiz bir
//  "olmadı" bir kural değildir.
//
//  ═══ İYİMSER YAZIM YOK ════════════════════════════════════════════════════
//  Bildirim/bırakma sonrası durum SUNUCUDAN yeniden okunur. Yerelde
//  işaretlemek, sunucu reddetse bile ekranda "işaretlendi" gösterirdi.
//
import Combine
import Foundation

@MainActor
final class HuntViewModel: ObservableObject {
    static let shared = HuntViewModel()
    private init() {}

    @Published private(set) var durum: HuntDurumu?
    @Published private(set) var yukleniyor = false
    /// Şu an yazılmakta olan slot — çift dokunuşu kapatır.
    @Published private(set) var yazilan: Int?
    @Published var hataMesaji: String?
    /// Hata bir BIRAKMA'dan geldiyse o slotun sırası — hata o slotun UNMARK
    /// tuşunun yanında çizilir, defterin başında değil (hata yerinde, K1 rolü;
    /// `SeferViewModel.hataSeferi` emsali).
    @Published private(set) var hataSlotu: Int?

    private var cancellables = Set<AnyCancellable>()
    private var sonOkuma: Date?

    /// 60 sn penceresi — kardeş defterlerle aynı kapı; fırtına üretmez.
    func okuIfStale() {
        if let s = sonOkuma, Date().timeIntervalSince(s) < 60 { return }
        oku()
    }

    func oku() {
        sonOkuma = Date()
        yukleniyor = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                HuntService.shared.getDurum(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yukleniyor = false
                if case .failure(let error) = completion {
                    // SESSİZ DÜŞÜŞ YOK: okuma düşerse "hiç hedef yok" DENMEZ.
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataSlotu = nil
                }
            } receiveValue: { [weak self] d in
                self?.durum = d
                self?.hataMesaji = nil
                self?.hataSlotu = nil
            }
            .store(in: &cancellables)
    }

    /// Hedef bildir. Hükmü (bedelsiz mi, hak mı harcandı) SUNUCU söyler.
    func bildir(slot: Int, hedefTuru: String, hedefKodu: String,
                categoryId: String?, ilkMesafe: String) {
        guard yazilan == nil else { return }
        yazilan = slot
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                HuntService.shared.bildir(
                    slot: slot, hedefTuru: hedefTuru, hedefKodu: hedefKodu,
                    categoryId: categoryId, ilkMesafe: ilkMesafe, bearerToken: token,
                ).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yazilan = nil
                if case .failure(let error) = completion {
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataSlotu = nil
                }
            } receiveValue: { [weak self] _ in
                // Durumu SUNUCUDAN tazele — yerel iyimser yazım yok.
                self?.sonOkuma = nil
                self?.oku()
            }
            .store(in: &cancellables)
    }

    /// Hedefi bırak. HAK İSTEMEZ — ama harcanmış hakkı da geri getirmez.
    func birak(slot: Int) {
        guard yazilan == nil else { return }
        yazilan = slot
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                HuntService.shared.birak(slot: slot, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yazilan = nil
                if case .failure(let error) = completion {
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataSlotu = slot
                }
            } receiveValue: { [weak self] _ in
                self?.sonOkuma = nil
                self?.oku()
            }
            .store(in: &cancellables)
    }
}
