//
//  MaintenanceView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 14.11.2025.
//

import SwiftUI

struct MaintenanceView: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    // KALDIRILDI (denetim bulgusu 2026-08-05): `@EnvironmentObject var router:
    // MainFlowRouter` burada TEK BİR KEZ bile okunmuyordu, üstelik
    // AppCoordinator bu view'ı router VERMEDEN kuruyor. SwiftUI okunmayan
    // environment nesnesini tolere eder, ama ileride birinin `router`a
    // dokunması anında çökme demekti — hem de tam çevrimdışı ekranda.

    var title: String = "System Maintenance"
    var description: String =
        "We're performing scheduled maintenance to improve the platform. We'll be back shortly."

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
            Color.rdlZemin
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 🔴 İKİNCİ YABANCI CİSİM (2026-09-14 · piksel taraması):
                // Burada `Image("equipment")` duruyordu — gradyanlı, parlak,
                // gölgeli bir stok alet-kutusu ikonu (1272 ayrı ton · %19,5
                // yarı-saydam kenar · %78 doygunluk). Oyun düz ve koyu.
                // Bakım ekranı oyuncunun GÖRDÜĞÜ bir yüzeydir: kapı kapalıyken
                // bile oyunun kendi sesiyle konuşmalıdır.
                //
                // ⚠ Görsel SİLİNMEDİ (21.137), yalnız ekrandan çıktı.
                //   Yerine `gift-box` turunda kurulan AYNI reçete: oyunun
                //   kabı (yarıçap 24 — K1 alfabesinde) + tek glif + marka
                //   aksanı; `glifOlcekli` metin boyuna duyarlı.
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(24))
                        .fill(Color.brandCyan.opacity(0.10))
                    RoundedRectangle(cornerRadius: normalize(24))
                        .strokeBorder(Color.brandCyan.opacity(0.35), lineWidth: 1)
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.glifOlcekli(normalize(40), relativeTo: .largeTitle,
                                           weight: .semibold))
                        .foregroundStyle(Color.brandCyan)
                }
                .frame(width: normalizeWidth(104), height: normalizeWidth(104))

                Text(LocalizedStringKey(title))
                    .font(.inter(normalize(24), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(64))

                Text(LocalizedStringKey(description))
                    .font(.inter(normalize(16), weight: .regular))
                    .frame(maxWidth: normalizeWidth(290))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(40))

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
                        title: AppLocale.t("common.tryAgain"),
                        bgColor: isRetrying
                            ? Color.rdlVurgu.opacity(0.1) : .brandTunes500,
                        textColor: isRetrying
                            ? Color.rdlMetin.opacity(0.4) : .brandTunes950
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
