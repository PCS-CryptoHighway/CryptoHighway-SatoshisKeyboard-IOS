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
        "uyanis.ai": "I've been asleep since 2009. The market is live. Want to feel it?",
        "uyanis.fiyat.parite": "BTC / USDT",
        "uyanis.istem": "Tap the keyboard",
        "uyanis.rozet.canli": "LIVE",
        "uyanis.rozet.cevrimdisi": "OFFLINE",
        "uyanis.satir1": "> 2009. Satoshi wrote Bitcoin on this keyboard.",
        "uyanis.satir2": "> Then it went dark.",
        "uyanis.serit.baglaniyor": "Connecting",
        "uyanis.serit.canli": "Live data",
        "uyanis.serit.cevrimdisi": "Offline",
        "uyanis.serit.sanal": "Virtual $",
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
        "uyanis.strike.alt": "Virtual money. Real market. No sign-up.",
        "uyanis.strike.long": "Long",
        "uyanis.strike.long.alt": "price goes up",
        "uyanis.strike.short": "Short",
        "uyanis.strike.short.alt": "price goes down",
        "uyanis.strike.bekler": "Keys wait for the live price.",
        "uyanis.strike.kapali": "First strike isn't open yet.",
        "uyanis.strike.hata.fiyat": "No live price right now — the keys wait.",
        "uyanis.strike.hata.acik": "A strike is still running; it closes within 15 seconds.",
        "uyanis.strike.hata.ag": "Couldn't reach the game server.",
        "uyanis.strike.deneme": "Trial Paragon",
        "uyanis.strike.donusum": "Transforming",
        "uyanis.strike.giris": "entry",
        "uyanis.strike.boyut": "size",
        "uyanis.strike.kapat": "Close now",
        "uyanis.strike.kombo": "Combo",
        "uyanis.strike.ucret": "Real costs: %@ per fill · opening paid %@",
        "uyanis.strike.canli.yok": "Price offline — the strike keeps running on the server.",
        "uyanis.strike.kapanmadi": "No price to close at — it closes when the timer ends.",
        "uyanis.sonuc.baslik": "First strike · %@ BTC · %@",
        "uyanis.sonuc.yuzdelik": "You beat %@ of players (last %@ h)",
        "uyanis.sonuc.alan.bos": "No one else has struck in the last %@ h — you're first.",
        "uyanis.sonuc.alan.yok": "No ranking for the last %@ h yet: other strikers come from the game server.",
        "uyanis.sonuc.sanal": "Virtual money — no real money moved.",
        "uyanis.sonuc.duz": "Flat: the price held still.",
        "uyanis.sonuc.void": "No price at the close — no result, no gold. This strike is void.",
        "uyanis.sonuc.gold": "+%@ gold",
        "uyanis.sonuc.rovans": "Revenge?",
        "uyanis.sonuc.tekrar": "Again?",
        "uyanis.sonuc.brut": "Market gave",
        "uyanis.sonuc.maliyet": "Costs",
        "uyanis.sonuc.net": "Net",
        "uyanis.sonuc.hareket": "BTC moved",
        "uyanis.sonuc.basabas": "Break-even move",
        "uyanis.tablo.baslik": "First strike · last %@ h",
        "uyanis.tablo.sen": "YOU",
        "uyanis.tablo.bos": "No other strikes yet.",
        "uyanis.strike.kapaniyor": "Closing…",
        "uyanis.tablo.bos.sebep": "The board fills only with real players' strikes from the last %@ h.",
        "uyanis.tablo.nasil": "How it works",
        "uyanis.strike.ucret.oran": "Fee per fill",
        "uyanis.strike.ucret.acilis": "Opening paid",
        "uyanis.baglanti.baslik": "Keep your gold and trial keyboard",
        "uyanis.baglanti.alt": "Connect in 3 seconds",
        "uyanis.baglanti.gold": "%@ gold waiting",
        "uyanis.baglanti.bagla": "Connect account",
        "uyanis.baglanti.sonra": "Not now",
        "uyanis.cuzdan.kapali": "Account linking isn't open yet.",
        "uyanis.cuzdan.baslik": "Connect your account",
        "uyanis.cuzdan.alt": "Your gold, keyboard and results stay on this account — on every device.",
        "uyanis.cuzdan.apple": "Sign in with Apple",
        "uyanis.cuzdan.google": "Continue with Google",
        "uyanis.cuzdan.hata.iptal": "Sign-in was cancelled.",
        "uyanis.cuzdan.hata.baska": "That Apple or Google identity already belongs to another account.",
        "uyanis.cuzdan.hata.kanit": "The server couldn't verify that identity yet.",
        "uyanis.cuzdan.hata.eposta": "This e-mail already belongs to another account.",
        "uyanis.kimlik.bagli": "CONNECTED",
        "uyanis.kimlik.misafir": "GUEST · NOT LINKED",
        "uyanis.kimlik.adsiz": "no handle yet",
        "uyanis.kimlik.gold": "%@ gold on this account",
        "uyanis.kimlik.ai": "The Paragon was on loan for the strike. Reforge your own to keep it.",
        "uyanis.kimlik.klavye": "Satoshi's Keyboard Standard +0",
        "uyanis.kimlik.klavye.alt": "1.0x · 10 levels + transform",
        "uyanis.arcade.baslik": "Arcade · BTC 1-min round",
        "uyanis.arcade.kilitli": "Locked · BTC 1-min round",
        "uyanis.arcade.sonuc": "Round result · BTC 1-min",
        "uyanis.arcade.baslar": "starts in %@",
        "uyanis.arcade.kapanir": "closes in %@",
        "uyanis.arcade.havuz": "pool %@",
        "uyanis.arcade.kat": "%@ if it wins",
        "uyanis.arcade.giris": "entry %@ gold · stake in virtual $",
        "uyanis.arcade.icindesin": "You're in: %@ %@. No cancel after entry.",
        "uyanis.arcade.sec": "Pick a side before the lock.",
        "uyanis.arcade.sensiz": "Round locked without you. Next round in %@.",
        "uyanis.arcade.kilit": "lock",
        "uyanis.arcade.kilitleniyor": "locking…",
        "uyanis.arcade.simdi": "now",
        "uyanis.arcade.sen": "you",
        "uyanis.arcade.kazaniyor": "Winning right now",
        "uyanis.arcade.kaybediyor": "Losing right now",
        "uyanis.arcade.duz": "Level with the lock",
        "uyanis.arcade.seri": "Day %@ · Daily Streak started",
        "uyanis.arcade.gun": "Day %@",
        "uyanis.arcade.ikramiye": "JACKPOT",
        "uyanis.arcade.iade": "Level with the lock: stake returned.",
        "uyanis.arcade.kilitten": "lock %@ → close %@",
        "uyanis.arcade.terminal": "Open the terminal",
        "uyanis.arcade.sonraki": "Next round",
        "uyanis.arcade.kapali": "Arcade rounds aren't open on this server yet.",
        "uyanis.arcade.kapali.alt": "Your first strike and its gold are on your account.",
        "uyanis.arcade.kapali.alt.goldsuz": "Your first strike is on your account.",
        "uyanis.arcade.bekliyor": "Waiting for the server's round…",
        "uyanis.arcade.void": "No price at the close — the round is void, stake returned.",
        "uyanis.arcade.hata.kilit": "The round is already locked.",
        "uyanis.arcade.hata.icinde": "You're already in this round.",
        "uyanis.arcade.hata.gold": "Not enough gold for the entry.",
        "uyanis.arcade.hata.bakiye": "Not enough virtual dollars.",
        "uyanis.ai.cevrimdisi": "I've been asleep since 2009. The market is offline right now. Wait with me.",
        "uyanis.ai.baglaniyor": "I've been asleep since 2009. The market is connecting. Hold on with me.",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Çoğul metin (`SKUyanis.stringsdict`): kural kümesi dizenin geldiği
    /// `.lproj`ten — bundle uygulamanın SEÇİLİ dilidir (`cogul_kapisi` Y5).
    static func cogul(_ key: String, _ n: Int) -> String {
        let sablon = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: nil, table: tablo)
        let metin = String(format: sablon, locale: Locale(identifier: AppLocale.code), n)
        return TurkceSayiEki.ciktiyiDuzelt(metin, sablon: sablon, [n], dil: AppLocale.code)
    }
}
