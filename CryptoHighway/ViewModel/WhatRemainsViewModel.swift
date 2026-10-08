//
//  WhatRemainsViewModel.swift
//  CryptoHighway
//
//  WHAT REMAINS — üçüncü ritmin durum tutucusu (2026-09-11).
//
//  ═══ TEK KAYNAK, TEK İSTEK ════════════════════════════════════════════════
//  Kardeş defterlerle aynı desen (DailyChallenge · HighwayPass · DailyReturn):
//  throttled singleton. İki ayrı `@StateObject` kopyası aynı veriye iki istek
//  atardı ve hangisinin taze olduğu görünmezdi.
//
//  ═══ TOPLAMA SONRASI YENİDEN OKUNUR ═══════════════════════════════════════
//  Ödeme SUNUCUDA idempotenttir; istemci "toplandı" bayrağını KENDİ
//  yazmaz, sunucudan yeniden okur. Yerelde işaretlemek, ödeme reddedilse bile
//  ekranda "alındı" gösterirdi — sessiz bir yalan.
//
import Combine
import Foundation

@MainActor
final class WhatRemainsViewModel: ObservableObject {
    static let shared = WhatRemainsViewModel()
    private init() {}

    @Published private(set) var durum: LedgerDurum?
    @Published private(set) var yukleniyor = false
    /// Şu an toplanmakta olan basamağın kodu — çift dokunuşu kapatır.
    @Published private(set) var toplanan: String?
    /// Az önce ALINAN basamak; tören tetiği bunu okur, sonra temizler.
    @Published var sonAlinan: LedgerKatalogBasamak?
    @Published var hataMesaji: String?
    /// TOPLAMA hatasının basamağı — ret o basamağın tuşunun altında çizilir.
    /// (Eskiden şerit `hataMesaji`i yalnız durum yokken basıyordu: ret SESSİZDİ.)
    @Published private(set) var hataBasamagi: String?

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
                LedgerService.shared.getLedger(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yukleniyor = false
                if case .failure(let error) = completion {
                    // 🔴 SESSİZ DÜŞÜŞ YOK: okuma düşerse bölüm "hiç basamak
                    // yok" demez, hatayı söyler. İkisi aynı şekle sahip olamaz.
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataBasamagi = nil
                }
            } receiveValue: { [weak self] d in
                self?.durum = d
            }
            .store(in: &cancellables)
    }

    /// Basamağı topla. Eşik SUNUCUDA doğrulanır; başarıdan sonra durum
    /// YENİDEN OKUNUR — yerelde bayrak çevirmek yalan üretir.
    func topla(_ kod: String) {
        guard toplanan == nil else { return }
        toplanan = kod
        hataMesaji = nil
        hataBasamagi = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LedgerService.shared.claim(rung: kod, bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.toplanan = nil
                if case .failure(let error) = completion {
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataBasamagi = kod
                }
            } receiveValue: { [weak self] sonuc in
                guard let self else { return }
                // ⚠ TEKRARDA TÖREN YOK: `tekrar` ise ödeme zaten yapılmıştı;
                // aynı kazanımı ikinci kez kutlamak onu ucuzlatır.
                if sonuc.toplandi, !sonuc.tekrar {
                    self.sonAlinan = self.durum?.katalog.basamaklar
                        .first { $0.kod == sonuc.basamakKodu }
                }
                self.sonOkuma = nil
                self.oku()
            }
            .store(in: &cancellables)
    }
}
