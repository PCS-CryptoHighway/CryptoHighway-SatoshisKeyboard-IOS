//
//  CreateName.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.02.2026.
//

import SwiftUI

struct CreateName: View {
    @EnvironmentObject var router: AuthFlowRouter
    @State private var name: String = ""
    @FocusState private var isFocused: Bool

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func submit() {
        guard !trimmedName.isEmpty else { return }
        router.createName = trimmedName
        router.pushCreateUsername()
    }

    var body: some View {
        ZStack(alignment: .top) {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                // D-8 — ok görünüyor, basılıyor, hiçbir şey yapmıyordu
                // (Arrow+Header.swift:13 → `var action: () -> Void = { }`).
                Arrow_Header(title: "Create new account") {
                    router.pop()
                }

                ThresholdEyebrow(.name)
                    .padding(.top, normalizeHeight(110))

                TextField(
                    "",
                    text: $name,
                    prompt: Text("Type your name").foregroundStyle(
                        .colorTextDark.opacity(0.2)
                    )
                )
                .font(.inter(normalize(28), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .submitLabel(.continue)
                .onSubmit { submit() }
                .padding(.top, normalizeHeight(24))

                Spacer()

            }
            .safeAreaInset(edge: .bottom) {
                // D-9 — boş (ya da yalnız boşluk) isimle hesap doğmaz.
                CustomButton(
                    title: "Register",
                    bgColor: trimmedName.isEmpty ? .brand.opacity(0.1) : .brandTunes500,
                    textColor: trimmedName.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950
                ) {
                    submit()
                }
                .disabled(trimmedName.isEmpty)
                .padding(.bottom, normalizeHeight(16))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        // Bu ekranda klavye-dismiss HİÇ yoktu.
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
        .onAppear {
            // 0.35s = AppCoordinator crossDissolve süresi; push animasyonuyla
            // klavye çakışmaz. isFocused tanımlıydı ama hiç açılmıyordu.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isFocused = true
            }
        }
    }
}

#Preview {
    CreateName()
}
