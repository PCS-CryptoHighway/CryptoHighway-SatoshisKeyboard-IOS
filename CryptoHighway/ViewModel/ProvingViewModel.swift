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

    /// DÜŞÜŞ SATIRLARI — defterin ikinci yarısı.
    ///
    /// ⚠ AYRI BİR OKUMA ve bu bilinçli: deneme satırları sınanma defterinin
    ///   kendi tablosundan, düşüş satırları TERMİNALİN kapanmış pozisyon
    ///   ucundan gelir. İkisini tek uçta birleştirmek, iki ayrı ölçeği tek
    ///   sorumluya bağlardı ve birinin düşüşü ötekini de karartırdı.
    @Published private(set) var dususler: [ReckoningRow] = []
    /// Düşüş okuması AYRI düşebilir — ayrı söylenir.
    @Published var dususHatasi: String?

    private var cancellables = Set<AnyCancellable>()
    private var sonOkuma: Date?

    /// 60 sn penceresi — kardeş defterlerle (AV DEFTERİ · SEFER) aynı kapı.
    func okuIfStale() {
        if let s = sonOkuma, Date().timeIntervalSince(s) < 60 { return }
        oku()
    }

    func oku() {
        okuDususler()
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

    /// KAPANMIŞ pozisyonlar → düşüş satırları.
    ///
    /// ⚠ KAPSAM KARARI İSTEMCİDE DEĞİL ÇEKİRDEKTE: hangi kapanışın bir DÜŞÜŞ
    ///   sayıldığına `ReckoningOutcome.from(closeReason:)` karar verir ve
    ///   `MANUAL` kapanış satır DOĞURMAZ. Kendi elinle kapattığın bir
    ///   pozisyonu "düşüş" diye yazmak, olmayan bir kayıp göstermek olurdu.
    private func okuDususler() {
        dususHatasi = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.getPositions(
                    bearerToken: token, limit: DUSUS_TAVANI, status: "CLOSED",
                ).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    // SESSİZ DÜŞÜŞ YOK: okuma düşerse "hiç düşüş yok" DENMEZ.
                    self?.dususHatasi = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] cevap in
                self?.dususler = ProvingDususKopru.satirlar(cevap.data)
            }
            .store(in: &cancellables)
    }
}

/// Kapanmış pozisyon okumasının tavanı — kare bütçesi kırmızı, uzun liste
/// kaydırmada iştir. Kırpma ekranda SÖYLENİR.
private let DUSUS_TAVANI = 50
