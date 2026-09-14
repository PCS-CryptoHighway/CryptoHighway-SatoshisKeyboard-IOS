//
//  KuculenSekmeCubugu.swift
//  CryptoHighway
//
//  KAYDIRINCA KÜÇÜLEN SEKME ÇUBUĞU — platformun kendi davranışı (2026-09-15)
//  ========================================================================
//
//  Reader: *"bu zaten iPhone'da her uygulamada böyle kayınca küçülüyor,
//  bence SwiftUI'ın bir standardı; bir tek biz eklemeyi unutmuşuz gibi
//  hissettiriyor."*
//
//  Haklıydı. Bu davranış sistemin `TabView`inde VAR ve tek satırla açılır.
//  Elle bir kaydırma kanalı kurmak (ofset okuma + eşik + kendi animasyonu)
//  sistemin zaten yaptığı işi İKİNCİ KEZ yazmak olurdu — ve o kopya, iOS
//  her sürümde davranışı inceltirken geride kalırdı.
//
//  ⚠ Sürüm kapısı: deponun tabanı iOS 17.6; bu API daha yeni. Eski sürümde
//    çubuk bugünkü gibi sabit kalır. KAYIP YOK, yalnız kazanç yok —
//    davranış "varsa aç", "yoksa taklit et" değil.
//
import SwiftUI

struct KuculenSekmeCubugu: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}
