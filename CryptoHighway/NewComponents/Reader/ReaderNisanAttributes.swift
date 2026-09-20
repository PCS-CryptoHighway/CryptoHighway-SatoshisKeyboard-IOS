//
//  ReaderNisanAttributes.swift
//  CryptoHighway
//
//  K47 — ISLAND NİŞANI ortak sözleşmesi (yönetmen onayı K41, emir K47).
//  Uygulama ile ada-yüzü (ReaderNisani extension'ı) arasındaki tek ortak
//  tip: ada CANLI SENSÖR DİNLEYEMEZ (K40 acımasız sınırı) — bu yüzden
//  taşınan şey bakış değil, HÂL'dir. İKİ hedefte birden derlenir.
//

import ActivityKit

struct ReaderNisanAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// 0 = AÇIK (günün eğitimi tamam — göz tam parlak)
        /// 1 = YARI (eğitim bekliyor — göz kısık, loş)
        /// 2 = SOĞUK (zincir kırık — buz tonu)
        var mod: Int
        /// Zincir günü — adada sayı olarak durur.
        var streak: Int
    }
}
