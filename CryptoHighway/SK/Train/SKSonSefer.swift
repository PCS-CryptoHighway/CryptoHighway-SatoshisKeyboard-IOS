//
//  SKSonSefer.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · oynatıcı açılışı (Brif 537)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oynatıcı açılınca ne gelir — saf karar (SwiftUI'siz; `sk_son_sefer_537_guard`
//  swiftc'de davranışla sınar):
//   · kartta süren sefer (`devam`) → açık sefer (`POST /dersler/:id/sefer`, idempotent)
//   · kart `bitti` → SON BİTEN seferin karnesi + defteri (`GET /ilerleme` → kimlik →
//     `GET /sefer/:id`); altında YENİ SEFER (KARAR 139 `yeniSeferAcilis` kuralı aynen)
//   · öteki (`acik` · `kilitli`) → START
//  Sefer ekrandayken bitince karne zaten görünür; bu katman uygulama kapalıyken ya da
//  başka ekrandayken biten seferi geri getirir (ölçüm 10-30: P01 · P03 karnesi kayboluyordu).
//
//  «Son» = Server'ın `yeniSeferAcilis` seçimiyle aynı (`tur.service › seferAc`):
//  dersin ACIK olmayan seferleri, `bitti` azalan, `bitti` yoksa en sona. Eşitlikte liste
//  sırası (Server `/ilerleme` `acildi` azalan → yeni açılan önde). İstemci hesap yapmaz:
//  yalnız sunucunun alanlarını sıralar.
//

import Foundation

enum SKOynaticiAcilisi: Equatable {
    case acikSefer
    case sonBitenSefer
    case baslat
}

enum SKSonSefer {
    /// Kartın oyuncu durumuna göre açılış. Ekranda sefer zaten varsa açılış yok (tazeleme).
    static func acilis(_ durum: SKTrainOyuncuDurumu, seferVar: Bool) -> SKOynaticiAcilisi? {
        guard !seferVar else { return nil }
        switch durum {
        case .devam: return .acikSefer
        case .bitti: return .sonBitenSefer
        case .acik, .kilitli, .bilinmeyen: return .baslat
        }
    }

    /// Dersin son biten seferinin kimliği; yoksa `nil`. `an` = Server ISO anı çözücüsü (`SKM3Istemci.an`).
    static func kimlik(_ seferler: [SKTrainIlerlemeDTO.Sefer], dersId: String,
                       an: (String?) -> Date?) -> String? {
        var secilen: (id: String, bitti: Date?)?
        for s in seferler where s.dersId == dersId && s.durum != .acik {
            let b = an(s.bitti)
            guard let o = secilen else { secilen = (s.id, b); continue }
            // Yalnız kesin büyük `bitti` öne geçer; `bitti` yoksa en sonda (Server `nulls: 'last'`).
            if let b, o.bitti.map({ b > $0 }) ?? true { secilen = (s.id, b) }
        }
        return secilen?.id
    }
}
