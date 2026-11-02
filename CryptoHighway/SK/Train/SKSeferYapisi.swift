//
//  SKSeferYapisi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · oynatıcı tazelemesinde «yapı değişti mi» (554 K1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKDersOynaticiDurumu.tazele` her `GET /sefer` cevabını `RDLMotion.reveal` ile yazıyordu. P08'de bu cevap
//  SANİYEDE BİR gelir (`gorunurDurum`: mark · K/Z · mesafe) ve her seferinde 0,22 sn animasyonlu bir transaction +
//  120 Hz pompası bütün oynatıcı ağacını (kart · şerit · grafik · kalıp · karne · defter) animasyonlu güncelliyordu —
//  ölçüldü (554, Time Profiler, sim): ViewGraphDisplayLink 15–20 ms/s, P07'de 0,6.
//
//  Reveal «tur kapanışı → karnenin gelişi TEK geçiş» içindir (oynatıcı başlığı). Bu katman seferin YAPI izini çıkarır:
//  sefer durumu + her turun (kimlik · durum). İz değişince (tur kapandı · yeni tur açıldı · tur VOID/kaçırıldı · sefer
//  bitti/iflas) reveal; yalnız sayılar değiştiyse (saf veri tazelemesi) animasyonsuz yazım. İlk okumada (eski iz yok)
//  reveal aynen.
//
//  Saf (yalnız Foundation; `sk_sefer_yapisi_554_guard` swiftc'de davranışla sınar). Hesap yok: alanlar sunucunun.
//

import Foundation

enum SKSeferYapisi {
    /// Seferin yapı izi: `[seferDurumu, "<turId>:<turDurumu>", …]` (tur sırası sunucunun sırası).
    static func iz(durum: String, turlar: [(id: String, durum: String)]) -> [String] {
        [durum] + turlar.map { $0.id + ":" + $0.durum }
    }

    /// Reveal gerekir mi: eski iz yok (ilk okuma) ya da iz değişti.
    static func degisti(eski: [String]?, yeni: [String]) -> Bool {
        guard let eski else { return true }
        return eski != yeni
    }
}
