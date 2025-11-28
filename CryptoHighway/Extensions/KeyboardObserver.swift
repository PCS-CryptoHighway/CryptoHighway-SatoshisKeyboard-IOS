import Combine
import SwiftUI

final class KeyboardObserver: ObservableObject {
    @Published var height: CGFloat = 0
    private var cancellable: AnyCancellable?

    init() {
        cancellable = NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillChangeFrameNotification
        )
        .merge(with: NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillHideNotification
        ))
        .sink { notif in
            withAnimation(.easeOut(duration: 0.25)) {
                if let frame = notif.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    self.height = UIScreen.main.bounds.height - frame.minY
                    if self.height < 0 { self.height = 0 }
                } else {
                    self.height = 0
                }
            }
        }
    }
}
