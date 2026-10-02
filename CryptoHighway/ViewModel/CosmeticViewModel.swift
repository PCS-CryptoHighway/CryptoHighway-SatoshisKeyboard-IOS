//
//  CosmeticViewModel.swift
//  CryptoHighway
//
//  [52] — İKİ GOLD SINK: vitrin slotu (1.000) + isim rengi (500).
//
//  🔴 HİÇBİR SAYI BURADA YAZILI DEĞİL. Fiyat, tavan ve palet SUNUCUDAN
//  gelir. Sebep ölçülmüş bir kusur: `ShowcaseViewModel.toggleItem` tavanı
//  `< 3` diye HARDCODE ediyordu — yani oyuncu 1.000 Gold ödeyip slot alsa
//  bile istemci dördüncüyü seçtirmezdi. "Ödedin ama değişmedi" bu deponun
//  kayıtlı en pahalı satış kusuru sınıfıdır ve backend tarafı aynı gün
//  düzeltilmişti; ikizi burada duruyordu.
//

import Combine
import Foundation

final class CosmeticViewModel: ObservableObject {
    static let shared = CosmeticViewModel()

    @Published var catalog: CosmeticCatalog? = nil
    @Published var isLoading = false
    @Published var isPurchasing = false
    @Published var errorMessage: String? = nil
    /// Slot ALIMININ hatası — ayrı yayın: Showcase ekranı `errorMessage`i hiç
    /// basmıyordu (ret SESSİZDİ); bu satır slot tuşunun hemen altında çizilir.
    @Published var slotHatasi: String? = nil
    /// Son satın alma MAKBUZU — sunucunun "senden şu kadar aldım" cevabı.
    ///
    /// 🔴 BU ALAN 2026-09-09'A KADAR YAZILIYOR AMA HİÇ OKUNMUYORDU.
    /// İki yerde (`buySlot` · `buyNameColor`) atanıyor, SIFIR yerde
    /// okunuyordu; kendi yorumu "kutlama/toast tetiklemek için" diyordu ama
    /// tetiklediği bir şey yoktu. Sonuç: oyuncu Gold'unu ÖNCE onaysız
    /// veriyor, SONRA makbuzsuz kalıyordu — harcamanın iki ucu da sessizdi
    /// ([[feedback_var_olmak_anlamli_degil]]: alanın DOLMASI okunduğu
    /// anlamına gelmez).
    ///
    /// Artık aşağıdaki üç salt-okur kapı üzerinden yüzeye çıkıyor ve
    /// `tools/numbers/gold_harcama_onayi_guard.py` okuyucusuzluğu KIRMIZI
    /// sayıyor.
    @Published var lastPurchase: CosmeticPurchaseResult? = nil

    // MARK: - MAKBUZ (salt-okur sunum kapıları)

    /// Sunucunun bildirdiği harcama — istemci kendi hesabını YAPMAZ.
    /// (Fiyat ekranda yazıyordu; GERÇEKTEN alınan tutar bu.)
    var sonHarcananAltin: Int? { lastPurchase?.spentGold }

    /// Satın alma sonrası vitrin tavanı — yine SUNUCU gerçeği.
    var makbuzdakiSlotSayisi: Int? { lastPurchase?.showcaseSlots }

    /// Satın alma sonrası isim rengi anahtarı.
    var makbuzdakiRenk: String? { lastPurchase?.nameColor }

    /// Makbuz GÖRÜLDÜ. Ekran onu bir kez gösterir ve kapatır — kalıcı
    /// bırakmak, bir sonraki ekranda ESKİ harcamayı yeni sanmaya yol açar.
    func makbuzOkundu() { lastPurchase = nil }

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date? = nil

    private init() {}

    /// Slot tavanı — sunucu bilmiyorsa (henüz yüklenmedi) TABAN 3 varsayılır.
    /// Bu tek yer; ekranlar kendi sayılarını yazmaz.
    var showcaseSlots: Int { catalog?.showcase.slots ?? 3 }
    var canBuyMoreSlots: Bool { catalog?.showcase.nextPriceGold != nil }

    func fetchIfStale(maxAge: TimeInterval = 60) {
        if let t = lastFetch, Date().timeIntervalSince(t) < maxAge, catalog != nil { return }
        fetch()
    }

    func fetch() {
        isLoading = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.getCatalog(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.catalog = response.data
                self?.lastFetch = Date()
            }
            .store(in: &cancellables)
    }

    func buySlot(onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        slotHatasi = nil
        // Eski makbuz ÖNCE silinir: çağrı düşerse ekranda bir ÖNCEKİ
        // harcamanın makbuzu kalır ve bu harcamanınmış gibi okunurdu.
        lastPurchase = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.buyShowcaseSlot(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPurchasing = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    self.slotHatasi = self.errorMessage
                    onDone(false)
                }
            } receiveValue: { [weak self] response in
                self?.lastPurchase = response.data
                // Katalog TAZELENİR: yeni slot sayısı ve sıradaki fiyat
                // sunucudan yeniden okunur — istemci kendi hesabını yapmaz.
                self?.fetch()
                onDone(true)
            }
            .store(in: &cancellables)
    }

    func buyNameColor(_ color: String, onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        // Eski makbuz ÖNCE silinir (bkz. `buySlot`).
        lastPurchase = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.buyNameColor(color, bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPurchasing = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    onDone(false)
                }
            } receiveValue: { [weak self] response in
                self?.lastPurchase = response.data
                self?.fetch()
                onDone(true)
            }
            .store(in: &cancellables)
    }
}
