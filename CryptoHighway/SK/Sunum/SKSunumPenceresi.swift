//
//  SKSunumPenceresi.swift
//  CryptoHighway · Satoshi's Keyboard · sunum paneli (M5 · I6-b)
//
//  KAPI · JEST · AYRI PENCERE · GECİKME KAYDEDİCİSİ
//  ===============================================
//
//  ═══ KAPI (M5 notu §8 D2) ═════════════════════════════════════════════════
//  `SKSunumKapisi` uygulamaya üç çağrıyla bağlanır (kanca `AppCoordinator`):
//    · `bagla(pencere:vurusaAtla:)` — açılışta; ağ YOK, yalnız adres defteri.
//    · `yokla()` — oturum açıkken; sunucu yetki verirse jest BAĞLANIR.
//    · `sok()` — oturum kapanınca; jest, kaydedici ve pencere SÖKÜLÜR.
//  Sunucu yetki vermezse (404 · oturum yok · cevap yok) `addGestureRecognizer`
//  HİÇ çağrılmaz ve panel görünümü HİÇ kurulmaz — nöbet `sk_sunum_guard` S1.
//
//  ═══ JEST: İKİ PARMAKLA 1 SN BASILI TUT ═══════════════════════════════════
//  Web'in `Option+Shift+D`sinin dokunmatik karşılığı. Oyun tek parmakla
//  oynanır; iki parmağı bir saniye tutmak kazara olmaz ve yalnız yetkili
//  hesapta bağlıdır. Yalnız SK kapsamında açar (presenter Classic'e girmez,
//  M5 notu §0 "Classic = lite"). Altındaki dokunuşları iptal etmez.
//
//  ═══ AYRI PENCERE (FPS HUD emsali) ════════════════════════════════════════
//  Panel SwiftUI kök ağacına MONTE EDİLMEZ — `FPSCounterHUD.swift`
//  başlığındaki build 212/214 dersi: kök hiyerarşiye sürekli güncellenen
//  kaynak eklemek navigasyonu kırıyordu. Panel kendi `UIWindow`unda, yalnız
//  kendi çerçevesi kadar yer kaplar (sağ üst); çerçeve dışı dokunuş ana
//  pencereye gider. Pencere anahtar yapılmaz (klavye oyunda kalır).
//
//  ═══ `-skSunum` (YALNIZ DEBUG) ════════════════════════════════════════════
//  Simülatör karesi için paneli açar; sunucunun cevabını DEĞİŞTİRMEZ (404'se
//  panel bunu yazar). Yalnız istemcide koşan dört gücü çizer; `saat`/`zorla`
//  sunucu izni olmadan çizilmez. Release'te argüman okunmaz (U7 emsali).
//

import SwiftUI
import UIKit

// MARK: - Prob

enum SKSunumProbu {
    static let acik: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-skSunum")
        #else
        return false
        #endif
    }()
}

// MARK: - Kapı

@MainActor
final class SKSunumKapisi: NSObject, UIGestureRecognizerDelegate {
    static let ortak = SKSunumKapisi()

    private weak var anaPencere: UIWindow?
    private var vurusaAtla: ((SKVurus) -> Void)?
    private var jest: UILongPressGestureRecognizer?
    private var dinleyici: SKGirdiDinleyici?
    private var panelPenceresi: UIWindow?
    private var etkinGozcusu: NSObjectProtocol?
    /// #461: cevap alınamadıysa bağlantı dönüşünde de (`.skBaglantiDondu`) yeniden sorulur — öne gelişin eşi.
    private var donusGozcusu: NSObjectProtocol?

    private override init() {}

    /// Kapı günlüğü (yalnız DEBUG) — kare koşusunda panelin ömrü konsoldan okunur.
    private func gunluk(_ m: @autoclosure () -> String) {
        #if DEBUG
        NSLog("[skSunum] %@", m())
        #endif
    }

