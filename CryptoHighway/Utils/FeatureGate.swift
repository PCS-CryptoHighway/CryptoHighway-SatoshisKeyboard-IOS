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

    /// REWARDS — Profile'daki "Rewards" satırı.
    ///
    /// KAPALI ÇÜNKÜ: ekran HER OYUNCU İÇİN 403 alıyor — yarım değil, ölü.
    /// `RewardService.getCampaigns` `GET /rewards/campaigns` çağırıyor
    /// (`RewardService.swift:53`); sunucudaki rota ADMIN kapılı:
    /// `reward.campaign.route.ts:129` →
    /// `requirePermission('reward/campaign/READ', ['ADMIN'])`.
    /// Ve o yetki HİÇ VAR OLMADI: `role.seed.json` yalnız `SUPER_ADMIN` ve
    /// `USER` tanımlıyor — `ADMIN` diye bir rol yok; `permission.seed.json`'da
    /// `reward` geçen tek satır yok. Yani izin hiçbir role bağlı değil ve
    /// sıradan oyuncu token'ı yapısal olarak 403 alıyor
    /// (`permission.service.ts:98`). Oyuncunun gördüğü: boş durum + kırmızı
    /// "You don't have permission to perform this action".
    ///
    /// AÇILIR: rotaya oyuncuya açık bir okuma ucu verildiğinde — ya
    /// `requirePermission` kaldırılıp `auth` yeterli sayılır, ya da
    /// `reward/campaign/READ` izni `USER` rolüne seed'lenir. Tek satır: `true`.
    static let rewardsSurfaceEnabled = false

    /// EMİR TP/SL — `OrdersCard`taki "Add TP/SL" butonu.
    ///
    /// KAPALI ÇÜNKÜ: açtığı form baştan sona kapalı. `TpSlSheet` içinde Take
    /// Profit (:60), Stop Loss (:80) ve Save (:164) üçü de `.disabled(true)`;
    /// dosyanın kendi başlığı gerekçeyi yazıyor — backend `editOrder` gövdeyi
    /// HİÇ okumuyor ve `Deployment` modelinde TP/SL kolonu yok, yani form
    /// "kaydet" deyip 200 alıyor ve hiçbir şey yazılmıyordu.
    /// Eylem vaat eden bir butonun kullanılamaz bir hedefe açılması
    /// Apple 4.2 sınıfıdır.
    ///
    /// AÇILIR: `Deployment`a TP/SL kolonları eklenip `editOrder` gövdeyi
    /// okuduğunda ve `TpSlSheet`teki üç `.disabled(true)` kalktığında.
    static let orderTpSlEnabled = false
}
