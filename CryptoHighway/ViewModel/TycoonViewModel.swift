//
//  TycoonViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class TycoonViewModel: ObservableObject {
    @Published var harvestResult: TycoonHarvestResult? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showResult: Bool = false
    /// Önizleme (iOS Blok 348 · KARAR 112 D-2): soğuk açılışta Server'dan
    /// okunur; okunamazsa `.cevrimdisi` (sayı yok).
    @Published var onizleme: LaserOnizlemeDurumu = .yukleniyor
    /// `claimed:true` dönen her hasatta bir artar — ekran cüzdanı tazeler
    /// (aynı `true` iki kez gelse de değişim görünür).
    @Published private(set) var toplananHasat: Int = 0

    private var cancellables = Set<AnyCancellable>()
    private var onizlemeIstegi: AnyCancellable?

    /// `GET /v3/tycoon/overload/preview` — hiçbir yazma yapmaz. Hata ya da
    /// sözleşmeye uymayan gövde `.cevrimdisi`: sıfırla doldurulmuş bir sayı
    /// uydurulmaz (RN `useTycoonOnizleme` · `tur: 'hata'` ile aynı kural).
    /// Tazelemede eski okuma ekranda kalır; sonuç gelince yerine geçer.
    func onizlemeOku() {
        onizlemeIstegi = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TycoonService.shared.previewPassiveHarvest(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                if case .failure = completion {
                    self.onizleme = .cevrimdisi
                }
            } receiveValue: { [weak self] yanit in
                self?.onizleme = .okundu(yanit.data)
            }
    }

    func claimPassiveHarvest() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TycoonService.shared.claimPassiveHarvest(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    if appError.code == .accountLinkRequired {
                        // KARAR 54 (a) · 53/36: toplama Apple/Google bağlamasına
                        // bakar; birikim korunur. Çıkmaz hata cümlesi değil,
                        // bağlama yolu (MainTabView `.presentAccountLink`).
                        NotificationCenter.default.post(name: .presentAccountLink, object: "lfa_laser")
                    } else {
                        self.errorMessage = appError.localizedDescription
                    }
                }
                // Her sonuçta önizleme tazelenir: pencere Server'da ilerlediyse
                // birikim yeni baştan, 403'te `canClaim:false` ödül duvarı.
                self.onizlemeOku()
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.harvestResult = response.result
                if response.result.claimed {
                    self.showResult = true
                    self.toplananHasat += 1
                    // Passive P1X claim — soft success chime + light haptic
                    // for steady-yield satisfaction (vs rare for forge).
                    SFXManager.shared.play(.success, haptic: .successPop)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                }
            }
            .store(in: &cancellables)
    }
}
