//
//  ProvingViewModel.swift
//  CryptoHighway
//
//  SINANMA DEFTERİ (THE PROVING) — durum tutucusu (2026-09-12).
//
//  ═══ HESAP SUNUCUNUN ══════════════════════════════════════════════════════
//  "Gösterilen kaçtı", "senin kaçın tuttu", "bant kaç puan", "yüzde basılır
//  mı" — dördü de SUNUCUNUN cevabıdır. Bu sınıf hiçbirini yeniden hesaplamaz.
//  Aynı sayı iki yerde hesaplanırsa bir gün ayrışır ve o gün hangisinin yalan
//  söylediği GÖRÜNMEZ — üstelik bu defterin tek işi, gösterilen sayıyı
//  DEĞİŞTİRMEDEN geri okumaktır.
//
//  ═══ SESSİZ DÜŞÜŞ YOK ═════════════════════════════════════════════════════
//  Okuma düşerse "defter boş" DENMEZ. "Hiç deneme yok" ile "okuyamadım" aynı
//  şekle sahip olamaz; ikisi aynı görünürse oyuncu kendi geçmişinin
//  silindiğini sanır.
//
import Combine
import Foundation

@MainActor
final class ProvingViewModel: ObservableObject {
    static let shared = ProvingViewModel()
    private init() {}

    @Published private(set) var okuma: ProvingOkumasi?
    @Published private(set) var yukleniyor = false
    @Published var hataMesaji: String?

    private var cancellables = Set<AnyCancellable>()
    private var sonOkuma: Date?

    /// 60 sn penceresi — kardeş defterlerle (AV DEFTERİ · SEFER) aynı kapı.
    func okuIfStale() {
        if let s = sonOkuma, Date().timeIntervalSince(s) < 60 { return }
        oku()
    }

    func oku() {
        sonOkuma = Date()
        yukleniyor = true
        hataMesaji = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                ProvingService.shared.getDefter(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yukleniyor = false
                if case .failure(let error) = completion {
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] okuma in
                self?.okuma = okuma
            }
            .store(in: &cancellables)
    }
}
