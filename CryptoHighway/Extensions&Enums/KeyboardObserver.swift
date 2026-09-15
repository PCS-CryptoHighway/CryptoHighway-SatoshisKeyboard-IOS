import Combine
import SwiftUI

final class KeyboardObserver: ObservableObject {
    @Published var height: CGFloat = 0
    private var cancellable: AnyCancellable?

    init() {
        cancellable = NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillChangeFrameNotification
        )
        .merge(
            with: NotificationCenter.default.publisher(
                for: UIResponder.keyboardWillHideNotification
            )
        )
        .sink { [weak self] notif in
            guard let self = self else { return }

            // HATA ÇÖZÜMÜ BURADA:
            // Güncellemeyi asenkron yaparak mevcut view update döngüsünden çıkarıyoruz.
            DispatchQueue.main.async {
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                    if let frame = notif.userInfo?[
                        UIResponder.keyboardFrameEndUserInfoKey
                    ] as? CGRect {
                        let
                        newHeight = UIScreen.main.bounds.height - frame.minY
                        // Sadece yükseklik gerçekten değiştiyse update et (Gereksiz render'ı önler)
                        if self.height != (newHeight < 0 ? 0 : newHeight) {
                            self.height = newHeight < 0 ? 0 : newHeight
                        }
                    } else {
                        self.height = 0
                    }
                }
            }
        }
    }
}
