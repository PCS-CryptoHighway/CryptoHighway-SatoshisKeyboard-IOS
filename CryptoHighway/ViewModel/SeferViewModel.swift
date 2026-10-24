//
//  SeferViewModel.swift
//  CryptoHighway
//
//  SEFER (THE OUTBOUND) — durum tutucusu (2026-09-12).
//
//  ═══ HÜKÜM SUNUCUNUN ══════════════════════════════════════════════════════
//  "Döndü mü", "slot var mı", "pencere açık mı", "ne kadar ödenir" — dördü de
//  SUNUCUNUN cevabıdır. Bu sınıf hiçbirini yeniden hesaplamaz; istemci
//  hesaplarsa iki gerçek doğar ve ayrıştıkları gün hangisinin yalan söylediği
//  görünmez.
//
//  ═══ TOPLAMA SONRASI YENİDEN OKUNUR ═══════════════════════════════════════
//  Ödeme sunucuda idempotenttir; istemci "toplandı" bayrağını KENDİ yazmaz.
//  Yerelde işaretlemek, ödeme reddedilse bile ekranda "alındı" gösterirdi.
//
import Combine
import Foundation

@MainActor
final class SeferViewModel: ObservableObject {
    static let shared = SeferViewModel()
    private init() {}

    @Published private(set) var durum: SeferDurumu?
    @Published private(set) var yukleniyor = false
    /// Şu an toplanmakta olan seferin kimliği — çift dokunuşu kapatır.
    @Published private(set) var toplanan: String?
    /// Şu an yollanmakta olan parçanın kimliği.
    @Published private(set) var yollanan: String?
    /// Az önce DÖNEN sefer; tören tetiği bunu okur, sonra temizler.
    @Published var sonDonen: SeferToplamaSonucu?
    @Published var hataMesaji: String?
    /// Hata bir TOPLAMA'dan geldiyse o seferin kimliği — hata o kartın
    /// tuşunun yanında çizilir, listenin başında değil (hata yerinde, K1 rolü).
    @Published private(set) var hataSeferi: String?
    /// Kalibrasyon yatırımı uçuşta — çift dokunuşu kapatır (bedel iadesiz).
    @Published private(set) var kalibrasyonIsleniyor = false
    /// Kalibrasyon hatası — merdiven kartının içinde çizilir (hata yerinde, K1 rolü).
    @Published private(set) var kalibrasyonHatasi: String?
    /// Bu oturumda sunucunun MÜHÜRLEDİĞİ yeni basamak — `rungUp` satırı bunu okur.
    /// İstemci basamağı ilerletmez; yalnız iki okuma arasındaki farkı söyler.
    @Published private(set) var yukselenBasamak: Int?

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
                SeferService.shared.getDurum(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yukleniyor = false
                if case .failure(let error) = completion {
                    // SESSİZ DÜŞÜŞ YOK: okuma düşerse "hiç sefer yok" DENMEZ.
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataSeferi = nil
                }
            } receiveValue: { [weak self] d in
                guard let self else { return }
                if let once = self.durum?.kalibrasyon?.basamak, let simdi = d.kalibrasyon?.basamak, simdi > once {
                    self.yukselenBasamak = simdi
                }
                self.durum = d
            }
            .store(in: &cancellables)
    }

    /// Parçayı yolla. Pencere/slot/kazanım kapıları SUNUCUDA; ret sebebi
    /// oyuncuya olduğu gibi söylenir, sessizce yutulmaz.
    func gonder(userItemId: String, saat: Int) {
        guard yollanan == nil else { return }
        yollanan = userItemId
        hataMesaji = nil
        hataSeferi = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SeferService.shared.gonder(userItemId: userItemId, saat: saat, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.yollanan = nil
                if case .failure(let error) = completion {
                    self.hataMesaji = Self.gonderHatasi(error)
                }
            } receiveValue: { [weak self] _ in
                self?.sonOkuma = nil
                self?.oku()
            }
            .store(in: &cancellables)
    }

    /// Kalibrasyonun sıradaki basamağına yatır (KARAR 128). Hedef, bedel ve
    /// pencere kapısı SUNUCUDA; ret sebebi oyuncuya kendi sözüyle söylenir.
    func kalibrasyonYatir() {
        guard !kalibrasyonIsleniyor else { return }
        kalibrasyonIsleniyor = true
        kalibrasyonHatasi = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SeferService.shared.kalibrasyonYatir(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.kalibrasyonIsleniyor = false
                if case .failure(let error) = completion {
                    self.kalibrasyonHatasi = Self.kalibrasyonHatasi(error)
                    // Ret de bir durum bilgisidir (pencere zaten açık / tavan): yeniden oku.
                    self.sonOkuma = nil
                    self.oku()
                }
            } receiveValue: { [weak self] _ in
                self?.sonOkuma = nil
                self?.oku()
            }
            .store(in: &cancellables)
    }

    /// Server `sefer.service.ts` nesne kodları ADIYLA (KARAR 125; Blok 410c):
    /// söz sunucunun `SEFER_METINLERI` baytı, `Sefer.strings`ten okunur.
    static func gonderHatasi(_ error: Error) -> String {
        if let api = error as? APIError, case .server(let status, _) = api {
            switch (status, api.backendCode) {
            case (422, "SEFER_TUKETILIR"): return SeferMetin.t("sefer.reject.spent")
            case (422, "SEFER_TECHIZAT_DEGIL"): return SeferMetin.t("sefer.reject.notGear")
            default: break
            }
        }
        return ErrorMapper.toAppError(error).localizedMessage
    }

    /// Server `sefer.kalibrasyon.ts` kodları ADIYLA. Kapalı bayrak, aynı bayrağın
    /// her yüzeyindeki sözle konuşur (KARAR 57 + onay 69 D-2); bakiye ve öteki
    /// hatalar ortak `ErrorMapper` yolundan (`INSUFFICIENT_USD` → Sanal $ cümlesi).
    static func kalibrasyonHatasi(_ error: Error) -> String {
        if let api = error as? APIError, case .server(let status, _) = api {
            switch (status, api.backendCode) {
            case (404, "SEFER_KALIBRASYON_KAPALI"): return SKM3KokDurumu.kapali.metin
            case (409, "SEFER_KALIBRASYON_PENCERE_ACIK"): return SeferMetin.t("sefer.calibration.error.windowOpen")
            case (409, "SEFER_KALIBRASYON_TAVAN"): return SeferMetin.t("sefer.calibration.error.top")
            default: break
            }
        }
        return ErrorMapper.toAppError(error).localizedMessage
    }

    /// Dönen seferi topla. `tekrar` ise ödeme zaten yapılmıştı — TÖREN YOK.
    func topla(_ seferId: String) {
        guard toplanan == nil else { return }
        toplanan = seferId
        hataMesaji = nil
        hataSeferi = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SeferService.shared.topla(seferId: seferId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.toplanan = nil
                if case .failure(let error) = completion {
                    self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage
                    self.hataSeferi = seferId
                }
            } receiveValue: { [weak self] sonuc in
                guard let self else { return }
                if sonuc.toplandi, !sonuc.tekrar { self.sonDonen = sonuc }
                self.sonOkuma = nil
                self.oku()
            }
            .store(in: &cancellables)
    }
}
