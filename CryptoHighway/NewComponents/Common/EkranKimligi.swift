//
//  EkranKimligi.swift
//  CryptoHighway
//
//  MÜHÜR 2026-08-30 — EKRAN KİMLİĞİ, DOKUNUŞA DOKUNMADAN.
//
//  🔴 NİYE BÖYLE (pahalı ders): bir ekranı testlerin tanıması için köküne
//  `.accessibilityElement(children: .contain)` koymak, o ekranın BÜTÜN
//  tuşlarını sağırlaştırıyor — tuşlar çiziliyor, dokunuş kökte kalıyor,
//  eylem hiç koşmuyor. Kanıt (EV): kapsayıcı varken kapı `TAP=0`,
//  kaldırılınca `TAP=1 EV=1`.
//  Kapsayıcı OLMADAN salt `.accessibilityIdentifier` koymak ise kimliği
//  BÜTÜN çocuklara yayıp onların kendi kimliklerini eziyor.
//
//  Çözüm ikisini birden kapatır: kimlik, hiçbir şeyi SARMAYAN 1×1 saydam bir
//  işarette yaşar. Ekran testlerce tanınır, dokunuş yolu tamamen serbest kalır.
//
//  Kullanım:  SomeView().ekranKimligi("oda.root")
//

import SwiftUI

extension View {
    /// Ekrana, dokunuş yolunu HİÇ değiştirmeyen görünmez bir kimlik işareti takar.
    func ekranKimligi(_ ad: String) -> some View {
        overlay(alignment: .topLeading) {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityIdentifier(ad)
                .accessibilityLabel(Text(verbatim: ad))
        }
    }
}
