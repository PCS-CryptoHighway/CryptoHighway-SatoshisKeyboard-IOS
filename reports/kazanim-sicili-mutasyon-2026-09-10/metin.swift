//
//  SicilMetin.swift
//  CryptoHighway
//
//  KAZANIM SİCİLİNİN METİN KAPISI — kendi tablosu, kendi yedeği.
//
//  ═══ NİYE AYRI TABLO — ÖLÇÜLMÜŞ BİR ÇAKIŞMA ══════════════════════════════
//  2026-09-10, 00:19: bu yüzeyin 26 anahtarı `Localizable.strings`in her iki
//  diline eklendi ve `plutil -lint` ikisini de OK verdi. Dakikalar içinde
//  paralel bir oturum aynı iki dosyayı baştan yazdı; blok İZ BIRAKMADAN
//  kayboldu (dosya mtime'ları eklemeden SONRA, içerik eklemeden ÖNCEKİ hâl).
//  Aynı dosyada kapışmak, kaybedeni sessiz yapar: ekranda `sicil.title`
//  yazardı ve kimse bir hata görmezdi.
//
//  Karar: bu yüzey KENDİ tablosunu taşır (`Sicil.strings`). Kural değişmedi
//  — gerçek `.strings`, gerçek EN↔TR paritesi, nöbetle denetlenir — yalnız
//  çakışma yüzeyi sıfırlandı.
//
//  ═══ YEDEK BİR AYNADIR, İKİNCİ BİR GERÇEK DEĞİL ══════════════════════════
//  `enYedek` aşağıda EN gövdeyi taşır ve tablo bundle'a hiç ulaşmazsa
//  (yeni tablo, hedef üyeliği doğrulanmadan) ekranda anahtar adı değil
//  DOĞRU İNGİLİZCE görünür — [[feedback_vakum_basari]]: özelliğin
//  başarısızlığı başarısıyla aynı şekle sahip OLMAMALI.
//
//  ⚠ İki kopya bir kural değil bir AYNADIR ve nöbet onları eşitler:
//  `kazanim_sicili_guard.py` Y6 yasası `enYedek` ile `en.lproj/Sicil.strings`
//  arasında anahtar VE değer farkı bulursa kırmızı yanar. Bir gün biri
//  yalnız birini düzeltirse, o gün öğrenilir.
//
import Foundation

enum SicilMetin {
    static let tablo = "Sicil"

    /// Çoğul metin (`Sicil.stringsdict`, iOS Blok 156): EN one/other, TR tek biçim.
    static func cogul(_ key: String, _ args: CVarArg...) -> String { AppLocale.cogul(tablo: tablo, key, args) }

    /// EN KANONİK GÖVDE — `en.lproj/Sicil.strings` ile BİREBİR aynıdır (Y6).
    static let enYedek: [String: String] = [
        "sicil.title": "PROOF SHELF",
        "sicil.row": "Proof Shelf",
        "sicil.subtitle": "What you earned, from which channel, and the day it was written.",
        "sicil.mantra": "A MOMENT BECOMES PROPERTY ONLY WHEN IT IS WRITTEN.",
        "sicil.line.drop": "LFA DROP",
        "sicil.line.rank": "LEADERBOARD",
        "sicil.line.event": "EVENT",
        "sicil.rule.drop": "Completed chains drop it. The longer the chain, the sooner the fall.",
        "sicil.rule.rank": "Cross the board's slice; the next day writes the line.",
        "sicil.rule.event": "Ten thousand seats. Written at the door, once.",
        "sicil.empty.title": "NOTHING EARNED YET",
        "sicil.empty.event.title": "THE DOOR IS BEHIND YOU",
        "sicil.empty.shelfFree": "The shelf is free. The line on it is not.",
        "sicil.gate.lfa": "OPEN LASER FOCUS AGAIN",
        "sicil.gate.board": "SEE THE BOARD",
        "sicil.gild.title": "GILDED",
        "sicil.gild.rule": "Twenty-five chains, worn. The count moves only while it is on you.",
        "sicil.count.format": "%d earned",
        "sicil.neutral.count": "%d held",
        "sicil.neutral.rule": "Held, not earned.",
        "sicil.detail.proof": "PROOF",
        "sicil.detail.record": "RECORD",
        "sicil.detail.channel": "CHANNEL",
        "sicil.detail.written": "WRITTEN",
        "sicil.detail.noLabel": "This line predates the record.",
        "sicil.detail.closed": "Written at the door, once. There is no way back through it.",
        "sicil.detail.subtitle": "The record of one line.",
        "sicil.detail.close": "CLOSE THE RECORD",
    ]

    /// Anahtarı UYGULAMA dilinde çözer. `AppLocale.bundle(for:)` ile aynı
    /// zincir — cihaz dili değil, oyuncunun SEÇTİĞİ dil.
    static func t(_ key: String) -> String {
        let yedek = enYedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: yedek, table: tablo)
        return cozulen.isEmpty ? yedek : cozulen
    }

    /// Biçimli metin (`%d`). Ayrı ad — `t` ile aynı adı taşısaydı iki
    /// argümanlı çağrı belirsiz olurdu.
    static func tf(_ key: String, _ args: CVarArg...) -> String {
        TurkceSayiEki.bicimle(t(key), args, dil: AppLocale.code)
    }
}
