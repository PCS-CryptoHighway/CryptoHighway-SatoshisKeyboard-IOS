//
//  HuntMetin.swift
//  CryptoHighway
//
//  AV DEFTERİ'NİN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-12).
//
//  ⚠ NİYE AYRI TABLO: `Localizable.strings` bu depoda iki dilde de kardeş
//    hatların elinde ve orada kapışan iki hattan KAYBEDEN SESSİZ oluyor
//    (2026-09-10: 26 anahtar iz bırakmadan kayboldu). Her yüzey kendi
//    tablosunu taşır; bu hattınki `Hunt.strings`.
//
//  ⚠ `AppLocale.t` BU TABLOYU OKUMAZ — yalnız `Localizable`a bakar.
//
//  ⚠ EN YEDEK ELLE YAZILMADI, TABLODAN ÜRETİLDİ: elle yazılan bir kopya bir
//    gün ayrışır ve ayrıştığı gün ekranda hangisinin göründüğü belli olmaz.
//    Yedek bir süs değil bir kapı: tablo bundle'a girmezse (hedef üyeliği
//    kaçarsa) `localizedString` ANAHTARIN KENDİSİNİ döndürür ve ekranda
//    "hunt.title" yazar. Yedek o hâlde bile oyuncuya CÜMLE gösterir.
//
import Foundation

enum HuntMetin {
    static let tablo = "Hunt"

    /// Çoğul metin (`Hunt.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/Hunt.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "hunt.a11y.distance": "To the mark: %@",
        "hunt.a11y.mark": "Mark it. Sets %@ as your mark.",
        "hunt.a11y.unmark": "Drop the mark. Frees the slot; the next mark needs the day's first chain.",
        "hunt.action.mark": "MARK IT",
        "hunt.action.unmark": "Drop the mark",
        "hunt.card.header": "MY MARK",
        "hunt.compass.board": "The daily board pays items to the top %d. Your rank: %d.",
        "hunt.compass.drop": "Drops from Omegatsu chains. Chains today: %d.",
        "hunt.compass.header": "COMPASS",
        "hunt.compass.listingGone": "That listing is gone. The mark stays on the family.",
        "hunt.compass.noListing": "No listing on the caravan today. The mark stays on the family.",
        "hunt.compass.unranked": "Not on the daily board yet. One clean chain puts you on it.",
        "hunt.distance.header": "TO THE MARK",
        "hunt.distance.inRange": "IN RANGE",
        "hunt.distance.inRange.board": "You are inside the item ranks. The daily board closes at 00:00 UTC.",
        "hunt.distance.inRange.caravan": "Your Virtual $ covers the cheapest listing.",
        "hunt.distance.p1x": "%@",
        "hunt.drill.empty": "The board of quests has not arrived.",
        "hunt.drill.go": "Go",
        "hunt.drill.header": "TODAY'S DRILL",
        "hunt.drill.row": "%@ · %d/%d",
        "hunt.empty.body": "Open the collection, find what you cannot have, and mark it. The hunt keeps one mark at a time.",
        "hunt.empty.cta": "Open the collection",
        "hunt.empty.title": "No mark yet.",
        "hunt.lean.body": "When the board pays you an item, it leans to your mark's family: %@.",
        "hunt.lean.header": "BOARD LEAN",
        "hunt.lean.rule": "Rank, tier and odds do not move. Only the pick inside your tier does.",
        "hunt.mantra.compass": "What you cannot reach is not a prize. It is a direction.",
        "hunt.mantra.mark": "A mark is not a wish. A wish waits. A mark trains.",
        "hunt.notify.inRange.board": "%@ is within reach — you are inside the item ranks of the daily board.",
        "hunt.notify.inRange.caravan": "%@ is within reach — your Virtual $ covers the cheapest listing.",
        "hunt.notify.inRange.title": "IN RANGE",
        "hunt.pack.note": "A purchase. The hunt keeps no count for it.",
        "hunt.right.cta": "Go chain",
        "hunt.right.header": "MARK RIGHT",
        "hunt.right.none": "Not opened. The first Omegatsu chain of the day opens it.",
        "hunt.right.ready": "Ready — the first chain of the day opened it.",
        "hunt.right.used": "Used today. The next first chain opens it again.",
        "hunt.rule.noSale": "Nothing here is for sale — not the mark, not the slot, not the lean.",
        "hunt.slot.base": "MARK",
        "hunt.slot.board": "BOARD MARK",
        "hunt.slot.board.opens": "Opens by finishing a month inside the top %d of the monthly board.",
        "hunt.slot.earned": "EARNED",
        "hunt.slot.open": "OPEN",
        "hunt.slot.streak": "STREAK MARK",
        "hunt.slot.streak.opens": "Opens at a %d-day streak.",
        "hunt.slotFull": "One mark at a time. Drop the current mark to set another.",
        "hunt.subtitle": "One mark at a time.",
        "hunt.title": "HUNT LEDGER",
        "hunt.row": "Hunt Ledger",
    ]

    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
