//
//  GiftViewModel.swift
//  CryptoHighway
//
//  HEDİYE — M3 (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ HİÇBİR EKONOMİ KURALI BURADA TEKRARLANMAZ.
//
// Sunucu dört şeyi denetliyor: yalnız arkadaşa · engelli ilişkide yok · para
// hediye edilemez · gerçek parayla alınmış kopya taşınamaz (GEREK-1353).
// İstemci bunların HİÇBİRİNİ yeniden yazmaz — iki yerde iki kural bir gün
// ayrışır ve o gün istemci yanlış olanı gösterir.
//
// İstemcinin yaptığı tek şey: kökeni GÖRÜNÜR kılmak (`UserItem.giftable`),
// yani oyuncunun kuralı ÇARPMADAN ÖNCE okuması. Karar yine sunucunun.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

final class GiftViewModel: ObservableObject {
    /// Hediye edilebilir envanter — sunucudan gelen listeden TÜRETİLİR.
    @Published var items: [UserItem] = []
    @Published var isLoading = false
    @Published var loadError: String?

    @Published var isSending = false
    @Published var sendError: String?
    @Published var sentItemId: String?

    private var cancellables = Set<AnyCancellable>()

    /// Envanteri yükle ve hediye edilemeyenleri AYIKLA.
    ///
    /// ⚠ Ayıklama GİZLEMEK için değil, YANLIŞ VAAT ETMEMEK için: listede
    /// duran ama gönderilemeyen bir kalem, oyuncuya yapabileceği bir şey
    /// varmış gibi görünür. Sayı ayrıca söylenir (aşağıdaki `gizlenen`),
    /// çünkü sessizce eksilen bir liste de bir yalandır.
    @Published var gizlenen: Int = 0

    func load(userItems: [UserItem]) {
        let hediyeEdilebilir = userItems.filter { $0.giftable && $0.availableQuantity > 0 }
        gizlenen = userItems.filter { !$0.giftable }.count
        items = hediyeEdilebilir
    }

    func send(toUserId: String, item: UserItem, quantity: Int = 1, onSuccess: (() -> Void)? = nil) {
        isSending = true
        sendError = nil
        sentItemId = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                GiftService.shared.sendGift(
                    toUserId: toUserId,
                    userItemId: item.id,
                    quantity: quantity,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSending = false
                if case .failure(let err) = completion {
                    // ⚠ Sunucunun AYRI hata kodları var (GIFT_NOT_FRIEND ·
                    // GIFT_BLOCKED · GIFT_CURRENCY · PURCHASED_ITEM_NOT_
                    // TRANSFERABLE). `ErrorMapper` onları oyuncunun diline
                    // çevirir; hepsini tek "hata" cümlesine indirmek oyuncuyu
                    // kendi hatasını göremez bırakırdı.
                    self.sendError = ErrorMapper.toAppError(err).localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.sentItemId = resp.data.userItemId
                // Gönderilen kalem listeden düşer — miktar sunucuda azaldı,
                // burada da azalmalı yoksa oyuncu ikinci kez göndermeyi dener.
                self.items.removeAll { $0.id == resp.data.userItemId }
                onSuccess?()
            }
            .store(in: &cancellables)
    }
}
