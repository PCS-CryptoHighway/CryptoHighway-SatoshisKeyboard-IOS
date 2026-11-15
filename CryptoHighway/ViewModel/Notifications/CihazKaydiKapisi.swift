//
//  CihazKaydiKapisi.swift
//  CryptoHighway
//
//  X314 (2026-11-15) — cihaz kaydı yarışının saf kapısı.
//
//  Kök (TF 2017 son doğrulama, `TF-2017-kanit/x303-kare/x303-1a-sim-gunlugu.txt`):
//  kök göründüğünde `registerCurrentDevice` APNs token'ı gelmeden çalışırsa FCM
//  token vermez («APNS device token not set … Declining request»), kayıt düşer ve
//  `messaging(_:didReceiveRegistrationToken:)` boş olduğu için o oturumda cihaz
//  hiç kaydolmaz (push gitmez, bildirim dili bayat kalır).
//
//  Onarım: FCM token geldiğinde kayıt BİR KEZ yeniden denenir — yalnız oturum
//  açıkken, izin mantığı aynen (yalnız izinli durumlar), ve aynı hesap + aynı
//  token + aynı dil bu süreçte zaten yazıldıysa ikinci istek atılmaz.
//
//  ⚠ BAĞIMSIZ: yalnız Foundation; `x314_cihaz_kaydi_guard` bu dosyayı tek başına
//    `swiftc` ile derleyip vektörleri koşar.
//

import Foundation

enum CihazKaydiKapisi {
    /// Yazılan kaydın kimliği: hesap · FCM token · push dili. Biri yoksa nil (kayıt denenmez).
    static func anahtar(uid: String?, fcmToken: String?, dil: String) -> String? {
        guard let uid, !uid.isEmpty, let fcmToken, !fcmToken.isEmpty, !dil.isEmpty else { return nil }
        return uid + "|" + fcmToken + "|" + dil
    }

    /// Token geldiğinde yeniden kayıt gerekir mi: anahtar var, izin var, kayıt sürmüyor
    /// ve bu süreçte aynı anahtar henüz yazılmadı.
    static func yenidenDene(anahtar: String?, sonYazilan: String?, izinli: Bool, kayitSuruyor: Bool) -> Bool {
        guard let anahtar, izinli, !kayitSuruyor else { return false }
        return anahtar != sonYazilan
    }

    /// `registerCurrentDevice` isteği atsın mı: aynı anahtar bu süreçte yazıldıysa hayır.
    /// Anahtar kurulamıyorsa (oturum / token yok) bugünkü davranış: istek atılır, sonucu sunucu söyler.
    static func istekGerekli(anahtar: String?, sonYazilan: String?) -> Bool {
        guard let anahtar else { return true }
        return anahtar != sonYazilan
    }
}
