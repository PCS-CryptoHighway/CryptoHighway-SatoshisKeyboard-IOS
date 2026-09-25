//
//  SKUyanisMetin.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C)
//
//  UYANIŞIN METİN KAPISI — kendi tablosu (`SKUyanis.strings`), kendi yedeği.
//  Kanon: `YukMetin` · `FootingMetin` · `TallyMetin`.
//
//  ⚠ AYRI TABLO, BİLEREK (not §9): kabuk dili oturumu `Localizable.strings`e
//    yazıyor; uyanışın satırları orada doğsaydı iki oturum aynı dosyada
//    çakışırdı. TR taslaktır, Reader onayına.
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ: bulamayınca HAM ANAHTARI ekrana basar.
//
import Foundation

enum SKUyanisMetin {
    static let tablo = "SKUyanis"

    /// EN KANONİK GÖVDE — `en.lproj/SKUyanis.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "ayar.gorunum": "Look",
        "esik.altbaslik": "SATOSHI'S KEYBOARD",
        "esik.ayarlar": "Change it any time in Settings.",
        "esik.devam": "Continue",
        "esik.hesap": "I have an account",
        "esik.marka": "CRYPTOHIGHWAY",
        "esik.otomatik": "Auto",
        "esik.otomatik.aciklama": "The theme decides",
        "esik.renkler": "Colors",
        "esik.secici": "Choose your look",
        "esik.slogan": "Live Data · Virtual Money · Real Discipline",
        "esik.tamam": "Done",
        "esik.tema.default": "cryptohighway.app — deep navy, mint LED, amber",
        "esik.tema.dojo": "The LFA set — indigo, cyan, lavender",
        "esik.tema.focus": "Light — black, white and grey",
        "esik.tema.highway": "Night road — deeper navy, amber lane lines, mint headlights",
        "esik.tema.ledger": "Ink black, gilt gold, ivory — the record hall",
        "esik.tema.phosphor": "Green CRT — P1 phosphor on black glass",
        "esik.tema.pro": "CryptoHighway on the App Store today",
        "esik.tema.simple": "Light — mint gain, red loss",
        "esik.tema.v": "Satoshi's Keyboard — the local build",
        "esik.yazi": "Type",
        "esik.yazi.mono": "SF Mono everywhere",
        "esik.yazi.sans": "Inter body · SF Mono labels",
        "esik.yazi.sansall": "Inter everywhere, labels too",
        "uyanis.ai": "I've been asleep since 2009. The market is live. Want to feel it?",
        "uyanis.fiyat.parite": "BTC / USDT",
        "uyanis.istem": "Tap the keyboard",
        "uyanis.rozet.canli": "LIVE",
        "uyanis.rozet.cevrimdisi": "OFFLINE",
        "uyanis.satir1": "> 2009. Satoshi wrote Bitcoin on this keyboard.",
        "uyanis.satir2": "> Then it went dark.",
        "uyanis.serit.baglaniyor": "Connecting",
        "uyanis.strike.alt": "Virtual money. Real market. No sign-up.",
        "uyanis.strike.bekler": "Keys wait for the live price.",
        "uyanis.strike.kapali": "First strike isn't open yet.",
        "uyanis.strike.long": "Long",
        "uyanis.strike.long.alt": "price goes up",
        "uyanis.strike.short": "Short",
        "uyanis.strike.short.alt": "price goes down",
        "uyanis.serit.canli": "Live data",
        "uyanis.serit.cevrimdisi": "Offline",
        "uyanis.serit.sanal": "Virtual $",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }
}
