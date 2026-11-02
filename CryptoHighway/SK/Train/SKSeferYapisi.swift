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
    /// Seferin yapı izi: `[seferDurumu, araKarne?, "<turId>:<turDurumu>:<anlar>", …]` (tur sırası sunucunun sırası).
    /// İniş d1 Z1: tur İÇİNDEKİ anlar da yapıdır — P09 ara karnesinin gelişi (`araKarne` nil → değer) ve turun an sayısı
    /// (`anlar`: P09 okuma sayısı · P06 parça dolumu sayısı; öteki kalıplarda 0). Sayılar (K/Z · mesafe · mark) iz dışında.
    static func iz(durum: String, araKarne: Bool, turlar: [(id: String, durum: String, anlar: Int)]) -> [String] {
        [durum, araKarne ? "araKarne" : "-"] + turlar.map { $0.id + ":" + $0.durum + ":" + String($0.anlar) }
    }

    /// Eski imza (an-içi anlar olmadan) — oynatıcı eşlemesi rebase'de yeni imzaya geçer, sonra kalkar.
    static func iz(durum: String, turlar: [(id: String, durum: String)]) -> [String] {
        iz(durum: durum, araKarne: false, turlar: turlar.map { ($0.id, $0.durum, 0) })
    }

    /// Reveal gerekir mi: eski iz yok (ilk okuma) ya da iz değişti.
    static func degisti(eski: [String]?, yeni: [String]) -> Bool {
        guard let eski else { return true }
        return eski != yeni
    }
}
