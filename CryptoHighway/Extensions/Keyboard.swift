import SwiftUI
extension View {
    func hideKeyboard() {
        let resign = #selector(UIResponder.resignFirstResponder)
        UIApplication.shared.sendAction(resign, to: nil, from: nil, for: nil)
    }
    
    func endEditingOnDrag() -> some View {
        self.gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { _ in hideKeyboard() }
        )
    }
}
