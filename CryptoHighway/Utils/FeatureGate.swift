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
    /// ✅ **AÇILDI (2026-08-27) — ve mührün kendi koşulu karşılandı.**
    ///
    /// Mühür şunu diyordu: *"AÇILIR: `FriendsService`e istek gönderme ucu ve
    /// onu çağıran bir arayüz eklendiğinde."* İkisi de indi:
    ///   · `FriendsService.sendFriendRequest(username:bearerToken:)`
    ///     → `POST /friends/requests` (sunucu **username** bekliyor, id değil)
    ///   · `FriendsViewModel.sendFriendRequest(username:)`
    ///   · `Friends.swift § oyuncuEkleBlogu` — kullanıcı adı alanı + gönder
    ///
    /// 🪞 **VE KAPALI OLAN ŞEY BİR ÖZELLİK DEĞİL, ZİNCİRİN İLK HALKASIYDI:**
    /// ekran 247 satırdı ve TAMDI (iki sekme · sayfalama · retry · kabul/ret),
    /// servis 5 uçtan 4'ünü taşıyordu, ViewModel eksiksizdi. Hepsi **asla
    /// dolmayacak bir listeyi** besliyordu. Eksik olan tek fonksiyondu.
    ///
    /// ⚠ Boş durum metinleri AYNI TURDA düzeltildi: *"göndermek uygulamada
    /// yok"* cümlesi gönderme yolu inince **yalana** dönerdi
    /// ([[feedback_language_tone]]: tutulmayan vaat kadar, geçersiz kalan
    /// gerekçe de yanlıştır).
    ///
    /// 🔓 GERİ KAPANIRSA ÖN KOŞUL: gönderme yolu sökülürse metinler de eski
    /// dürüst hâllerine döner — biri diğeri olmadan değişmez.
    static let friendsSurfaceEnabled = true

    /// CLASH — rekabetçi kart maçı (M4f, 2026-08-27).
    ///
    /// 🔒 **KAPALI ÇÜNKÜ SUNUCU BAYRAĞI KAPALI** (`CLASH_ENABLED`, prod'da
    /// `false`) ve deponun kuralı nettir: *açılmamış sistem yüzey olamaz*
    /// (`a5b1ad2` emsali). Kapalı bir sistemin girişi ekranda dursaydı oyuncu
    /// gidemeyeceği bir yere davet edilirdi — uçlar 404 döner, ekran boş
    /// kalırdı; App Review içinse bu bir soru işaretidir.
    ///
    /// ⚠ VE BU KAPI BİR "YARIM İŞ" MÜHRÜ DEĞİL: mod artık TAM — motor ·
    /// yetenekler · alan etkileri · eşleştirme · canlı kanal · bu istemci.
    /// Eksik olan tek şey Reader'ın bayrak kararı.
    ///
    /// 🔓 AÇILIR: `CLASH_ENABLED` prod'da açıldığında (`READER_RUNBOOK §4n`
    /// reçetesi) — sunucu bayrağı açıkken bu sabit de `true` yapılır. Sıra
    /// ihlal edilemez: istemci önce açılırsa oyuncu 404 alan bir menü görür.
    /// ✅ **AÇILDI (2026-08-28) — ve SIRA İHLAL EDİLMEDİ.**
    /// Mührün kendi koşulu: *"sunucu bayrağı açıkken bu sabit de `true`
    /// yapılır; istemci önce açılırsa oyuncu 404 alan bir menü görür."*
    /// Ölçüldü: prod `CLASH_ENABLED` **enabled=true · %100 · 29/29
    /// doğrulanmış kullanıcıda AÇIK** — sunucu ÖNCE açıldı, sonra bu satır.
    /// The Reader kararı (2026-08-28): *"doğrudan herkese aç."*
    ///
    /// 🔴 SABİT DEĞİL, UZAK BAYRAK (19.7, 2026-09-10). Bu satır bir SABİTTİ ve
    /// "sunucu bayrağı açıkken true yapılır" sözü bir YORUMDA yaşıyordu. Kardeşi
    /// `riftSurfaceEnabled`de o söz bozuldu: prod `PHOTON_ENABLED` 2026-09-10'da
    /// **false** ölçüldü, sabit `true` kalmıştı — oyuncu 404 alan bir Rift menüsü
    /// görüyordu. Hatırlamak mekanizma değildir: yüzey artık sunucunun söylediği
    /// bayrağı OKUR (`GET /config/flags`, önbellekli, varsayılan REDDET). Bayrak
    /// sunucuda değişince yüzey yeni build beklemeden onu izler.
    /// Nöbet: `tools/numbers/uzak_bayrak_guard.py`.
    static let clashRemoteFlag = "CLASH_ENABLED"
    /// `@MainActor`: `RemoteConfigManager` ana aktöre bağlı; okuyanlar SwiftUI gövdeleri
    /// (ana aktör). Arşiv 360 bunu yakaladı — `swiftc -parse` yakalayamaz (aktör izolasyonu tip kapısıdır).
    @MainActor static var clashSurfaceEnabled: Bool { RemoteConfigManager.shared.isEnabled(clashRemoteFlag) }

    /// MINERIFT — co-op derinlik koşusu (M5f, 2026-08-28).
    ///
    /// 🔒 **KAPALI ÇÜNKÜ SUNUCU BAYRAĞI KAPALI** (`PHOTON_ENABLED`, prod'da
    /// satır YOK ⇒ varsayılan REDDET). Sıra ihlal edilemez: istemci önce
    /// açılırsa oyuncu 404 alan bir menü görür — Clash'te bu kural birebir
    /// uygulandı ve işe yaradı.
    ///
    /// ⚠ VE MOD ARTIK TAM: oda · davet · gizlilik · madencilik (atomik
    /// bekleme) · derinlik/direnç/anahtar motoru · **rift durumu ucu**
    /// (istemci hiçbir formül taşımaz) · **birinci-taraf yolu** (gizli anahtar
    /// IPA'ya gömülmez) · bu ekran. Eksik olan tek şey bayrak kararı.
    ///
    /// 🔓 AÇILIR: `PHOTON_ENABLED` prod'da açıldığında bu sabit de `true`.
    /// ✅ **AÇILDI (2026-08-28) — ve SIRA İHLAL EDİLMEDİ.**
    /// Prod ölçümü (08-28): `PHOTON_ENABLED` **enabled=true · %100**. Sunucu ÖNCE
    /// açıldı, sonra bu satır. The Reader kararı: *"aç — sonra ölçüp düzelt."*
    ///
    /// 🔴 VE SÖZ BOZULDU (2026-09-10 ölçümü): prod `PHOTON_ENABLED` **enabled=false**,
    /// bu sabit `true` — iki hafta boyunca oyuncu 404 alan bir Rift kartı gördü
    /// (GamesHub `riftCard`). Sabitin sözü yorumdaydı; artık yüzey sunucunun
    /// bayrağını OKUR: sunucu kapatınca kart "dövülüyor" hâline döner, açınca
    /// yeni build beklemeden canlanır. ("aç — sonra ölçüp düzelt" — ölçüldü, düzeldi.)
    static let riftRemoteFlag = "PHOTON_ENABLED"
    @MainActor static var riftSurfaceEnabled: Bool { RemoteConfigManager.shared.isEnabled(riftRemoteFlag) }

    /// TRAIN (TI-0) — Lessons rayının LESSONS · PATHS · MASTERCLASS · PROGRESS kapısı.
    /// Server `SK_TRAIN_ENABLED` kapalı doğar (uçlar 404); kapalıyken çip soluk + neden (plan §4 K-1).
    static let trainRemoteFlag = "SK_TRAIN_ENABLED"
    @MainActor static var trainSurfaceEnabled: Bool { RemoteConfigManager.shared.isEnabled(trainRemoteFlag) }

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
