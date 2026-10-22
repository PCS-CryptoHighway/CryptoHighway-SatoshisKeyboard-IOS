//
//  EsyaAdi.swift
//  CryptoHighway
//
//  KARAR 105 (DERSLER) — eşya adının TEK kaynağı Server kataloğudur (DB
//  `Item.name`). İstemci adı koddan ÜRETMEZ: eskiden paket satırları
//  `ITM_001` → "Itm 001", `REFINEMENT_BOOST_SCROLL` → "Refinement Boost
//  Scroll" uyduruyordu (Denetim 287 §B6). Sunucu adı yoksa kod OLDUĞU GİBİ
//  gösterilir — uydurma ad icat edilmez (`LFAGame.pasifAdi` emsali).
//  Nöbet: `tools/numbers/esya_adi_kaynagi_guard.py`.
//

import Foundation

enum EsyaAdi {
    /// Sunucunun verdiği ad (boş değilse), yoksa ham eşya kodu.
    static func goster(_ ad: String?, kod: String) -> String {
        guard let ad, !ad.trimmingCharacters(in: .whitespaces).isEmpty else { return kod }
        return ad
    }
}

extension RevealableGrantItem {
    /// Paket satırında oyuncunun okuduğu eşya adı: Server `name ?? itemCode`.
    var esyaAdi: String { EsyaAdi.goster(name, kod: itemCode) }
}
