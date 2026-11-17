//
//  TallyMetin.swift
//  CryptoHighway
//
//  THE TALLY'NİN METİN KAPISI — kendi tablosu, kendi yedeği (2026-09-10).
//
//  ═══ NİYE AYRI TABLO ══════════════════════════════════════════════════════
//  `Localizable.strings` iki dilde de BAŞKA hatların elinde (git status ` M`,
//  aynı akşam). Kardeş hatlar aynı dosyada kapışınca kaybeden SESSİZ oldu:
//  `SicilMetin.swift` künyesi 26 anahtarın iz bırakmadan kaybolduğunu ölçtü;
//  `KanitMetin.swift` aynı gerekçeyle kendi tablosuna çekildi. Bu yüzey de
//  KENDİ tablosunu taşır (`Tally.strings`). Kural değişmedi — gerçek
//  `.strings`, gerçek EN↔TR paritesi, nöbetle.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` EN gövdeyi taşır; tablo bundle'a hiç ulaşmazsa ekranda anahtar
//  adı değil DOĞRU İNGİLİZCE görünür. Nöbet Y9 `enYedek` ile
//  `en.lproj/Tally.strings` arasında anahtar VE değer farkı bulursa kırmızı
//  yanar.
//
//  ═══ DİL SINIFI ═══════════════════════════════════════════════════════════
//  · `tally.mantra` DOKTRİN DAMGASIDIR — TR tablosunda da EN kalır ([K]).
//  · Nişan adları KAZANILMIŞ ADDIR — iki dilde de EN ([K], başarım adı
//    kuralıyla aynı sınıf: AchievementsViewModel künyesi). Lore gövdesi
//    TR'de çevrilir (KARAR 132 e, X39).
//  · Kanonik adlar (OMEGATSU · LFA) [K]; betimleyici metin çevrilir.
//  · Fiyat / satın alma / geri sayım / "son şans" / sakinleştirme dili bu
//    tabloda SIFIRDIR — nöbet Y5 · Y6 · Y12 tarar.
//
import Foundation

enum TallyMetin {
    static let tablo = "Tally"

