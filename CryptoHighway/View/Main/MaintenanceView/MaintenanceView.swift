//
//  MaintenanceView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 14.11.2025.
//

import SwiftUI

struct MaintenanceView: View {
    // KALDIRILDI (denetim bulgusu 2026-08-05): `@EnvironmentObject var router:
    // MainFlowRouter` burada TEK BİR KEZ bile okunmuyordu, üstelik
    // AppCoordinator bu view'ı router VERMEDEN kuruyor. SwiftUI okunmayan
    // environment nesnesini tolere eder, ama ileride birinin `router`a
    // dokunması anında çökme demekti — hem de tam çevrimdışı ekranda.

    var title: String = "System Maintenance"
    var description: String =
        "We are currently performing scheduled maintenance to improve our platform. We are apologize for the inconvenience and will be back shortly."

    /// ÇIKIŞSIZLIK (denetim bulgusu 2026-08-05): "No Internet Connection"
    /// ekranında hiçbir buton, hiçbir tekrar-deneme yoktu. Kullanıcı ancak
    /// `NWPathMonitor` kendi kendine "bağlandı" derse kurtuluyordu; VPN
    /// kill-switch'i ya da yol-durumu takılı kalan kurulumlarda bu HİÇ
    /// olmuyor ve ekran KALICI hâle geliyordu. Kapatma çağrısı opsiyonel:
    /// `nil` ise (MainFlowRouter'ın bakım ekranı) görünüm bugünküyle birebir
    /// aynı kalır — davranış genişletilmedi, yalnız çıkış kapısı açıldı.
    ///
    /// Sözleşme: çağıran, sonucu MAIN thread'de geri verir. `true` =
    /// bağlantı kanıtlandı (ekran zaten kaldırılıyor), `false` = hâlâ yok.
    var onRetry: ((@escaping (Bool) -> Void) -> Void)? = nil

    @State private var isRetrying = false
    @State private var retryFailed = false

    var body: some View {
        ZStack {
            Color.colorBackgroundDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Image("equipment")

                Text(LocalizedStringKey(title))
                    .font(.dmSans(normalize(26), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(58))

                Text(LocalizedStringKey(description))
                    .font(.dmSans(normalize(16), weight: .regular))
                    .frame(maxWidth: normalizeWidth(290))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(38))

                if onRetry != nil {
                    // Denemenin SONUCU söylenir. Sessiz buton, butonsuz ekran
                    // kadar kötüdür: kullanıcı bastığında bir şey olduğunu
                    // görmeli.
                    Group {
                        if isRetrying {
                            AuthGuardLine(.guidance, "Checking connection…")
                        } else if retryFailed {
                            AuthGuardLine(
                                .fault,
                                "Still no connection. Check Wi-Fi or mobile data."
                            )
                        }
                    }
                    .frame(maxWidth: normalizeWidth(290))
                    .padding(.top, normalizeHeight(20))
                    .animation(.easeOut(duration: 0.18), value: isRetrying)

                    CustomButton(
                        title: "Try again",
                        bgColor: isRetrying
                            ? .brand.opacity(0.1) : .brandTunes500,
                        textColor: isRetrying
                            ? .colorTextDark.opacity(0.4) : .brandTunes950
                    ) {
                        guard !isRetrying, let onRetry else { return }
                        isRetrying = true
                        retryFailed = false
                        onRetry { didReconnect in
                            isRetrying = false
                            retryFailed = !didReconnect
                        }
                    }
                    .disabled(isRetrying)
                    .frame(maxWidth: normalizeWidth(290))
                    .padding(.top, normalizeHeight(20))
                }
            }
        }
    }
}

#Preview {
    MaintenanceView()
}
