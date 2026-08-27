//
//  BarterViewModel.swift
//  CryptoHighway
//
//  TAKAS — M3 (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ HİÇBİR EKONOMİ KURALI BURADA TEKRARLANMAZ.
//
// Sunucu şunları denetliyor: yalnız arkadaşa · engelli ilişkide yok · para
// takas edilemez · gerçek parayla alınmış kopya taşınamaz (GEREK-1353) ·
// masaya her dokunuş İKİ kilidi düşürür · süre dolunca yürümez.
//
// İstemcinin yaptığı tek şey: durumu GÖSTERMEK. `giftable` filtresi bile bir
// kural değil bir GÖRÜNÜRLÜK — sunucu yine reddeder.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

final class BarterViewModel: ObservableObject {
    @Published var teklif: BarterOzet?
    @Published var benimKalemler: [UserItem] = []
    @Published var secili: Set<String> = []

    @Published var isLoading = false
    @Published var isSaving = false
    @Published var isLocking = false
    @Published var hata: String?
    @Published var tamamlandi = false

    /// Hediye edilemeyen (satın alınmış) kalem sayısı — sessizce eksilmesin.
    @Published var gizlenen: Int = 0

    private var cancellables = Set<AnyCancellable>()

    /// Ben hangi tarafım — kilit durumunu doğru okumak için.
    func benimKilidim(myUserId: String) -> Bool {
        guard let t = teklif else { return false }
        return t.fromUserId == myUserId ? t.fromLocked : t.toLocked
    }

    func rakipKilidi(myUserId: String) -> Bool {
        guard let t = teklif else { return false }
        return t.fromUserId == myUserId ? t.toLocked : t.fromLocked
    }

    /// Rakibin masaya koyduğu kalem sayısı.
    func rakipKalemSayisi(myUserId: String) -> Int {
        guard let t = teklif else { return 0 }
        return t.items.filter { $0.ownerId != myUserId }.count
    }

    func baslat(toUserId: String, userItems: [UserItem]) {
        // Envanteri hazırla — kural sunucuda, bu yalnız görünürlük.
        let uygun = userItems.filter { $0.giftable && $0.availableQuantity > 0 }
        gizlenen = userItems.filter { !$0.giftable }.count
        benimKalemler = uygun

        isLoading = true
        hata = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                BarterService.shared.create(toUserId: toUserId, bearerToken: token)
                    .mapError { $0 as Error }
                    .flatMap { _ in
                        BarterService.shared.list(bearerToken: token).mapError { $0 as Error }
                    }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let e) = c { self.hata = ErrorMapper.toAppError(e).localizedMessage }
            } receiveValue: { [weak self] resp in
                // En taze PENDING teklif — sunucu zaten süresi geçenleri eler.
                self?.teklif = resp.data.first
            }
            .store(in: &cancellables)
    }

    /// Masayı kaydet.
    ///
    /// ⚠ Kaydetmek İKİ KİLİDİ BİRDEN düşürür (sunucu kuralı). Oyuncu bunu
    /// görmeli, yoksa "onayladım ama neden düştü?" der ve cevabını bulamaz.
    func masayiKaydet() {
        guard let t = teklif else { return }
        isSaving = true
        hata = nil
        let kalemler = secili.map { BarterKalemGovde(userItemId: $0, quantity: 1) }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                BarterService.shared.setItems(barterId: t.id, items: kalemler, bearerToken: token)
                    .mapError { $0 as Error }
                    .flatMap { _ in
                        BarterService.shared.list(bearerToken: token).mapError { $0 as Error }
                    }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                guard let self else { return }
                self.isSaving = false
                if case .failure(let e) = c { self.hata = ErrorMapper.toAppError(e).localizedMessage }
            } receiveValue: { [weak self] resp in
                self?.teklif = resp.data.first { $0.id == t.id } ?? resp.data.first
            }
            .store(in: &cancellables)
    }

    func kilitle(onDone: (() -> Void)? = nil) {
        guard let t = teklif else { return }
        isLocking = true
        hata = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                BarterService.shared.lock(barterId: t.id, bearerToken: token)
                    .mapError { $0 as Error }
                    .map { ($0, token) }
            }
            .flatMap { (resp, token) -> AnyPublisher<(LockBarterResponse, ListBartersResponse), Error> in
                BarterService.shared.list(bearerToken: token)
                    .mapError { $0 as Error }
                    .map { (resp, $0) }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                guard let self else { return }
                self.isLocking = false
                if case .failure(let e) = c { self.hata = ErrorMapper.toAppError(e).localizedMessage }
            } receiveValue: { [weak self] (lockResp, listResp) in
                guard let self else { return }
                if lockResp.data.executed {
                    // Takas YÜRÜDÜ — teklif artık listede yok (COMPLETED).
                    self.tamamlandi = true
                    self.teklif = nil
                    onDone?()
                } else {
                    self.teklif = listResp.data.first { $0.id == t.id }
                }
            }
            .store(in: &cancellables)
    }

    func iptal(onDone: (() -> Void)? = nil) {
        guard let t = teklif else { return }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                BarterService.shared.cancel(barterId: t.id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure(let e) = c {
                    self?.hata = ErrorMapper.toAppError(e).localizedMessage
                }
            } receiveValue: { [weak self] _ in
                self?.teklif = nil
                onDone?()
            }
            .store(in: &cancellables)
    }
}
