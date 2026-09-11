//
//  EnvanterHaritasiStore.swift
//  CryptoHighway
//
//  ENVANTER HARİTASI DEPOSU — düşük frekanslı, TTL'li okuma (2026-09-10)
//
//  Desen `UserViewModel.getItemCatalogIfStale` ile aynı (`fetchIfStale`):
//  harita bir KATALOG gerçeğidir, sahiplik gerçeği değil. Kanallar oyuncunun
//  eline bir parça geçince DEĞİŞMEZ; değişen şey katalog üyeliği, bayraklar
//  ve nakit pencereleridir — hepsi yavaş. Bu yüzden 5 dk TTL yeter ve her
//  envanter açılışında sunucuya altı sorgu attırmayız.
//
//  ═══ DÜŞÜŞ DÜRÜSTTÜR, SESSİZ DEĞİL ═══════════════════════════════════════
//  Okuma başarısız olursa `kartlar` nil KALIR ve `basarisiz` yanar; envanter
//  eski kilitli vitrine düşer ve bunu bir satırla SÖYLER (`HaritaOkumaNotu`).
//  Sahip olunan hiçbir şey gizlenmez: harita yalnız katalogun geri kalanını
//  anlatır. Bir kez başarıyla okunduysa sonraki bir düşüş eski kartları
//  SİLMEZ — bayat harita boş haritadan dürüsttür (kanallar yavaş değişir).
//
import Combine
import Foundation

final class EnvanterHaritasiStore: ObservableObject {
    /// nil → hiç okunmadı (ya da hiç okunamadı). Boş dizi → sunucu boş katalog
    /// döndürdü; ikisi AYNI ŞEY DEĞİLDİR ve bölüm ikisini ayrı çizer.
    @Published private(set) var kartlar: [HaritaKarti]? = nil
    @Published private(set) var basarisiz: Bool = false

    private var okunduAt: Date? = nil
    private var okumaSuruyor = false
    private var cancellables = Set<AnyCancellable>()

    func oku(maxAge: TimeInterval = 300, zorla: Bool = false) {
        if !zorla, let t = okunduAt, Date().timeIntervalSince(t) < maxAge, kartlar != nil {
            return
        }
        if okumaSuruyor { return }
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        okumaSuruyor = true

        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                EnvanterHaritasiService.shared
                    .getHarita(userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.okumaSuruyor = false
                if case .failure = completion {
                    self.basarisiz = true
                }
            } receiveValue: { [weak self] yanit in
                guard let self else { return }
                self.kartlar = yanit.data
                self.okunduAt = Date()
                self.basarisiz = false
            }
            .store(in: &cancellables)
    }
}