    /// `AppCoordinator.start()`. Ağ yok; prob (DEBUG) varsa paneli açar.
    func bagla(pencere: UIWindow?, vurusaAtla: @escaping (SKVurus) -> Void) {
        anaPencere = pencere
        self.vurusaAtla = vurusaAtla
        guard SKSunumProbu.acik else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            self.gunluk("prob: jest + panel")
            self.jestiBagla()
            self.panelAc()
        }
    }

    /// Oturum açık (`startMainFlow`): sunucuya sor, cevaba göre bağla/sök.
    func yokla() {
        Task { @MainActor in
            await SKSunumDurumu.ortak.yokla()
            self.uygula()
        }
    }

    /// Oturum kapandı (`startAuthFlow`).
    func sok() {
        panelKapat()
        jestiSok()
        SKSunumDurumu.ortak.sifirla()
    }

    private func uygula() {
        let hal = SKSunumDurumu.ortak.hal
        gunluk("yoklama → \(hal) · prob \(SKSunumProbu.acik)")
        if SKSunumKurali.panelAcilir(hal, probe: SKSunumProbu.acik) {
            jestiBagla()
        } else {
            panelKapat()
            jestiSok()
        }
        // Cevap hiç alınamadıysa uygulama öne gelince yeniden sorulur.
        if hal == .ulasilamadi, etkinGozcusu == nil {
            etkinGozcusu = NotificationCenter.default.addObserver(
                forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
                    Task { @MainActor in
                        SKSunumKapisi.ortak.etkinGozcusunuBirak()
                        SKSunumKapisi.ortak.yokla()
                    }
                }
            donusGozcusu = NotificationCenter.default.addObserver(
                forName: .skBaglantiDondu, object: nil, queue: .main) { _ in
                    Task { @MainActor in
                        SKSunumKapisi.ortak.etkinGozcusunuBirak()
                        SKSunumKapisi.ortak.yokla()
                    }
                }
        }
    }

    private func etkinGozcusunuBirak() {
        if let g = etkinGozcusu { NotificationCenter.default.removeObserver(g) }
        etkinGozcusu = nil
        if let g = donusGozcusu { NotificationCenter.default.removeObserver(g) }
        donusGozcusu = nil
    }

    // MARK: Jest

    /// S1: jest ve kaydedici YALNIZ burada bağlanır, yalnız yetkiyle.
    private func jestiBagla() {
        guard SKSunumKurali.panelAcilir(SKSunumDurumu.ortak.hal, probe: SKSunumProbu.acik),
              jest == nil, let w = anaPencere else { return }
        let j = UILongPressGestureRecognizer(target: self, action: #selector(jestGeldi(_:)))
        j.numberOfTouchesRequired = 2
        j.minimumPressDuration = 1.0
        j.cancelsTouchesInView = false
        j.delaysTouchesBegan = false
        j.delaysTouchesEnded = false
        j.delegate = self
        w.addGestureRecognizer(j)
        let d = SKGirdiDinleyici()
        w.addGestureRecognizer(d)
        jest = j
        dinleyici = d
    }

    private func jestiSok() {
        if let j = jest { j.view?.removeGestureRecognizer(j) }
        if let d = dinleyici {
            d.birak()
            d.view?.removeGestureRecognizer(d)
        }
        jest = nil
        dinleyici = nil
        etkinGozcusunuBirak()
    }

    @objc private func jestGeldi(_ j: UILongPressGestureRecognizer) {
        guard j.state == .began else { return }
        if panelPenceresi != nil {
            panelKapat()
        } else if TemaYonetici.ortak.kapsam == .sk {
            panelAc()
        }
    }

    nonisolated func gestureRecognizer(_ g: UIGestureRecognizer,
                                       shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool {
        true
    }

    // MARK: Pencere

    /// S1: panel görünümü YALNIZ burada kurulur, yalnız yetkiyle.
    func panelAc() {
        guard SKSunumKurali.panelAcilir(SKSunumDurumu.ortak.hal, probe: SKSunumProbu.acik),
              panelPenceresi == nil, let ana = anaPencere, let sahne = ana.windowScene else {
            gunluk("panel açılmadı: pencere \(anaPencere != nil) sahne \(anaPencere?.windowScene != nil) açık \(panelPenceresi != nil)")
            return
        }
        let w = UIWindow(windowScene: sahne)
        SKMetinSozlesmesi.pencereSiniri(w)   // Onay 294 · 1.b: aynı sınır
        w.windowLevel = UIWindow.Level(rawValue: UIWindow.Level.normal.rawValue + 1)
        w.frame = Self.cerceve(ekran: sahne.screen.bounds, ust: ana.safeAreaInsets.top)
        w.backgroundColor = .clear
        let host = UIHostingController(rootView: SKSunumPaneli(
            kapat: { SKSunumKapisi.ortak.panelKapat() },
            vurusaAtla: { v in SKSunumKapisi.ortak.vurusaAtla?(v) }).skMetinBoyuSiniri())
        host.view.backgroundColor = .clear
        w.rootViewController = host
        w.isHidden = false
        panelPenceresi = w
        gunluk("panel açıldı \(w.frame) · sahne \(sahne.activationState.rawValue)")
        Task { @MainActor in
            await SKSunumDurumu.ortak.yenile()
            await SKOyunSaati.ortak.hizala()
        }
    }

    func panelKapat() {
        if panelPenceresi != nil { gunluk("panel kapandı") }
        panelPenceresi?.isHidden = true
        panelPenceresi = nil
    }

    /// Sağ üst; sayfa başlığı şeridinin altı (FPS HUD'u gibi), en çok 300 × 560.
    static func cerceve(ekran: CGRect, ust: CGFloat) -> CGRect {
        let gen = min(300, ekran.width - 24)
        let y = ust + 52
        let boy = min(560, ekran.height - y - 24)
        return CGRect(x: ekran.width - gen - 12, y: y, width: gen, height: boy)
    }
}

// MARK: - Gecikme kaydedicisi

/// Dokunuşun donanım zaman damgasını alır, bir sonraki karenin hedef anına
/// kadar geçen süreyi `SKSunumDurumu`na yazar (`SKGirdiGecikmesi` başlığı).
/// Dokunuşları ne tutar ne iptal eder: ilk dokunuşta kendini `.failed` yapar.
/// Kare saati yalnız dokunuştan sonraki TEK kare için uyanır, sonra durur.
final class SKGirdiDinleyici: UIGestureRecognizer {
    private var bekleyen: [TimeInterval] = []
    private var link: CADisplayLink?

    init() {
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        bekleyen.append(contentsOf: touches.map(\.timestamp))
        if link == nil {
            let l = CADisplayLink(target: SKKareHedefi(self), selector: #selector(SKKareHedefi.adim(_:)))
            // FPS HUD'uyla aynı talep: ölçülen kare, uygulamanın 120 rejimindeki kare.
            l.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 120, preferred: 120)
            l.add(to: .main, forMode: .common)
            link = l
        }
        link?.isPaused = false
        state = .failed
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    fileprivate func kare(_ l: CADisplayLink) {
        for t in bekleyen {
            SKSunumDurumu.ortak.gecikmeEkle((l.targetTimestamp - t) * 1000)
        }
        bekleyen.removeAll()
        l.isPaused = true
    }

    func birak() {
        link?.invalidate()
        link = nil
        bekleyen.removeAll()
    }
}

/// `CADisplayLink` hedefini güçlü tutar; zayıf köprü döngüyü kırar.
private final class SKKareHedefi: NSObject {
    weak var sahip: SKGirdiDinleyici?
    init(_ s: SKGirdiDinleyici) { sahip = s }
    @objc func adim(_ l: CADisplayLink) {
        MainActor.assumeIsolated {
            guard let s = sahip else { l.invalidate(); return }
            s.kare(l)
        }
    }
}
