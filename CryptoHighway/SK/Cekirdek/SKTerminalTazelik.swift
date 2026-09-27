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
}
