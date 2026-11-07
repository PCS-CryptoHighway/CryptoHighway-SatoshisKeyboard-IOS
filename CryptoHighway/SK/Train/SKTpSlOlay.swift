//
//  SKTpSlOlay.swift
//  CryptoHighway · Satoshi's Keyboard · X56 — tp-sl-tur (P01 · P11) tur olayı: tost (SAF katman)
//
//  Server X56-S (02c05f58): kapanan ya da VOID turun olay cümlesi `gorunurDurum.olay` (`train:p01.olay.*` ·
//  `train:p11.olay.*`; P04 `bolgeler[].olay` rolü, KARAR 61/140). İstemci cümle kurmaz: tost metni sunucunun
//  `CumleSatiri`ndan, i18n aynasıyla (`SKCumleSatiri.metin`). P05 · P12 ve açık turda `olay` null → tost yok.
//
//  KARAR 143 emsali (P04 `SKBolgeSunum`): yalnız TAZE olay — ilk okuma ve arka plandan dönüş izi kurar, tost
//  çıkmaz. Ses tostla AYNI olaydır ama oynatıcının tur sesindedir (`SKDersOynatici.gecisiSoyle`: TP/SL net
//  işaretiyle win/loss · VOID dismiss) → kalıp ses çalmaz (tek olay, tek ses). Hareket kapısı tostun kendisinde
//  (`RDLMotion.akici`: oyuncunun hareket düğmesi · sistem Reduce Motion).
//

import Foundation

enum SKTpSlOlay {
    /// Bir tp-sl turunun olay izi: tur kimliği + sunucunun olay cümlesi (yoksa `nil`).
    struct Iz: Equatable {
        let turId: String
        let olay: SKCumleSatiri?
    }

    /// Seferin tp-sl turlarının izi (sıra korunur). Görünür durumu çözülemeyen turun olayı `nil`.
    static func izler(_ turlar: [SKTrainTurDTO]) -> [Iz] {
        turlar.filter { $0.kalip == .tpSlTur }.map { Iz(turId: $0.id, olay: SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.olay) }
    }

    /// Tostun olayı: önceki izde olayı olmayan (ya da hiç olmayan) ama şimdi olayı dolu SON tur. Önceki iz yoksa
    /// (ilk okuma · arka plandan dönüş · yeni sefer) `nil` — biriken olaylar sessizce izlenir (KARAR 143).
    static func tazeOlay(eski: [Iz]?, yeni: [Iz]) -> Iz? {
        guard let eski else { return nil }
        let onceki = Dictionary(eski.map { ($0.turId, $0.olay != nil) }, uniquingKeysWith: { $1 })
        return yeni.last { $0.olay != nil && onceki[$0.turId] != true }
    }

    /// Tost kimliği: tur + anahtar (aynı tur iki kez tost çıkarmaz; sürenin yeniden sayması kimlik değişince).
    static func tostKimligi(_ iz: Iz) -> String {
        iz.turId + "·" + (iz.olay?.anahtar ?? "")
    }
}
