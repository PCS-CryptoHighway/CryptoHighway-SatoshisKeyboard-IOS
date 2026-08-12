//
//  FeatureGate.swift
//  CryptoHighway
//
//  AÇILMAMIŞ SİSTEM YÜZEY OLAMAZ — tek kapı.
//
//  `a5b1ad2` emsali: kapalı bir sistemin girişi ekranda durursa oyuncu
//  gidemeyeceği bir yere davet edilir; App Review içinse bu bir soru
//  işaretidir. Kapılar SİLMEZ, GİZLER — kod, servis ve rota yerinde kalır
//  ([[feedback-transform-dont-delete]]).
//
//  Buradaki her bayrağın yanında NEDEN kapalı olduğu ve NE OLUNCA açılacağı
//  yazılıdır. Gerekçesiz bayrak eklenmez.
//

import Foundation

enum FeatureGate {

    /// FRIENDS — Profile'daki bölüm + "See all" girişi.
    ///
    /// KAPALI ÇÜNKÜ: istemcide arkadaşlık isteği GÖNDEREN bir yol yok.
    /// `FriendsService` yalnız listeler (`GET /friends`), kabul ve reddeder.
    /// `POST /friends/requests` sunucuda çalışıyor ama iOS'ta çağıranı YOK →
    /// kimse istek gönderemez → kimse alamaz → liste yapısal olarak asla
    /// dolamaz. Boş durum metni bugün dürüst ("göndermek uygulamada yok")
    /// ama dürüst bir boşluk yine de bir boşluktur.
    ///
    /// AÇILIR: `FriendsService`e istek gönderme ucu ve onu çağıran bir arayüz
    /// (kullanıcı arama / davet) eklendiğinde. Tek satır: `true`.
    static let friendsSurfaceEnabled = false
}
