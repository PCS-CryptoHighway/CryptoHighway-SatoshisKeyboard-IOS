//
//  SKCoinMetin.swift
//  CryptoHighway · Satoshi's Keyboard · `SKCoin.strings` METİN KAPISI (E-3/COINS)
//
//  Kendi tablosu, kendi EN yedeği (emsal `SKM4Metin`). `AppLocale.t` bu
//  tabloyu OKUMAZ — yalnız `Localizable`a bakar; bu kapı uygulama dilinin
//  bundle'ından `SKCoin` tablosunu çözer. Aynalı `sk.*` anahtarları burada
//  DEĞİL (onların evi Server; `ayna.py --i18n`).
//
//  EN KANONİK GÖVDE — `en.lproj/SKCoin.strings` ile BİREBİR (`sk_coins_guard` K6).
//

import Foundation

enum SKCoinMetin {
    static let tablo = "SKCoin"

    static let enYedek: [String: String] = [
        "coin.yukleniyor": "Reading coin markets…",
        "coin.cevrimdisi": "Coin markets need the game server.",
        "coin.elde": "HOLDING",
        "coin.elde.kullanilabilir": "%@ free",
        "coin.defter": "BOOK",
        "coin.defter.bos": "No offers yet.",
        "coin.defter.alis": "bid %@",
        "coin.defter.satis": "ask %@",
        "coin.defter.emir": "%d open",
        "coin.kasa.ad": "LIVE PRICE DESK",
        "coin.kasa.kapali": "The live price desk is closed.",
        "coin.kasa.cevrimdisi": "The live price desk needs the game server.",
        "coin.kasa.al": "BUY",
        "coin.kasa.sat": "SELL",
        "coin.kasa.canliFiyattan": "at the live price",
        "coin.kasa.defter.baslik": "LIVE PRICE DESK · YOUR TRADES",
        "coin.kasa.defter.bos": "No trades yet.",
        "coin.kasa.defter.devam": "Older trades ›",
        "coin.kasa.satir.alis": "BUY %1$@ %2$@",
        "coin.kasa.satir.satis": "SELL %1$@ %2$@",
        "coin.kasa.satir.fiyat": "at %@",
        "coin.kasa.suruyor": "FILLING…",
        "coin.kasa.gozden": "REVIEW",
        "coin.kasa.onay.al": "Buy",
        "coin.kasa.onay.sat": "Sell",
        "coin.kasa.onay.vazgec": "Cancel",
        "coin.kasa.onay.baslik.al": "Buy %1$@ %2$@ at the live price?",
        "coin.kasa.onay.baslik.sat": "Sell %1$@ %2$@ at the live price?",
        "coin.kasa.onay.mesaj.al": "About %1$@ including the %2$@ fee. The fill uses the price at the moment you confirm.",
        "coin.kasa.onay.mesaj.sat": "About %1$@ after the %2$@ fee. The fill uses the price at the moment you confirm.",
        "coin.kasa.canliFiyat": "LIVE PRICE",
        "coin.kasa.adet": "AMOUNT",
        "coin.kasa.ipucu": "step %1$@ · minimum %2$@",
        "coin.kasa.deger": "VALUE",
        "coin.kasa.ucret": "FEE · 0.1%%",
        "coin.kasa.odersin": "YOU PAY",
        "coin.kasa.alirsin": "YOU RECEIVE",
        "coin.kasa.bakiye": "BALANCE",
        "coin.kasa.makbuz.alis": "PAID %1$@ · FEE %2$@",
        "coin.kasa.makbuz.satis": "RECEIVED %1$@ · FEE %2$@",
        "coin.kasa.hata.fiyat": "No live price right now; nothing is filled.",
        "coin.kasa.hata.ray": "This coin is not open on the COINS rail.",
        "coin.kasa.hata.bakiye": "Not enough VIRTUAL $.",
        "coin.kasa.hata.coin": "You don't hold that much of this coin.",
        "coin.kasa.hata.tavan": "Too large for one holding.",
        "coin.kasa.hata.anahtar": "This trade was sent with other numbers; review it again.",
        "coin.kasa.hata.asgari": "Below the minimum trade value.",
        "coin.kasa.hata.adimAlti": "Below the smallest amount (one step).",
        "coin.kasa.hata.adimDisi": "The amount must be a whole number of steps.",
        "coin.kasa.hata.bicim": "Enter an amount like 0.5.",
        "coin.kasa.hata.ag": "Could not reach the server; try again, you won't pay twice.",
        "caravan.resmi.adet": "QUANTITY",
        "caravan.resmi.toplam": "TOTAL",
        "caravan.resmi.hat.ekipman": "EQUIPMENT",
        "caravan.resmi.hat.doktrin": "DOCTRINE",
        "caravan.resmi.azami": "Up to %dx per purchase.",
        "caravan.resmi.onay.baslik": "Buy %1$@ %2$dx?",
        "caravan.resmi.onay.mesaj": "%1$@ gold from your %2$@ gold.",
        "caravan.resmi.onay.al": "Buy",
        "caravan.resmi.onay.vazgec": "Cancel",
        "caravan.resmi.makbuz": "-%1$@ GOLD · %2$@",
        "caravan.resmi.hata.gold": "Not enough gold.",
        "caravan.resmi.hata.adet": "That quantity is not allowed.",
        "caravan.resmi.hata.yok": "The official shelf no longer sells this item.",
        "caravan.resmi.hata.anahtar": "This purchase was sent with another choice; try again.",
        "caravan.resmi.hata.ag": "Could not reach the server; try again, you won't pay twice.",
        "caravan.resmi.eksik.adsiz": "%d more catalog items are not in the game yet.",
    ]

    static func t(_ key: String) -> String {
        SKM4Metin.coz(key, tablo: tablo, yedek: enYedek)
    }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }

    /// Argümansız ama `%%` kaçışı taşıyan dize ("FEE · 0.1%%") — biçimden geçer.
    static func bicimli(_ key: String) -> String {
        String(format: t(key), arguments: [])
    }
}
