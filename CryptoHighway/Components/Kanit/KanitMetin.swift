//
//  KanitMetin.swift
//  CryptoHighway
//
//  KANIT KOZMETİKLERİNİN METİN KAPISI — kendi tablosu, kendi yedeği.
//
//  ═══ NİYE AYRI TABLO — KARDEŞ HATTIN ÖLÇTÜĞÜ ÇAKIŞMA ═════════════════════
//  `SicilMetin.swift` künyesi: 2026-09-10'da 26 anahtar `Localizable.strings`e
//  eklendi, dakikalar içinde paralel bir oturum iki dosyayı da baştan yazdı
//  ve blok İZ BIRAKMADAN kayboldu. Bu tur `Localizable.strings` yine başka
//  bir hattın elinde (mtime 22:06/22:11, ölçüm 23:05). Aynı dosyada kapışmak
//  kaybedeni sessiz yapar — ekranda `kanit.title` yazardı ve kimse bir hata
//  görmezdi. Karar aynı: bu yüzey KENDİ tablosunu taşır (`Kanit.strings`).
//  Kural değişmedi — gerçek `.strings`, gerçek EN↔TR paritesi, nöbetle.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a hiç ulaşmazsa ekranda anahtar
//  adı değil DOĞRU İNGİLİZCE görünür ([[feedback_vakum_basari]]). Nöbet Y9
//  `enYedek` ile `en.lproj/Kanit.strings` arasında anahtar VE değer farkı
//  bulursa kırmızı yanar; bir gün biri yalnız birini düzeltirse o gün
//  öğrenilir.
//
//  ═══ DİL SINIFI ═══════════════════════════════════════════════════════════
//  · `kanit.mantra` DOKTRİN DAMGASIDIR — TR tablosunda da EN kalır ([K]).
//  · Raf adları (GILT GROUND · PERIOD SEAL · REFORGE MARK) ANLATIR ⇒ çevrilir.
//  · Kanal satırları içindeki özel adlar (QUANTUM REFORGE · OMEGATSU ·
//    LASER FOCUS AGAIN) [K] kalır; cümlenin geri kalanı çevrilir.
//  · Fiyat / satın alma / paket / geri sayım / "son şans" dili bu tabloda
//    SIFIRDIR — nöbet Y4 ve Y5 tarar.
//
import Foundation

enum KanitMetin {
    static let tablo = "Kanit"

    /// Çoğul metin (`Kanit.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/Kanit.strings` ile BİREBİR aynıdır (Y9).
    static let enYedek: [String: String] = [
        "kanit.title": "PROOF COSMETICS",
        "kanit.row": "Proof Cosmetics",
        "kanit.subtitle": "Three shelves. None for sale. Each fed by a different channel.",
        "kanit.mantra": "NOTHING HERE HAS A PRICE. EVERYTHING HERE HAS A THRESHOLD.",
        "kanit.shelf.gilt": "GILT GROUND",
        "kanit.shelf.seal": "PERIOD SEAL",
        "kanit.shelf.forge": "REFORGE MARK",
        "kanit.rule.gilt": "Twenty-five chains with the line worn. The ground opens under the line and never closes.",
        "kanit.rule.seal": "Be on the board when the period closes. The server dates the seal; nothing else can.",
        "kanit.rule.forge": "Carry one piece to the rung. The frame follows where the piece stands; the proof follows where it came from.",
        "kanit.channel.gilt": "OMEGATSU CHAIN · LINE WORN",
        "kanit.channel.seal": "LEADERBOARD · PERIOD CLOSE",
        "kanit.channel.forge": "QUANTUM REFORGE · TIERED DROP · BOARD REWARD",
        "kanit.count": "%1$d / %2$d EARNED",
        "kanit.state.earned": "EARNED",
        "kanit.forge.rung": "RUNG %d",
        "kanit.cond.forge": "REACH RUNG %d",
        "kanit.cond.forge.paragon": "Ten steps. Every one of them guaranteed.",
        "kanit.cond.seal": "On the board at close",
        "kanit.cond.gilt": "%1$d / %2$d CHAINS · WORN",
        "kanit.cond.gilt.noPiece": "No piece of this line yet",
        "kanit.seal.best": "BEST #%d",
        "kanit.gate.lfa": "OPEN LASER FOCUS AGAIN",
        "kanit.gate.board": "SEE THE BOARD",
        "kanit.gate.forge": "OPEN QUANTUM REFORGE",
        "kanit.record.reading": "READING THE RECORD",
        "kanit.record.silent": "THE RECORD DID NOT ANSWER",
        "kanit.a11y.earned": "%@, earned",
        "kanit.a11y.held": "%@, held, not earned",
        "kanit.a11y.locked": "%@, locked, %@",
        "kanit.a11y.gate.lfa": "Opens Laser Focus Again",
        "kanit.a11y.gate.board": "Opens the leaderboard",
        "kanit.a11y.gate.forge": "Opens Quantum Reforge",
        "kanit.held.count": "%d held",
        "kanit.held.rule": "Held, not earned.",
    ]

    /// Anahtarı UYGULAMA dilinde çözer — `AppLocale.bundle(for:)` zinciri:
    /// cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%d` / `%@`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