    /// EN KANONİK GÖVDE — `en.lproj/Tally.strings` ile BİREBİR aynıdır (Y9).
    static let enYedek: [String: String] = [
        "tally.title": "THE TALLY",
        "tally.subtitle": "One line. Eight knots. Fed by what you earn, never by what you buy.",
        "tally.mantra": "THE WALL KEEPS THE COUNT. THE COUNT KEEPS NO CLOCK. — The Reader",
        "tally.count": "TALLY %1$d",
        "tally.next": "NEXT KNOT AT %1$d",
        "tally.knot": "KNOT %1$d OF %2$d",
        "tally.ceiling": "THE LINE ENDS AT %1$d. THE COUNT DOES NOT.",
        "tally.pending.one": "ONE SIGIL WAITING",
        "tally.pending.many": "%1$d SIGILS WAITING",
        "tally.draw": "DRAW THE SIGIL",
        "tally.drawn": "IN THE CABINET",
        "tally.locked": "AT %1$d",
        "tally.knot.mark.drawn": "DRAWN",
        "tally.knot.mark.waiting": "WAITING",
        "tally.cabinet.title": "THE CABINET",
        "tally.cabinet.empty.title": "NOTHING DRAWN YET",
        "tally.cabinet.empty": "No sigil yet. The first knot is ten away — one finished chain writes ten. Nothing here is sold. Nothing here runs out.",
        "tally.record.reading": "READING THE COUNT",
        "tally.record.silent": "THE COUNT DID NOT ANSWER",
        "tally.record.total": "The count answered with a total only; its lines did not add up, so only the total is shown.",
        "tally.source.header": "WHAT WRITES HERE",
        "tally.source.chain": "OMEGATSU CHAIN",
        "tally.source.gild": "GILT PIECE · %1$d CHAINS WORN",
        "tally.source.relic": "FIRST EARNED RELIC",
        "tally.source.line": "LINE COMPLETE · FIVE EARNED",
        "tally.source.each": "+%1$d EACH",
        "tally.source.steps": "%1$@ → %2$@",
        "tally.channel": "Everything on this wall comes from the chamber: chains, gilt pieces, earned relics, finished lines. Nothing else writes here.",
        "tally.bought.rule": "A bought piece writes nothing here. Wear it and chain with it — the wear writes.",
        "tally.a11y.line": "Tally %1$d, %2$@",
        "tally.a11y.line.pending": "Tally %1$d, %2$@, %3$@",
        "tally.a11y.next": "next knot at %1$d",
        "tally.a11y.ceiling": "the line ends at %1$d, the count does not",
        "tally.a11y.knot.drawn": "%1$@, in the cabinet",
        "tally.a11y.knot.pending": "%1$@, waiting to be drawn",
        "tally.a11y.knot.locked": "%1$@, locked, at %2$d",
        "tally.a11y.draw": "Draws %1$@ into the cabinet",
        "tally.sigil.one-stroke.name": "ONE STROKE",
        "tally.sigil.one-stroke.lore": "One stroke on the wall. Nobody saw it. The wall did.",
        "tally.sigil.one-stroke.desc": "The first finished chain. Ten on the tally.",
        "tally.sigil.the-gate.name": "THE GATE",
        "tally.sigil.the-gate.lore": "Four strokes and a bar across them. The first shape a count makes.",
        "tally.sigil.the-gate.desc": "Ten chains. The tally makes its first shape.",
        "tally.sigil.gilt-stroke.name": "GILT STROKE",
        "tally.sigil.gilt-stroke.lore": "Twenty-five chains with the piece worn. The stroke is gilt now; gilt does not come off.",
        "tally.sigil.gilt-stroke.desc": "The first gilt piece, or a hundred chains. Either road, sixty.",
        "tally.sigil.the-shelf.name": "THE SHELF",
        "tally.sigil.the-shelf.lore": "A hundred on the wall. Now there is something to keep.",
        "tally.sigil.the-shelf.desc": "A hundred. Relics start to count here.",
        "tally.sigil.the-count.name": "THE COUNT",
        "tally.sigil.the-count.lore": "Two hundred. You stopped counting. The wall did not.",
        "tally.sigil.the-count.desc": "Two hundred. A thousand chains reach this alone; a smaller collection reaches it sooner.",
        "tally.sigil.the-patient-hand.name": "THE PATIENT HAND",
        "tally.sigil.the-patient-hand.lore": "Three hundred and fifty. Nothing here was rushed, because nothing here could be.",
        "tally.sigil.the-patient-hand.desc": "Three hundred and fifty. No chain count reaches this alone. Relics, gilt pieces, finished lines.",
        "tally.sigil.the-long-wall.name": "THE LONG WALL",
        "tally.sigil.the-long-wall.lore": "Six hundred strokes. The wall is longer than the room now.",
        "tally.sigil.the-long-wall.desc": "Six hundred. Lines finished, pieces gilt, relics kept.",
        "tally.sigil.full-tally.name": "THE FULL TALLY",
        "tally.sigil.full-tally.lore": "One thousand. The line ends here. The count does not.",
        "tally.sigil.full-tally.desc": "One thousand. The last knot. Reach it whenever you reach it; it does not close.",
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
    /// X415 ✗C: tam sayı binlik ayraçla, uygulama dilinden (TR «1.000» · EN «1,000»; `TallySayi` — söz baytı aynı).
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        let g = TallySayi.gruplu(t(key), args, bicim: { formattedQuantity(Int($0), dil: AppLocale.paraDili) })
        return TurkceSayiEki.bicimle(g.sablon, g.args, dil: AppLocale.code)
    }

    /// Çoğul metin (`Tally.stringsdict`, KARAR 87 e): kural kümesi dizenin
    /// geldiği `.lproj`ten okunur — bundle uygulamanın SEÇİLİ dilidir
    /// (`cogul_kapisi` Y5 dersi). EN "1 sigil" · "2 sigils"; TR tek biçim.
    static func cogul(_ key: String, _ n: Int) -> String {
        let sablon = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: nil, table: tablo)
        let metin = String(format: sablon, locale: Locale(identifier: AppLocale.code), n)
        return TurkceSayiEki.ciktiyiDuzelt(metin, sablon: sablon, [n], dil: AppLocale.code)
    }

    /// Nişanın üç metni — anahtar `tally.sigil.<id>.<alan>`; id çekirdekten.
    static func sigilAdi(_ id: String) -> String { t("tally.sigil.\(id).name") }
    static func sigilLore(_ id: String) -> String { t("tally.sigil.\(id).lore") }
    static func sigilAciklama(_ id: String) -> String { t("tally.sigil.\(id).desc") }
}
