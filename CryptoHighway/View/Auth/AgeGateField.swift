//
//  AgeGateField.swift
//  CryptoHighway
//
//  MİSAFİR S5 (MISAFIR_GIRIS_TASARIM §1 Adım 2) — TEK 17+ İSTEMCİ EŞİĞİ.
//
//  StartView'daki yaş kapısı bloğunun BİREBİR taşınmış hâli (DatePicker +
//  age >= 17 + hata metni). Kopyala-yapıştır YASAK: iki ayrı 17 eşiği sessiz
//  uyum hatasıdır — misafir ekranı (GuestEntryView, S6) ve kayıt hunisi
//  (StartView) AYNI alanı kullanır. Sunucu eşiği bağımsız zorlar
//  (assertAdult, user.mapper.ts) — burası yalnız kullanıcı-nazikliği.
//

import SwiftUI

struct AgeGateField: View {
    @Binding var birthDate: Date
    @Binding var isOldEnough: Bool

    /// Tek istemci eşiği — sunucudaki MIN_SIGNUP_AGE'in (17) aynası.
    static let minimumAge = 17

    var body: some View {
        VStack(spacing: normalizeHeight(6)) {
            Text("Date of Birth")
                .font(.dmSans(normalize(12), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.6))

            DatePicker(
                "",
                selection: $birthDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .colorScheme(.dark)
            .onChange(of: birthDate) { _, newDate in
                let age = Calendar.current.dateComponents([.year], from: newDate, to: Date()).year ?? 0
                isOldEnough = age >= Self.minimumAge
            }

            if !isOldEnough {
                Text("You must be at least 17 years old to use this app.")
                    .font(.dmSans(normalize(11), weight: .medium))
                    .foregroundStyle(.red.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
        }
    }
}
