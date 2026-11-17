import SwiftUI
import UIKit
import ObjectiveC

// MARK: - 20.32 · ÖZEL API KORUMASI
//
// Bu dosya tam-ekran geri kaydırmayı UIKit'in KENDİ etkileşimli pop
// makinesine bağlayarak kurar: `_targets` KVC anahtarı + Objective-C
// selector'ı `handleNavigationTransition:`. İkisi de PRIVATE API'dir ve
// kod bugün ikisinin de VAR OLDUĞUNU varsayıyordu.
//
// 🔴 Varsayımın bedeli üç yakalanamaz çöküş kapısıdır:
//   K1  `value(forKey: "_targets")` — anahtar yoksa KVC nil DÖNMEZ,
//       `NSUnknownKeyException` FIRLATIR. Objective-C istisnası Swift'te
//       `try` ile yakalanamaz: uygulama düşer.
//   K2  `value(forKey: "target")` — aynı kapı, ikinci anahtar.
//   K3  `NSSelectorFromString(...)` bir selector'ı HER ZAMAN üretir; o
//       selector'ı kimsenin uyguladığını göstermez. Hedef yanıt vermiyorsa
//       çöküş jest ÇEKİLDİĞİ AN gelir — kuruluma bakan hiçbir log yok.
//
// Üçü de "gelecek bir iOS sürümünde" değil, "Apple ivar'ı yeniden
// adlandırdığı gün" patlar. Kapı: `tools/numbers/tam_kaydirma_kapisi.py`.
//
// ⚠ Davranış DEĞİŞMEDİ. Koruma yalnız BAŞARISIZLIK dalına dokunur:
// eskiden çöküş olan yer artık "jest kurulmaz" (tam-ekran kaydırma gider,
// ekranın kenarından gelen sistem kaydırması KALIR — oyuncu ekranda mahsur
// kalmaz). [[feedback_nonfatal_sayilmali]]

/// KVC anahtarını OKUMADAN ÖNCE varlığını kanıtlar — yoksa `nil` döner,
/// istisna FIRLATMAZ. Sondaj tamamen public API: KVC'nin kendi arama
/// sırasını (önce erişimci metot, sonra `_<key>` / `<key>` ivar'ı) taklit
/// eder.
private func ozelKvc(_ nesne: NSObject, _ anahtar: String) -> Any? {
    var bulundu = nesne.responds(to: NSSelectorFromString(anahtar))
    if !bulundu, let sinif: AnyClass = object_getClass(nesne) {
        for aday in ["_" + anahtar, anahtar] where !bulundu {
            bulundu = class_getInstanceVariable(sinif, aday) != nil
        }
    }
    guard bulundu else { return nil }
    return nesne.value(forKey: anahtar)
}

/// Jest, delegesini ZAYIF tutar; delege ise SwiftUI koordinatöründe yaşar.
/// Jest `nav.view`e eklendiği için UINavigationController kadar yaşar —
/// SwiftUI alt-ağacından uzun. Delege önce ölürse jest DELEGESİZ kalır ve
/// `gestureRecognizerShouldBegin` artık sorulmaz: her yöne sürükleme pop'u
/// sürmeye başlar. Bu ilişkilendirme iki ömrü EŞİTLER.
private var kFullSwipeDelegeTutamagi: UInt8 = 0

// MARK: - View Modifier

extension View {
    /// NavigationStack içindeyken ekranın herhangi bir yerinden sağa
    /// kaydırarak geri gidebilmeyi etkinleştirir.
    /// NavigationStack'in root view'ına uygulanmalıdır.
    func enableFullSwipeBack() -> some View {
        background(FullSwipeBackInstaller())
    }
}

// MARK: - UIViewControllerRepresentable

private struct FullSwipeBackInstaller: UIViewControllerRepresentable {

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIViewController(context: Context) -> FullSwipeHelperVC {
        FullSwipeHelperVC(coordinator: context.coordinator)
    }

    func updateUIViewController(_ vc: FullSwipeHelperVC, context: Context) {}
}

// MARK: - Helper ViewController

private final class FullSwipeHelperVC: UIViewController {

    private let coordinator: FullSwipeBackInstaller.Coordinator

    init(coordinator: FullSwipeBackInstaller.Coordinator) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.isHidden = true
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        installIfNeeded()
    }

    private func installIfNeeded() {
        guard
            let nav = navigationController,
            !(nav.view.gestureRecognizers ?? []).contains(where: { $0 is FullSwipePanGesture })
        else { return }

        // K1 · `_targets` — sondajsız okunursa NSUnknownKeyException.
        guard
            let original = nav.interactivePopGestureRecognizer,
            let targets = ozelKvc(original, "_targets") as? [NSObject],
            let targetInfo = targets.first,
            // K2 · `target` — aynı kapı, ikinci anahtar.
            let target = ozelKvc(targetInfo, "target") as? NSObject
        else { return }

        // K3 · selector ÜRETİLİR ama UYGULANDIĞI garanti değildir. Hedef
        // yanıt vermiyorsa çöküş kurulumda değil, jest ÇEKİLDİĞİNDE gelir.
        let action = NSSelectorFromString("handleNavigationTransition:")
        guard target.responds(to: action) else { return }

        let pan = FullSwipePanGesture(target: target, action: action)
        pan.delegate = coordinator
        // Delege ZAYIF tutulur; jest `nav.view` ömrünü paylaşır, koordinatör
        // SwiftUI ömrünü. İlişkilendirme ikisini eşitler — delegesiz kalan
        // jest her yöne pop sürerdi.
        objc_setAssociatedObject(
            pan, &kFullSwipeDelegeTutamagi, coordinator,
            .OBJC_ASSOCIATION_RETAIN_NONATOMIC
        )
        pan.maximumNumberOfTouches = 1
        // X366 — ÇİFT POP (TF 2017 son doğrulama 5cedb065, Y2): kenardan başlayan kaydırmayı İKİ tanıyıcı birden
        // tanıyordu — sistemin kenar jesti (`SwipeBackExtension`: delegesi her tanıyıcıyla eşzamanlıya `true` der)
        // ve bu tam ekran jesti; ikisi de aynı `handleNavigationTransition:`ı sürdü, iki ekran birden çıktı:
        // Piyasa › profil → kenardan geri = Fun kökü. Derinlik 1'de görünmüyordu (kökten öte pop yok). Tam ekran
        // jesti artık kenar jestinin BAŞARISIZ olmasını bekler: kenardan başlayan kaydırmayı yalnız sistem sürer,
        // ekranın ortasından başlayanı yalnız bu jest (kenar jesti dokunuş kenarda değilse hemen düşer).
        // Nöbet: `x366_yonlendirme_guard` (yasa K).
        pan.require(toFail: original)
        nav.view.addGestureRecognizer(pan)
    }
}

// MARK: - Gesture Subclass (tanımlama için)

private final class FullSwipePanGesture: UIPanGestureRecognizer {}

// MARK: - Coordinator

extension FullSwipeBackInstaller {
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }

            // Gesture nav.view'a eklendi, responder chain'de ilk UINavigationController o olur
            var responder: UIResponder? = pan.view
            while let next = responder?.next {
                if let nav = next as? UINavigationController {
                    guard nav.viewControllers.count > 1 else { return false }
                    let velocity = pan.velocity(in: pan.view)
                    return velocity.x > 0 && abs(velocity.x) > abs(velocity.y)
                }
                responder = next
            }
            return false
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool { false }
    }
}

