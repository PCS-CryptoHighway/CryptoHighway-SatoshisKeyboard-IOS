//
//  ProvingDususKopru.swift
//  CryptoHighway
//
//  DÜŞÜŞ YARISININ KÖPRÜSÜ — `Position` → `ReckoningRow` (2026-09-12).
//
//  ═══ NİYE AYRI BİR DOSYA ══════════════════════════════════════════════════
//  `ReckoningCore` SAF ve öyle kalmalı: yalnız `Foundation`, ağ yok, model yok.
//  Ama defterin düşüş satırları CANLI `Position` nesnelerinden doğuyor.
//  Dönüşümü çekirdeğin içine koymak onu kirletirdi; ekranın içine koymak
//  sınanamaz yapardı. Köprü ortada durur ve TEK İŞİ vardır: çevirmek.
//
//  ═══ ÇEKİRDEK MÜHÜRLÜ AMA ÖLÜ DEĞİL ═══════════════════════════════════════
//  `ReckoningCore` bugün İKİZ olarak mühürlendi (THE RECKONING, THE PROVING
//  tarafından kapsandı) — ama mühür "bu iş yanlıştı" demez, "bu iş ÖTEKİNİN
//  ADI ALTINDA yaşar" der. Düşüş yarısının ölçümü (kapsam · marj tavanı ·
//  ilan-gerçek mesafesi) orada DOĞRU yapılmış; yeniden yazmak ikinci bir
//  gerçek üretirdi. Bu köprü onu YENİDEN YAZMAZ, ÇAĞIRIR.
//
//  ═══ KAPSAM ÇEKİRDEĞİN ═════════════════════════════════════════════════════
//  Hangi kapanışın bir DÜŞÜŞ sayıldığına `ReckoningOutcome.from(closeReason:)`
//  karar verir: `MANUAL` kapanış bir düşüş DEĞİLDİR ve `nil` döner — kendi
//  elinle kapattığın bir pozisyonu "düşüş" diye yazmak, oyuncuya olmayan bir
//  kayıp göstermek olurdu. Bu köprü o kararı TEKRAR ETMEZ, ona uyar.
//
//  ⚠ SAYI DİZEDEN GELİR VE `Decimal` OLUR, `Double` DEĞİL: fiyat ve marj
//    ondalıklıdır ve `Double` ikili kayan noktadır — kuruş kaybı sessizdir
//    ([[feedback_olcek_sessiz_yuvarlar]]).
//
import Foundation

enum ProvingDususKopru {

    /// Kapanmış pozisyonları defter satırına çevirir.
    ///
    /// ⚠ DÜŞMEYEN SATIR SESSİZCE ATILMAZ, ÇEKİRDEĞİN KARARIYLA atılır:
    ///   `MANUAL` kapanış `outcome == nil` verir ve satır doğmaz. Eksik/ölçüsüz
    ///   alan (fiyat okunamıyor · ilan edilen seviye yok) da satır doğurmaz —
    ///   yarım bir satır, tam bir satır gibi görünürdü.
    static func satirlar(_ pozisyonlar: [Position]) -> [ReckoningRow] {
        pozisyonlar.compactMap { p -> ReckoningRow? in
            guard let outcome = ReckoningOutcome.from(closeReason: p.closeReason) else { return nil }
            guard
                let kapanisTarihi = p.closedAt.flatMap(tarih(_:)),
                let giris = Decimal(string: p.entryPrice),
                // KARAR 162 (a): «closed at» ve Reckoning'in gerçekleşen kapanışı DOLUMDUR
                // (`kapanisFiyati`: `exitPrice`, alan yoksa `closePrice` — eski satırda ikisi eşit).
                let kapanis = p.kapanisFiyati.flatMap({ Decimal(string: $0) }),
                let marj = Decimal(string: p.marginUsd)
            else { return nil }

            // İLAN EDİLEN SEVİYE — hangi kapanışsa ONUN ilan edildiği sayı.
            // Likidasyonda likidasyon fiyatı, stop'ta stop fiyatı. İkisini
            // karıştırmak "sana şu seviye gösterildi" cümlesini yalan yapardı.
            let ilanEdilenHam: String? = (outcome == .stop) ? p.stopLossPrice : p.liquidationPrice
            guard let ilanEdilen = ilanEdilenHam.flatMap({ Decimal(string: $0) }) else { return nil }

            return ReckoningRow(
                id: p.id,
                symbol: p.symbol,
                leverage: p.leverage ?? 1,
                closedAt: kapanisTarihi,
                isLong: (p.direction ?? "LONG").buyukHarf(.kod) != "SHORT",
                entryPrice: giris,
                declaredLevel: ilanEdilen,
                closePrice: kapanis,
                took: marj,
                hasStop: p.stopLossPrice != nil,
                outcome: outcome,
            )
        }
    }

    /// ISO-8601 — sunucunun kesirli saniyeli ve saniyesiz iki biçimi de gelir.
    /// Tek biçim varsaymak, satırların yarısını sessizce düşürürdü.
    private static func tarih(_ ham: String) -> Date? {
        let kesirli = ISO8601DateFormatter()
        kesirli.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = kesirli.date(from: ham) { return d }
        return ISO8601DateFormatter().date(from: ham)
    }
}
