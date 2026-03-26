import SwiftUI
import UIKit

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

        guard
            let original = nav.interactivePopGestureRecognizer,
            let targets = original.value(forKey: "_targets") as? [NSObject],
            let targetInfo = targets.first,
            let target = targetInfo.value(forKey: "target")
        else { return }

        let action = NSSelectorFromString("handleNavigationTransition:")
        let pan = FullSwipePanGesture(target: target, action: action)
        pan.delegate = coordinator
        pan.maximumNumberOfTouches = 1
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

