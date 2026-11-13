//
//  TallyViewModel.swift
//  CryptoHighway
//
//  THE TALLY'NİN KANALI — kasadan okur, çekimi iletir (2026-09-11).
//
//  ═══ İSTEMCİ HİÇBİR VURUŞ ÜRETMEZ ═════════════════════════════════════════
//  Toplam da, izler de, çekilmiş nişanlar da SUNUCUDAN gelir. Burada tek bir
//  sayı hesaplanmaz; hesaplansaydı iki gerçek doğar ve biri sessizce ayrışırdı.
//
//  ═══ SESSİZ DÜŞMEZ ════════════════════════════════════════════════════════
//  Kasa cevap vermezse `defter` `nil` KALIR ve şerit "cevap vermedi" basar.
//  SIFIR BASILMAZ: okunamayan bir sayıyı 0 göstermek, hiç oynamamış bir
//  oyuncuyla kasası düşmüş bir oyuncuyu AYNI ekranla karşılamaktır.
//
//  ⚠ Kasa canlıya inene kadar uç 404 döner ve bu DOĞRU davranıştır — şeridin
//    kayıt durumu tam bu hâl için yazıldı.
//
//  Token kanalı `FirebaseAuthService.getTokenAsync()` — `SignalViewModel` ile
//  aynı kanon; ikinci bir kimlik yolu açılmaz.
//
import Combine
import Foundation

@MainActor
final class TallyViewModel: ObservableObject {
    /// Sunucu defteri — `nil` = okunamadı. Sayı UYDURULMAZ.
    @Published var defter: TallyDefteri?
    /// Okuma sürüyor mu — `defter == nil` iken hangi cümlenin basılacağı.
    @Published var okunuyor: Bool = false
    /// Son çekilen nişanın kimliği — kutlama kanonik host'a gider.
    @Published var sonCekilenSigil: String?

    private var iptalKutusu = Set<AnyCancellable>()
    /// X162: yalnız EN SON çıkan okuma yazar; çekimden sonraki okuma (`zorla`)
    /// uçuştaki okumayla atılmaz — çekim öncesi defter son hâl olmaz.
    private var sira = SKYanitSirasi()

    func oku(zorla: Bool = false) {
        guard !okunuyor || zorla else { return }
        let n = sira.basla()
        okunuyor = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TallyService.shared.getTally(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tamamlanma in
                guard let self, self.sira.yazar("", n) else { return }
                self.okunuyor = false
                if case let .failure(hata) = tamamlanma {
                    // Hata YUTULMAZ: defter nil kalır, ekran "cevap vermedi"
                    // der. Sessizce 0 basmak bir yalandır.
                    #if DEBUG
                    print("tally.read.failed: \(hata)")
                    #endif
                }
            } receiveValue: { [weak self] yanit in
                guard let self, self.sira.yazar("", n) else { return }
                self.defter = yanit.data
            }
            .store(in: &iptalKutusu)
    }

    /// Çekim NİYETİ. Eşiği SUNUCU doğrular; onay gelince defter yeniden
    /// OKUNUR — istemci kendi defterini elle güncellemez (ikinci gerçek yok).
    func cek(dugum: Int) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TallyService.shared.drawSigil(knot: dugum, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { tamamlanma in
                if case let .failure(hata) = tamamlanma {
                    #if DEBUG
                    print("tally.draw.failed: \(hata)")
                    #endif
                }
            } receiveValue: { [weak self] yanit in
                self?.sonCekilenSigil = yanit.data.sigilId
                // TÖREN YALNIZ GERÇEK ÇEKİMDE. `replayed` ise nişan zaten
                // dolaptaydı; aynı kazanımı ikinci kez kutlamak onu ucuzlatır.
                if yanit.data.drawn, let dugum = TallyHatti.dugumler.first(where: {
                    $0.sira == yanit.data.knot
                }) {
                    // Kanonik host'a gider — izole ses/haptik YOK (Y16).
                    // Ses · dokunuş · ışık PnLCelebration DNA'sından gelir.
                    NotificationCenter.default.post(
                        name: .achievementUnlocked,
                        object: TallySeridi.kutlamaYuku(TallyKutlama.kart(dugum)))
                }
                self?.oku(zorla: true)
            }
            .store(in: &iptalKutusu)
    }
}
