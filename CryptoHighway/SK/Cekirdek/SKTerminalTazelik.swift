//
//  SKTerminalTazelik.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · terminal besleme tazeliği (M1-D I-a)
//
//  ═══ OFFLINE SÖZLEŞMESİ — İKİ TARAF TEK SAYI (mimari notu §4.5) ══════════
//  Sunucu para yolu tik yaşı ≤ 5 s ister (`TAZE_MS`, strike ile aynı);
//  istemci rozeti de AYNI 5 s'de OFFLINE der. Prototipin `STALE_MS` = 15 s'i
//  terminalde DÜŞER: oyuncu "LIVE" görürken sunucu 409 dönmesin.
//
//  ⚠ Uyanış (`SKBeslemeTazeligi`, 15 s) prototipe çivilidir (`sk_cekirdek`
//    çıpası) ve DOKUNULMADI; o ekranda para yolu yok. Terminal için sayı
//    burada, tek yerde.
//
//  ═══ CONNECTING (not §9 D8) ═══════════════════════════════════════════════
//  Soket bağlanıyor ve ilk fiyat henüz yok → en çok 8 s CONNECTING
//  ("Connecting to live prices · up to 8 s"); 8 s dolunca OFFLINE — bekleme
//  cümlesi tuttuğu sözü aşmaz.
//
//  ═══ SON İŞLEM ≠ OFFLINE (X135, 564 canlı ölçümü 11-12) ═════════════════
//  Sunucu akışa yalnız İŞLEM OLAN sembolü yazar (500 ms flush). SOL'de son
//  60 sn'de 28 tik: 5 sn'lik doğal sessizlik soket bağlıyken grafikte
//  "OFFLINE · last seen …" yazdırıyordu. OFFLINE yalnız gerçek bağlantı
//  kaybıdır: adres yok · soket kapalı · sunucunun BÜTÜN fiyat akışı (herhangi
//  bir sembol) `tazeMs`ten uzun sessiz — sunucunun kendi sessizlik bekçisi
//  (`binance.service` `wsSessizMi`) soketi aynı 5 sn'de düşürür, iki taraf
//  tek sayı. Akış canlı ama BU sembolün son işlemi `tazeMs`ten eski →
//  `.sonIslem` ("LAST TRADE"): LIVE değil (para yolu kapalı, sunucu aynı
//  5 sn'de 409), OFFLINE da değil.
//

import Foundation

public enum SKTerminalTazelik {
    /// Sunucuyla aynı sayı (`TAZE_MS`).
    public static let tazeMs = 5_000
    /// İlk fiyat için beklenen en uzun süre.
    public static let baglanmaMs = 8_000
    /// Rozetin yaş denetimi kadansı (saniye kadansı; kare değil).
    public static let denetimMs = 1_000

    /// Son tikin yaşı `tazeMs`i AŞTIYSA bayat (sınır dahil taze).
    public static func bayat(yasMs: Int) -> Bool { yasMs > tazeMs }

    /// Bağlanma süresi `baglanmaMs`i AŞTIYSA artık CONNECTING değil OFFLINE.
    public static func baglanmaDoldu(gecenMs: Int) -> Bool { gecenMs > baglanmaMs }

    /// Terminal okumasının dört hâli (`SKTerminalBesleme.durum` eşler).
    public enum Hal: Equatable { case canli, baglaniyor, sonIslem, cevrimdisi }

    /// Sunucunun fiyat akışı canlı mı: herhangi bir sembolden son mesajın yaşı
    /// `tazeMs`i AŞMADIYSA (sınır dahil canlı). Hiç mesaj yok → canlı değil.
    public static func akisCanli(akisYasiMs: Int?) -> Bool {
        guard let y = akisYasiMs else { return false }
        return y <= tazeMs
    }

    /// Saf hâl hesabı. `sonTikYasiMs`: bu sembolün son tikinin yaşı (`nil` = bu
    /// sembolden fiyat yok) · `akisYasiMs`: herhangi bir sembolden son mesajın yaşı.
    public static func hal(adresVar: Bool, soketBagli: Bool, soketBaglaniyor: Bool,
                           sonTikYasiMs: Int?, akisYasiMs: Int?, baglanmaSuresiMs: Int?) -> Hal {
        guard adresVar, soketBagli || soketBaglaniyor else { return .cevrimdisi }
        // Akış nabzı yalnız bağlı sokette sayılır: bağlanırken eski mesaj canlılık değildir.
        let akis = soketBagli && akisCanli(akisYasiMs: akisYasiMs)
        if let yas = sonTikYasiMs {
            if !bayat(yasMs: yas) { return .canli }
            return akis ? .sonIslem : .cevrimdisi
        }
        if let g = baglanmaSuresiMs, baglanmaDoldu(gecenMs: g) { return akis ? .sonIslem : .cevrimdisi }
        return .baglaniyor
    }

    /// KARAR 169 (#136): kilit cümlesi «son işlem» mi. Yalnız akış canlıyken sembol sessizse (`.sonIslem`) ve ekranın
    /// kendi verisi (önizleme) sağlamsa evet; gerçek kopmada ya da veri eksikken eski OFFLINE sözü kalır. Kilit aynı,
    /// yalnız söz doğru olur.
    public static func kilitSonIslem(durumSonIslem: Bool, veriTamam: Bool) -> Bool {
        durumSonIslem && veriTamam
    }
}
