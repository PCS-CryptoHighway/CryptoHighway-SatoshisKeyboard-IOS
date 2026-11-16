//
//  SKPaketMetin.swift
//  CryptoHighway · Satoshi's Keyboard · `SKPaket.strings` METİN KAPISI (KARAR 55)
//
//  Kendi tablosu, kendi EN yedeği (emsal `SKCoinMetin`). PACKS ekranının
//  sunucuda i18n karşılığı OLMAYAN dizeleri burada: KEYS sütunu, hediye
//  paketi, yeni ret kodları. Aynalı `sk.paket.*` anahtarları burada DEĞİL
//  (evleri Server `content/sk/i18n/*/paket.json`; `ayna.py --i18n`).
//
//  ═══ CÜMLE UYDURULMAZ ═════════════════════════════════════════════════════
//  Her EN dize bir Server/prototip kaynağından birebir kopyadır; kaynak
//  `en.lproj/SKPaket.strings` yorumunda dosya:satır ile yazılı. TR'nin
//  sunucuda karşılığı olmayanlar KARAR 23 onayını bekler (yazan onaylamaz).
//
//  EN KANONİK GÖVDE — `en.lproj/SKPaket.strings` ile BİREBİR.
//

import Foundation

enum SKPaketMetin {
    static let tablo = "SKPaket"

    static let enYedek: [String: String] = [
        "paket.hata.keys": "Not enough KEYS for this pack.",
        "paket.hata.keysKapali": "KEYS can't open packs yet.",
        "paket.keys.kaynak.kazanilir": "KEYS are earned only from Ranked ranking at the daily cutoff; they can't be bought.",
        "paket.keys.kaynak.kazanilmaz": "Ranked ranking doesn't pay KEYS yet; KEYS can't be bought.",
        "paket.hata.hediyeKullanildi": "The gift pack is already open.",
        "paket.hata.hediyeKozmetik": "The gift pack is a Cosmetic Pack.",
        "paket.hediye.ac": "OPEN GIFT PACK",
        "paket.hediye.etiket": "GIFT",
        "paket.hediye.onay": "One Cosmetic Pack is free, once per account.",
    ]

    static func t(_ key: String) -> String {
        SKM4Metin.coz(key, tablo: tablo, yedek: enYedek)
    }

    /// KEYS'in kaynağını söyleyen TEK satır (KARAR 55 e–f; rol kuralı: KEYS
    /// harcayan her yüzeyde aynı). Server `sk-forge/engel.rules.ts:125`
    /// `keysKaynakSatiri(keysEarnable)` — iki hâl, `/sk/wallet keysEarnable`.
    static func keysKaynak(kazanilir: Bool) -> String {
        t(kazanilir ? "paket.keys.kaynak.kazanilir" : "paket.keys.kaynak.kazanilmaz")
    }

    /// 409 PACK_CURRENCY_CLOSED'ın tablo kopyası — Server `paket.service.ts:249`
    /// `keysKapali()`: önek + `keysKaynakSatiri(false)`, aynı birleştirme.
    static var keysKapali: String {
        t("paket.hata.keysKapali") + " " + keysKaynak(kazanilir: false)
    }
}
