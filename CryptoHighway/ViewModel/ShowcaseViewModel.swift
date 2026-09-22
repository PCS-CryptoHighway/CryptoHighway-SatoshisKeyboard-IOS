//
//  ShowcaseViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation
import SwiftUI  // 13.2 hex göçü: Color.<token> sabitleri için

final class ShowcaseViewModel: ObservableObject {
    @Published var showcaseItems: [ShowcaseItem] = []
    @Published var selectedItemIds: [String] = []
    @Published var isLoading: Bool = false
    @Published var isSaving: Bool = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()

    func fetchShowcase() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                ShowcaseService.shared.getShowcase(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.showcaseItems = response.items
                self.selectedItemIds = response.items.map { $0.id }
            }
            .store(in: &cancellables)
    }

    /// [52] — TAVAN ARTIK SABİT DEĞİL (2026-08-23).
    ///
    /// 🔴 Burası `< 3` diye HARDCODE'du: oyuncu 1.000 Gold ödeyip slot alsa
    /// bile istemci dördüncüyü SEÇTİRMEZDİ. Sunucu tarafı aynı gün
    /// düzeltilmişti (`showcase.service` tavanı `showcaseSlotsFor`e bağlandı);
    /// ikizi burada duruyordu ve hiçbir hata vermeden "ödedin ama değişmedi"
    /// üretirdi ([[feedback-ikiz-ekran]]).
    ///
    /// Tavan TEK KAYNAKTAN gelir: `CosmeticViewModel.showcaseSlots`
    /// (sunucunun `/users/me/cosmetics` yanıtı). Katalog henüz yüklenmediyse
    /// taban 3 varsayılır — yani regresyon yok.
    func toggleItem(_ itemId: String) {
        if let index = selectedItemIds.firstIndex(of: itemId) {
            selectedItemIds.remove(at: index)
        } else if selectedItemIds.count < CosmeticViewModel.shared.showcaseSlots {
            selectedItemIds.append(itemId)
        }
    }

    func saveShowcase(onSuccess: (() -> Void)? = nil) {
        isSaving = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [weak self] token in
                ShowcaseService.shared.updateShowcase(
                    itemIds: self?.selectedItemIds ?? [],
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSaving = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": "Showcase Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": Color.hataMercanHex]
                    )
                }
            } receiveValue: { [weak self] response in
                self?.showcaseItems = response.items
                self?.selectedItemIds = response.items.map { $0.id }
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                onSuccess?()
            }
            .store(in: &cancellables)
    }
}
